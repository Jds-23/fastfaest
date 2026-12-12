import { isAddress, isHex, type Address, type Hex } from "viem";
import { SIDECAR_RPC_URL } from "./devnet";
import { WalletError } from "./errors";

export interface FaucetGrant {
  transactionHash: Hex;
  amountWei: bigint;
}

async function sidecarCall(method: string, params: unknown[]): Promise<unknown> {
  const response = await fetch(SIDECAR_RPC_URL, {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify({ jsonrpc: "2.0", id: 1, method, params }),
  });
  if (!response.ok) throw new WalletError("RPC_HTTP", `${method} ${response.status}`);
  const body = (await response.json()) as { result?: unknown; error?: { code: number; message: string } };
  if (body.error !== undefined) throw new WalletError(`RPC_${body.error.code}`, body.error.message);
  return body.result;
}

export async function requestFaucet(address: Address): Promise<FaucetGrant> {
  if (!isAddress(address)) throw new WalletError("ADDRESS_INVALID", address);
  const result = await sidecarCall("skandha_explorer_faucet", [address]);
  if (typeof result !== "object" || result === null) throw new WalletError("RPC_BAD_RESULT", "skandha_explorer_faucet");
  const { txHash, amount } = result as Record<string, unknown>;
  if (typeof txHash !== "string" || !isHex(txHash)) throw new WalletError("RPC_BAD_RESULT", "faucet txHash");
  if (typeof amount !== "string" || !/^[0-9]+$/.test(amount)) throw new WalletError("RPC_BAD_RESULT", "faucet amount");
  return { transactionHash: txHash, amountWei: BigInt(amount) };
}
