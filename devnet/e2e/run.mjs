import { readFileSync } from "node:fs";
import {
  bytesToHex,
  createPublicClient,
  createWalletClient,
  defineChain,
  formatEther,
  hexToBytes,
  http,
  parseEther,
} from "viem";
import { privateKeyToAccount, generatePrivateKey } from "viem/accounts";
import {
  FaestSdkError,
  SIGNATURE_LENGTH_BYTES,
  assertFramesSucceeded,
  buildSignedTransaction,
  createAccount,
  executeData,
  selfPayFrames,
  sendFrameTransaction,
  sidecarStatus,
  simulateFrameTransaction,
  sponsoredFrames,
  stakeOf,
  submitCanonical,
  transactionSignature,
  waitForFrameReceipt,
} from "@fastfaest/sdk";
import { keygen, sign, verify, PUBLIC_KEY_LENGTH_BYTES } from "fastfaest";

const ADDRESSES_FILE = new URL("../addresses.json", import.meta.url);
const ETHREX_RPC_URL = "http://localhost:8545";
const SIDECAR_RPC_URL = "http://localhost:14337/rpc";
const DEPLOYER_PRIVATE_KEY = "0x06f911c1ecb2053bb443ba0a0e28d630c583c3c0c2f334a9ecdc8c7c6ad4ea15";
const ACCOUNT_FUNDING = parseEther("2");
const TRANSFER_VALUE = parseEther("0.01");
const SPONSORED_TRANSFER_VALUE = 0n;
const MAX_FEE_PER_GAS = 1_000_000_000n;
const TRANSFER_SENDER_EXECUTION_GAS = 300_000n;
const TRANSFER_SENDER_STATE_GAS = 200_000n;
const SIDECAR_SETTLE_DELAY_MS = 12_000;
const VERIFY_FRAME_INDEX = 0;

const addresses = JSON.parse(readFileSync(ADDRESSES_FILE, "utf8"));
const chain = defineChain({
  id: addresses.chainId,
  name: "faest-devnet",
  nativeCurrency: { name: "Ether", symbol: "ETH", decimals: 18 },
  rpcUrls: { default: { http: [ETHREX_RPC_URL] } },
});
const publicClient = createPublicClient({ chain, transport: http(ETHREX_RPC_URL) });
if (typeof addresses.accountStake !== "string") throw new FaestSdkError("ACCOUNT_STAKE_MISSING", ADDRESSES_FILE.pathname);
const accountStake = BigInt(addresses.accountStake);
const deployer = createWalletClient({ chain, transport: http(ETHREX_RPC_URL), account: privateKeyToAccount(DEPLOYER_PRIVATE_KEY) });

const sleep = (durationMs) => new Promise((resolve) => setTimeout(resolve, durationMs));

function log(title, value) {
  console.log(`\n== ${title}`);
  if (value !== undefined) console.log(typeof value === "string" ? value : JSON.stringify(value, null, 2));
}

async function createStakedAccount(publicKey, value) {
  const account = await createAccount(deployer, publicClient, addresses.faestAccountFactory, publicKey, value);
  const { stake } = await stakeOf(publicClient, addresses.stakingRegistry, account);
  if (stake < accountStake) throw new FaestSdkError("ACCOUNT_NOT_STAKED", `${account} stake ${stake}`);
  return account;
}

async function depositOf(account) {
  const { stake, unstakeDelaySec, withdrawTime } = await stakeOf(publicClient, addresses.stakingRegistry, account);
  return { stake: formatEther(stake), unstakeDelaySec, withdrawTime: withdrawTime.toString() };
}

function buildSignedTx(account, secretKey, frames) {
  return buildSignedTransaction({
    publicClient,
    chainId: addresses.chainId,
    account,
    frames,
    sign: (sigHash) => sign(secretKey, sigHash),
    maxFeePerGas: MAX_FEE_PER_GAS,
  });
}

async function balances(watched) {
  const result = {};
  for (const [name, address] of Object.entries(watched)) result[name] = await publicClient.getBalance({ address });
  return result;
}

