export declare const PUBLIC_KEY_LENGTH_BYTES: number;
export declare const SECRET_KEY_LENGTH_BYTES: number;
export declare const SIGNATURE_LENGTH_BYTES: number;
export declare const RANDOMNESS_LENGTH_BYTES: number;

export interface KeyPair {
  publicKey: Uint8Array;
  secretKey: Uint8Array;
}

export declare function keygen(): KeyPair;
export declare function keyPairFromSecretKey(secretKey: Uint8Array): KeyPair;
export declare function sign(secretKey: Uint8Array, message: Uint8Array): Uint8Array;
export declare function signWithRandomness(
  secretKey: Uint8Array,
  message: Uint8Array,
  randomness: Uint8Array,
): Uint8Array;
export declare function verify(
  publicKey: Uint8Array,
  message: Uint8Array,
  signature: Uint8Array,
): boolean;
