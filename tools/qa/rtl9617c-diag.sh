#!/bin/sh
# RTL9617C read-only field diagnostic. Sensitive values are redacted.
set -u
OUT=${1:-/tmp/rtl9617c-diag-$(date +%Y%m%d-%H%M%S)}
umask 077; mkdir -p "$OUT" || exit 2
redact(){ sed -E 's/(SN|LOID|PASSWORD|PASSWD|SECRET|KEY|SERIAL)[=:][^ ]+/***REDACTED***/Ig'; }
collect(){ n=$1; shift; { echo "## $n"; "$@" 2>&1 || echo "[command_failed:$?]"; } | redact >"$OUT/$n.txt"; }
collect identity sh -c 'ubus call system board; cat /etc/openwrt_release 2>/dev/null'
collect pon sh -c 'ubus -S call omci status; ubus -S call pon status; dmesg | grep -Ei "pon|omci|gpon|epon|o[0-5]"'
collect optics sh -c 'for f in /sys/class/phy/*/uevent /sys/class/net/*/device/uevent; do [ -r "$f" ] && cat "$f"; done'
collect wifi sh -c 'iw dev 2>/dev/null; iwinfo 2>/dev/null'
collect dma_irq sh -c 'cat /proc/interrupts; grep -Ei "dma|rtl|pon|wlan" /proc/interrupts'
collect flow sh -c 'ubus -S call flow_offload status; nft list ruleset 2>/dev/null | grep -Ei "flow|offload"'
collect memory sh -c 'cat /proc/meminfo; free 2>/dev/null'
collect thermal sh -c 'for f in /sys/class/thermal/thermal_zone*/temp; do echo "$f $(cat "$f" 2>/dev/null)"; done'
collect boot sh -c 'dmesg; logread 2>/dev/null | tail -n 500'
sha256sum "$OUT"/* > "$OUT/SHA256SUMS" 2>/dev/null
printf '%s\n' "$OUT"