#!/bin/sh
# Static consistency check for the RTL9617C image profiles.  This intentionally
# reads the source files instead of maintaining a second hand-written list.
set -eu
set -f

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
IMAGE="$ROOT/target/linux/rtl9617c/image/Makefile"
DTS_DIR="$ROOT/target/linux/rtl9617c/dts"
errors=0
profiles=$(sed -n 's/^TARGET_DEVICES += //p' "$IMAGE")
[ -n "$profiles" ] || { echo "no RTL9617C profiles found" >&2; exit 1; }

duplicates=$(printf '%s\n' "$profiles" | sort | uniq -d)
[ -z "$duplicates" ] || { echo "duplicate target: $duplicates" >&2; errors=1; }
seed=$(sed -n 's/^CONFIG_TARGET_DEVICE_rtl9617c_generic_DEVICE_\([a-zA-Z0-9_-]*\)=y$/\1/p' "$ROOT/configs/rtl9617c-full.config")
[ -n "$seed" ] || { echo "no enabled RTL9617C seed profiles" >&2; exit 1; }
for selected in $seed; do
  printf '%s\n' "$profiles" | grep -Fxq -- "$selected" || {
    echo "unknown seed profile: $selected" >&2; errors=1;
  }
done

for profile in $profiles; do
  block=$(sed -n "/^define Device\/$profile$/,/^endef/p" "$IMAGE")
  dts=$(printf '%s\n' "$block" | sed -n 's/^  DEVICE_DTS := //p')
  supported=$(printf '%s\n' "$block" | sed -n 's/^  SUPPORTED_DEVICES [:+]= //p')
  [ -n "$dts" ] || { echo "$profile: missing DEVICE_DTS" >&2; errors=1; continue; }
  [ -f "$DTS_DIR/$dts.dts" ] || { echo "$profile: missing $dts.dts" >&2; errors=1; }
  [ -n "$supported" ] || { echo "$profile: missing SUPPORTED_DEVICES" >&2; errors=1; }
  case "$profile" in
    tianyi_tyfza1_*)
      printf '%s\n' "$block" | grep -q 'RTL9617C_FXS_PACKAGES' || {
        echo "$profile: TYFZA1 profile lacks FXS package set" >&2; errors=1;
      }
      ;;
  esac
done

count=$(printf '%s\n' "$profiles" | wc -w | tr -d ' ')
printf 'rtl9617c profiles: %s\n' "$count"
[ "$errors" -eq 0 ]
