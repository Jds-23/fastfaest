import { readFileSync } from "node:fs";
import {
  bytesToHex,
  createPublicClient,
  createWalletClient,
  defineChain,
  encodeFunctionData,
  formatEther,
  hexToBigInt,
  hexToBytes,
  http,
  parseAbi,
  parseEther,
} from "viem";
import { privateKeyToAccount, generatePrivateKey } from "viem/accounts";
import { getProfile } from "@forshtat/hegota-support/profiles";
import { encodeTx, frame, newTx, sigHash, sigScheme, txHash } from "@forshtat/hegota-support/tx";
import { RpcError, rpc, toWire } from "@forshtat/hegota-support/rpc";
import { keygen, sign, verify, SIGNATURE_LENGTH_BYTES } from "fastfaest";

const ADDRESSES_FILE = new URL("../addresses.json", import.meta.url);
const ETHREX_RPC_URL = "http://localhost:8545";
const SIDECAR_RPC_URL = "http://localhost:14337/rpc";
const DEPLOYER_PRIVATE_KEY = "0x06f911c1ecb2053bb443ba0a0e28d630c583c3c0c2f334a9ecdc8c7c6ad4ea15";
const PROFILE_ID = "ethrex-eip8141-tracer";
const ACCOUNT_FUNDING = parseEther("2");
const SPONSORED_ACCOUNT_STAKE = parseEther("1");
const ACCOUNT_STAKE = parseEther("1");
const UNSTAKE_DELAY_SECONDS = 86_400;
const TRANSFER_VALUE = parseEther("0.01");
const SPONSORED_TRANSFER_VALUE = 0n;
const MAX_FEE_PER_GAS = 1_000_000_000n;
const VERIFY_EXECUTION_GAS = 400_000n;
const PAYMASTER_VERIFY_EXECUTION_GAS = 50_000n;
const STAKE_SENDER_EXECUTION_GAS = 200_000n;
const STAKE_SENDER_STATE_GAS = 300_000n;
const TRANSFER_SENDER_EXECUTION_GAS = 300_000n;
const TRANSFER_SENDER_STATE_GAS = 200_000n;
const PUBLIC_KEY_BYTES = 32;
const RECEIPT_POLL_INTERVAL_MS = 2_000;
const RECEIPT_POLL_ATTEMPTS_MAX = 60;
const PRIVILEGED_SUBMIT_ATTEMPTS_MAX = 5;
const PRIVILEGED_RECEIPT_POLL_ATTEMPTS_MAX = 6;
const FRAME_STATUS_SUCCESS = 1;

class E2eError extends Error {
  constructor(code, message) {
    super(`${code}: ${message}`);
    this.code = code;
  }
}

const FACTORY_ABI = parseAbi([
  "function createAccount(bytes32 publicKey) payable returns (address)",
  "function addressOf(bytes32 publicKey) view returns (address)",
]);
const ACCOUNT_ABI = parseAbi(["function execute(address target, uint256 value, bytes data)"]);
const REGISTRY_ABI = parseAbi([
  "function addStake(uint32 unstakeDelaySec) payable",
  "function getDepositInfo(address account) view returns (uint256 stake, uint32 unstakeDelaySec, uint64 withdrawTime)",
]);

const profile = getProfile(PROFILE_ID);
const addresses = JSON.parse(readFileSync(ADDRESSES_FILE, "utf8"));
const chain = defineChain({
  id: addresses.chainId,
  name: "faest-devnet",
  nativeCurrency: { name: "Ether", symbol: "ETH", decimals: 18 },
  rpcUrls: { default: { http: [ETHREX_RPC_URL] } },
});
const publicClient = createPublicClient({ chain, transport: http(ETHREX_RPC_URL) });
const deployer = createWalletClient({ chain, transport: http(ETHREX_RPC_URL), account: privateKeyToAccount(DEPLOYER_PRIVATE_KEY) });

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

