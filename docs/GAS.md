# Gas of the Solidity verifier

FAEST-EM-128f verification in the EVM costs about **385 million gas** with the
optimised verifier (`FAESTCore`) and about **679 million** with the reference
verifier (`FAESTReference`). EIP-7825 (osaka) caps one transaction at
16,777,216 gas, so even the optimised verifier needs **23 times** more than a
transaction may use. Neither verifier can run on chain today; both are research
artifacts that measure how far FAEST is from the EVM.

Every number here comes from one command, `bench/gas/run`, which writes
[bench/results/gas.json](../bench/results/gas.json) and
[solidity/snapshots/verify_EM-128f.json](../solidity/snapshots/verify_EM-128f.json);
`scripts/charts` draws the charts from them. solc 0.8.38, optimiser on with 200
runs, legacy pipeline, EVM osaka, forge 1.9.0.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="charts/gas-dark.svg">
  <img alt="Gas of on-chain verification: FAEST Core, FAEST Reference and SLH-DSA-SHA2-128s against the EIP-7825 cap" src="charts/gas-light.svg" width="880">
</picture>

## Totals

Gas of the verification alone, measured with `gasleft()` around the library
call (no calldata, ABI decoding or call cost), over the four checked-in
signatures (`vectors/fixtures/em128f.json`, KAT counts 0 to 3).

