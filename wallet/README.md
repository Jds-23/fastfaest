# fastfaest wallet

A passkey wallet for FAEST EM-128f accounts on the local EIP-8141 devnet
([devnet](../devnet/README.md)). Vite, React and viem, on top of
[`@fastfaest/sdk`](../sdk/README.md) and the `fastfaest/web` WebAssembly binding.

1. **Create**: a passkey with the WebAuthn PRF extension. Its PRF output (salt
   `SHA-256("fastfaest wallet prf v1")`) goes to a Web Worker, which runs
   HKDF-SHA256 to a 32-byte FAEST secret key (retrying with an attempt counter in
   `info` if the bytes are not a valid key, at most 64 times). The wallet shows the
   counterfactual address from `FaestAccountFactory.addressOf`.
2. **Deploy**: the devnet deployer calls `createAccount{value: 1 ETH}`, so the
   account is born staked in the ERC-8421 staking registry. Devnet only: the
   deployer key is the public throwaway key of the devnet.
3. **Dashboard**: address, balance (0 ETH: the whole creation value is stake),
   stake and unstake delay, and the sidecar faucet.
4. **Send**: a sponsored frame transaction, `VERIFY(EXECUTION)` +
   `VERIFY(PAYMENT)` by the `SponsorPaymaster` + `SENDER(execute(...))`, signed in
   the worker. It is simulated, sent to the canonical mempool (rejected), sent to
   the sidecar (admitted) and waited for.
5. **Transaction**: frames with gas used and status, `VERIFY` gas, payer and a
   link to the devnet explorer (`http://localhost:5173/tx/<hash>`).
6. **Why alt mempool**: the canonical rejection next to the sidecar admission, with
   `VERIFY` at about 363,000 gas against EIP-8141 `MAX_VERIFY_GAS` 100,000 and the
   ERC-8421 staked budget of 1,000,000.

## Requirements

- A browser and passkey provider with the WebAuthn PRF extension: Chrome or Edge
  with a platform authenticator, iCloud Keychain or Google Password Manager
  passkeys, or a FIDO2 security key with `hmac-secret`. Without PRF the wallet
  stops with `PRF_UNSUPPORTED`.
- The devnet up and deployed, so `devnet/addresses.json` exists. The build reads it
  and fails without it.
- Node.js 20.12 or newer, and the binding and SDK built.

## Run

```sh
devnet/up && devnet/deploy
(cd bindings/node && npm run build)
(cd sdk && npm ci && npm run build)
cd wallet && npm install && npm run dev
```

Open `http://localhost:5174`. Port 5173 is left to the devnet explorer.

## What is stored

`localStorage` key `fastfaest.wallet.v1` holds the passkey credential id
(base64url), the FAEST public key and the account address. The PRF output is
transferred to the worker and zeroed; the secret key exists only in the worker's
memory and is zeroed on **Lock**. Every page load starts locked: unlock with the
same passkey, and the wallet checks the derived public key against the stored one.

The faucet sends a plain transfer, and a `FaestAccount` has no `receive`, so fund
an externally owned address with it, not the account.
