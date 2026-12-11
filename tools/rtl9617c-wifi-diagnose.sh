#!/bin/sh
# RTL9617C Wi-Fi read-only diagnostics and smoke checks.
# Does not change UCI, EEPROM, factory, RF calibration, or transmit limits.
set -u
fail=0
check_cmd() { command -v "$1" >/dev/null 2>&1 || { echo "MISSING $1"; fail=1; }; }
for c in iw ip uci logread; do check_cmd "$c"; done
printf '%s\n' '== wireless interfaces =='
iw dev 2>/dev/null || true
printf '%s\n' '== regulatory =='
iw reg get 2>/dev/null || true
printf '%s\n' '== link state =='
ip -br link 2>/dev/null | grep -E '(^| )wlan|phy|radio' || true
printf '%s\n' '== UCI wireless summary =='
uci -q show wireless 2>/dev/null | sed -E 's/(key|password)=.*/\1=<redacted>/' || true
printf '%s\n' '== recent wireless errors =='
logread 2>/dev/null | grep -Ei 'rtl|wfo|wifi|wlan|firmware|cfg80211|hostapd|wpa' | tail -n 80 || true
printf '%s\n' '== driver/firmware sysfs =='
for d in /sys/class/ieee80211/phy*; do [ -e "$d" ] || continue; printf '%s: ' "$d"; readlink "$d/device/driver" 2>/dev/null || echo unknown; done
exit "$fail"