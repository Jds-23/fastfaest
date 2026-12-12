import { useState, type ReactNode } from "react";
import { formatEther } from "viem";

const COPIED_FEEDBACK_MS = 1_200;

export function Mono({ value, copy = false }: { value: string; copy?: boolean }) {
  const [copied, setCopied] = useState(false);
  if (!copy) return <code className="mono">{value}</code>;
  const onCopy = async () => {
    await navigator.clipboard.writeText(value);
    setCopied(true);
    setTimeout(() => setCopied(false), COPIED_FEEDBACK_MS);
  };
  return (
    <button type="button" className="mono mono-copy" onClick={onCopy} title="Copy">
      {value}
      <span className="mono-copy-hint">{copied ? "copied" : "copy"}</span>
    </button>
  );
}

export function Row({ label, children }: { label: string; children: ReactNode }) {
  return (
    <div className="row">
      <dt>{label}</dt>
      <dd>{children}</dd>
    </div>
  );
}

export function ErrorNote({ error }: { error: string | null }) {
  if (error === null) return null;
  return (
    <p className="error" role="alert">
      {error}
    </p>
  );
}

export function DevnetOnly({ children }: { children: ReactNode }) {
  return (
    <p className="devnet-only">
      <span className="devnet-only-tag">devnet only</span>
      {children}
    </p>
  );
}

export function Ether({ wei }: { wei: bigint }) {
  return (
    <span className="ether">
      {formatEther(wei)} <small>ETH</small>
    </span>
  );
}

export function gas(value: number): string {
  return value.toLocaleString("en-US");
}

export function Section({ title, aside, children }: { title: string; aside?: ReactNode; children: ReactNode }) {
  return (
    <section className="section">
      <header className="section-header">
        <h2>{title}</h2>
        {aside}
      </header>
      {children}
    </section>
  );
}
