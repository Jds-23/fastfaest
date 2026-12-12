import initWasm, * as wasm from "./generated/fastfaest.js";

export let PUBLIC_KEY_LENGTH_BYTES = 0;
export let SECRET_KEY_LENGTH_BYTES = 0;
export let SIGNATURE_LENGTH_BYTES = 0;
export let RANDOMNESS_LENGTH_BYTES = 0;

let initialized = false;

export async function init() {
  await initWasm({ module_or_path: new URL("./generated/fastfaest_bg.wasm", import.meta.url) });
  PUBLIC_KEY_LENGTH_BYTES = wasm.publicKeyLengthBytes();
  SECRET_KEY_LENGTH_BYTES = wasm.secretKeyLengthBytes();
  SIGNATURE_LENGTH_BYTES = wasm.signatureLengthBytes();
  RANDOMNESS_LENGTH_BYTES = wasm.randomnessLengthBytes();
  initialized = true;
}

function assertInitialized() {
  if (!initialized) {
    throw new Error("fastfaest/web: call init() first");
  }
}

export function keygen() {
  assertInitialized();
  return splitKeyPair(wasm.keygen());
}

export function keyPairFromSecretKey(secretKey) {
  assertInitialized();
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
  assertInitialized();
  return wasm.sign(secretKey, message);
}

export function signWithRandomness(secretKey, message, randomness) {
  assertInitialized();
  return wasm.signWithRandomness(secretKey, message, randomness);
}

export function verify(publicKey, message, signature) {
  assertInitialized();
  return wasm.verify(publicKey, message, signature);
}