| Verifier | median | min / max | x EIP-7825 cap |
|---|---:|---:|---:|
| `FAESTCore` | **384,957,319** | 384,937,283 / 385,012,376 | 22.9 |
| `FAESTReference` | 679,349,729 | 679,330,031 / 679,420,498 | 40.5 |
| SLH-DSA-SHA2-128s ([fastslhdsa](https://github.com/gakonst/fastslhdsa), solc median) | 675,926 | | 0.04 |
| `FAEST_VERIFY` precompile ([draft EIP](EIP-faest-precompile.md), fixed price) | 340,000 | | 0.02 |

Gas is almost constant: it varies by 0.02% between the fixtures, with the
challenge-dependent positions of the opened and hidden tree nodes.

FAEST-EM-128f signatures are smaller than SLH-DSA-SHA2-128s ones (5,060 against
7,856 bytes, both with 32-byte public keys), but verification costs about 570
times the gas of fastslhdsa's SLH-DSA-SHA2-128s verifier, which uses the
SHA-256 precompile for every hash.

Calldata of a `FAESTVerifier.verify(publicKey, message, signature)` call with a
32-byte public key, the fixture message and a 5,060-byte signature: 5,380 bytes
(350 zero, 5,030 nonzero), **81,880 gas** under EIP-2028. The EIP-7623 floor
(21,000 + 10 per token) is 225,700 and does not bind, since execution dominates.

## Phases

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="charts/phases-dark.svg">
  <img alt="Core verifier gas by phase" src="charts/phases-light.svg" width="880">
</picture>

`FAESTCore`, fixture 0. The phases follow `verifyFaest` in
[solidity/src/FAESTCore.sol](../solidity/src/FAESTCore.sol). The phases add up
to within 0.01% of the uninstrumented total of fixture 0 (384,961,553).

| Phase | gas | share |
|---|---:|---:|
| AES tables and constants | 1,135,055 | 0.3% |
| mu and IV (SHAKE) | 160,463 | 0.0% |
| challenge decode, key reconstruction | 1,296,405 | 0.3% |
| GGM tree expansion (AES) | 42,837,243 | 11.1% |
| leaf commitments and VOLE (AES, SHAKE) | 303,733,062 | 78.9% |
| h_com and chall_1 (SHAKE) | 1,553,072 | 0.4% |
| VOLE hash and chall_2 (GF(2^128), SHAKE) | 9,578,455 | 2.5% |
| VOLE to field (transpose) | 1,607,018 | 0.4% |
| AES constraints (GF(2^128)) | 22,982,701 | 6.0% |
| chall_3 and comparison (SHAKE) | 79,357 | 0.0% |
| total | 384,962,831 | |

## Where the gas goes

Calls and inclusive gas of the primitives, `FAESTCore`, fixture 0:

| Primitive | calls | gas | gas per call | share |
|---|---:|---:|---:|---:|
| AES-128 block (`aesFinish`) | 45,626 | 243,597,214 | 5,339 | 63.3% |
| AES-128 key expansion (`aesExpand`) | 6,006 | 13,147,134 | 2,189 | 3.4% |
| AES-128 round-1 precompute (`aesPartial`) | 9,061 | 4,412,707 | 487 | 1.1% |
| Keccak-f[1600] (`keccakF1600`) | 631 | 47,261,900 | 74,900 | 12.3% |
| GF(2^128) multiply (`gmul`) | 11,892 | 24,794,820 | 2,085 | 6.4% |
| GF(2^64) multiply (`gmul64`) | 2,560 | 3,412,480 | 1,333 | 0.9% |

- **AES: 261M gas, 68%.** The verifier rebuilds one GGM forest of 3,072 leaves
  (16 trees: 256 leaves for each of the first 8, 128 for the other 8) except
  the one hidden leaf per tree. Every internal node it expands is two AES-128
  blocks under a fresh key, and every leaf needs a key expansion, two blocks for its
  commitment and 11 blocks of VOLE keystream (`VOLE_BLOCKS`). Each block is 10
  rounds of 16 T-table `mload`s with byte extraction, about 5,340 gas. The
  128 KiB T-tables are built once per call (1.1M gas).
- **SHAKE: 47M gas, 12%.** 631 Keccak-f[1600] permutations in EVM code (the
  `keccak256` opcode pads with 0x01, SHAKE needs 0x1f and arbitrary output
  length), about 75,000 gas each; most of them absorb the 3,056 leaf
  commitments into the per-tree hashes.
- **GF(2^128): 28M gas, 7%.** The VOLE hash of 128 rows and the QuickSilver
  check of the AES circuit, with a 4-bit windowed carry-less multiply of about
  2,100 gas.
- **The rest: 48M gas, 13%.** Memory traffic outside the primitives, mostly the
  XOR of 192-byte VOLE rows for every set bit of every leaf index, loops and
  calldata reads.

The profile wraps each primitive in a generated copy of `FAESTCore`, so its
gas per call includes a few dozen gas of wrapper; the totals are inclusive.

## Why a wallet needs a precompile

A smart account that checks a FAEST signature on every transaction has to
verify inside the 16.8M cap, next to everything else the transaction does, and
ideally for a few hundred thousand gas. Removing whole primitives shows how far
that is:

| If this were free | remaining gas | x cap |
|---|---:|---:|
| nothing (today) | 385M | 22.9 |
| AES | 124M | 7.4 |
| AES and Keccak-f[1600] | 77M | 4.6 |
| AES, Keccak-f[1600] and GF(2^128) | 48M | 2.9 |

Even with AES, Keccak and GF(2^128) precompiles costing nothing, the remaining
memory and control work is about three times the cap. FAEST verification
is about 46,000 AES blocks and 600 Keccak permutations, not a handful
of big-number operations, and the EVM's 256-bit word and per-opcode cost fit
it poorly. Only a precompile for the whole of `FAEST.Verify` brings it to wallet
range: native verification takes 2.3 ms on one Apple M3 Pro core
(`bench/rust`). Priced by CPU time like `ecrecover`, and assuming its 3,000 gas
buys about 20 to 50 µs of native work, that is roughly 140,000 to 350,000 gas
(estimate, not measured).

## SLH-DSA precompile (estimate)

The same rule applied to SLH-DSA-SHA2-128s: native verification takes 77.8 µs
on the same Apple M3 Pro core with the pure-Rust `slh-dsa` 0.2.0 crate
(`bench/rust`, `--bin slh_dsa`, median of 101 runs; SHA-256 uses the ARMv8
SHA2 instructions). At 3,000 gas per 20 to 50 µs that is roughly **4,700 to
11,700 gas**, against 340,000 for the `FAEST_VERIFY` precompile, 675,926 for
fastslhdsa's Solidity verifier and the 100,000 `MAX_VERIFY_GAS` of EIP-8141.
FAEST-EM-128f verification is about 30 times slower natively (2.3 ms).

Calldata goes the other way. The same `verify(publicKey, message, signature)`
call with a 7,856-byte signature (28 zero bytes in the benchmark's signature)
is 8,164 bytes (260 zero, 7,904 nonzero), **127,504 gas** under EIP-2028,
against 81,880 for FAEST's 5,060-byte signature; with a precompile, calldata
dominates the cost of an SLH-DSA verification.

This is an estimate from one machine and one pure-Rust implementation, not a
measured gas price.

## What bitsliced AES might save (estimate)

The AES here is table-based: 16 `mload`s, 16 `byte` extractions and XORs per
round, one block at a time. A bitsliced AES keeps 16 blocks in eight 256-bit
words (one bit plane each, 16 bytes x 16 blocks), runs the S-box as a Boolean
circuit of about 115 XOR and AND gates (Boyar-Peralta) on whole planes,
and does ShiftRows and MixColumns with masks and shifts. Per round and 16
blocks that is roughly 1,000 to 1,500 gas of stack and arithmetic
opcodes; packing blocks into planes and back adds a few thousand gas per batch.
The GGM nodes and leaves are independent and each has its own key, which
bitslicing allows, so the batches fill.

Estimate, not measured: about 1,500 to 2,700 gas per block instead of 5,339,
a 2x to 3.5x saving on the 261M of AES, so about 75M to 130M for AES and
**about 200M to 255M for the whole verification**: still 12 to 15 times the
EIP-7825 cap. Bitslicing narrows the gap; it does not close it.

## Method

- `bench/gas/run` copies `solidity/` to a temporary directory, adds
  [bench/gas/Gas.s.sol](../bench/gas/Gas.s.sol) and two generated variants of
  `FAESTCore` that exist only there, and runs `forge script` on it. The
  committed `FAESTCore` is measured unchanged.
- Totals: `gasleft()` before and after `FAESTCore.verify` and
  `FAESTReference.verify` in an external harness call, for every fixture; each
  must return true. Each harness contract holds one verifier: the optimiser
  lays out the inlined library differently in a larger contract, which moved
  the Core total by 0.4% (386.5M) in a harness that also held the instrumented
  variants.
- Phases: the variant `FAESTCorePhases` stores `gas()` into transient storage
  (`tstore`) at 11 points of `verifyFaest`; a phase is the difference of two
  marks. Each mark costs about 100 gas.
- Primitives: the variant `FAESTCoreProfile` renames each profiled Yul
  function and puts a wrapper of the same name in front of it that adds the
  call's `gas()` difference and a call count into transient storage.
- Calldata: the bytes of `abi.encodeWithSelector(verify(bytes,bytes,bytes), ...)`
  for fixture 0, 4 gas per zero byte and 16 per nonzero byte.
- The SLH-DSA-SHA2-128s figure is fastslhdsa's solc median from its
  [bench/results/gas.json](https://github.com/gakonst/fastslhdsa/blob/9cdf08ce7e8a/bench/results/gas.json),
  measured the same way (gasleft() around the verification).
