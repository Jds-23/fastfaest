# fastfaest

FAEST EM-128f post-quantum signatures in Rust, with WebAssembly bindings for
Node.js, an on-chain verifier in Solidity, a draft precompile and a local
EIP-8141 devnet where a FAEST-signed frame transaction is admitted by an
ERC-8421 alternative mempool and included.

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
- Precompile: `FAEST_VERIFY` at `0x01fa` for a fixed 340,000 gas, specified in
  [docs/EIP-faest-precompile.md](docs/EIP-faest-precompile.md) and implemented
  in an ethrex fork.
- Smart accounts: EIP-8141 accounts whose only key is a FAEST public key
  ([contracts](contracts/README.md)), run end to end on a local devnet
  ([devnet](devnet/README.md)).
- Wallet: a browser passkey wallet that derives the FAEST key from the WebAuthn
  PRF extension in a Web Worker and sends sponsored frame transactions on the
  devnet ([wallet](wallet/README.md)).

## Repositories

| Repository | Branch | Holds |
| --- | --- | --- |
| [Jds-23/fastfaest](https://github.com/Jds-23/fastfaest) (this one) | `master` | Rust crate, WebAssembly binding (`bindings/node`), Solidity verifiers (`solidity`), FAEST accounts and paymaster (`contracts`), benchmarks (`bench`), devnet (`devnet`), draft EIP and gas report (`docs`) |
| [Jds-23/ethrex](https://github.com/Jds-23/ethrex) | `faest-precompile` | ethrex execution client with the `FAEST_VERIFY` precompile (default `faest` feature, active from Hegota), `scripts/check-faest`; depends on fastfaest through git |
| [Jds-23/mempool-workshop-sidecar](https://github.com/Jds-23/mempool-workshop-sidecar) | `erc8421-budget` | ERC-8421 alternative mempool sidecar with the per-entity verification gas budget (BUDGET-010) |

## Prerequisites

| Tool | Version used | Needed for |
| --- | --- | --- |
| Rust | 1.96 (the crate needs 1.88 or newer; ethrex pins 1.93 in `rust-toolchain.toml`, which rustup installs) | everything |
| `wasm32-unknown-unknown` target | | WebAssembly binding |
| wasm-bindgen-cli | 0.2.130, exactly | WebAssembly binding |
| Node.js | 23.11 (20.12 or newer) | binding, checks, devnet e2e |
| Foundry (`forge`, `cast`) | 1.9.0 | Solidity, contracts, devnet |
| Python 3 | standard library only | checks, benchmarks, charts |
| Docker with Compose v2 | Colima with at least 6 CPUs and 10 GB of memory recommended | images and devnet |
| `jq`, `curl`, `openssl` | | devnet scripts, `scripts/check-faest` |

```sh
rustup target add wasm32-unknown-unknown
cargo install wasm-bindgen-cli --version 0.2.130
foundryup --install 1.9.0
colima start --cpu 6 --memory 10
```

Expect about 16 minutes for a cold build of the ethrex image (149 MB) and about
7.5 minutes from `devnet/up` until Hegota is active and frame transactions are
accepted.

## Setup

The three repositories can live anywhere; sibling directories are convenient
but not required. ethrex fetches fastfaest from GitHub at a pinned revision.

```sh
git clone https://github.com/Jds-23/fastfaest
git clone --branch faest-precompile https://github.com/Jds-23/ethrex ethrex-faest
git clone --branch erc8421-budget https://github.com/Jds-23/mempool-workshop-sidecar mempool-sidecar-faest
```

Build the three local images the devnet uses:

```sh
(cd ethrex-faest && make build-image IMAGE=ethrex-faest:local)
(cd mempool-sidecar-faest && docker build -t mempool-sidecar-faest:local .)
(cd mempool-sidecar-faest && docker build -f packages/devnet-ui/Dockerfile -t mempool-sidecar-faest-explorer:local .)
docker image ls | grep -E 'ethrex-faest|mempool-sidecar-faest'
```

Build the WebAssembly binding and install the npm dependencies:

```sh
cd fastfaest
(cd bindings/node && npm run build)
(cd contracts && npm ci)
(cd sdk && npm ci && npm run build)
(cd devnet/e2e && npm install)
```

`devnet/e2e` depends on `bindings/node` and `sdk` through `file:` links, so
build both first. `scripts/check` and `devnet/deploy` also run
`npm ci` in `contracts` themselves.

## Library quick start

| Language | Install | Guide |
| --- | --- | --- |
| Rust | `cargo add fastfaest --git https://github.com/Jds-23/fastfaest` | [docs/ABI.md](docs/ABI.md) |
| Node.js | `cd bindings/node && npm pack`, then `npm install /path/to/fastfaest/bindings/node/fastfaest-0.1.0.tgz` in your project | [docs/ABI.md](docs/ABI.md) |
| Solidity | `forge install Jds-23/fastfaest` | [solidity](solidity/README.md) |
| TypeScript (viem) | `(cd sdk && npm ci && npm run build)`, then `npm install /path/to/fastfaest/sdk` | [sdk](sdk/README.md) |

The Node.js package builds from source: `npm pack` runs `scripts/build`, which
needs Rust with the `wasm32-unknown-unknown` target and wasm-bindgen-cli
0.2.130. The package runs on Node.js 18 or newer.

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

## Testing

There are no unit tests by design: correctness is checked against the official
KAT file and fixed vectors, byte-exact.

In this repository:

```sh
scripts/check
```

`scripts/check` is the gate for every commit. It builds the workspace, replays
all 100 KAT entries through Rust byte-exact, regenerates
`vectors/fixtures/em128f.json` and fails if it changed, builds the WebAssembly
binding, runs the Node.js example and replays the KAT entries through
WebAssembly, checks the generated Keccak code and `forge fmt`, verifies the four
fixtures and their one-bit mutations with `FAESTReference` and `FAESTCore`
(the Solidity gas limit is lifted in `solidity/foundry.toml`), builds
`contracts`, type-checks and builds `sdk`, type-checks `wallet`, and runs `cargo fmt --check`. It ends with `check passed` and needs
cargo, wasm-bindgen, node, npm, forge and python3.

In the ethrex fork, the precompile check runs a local ethrex node from a release
build:

```sh
cd ethrex-faest
cargo build --release --bin ethrex
scripts/check-faest
```

It checks that `eth_config` lists `FAEST_VERIFY`, then 17 precompile vectors:
each of the four fixtures valid, with a flipped signature byte, one byte short
and one byte long, and the empty input. Invalid input returns empty output.
Finally a `STATICCALL` with 340,000 gas succeeds and one with 339,999 gas
reverts. It ends with `all checks passed`; `ETHREX_BIN`, `HTTP_PORT` (18545)
and `AUTHRPC_PORT` (18551) override the defaults.

Benchmarks, in this repository:

```sh
cargo run --release -p fastfaest-bench
cargo run --release -p fastfaest-bench --bin slh_dsa
node bench/node/run.mjs
bench/gas/run
scripts/charts
```

They write `bench/results/native.json`, `slh_dsa_native.json`, `wasm.json` and
`gas.json` (and `solidity/snapshots/verify_EM-128f.json`); `scripts/charts`
draws the SVGs in `docs/charts/` from them. `node bench/node/run.mjs` needs the built binding;
`bench/gas/run --forge /path/to/forge` selects a forge binary.

## Devnet end to end

A single-machine Hegota devnet: ethrex with `FAEST_VERIFY`, two Lighthouse
beacon nodes and a validator client, the sidecar and its explorer UI. Details are in
[devnet/README.md](devnet/README.md). From the fastfaest directory, after
[Setup](#setup):

```sh
devnet/up
devnet/deploy
(cd devnet/e2e && npm run e2e)
devnet/down
```

`devnet/up` writes genesis, starts the chain, the sidecar and the explorer, funds the faucet
and returns once Hegota is active (about 7.5 minutes), printing
`hegota active at block N after Ns`. It refuses to start over an existing chain.

`devnet/deploy` deploys `FaestAccountFactory` and `SponsorPaymaster` with
`forge script`, stakes the paymaster 1 ETH in the staking registry and writes
`devnet/addresses.json`.

`npm run e2e` (`node run.mjs`) creates a FAEST account, stakes it, then sends a
frame transaction `VERIFY(EXECUTION_AND_PAYMENT, 400,000 gas)` +
`SENDER(execute(recipient, 0.01 ETH))` signed with FAEST (5,060 bytes). Expected
output, in order:

- `self-paid: canonical mempool (ethrex eth_sendRawTransaction)`: rejected with
  `prefix gas budget exceeded: 400100 > 100000 (MAX_VERIFY_GAS)`.
- `self-paid: alt mempool (sidecar eth_sendFrameTransaction) admitted`: the
  transaction hash; the staked account has a verification budget of 1,000,000.
- `self-paid: included`: receipt with status 1, every frame status 1,
  `gasUsed` 657,240.
- `self-paid: VERIFY frame gas used`: about 363,900 (363,858 measured).
- The same for a `sponsored` transaction from a second account that holds 0 ETH
  (its whole balance is staked), with a `SponsorPaymaster` `PAYMENT` frame and a
  zero-value call: canonical rejection, sidecar admission, inclusion with
  `gasUsed` 473,328, and the gas paid from the paymaster's balance.

The script exits nonzero with an error code (for example `NOT_INCLUDED` or
`CANONICAL_ACCEPTED`) on any deviation.

Stop the devnet:

```sh
devnet/down
devnet/down --wipe
```

`devnet/down` stops the containers and keeps `devnet/data`; `--wipe` also
deletes `devnet/data` and `devnet/addresses.json`, and is required before the
next `devnet/up`.

| Endpoint | Service |
| --- | --- |
| `http://localhost:8545` | ethrex JSON-RPC (canonical mempool, `ethrex_*` methods) |
| `http://localhost:14337/rpc` | sidecar JSON-RPC (`eth_sendFrameTransaction`, `skandha_frameTransactionStatus`, faucet `skandha_explorer_faucet`; other `eth_*` calls forwarded to ethrex) |
| `http://localhost:5173` | explorer UI for the sidecar |

Chain ID 1337, 6-second slots, Docker network `faest-devnet_default` on subnet
`172.30.81.0/24` with `lighthouse-beacon` at `172.30.81.10`, overridable with
`DEVNET_SUBNET` and `LIGHTHOUSE_BEACON_1_IP` (see
[devnet/README.md](devnet/README.md#configuration)).

## Troubleshooting

- Colima I/O errors or containers that exit during the image build or the
  devnet: restart the VM with more resources, `colima stop && colima start --cpu 6 --memory 10`.
- `error: lighthouse-beacon ENR not available`: `devnet/up` reads the ENR of
  `lighthouse-beacon` from its static IP `172.30.81.10` through a
  `curlimages/curl` container on the devnet network. Read the beacon logs with
  `docker compose --project-directory devnet --env-file devnet/data/compose.env logs lighthouse-beacon`,
  then `devnet/down --wipe` and `devnet/up` again.
- `Pool overlaps with other one on this address space`: another Docker network
  uses `172.30.81.0/24`. Remove it (`docker network ls`, `docker network rm`),
  or run `devnet/up` with `DEVNET_SUBNET` and `LIGHTHOUSE_BEACON_1_IP` set
  to a free subnet and an address in it.
- `error: devnet/data already holds a chain`: run `devnet/down --wipe`.
- Waiting for Hegota: `devnet/up` prints `block N, Ns to hegota` until
  `eth_config` lists `FAEST_VERIFY`, and fails after 400 polls of 3 seconds.
  Run `devnet/deploy` and the e2e only after `devnet/up` returns; frame
  transactions are rejected before Hegota.
- Faucet: the faucet key is generated into `devnet/data/compose.env`
  (`SKANDHA_FAUCET_KEY`) and funded with 1,000 ETH at the first block. Request
  1 ETH for an address with
  `curl -s localhost:14337/rpc -H 'content-type: application/json' --data '{"jsonrpc":"2.0","id":1,"method":"skandha_explorer_faucet","params":["0xADDRESS"]}'`.

## Gas

| Verification | gas |
| --- | ---: |
| Solidity `FAESTCore` | 384,957,319 |
| Solidity `FAESTReference` | 679,349,729 |
| `FAEST_VERIFY` precompile | 340,000 |
| `VERIFY` frame of a `FaestAccount` on the devnet | 363,858 |
| SLH-DSA-SHA2-128s in Solidity ([fastslhdsa](https://github.com/gakonst/fastslhdsa)) | 675,926 |

EIP-7825 (osaka) caps a transaction at 16,777,216 gas. Method, phases and
primitives are in [docs/GAS.md](docs/GAS.md); the precompile's price is
derived in [docs/EIP-faest-precompile.md](docs/EIP-faest-precompile.md).

## Sizes

| | bytes |
| --- | ---: |
| public key (OWF input, OWF output) | 32 |
| secret key (OWF input, OWF key) | 32 |
| signature | 5,060 |
| signing randomness | 16 |

## Performance

Every number is measured on this repository's code with the benchmarks in
[Testing](#testing).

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
fastslhdsa's SLH-DSA-SHA2-128s verifier; the dashed line is the per-transaction
gas limit of EIP-7825.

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

Every verification adds 81,880 gas of calldata. **No verification fits in a
transaction**; the verifier runs only in `eth_call`-style execution with a
raised gas limit, such as forge scripts and local nodes. About 68% of the gas is
AES-128 in EVM code and 12% is SHAKE (Keccak-f[1600] in EVM code, since the
`keccak256` opcode cannot pad for SHAKE); a wallet that checks FAEST signatures
needs a precompile.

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

## Known limitations

Open caveats are tracked as issues:
<https://github.com/Jds-23/fastfaest/issues>.

## License

Licensed under either of [Apache License, Version 2.0](LICENSE-APACHE) or [MIT license](LICENSE-MIT) at your option.
