#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-only
# Run on device as root. Redirect stdout on the collecting host.
# Only existing read interfaces are used. No debugfs mount or raw bus access.
set -eu

fields() {
    path=$1
    printf '\n[%s]\n' "$path"
    if [ ! -r "$path" ]; then
        echo unavailable
        return
    fi
    awk '{
        for (i=1; i<=NF; i++)
            if ($i ~ /^(ploam_state|omcc_ready|onu_id|traffic_enabled|pdc_configured|puc_configured|carrier|rx_los|module_absent|tx_signal_detect|tx_fault|tx_disabled|ploam_rx|ploam_tx|ploam_mic_errors|configured|error|enabled|prepared|bindings|flows|installs|deletes|rejected|pe_owned|inflight|use_irq|ops_sg|ops_bounce|ops_overflow_cpu|ops_pe_fallback|clk_hz)=-?[0-9]+$/) {
                print $i
                count++
            }
    } END {if (!count) print "no matching fields"}' "$path" || echo unavailable
}

uname -r
cat /proc/uptime
debug=/sys/kernel/debug
for entry in state optical ploam; do
    fields "$debug/rtl9617c-pon/$entry"
done
fields "$debug/4f4300000.ethernet/state"
fields "$debug/rtk_taurus_crypto"
for entry in state timeout bootstatus nowayout; do
    path=/sys/class/watchdog/watchdog0/$entry
    if [ -r "$path" ]; then
        printf 'wdt_%s=' "$entry"
        cat "$path" || echo unavailable
    fi
done
for path in /proc/sys/net/netfilter/nf_conntrack_count /proc/sys/net/netfilter/nf_conntrack_max; do
    if [ -r "$path" ]; then
        printf '%s=' "${path##*/}"
        cat "$path" || echo unavailable
    fi
done
echo '[IRQ counts]'
awk 'tolower($0) ~ /taurus|rtl9617|wfo|pon|crypto|i2c|watchdog|serdes/ {
    printf "%s", $1
    for (i=2; i<=NF && $i ~ /^[0-9]+$/; i++) printf " %s", $i
    print ""
}' /proc/interrupts || echo unavailable
echo '[kernel event counts]'
if logs=$(dmesg 2>/dev/null); then
    printf '%s\n' "$logs" | awk '
    { line=tolower($0) }
    line ~ /fail|timeout|timed out|busy|fault|error|stuck|drain|reset|retry/ {
        if (line ~ /pon|bosa|ploam/) pon++
        if (line ~ /wfo vp [0-9]+ drain timeout/) drain++
        if (line ~ /wfo|wifi|vp stop|ni_dma|rtl9617c-ni/) wfo++
        if (line ~ /crypto|srst/) crypto++
        if (line ~ /i2c|scl|sda/) i2c++
        if (line ~ /wdt|watchdog/) wdt++
        if (line ~ /serdes|sgmii|lane/) lane++
    }
    END {printf "pon=%d vp_drain_timeout=%d wfo_ni=%d crypto=%d i2c=%d wdt=%d serdes=%d\n", pon,drain,wfo,crypto,i2c,wdt,lane}'
else
    echo unavailable
fi
