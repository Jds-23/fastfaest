import { useState } from "react";
import { isAddress, type Hex } from "viem";
import { WalletError } from "../errors";
import { requestFaucet } from "../rpc";
import { ErrorNote, Ether, Mono } from "../ui";
import { useAction } from "../useAction";

export function Faucet() {
  const [recipient, setRecipient] = useState("");
  const [grant, setGrant] = useState<{ hash: Hex; amountWei: bigint } | null>(null);
  const action = useAction(async () => {
    if (!isAddress(recipient)) throw new WalletError("ADDRESS_INVALID", "enter a 0x address");
    const result = await requestFaucet(recipient);
    setGrant({ hash: result.transactionHash, amountWei: result.amountWei });
  });
  return (
    <div className="faucet">
      <p className="note">
        The sidecar faucet sends 1 ETH by plain transfer. A FaestAccount has no <code>receive</code>, so a plain
        transfer to it reverts: fund an externally owned address here, for example a recipient you send to.
        Sponsored sends need no ETH in the account.
      </p>
      <form
        className="inline-form"
        onSubmit={(event) => {
          event.preventDefault();
          void action.run();
        }}
      >
        <input value={recipient} onChange={(event) => setRecipient(event.target.value.trim())} placeholder="0x… address" spellCheck={false} />
        <button type="submit" className="secondary" disabled={action.busy}>
          {action.busy ? "Requesting…" : "Faucet 1 ETH"}
        </button>
      </form>
      {grant !== null && (
        <p className="note">
          Submitted <Ether wei={grant.amountWei} />: <Mono value={grant.hash} />
        </p>
      )}
      <ErrorNote error={action.error} />
    </div>
  );
}
