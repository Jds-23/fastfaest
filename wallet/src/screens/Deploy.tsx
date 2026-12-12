import type { Hex } from "viem";
import { deployAccount } from "../account";
import { addresses } from "../devnet";
import { WalletError } from "../errors";
import { DevnetOnly, ErrorNote, Ether } from "../ui";
import { useAction } from "../useAction";

export function Deploy({ publicKey, account, onDeployed }: { publicKey: Hex; account: string; onDeployed: () => void }) {
  const deploy = useAction(async () => {
    const deployed = await deployAccount(publicKey);
    if (deployed !== account) throw new WalletError("ACCOUNT_ADDRESS_MISMATCH", `${deployed} != ${account}`);
    onDeployed();
  });
  return (
    <div className="deploy">
      <DevnetOnly>
        The devnet deployer (a public throwaway key) calls <code>createAccount</code> and forwards the{" "}
        <Ether wei={addresses.accountStake} /> stake, so the account is born staked in the ERC-8421 registry.
      </DevnetOnly>
      <button type="button" className="primary" disabled={deploy.busy} onClick={() => deploy.run()}>
        {deploy.busy ? "Deploying and staking…" : "Deploy account (devnet sponsor pays 1 ETH stake)"}
      </button>
      <ErrorNote error={deploy.error} />
    </div>
  );
}
