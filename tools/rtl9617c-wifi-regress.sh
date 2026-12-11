#!/bin/sh
# Minimal static/runtime-safe checks for RTL9617C Wi-Fi integration.
set -eu
root=${1:-.}
grep -q 'rtl9617c-wifi' "$root/target/linux/rtl9617c/files-6.18/drivers/net/ethernet/realtek/rtl9617c/Makefile"
grep -q 'synchronize_net' "$root/target/linux/rtl9617c/files-6.18/drivers/net/ethernet/realtek/rtl9617c/ni/ni_wifi.c"
grep -q 'wifi_id_quarantined' "$root/target/linux/rtl9617c/files-6.18/drivers/net/ethernet/realtek/rtl9617c/ni/ni_wifi.c"
printf '%s\n' 'rtl9617c Wi-Fi static checks passed'