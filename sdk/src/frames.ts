import { encodeFunctionData, type Address, type Hex } from "viem";
import { frame, type Frame } from "@forshtat/hegota-support/tx";
import { faestAccountAbi } from "./abi.js";
import { FaestSdkError } from "./errors.js";
import { profile } from "./profile.js";

export const VERIFY_EXECUTION_GAS = 400_000n;
export const PAYMASTER_VERIFY_EXECUTION_GAS = 50_000n;
export const BATCH_CALLS_MAX = 32;
const SELF_PAY_FRAME_COUNT = 2;
const SPONSORED_FRAME_COUNT = 3;

export interface SenderFrameInit {
  senderData: Hex;
  senderExecutionGas: bigint;
  senderStateGas: bigint;
  verifyExecutionGas?: bigint;
}

export interface SponsoredFrameInit extends SenderFrameInit {
  paymaster: Address;
  paymasterVerifyExecutionGas?: bigint;
}

export interface Call {
  target: Address;
  value: bigint;
  data: Hex;
}

function assertGasPositive(name: string, gas: bigint): void {
  if (gas <= 0n) throw new FaestSdkError("GAS_NOT_POSITIVE", `${name} ${gas}`);
}

function senderFrame(init: SenderFrameInit): Frame {
  assertGasPositive("senderExecutionGas", init.senderExecutionGas);
  if (init.senderStateGas < 0n) throw new FaestSdkError("GAS_NEGATIVE", `senderStateGas ${init.senderStateGas}`);
  return frame(profile, "SENDER", {
    target: null,
    execution: init.senderExecutionGas,
    state: init.senderStateGas,
    data: init.senderData,
  });
}

export function selfPayFrames(init: SenderFrameInit): Frame[] {
  const verifyExecutionGas = init.verifyExecutionGas ?? VERIFY_EXECUTION_GAS;
  assertGasPositive("verifyExecutionGas", verifyExecutionGas);
  const frames = [
    frame(profile, "VERIFY", { scope: "EXECUTION_AND_PAYMENT", target: null, execution: verifyExecutionGas }),
    senderFrame(init),
  ];
  if (frames.length !== SELF_PAY_FRAME_COUNT) throw new Error("self-pay frame count");
  return frames;
}

export function sponsoredFrames(init: SponsoredFrameInit): Frame[] {
  const verifyExecutionGas = init.verifyExecutionGas ?? VERIFY_EXECUTION_GAS;
  const paymasterVerifyExecutionGas = init.paymasterVerifyExecutionGas ?? PAYMASTER_VERIFY_EXECUTION_GAS;
  assertGasPositive("verifyExecutionGas", verifyExecutionGas);
  assertGasPositive("paymasterVerifyExecutionGas", paymasterVerifyExecutionGas);
  const frames = [
    frame(profile, "VERIFY", { scope: "EXECUTION", target: null, execution: verifyExecutionGas }),
    frame(profile, "VERIFY", { scope: "PAYMENT", target: init.paymaster, execution: paymasterVerifyExecutionGas }),
    senderFrame(init),
  ];
  if (frames.length !== SPONSORED_FRAME_COUNT) throw new Error("sponsored frame count");
  return frames;
}

export function executeData(target: Address, value: bigint, data: Hex): Hex {
  if (value < 0n) throw new FaestSdkError("VALUE_NEGATIVE", String(value));
  return encodeFunctionData({ abi: faestAccountAbi, functionName: "execute", args: [target, value, data] });
}

export function executeBatchData(calls: readonly Call[]): Hex {
  if (calls.length === 0) throw new FaestSdkError("BATCH_EMPTY", "no calls");
  if (calls.length > BATCH_CALLS_MAX) throw new FaestSdkError("BATCH_TOO_LARGE", `${calls.length} > ${BATCH_CALLS_MAX}`);
  for (const call of calls) {
    if (call.value < 0n) throw new FaestSdkError("VALUE_NEGATIVE", String(call.value));
  }
  return encodeFunctionData({ abi: faestAccountAbi, functionName: "executeBatch", args: [calls] });
}
