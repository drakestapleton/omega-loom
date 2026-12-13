# AGENTS.md: omega-loom Engineering & Safety Contract

Repository: `/home/drakestapleton/workspace/omega-loom`
License: `Apache-2.0 WITH LLVM-exception` (see `LICENSE` and `NOTICE`)
Scope: Milestones M0-M13 + W1 + Omega Artisan (A3..A5, A9) (CPU-first Pure Seeded OM-2)

## 1. Non-Negotiable Engineering Floor

1. **Pure Seeded OM-2 ONLY:** All compute, binary parsers, manifest verifiers, interval certifiers, interference analyzers, and proof-bridge utilities MUST be written in Pure Seeded OM-2 (`.om`) and compiled with the pinned AArch64 compiler `~/omega-mv/seed/out/omc` (`sha256: 6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`, recorded in `PIN`).
2. **Zero Legacy/Scripting Compute:** Zero `.c`, `.h`, or `.py` compute files are permitted in this repository (strictly enforced by milestone test gates). Thin POSIX shell runners (`tests/test_m*.sh`) may ONLY orchestrate compiled OM-2 binaries, `omega-inspector`, `lean`, `evidentia_*`, and `receipt-lint-cli.js`.
3. **Zero Static Hazards:** Every `.om` source file MUST pass `~/.local/bin/omega-inspector scan --strict --json <file.om>` with exit code `0`, verdict `CLEAN`, and `call_cycles=0` before compilation or landing.
4. **Zero Kernel Forks & Sibling Integration:** Never fork or modify `omega-evidentia` (patched `2b4737d`, re-validated from `v1.0.0` `f85e148` after `EVID-SOUNDNESS-002`), `omega-helix`, `omega-mind4d`, `omega-verdant`, `omega-mv`, or `omega-droids` internals from inside `omega-loom`. Consume their pinned binaries and verified wire formats read-only as recorded in `PIN`:
   - `omega-mv` (`~/omega-mv`): pinned `seed/out/omc` compiler and `artisan_breaker` (`A8` blind neural recipe verifier).
   - `omega-mind4d` (`~/workspace/omega-mind4d`, live `:18140`): `OM4D02` graph slab engine and interactive Artisan Composition Surface (`/api/artisan/surface`).
   - `omega-verdant` (**Omega Studio**, bare canonical repo `~/git/omega-verdant.git`): `OM4D02`/`OMLS01` Studio bridge consumer.
5. **CPU-First Discipline (M0-M13 + Artisan A3..A5, A9):** Milestones M0-M13 and Artisan neural milestones A3..A5 and A9 execute strictly on CPU (`GPU_VERDICT=NOT_RUN` while external VFIO ring `rc=77` remains blocked).
   - NEVER touch the GB10 GPU, `/dev/vfio/20`, VFIO IOMMU groups, or live serving process PID `198589`.
   - NEVER touch UEFI NVRAM (`efibootmgr`, `/sys/firmware/efi/efivars`, `/boot/efi/EFI/*`) or SPI/MTD flash (`flashrom`, `fwupdmgr`, `/dev/mtd*`, `/dev/spidev*`).
   - NEVER mutate Astra Cortex or live model checkpoints/strands on disk (strictly read-only access to `~/.local/opt/ollm/`, `~/.local/share/omega-droids/strands/`, and `~/work/`).
6. **Hard Command Timeouts & Safe Process Ops:**
   - Wrap all builds, solvers, proof checkers, and tests in `timeout --kill-after=10s 120s`.
   - Never run `pkill -f`; use `pkill -x <procname>` only for processes owned by this workspace.
   - Apply 2-strike stop-and-decompose on repeated failures or timeouts.

## 2. Verification, Honesty, and Documentation Rules

1. **Dual-Check Honesty (`receipts/M0_EVIDENTIA_AUDIT.tsv`):**
   - Never weaken a mathematical theorem to force it through `omega-evidentia v1.0.0`.
   - Only obligations classified `EVIDENTIA_SUPPORTED_DUAL` may carry `DUAL_VERIFIED` (requiring `.espec` -> `OMEV01` + Lean 4 + `evidentia_frontend verify-dual` `rc=0` + `--neg-flip-ge-gt` `rc=81`).
   - Obligations classified `LEAN_ONLY_EVIDENTIA_UNSUPPORTED` MUST be proved in full Lean 4.36.0 (`0 sorry`, `0 native_decide`, `axioms: [propext, Classical.choice, Quot.sound]`, broken-model `negative_controls` refuted) and labeled honestly as `LEAN_VERIFIED`. GPU execution remains `NOT_RUN` through M8.
2. **Receipt Separation (`spec/OMLOOM01.md`):** Keep `IDEAL_ALGEBRA`, `DETERMINISTIC_EXECUTABLE`, `CROSS_TARGET_PARITY`, and `BEHAVIORAL_AGREEMENT` strictly separated. Empirical results NEVER promote to mathematical theorems.
3. **Mandatory Broken-Variant Negative Controls (`spec/epistemic-contract.md`):** Every milestone MUST execute its active negative controls and confirm fail-closed non-zero exit codes with zero receipt mutation.
4. **Markdown & Receipt Linting:**
   - Zero em dashes or en dashes in any Markdown or TSV file.
   - Every Markdown spec, README, and receipt MUST pass `node ~/workspace/omega-harness/cli/dist/receipt-lint-cli.js check <files...>` with exit code `0`.
   - Distinguish verified evidence from `NOT_RUN` honestly; zero victory laps on unfinished milestones.
5. **Immutable Pinning & Checksums:** Refresh `SHA256SUMS.txt` at every milestone close and verify `sha256sum -c SHA256SUMS.txt` passes 100% before committing.
