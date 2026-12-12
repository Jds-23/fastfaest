import type { Address, Hex } from "viem";
import {
  buildSignedTransaction,
  executeData,
  sendFrameTransaction,
  simulateFrameTransaction,
  sponsoredFrames,
  submitCanonical,
  waitForFrameReceipt,
  type CanonicalSubmission,
  type FrameTransactionReceipt,
  type Simulation,
} from "@fastfaest/sdk";
import { ETHREX_RPC_URL, MAX_FEE_PER_GAS, SENDER_EXECUTION_GAS, SENDER_STATE_GAS, SIDECAR_RPC_URL, addresses, publicClient } from "./devnet";
import { WalletError } from "./errors";
import { signHash } from "./signer";

export const SEND_STEPS = ["sign", "simulate", "canonical", "sidecar", "receipt"] as const;
export type SendStep = (typeof SEND_STEPS)[number];

export const SPONSORED_FRAME_LABELS = ["VERIFY · EXECUTION", "VERIFY · PAYMENT", "SENDER"] as const;
export const SPONSORED_FRAME_TARGETS = ["account (FAEST)", "SponsorPaymaster", "account.execute"] as const;
export const VERIFY_FRAME_INDEX = 0;

export interface SendRequest {
  account: Address;
  recipient: Address;
  valueWei: bigint;
}

export interface SendResult {
  request: SendRequest;
  hash: Hex;
  sigHash: Hex;
  simulation: Simulation;
  canonical: Extract<CanonicalSubmission, { accepted: false }>;
  receipt: FrameTransactionReceipt;
}

export async function sendSponsored(request: SendRequest, onStep: (step: SendStep) => void): Promise<SendResult> {
  if (request.valueWei < 0n) throw new WalletError("VALUE_NEGATIVE", String(request.valueWei));
  onStep("sign");
  const signed = await buildSignedTransaction({
    publicClient,
    chainId: addresses.chainId,
    account: request.account,
    frames: sponsoredFrames({
      paymaster: addresses.sponsorPaymaster,
      senderData: executeData(request.recipient, request.valueWei, "0x"),
      senderExecutionGas: SENDER_EXECUTION_GAS,
      senderStateGas: SENDER_STATE_GAS,
    }),
    sign: signHash,
    maxFeePerGas: MAX_FEE_PER_GAS,
  });
  onStep("simulate");
  const simulation = await simulateFrameTransaction(ETHREX_RPC_URL, signed.transaction);
  onStep("canonical");
  const canonical = await submitCanonical(ETHREX_RPC_URL, signed.transaction);
  if (canonical.accepted) throw new WalletError("CANONICAL_ACCEPTED", canonical.hash);
  onStep("sidecar");
  const hash = await sendFrameTransaction(SIDECAR_RPC_URL, signed.transaction);
  if (hash.toLowerCase() !== signed.hash.toLowerCase()) throw new WalletError("SIDECAR_HASH_MISMATCH", `${hash} != ${signed.hash}`);
  onStep("receipt");
  const receipt = await waitForFrameReceipt(ETHREX_RPC_URL, hash);
  if (receipt.frames.length !== SPONSORED_FRAME_LABELS.length) throw new WalletError("FRAME_COUNT", `${receipt.frames.length} frame receipts`);
  return { request, hash, sigHash: signed.sigHash, simulation, canonical, receipt };
}
