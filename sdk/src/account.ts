import { size, type Account, type Address, type Chain, type Hex, type PublicClient, type Transport, type WalletClient } from "viem";
import { faestAccountFactoryAbi, stakingRegistryAbi } from "./abi.js";
import { FaestSdkError } from "./errors.js";

export const PUBLIC_KEY_LENGTH_BYTES = 32;

export interface Deposit {
  stake: bigint;
  unstakeDelaySec: number;
  withdrawTime: bigint;
}

type ReadClient = Pick<PublicClient, "readContract">;

function assertPublicKey(publicKey: Hex): void {
  if (size(publicKey) !== PUBLIC_KEY_LENGTH_BYTES) throw new FaestSdkError("PUBLIC_KEY_LENGTH", publicKey);
}

export async function accountAddress(publicClient: ReadClient, factory: Address, publicKey: Hex): Promise<Address> {
  assertPublicKey(publicKey);
  return publicClient.readContract({ address: factory, abi: faestAccountFactoryAbi, functionName: "addressOf", args: [publicKey] });
}

export async function createAccount(
  walletClient: WalletClient<Transport, Chain, Account>,
  publicClient: Pick<PublicClient, "readContract" | "waitForTransactionReceipt" | "getCode">,
  factory: Address,
  publicKey: Hex,
  value: bigint,
): Promise<Address> {
  assertPublicKey(publicKey);
  if (value < 0n) throw new FaestSdkError("VALUE_NEGATIVE", String(value));
  const account = await accountAddress(publicClient, factory, publicKey);
  const hash = await walletClient.writeContract({
    address: factory,
    abi: faestAccountFactoryAbi,
    functionName: "createAccount",
    args: [publicKey],
    value,
  });
  const receipt = await publicClient.waitForTransactionReceipt({ hash });
  if (receipt.status !== "success") throw new FaestSdkError("ACCOUNT_CREATION_FAILED", hash);
  const code = await publicClient.getCode({ address: account });
  if (code === undefined || code === "0x") throw new FaestSdkError("ACCOUNT_NOT_DEPLOYED", account);
  return account;
}

export async function stakeOf(publicClient: ReadClient, registry: Address, account: Address): Promise<Deposit> {
  const [stake, unstakeDelaySec, withdrawTime] = await publicClient.readContract({
    address: registry,
    abi: stakingRegistryAbi,
    functionName: "getDepositInfo",
    args: [account],
  });
  return { stake, unstakeDelaySec, withdrawTime };
}

export async function factoryAccountStake(publicClient: ReadClient, factory: Address): Promise<bigint> {
  return publicClient.readContract({ address: factory, abi: faestAccountFactoryAbi, functionName: "accountStake" });
}
