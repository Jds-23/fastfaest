# @fastfaest/sdk

TypeScript and viem SDK for EIP-8141 frame transactions signed with FAEST EM-128f
from a `FaestAccount`. It builds `VERIFY` + `SENDER` frames (with an optional
paymaster `VERIFY(PAYMENT)` frame), computes the signature hash, puts the
5,060-byte FAEST signature in signature entry 0 (scheme `ARBITRARY`), submits to
the ERC-8421 sidecar (`eth_sendFrameTransaction`) and polls ethrex for the
receipt with per-frame status.

The SDK does not sign: pass a `Signer`, `(sigHash: Uint8Array) => Uint8Array`,
so it runs in Node.js and in the browser. In Node.js the `fastfaest` binding
signs.

## Build

```sh
npm ci
npm run build
```

## Use

```js
import { createPublicClient, http } from "viem";
import {
  assertFramesSucceeded,
  buildSignedTransaction,
  executeData,
  selfPayFrames,
  sendFrameTransaction,
  submitCanonical,
  waitForFrameReceipt,
} from "@fastfaest/sdk";
import { sign } from "fastfaest";

const publicClient = createPublicClient({ transport: http(ethrexUrl) });
const frames = selfPayFrames({
  senderData: executeData(recipient, value, "0x"),
  senderExecutionGas: 300_000n,
  senderStateGas: 200_000n,
});
const { transaction } = await buildSignedTransaction({
  publicClient,
  chainId: 1337,
  account,
  frames,
  sign: (sigHash) => sign(secretKey, sigHash),
  maxFeePerGas: 1_000_000_000n,
});
console.log(await submitCanonical(ethrexUrl, transaction));
const hash = await sendFrameTransaction(sidecarUrl, transaction);
const receipt = await waitForFrameReceipt(ethrexUrl, hash);
assertFramesSucceeded(receipt);
```

`sponsoredFrames({ paymaster, ... })` adds a paymaster `VERIFY(PAYMENT)` frame.
`executeBatchData(calls)` encodes up to 32 calls. `accountAddress`,
`createAccount` and `stakeOf` read and use `FaestAccountFactory` and the staking
registry. Errors on bad input or results are `FaestSdkError` with a `code`;
JSON-RPC failures are `RpcError`. `submitCanonical` does not throw on rejection:
it returns `{ accepted, code, message }` or `{ accepted, hash }`.

[devnet/e2e/run.mjs](../devnet/e2e/run.mjs) runs both a self-paid and a
sponsored transaction against the local devnet.
