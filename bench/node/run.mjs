import { writeFileSync } from "node:fs";
import { arch, cpus, platform } from "node:os";
import { performance } from "node:perf_hooks";
import { keygen, signWithRandomness, verify, RANDOMNESS_LENGTH_BYTES } from "../../bindings/node/lib/index.mjs";

const KEYGEN_RUNS = 1001;
const SIGN_RUNS = 101;
const VERIFY_RUNS = 101;
const WARMUP_RUNS = 5;
const MESSAGE_LENGTH_BYTES = 32;
const MESSAGE_BYTE = 0x5a;
const MICROSECONDS_PER_MILLISECOND = 1000;
const DECIMALS = 1;

function medianMicroseconds(runs, operation) {
  if (runs % 2 !== 1) throw new Error("runs must be odd");
  for (let run = 0; run < WARMUP_RUNS; run += 1) operation();
  const samples = [];
  for (let run = 0; run < runs; run += 1) {
    const start = performance.now();
    operation();
    samples.push((performance.now() - start) * MICROSECONDS_PER_MILLISECOND);
  }
  samples.sort((left, right) => left - right);
  return Number(samples[runs >> 1].toFixed(DECIMALS));
}

const message = new Uint8Array(MESSAGE_LENGTH_BYTES).fill(MESSAGE_BYTE);
const randomness = crypto.getRandomValues(new Uint8Array(RANDOMNESS_LENGTH_BYTES));
const { publicKey, secretKey } = keygen();
const signature = signWithRandomness(secretKey, message, randomness);
if (!verify(publicKey, message, signature)) throw new Error("signature does not verify");

const result = {
  implementation: "WebAssembly (Node.js)",
  parameter_set: "FAEST-EM-128f",
  node: process.version,
  os: platform(),
  arch: arch(),
  cpu: cpus()[0].model,
  message_bytes: MESSAGE_LENGTH_BYTES,
  keygen_runs: KEYGEN_RUNS,
  sign_runs: SIGN_RUNS,
  verify_runs: VERIFY_RUNS,
  keygen_us_median: medianMicroseconds(KEYGEN_RUNS, () => keygen()),
  sign_us_median: medianMicroseconds(SIGN_RUNS, () => signWithRandomness(secretKey, message, randomness)),
  verify_us_median: medianMicroseconds(VERIFY_RUNS, () => {
    if (!verify(publicKey, message, signature)) throw new Error("signature does not verify");
  }),
};
const json = `${JSON.stringify(result, null, 1)}\n`;
writeFileSync(new URL("../results/wasm.json", import.meta.url), json);
process.stdout.write(json);
