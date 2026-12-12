import type { Address, Hex } from "viem";
import { rpc } from "@forshtat/hegota-support/rpc";
import { FaestSdkError } from "./errors.js";
import { RECEIPT_POLL_ATTEMPTS_MAX, RECEIPT_POLL_INTERVAL_MS, type WaitOptions } from "./rpc.js";

export const TRANSACTION_STATUS_SUCCESS = 1;
export const FRAME_STATUS_SUCCESS = 1;
export const FRAMES_MAX = 1_000;

export interface FrameReceipt {
  index: number;
  status: number;
  gasUsed: number;
  stateGasUsed: number;
  succeeded: boolean;
}

export interface FrameTransactionReceipt {
  transactionHash: Hex;
  blockNumber: number;
  status: number;
  gasUsed: number;
  payer: Address;
  frames: FrameReceipt[];
}

const sleep = (durationMs: number) => new Promise((resolve) => setTimeout(resolve, durationMs));

function frameReceipt(value: unknown, index: number, hash: Hex): FrameReceipt {
  if (typeof value !== "object" || value === null) throw new FaestSdkError("BAD_FRAME_RECEIPT", `frame ${index} of ${hash}`);
  const entry = value as Record<string, unknown>;
  const status = Number(entry.status);
  return {
    index,
    status,
    gasUsed: Number(entry.gasUsed),
    stateGasUsed: Number(entry.stateGasUsed),
    succeeded: status === FRAME_STATUS_SUCCESS,
  };
}

function summarizeReceipt(value: unknown, hash: Hex): FrameTransactionReceipt {
  if (typeof value !== "object" || value === null) throw new FaestSdkError("BAD_RECEIPT", hash);
  const receipt = value as Record<string, unknown>;
  if (String(receipt.transactionHash).toLowerCase() !== hash.toLowerCase()) throw new FaestSdkError("RECEIPT_HASH_MISMATCH", `${String(receipt.transactionHash)} != ${hash}`);
  const frameReceipts = receipt.frameReceipts;
  if (!Array.isArray(frameReceipts)) throw new FaestSdkError("NO_FRAME_RECEIPTS", hash);
  if (frameReceipts.length > FRAMES_MAX) throw new FaestSdkError("TOO_MANY_FRAME_RECEIPTS", `${frameReceipts.length} of ${hash}`);
  return {
    transactionHash: hash,
    blockNumber: Number(receipt.blockNumber),
    status: Number(receipt.status),
    gasUsed: Number(receipt.gasUsed),
    payer: receipt.payer as Address,
    frames: frameReceipts.map((entry, index) => frameReceipt(entry, index, hash)),
  };
}

export async function waitForFrameReceipt(ethrexUrl: string, hash: Hex, options: WaitOptions = {}): Promise<FrameTransactionReceipt> {
  const pollIntervalMs = options.pollIntervalMs ?? RECEIPT_POLL_INTERVAL_MS;
  const attemptsMax = options.attemptsMax ?? RECEIPT_POLL_ATTEMPTS_MAX;
  if (!Number.isInteger(pollIntervalMs) || pollIntervalMs <= 0) throw new FaestSdkError("BAD_POLL_INTERVAL", String(pollIntervalMs));
  if (!Number.isInteger(attemptsMax) || attemptsMax <= 0) throw new FaestSdkError("BAD_ATTEMPTS_MAX", String(attemptsMax));
  for (let attempt = 0; attempt < attemptsMax; attempt++) {
    const receipt = await rpc(ethrexUrl, "eth_getTransactionReceipt", [hash]);
    if (receipt !== null) return summarizeReceipt(receipt, hash);
    await sleep(pollIntervalMs);
  }
  throw new FaestSdkError("NOT_INCLUDED", hash);
}

export function assertFramesSucceeded(receipt: FrameTransactionReceipt): void {
  if (receipt.status !== TRANSACTION_STATUS_SUCCESS) throw new FaestSdkError("TX_FAILED", receipt.transactionHash);
  if (receipt.frames.length === 0) throw new FaestSdkError("NO_FRAME_RECEIPTS", receipt.transactionHash);
  for (const frame of receipt.frames) {
    if (!frame.succeeded) throw new FaestSdkError("FRAME_FAILED", `frame ${frame.index} of ${receipt.transactionHash}`);
  }
}
