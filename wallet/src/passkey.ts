import { WalletError } from "./errors";
import { toBase64Url } from "./encoding";

export const PRF_SALT_LABEL = "fastfaest wallet prf v1";
export const PRF_OUTPUT_LENGTH_BYTES = 32;
const CHALLENGE_LENGTH_BYTES = 32;
const USER_ID_LENGTH_BYTES = 16;
const COSE_ALGORITHM_ES256 = -7;
const COSE_ALGORITHM_RS256 = -257;
const RELYING_PARTY_NAME = "fastfaest wallet";

export interface Passkey {
  credentialId: string;
  prfOutput: ArrayBuffer;
}

function randomBytes(length: number): Uint8Array<ArrayBuffer> {
  return crypto.getRandomValues(new Uint8Array(length));
}

async function prfSalt(): Promise<ArrayBuffer> {
  return crypto.subtle.digest("SHA-256", new TextEncoder().encode(PRF_SALT_LABEL));
}

function assertWebAuthn(): void {
  if (typeof PublicKeyCredential === "undefined") throw new WalletError("WEBAUTHN_UNSUPPORTED", "this browser has no WebAuthn");
}

function asPublicKeyCredential(credential: Credential | null): PublicKeyCredential {
  if (!(credential instanceof PublicKeyCredential)) throw new WalletError("PASSKEY_CANCELLED", "no passkey was returned");
  return credential;
}

export async function createPasskey(): Promise<string> {
  assertWebAuthn();
  const label = `fastfaest ${new Date().toISOString()}`;
  const credential = asPublicKeyCredential(await navigator.credentials.create({
    publicKey: {
      rp: { name: RELYING_PARTY_NAME },
      user: { id: randomBytes(USER_ID_LENGTH_BYTES), name: label, displayName: label },
      challenge: randomBytes(CHALLENGE_LENGTH_BYTES),
      pubKeyCredParams: [
        { type: "public-key", alg: COSE_ALGORITHM_ES256 },
        { type: "public-key", alg: COSE_ALGORITHM_RS256 },
      ],
      authenticatorSelection: { residentKey: "required", userVerification: "required" },
      extensions: { prf: {} },
    },
  }));
  if (credential.getClientExtensionResults().prf?.enabled !== true) {
    throw new WalletError("PRF_UNSUPPORTED", "this passkey provider does not support the PRF extension");
  }
  return toBase64Url(new Uint8Array(credential.rawId));
}

function prfFirst(credential: PublicKeyCredential): ArrayBuffer {
  const first = credential.getClientExtensionResults().prf?.results?.first;
  if (first === undefined) throw new WalletError("PRF_UNSUPPORTED", "the passkey returned no PRF output");
  const view = first instanceof ArrayBuffer ? new Uint8Array(first) : new Uint8Array(first.buffer, first.byteOffset, first.byteLength);
  if (view.length !== PRF_OUTPUT_LENGTH_BYTES) throw new WalletError("PRF_OUTPUT_LENGTH", `${view.length} bytes`);
  const copy = view.slice().buffer;
  view.fill(0);
  return copy;
}

export async function evaluatePasskey(credentialId: Uint8Array<ArrayBuffer> | null): Promise<Passkey> {
  assertWebAuthn();
  const credential = asPublicKeyCredential(await navigator.credentials.get({
    publicKey: {
      challenge: randomBytes(CHALLENGE_LENGTH_BYTES),
      allowCredentials: credentialId === null ? [] : [{ type: "public-key", id: credentialId }],
      userVerification: "required",
      extensions: { prf: { eval: { first: await prfSalt() } } },
    },
  }));
  return { credentialId: toBase64Url(new Uint8Array(credential.rawId)), prfOutput: prfFirst(credential) };
}
