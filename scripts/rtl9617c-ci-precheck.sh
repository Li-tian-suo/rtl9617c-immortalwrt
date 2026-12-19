#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-only
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd -P)
cd "$root"
fail=0
check() {
    label=$1
    shift
    if "$@"; then
        echo "PASS $label"
    else
        echo "FAIL $label" >&2
        fail=1
    fi
}
config=configs/rtl9617c-full.config
workflow=.github/workflows/build-rtl9617c.yml
check config-present test -s "$config"
check target-present test -s target/linux/rtl9617c/Makefile
check profiles sh scripts/rtl9617c-profile-consistency.sh
check workflow python3 - "$workflow" <<'PY'
import re
import sys
import yaml

with open(sys.argv[1], encoding="utf-8") as stream:
    workflow = yaml.load(stream, Loader=yaml.BaseLoader)
push = workflow["on"]["push"]
if not isinstance(push, dict) or push.get("branches") != ["master"]:
    sys.exit("expected master-only push filter")
uses = [step["uses"] for job in workflow["jobs"].values()
        for step in job.get("steps", []) if "uses" in step]
if not any(ref.startswith("actions/checkout@") for ref in uses):
    sys.exit("checkout missing")
for ref in uses:
    if not ref.startswith("./") and not re.fullmatch(r"[^@]+@[a-fA-F0-9]{40}", ref):
        sys.exit("unpinned action")
PY
check config-no-secrets awk '
    toupper($0) ~ /^[[:space:]]*(EXPORT[[:space:]]+)?(PASSWORD|PASSWD|LOID|SECRET|PRIVATE_KEY)[[:space:]]*[=:]/ { exit 1 }
' "$config"
# A Windows linked checkout has a drive-letter gitdir pointer.
# Use native Git for Windows on DrvFS, including the parent checkout.
case "$root" in
    /mnt/[a-z]/*)
        if command -v wslpath >/dev/null && command -v git.exe >/dev/null; then
            check diff-check git.exe -C "$(wslpath -w "$root")" diff --check HEAD --
            exit "$fail"
        fi
        ;;
esac
check diff-check git diff --check HEAD --
exit "$fail"
