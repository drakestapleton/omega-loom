#!/usr/bin/env bash
set -euo pipefail

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$ROOT"

SKIP_SUMS=0
for arg in "$@"; do
  case "$arg" in
    --skip-sums) SKIP_SUMS=1 ;;
    *) echo "FAIL: unknown argument '$arg'" >&2; exit 2 ;;
  esac
done

OMC="${OMC:-/home/drakestapleton/omega-mv/seed/out/omc}"
EXP_OMC_SHA="6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173"
INSPECTOR="${INSPECTOR:-/home/drakestapleton/.local/bin/omega-inspector}"
EVID_KERNEL="${EVID_KERNEL:-/home/drakestapleton/workspace/omega-evidentia/build/evidentia_kernel}"
EXP_EVID_KERNEL_SHA="0e664d3d3f6fd46e84827787ae446e7ca0c2f436aebf121c8f967574a6057cc8"
LINTER="${LINTER:-/home/drakestapleton/workspace/omega-harness/cli/dist/receipt-lint-cli.js}"

echo "=== omega-loom Milestone M0 Verification Gate ==="

# 1. Verify canonical license & zero forbidden compute languages (.c/.h/.py)
EXP_LIC="c4cdd93ac70fe25b664c71dff5380032ad3d6b0b4474c43ad4d0edf7c7881fb2"
GOT_LIC="$(sha256sum LICENSE | awk '{print $1}')"
if [ "$GOT_LIC" != "$EXP_LIC" ]; then
  echo "FAIL: LICENSE sha256 mismatch ($GOT_LIC != $EXP_LIC)" >&2
  exit 1
fi
[ -s NOTICE ] || { echo "FAIL: missing NOTICE" >&2; exit 1; }

FORBIDDEN="$(find . -path ./.git -prune -o \( -name '*.c' -o -name '*.h' -o -name '*.py' \) -print)"
if [ -n "$FORBIDDEN" ]; then
  echo "FAIL: forbidden .c/.h/.py files detected:" >&2
  echo "$FORBIDDEN" >&2
  exit 1
fi
echo "PASS: canonical LICENSE verified and 0 .c/.h/.py files in repository"

# 2. Verify pinned omc SHA-256
GOT_OMC_SHA="$(sha256sum "$OMC" | awk '{print $1}')"
if [ "$GOT_OMC_SHA" != "$EXP_OMC_SHA" ]; then
  echo "FAIL: pinned omc sha256 mismatch ($GOT_OMC_SHA != $EXP_OMC_SHA)" >&2
  exit 1
fi
echo "PASS: pinned omc verified ($GOT_OMC_SHA)"

# 3. Static scan src/loom_inventory.om via omega-inspector (strict, CLEAN, call_cycles=0)
INSP_OUT="$(timeout --kill-after=10s 120s "$INSPECTOR" scan --strict --json src/loom_inventory.om)"
echo "$INSP_OUT" | grep -q '"verdict":"CLEAN"' || {
  echo "FAIL: omega-inspector did not return CLEAN: $INSP_OUT" >&2
  exit 1
}
echo "$INSP_OUT" | grep -q '"call_cycles":0' || {
  echo "FAIL: omega-inspector reported non-zero call_cycles: $INSP_OUT" >&2
  exit 1
}
echo "PASS: omega-inspector strict scan CLEAN (call_cycles=0)"

# 4. Compile src/loom_inventory.om -> build/loom_inventory
mkdir -p build
timeout --kill-after=10s 120s "$OMC" < src/loom_inventory.om > build/loom_inventory.tmp
chmod +x build/loom_inventory.tmp
mv -f build/loom_inventory.tmp build/loom_inventory
echo "PASS: compiled src/loom_inventory.om -> build/loom_inventory"

# 5. Run live binary & compatibility inventory auditor
INV_OUT="$(timeout --kill-after=10s 120s ./build/loom_inventory)"
echo "$INV_OUT"
echo "$INV_OUT" | grep -q '^LOOM_INVENTORY_PASS ' || {
  echo "FAIL: loom_inventory did not print LOOM_INVENTORY_PASS" >&2
  exit 1
}
echo "$INV_OUT" | grep -q 'sha256_nist_abc=PASS' || {
  echo "FAIL: SHA-256 NIST abc self-test missing" >&2
  exit 1
}

