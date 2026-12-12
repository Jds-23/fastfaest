import { keygen, keyPairFromSecretKey, sign, verify, SIGNATURE_LENGTH_BYTES } from "../lib/index.mjs";

const message = new TextEncoder().encode("message");
const { publicKey, secretKey } = keygen();
const derived = keyPairFromSecretKey(secretKey);
if (!derived.publicKey.every((byte, index) => byte === publicKey[index])) throw new Error("derived public key differs");
const signature = sign(secretKey, message);
if (signature.length !== SIGNATURE_LENGTH_BYTES) throw new Error("signature length");
if (!verify(publicKey, message, signature)) throw new Error("signature does not verify");
if (verify(publicKey, new TextEncoder().encode("other"), signature)) throw new Error("wrong message verifies");
console.log(`FAEST-EM-128f: signed and verified, ${signature.length}-byte signature`);