function log(title, value) {
  console.log(`\n== ${title}`);
  if (value !== undefined) console.log(typeof value === "string" ? value : JSON.stringify(value, null, 2));
}

async function createAccount(publicKey, funding) {
  const account = await publicClient.readContract({
    address: addresses.faestAccountFactory, abi: FACTORY_ABI, functionName: "addressOf", args: [publicKey],
  });
  const hash = await deployer.writeContract({
    address: addresses.faestAccountFactory, abi: FACTORY_ABI, functionName: "createAccount", args: [publicKey], value: funding,
  });
  const receipt = await publicClient.waitForTransactionReceipt({ hash });
  if (receipt.status !== "success") throw new E2eError("ACCOUNT_CREATION_FAILED", hash);
  const code = await publicClient.getCode({ address: account });
  if (code === undefined || code === "0x") throw new E2eError("ACCOUNT_NOT_DEPLOYED", account);
  return account;
}

async function buildSignedTx({ account, secretKey, frames }) {
  const nonce = await publicClient.getTransactionCount({ address: account });
  const unsigned = newTx({
    chainId: addresses.chainId,
    sender: account,
    nonceSeq: BigInt(nonce),
    frames,
    signatures: [{ scheme: sigScheme(profile, "ARBITRARY"), signer: "0x", msg: "0x", signature: "0x" }],
    fees: { maxFeePerGas: MAX_FEE_PER_GAS },
  });
  const hash = sigHash(profile, unsigned);
  const signature = sign(secretKey, hexToBytes(hash));
  if (signature.length !== SIGNATURE_LENGTH_BYTES) throw new E2eError("SIGNATURE_LENGTH", String(signature.length));
  const signed = { ...unsigned, signatures: [{ ...unsigned.signatures[0], signature: bytesToHex(signature) }] };
  if (sigHash(profile, signed) !== hash) throw new E2eError("SIG_HASH_NOT_ELIDED", hash);
  return { tx: signed, sigHash: hash };
}

function selfPayFrames(senderData, senderExecutionGas, senderStateGas) {
  return [
    frame(profile, "VERIFY", { scope: "EXECUTION_AND_PAYMENT", target: null, execution: VERIFY_EXECUTION_GAS }),
    frame(profile, "SENDER", { target: null, execution: senderExecutionGas, state: senderStateGas, data: senderData }),
  ];
}

function sponsoredFrames(senderData, senderExecutionGas, senderStateGas) {
  return [
    frame(profile, "VERIFY", { scope: "EXECUTION", target: null, execution: VERIFY_EXECUTION_GAS }),
    frame(profile, "VERIFY", { scope: "PAYMENT", target: addresses.sponsorPaymaster, execution: PAYMASTER_VERIFY_EXECUTION_GAS }),
    frame(profile, "SENDER", { target: null, execution: senderExecutionGas, state: senderStateGas, data: senderData }),
  ];
}

function executeData(target, value, data) {
  return encodeFunctionData({ abi: ACCOUNT_ABI, functionName: "execute", args: [target, value, data] });
}

function stakeData() {
  const addStake = encodeFunctionData({ abi: REGISTRY_ABI, functionName: "addStake", args: [UNSTAKE_DELAY_SECONDS] });
  return executeData(addresses.stakingRegistry, ACCOUNT_STAKE, addStake);
}

async function pollReceipt(hash, attemptsMax) {
  for (let attempt = 0; attempt < attemptsMax; attempt++) {
    const receipt = await rpc(ETHREX_RPC_URL, "eth_getTransactionReceipt", [hash]);
    if (receipt !== null) return receipt;
    await sleep(RECEIPT_POLL_INTERVAL_MS);
  }
  return null;
}

function assertFramesSucceeded(receipt) {
  if (receipt.status !== "0x1") throw new E2eError("TX_FAILED", receipt.transactionHash);
  if (!Array.isArray(receipt.frameReceipts)) throw new E2eError("NO_FRAME_RECEIPTS", receipt.transactionHash);
  receipt.frameReceipts.forEach((frameReceipt, index) => {
    if (Number(frameReceipt.status) !== FRAME_STATUS_SUCCESS) throw new E2eError("FRAME_FAILED", `frame ${index} of ${receipt.transactionHash}`);
  });
}

