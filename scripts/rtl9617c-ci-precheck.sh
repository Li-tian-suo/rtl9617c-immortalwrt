#!/bin/sh
# Fast CI/precheck for RTL9617C. Does not compile or access hardware.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
fail=0
check(){ label=$1; shift; if "$@" >/dev/null 2>&1; then printf 'PASS %s\n' "$label"; else printf 'FAIL %s\n' "$label"; fail=1; fi; }
check config-present test -s "$ROOT/configs/rtl9617c-full.config"
check target-present test -d "$ROOT/target/linux/rtl9617c"
workflow="$ROOT/.github/workflows/build-rtl9617c.yml"
config="$ROOT/configs/rtl9617c-full.config"
# Only grep status 1 means no match. Missing/unreadable inputs are failures.
absent() {
    if grep -Eiq "$1" "$2"; then return 1; else test "$?" -eq 1; fi
}
check target-selected grep -Fxq 'CONFIG_TARGET_rtl9617c=y' "$config"
check kernel-version grep -Eq '^KERNEL_PATCHVER[[:space:]]*:=[[:space:]]*6\.18$' "$ROOT/target/linux/rtl9617c/Makefile"
check feed-pinned grep -Eq '^src-git[[:space:]]+rtl9617c[[:space:]]+[^[:space:]]+\^[0-9a-f]{40}$' "$ROOT/feeds.conf.default"
check workflow-pinned grep -Eq '^[[:space:]-]*uses:[[:space:]]+actions/checkout@[0-9a-f]{40}([[:space:]]|$)' "$workflow"
check workflow-no-dev-trigger absent '^[[:space:]]*(branches:|-).*dev/rtl9617c-bugfix' "$workflow"
check config-no-secrets absent '^[[:space:]]*(CONFIG_)?(PASSWORD|PASSWD|LOID|SECRET|PRIVATE_KEY)[[:space:]]*[=:]' "$config"
check diff-check git -C "$ROOT" diff --check
check staged-check git -C "$ROOT" diff --cached --check
if [ -n "${1:-}" ]; then
    check committed-check git -C "$ROOT" diff --check "$1" HEAD --
fi
exit "$fail"
