# FAEST smart accounts for EIP-8141

EIP-8141 frame-transaction accounts whose only key is a FAEST-EM-128f public
key, verified by the `FAEST_VERIFY` precompile
([docs/EIP-faest-precompile.md](../docs/EIP-faest-precompile.md)) at
`0x00000000000000000000000000000000000001fa`. The precompile exists only on
the ethrex fork with the `faest` feature and Hegota active.

The contracts follow the
[mempool workshop](https://github.com/forshtat/mempool-workshop): vanilla solc
0.8.28 and `HegotaSupport` from the npm package `@forshtat/hegota-support`
(one Yul helper per frame opcode, devnet `ERC8421_WORKSHOP`).

| Contract | Role |
|---|---|
| `FaestAccount` | immutable 32-byte FAEST public key. Its constructor stakes `stake` of its creation value in the ERC-8421 staking registry with `unstakeDelaySec`; the rest stays as balance. Its fallback is the `VERIFY` frame: it checks the FAEST signature over the frame transaction's signature hash and approves. `execute` and `executeBatch` run calls from a `SENDER` frame. `isValidSignature` is ERC-1271 through the precompile. |
| `FaestAccountFactory` | constructed with the staking registry, `unstakeDelaySec` and `accountStake`. `createAccount(publicKey)` requires `msg.value >= accountStake` and deploys a `FaestAccount` with CREATE2, salt = public key, forwarding `msg.value`, so every account is born staked; `addressOf(publicKey)` predicts the address. |
| `SponsorPaymaster` | approves `PAYMENT` for any frame transaction whose maximum cost (`TXPARAM 0x06`, an ethrex extension) is at most the immutable `maxTransactionCost`. The owner withdraws ETH and manages the ERC-8421 stake in the staking registry (`addStake`, `unlockStake`, `withdrawStake`). |

## Frame transaction layout

The FAEST signature travels in signature entry 0 with scheme `ARBITRARY`
(`0x0`), an empty `signer` and an empty `msg`. The protocol does not check an
`ARBITRARY` entry, and the signature hash elides its `signature` bytes, so the
account signs `TXPARAM(SIG_HASH)` itself:

| Step | Opcode | Check |
|---|---|---|
| scheme | `SIGPARAM(0, SCHEME)` | `== 0` (`ARBITRARY`) |
| length | `SIGPARAM(0, SIGNATURE_LENGTH)` | `== 5060` |
| message | `TXPARAM(SIG_HASH)` | 32-byte signature hash |
| signature | `SIGDATACOPY(0, 5060, 0)` | 5,060 bytes |
| verify | `STATICCALL 0x1fa` with 340,000 gas, input `publicKey ‖ sigHash ‖ signature` | output is the 32-byte word `1` |
| scope | `FRAMEPARAM(TXPARAM(CURRENT_FRAME_INDEX), ALLOWED_SCOPE)` | `EXECUTION` or `EXECUTION_AND_PAYMENT` |
| approve | `APPROVE(scope)` | |

Self-paying:

```text
signatures: [ARBITRARY, signer 0x, msg 0x, FAEST signature (5,060 bytes)]
frames:     VERIFY(EXECUTION_AND_PAYMENT, target null, execution 400,000)
            SENDER(target null, data execute(...) or executeBatch(...))
```

Sponsored:

```text
frames:     VERIFY(EXECUTION, target null, execution 400,000)
            VERIFY(PAYMENT, target SponsorPaymaster, execution 50,000)
            SENDER(target null, data execute(...) or executeBatch(...))
```

A `SENDER` frame may also target any contract directly; the account is the
caller. `execute` and `executeBatch` accept only the account itself as caller
(a `SENDER` frame with a null target). Any malformed signature entry reverts
the `VERIFY` frame, which makes the transaction invalid.

Like the workshop contracts, the account and the paymaster have no `receive`:
a plain transfer runs the fallback outside a frame and fails. Fund an account
through `createAccount`'s `msg.value` and the paymaster through its creation
value or `deposit()`. Each contract deploys 7 helpers in its constructor, so
its nonce starts at 8.

## Gas

| Part of the `VERIFY` frame | gas |
|---|---:|
| `FAEST_VERIFY` | 340,000 |
| first access to `0x1fa` (cold in the ethrex fork) | 3,000 |
| five cold helper calls (`SIGPARAM`, `TXPARAM`, `SIGDATACOPY`, `FRAMEPARAM`, `APPROVE`) | about 15,000 |
| copies and memory for 5,060 + 5,124 bytes, ABI work | about 5,000 |
| total, estimated | about 365,000 |
| total, measured on the devnet ([devnet](../devnet/README.md)) | 366,758 |

Give the `VERIFY` frame 400,000 execution gas. That is more than EIP-8141's
`MAX_VERIFY_GAS = 100,000`, so ethrex's canonical mempool refuses the
transaction. ERC-8421 alternative mempools budget verification gas per entity
(100,000 unstaked, 1,000,000 staked), so a staked FAEST account is admitted
there. Accounts from `FaestAccountFactory` are staked at creation, so their
first frame transaction is already admitted. The 5,060-byte signature also costs about
80,000 gas of transaction data.

## Build and deploy

```sh
npm ci
forge build
```

```sh
PAYMASTER_OWNER=0x... \
PAYMASTER_MAX_TRANSACTION_COST_WEI=1000000000000000 \
PAYMASTER_FUNDING_WEI=10000000000000000 \
STAKING_REGISTRY=0xd51c04d7a0b01124e84de152f4e56d9eecb22d2f \
UNSTAKE_DELAY_SECONDS=86400 \
ACCOUNT_STAKE_WEI=1000000000000000000 \
forge script script/Deploy.s.sol --tc Deploy --rpc-url "$RPC_URL" --private-key "$PRIVATE_KEY" --broadcast
```

`0xd51c04d7a0b01124e84de152f4e56d9eecb22d2f` is the `NaiveStakingRegistry`
of the chain-1337 workshop devnet.
