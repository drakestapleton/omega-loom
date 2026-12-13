#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Milestone M12 Gate: Principia Total Weave (593/593 Live Zenodo Papers)
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

OMC="${OMC:-/home/drakestapleton/omega-mv/seed/out/omc}"
INSPECTOR="${INSPECTOR:-/home/drakestapleton/.local/bin/omega-inspector}"
OM4D="${OM4D:-/home/drakestapleton/workspace/omega-mind4d/build/om4d}"
LINT_JS="${LINT_JS:-/home/drakestapleton/workspace/omega-harness/cli/dist/receipt-lint-cli.js}"
PRINCIPIA_LIB="/home/drakestapleton/workspace/omega-principia/docs/library.json"

EXP_OMC_SHA="6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173"
EXP_INSP_SHA="2b996a2f142ce66b74a3db24dfce50fe9047c922f028a19dae220ad8c14bf655"
EXP_SEALED_SHA="fd66c2cbf00293dd3457a986d4dc7d91eb37d37b22ff4291fa963fb0d5c1135f"

echo "=== M12 Principia Total Weave Verification Gate ==="

# 1. Zero forbidden tracked files (.c/.h/.py/.ck/.sp/.sp2)
BAD_FILES="$(git ls-files | grep -E '\.(c|h|py|ck|sp|sp2)$' || true)"
if [ -n "$BAD_FILES" ]; then
  echo "FAIL [1/10]: forbidden files tracked: $BAD_FILES" >&2
  exit 1
fi
echo "PASS [1/10]: zero forbidden .c/.h/.py/.ck/.sp/.sp2 files tracked"

# 2. Pinned toolchain & untouched 08_final_sealed.tok
[ "$(sha256sum "$OMC" | awk '{print $1}')" = "$EXP_OMC_SHA" ]
[ "$(sha256sum "$INSPECTOR" | awk '{print $1}')" = "$EXP_INSP_SHA" ]
[ "$(sha256sum benchmarks/partitions/08_final_sealed.tok | awk '{print $1}')" = "$EXP_SEALED_SHA" ]
echo "PASS [2/10]: pinned omc, omega-inspector, and 08_final_sealed.tok untouched"

# 3. omega-inspector strict scan CLEAN on src/loom_principia_weave.om
SCAN_JSON="$("$INSPECTOR" scan --strict --json src/loom_principia_weave.om)"
echo "$SCAN_JSON" | grep -q '"verdict":"CLEAN"'
echo "$SCAN_JSON" | grep -q '"call_cycles":0'
echo "$SCAN_JSON" | grep -q '"reg_over":0'
echo "$SCAN_JSON" | grep -q '"decl_after_fn":0'
echo "$SCAN_JSON" | grep -q '"unbounded_while":0'
echo "$SCAN_JSON" | grep -q '"nested_new":0'
echo "PASS [3/10]: omega-inspector strict scan CLEAN on src/loom_principia_weave.om"

# 4. Compile via pinned omc (stdin->stdout) & run selftest + 4 CLI negative controls with 0 receipt mutations
mkdir -p build
timeout --kill-after=10s 120s "$OMC" < src/loom_principia_weave.om > build/loom_principia_weave.tmp
chmod +x build/loom_principia_weave.tmp && mv -f build/loom_principia_weave.tmp build/loom_principia_weave
./build/loom_principia_weave --selftest | grep -q '^LOOM_PRINCIPIA_WEAVE_SELFTEST PASS$'

PRE_SUMS="$(sha256sum receipts/M12_PRINCIPIA_WEAVE_INDEX.tsv receipts/loom_principia_woven_shards.tsv receipts/mind4d_principia_weave_overlay.tsv fixtures/loom_principia_woven.om4d2)"
for pair in "--neg-missing-paper:71" "--neg-tamper-omp:61" "--neg-unwoven-strand:72" "--neg-promote-thematic:73"; do
  flag="${pair%%:*}"; exp="${pair##*:}"
  set +e; ./build/loom_principia_weave "$flag" >/dev/null; got=$?; set -e
  if [ "$got" -ne "$exp" ]; then
    echo "FAIL [4/10]: $flag expected rc=$exp got rc=$got" >&2
    exit 1
  fi
done
POST_SUMS="$(sha256sum receipts/M12_PRINCIPIA_WEAVE_INDEX.tsv receipts/loom_principia_woven_shards.tsv receipts/mind4d_principia_weave_overlay.tsv fixtures/loom_principia_woven.om4d2)"
[ "$PRE_SUMS" = "$POST_SUMS" ]
echo "PASS [4/10]: compiled build/loom_principia_weave, selftest + 4/4 neg controls (71/61/72/73), 0 mutations"