async function submitPrivileged(tx) {
  const raw = encodeTx(profile, tx);
  const hash = txHash(profile, tx);
  for (let attempt = 0; attempt < PRIVILEGED_SUBMIT_ATTEMPTS_MAX; attempt++) {
    await rpc(ETHREX_RPC_URL, "ethrex_submitPrivilegedFrameTransaction", [raw]);
    const receipt = await pollReceipt(hash, PRIVILEGED_RECEIPT_POLL_ATTEMPTS_MAX);
    if (receipt !== null) {
      assertFramesSucceeded(receipt);
      return receipt;
    }
  }
  throw new E2eError("PRIVILEGED_NOT_INCLUDED", hash);
}

async function stakeOf(account) {
  const [stake, unstakeDelaySec, withdrawTime] = await publicClient.readContract({
    address: addresses.stakingRegistry, abi: REGISTRY_ABI, functionName: "getDepositInfo", args: [account],
  });
  return { stake: formatEther(stake), unstakeDelaySec, withdrawTime: withdrawTime.toString() };
}

async function simulate(tx) {
  const result = await rpc(ETHREX_RPC_URL, "ethrex_simulateFrameTransaction", [encodeTx(profile, tx)]);
  return {
    canonicalMempoolValid: result.canonicalMempoolValid,
    canonicalMempoolViolation: result.canonicalMempoolViolation,
    executionStatus: result.executionStatus,
    gasUsed: result.gasUsed === null ? null : Number(result.gasUsed),
    frames: (result.frames ?? []).map((f) => ({ gasUsed: Number(f.gasUsed), succeeded: f.succeeded })),
  };
}

async function submitCanonical(tx) {
  try {
    const hash = await rpc(ETHREX_RPC_URL, "eth_sendRawTransaction", [encodeTx(profile, tx)]);
    throw new E2eError("CANONICAL_ACCEPTED", hash);
  } catch (error) {
    if (!(error instanceof RpcError)) throw error;
    return { code: error.code, message: error.message };
  }
}

function summarize(receipt) {
  return {
    transactionHash: receipt.transactionHash,
    blockNumber: Number(receipt.blockNumber),
    status: receipt.status,
    gasUsed: Number(receipt.gasUsed),
    payer: receipt.payer,
    frames: receipt.frameReceipts.map((f, index) => ({
      index,
      status: Number(f.status),
      gasUsed: Number(f.gasUsed),
      stateGasUsed: Number(f.stateGasUsed),
    })),
  };
}

async function sidecarStatus(hash) {
  const { status, sender, payer, transaction } = await rpc(SIDECAR_RPC_URL, "skandha_frameTransactionStatus", [hash]);
  return { status, sender, payer, transaction };
}

async function sendThroughSidecar(label, tx, watched) {
  const before = {};
  for (const [name, address] of Object.entries(watched)) before[name] = await publicClient.getBalance({ address });
  log(`${label}: simulation (ethrex_simulateFrameTransaction)`, await simulate(tx));
  log(`${label}: canonical mempool (ethrex eth_sendRawTransaction)`, await submitCanonical(tx));
  const hash = await rpc(SIDECAR_RPC_URL, "eth_sendFrameTransaction", [toWire(tx)]);
  log(`${label}: alt mempool (sidecar eth_sendFrameTransaction) admitted`, hash);
  log(`${label}: sidecar status`, await sidecarStatus(hash));
  const receipt = await pollReceipt(hash, RECEIPT_POLL_ATTEMPTS_MAX);
  if (receipt === null) throw new E2eError("NOT_INCLUDED", hash);
  assertFramesSucceeded(receipt);
  log(`${label}: included`, summarize(receipt));
  log(`${label}: VERIFY frame gas used`, String(Number(receipt.frameReceipts[0].gasUsed)));
  const changes = {};
  for (const [name, address] of Object.entries(watched)) {
    const after = await publicClient.getBalance({ address });
    changes[name] = { address, before: formatEther(before[name]), after: formatEther(after), delta: formatEther(after - before[name]) };
  }
  log(`${label}: balance changes`, changes);
  await sleep(RECEIPT_POLL_INTERVAL_MS * 6);
  log(`${label}: sidecar status after inclusion`, await sidecarStatus(hash));
}

