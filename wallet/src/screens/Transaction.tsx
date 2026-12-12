import { TRANSACTION_STATUS_SUCCESS } from "@fastfaest/sdk";
import { explorerTransactionUrl } from "../devnet";
import { SPONSORED_FRAME_LABELS, SPONSORED_FRAME_TARGETS, VERIFY_FRAME_INDEX, type SendResult } from "../send";
import { Ether, gas, Mono, Row, Section } from "../ui";
import { WhyAltMempool } from "./WhyAltMempool";

function FrameTable({ result }: { result: SendResult }) {
  return (
    <table className="frames">
      <thead>
        <tr>
          <th>#</th>
          <th>Mode</th>
          <th>Target</th>
          <th className="numeric">Gas used</th>
          <th>Status</th>
        </tr>
      </thead>
      <tbody>
        {result.receipt.frames.map((frame) => (
          <tr key={frame.index} className={frame.index === VERIFY_FRAME_INDEX ? "highlight" : undefined}>
            <td>{frame.index}</td>
            <td>{SPONSORED_FRAME_LABELS[frame.index]}</td>
            <td>{SPONSORED_FRAME_TARGETS[frame.index]}</td>
            <td className="numeric">{gas(frame.gasUsed)}</td>
            <td>
              <span className={frame.succeeded ? "badge good" : "badge bad"}>{frame.succeeded ? "success" : `failed (${frame.status})`}</span>
            </td>
          </tr>
        ))}
      </tbody>
    </table>
  );
}

export function Transaction({ result }: { result: SendResult }) {
  const verify = result.receipt.frames[VERIFY_FRAME_INDEX];
  if (verify === undefined) throw new Error("VERIFY frame receipt missing");
  return (
    <div className="screen">
      <Section
        title="Transaction"
        aside={
          <a className="link" href={explorerTransactionUrl(result.hash)} target="_blank" rel="noreferrer">
            Open in devnet explorer
          </a>
        }
      >
        <dl className="rows">
          <Row label="Hash"><Mono value={result.hash} copy /></Row>
          <Row label="Signature hash"><Mono value={result.sigHash} /></Row>
          <Row label="Status">{result.receipt.status === TRANSACTION_STATUS_SUCCESS ? "success" : `failed (${result.receipt.status})`}</Row>
          <Row label="Block">{result.receipt.blockNumber.toLocaleString("en-US")}</Row>
          <Row label="Recipient"><Mono value={result.request.recipient} /></Row>
          <Row label="Value"><Ether wei={result.request.valueWei} /></Row>
          <Row label="Payer"><Mono value={result.receipt.payer} /></Row>
          <Row label="VERIFY gas"><strong>{gas(verify.gasUsed)}</strong></Row>
          <Row label="Total gas">{gas(result.receipt.gasUsed)}</Row>
        </dl>
        <FrameTable result={result} />
      </Section>
      <WhyAltMempool result={result} />
    </div>
  );
}
