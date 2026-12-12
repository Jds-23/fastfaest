# fastfaest

FAEST EM-128f post-quantum signatures in Rust, with WebAssembly bindings for
Node.js and an on-chain verifier in Solidity.

- [FAEST](https://faest.info) round 2 (NIST additional signatures), parameter set
  FAEST-EM-128f only: 32-byte public keys, 32-byte secret keys, 5,060-byte
  signatures, byte-identical to the official KATs.
- Rust: a thin wrapper over the pure-Rust [`faest`](https://crates.io/crates/faest)
  crate (pinned to `=0.3.0`) that adds no cryptography of its own: fixed-size
  types, typed errors for bad lengths, and explicit signing randomness. Every
  signature is verified before it is returned.
- Node.js: the same Rust code compiled to WebAssembly with `wasm-bindgen`.
- Solidity: a reference verifier that follows the specification and an
  optimised one in a single inline-assembly block, with an ERC-7913 entry point.
  **The Solidity verifier needs about 385 million gas, 23 times the EIP-7825
  per-transaction cap: it cannot run in a transaction today and is a research
  artifact** ([docs/GAS.md](docs/GAS.md)).

## Install

| Language | From GitHub | Guide |
| --- | --- | --- |
| Rust | `cargo add fastfaest --git https://github.com/Jds-23/fastfaest` | [Quick start](#quick-start), [docs/ABI.md](docs/ABI.md) |
| Node.js | `git clone --depth 1 https://github.com/Jds-23/fastfaest && cd fastfaest/bindings/node && npm pack` | [Quick start](#quick-start), [docs/ABI.md](docs/ABI.md) |
| Solidity | `forge install Jds-23/fastfaest` | [solidity](solidity/README.md) |

Rust needs 1.88 or newer. The Node.js package builds from source: `npm pack`
runs `scripts/build`, which needs Rust with the `wasm32-unknown-unknown` target
and `wasm-bindgen-cli` 0.2.130 (`cargo install wasm-bindgen-cli --version 0.2.130`);
then `npm install /path/to/fastfaest/bindings/node/fastfaest-0.1.0.tgz` in your
project. Node.js 18 or newer.

## Quick start

Rust (`Cargo.toml`: `fastfaest = { git = "https://github.com/Jds-23/fastfaest" }`
and `getrandom = { version = "0.4", features = ["sys_rng"] }`):

```rust
use fastfaest::rand_core::UnwrapErr;
use getrandom::SysRng;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let key_pair = fastfaest::keygen(&mut UnwrapErr(SysRng));
    let mut randomness = [0u8; fastfaest::RANDOMNESS_LENGTH_BYTES];
    getrandom::fill(&mut randomness)?;
    let signature = fastfaest::sign(&key_pair.secret_key, b"message", &randomness)?;
    assert!(fastfaest::verify(&key_pair.public_key, b"message", &signature));
    Ok(())
}
```

Node.js:

```js
import { keygen, sign, verify } from "fastfaest";

const message = new TextEncoder().encode("message");
const { publicKey, secretKey } = keygen();
const signature = sign(secretKey, message);
console.log(verify(publicKey, message, signature));
```

Solidity (remapping `fastfaest/=lib/fastfaest/solidity/src/`):

```solidity
import {FAEST_EM128f} from "fastfaest/FAEST_EM128f.sol";

contract Example {
    function check(bytes calldata publicKey, bytes calldata message, bytes calldata signature)
        external
        pure
        returns (bool)
    {
        return FAEST_EM128f.verify(publicKey, message, signature);
    }
}
```

## Sizes

| | bytes |
| --- | ---: |
| public key (OWF input, OWF output) | 32 |
| secret key (OWF input, OWF key) | 32 |
| signature | 5,060 |
| signing randomness | 16 |

## Performance

Every number is measured on this repository's code: `cargo run --release -p fastfaest-bench`
(`bench/rust`), `node bench/node/run.mjs` (`bench/node`) and `bench/gas/run`
write `bench/results/`, and `scripts/charts` draws the charts in `docs/charts/`.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/charts/timings-dark.svg">
  <img alt="Native and WebAssembly timings of FAEST-EM-128f" src="docs/charts/timings-light.svg" width="880">
</picture>

Apple M3 Pro, macOS, one thread, 32-byte message: median of 1,001 key
generations and 101 signatures and verifications after 5 warm-up runs.
WebAssembly runs in Node.js v23.11.1. Signing includes the verification of the
signature before it is returned.

| | Rust | WebAssembly |
| --- | ---: | ---: |
| key generation | 2.4 µs | 3.1 µs |
| signing | 5.52 ms | 25.05 ms |
| verification | 2.34 ms | 11.93 ms |

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/charts/gas-dark.svg">
  <img alt="Gas of on-chain verification: FAEST Core, FAEST Reference and SLH-DSA-SHA2-128s against the EIP-7825 cap" src="docs/charts/gas-light.svg" width="880">
</picture>

Gas of verification in the [Solidity verifier](solidity/README.md), median over
the four checked-in signatures (solc 0.8.38, EVM osaka), against
[fastslhdsa](https://github.com/gakonst/fastslhdsa)'s SLH-DSA-SHA2-128s verifier;
the dashed line is the per-transaction gas limit of EIP-7825.
[docs/GAS.md](docs/GAS.md) has the tables, the gas of each phase and primitive,
and the method.

## Solidity verifier

`solidity/src` has no dependencies and uses no storage:

| Contract or library | Function |
| --- | --- |
| `FAEST_EM128f` | `verify(bytes calldata publicKey, bytes calldata message, bytes calldata signature) returns (bool)` |
| `FAEST_EM128f` | `verifyMemory(bytes calldata publicKey, bytes memory message, bytes calldata signature) returns (bool)` |
| `FAESTCore` | the optimised verifier behind `FAEST_EM128f` |
| `FAESTReference` | the reference verifier, same signature |
| `FAESTVerifier` | deployable: `verify(publicKey, message, signature) returns (bool)` and ERC-7913 `verify(bytes key, bytes32 hash, bytes signature) returns (bytes4)` |

**Malformed input returns false and never reverts**: a public key that is not
32 bytes, a signature that is not 5,060 bytes, nonzero padding bits in the
last challenge byte, or a decommitment that does not fit the challenge. The
ERC-7913 entry point verifies the 32-byte hash as the message and returns its
selector or `0xffffffff`.

Gas per verification: `FAESTCore` 384,957,319, `FAESTReference` 679,349,729
(median over 4 signatures), plus 81,880 gas of calldata. EIP-7825 (osaka)
caps a transaction at 16,777,216 gas, so **no verification fits in a
transaction**; the verifier runs only in `eth_call`-style execution with a
raised gas limit, such as forge scripts and local nodes. About 68% of the gas is
AES-128 in EVM code and 12% is SHAKE (Keccak-f[1600] in EVM code, since the
`keccak256` opcode cannot pad for SHAKE); a wallet that checks FAEST signatures
needs a precompile ([docs/GAS.md](docs/GAS.md)).

A draft EIP for that precompile, `FAEST_VERIFY` at `0x01fa` for a fixed 340,000
gas, is in [docs/EIP-faest-precompile.md](docs/EIP-faest-precompile.md).

## Design

- The Rust crate exposes no `faest` types, only byte arrays, and re-exports
  `rand_core` for the random-number traits of `keygen`. `sign` takes the 16-byte signing randomness from the caller, so
  signing is reproducible from the KAT DRBG; the WebAssembly `sign` draws it from
  `crypto.getRandomValues`.
- `sign` verifies its signature with the public key it derives and only then
  returns it.
- `FAESTReference` follows the FAEST round-2 specification function by function
  in plain Solidity (BAVC, VOLE, the VOLE hash, the QuickSilver check of the
  AES circuit, SHAKE).
- `FAESTCore` is one `memory-safe` inline-assembly block: T-table AES-128 built
  once per call in memory, Keccak-f[1600] generated by `solidity/script/keccak_yul.py`,
  GF(2^128) multiplication with a 4-bit window, the 16 GGM trees and the VOLE
  matrix in a fixed memory layout, and the signature read in place from calldata.

## Test vectors

`vectors/PQCsignKAT_faest_em_128f.rsp` is the official KAT file of the NIST
round-2 submission package,
<https://csrc.nist.gov/csrc/media/Projects/pqc-dig-sig/documents/round-2/submission-pkg/faest-submission-round2.zip>
(`nist_submission_round2/KAT/faest_em_128f/PQCsignKAT_32.rsp`), see
[vectors/README.md](vectors/README.md). `vectors/fixtures/em128f.json` holds the
first four entries with their signing randomness for the Solidity checks.

## Checks

`scripts/check` is the gate for every commit: it builds the workspace, replays
all 100 KAT entries through Rust and WebAssembly byte-exact, runs the Node.js
example, checks the generated Keccak code and `forge fmt`, verifies the
fixtures and their one-bit mutations with both Solidity verifiers, and runs
`cargo fmt --check`. It needs cargo, wasm-bindgen, node, forge and python3.

## License

Licensed under either of [Apache License, Version 2.0](LICENSE-APACHE) or [MIT license](LICENSE-MIT) at your option.
