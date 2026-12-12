import { EIP_8141_MAX_VERIFY_GAS, ERC_8421_STAKED_VERIFY_BUDGET_GAS, ERC_8421_UNSTAKED_VERIFY_BUDGET_GAS } from "../devnet";
import { VERIFY_FRAME_INDEX, type SendResult } from "../send";
import { gas, Mono, Section } from "../ui";
import { GasRuler } from "./GasRuler";

const VERIFY_GAS_ESTIMATE = 363_000;

function violation(result: SendResult): string {
  const value = result.simulation.canonicalMempoolViolation;
  if (value === null || value === undefined) return "none reported";
  return typeof value === "string" ? value : JSON.stringify(value);
}

function verifyGas(result: SendResult | null): number {
  if (result === null) return VERIFY_GAS_ESTIMATE;
  const frame = result.receipt.frames[VERIFY_FRAME_INDEX];
  if (frame === undefined) throw new Error("VERIFY frame receipt missing");
  return frame.gasUsed;
}

export function WhyAltMempool({ result }: { result: SendResult | null }) {
  const measured = verifyGas(result);
  return (
    <Section title="Why an alternative mempool">
      <p className="note">
        A FAEST signature check costs {result === null ? "about " : ""}
        {gas(measured)} gas in the <code>VERIFY</code> frame{result === null ? "" : " (measured)"}. EIP-8141 caps the
        validation prefix at {gas(EIP_8141_MAX_VERIFY_GAS)} for the canonical mempool. ERC-8421 budgets verification gas
        per entity instead: {gas(ERC_8421_UNSTAKED_VERIFY_BUDGET_GAS)} unstaked, {gas(ERC_8421_STAKED_VERIFY_BUDGET_GAS)}{" "}
        staked. Every account from the factory is staked at birth.
      </p>
      <GasRuler verifyGas={measured} />
      <div className="verdicts">
        <article className="verdict rejected">
          <span className="stamp">Rejected</span>
          <h3>Canonical mempool</h3>
          <p className="verdict-source">ethrex · eth_sendRawTransaction</p>
          {result === null ? (
            <p>VERIFY exceeds MAX_VERIFY_GAS.</p>
          ) : (
            <dl className="rows compact">
              <div className="row"><dt>Code</dt><dd><Mono value={result.canonical.code} /></dd></div>
              <div className="row"><dt>Message</dt><dd>{result.canonical.message}</dd></div>
              <div className="row"><dt>Simulated violation</dt><dd>{violation(result)}</dd></div>
            </dl>
          )}
        </article>
        <article className="verdict admitted">
          <span className="stamp">Admitted</span>
          <h3>ERC-8421 sidecar</h3>
          <p className="verdict-source">sidecar · eth_sendFrameTransaction</p>
          {result === null ? (
            <p>Staked account, VERIFY within the 1,000,000 budget.</p>
          ) : (
            <dl className="rows compact">
              <div className="row"><dt>Hash</dt><dd><Mono value={result.hash} /></dd></div>
              <div className="row"><dt>Included</dt><dd>block {result.receipt.blockNumber.toLocaleString("en-US")}</dd></div>
            </dl>
          )}
        </article>
      </div>
    </Section>
  );
}
