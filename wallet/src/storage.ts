import { isAddress, isHex, size, type Address, type Hex } from "viem";
import { PUBLIC_KEY_LENGTH_BYTES } from "@fastfaest/sdk";
import { WalletError } from "./errors";
import { fromBase64Url } from "./encoding";

const STORAGE_KEY = "fastfaest.wallet.v1";

export interface StoredWallet {
  credentialId: string;
  publicKey: Hex;
  account: Address;
}

function parseWallet(value: unknown): StoredWallet {
  if (typeof value !== "object" || value === null) throw new WalletError("STORED_WALLET_INVALID", "not an object");
  const record = value as Record<string, unknown>;
  const { credentialId, publicKey, account } = record;
  if (typeof credentialId !== "string") throw new WalletError("STORED_WALLET_INVALID", "credentialId");
  fromBase64Url(credentialId);
  if (typeof publicKey !== "string" || !isHex(publicKey)) throw new WalletError("STORED_WALLET_INVALID", "publicKey");
  if (size(publicKey) !== PUBLIC_KEY_LENGTH_BYTES) throw new WalletError("STORED_WALLET_INVALID", "publicKey length");
  if (typeof account !== "string" || !isAddress(account)) throw new WalletError("STORED_WALLET_INVALID", "account");
  return { credentialId, publicKey, account };
}

export function readWallet(): StoredWallet | null {
  const text = localStorage.getItem(STORAGE_KEY);
  if (text === null) return null;
  return parseWallet(JSON.parse(text));
}

export function writeWallet(wallet: StoredWallet): void {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(parseWallet(wallet)));
}

export function clearWallet(): void {
  localStorage.removeItem(STORAGE_KEY);
}