# Verify emitted TSV headers and non-empty structure
head -n 1 receipts/M0_CHECKPOINT_INVENTORY.tsv | grep -q '^artifact_id	tier	artifact_kind	path	symlink_target	file_bytes	sha256	magic	num_layout	V	T	D	H	F	L	B	G	LP	LC	NP	LV_eff	P_phys	P_eff	GF_params	base_h_u64	base_h_hex	payload_fnv_ok	notes$' || {
  echo "FAIL: M0_CHECKPOINT_INVENTORY.tsv header mismatch" >&2
  exit 1
}
head -n 1 receipts/M0_COMPATIBILITY_MATRIX.tsv | grep -q '^strand_id	source_dir	path	file_bytes	sha256	magic	base_h_u64	base_h_hex	L	D	f_exp	sid	qbits	num_layout	pbytes	hdr_fnv_ok	pay_fnv_ok	merkle_ok	compat_cpu_15_8m	compat_gb10_156m	matched_spine_id$' || {
  echo "FAIL: M0_COMPATIBILITY_MATRIX.tsv header mismatch" >&2
  exit 1
}
head -n 1 receipts/m0_om4d_shards.tsv | grep -q '^record_type	slug_or_src	kind_or_dst	rel_or_title	x_or_weight	y_or_gauge	z_evid	t_causal	epistemic_state	disposition	sha256_or_metric	provenance$' || {
  echo "FAIL: m0_om4d_shards.tsv OM4D02 header mismatch" >&2
  exit 1
}

CK_ROWS="$(tail -n +2 receipts/M0_CHECKPOINT_INVENTORY.tsv | wc -l | tr -d ' ')"
SP_ROWS="$(tail -n +2 receipts/M0_COMPATIBILITY_MATRIX.tsv | wc -l | tr -d ' ')"
SH_MEAS="$(tail -n +2 receipts/m0_om4d_shards.tsv | grep -c '	MEASURED	' || true)"
SH_ROWS="$(tail -n +2 receipts/m0_om4d_shards.tsv | wc -l | tr -d ' ')"
if [ "$CK_ROWS" -lt 10 ] || [ "$SP_ROWS" -lt 18 ] || [ "$SH_MEAS" -ne "$SH_ROWS" ] || [ "$SH_ROWS" -lt 60 ]; then
  echo "FAIL: unexpected row counts ck=$CK_ROWS sp2=$SP_ROWS shard_rows=$SH_ROWS measured=$SH_MEAS" >&2
  exit 1
fi

# Cross-verify Pure-OM-2 SHA-256 digests against independent sha256sum on anchors + tokenizers + synth.sp2
for check_pair in \
  "CPU_15.8M|/home/drakestapleton/.local/opt/ollm/omega-llm-15.8m-om2.ck|receipts/M0_CHECKPOINT_INVENTORY.tsv|7" \
  "TOK_CPU_15.8M|/home/drakestapleton/.local/opt/ollm/omega4096.bin|receipts/M0_CHECKPOINT_INVENTORY.tsv|7" \
  "TOK_GB10_156M|/home/drakestapleton/work/omega_principia_1/rung1/gen3_156m/merges4096.bin|receipts/M0_CHECKPOINT_INVENTORY.tsv|7" \
  "synth.sp2|/home/drakestapleton/.local/share/omega-droids/strands/synth.sp2|receipts/M0_COMPATIBILITY_MATRIX.tsv|5"; do
  IFS='|' read -r key path tsv col <<< "$check_pair"
  got_om="$(awk -F'\t' -v k="$key" -v c="$col" '$1==k {print $c}' "$tsv")"
  got_sys="$(sha256sum "$path" | awk '{print $1}')"
  if [ "$got_om" != "$got_sys" ]; then
    echo "FAIL: SHA-256 mismatch for $key (om2=$got_om sys=$got_sys)" >&2
    exit 1
  fi
done
echo "PASS: inventory TSVs & OM4D02 shard verified (ck_tok_rows=$CK_ROWS sp2_rows=$SP_ROWS shard_rows=$SH_ROWS all_measured=1)"

# 6. Run all 3 mandatory negative controls (rc=60/61/62) and assert zero receipt mutation
PRE_SUMS="$(sha256sum receipts/M0_CHECKPOINT_INVENTORY.tsv receipts/M0_COMPATIBILITY_MATRIX.tsv receipts/m0_om4d_shards.tsv)"

