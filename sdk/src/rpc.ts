import { isHex, size, type Address, type Hex } from "viem";
import { RpcError, rpc, toWire } from "@forshtat/hegota-support/rpc";
import type { FrameTx } from "@forshtat/hegota-support/tx";
import { FaestSdkError } from "./errors.js";
import { encodeTransaction } from "./transaction.js";

export const RECEIPT_POLL_INTERVAL_MS = 2_000;
export const RECEIPT_POLL_ATTEMPTS_MAX = 60;
const TRANSACTION_HASH_LENGTH_BYTES = 32;

export interface FrameSimulation {
  gasUsed: number;
  succeeded: boolean;
}

export interface Simulation {
  canonicalMempoolValid: boolean;
  canonicalMempoolViolation: unknown;
  executionStatus: unknown;
  gasUsed: number | null;
  frames: FrameSimulation[];
}

export type CanonicalSubmission =
  | { accepted: true; hash: Hex }
  | { accepted: false; code: string; message: string };

export interface SidecarStatus {
  status: unknown;
  sender: Address;
  payer: Address;
  transaction: unknown;
}

export interface WaitOptions {
  pollIntervalMs?: number;
  attemptsMax?: number;
}

function assertTransactionHash(value: unknown, method: string): Hex {
  if (typeof value !== "string" || !isHex(value)) throw new FaestSdkError("RPC_BAD_HASH", `${method} ${String(value)}`);
  if (size(value) !== TRANSACTION_HASH_LENGTH_BYTES) throw new FaestSdkError("RPC_BAD_HASH", `${method} ${value}`);
  return value;
}

function assertObject(value: unknown, method: string): Record<string, unknown> {
  if (typeof value !== "object" || value === null) throw new FaestSdkError("RPC_BAD_RESULT", method);
  return value as Record<string, unknown>;
}

function simulatedFrames(value: unknown): FrameSimulation[] {
  if (value === null || value === undefined) return [];
  if (!Array.isArray(value)) throw new FaestSdkError("RPC_BAD_RESULT", "simulation frames");
  return value.map((entry) => {
    const frame = assertObject(entry, "simulation frame");
    return { gasUsed: Number(frame.gasUsed), succeeded: frame.succeeded === true };
  });
}

export async function simulateFrameTransaction(ethrexUrl: string, transaction: FrameTx): Promise<Simulation> {
  const method = "ethrex_simulateFrameTransaction";
  const result = assertObject(await rpc(ethrexUrl, method, [encodeTransaction(transaction)]), method);
  return {
    canonicalMempoolValid: result.canonicalMempoolValid === true,
    canonicalMempoolViolation: result.canonicalMempoolViolation,
    executionStatus: result.executionStatus,
    gasUsed: result.gasUsed === null || result.gasUsed === undefined ? null : Number(result.gasUsed),
    frames: simulatedFrames(result.frames),
  };
}

export async function submitCanonical(ethrexUrl: string, transaction: FrameTx): Promise<CanonicalSubmission> {
  const method = "eth_sendRawTransaction";
  try {
    const hash = await rpc(ethrexUrl, method, [encodeTransaction(transaction)]);
    return { accepted: true, hash: assertTransactionHash(hash, method) };
  } catch (error) {
    if (!(error instanceof RpcError)) throw error;
    if (error.code === "RPC_UNREACHABLE") throw error;
    if (error.code === "RPC_BAD_RESPONSE") throw error;
    return { accepted: false, code: error.code, message: error.message };
  }
}

export async function sendFrameTransaction(sidecarUrl: string, transaction: FrameTx): Promise<Hex> {
  const method = "eth_sendFrameTransaction";
  return assertTransactionHash(await rpc(sidecarUrl, method, [toWire(transaction)]), method);
}

export async function sidecarStatus(sidecarUrl: string, hash: Hex): Promise<SidecarStatus> {
  const method = "skandha_frameTransactionStatus";
  const result = assertObject(await rpc(sidecarUrl, method, [hash]), method);
  return {
    status: result.status,
    sender: result.sender as Address,
    payer: result.payer as Address,
    transaction: result.transaction,
  };
}
