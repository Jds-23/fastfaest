import { useCallback, useEffect, useState } from "react";
import { accountState, type AccountState } from "../account";
import { addresses } from "../devnet";
import type { StoredWallet } from "../storage";
import { ErrorNote, Ether, Mono, Row, Section } from "../ui";
import { useAction } from "../useAction";
import { Deploy } from "./Deploy";
import { Faucet } from "./Faucet";

const SECONDS_PER_HOUR = 3_600;

function StakeRows({ state }: { state: AccountState }) {
  const staked = state.deposit.stake >= addresses.accountStake;
  return (
    <>
      <Row label="ERC-8421 stake">
        <Ether wei={state.deposit.stake} /> <span className={staked ? "badge good" : "badge bad"}>{staked ? "staked" : "below minimum"}</span>
      </Row>
      <Row label="Unstake delay">
        {state.deposit.unstakeDelaySec.toLocaleString("en-US")} s <small>({state.deposit.unstakeDelaySec / SECONDS_PER_HOUR} h)</small>
      </Row>
      <Row label="Withdraw time">{state.deposit.withdrawTime === 0n ? "locked (no unstake requested)" : state.deposit.withdrawTime.toString()}</Row>
    </>
  );
}

export function Dashboard({ wallet, onSend }: { wallet: StoredWallet; onSend: () => void }) {
  const [state, setState] = useState<AccountState | null>(null);
  const refresh = useAction(useCallback(async () => setState(await accountState(wallet.account)), [wallet.account]));
  const { run } = refresh;
  useEffect(() => {
    void run();
  }, [run]);
  return (
    <div className="screen">
      <div className="balance">
        <span className="balance-label">Balance</span>
        <span className="balance-value">{state === null ? "…" : <Ether wei={state.balance} />}</span>
        <button type="button" className="primary" disabled={state === null || !state.deployed} onClick={onSend}>
          Send sponsored
        </button>
      </div>
      <Section title="Account" aside={<button type="button" className="ghost" disabled={refresh.busy} onClick={() => run()}>Refresh</button>}>
        <dl className="rows">
          <Row label="Address"><Mono value={wallet.account} copy /></Row>
          <Row label="FAEST public key"><Mono value={wallet.publicKey} /></Row>
          {state !== null && <Row label="Deployed">{state.deployed ? "yes" : "no"}</Row>}
          {state !== null && state.deployed && <StakeRows state={state} />}
        </dl>
        {state !== null && !state.deployed && <Deploy publicKey={wallet.publicKey} account={wallet.account} onDeployed={() => run()} />}
        <ErrorNote error={refresh.error} />
      </Section>
      <Section title="Faucet">
        <Faucet />
      </Section>
    </div>
  );
}
