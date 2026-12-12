import { init, keyPairFromSecretKey, sign, PUBLIC_KEY_LENGTH_BYTES, SECRET_KEY_LENGTH_BYTES, SIGNATURE_LENGTH_BYTES } from "fastfaest/web";
import type { SignerRequest, SignerResponse } from "./protocol";

const HKDF_SALT_LABEL = "fastfaest wallet hkdf salt v1";
const HKDF_INFO_LABEL = "fastfaest wallet faest em-128f secret key v1";
const PRF_OUTPUT_LENGTH_BYTES = 32;
const SIG_HASH_LENGTH_BYTES = 32;
const BITS_PER_BYTE = 8;
const KEY_DERIVATION_ATTEMPTS_MAX = 64;
const SECRET_KEY_INVALID_MESSAGE = "secret key invalid";

class SignerError extends Error {
  readonly code: string;

  constructor(code: string, message: string) {
    super(message);
    this.code = code;
  }
}

const ready = init();
let secretKey: Uint8Array | null = null;
const encoder = new TextEncoder();

function hkdfInfo(attempt: number): Uint8Array<ArrayBuffer> {
  const label = encoder.encode(HKDF_INFO_LABEL);
  const info = new Uint8Array(label.length + 1);
  info.set(label);
  info[label.length] = attempt;
  return info;
}

async function deriveCandidate(key: CryptoKey, attempt: number): Promise<Uint8Array> {
  const bits = await crypto.subtle.deriveBits(
    { name: "HKDF", hash: "SHA-256", salt: encoder.encode(HKDF_SALT_LABEL), info: hkdfInfo(attempt) },
    key,
    SECRET_KEY_LENGTH_BYTES * BITS_PER_BYTE,
  );
  return new Uint8Array(bits);
}

function isSecretKeyInvalid(error: unknown): boolean {
  return error instanceof Error && error.message === SECRET_KEY_INVALID_MESSAGE;
}

async function derive(prfOutput: ArrayBuffer): Promise<Uint8Array> {
  await ready;
  const prf = new Uint8Array(prfOutput);
  if (prf.length !== PRF_OUTPUT_LENGTH_BYTES) throw new SignerError("PRF_OUTPUT_LENGTH", `${prf.length} bytes`);
  const key = await crypto.subtle.importKey("raw", prf, "HKDF", false, ["deriveBits"]);
  prf.fill(0);
  for (let attempt = 0; attempt < KEY_DERIVATION_ATTEMPTS_MAX; attempt++) {
    const candidate = await deriveCandidate(key, attempt);
    try {
      const keyPair = keyPairFromSecretKey(candidate);
      candidate.fill(0);
      if (keyPair.publicKey.length !== PUBLIC_KEY_LENGTH_BYTES) throw new SignerError("PUBLIC_KEY_LENGTH", `${keyPair.publicKey.length} bytes`);
      secretKey = keyPair.secretKey;
      return keyPair.publicKey;
    } catch (error) {
      candidate.fill(0);
      if (!isSecretKeyInvalid(error)) throw error;
    }
  }
  throw new SignerError("KEY_DERIVATION_EXHAUSTED", `no valid secret key in ${KEY_DERIVATION_ATTEMPTS_MAX} attempts`);
}

async function signHash(sigHash: Uint8Array): Promise<Uint8Array> {
  await ready;
  if (secretKey === null) throw new SignerError("SIGNER_LOCKED", "unlock the wallet first");
  if (sigHash.length !== SIG_HASH_LENGTH_BYTES) throw new SignerError("SIG_HASH_LENGTH", `${sigHash.length} bytes`);
  const signature = sign(secretKey, sigHash);
  if (signature.length !== SIGNATURE_LENGTH_BYTES) throw new SignerError("SIGNATURE_LENGTH", `${signature.length} bytes`);
  return signature;
}

function forget(): void {
  if (secretKey !== null) secretKey.fill(0);
  secretKey = null;
}

async function handle(request: SignerRequest): Promise<SignerResponse> {
  if (request.type === "derive") return { id: request.id, type: "derived", publicKey: await derive(request.prfOutput) };
  if (request.type === "sign") return { id: request.id, type: "signed", signature: await signHash(request.sigHash) };
  forget();
  return { id: request.id, type: "forgotten" };
}

function failure(id: number, error: unknown): SignerResponse {
  if (error instanceof SignerError) return { id, type: "error", code: error.code, message: error.message };
  return { id, type: "error", code: "SIGNER_FAILED", message: error instanceof Error ? error.message : String(error) };
}

self.addEventListener("message", (event: MessageEvent<SignerRequest>) => {
  const request = event.data;
  handle(request).then(
    (response) => self.postMessage(response),
    (error: unknown) => self.postMessage(failure(request.id, error)),
  );
});