set +e
OUT60="$(timeout --kill-after=10s 120s ./build/loom_inventory --neg-bad-ck)"
RC60=$?
OUT61="$(timeout --kill-after=10s 120s ./build/loom_inventory --neg-corrupt-sp2)"
RC61=$?
OUT62="$(timeout --kill-after=10s 120s ./build/loom_inventory --neg-base-mismatch)"
RC62=$?
set -e

if [ "$RC60" -ne 60 ] || [ "$RC61" -ne 61 ] || [ "$RC62" -ne 62 ]; then
  echo "FAIL: negative control exit codes got $RC60/$RC61/$RC62 (expected 60/61/62)" >&2
  echo "  60: $OUT60" >&2
  echo "  61: $OUT61" >&2
  echo "  62: $OUT62" >&2
  exit 1
fi

POST_SUMS="$(sha256sum receipts/M0_CHECKPOINT_INVENTORY.tsv receipts/M0_COMPATIBILITY_MATRIX.tsv receipts/m0_om4d_shards.tsv)"
if [ "$PRE_SUMS" != "$POST_SUMS" ]; then
  echo "FAIL: negative controls mutated receipts!" >&2
  exit 1
fi
echo "PASS: negative controls rejected cleanly (rc=60/61/62) with receipts untouched"
echo "  $OUT60"
echo "  $OUT61"
echo "  $OUT62"

# 7. Verify omega-evidentia v1.0.0 kernel --selftest & M0_EVIDENTIA_AUDIT.tsv
GOT_EVID_SHA="$(sha256sum "$EVID_KERNEL" | awk '{print $1}')"
if [ "$GOT_EVID_SHA" != "$EXP_EVID_KERNEL_SHA" ]; then
  echo "FAIL: evidentia_kernel sha256 mismatch ($GOT_EVID_SHA != $EXP_EVID_KERNEL_SHA)" >&2
  exit 1
fi
EVID_OUT="$(timeout --kill-after=10s 120s "$EVID_KERNEL" --selftest)"
echo "$EVID_OUT" | grep -q 'SELFTEST PASS\|PASS' || {
  echo "FAIL: evidentia_kernel --selftest did not pass: $EVID_OUT" >&2
  exit 1
}
AUDIT_ROWS="$(grep -v '^#' receipts/M0_EVIDENTIA_AUDIT.tsv | tail -n +2 | wc -l | tr -d ' ')"
if [ "$AUDIT_ROWS" -ne 31 ]; then
  echo "FAIL: M0_EVIDENTIA_AUDIT.tsv expected 31 obligation rows, got $AUDIT_ROWS" >&2
  exit 1
fi
echo "PASS: omega-evidentia v1.0.0 kernel --selftest PASS ($GOT_EVID_SHA) and M0_EVIDENTIA_AUDIT.tsv (31 obligations)"

# 8. Verify receipt-lint-cli.js (0 errors, 0 warnings) and 0 em/en dashes
LINT_FILES=(
  README.md
  AGENTS.md
  spec/OMLOOM01.md
  spec/composition.md
  spec/compatibility.md
  spec/independence.md
  spec/epistemic-contract.md
  receipts/M0_INVENTORY_RECEIPT.md
)
timeout --kill-after=10s 120s node "$LINTER" check "${LINT_FILES[@]}"

if grep -rnP '[\x{2013}\x{2014}]' "${LINT_FILES[@]}" receipts/*.tsv; then
  echo "FAIL: em/en dash found in markdown or TSV files!" >&2
  exit 1
fi
echo "PASS: receipt-lint-cli.js (0 errors) and 0 em/en dashes across all M0 docs and TSVs"

# 9. Verify M0 SHA256SUMS.txt if present and not skipped
if [ "$SKIP_SUMS" -eq 0 ] && [ -f SHA256SUMS.txt ]; then
  sha256sum -c SHA256SUMS.txt
  echo "PASS: SHA256SUMS.txt verified 100% OK"
fi

echo "OMEGA_LOOM_M0_GATE_PASS ck_tok_rows=$CK_ROWS sp2_rows=$SP_ROWS shard_rows=$SH_ROWS neg_ctrls=60/61/62 evidentia_obligations=$AUDIT_ROWS"