async function main() {
  const { publicKey, secretKey } = keygen();
  if (publicKey.length !== PUBLIC_KEY_BYTES) throw new E2eError("PUBLIC_KEY_LENGTH", String(publicKey.length));
  const publicKeyHex = bytesToHex(publicKey);
  log("FAEST public key", publicKeyHex);

  const account = await createAccount(publicKeyHex, ACCOUNT_FUNDING);
  log("FaestAccount created", { account, balance: formatEther(await publicClient.getBalance({ address: account })) });

  const stakeTx = await buildSignedTx({ account, secretKey, frames: selfPayFrames(stakeData(), STAKE_SENDER_EXECUTION_GAS, STAKE_SENDER_STATE_GAS) });
  if (!verify(publicKey, hexToBytes(stakeTx.sigHash), hexToBytes(stakeTx.tx.signatures[0].signature))) throw new E2eError("LOCAL_VERIFY_FAILED", stakeTx.sigHash);
  const stakeReceipt = await submitPrivileged(stakeTx.tx);
  log("account staked (bootstrap via ethrex_submitPrivilegedFrameTransaction)", { ...summarize(stakeReceipt), deposit: await stakeOf(account) });

  const recipient = privateKeyToAccount(generatePrivateKey()).address;
  const transfer = await buildSignedTx({
    account, secretKey,
    frames: selfPayFrames(executeData(recipient, TRANSFER_VALUE, "0x"), TRANSFER_SENDER_EXECUTION_GAS, TRANSFER_SENDER_STATE_GAS),
  });
  log("self-paid FAEST frame tx", { hash: txHash(profile, transfer.tx), sigHash: transfer.sigHash, signatureBytes: SIGNATURE_LENGTH_BYTES, recipient });
  await sendThroughSidecar("self-paid", transfer.tx, { recipient, account });

  const sponsoredKeys = keygen();
  const sponsoredAccount = await createAccount(bytesToHex(sponsoredKeys.publicKey), SPONSORED_ACCOUNT_STAKE);
  const sponsoredStake = await buildSignedTx({
    account: sponsoredAccount, secretKey: sponsoredKeys.secretKey,
    frames: sponsoredFrames(stakeData(), STAKE_SENDER_EXECUTION_GAS, STAKE_SENDER_STATE_GAS),
  });
  const sponsoredStakeReceipt = await submitPrivileged(sponsoredStake.tx);
  log("sponsored account staked with its whole balance, gas paid by SponsorPaymaster", {
    ...summarize(sponsoredStakeReceipt), deposit: await stakeOf(sponsoredAccount),
    balance: formatEther(await publicClient.getBalance({ address: sponsoredAccount })),
  });

  const sponsoredRecipient = privateKeyToAccount(generatePrivateKey()).address;
  const sponsored = await buildSignedTx({
    account: sponsoredAccount, secretKey: sponsoredKeys.secretKey,
    frames: sponsoredFrames(executeData(sponsoredRecipient, SPONSORED_TRANSFER_VALUE, "0x"), TRANSFER_SENDER_EXECUTION_GAS, TRANSFER_SENDER_STATE_GAS),
  });
  log("sponsored FAEST frame tx", { hash: txHash(profile, sponsored.tx), account: sponsoredAccount, paymaster: addresses.sponsorPaymaster });
  await sendThroughSidecar("sponsored", sponsored.tx, { account: sponsoredAccount, paymaster: addresses.sponsorPaymaster });
}

await main();
