#!/bin/sh
set -eu
printf '%s\n' '== interfaces =='; cat /proc/net/dev 2>/dev/null || true
printf '%s\n' '== bridge FDB/MDB =='
command -v bridge >/dev/null 2>&1 && bridge -s fdb show || true
command -v bridge >/dev/null 2>&1 && bridge -s mdb show || true
printf '%s\n' '== conntrack counters =='
for f in /proc/sys/net/netfilter/nf_conntrack_count /proc/sys/net/netfilter/nf_conntrack_max; do [ -r "$f" ] && printf '%s=' "$f" && cat "$f"; done
printf '%s\n' '== FE debugfs candidates =='
for f in /sys/kernel/debug/rtl9617c-fe/* /sys/kernel/debug/rtl9617c/*; do [ -r "$f" ] && printf '%s\n' "$f"; done
