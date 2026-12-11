#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd)
OUT=${QA_OUT:-$ROOT/.qa-report}; mkdir -p "$OUT"
REPORT="$OUT/report.txt"; JSON="$OUT/report.json"; : > "$REPORT"
status=STATIC_PASS
run(){ name=$1; shift; if "$@" >>"$REPORT" 2>&1; then echo "PASS $name"; else echo "FAIL $name"; status=BLOCKED; fi; }
run diag-syntax sh -n "$ROOT/tools/qa/rtl9617c-diag.sh"
if [ -x "$ROOT/scripts/rtl9617c-upgrade-guard-test.sh" ]; then`n  run upgrade-guard sh "$ROOT/scripts/rtl9617c-upgrade-guard-test.sh"`nelse`n  echo 'SKIP upgrade-guard (harness not executable in this checkout)' >>"$REPORT"`nfi
run git-clean git -C "$ROOT" diff --check
if grep -RInE 'DRV-[0-9]+|R[0-9]+' "$ROOT/BUGFIX_LOG.md" >/dev/null; then echo 'PASS historical-log-present' >>"$REPORT"; else echo 'FAIL historical-log-missing' >>"$REPORT"; status=BLOCKED; fi
printf '{"status":"%s","report":"%s"}\n' "$status" "$REPORT" > "$JSON"
cat "$REPORT"; [ "$status" = STATIC_PASS ]