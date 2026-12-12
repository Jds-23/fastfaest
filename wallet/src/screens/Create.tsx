import { useState } from "react";
import type { Address, Hex } from "viem";
import { counterfactualAddress } from "../account";
import { createPasskey, evaluatePasskey } from "../passkey";
import { deriveKey } from "../signer";
import { writeWallet, type StoredWallet } from "../storage";
import { ErrorNote, Mono, Row } from "../ui";
import { useAction } from "../useAction";
import { fromBase64Url } from "../encoding";
import { Deploy } from "./Deploy";

async function derive(credentialId: string | null): Promise<StoredWallet> {
  const passkey = await evaluatePasskey(credentialId === null ? null : fromBase64Url(credentialId));
  const publicKey: Hex = await deriveKey(passkey.prfOutput);
  const account: Address = await counterfactualAddress(publicKey);
  const wallet = { credentialId: passkey.credentialId, publicKey, account };
  writeWallet(wallet);
  return wallet;
}

export function Create({ onReady }: { onReady: (wallet: StoredWallet) => void }) {
  const [wallet, setWallet] = useState<StoredWallet | null>(null);
  const create = useAction(async () => setWallet(await derive(await createPasskey())));
  const restore = useAction(async () => setWallet(await derive(null)));
  const busy = create.busy || restore.busy;
  return (
    <div className="screen">
      <p className="lede">
        One passkey, one post-quantum key. Your passkey's PRF output is stretched with HKDF into a FAEST EM-128f
        secret key inside a Web Worker. Nothing secret is ever written to disk.
      </p>
      <ol className="steps-large">
        <li className={wallet === null ? "current" : "done"}>
          <h3>Create a passkey</h3>
          {wallet === null ? (
            <div className="actions">
              <button type="button" className="primary" disabled={busy} onClick={() => create.run()}>
                {create.busy ? "Waiting for passkey…" : "Create passkey"}
              </button>
              <button type="button" className="ghost" disabled={busy} onClick={() => restore.run()}>
                I already have one
              </button>
            </div>
          ) : (
            <dl className="rows">
              <Row label="FAEST public key"><Mono value={wallet.publicKey} /></Row>
              <Row label="Counterfactual address"><Mono value={wallet.account} copy /></Row>
            </dl>
          )}
          <ErrorNote error={create.error ?? restore.error} />
        </li>
        <li className={wallet === null ? "pending" : "current"}>
          <h3>Deploy the account</h3>
          {wallet !== null && <Deploy publicKey={wallet.publicKey} account={wallet.account} onDeployed={() => onReady(wallet)} />}
        </li>
      </ol>
    </div>
  );
}
