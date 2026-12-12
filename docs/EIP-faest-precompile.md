---
eip: TBD
title: Precompile for FAEST-EM-128f signature verification
description: Add a precompiled contract that verifies FAEST-EM-128f (FAEST round 2) post-quantum signatures over a 32-byte message
author: TBD
discussions-to: TBD
status: Draft
type: Standards Track
category: Core
created: 2026-12-12
requires: 2929, 8141
---

## Abstract

Add a precompiled contract `FAEST_VERIFY` at address
`0x00000000000000000000000000000000000001fa` that verifies a FAEST-EM-128f
signature (FAEST round 2, NIST additional signatures) over a 32-byte message
for a fixed `340000` gas. The input is exactly 5,124 bytes: a 32-byte public
key, a 32-byte message and a 5,060-byte signature. The output is the 32-byte
word `1` for a valid signature and empty otherwise. The precompile never
reverts.

## Motivation

[EIP-8141](https://eips.ethereum.org/EIPS/eip-8141) frame transactions let an
account define its own validation in a `VERIFY` frame. That makes
post-quantum accounts possible without a new transaction type per signature
scheme, provided the account can check a post-quantum signature for a gas cost
a wallet can pay on every transaction.

FAEST bases its security only on AES and SHAKE, symmetric primitives that are
believed to remain secure against quantum adversaries, and has 32-byte public
keys. In EVM code it does not fit. The optimised Solidity verifier in this
repository (`FAESTCore`) needs **384,957,319 gas** per verification
(measured, median over four signatures), **22.9 times** the EIP-7825
per-transaction cap of 16,777,216 gas; the reference verifier needs
679,349,729 gas (measured). About 68% of that is AES-128 in EVM code and 12%
is Keccak-f[1600] for SHAKE, which the `keccak256` opcode cannot compute.
Even with AES, Keccak and GF(2^128) free, the remaining memory and control work
is about 48 million gas, 2.9 times the cap (measured by removing whole
primitives, [GAS.md](GAS.md)). Only a precompile for the whole verification
brings FAEST into wallet range: native verification takes about 2.34 ms on one
Apple M3 Pro core (measured).

For comparison, SLH-DSA-SHA2-128s verifies in EVM code for 675,926 gas
(measured by [fastslhdsa](https://github.com/gakonst/fastslhdsa)) because every
hash maps to the SHA-256 precompile; FAEST has no such mapping.

At 340,000 gas the precompile alone exceeds the EIP-8141 public-mempool
validation budget, `MAX_VERIFY_GAS = 100_000`. A frame transaction whose
`VERIFY` frame calls `FAEST_VERIFY` is valid on chain but is not eligible for
public-mempool propagation under the current EIP-8141 rules; it needs a local
or alternative mempool, a bundler, or a later change to `MAX_VERIFY_GAS` or to
how proof verification is metered. This EIP does not change the mempool rules.

## Specification

The key words "MUST", "MUST NOT", "REQUIRED", "SHALL", "SHALL NOT", "SHOULD",
"SHOULD NOT", "RECOMMENDED", "NOT RECOMMENDED", "MAY", and "OPTIONAL" in this
document are to be interpreted as described in RFC 2119 and RFC 8174.

### Constants

| Name | Value |
| --- | --- |
| `FORK` | the fork that activates EIP-8141 (Hegota) |
| `FAEST_VERIFY_ADDRESS` | `0x00000000000000000000000000000000000001fa` |
| `FAEST_VERIFY_COST` | `340000` |
| `PUBLIC_KEY_LENGTH` | `32` |
| `MESSAGE_LENGTH` | `32` |
| `SIGNATURE_LENGTH` | `5060` |
| `INPUT_LENGTH` | `5124` (`PUBLIC_KEY_LENGTH + MESSAGE_LENGTH + SIGNATURE_LENGTH`) |

From `FORK` on, a precompiled contract is available at
`FAEST_VERIFY_ADDRESS`. It is a precompile for the purpose of EIP-2929 and is
in the set of addresses warm at the start of every transaction.

### Scheme

`FAEST.Verify` is the verification algorithm of the parameter set
FAEST-EM-128f as specified in the FAEST round-2 submission to the NIST
additional signatures process (specification and KAT files in
<https://csrc.nist.gov/csrc/media/Projects/pqc-dig-sig/documents/round-2/submission-pkg/faest-submission-round2.zip>).
Byte encodings of the public key and the signature are those of the
specification and its KAT files ([ABI.md](ABI.md) lists the signature
layout). The message is passed to `FAEST.Verify` as a 32-byte string; the
precompile does not hash it.

### Input

```text
input = public_key || message || signature
```

| Field | offset | bytes |
| --- | ---: | ---: |
| `public_key`: OWF input (16) then OWF output (16) | 0 | 32 |
| `message` | 32 | 32 |
| `signature` | 64 | 5,060 |

### Output

| Case | output |
| --- | --- |
| `len(input) == INPUT_LENGTH` and `FAEST.Verify(public_key, message, signature)` accepts | `0x0000000000000000000000000000000000000000000000000000000000000001` (32 bytes) |
| `len(input) == INPUT_LENGTH` and `FAEST.Verify` rejects | empty |
| `len(input) != INPUT_LENGTH`, including empty input | empty |

### Gas

The precompile charges `FAEST_VERIFY_COST` (`340000`) gas on every call,
before it inspects the input, whatever the input length and whether or not the
signature is valid. If less than `FAEST_VERIFY_COST` gas is available to the
call, the call fails with an exceptional halt like any precompile out of gas
and consumes all gas passed to it.

### Error cases

The precompile MUST NOT revert. Every input other than a valid
5,124-byte input returns empty output and consumes `FAEST_VERIFY_COST`:

- input shorter or longer than 5,124 bytes, including empty input;
- a public key that `FAEST.Verify` rejects;
- a signature that does not verify, including nonzero padding bits in the
  challenge and a decommitment that does not match the challenge.

Callers MUST check both the call status and the output: a successful call with
empty output means "not valid".

### Pseudocode

```python
def faest_verify(input: bytes, gas: int) -> bytes:
    if gas < FAEST_VERIFY_COST:
        raise OutOfGas
    if len(input) != INPUT_LENGTH:
        return b""
    public_key = input[0:32]
    message = input[32:64]
    signature = input[64:5124]
    if FAEST_EM_128f.verify(public_key, message, signature):
        return (1).to_bytes(32, "big")
    return b""
```

## Rationale

### FAEST

Post-quantum signature options for accounts and their costs:

- **SLH-DSA** (FIPS 205) is hash-based and already verifies in EVM code for
  about 0.68M gas with SHA-256, so it needs no precompile. Its signatures are
  larger (7,856 bytes for SLH-DSA-SHA2-128s against 5,060) and signing the
  short variant is much slower.
- **ML-DSA** (FIPS 204) and **Falcon** are lattice-based, with smaller
  signatures and their own precompile proposals. They rest on structured
  lattice assumptions.
- **FAEST** rests only on AES-128 as a one-way function and SHAKE, with a
  zero-knowledge proof (VOLE-in-the-head) instead of a lattice or a hash tree.
  It is an option for accounts that want symmetric-key assumptions with 32-byte
  public keys and signatures smaller than SLH-DSA's, and it is the one among
  these whose verification cannot be built from existing precompiles.

The precompile is one input to that choice; it does not exclude the others.

### Fixed gas

The input length is fixed, and verification does the same work for every
input: it rebuilds 16 GGM trees of fixed shape, computes the VOLE and checks
the AES circuit. Only the positions of the opened and hidden nodes depend on
the challenge; in the Solidity verifier, which mirrors that work, gas varies by
0.02% between signatures (measured). A fixed price is therefore exact enough
and lets wallets and `VERIFY` frames budget gas statically. Charging before the
length check makes malformed input cost the same as valid input.

### Gas cost

`FAEST_VERIFY_COST` is priced against `ecrecover` (3,000 gas) by CPU time,
measured on one Apple M3 Pro core:

| Quantity | value |
| --- | ---: |
| `ecrecover` through the ethrex precompile path | 20,750 ns (measured) |
| `fastfaest::verify`, native | 2,335,000 to 2,340,000 ns (measured) |
| `FAEST_VERIFY` through the ethrex precompile path | about 2,310,000 ns (measured) |
| ratio to `ecrecover` | 111.3 to 112.8 |
| 3,000 x ratio | 334,000 to 338,300 gas |
| `FAEST_VERIFY_COST` | 340,000 gas |

340,000 gas is the measured range rounded up; it buys about 145 Mgas per
second of FAEST verification against 145 Mgas per second for `ecrecover`. In
the reference implementation a `STATICCALL` with 340,000 gas succeeds and one
with 339,999 gas reverts (measured).

An `eth_estimateGas` of a transaction that calls `FAEST_VERIFY` directly with
test case 0 returns 439,781 gas on the reference implementation (measured; the
estimator stops within 1.5% of the exact value). Under the Amsterdam intrinsic
rules that ethrex applies at Hegota (EIP-2780, EIP-8038) the exact cost is
12,000 base + 3,000 recipient + 81,160 calldata (152 zero, 4,972 nonzero bytes
under EIP-2028) + 340,000 = 436,160 gas (estimate from the rules, not
measured). The EIP-7976 calldata floor for the same 5,124 bytes is 342,936 gas
and does not bind.

### 32-byte message

FAEST signs messages of any length, but an account signs a transaction hash.
Restricting the message to 32 bytes fixes the input length, so the gas is
fixed, and matches ERC-7913 `verify(bytes key, bytes32 hash, bytes signature)`
and the hash an EIP-8141 `VERIFY` frame checks. Callers hash longer messages
first. The precompile does not hash the message, so a signature over a 32-byte
digest verifies with any FAEST-EM-128f implementation given the same 32 bytes.

### Parameter set

FAEST-EM-128f is NIST security category 1. The Even-Mansour (EM) variants
make the AES key schedule public, which shortens the proof; the `f` ("fast")
variants trade longer signatures for faster signing and verification. The `s`
variants have shorter signatures but verify several times slower (about 6
times for EM-128s against EM-128f in the FAEST team's round-3 AVX2 benchmarks),
which would cost several times the gas. EM-128f has the shortest verification
of the 128-bit sets and a 32-byte public key. Higher categories have larger
keys and signatures and are out of scope.

### Round 2 and round 3

This EIP specifies FAEST round 2, the version of the official round-2 KAT
files and of the Rust `faest` crate `=0.3.0` used by the reference
implementation. FAEST advanced to round 3 of the NIST additional signatures
process in May 2026, and round 3 changes the scheme: a round-3 FAEST-EM-128f
signature is 4,170 bytes and round-2 signatures do not verify under round 3.
A precompile for round 3 or for a future standard would need a new input
length and new test vectors; see [Open questions](#open-questions).

## Backwards Compatibility

No backward compatibility issues are found. No precompile is assigned to
`0x00000000000000000000000000000000000001fa`; before `FORK` a call to it
behaves as a call to an empty account.

## Test Cases

[vectors/precompile/em128f-inputs.txt](../vectors/precompile/em128f-inputs.txt)
has 17 test cases, one per line: `<name> <input> <expected output>`, both in
`0x`-prefixed hex, with `0x` for empty output. Every case costs 340,000 gas.

The four valid inputs use the public keys of the first four entries of the
official round-2 KAT file (`vectors/fixtures/em128f.json`, counts 0 to 3); the
message is `keccak256` of the KAT message and the signature is a fresh
FAEST-EM-128f signature over that 32-byte message. For each of them the file
also has three invalid inputs:

| Case | input | expected output |
| --- | --- | --- |
| `<count>-valid` | 5,124 bytes | `0x00..01` (32 bytes) |
| `<count>-flipped-signature-byte` | last signature byte XOR `0x01` | empty |
| `<count>-short` | last byte removed, 5,123 bytes | empty |
| `<count>-long` | `0x00` appended, 5,125 bytes | empty |
| `empty` | 0 bytes | empty |

In addition, a `STATICCALL` with test case `0-valid` and 340,000 gas MUST
succeed with the valid output, and the same call with 339,999 gas MUST fail.

## Reference Implementation

- ethrex fork, branch `faest-precompile`: `faest_verify` in
  `crates/vm/levm/src/precompiles.rs` and `FAEST_VERIFY_COST` in
  `crates/vm/levm/src/gas_cost.rs`, behind the cargo feature `faest`;
  `scripts/check-faest` starts a Hegota dev node and checks every test case,
  `eth_config` and the 340,000 / 339,999 gas boundary.
- [fastfaest](../README.md): the Rust `verify` the precompile calls, a thin
  wrapper over the pure-Rust `faest` crate `=0.3.0` that reproduces the 100
  official round-2 KATs byte for byte, and the Solidity verifiers measured
  above.

## Security Considerations

### Assumptions

FAEST-EM-128f is secure if AES-128 used as a one-way function in
Even-Mansour form is hard to invert, SHAKE behaves as a random oracle, and the
VOLE-in-the-head proof is sound and zero-knowledge under the Fiat-Shamir
transform with the round-2 parameters. These are symmetric-key assumptions;
no number-theoretic or lattice assumption is involved.

### Not standardised

FAEST is a candidate in the NIST additional signatures process, not a NIST
standard. Its analysis is younger than that of SLH-DSA or ML-DSA, and the
scheme changed between rounds. A cryptanalytic result against round 2 would
leave accounts that depend on this precompile without a fix other than
migrating keys; accounts SHOULD keep a way to rotate to another scheme.

### Consensus

Every client must accept exactly the same signatures. The reference
implementation relies on one Rust crate; at least one independent
implementation checked against the official KATs and the test cases above is
needed before activation. Verification uses only public data, so it is NOT
REQUIRED to run in constant time.

### Denial of service

The gas is constant and charged before the input is read, so no input costs
more CPU per gas than another: malformed and invalid inputs cost the full
340,000 gas. The price is set so that a block filled with `FAEST_VERIFY` calls
takes about as long as one filled with `ecrecover`: at a 60M gas block, 176
calls at 2.34 ms each take about 413 ms against 20,000 `ecrecover` calls at
20.75 µs, about 415 ms (estimate from the measured timings, Apple M3 Pro).

### Slower hardware

The timings are from one Apple M3 Pro core with the pure-Rust `faest` crate.
Nodes with slower cores, or without the AES instructions an implementation
uses, verify proportionally slower; the gas price holds as long as `ecrecover`
slows down by a similar factor. The FAEST team's optimised AVX2
implementation is roughly an order of magnitude faster than the crate used
here (different CPU and round, not comparable directly), so the price is
conservative for optimised clients.

### Scheme changes

The round-2 and round-3 schemes are incompatible. If the precompile were to
follow a later round or the final standard at the same address, existing
signatures would stop verifying. A change of scheme MUST use a new address or
a new input length, never a silent change at this address.

## Open questions

- **Warm address.** The specification puts `FAEST_VERIFY_ADDRESS` in the
  warm set like every precompile (EIP-2929). The reference implementation
  does not: ethrex warms only the contiguous range `0x01` to `0x11` and
  `0x100`, so the first call to `0x1fa` in a transaction pays the cold account
  access cost (3,000 gas under EIP-8038 at Amsterdam and later, 2,600 before).
  The implementation should add the address to its warm precompile set.
- **Mempool.** 340,000 gas exceeds `MAX_VERIFY_GAS = 100_000` of EIP-8141.
  Whether EIP-8141 should raise the budget for known precompiles, meter proof
  verification separately, or leave FAEST accounts to alternative mempools is
  open.
- **Round 3.** Whether to specify round 3 (4,170-byte EM-128f signatures)
  instead of round 2, or wait for a NIST standard.
- **Price.** The price comes from one machine and one implementation.
  Benchmarks of independent and optimised implementations on reference
  hardware could lower it.
- **Calldata.** The 5,124-byte input of test case 0 costs 81,160 gas of
  calldata under EIP-2028, and its EIP-7976 floor tokens cost 327,936 gas.
  The floor does not bind while the transaction also pays the 340,000 gas
  of verification, but a FAEST signature makes calldata about a fifth of the
  cost of a minimal FAEST transaction, and a later calldata repricing would
  change that share.
- **Feature gate.** The reference implementation compiles the precompile only
  with the cargo feature `faest`; a client without it does not have the
  precompile at Hegota and forks off.

## Copyright

Copyright and related rights waived via [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
