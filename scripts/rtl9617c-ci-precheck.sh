#!/bin/sh
# Fast CI/precheck for RTL9617C. Does not compile or access hardware.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
fail=0
check(){ label=$1; shift; if "$@" >/dev/null 2>&1; then printf 'PASS %s\n' "$label"; else printf 'FAIL %s\n' "$label"; fail=1; fi; }
check config-present test -s "$ROOT/configs/rtl9617c-full.config"
check target-present test -d "$ROOT/target/linux/rtl9617c"
check workflow-pinned grep -q 'actions/checkout@' "$ROOT/.github/workflows/build-rtl9617c.yml"
check workflow-no-dev-trigger sh -c '! grep -Eq "branches:.*dev/rtl9617c-bugfix" "$1"' sh "$ROOT/.github/workflows/build-rtl9617c.yml"
check config-no-secrets sh -c '! grep -Eiq "^[[:space:]]*(PASSWORD|PASSWD|LOID|SECRET|PRIVATE_KEY)[=:]" "$1"' sh "$ROOT/configs/rtl9617c-full.config"
if git -C "$ROOT" diff --check; then printf 'PASS diff-check\n'; else printf 'FAIL diff-check\n'; fail=1; fi
exit "$fail"
