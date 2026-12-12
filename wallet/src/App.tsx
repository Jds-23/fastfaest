import { useState } from "react";
import { addresses, ETHREX_RPC_URL, SIDECAR_RPC_URL } from "./devnet";
import { errorMessage } from "./errors";
import type { SendResult } from "./send";
import { forgetKey } from "./signer";
import { clearWallet, readWallet, type StoredWallet } from "./storage";
import { Create } from "./screens/Create";
import { Dashboard } from "./screens/Dashboard";
import { Send } from "./screens/Send";
import { Transaction } from "./screens/Transaction";
import { Unlock } from "./screens/Unlock";
import { WhyAltMempool } from "./screens/WhyAltMempool";

type Screen = "dashboard" | "send" | "transaction" | "why";

const SCREEN_TITLES: Record<Screen, string> = {
  dashboard: "Dashboard",
  send: "Send",
  transaction: "Last transaction",
  why: "Why alt mempool",
};

function loadWallet(): { wallet: StoredWallet | null; error: string | null } {
  try {
    return { wallet: readWallet(), error: null };
  } catch (error) {
    return { wallet: null, error: errorMessage(error) };
  }
}

function clearAndReload(): void {
  clearWallet();
  window.location.reload();
}

export function App() {
  const [initial] = useState(loadWallet);
  const [wallet, setWallet] = useState(initial.wallet);
  const [unlocked, setUnlocked] = useState(false);
  const [screen, setScreen] = useState<Screen>("dashboard");
  const [result, setResult] = useState<SendResult | null>(null);
  const lock = async () => {
    await forgetKey();
    setUnlocked(false);
  };
  const ready = (created: StoredWallet) => {
    setWallet(created);
    setUnlocked(true);
    setScreen("dashboard");
  };
  const sent = (sendResult: SendResult) => {
    setResult(sendResult);
    setScreen("transaction");
  };
  const title = wallet === null ? "New wallet" : !unlocked ? "Unlock" : SCREEN_TITLES[screen];
  return (
    <div className="shell">
      <aside className="rail">
        <h1 className="brand">fast<span>faest</span></h1>
        <p className="brand-sub">post-quantum passkey wallet</p>
        {wallet !== null && unlocked && (
          <nav className="nav">
            {(Object.keys(SCREEN_TITLES) as Screen[]).map((name) => (
              <button
                key={name}
                type="button"
                className={name === screen ? "nav-item current" : "nav-item"}
                disabled={name === "transaction" && result === null}
                onClick={() => setScreen(name)}
              >
                {SCREEN_TITLES[name]}
              </button>
            ))}
            <button type="button" className="nav-item lock" onClick={() => void lock()}>Lock</button>
          </nav>
        )}
        <dl className="network">
          <dt>chain</dt><dd>{addresses.chainId}</dd>
          <dt>ethrex</dt><dd>{ETHREX_RPC_URL}</dd>
          <dt>sidecar</dt><dd>{SIDECAR_RPC_URL}</dd>
        </dl>
      </aside>
      <main className="main">
        <h2 className="screen-title">{title}</h2>
        {initial.error !== null && wallet === null && (
          <p className="error" role="alert">
            Stored wallet ignored: {initial.error}{" "}
            <button type="button" className="ghost" onClick={clearAndReload}>Clear it</button>
          </p>
        )}
        {wallet === null && <Create onReady={ready} />}
        {wallet !== null && !unlocked && <Unlock wallet={wallet} onUnlocked={() => setUnlocked(true)} onForgotten={() => setWallet(null)} />}
        {wallet !== null && unlocked && screen === "dashboard" && <Dashboard wallet={wallet} onSend={() => setScreen("send")} />}
        {wallet !== null && unlocked && screen === "send" && <Send wallet={wallet} onSent={sent} />}
        {wallet !== null && unlocked && screen === "transaction" && result !== null && <Transaction result={result} />}
        {wallet !== null && unlocked && screen === "why" && <div className="screen"><WhyAltMempool result={result} /></div>}
      </main>
    </div>
  );
}
