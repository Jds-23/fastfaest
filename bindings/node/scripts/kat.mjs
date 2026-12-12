import { readFileSync } from "node:fs";
import { signWithRandomness, verify } from "../lib/index.mjs";

const FLIPPED_BIT = 1;
const fixtures = JSON.parse(
  readFileSync(new URL("../../../vectors/fixtures/em128f.json", import.meta.url), "utf8"),
);
const bytes = (hex) => Uint8Array.from(Buffer.from(hex, "hex"));
const equal = (left, right) => Buffer.from(left).equals(Buffer.from(right));

let mismatchCount = 0;
for (const fixture of fixtures) {
  const publicKey = bytes(fixture.publicKey);
  const message = bytes(fixture.message);
  const signature = bytes(fixture.signature);
  const signed = signWithRandomness(bytes(fixture.secretKey), message, bytes(fixture.randomness));
  const tampered = signature.slice();
  tampered[tampered.length >> 1] ^= FLIPPED_BIT;
  const matches =
    equal(signed, signature) &&
    verify(publicKey, message, signature) &&
    !verify(publicKey, message, tampered) &&
    !verify(publicKey, message, signature.subarray(1));
  if (!matches) {
    console.error(`WASM KAT count ${fixture.count} mismatch`);
    mismatchCount += 1;
  }
}
console.log(`WASM KAT faest_em_128f: ${fixtures.length - mismatchCount} of ${fixtures.length} fixtures byte-exact`);
process.exit(mismatchCount === 0 ? 0 : 1);
