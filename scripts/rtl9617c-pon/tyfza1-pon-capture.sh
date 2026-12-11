#!/bin/sh
# TYFZA1 PON bring-up capture. Read-only, disabled unless explicitly invoked.
set -u
base=${RTL_PON_SYSFS:-/sys/bus/platform/devices/rtl9617c-pon}
out=${RTL_PON_LOG:-/tmp/rtl9617c-pon-$(date +%s).log}
mkdir -p "$(dirname "$out")" 2>/dev/null || true
exec >"$out" 2>&1
printf '%s\n' "TYFZA1 PON diagnostic $(date -u +%FT%TZ)"
for f in state led_state optical transceiver serdes activation fec mpcp pdc puc traffic data_path factory_serial_number active_serial_number; do
 [ -r "$base/$f" ] && { printf '\n[%s]\n' "$f"; cat "$base/$f"; }
done
printf '\n[devices]\n'; readlink -f "$base" 2>/dev/null || true
printf '\n[pinctrl-gpio]\n'; grep -R . /sys/kernel/debug/pinctrl/*/pinmux-pins 2>/dev/null | grep -Ei 'pon|tx|los|fault|laser|bosa' || true
printf '\n[gpio]\n'; grep -R . /sys/kernel/debug/gpio 2>/dev/null | grep -Ei 'pon|tx|los|fault|laser|bosa' || true
printf '\n[dmesg]\n'; dmesg | grep -Ei 'rtl9617c|pon|ploam|omci|bosa|serdes|i2c|o[1-5]' | tail -n 400
printf '\n[event trace]\n'; [ -r "$base/events" ] && cat "$base/events"
printf '\nlog=%s\n' "$out"