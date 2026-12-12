import { bytesToHex, hexToBytes, type Address, type Hex, type PublicClient } from "viem";
import { encodeTx, newTx, sigHash, sigScheme, txHash, type Frame, type FrameTx } from "@forshtat/hegota-support/tx";
import { FaestSdkError } from "./errors.js";
import { profile } from "./profile.js";

export const SIGNATURE_LENGTH_BYTES = 5060;
export const SIG_HASH_LENGTH_BYTES = 32;
export const SIGNATURE_INDEX = 0;

export type Signer = (sigHash: Uint8Array) => Uint8Array | Promise<Uint8Array>;

export interface BuildSignedTransactionInit {
  publicClient: Pick<PublicClient, "getTransactionCount">;
  chainId: number | bigint;
  account: Address;
  frames: Frame[];
  sign: Signer;
  maxFeePerGas: bigint;
}

export interface SignedTransaction {
  transaction: FrameTx;
  sigHash: Hex;
  hash: Hex;
}

function unsignedTransaction(init: BuildSignedTransactionInit, nonce: number): FrameTx {
  return newTx({
    chainId: init.chainId,
    sender: init.account,
    nonceSeq: BigInt(nonce),
    frames: init.frames,
    signatures: [{ scheme: sigScheme(profile, "ARBITRARY"), signer: "0x", msg: "0x", signature: "0x" }],
    fees: { maxFeePerGas: init.maxFeePerGas },
  });
}

function withSignature(transaction: FrameTx, signature: Uint8Array): FrameTx {
  const entry = transaction.signatures[SIGNATURE_INDEX];
  if (entry === undefined) throw new Error("signature entry missing");
  const signatures = [...transaction.signatures];
  signatures[SIGNATURE_INDEX] = { ...entry, signature: bytesToHex(signature) };
  return { ...transaction, signatures };
}

export async function buildSignedTransaction(init: BuildSignedTransactionInit): Promise<SignedTransaction> {
  if (init.frames.length === 0) throw new FaestSdkError("FRAMES_EMPTY", init.account);
  if (init.maxFeePerGas <= 0n) throw new FaestSdkError("MAX_FEE_NOT_POSITIVE", String(init.maxFeePerGas));
  const nonce = await init.publicClient.getTransactionCount({ address: init.account });
  const unsigned = unsignedTransaction(init, nonce);
  const hash = sigHash(profile, unsigned);
  const hashBytes = hexToBytes(hash);
  if (hashBytes.length !== SIG_HASH_LENGTH_BYTES) throw new Error("sig hash length");
  const signature = await init.sign(hashBytes);
  if (signature.length !== SIGNATURE_LENGTH_BYTES) throw new FaestSdkError("SIGNATURE_LENGTH", String(signature.length));
  const transaction = withSignature(unsigned, signature);
  if (sigHash(profile, transaction) !== hash) throw new FaestSdkError("SIG_HASH_NOT_ELIDED", hash);
  return { transaction, sigHash: hash, hash: txHash(profile, transaction) };
}

export function encodeTransaction(transaction: FrameTx): Hex {
  return encodeTx(profile, transaction);
}

export function transactionHash(transaction: FrameTx): Hex {
  return txHash(profile, transaction);
}

export function transactionSignature(transaction: FrameTx): Hex {
  const entry = transaction.signatures[SIGNATURE_INDEX];
  if (entry === undefined) throw new FaestSdkError("SIGNATURE_MISSING", transaction.sender);
  return entry.signature;
}
