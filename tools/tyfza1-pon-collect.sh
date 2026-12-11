#!/bin/sh
# TYFZA1 read-only PON bring-up collector. No MTD/UBI writes, register writes, or service restarts.
set -eu
OUT=${1:-/tmp/tyfza1-pon-$(date +%Y%m%d-%H%M%S)}
umask 077
mkdir -p "$OUT"
run() { name=$1; shift; "$@" >"$OUT/$name" 2>&1 || echo "exit=$?" >>"$OUT/$name"; }
run uname uname -a
run cmdline cat /proc/cmdline
run dmesg dmesg
run pon_sysfs sh -c 'find /sys -type f \( -path "*/rtl9617c-pon/*" -o -name "state" -o -name "serdes" -o -name "serdes_registers" -o -name "factory_serial_number" \) -print -exec sh -c '\''for f do echo "### $f"; cat "$f" 2>&1 || true; done'\'' sh {} +'
if [ -d /sys/kernel/debug/rtl9617c-pon ]; then
  run pon_debugfs sh -c 'find /sys/kernel/debug/rtl9617c-pon -maxdepth 1 -type f -print -exec sh -c '\''for f do echo "### $f"; cat "$f" 2>&1 || true; done'\'' sh {} +'
fi
run gpio sh -c 'for f in /sys/kernel/debug/gpio /sys/class/gpio/*/{direction,value,active_low}; do [ -e "$f" ] && { echo "### $f"; cat "$f"; }; done'
run i2c i2cdetect -l
run modules sh -c 'lsmod; find /sys/bus/i2c/devices -maxdepth 2 -type f -name modalias -print -exec cat {} \;'
run bootlog sh -c 'logread 2>/dev/null || true'
sha256sum "$OUT"/* >"$OUT/SHA256SUMS"
printf '%s\n' "$OUT"