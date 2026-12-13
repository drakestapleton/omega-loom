# omega-loom Documentation and Sibling Pin Sync Receipt (2026-12-13)

This dated observation (`2026-12-13`) records the synchronization of `AGENTS.md`, `PIN`, `README.md`, and `SHA256SUMS.txt` in `omega-loom` to reflect completed `M13` and Omega Artisan (`A3..A5`, `A9`) milestones and live sibling repository heads.

- Canonical `LICENSE` SHA-256: `c4cdd93ac70fe25b664c71dff5380032ad3d6b0b4474c43ad4d0edf7c7881fb2` (`Apache-2.0 WITH LLVM-exception` + `NOTICE`).

## Changes Applied

1. `AGENTS.md`: updated scope from `M0-M8` to `M0-M13 + W1 + Omega Artisan (A3..A5, A9)` and documented read-only sibling integration with `omega-mv` (`artisan_breaker` A8), live `:18140` `omega-mind4d`, and bare canonical `omega-verdant` (`~/git/omega-verdant.git`, Omega Studio).
2. `PIN`: updated `OMEGA_MIND4D_HEAD` from `445f6d1a65e07a063971b1402a192f55530a5ac7` to live landed `7b79c57380bf3026dfdf3f555c57bba60f437cdf` while leaving pinned `omc` (`6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`) untouched.
3. `README.md`: added the **Omega Artisan (A3..A5, A9) & Live Ecosystem Links** section summarizing A3, A4, A5, and A9 gates and sibling links.
4. `SHA256SUMS.txt`: refreshed hashes for `AGENTS.md`, `PIN`, and `README.md`.

## Verification Receipts

- `sh tests/gate_a9.sh`: `OMEGA_LOOM_A9_GATE_PASS` (`10/10` steps, including `tests/gate_a5.sh` + A4/A3 zero-regression check and all 7 fail-closed negative controls `rc=73/70/61/62`; live GB10 GPU verdict remains `NOT_RUN` due to external VFIO ring `rc=77`, `XID_DELTA=0`).
- `node ~/workspace/omega-harness/cli/dist/receipt-lint-cli.js check AGENTS.md README.md docs/evidence/rcca-doc-sync-2026-12-13/RECEIPT.md`: `RECEIPT_LINT PASS` (`0` errors, `0` warnings).
- `sha256sum -c SHA256SUMS.txt` and `sha256sum -c docs/evidence/rcca-doc-sync-2026-12-13/SHA256SUMS.txt` from repository root: 100% `OK`.
