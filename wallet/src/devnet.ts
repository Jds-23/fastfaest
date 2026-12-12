import rawAddresses from "virtual:devnet-addresses";
import { createPublicClient, createWalletClient, defineChain, http, isAddress, type Address } from "viem";
import { privateKeyToAccount } from "viem/accounts";
import { WalletError } from "./errors";

export const ETHREX_RPC_URL = "http://localhost:8545";
export const SIDECAR_RPC_URL = "http://localhost:14337/rpc";
export const EXPLORER_BASE_URL = "http://localhost:5173";
export const DEVNET_DEPLOYER_PRIVATE_KEY = "0x06f911c1ecb2053bb443ba0a0e28d630c583c3c0c2f334a9ecdc8c7c6ad4ea15";
export const MAX_FEE_PER_GAS = 1_000_000_000n;
export const SENDER_EXECUTION_GAS = 300_000n;
export const SENDER_STATE_GAS = 200_000n;
export const EIP_8141_MAX_VERIFY_GAS = 100_000;
export const ERC_8421_STAKED_VERIFY_BUDGET_GAS = 1_000_000;
export const ERC_8421_UNSTAKED_VERIFY_BUDGET_GAS = 100_000;

export interface DevnetAddresses {
  chainId: number;
  deployer: Address;
  stakingRegistry: Address;
  faestAccountFactory: Address;
  sponsorPaymaster: Address;
  accountStake: bigint;
  unstakeDelaySec: number;
}

function addressField(record: Record<string, unknown>, name: string): Address {
  const value = record[name];
  if (typeof value !== "string" || !isAddress(value)) throw new WalletError("ADDRESSES_INVALID", `${name} is not an address`);
  return value;
}

function integerField(record: Record<string, unknown>, name: string): number {
  const value = record[name];
  if (typeof value !== "number" || !Number.isSafeInteger(value) || value <= 0) {
    throw new WalletError("ADDRESSES_INVALID", `${name} is not a positive integer`);
  }
  return value;
}

function weiField(record: Record<string, unknown>, name: string): bigint {
  const value = record[name];
  if (typeof value !== "string" || !/^[0-9]+$/.test(value)) throw new WalletError("ADDRESSES_INVALID", `${name} is not a decimal wei string`);
  return BigInt(value);
}

function parseAddresses(value: unknown): DevnetAddresses {
  if (typeof value !== "object" || value === null) throw new WalletError("ADDRESSES_INVALID", "devnet/addresses.json is not an object");
  const record = value as Record<string, unknown>;
  return {
    chainId: integerField(record, "chainId"),
    deployer: addressField(record, "deployer"),
    stakingRegistry: addressField(record, "stakingRegistry"),
    faestAccountFactory: addressField(record, "faestAccountFactory"),
    sponsorPaymaster: addressField(record, "sponsorPaymaster"),
    accountStake: weiField(record, "accountStake"),
    unstakeDelaySec: integerField(record, "unstakeDelaySec"),
  };
}

export const addresses = parseAddresses(rawAddresses);

export const chain = defineChain({
  id: addresses.chainId,
  name: "faest-devnet",
  nativeCurrency: { name: "Ether", symbol: "ETH", decimals: 18 },
  rpcUrls: { default: { http: [ETHREX_RPC_URL] } },
});

export const publicClient = createPublicClient({ chain, transport: http(ETHREX_RPC_URL) });

export const deployerClient = createWalletClient({
  chain,
  transport: http(ETHREX_RPC_URL),
  account: privateKeyToAccount(DEVNET_DEPLOYER_PRIVATE_KEY),
});

export function explorerTransactionUrl(hash: string): string {
  return `${EXPLORER_BASE_URL}/tx/${hash}?node=${encodeURIComponent(SIDECAR_RPC_URL)}`;
}
