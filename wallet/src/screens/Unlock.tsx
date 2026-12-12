import { evaluatePasskey } from "../passkey";
import { deriveKey, forgetKey } from "../signer";
import { clearWallet, type StoredWallet } from "../storage";
import { WalletError } from "../errors";
import { fromBase64Url } from "../encoding";
import { ErrorNote, Mono, Row } from "../ui";
import { useAction } from "../useAction";

async function unlock(wallet: StoredWallet): Promise<void> {
  const passkey = await evaluatePasskey(fromBase64Url(wallet.credentialId));
  if (passkey.credentialId !== wallet.credentialId) throw new WalletError("CREDENTIAL_MISMATCH", passkey.credentialId);
  const publicKey = await deriveKey(passkey.prfOutput);
  if (publicKey !== wallet.publicKey) {
    await forgetKey();
    throw new WalletError("PUBLIC_KEY_MISMATCH", "this passkey derives a different FAEST key");
  }
}

export function Unlock({ wallet, onUnlocked, onForgotten }: { wallet: StoredWallet; onUnlocked: () => void; onForgotten: () => void }) {
  const action = useAction(async () => {
    await unlock(wallet);
    onUnlocked();
  });
  const forget = () => {
    clearWallet();
    onForgotten();
  };
  return (
    <div className="screen">
      <p className="lede">Locked. The secret key lives only in worker memory, so every visit starts with your passkey.</p>
      <dl className="rows">
        <Row label="Account"><Mono value={wallet.account} /></Row>
      </dl>
      <div className="actions">
        <button type="button" className="primary" disabled={action.busy} onClick={() => action.run()}>
          {action.busy ? "Waiting for passkey…" : "Unlock with passkey"}
        </button>
        <button type="button" className="ghost" onClick={forget}>Forget this wallet</button>
      </div>
      <ErrorNote error={action.error} />
    </div>
  );
}