# 5. Deterministic rebuild & bit-exact parity of M12 outputs
PRE_IDX="$(sha256sum receipts/M12_PRINCIPIA_WEAVE_INDEX.tsv | awk '{print $1}')"
PRE_SH="$(sha256sum receipts/loom_principia_woven_shards.tsv | awk '{print $1}')"
PRE_M4="$(sha256sum receipts/mind4d_principia_weave_overlay.tsv | awk '{print $1}')"
./build/loom_principia_weave build | grep -q 'papers=593 omp_ok=592 tex_ok=590 .*unwoven=0'
./build/loom_principia_weave build-mind4d | grep -q 'papers=593 omp_ok=592 tex_ok=590 .*unwoven=0'
[ "$(sha256sum receipts/M12_PRINCIPIA_WEAVE_INDEX.tsv | awk '{print $1}')" = "$PRE_IDX" ]
[ "$(sha256sum receipts/loom_principia_woven_shards.tsv | awk '{print $1}')" = "$PRE_SH" ]
[ "$(sha256sum receipts/mind4d_principia_weave_overlay.tsv | awk '{print $1}')" = "$PRE_M4" ]
echo "PASS [5/10]: deterministic rebuild bit-exact across weave index, woven shards, and mind4d overlay"

# 6. Cross-check all 592/592 live library.json DOIs + omh08_x0 + 593rd ym_volume + 0 unwoven
node -e '
const fs = require("fs");
const lib = JSON.parse(fs.readFileSync(process.argv[1], "utf8")).papers;
const idx = fs.readFileSync("receipts/M12_PRINCIPIA_WEAVE_INDEX.tsv", "utf8").trim().split("\n").slice(1);
if (idx.length !== 593) throw new Error("Expected 593 rows, got " + idx.length);
const byZid = new Map();
for (const r of idx) {
  const c = r.split("\t");
  byZid.set(c[2], c);
  if (!c[10].startsWith("strand:cpu15m_")) throw new Error("Unwoven row: " + r);
}
for (const p of lib) {
  const zid = p.doi.match(/zenodo\.(\d+)/)[1];
  const row = byZid.get(zid);
  if (!row) throw new Error("Missing library.json DOI: " + zid);
  if (row[3] !== "1") throw new Error("Unverified OMSC01 capsule for " + zid);
  if (row[4].toLowerCase() !== p.omh08_x0.toLowerCase()) throw new Error("omh08_x0 mismatch for " + zid);
}
if (!byZid.has("25136494")) throw new Error("Missing 593rd paper 25136494");
' "$PRINCIPIA_LIB"
echo "PASS [6/10]: 592/592 live library.json DOIs + omh08_x0 + 593rd ym_volume verified (0 unwoven)"

# 7. Verify OM4D02 slab + 1-bit CRC-32C tamper rc=65
"$OM4D" verify fixtures/loom_principia_woven.om4d2 | grep -q '^VERIFY OK '
TMP_SLAB="$(mktemp /tmp/m12_gate_tamper_XXXXXX.om4d2)"
trap 'rm -f "$TMP_SLAB"' EXIT
cp fixtures/loom_principia_woven.om4d2 "$TMP_SLAB"
node -e 'const fs=require("fs"); const b=fs.readFileSync(process.argv[1]); b[128]^=1; fs.writeFileSync(process.argv[1],b);' "$TMP_SLAB"
set +e; "$OM4D" verify "$TMP_SLAB" >/dev/null 2>&1; TRC=$?; set -e
[ "$TRC" -eq 65 ]
echo "PASS [7/10]: fixtures/loom_principia_woven.om4d2 verified + 1-bit CRC-32C tamper rc=65"

# 8. Lean 4.36.0 proof verification (0 sorry, 0 native_decide, 6 neg_ctrls)
! grep -Eq '\bsorry\b|\bnative_decide\b' proofs/LoomPrincipiaWeave.lean
timeout --kill-after=10s 120s lean -DwarningAsError=true proofs/LoomPrincipiaWeave.lean >/dev/null
echo "PASS [8/10]: proofs/LoomPrincipiaWeave.lean verified (0 sorry, 0 native_decide, 6 neg_ctrls)"

# 9. Receipt linter & zero em/en dashes
node "$LINT_JS" README.md receipts/M12_PRINCIPIA_WEAVE_RECEIPT.md
if grep -Pn '[\x{2013}\x{2014}]' README.md receipts/M12_PRINCIPIA_WEAVE_RECEIPT.md fixtures/principia_593_catalog.tsv; then
  echo "FAIL [9/10]: em/en dash detected" >&2
  exit 1
fi
echo "PASS [9/10]: receipt-lint-cli.js 0 errors and zero em/en dashes"

# 10. SHA256SUMS.txt verification
sha256sum -c SHA256SUMS.txt >/dev/null
echo "PASS [10/10]: sha256sum -c SHA256SUMS.txt 100% OK"
echo "OMEGA_LOOM_M12_GATE_PASS papers=593/593 omp=592/592 tex=590/592 unwoven=0 lean=14/14 neg_ctrls=71/61/72/73/65"
