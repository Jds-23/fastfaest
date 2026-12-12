import { type Address, type Hex } from "viem";
import { accountAddress, createAccount, stakeOf, type Deposit } from "@fastfaest/sdk";
import { addresses, deployerClient, publicClient } from "./devnet";
import { WalletError } from "./errors";

export interface AccountState {
  balance: bigint;
  deployed: boolean;
  deposit: Deposit;
}

export function counterfactualAddress(publicKey: Hex): Promise<Address> {
  return accountAddress(publicClient, addresses.faestAccountFactory, publicKey);
}

async function isDeployed(account: Address): Promise<boolean> {
  const code = await publicClient.getCode({ address: account });
  return code !== undefined && code !== "0x";
}

async function assertDevnetChain(): Promise<void> {
  const chainId = await publicClient.getChainId();
  if (chainId !== addresses.chainId) throw new WalletError("CHAIN_MISMATCH", `node ${chainId}, addresses.json ${addresses.chainId}`);
}

export async function deployAccount(publicKey: Hex): Promise<Address> {
  await assertDevnetChain();
  const predicted = await counterfactualAddress(publicKey);
  const account = (await isDeployed(predicted))
    ? predicted
    : await createAccount(deployerClient, publicClient, addresses.faestAccountFactory, publicKey, addresses.accountStake);
  if (account !== predicted) throw new WalletError("ACCOUNT_ADDRESS_MISMATCH", `${account} != ${predicted}`);
  const { stake } = await stakeOf(publicClient, addresses.stakingRegistry, account);
  if (stake < addresses.accountStake) throw new WalletError("ACCOUNT_NOT_STAKED", `${account} stake ${stake}`);
  return account;
}

export async function accountState(account: Address): Promise<AccountState> {
  const [balance, deployed, deposit] = await Promise.all([
    publicClient.getBalance({ address: account }),
    isDeployed(account),
    stakeOf(publicClient, addresses.stakingRegistry, account),
  ]);
  return { balance, deployed, deposit };
}
