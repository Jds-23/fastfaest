import type { CSSProperties } from "react";
import { EIP_8141_MAX_VERIFY_GAS, ERC_8421_STAKED_VERIFY_BUDGET_GAS } from "../devnet";
import { gas } from "../ui";

const RULER_MAX_GAS = 1_100_000;
const PERCENT = 100;

function at(value: number): CSSProperties {
  if (value < 0 || value > RULER_MAX_GAS) throw new Error(`gas ${value} outside the ruler`);
  return { "--at": `${(value / RULER_MAX_GAS) * PERCENT}%` } as CSSProperties;
}

export function GasRuler({ verifyGas }: { verifyGas: number }) {
  return (
    <figure className="ruler" aria-label={`VERIFY frame ${gas(verifyGas)} gas`}>
      <div className="ruler-track">
        <div className="ruler-bar" style={at(verifyGas)}>
          <span>FAEST VERIFY {gas(verifyGas)}</span>
        </div>
        <div className="ruler-mark canonical" style={at(EIP_8141_MAX_VERIFY_GAS)}>
          <span>EIP-8141 MAX_VERIFY_GAS {gas(EIP_8141_MAX_VERIFY_GAS)}</span>
        </div>
        <div className="ruler-mark alternative" style={at(ERC_8421_STAKED_VERIFY_BUDGET_GAS)}>
          <span>ERC-8421 staked budget {gas(ERC_8421_STAKED_VERIFY_BUDGET_GAS)}</span>
        </div>
      </div>
      <figcaption>Verification gas, 0 to {gas(RULER_MAX_GAS)}</figcaption>
    </figure>
  );
}