async function sendThroughSidecar(label, transaction, watched) {
  const before = await balances(watched);
  log(`${label}: simulation (ethrex_simulateFrameTransaction)`, await simulateFrameTransaction(ETHREX_RPC_URL, transaction));
  const canonical = await submitCanonical(ETHREX_RPC_URL, transaction);
  if (canonical.accepted) throw new FaestSdkError("CANONICAL_ACCEPTED", canonical.hash);
  log(`${label}: canonical mempool (ethrex eth_sendRawTransaction)`, canonical);
  const hash = await sendFrameTransaction(SIDECAR_RPC_URL, transaction);
  log(`${label}: alt mempool (sidecar eth_sendFrameTransaction) admitted`, hash);
  log(`${label}: sidecar status`, await sidecarStatus(SIDECAR_RPC_URL, hash));
  const receipt = await waitForFrameReceipt(ETHREX_RPC_URL, hash);
  assertFramesSucceeded(receipt);
  log(`${label}: included`, receipt);
  log(`${label}: VERIFY frame gas used`, String(receipt.frames[VERIFY_FRAME_INDEX].gasUsed));
  const after = await balances(watched);
  const changes = {};
  for (const [name, address] of Object.entries(watched)) {
    changes[name] = { address, before: formatEther(before[name]), after: formatEther(after[name]), delta: formatEther(after[name] - before[name]) };
  }
  log(`${label}: balance changes`, changes);
  await sleep(SIDECAR_SETTLE_DELAY_MS);
  log(`${label}: sidecar status after inclusion`, await sidecarStatus(SIDECAR_RPC_URL, hash));
}

async function main() {
  const { publicKey, secretKey } = keygen();
  if (publicKey.length !== PUBLIC_KEY_LENGTH_BYTES) throw new FaestSdkError("PUBLIC_KEY_LENGTH", String(publicKey.length));
  const publicKeyHex = bytesToHex(publicKey);
  log("FAEST public key", publicKeyHex);

  const account = await createStakedAccount(publicKeyHex, accountStake + ACCOUNT_FUNDING);
  log("FaestAccount created and staked by the factory", {
    account, balance: formatEther(await publicClient.getBalance({ address: account })), deposit: await depositOf(account),
  });

  const recipient = privateKeyToAccount(generatePrivateKey()).address;
  const transfer = await buildSignedTx(account, secretKey, selfPayFrames({
    senderData: executeData(recipient, TRANSFER_VALUE, "0x"),
    senderExecutionGas: TRANSFER_SENDER_EXECUTION_GAS,
    senderStateGas: TRANSFER_SENDER_STATE_GAS,
  }));
  if (!verify(publicKey, hexToBytes(transfer.sigHash), hexToBytes(transactionSignature(transfer.transaction)))) throw new FaestSdkError("LOCAL_VERIFY_FAILED", transfer.sigHash);
  log("self-paid FAEST frame tx", { hash: transfer.hash, sigHash: transfer.sigHash, signatureBytes: SIGNATURE_LENGTH_BYTES, recipient });
  await sendThroughSidecar("self-paid", transfer.transaction, { recipient, account });

  const sponsoredKeys = keygen();
  const sponsoredAccount = await createStakedAccount(bytesToHex(sponsoredKeys.publicKey), accountStake);
  log("sponsored FaestAccount created and staked by the factory with its whole value", {
    account: sponsoredAccount, deposit: await depositOf(sponsoredAccount),
    balance: formatEther(await publicClient.getBalance({ address: sponsoredAccount })),
  });

  const sponsoredRecipient = privateKeyToAccount(generatePrivateKey()).address;
  const sponsored = await buildSignedTx(sponsoredAccount, sponsoredKeys.secretKey, sponsoredFrames({
    paymaster: addresses.sponsorPaymaster,
    senderData: executeData(sponsoredRecipient, SPONSORED_TRANSFER_VALUE, "0x"),
    senderExecutionGas: TRANSFER_SENDER_EXECUTION_GAS,
    senderStateGas: TRANSFER_SENDER_STATE_GAS,
  }));
  log("sponsored FAEST frame tx", { hash: sponsored.hash, account: sponsoredAccount, paymaster: addresses.sponsorPaymaster });
  await sendThroughSidecar("sponsored", sponsored.transaction, { account: sponsoredAccount, paymaster: addresses.sponsorPaymaster });
}

await main();
