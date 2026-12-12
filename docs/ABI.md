# fastfaest API

The three interfaces, for FAEST-EM-128f (FAEST round 2) only. Byte layouts are
those of the FAEST specification and the official KAT files.

## Lengths

| Quantity | bytes | Rust | Node.js | Solidity |
| --- | ---: | --- | --- | --- |
| public key: OWF input (16) then OWF output (16) | 32 | `PUBLIC_KEY_LENGTH_BYTES` | `PUBLIC_KEY_LENGTH_BYTES` | `FAEST_EM128f.PUBLIC_KEY_BYTES` |
| secret key: OWF input (16) then OWF key (16) | 32 | `SECRET_KEY_LENGTH_BYTES` | `SECRET_KEY_LENGTH_BYTES` | |
| signature | 5,060 | `SIGNATURE_LENGTH_BYTES` | `SIGNATURE_LENGTH_BYTES` | `FAEST_EM128f.SIGNATURE_BYTES` |
| signing randomness (rho) | 16 | `RANDOMNESS_LENGTH_BYTES` | `RANDOMNESS_LENGTH_BYTES` | |
| message | any | | | |

Signature layout (byte offsets, as `FAESTCore` reads it):

| Field | offset | bytes |
| --- | ---: | ---: |
| VOLE corrections c_1 .. c_15 | 0 | 2,550 (15 x 170) |
| u tilde | 2,550 | 18 |
| d (masked witness) | 2,568 | 120 |
| a1 tilde | 2,688 | 16 |
| a2 tilde | 2,704 | 16 |
| decommitment: 16 hidden-leaf commitments | 2,720 | 512 (16 x 32) |
| decommitment: opened nodes | 3,232 | 1,792 (112 x 16) |
| chall_3 | 5,024 | 16 |
| iv_pre | 5,040 | 16 |
| counter | 5,056 | 4 |

## Rust (`fastfaest`)

```rust
pub const PUBLIC_KEY_LENGTH_BYTES: usize = 32;
pub const SECRET_KEY_LENGTH_BYTES: usize = 32;
pub const SIGNATURE_LENGTH_BYTES: usize = 5060;
pub const RANDOMNESS_LENGTH_BYTES: usize = 16;

pub type PublicKey = [u8; 32];
pub type SecretKey = [u8; 32];
pub type Signature = [u8; 5060];

pub struct KeyPair {
    pub public_key: PublicKey,
    pub secret_key: SecretKey,
}

pub enum Error {
    SecretKeyLength,
    SecretKeyInvalid,
    RandomnessLength,
    SigningFailed,
}

pub fn keygen<R: CryptoRng + ?Sized>(rng: &mut R) -> KeyPair;
pub fn sign(secret_key: &[u8], message: &[u8], randomness: &[u8]) -> Result<Signature, Error>;
pub fn verify(public_key: &[u8], message: &[u8], signature: &[u8]) -> bool;

pub use rand_core;
```

- `keygen` draws the secret key from any `rand_core` 0.10 `CryptoRng`.
- `sign` returns `SecretKeyLength` or `RandomnessLength` for slices of the wrong
  length and `SecretKeyInvalid` for a secret key `faest` rejects. The
  randomness is rho of the specification; the same key, message and
  randomness give the same signature. The signature is verified before it is
  returned.
- `verify` returns false for a public key or signature of the wrong length
  and never panics on any input.
- Also exported: `SECURITY_PARAMETER_BITS` (128), `OWF_INPUT_LENGTH_BYTES`,
  `OWF_KEY_LENGTH_BYTES`, `OWF_OUTPUT_LENGTH_BYTES` (16 each).

## Node.js (`fastfaest`, WebAssembly)

```ts
export declare const PUBLIC_KEY_LENGTH_BYTES: number;
export declare const SECRET_KEY_LENGTH_BYTES: number;
export declare const SIGNATURE_LENGTH_BYTES: number;
export declare const RANDOMNESS_LENGTH_BYTES: number;

export interface KeyPair {
  publicKey: Uint8Array;
  secretKey: Uint8Array;
}

export declare function keygen(): KeyPair;
export declare function sign(secretKey: Uint8Array, message: Uint8Array): Uint8Array;
export declare function signWithRandomness(
  secretKey: Uint8Array,
  message: Uint8Array,
  randomness: Uint8Array,
): Uint8Array;
export declare function verify(publicKey: Uint8Array, message: Uint8Array, signature: Uint8Array): boolean;
```

- `keygen` and `sign` draw randomness from `crypto.getRandomValues`;
  `signWithRandomness` takes the 16-byte rho from the caller (used to replay
  the KATs).
- `sign` and `signWithRandomness` throw an `Error` with the Rust error's message
  (`secret key length`, `secret key invalid`, `randomness length`,
  `signing failed`).
- `verify` returns false for inputs of the wrong length and never throws.
- The module loads its WebAssembly synchronously at import
  (`lib/generated/fastfaest_bg.wasm`).

## Solidity (`solidity/src`)

```solidity
library FAEST_EM128f {
    uint256 internal constant PUBLIC_KEY_BYTES = 32;
    uint256 internal constant SIGNATURE_BYTES = 5060;

    function verify(bytes calldata publicKey, bytes calldata message, bytes calldata signature)
        internal pure returns (bool);
    function verifyMemory(bytes calldata publicKey, bytes memory message, bytes calldata signature)
        internal pure returns (bool);
}

library FAESTCore {
    function verify(bytes calldata publicKey, bytes memory message, bytes calldata signature)
        internal pure returns (bool valid);
}

library FAESTReference {
    function verify(bytes calldata publicKey, bytes memory message, bytes calldata signature)
        internal pure returns (bool);
}

interface IERC7913SignatureVerifier {
    function verify(bytes calldata key, bytes32 hash, bytes calldata signature) external view returns (bytes4);
}

contract FAESTVerifier is IERC7913SignatureVerifier {
    function verify(bytes calldata publicKey, bytes calldata message, bytes calldata signature)
        external pure returns (bool);
    function verify(bytes calldata key, bytes32 hash, bytes calldata signature) external pure returns (bytes4);
}
```

- Public key and signature are read in place from calldata; the message may be
  in memory (`verifyMemory`, `FAESTCore.verify`) so it can be built on chain.
- Every function returns false (or `0xffffffff` for ERC-7913) on malformed
  input and never reverts: wrong public key or signature length, nonzero
  padding bits in chall_3, a decommitment that does not fit the challenge.
- The ERC-7913 entry point verifies the 32-byte `hash` as the message and
  returns `IERC7913SignatureVerifier.verify.selector` when the signature is valid.
- `FAEST_EM128f` and `FAESTVerifier` use `FAESTCore`. Gas: about 385M per
  verification, over the EIP-7825 transaction cap ([GAS.md](GAS.md)).
