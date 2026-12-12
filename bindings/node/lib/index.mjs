import { readFileSync } from "node:fs";
import * as wasm from "./generated/fastfaest.js";

wasm.initSync({ module: readFileSync(new URL("./generated/fastfaest_bg.wasm", import.meta.url)) });

export const PUBLIC_KEY_LENGTH_BYTES = wasm.publicKeyLengthBytes();
export const SECRET_KEY_LENGTH_BYTES = wasm.secretKeyLengthBytes();
export const SIGNATURE_LENGTH_BYTES = wasm.signatureLengthBytes();
export const RANDOMNESS_LENGTH_BYTES = wasm.randomnessLengthBytes();

export function keygen() {
  return splitKeyPair(wasm.keygen());
}

export function keyPairFromSecretKey(secretKey) {
  return splitKeyPair(wasm.keyPairFromSecretKey(secretKey));
}

function splitKeyPair(keys) {
  if (keys.length !== PUBLIC_KEY_LENGTH_BYTES + SECRET_KEY_LENGTH_BYTES) {
    throw new Error("key pair has wrong length");
  }
  return {
    publicKey: keys.slice(0, PUBLIC_KEY_LENGTH_BYTES),
    secretKey: keys.slice(PUBLIC_KEY_LENGTH_BYTES),
  };
}

export function sign(secretKey, message) {
  return wasm.sign(secretKey, message);
}

export function signWithRandomness(secretKey, message, randomness) {
  return wasm.signWithRandomness(secretKey, message, randomness);
}

export function verify(publicKey, message, signature) {
  return wasm.verify(publicKey, message, signature);
}
