# fastfaest

FAEST EM-128f post-quantum signatures: a thin Rust wrapper over the pure-Rust `faest` crate, with WebAssembly bindings for Node.js and an on-chain verifier in Solidity. Many agents work on master at once.

## Code

- Rust: the `faest` crate is pinned to an exact version; the wrapper adds no cryptography of its own. Only FAEST EM-128f is in scope.
- Keep code simple and changes small. Match surrounding code; preserve unrelated work.
- No comments and no doc comments, anywhere. Code names the spec quantity.
- TigerStyle: assert arguments, results and invariants, paired pre/postconditions, split compound asserts (one condition per assert); bounded loops with named bounds; no magic numbers (name every constant for the FAEST spec quantity it is); no hidden fallbacks, truncation or clamping; typed errors for bad external input (lengths), panics only for broken internal invariants.
- Malformed external input returns a typed error or `false`, never a panic.
- Small functions (about 70 lines), whole-word names, units last.
- Output must be byte-identical to the official FAEST KATs.

## Checks

- `scripts/check` is the gate for every commit: builds, replays the official KAT file through Rust and WebAssembly byte-exact, runs the Node example, `cargo fmt --check`. It exits nonzero on any mismatch.
- No unit tests: no `#[test]`, no `tests/` directories, no test frameworks. Correctness is checked only by `scripts/check` against the KAT files.
- No GitHub Actions workflows and no tests in CI.
- Commit small to master, `git pull --rebase` before push, never force-push.
- Commit messages are exactly one line: `type(scope): summary`. No body, no trailers.
- Repository is public: no internal links or names, no security findings.
