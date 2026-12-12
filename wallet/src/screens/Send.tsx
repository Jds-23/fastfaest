import { useState } from "react";
import { isAddress, parseEther } from "viem";
import { generatePrivateKey, privateKeyToAccount } from "viem/accounts";
import { WalletError } from "../errors";
import { SEND_STEPS, sendSponsored, type SendResult, type SendStep } from "../send";
import type { StoredWallet } from "../storage";
import { ErrorNote } from "../ui";
import { useAction } from "../useAction";

const STEP_LABELS: Record<SendStep, string> = {
  sign: "Sign with FAEST in the worker (5,060-byte signature)",
  simulate: "Simulate on ethrex",
  canonical: "Submit to the canonical mempool (expected rejection)",
  sidecar: "Submit to the ERC-8421 sidecar",
  receipt: "Wait for inclusion",
};

const DEFAULT_VALUE_ETH = "0";

function parseValue(text: string): bigint {
  if (!/^[0-9]+(\.[0-9]+)?$/.test(text)) throw new WalletError("VALUE_INVALID", "enter an amount like 0 or 0.01");
  return parseEther(text);
}

function Progress({ step, failed }: { step: SendStep | null; failed: boolean }) {
  const current = step === null ? -1 : SEND_STEPS.indexOf(step);
  return (
    <ol className="progress">
      {SEND_STEPS.map((name, index) => {
        const status = index < current ? "done" : index === current ? (failed ? "failed" : "active") : "pending";
        return (
          <li key={name} className={status}>
            {STEP_LABELS[name]}
          </li>
        );
      })}
    </ol>
  );
}

export function Send({ wallet, onSent }: { wallet: StoredWallet; onSent: (result: SendResult) => void }) {
  const [recipient, setRecipient] = useState("");
  const [value, setValue] = useState(DEFAULT_VALUE_ETH);
  const [step, setStep] = useState<SendStep | null>(null);
  const send = useAction(async () => {
    if (!isAddress(recipient)) throw new WalletError("ADDRESS_INVALID", "enter a 0x recipient");
    onSent(await sendSponsored({ account: wallet.account, recipient, valueWei: parseValue(value) }, setStep));
  });
  return (
    <div className="screen">
      <p className="lede">
        The <strong>SponsorPaymaster</strong> pays gas in a <code>VERIFY(PAYMENT)</code> frame, so the account needs no ETH.
        A zero-value call is the default.
      </p>
      <form
        className="send-form"
        onSubmit={(event) => {
          event.preventDefault();
          void send.run();
        }}
      >
        <label>
          Recipient
          <span className="inline-form">
            <input value={recipient} onChange={(event) => setRecipient(event.target.value.trim())} placeholder="0x…" spellCheck={false} />
            <button type="button" className="ghost" onClick={() => setRecipient(privateKeyToAccount(generatePrivateKey()).address)}>
              Fresh address
            </button>
          </span>
        </label>
        <label>
          Value (ETH)
          <input value={value} onChange={(event) => setValue(event.target.value.trim())} inputMode="decimal" />
        </label>
        <button type="submit" className="primary" disabled={send.busy}>
          {send.busy ? "Sending…" : "Sign and send"}
        </button>
      </form>
      {step !== null && <Progress step={step} failed={send.error !== null} />}
      <ErrorNote error={send.error} />
    </div>
  );
}
