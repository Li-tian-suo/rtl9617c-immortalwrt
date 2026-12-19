#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-only
# Run from the repository root: sh scripts/rtl9617c-upgrade-guard-test.sh
# Only shell stubs and temporary regular files are used; never run real flash tools.
set -e
ROOT=$(pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
cp "$ROOT/target/linux/rtl9617c/base-files/lib/upgrade/platform.sh" "$WORK/platform.sh"
cp "$ROOT/package/utils/fitblk/files/fit.sh" "$WORK/fit.sh"
awk '/^nand_attach_ubi\(\) \{/ { copy=1 } /^nand_detach_ubi\(\) \{/ { copy=0 } copy { print }' "$ROOT/package/base-files/files/lib/upgrade/nand.sh" > "$WORK/nand-attach.sh"
cd "$WORK"
for f in platform.sh fit.sh nand-attach.sh; do sh -n "$f"; done
(
. ./platform.sh
board_name() { printf '%s\n' "$BOARD"; }
fit_check_image() { [ "$IMAGE" = valid ]; }
export_fitblk_bootdev() {
 calls=$((calls+1))
 [ "$TARGET" = missing ] && return 0
 CI_METHOD=ubi; CI_UBIPART=ubi_device; CI_KERNPART=fit
 case "$TARGET" in
 wrong-method) CI_METHOD=default;;
 wrong-part) CI_UBIPART=boot;;
 wrong-volume) CI_KERNPART=factory;;
 missing-volume) unset CI_KERNPART;;
 missing-part) unset CI_UBIPART;;
 esac
}
fit_release_dev() { [ "$RELEASE_FAIL" != "$1" ]; }
nand_do_upgrade() {
 writes=$((writes+1)); [ "$CI_UBI_NO_FORMAT" = 1 ] && [ "$CI_ROOTPART" = rootfs ] && [ "$CI_KERNPART" = fit ] && [ "$CI_UBIPART" = ubi_device ] && [ "$CI_METHOD" = ubi ] && [ -z "${CI_ROOT_UBIPART}${CI_KERN_UBIPART}${CI_DATA_UBIPART}${CI_KERNVOLID}" ];
}
run() (
 BOARD=$1 IMAGE=$2 TARGET=$3 RELEASE_FAIL=$4 expected=$5
 calls=0 writes=0
 CI_METHOD=ubi CI_KERNPART=fit CI_UBIPART=ubi_device CI_ROOTPART=factory
 CI_ROOT_UBIPART=boot CI_KERN_UBIPART=boot CI_DATA_UBIPART=boot CI_KERNVOLID=9
 if platform_do_upgrade mock.itb >/dev/null 2>&1; then rc=0; else rc=$?; fi
 if [ "$expected" = pass ]; then
  [ "$rc" = 0 ] && [ "$writes" = 1 ] && [ "$calls" = 1 ] || exit 1
 else
  [ "$rc" != 0 ] && [ "$writes" = 0 ] || exit 1
 fi
 printf 'PASS %s %s %s %s\n' "$BOARD" "$IMAGE" "$TARGET" "$RELEASE_FAIL"
)
set -e
for b in youhua,pt1500-h10-2p5g youhua,pt1500-h01-2p5g youhua,pt1570-h10-cu-2p5g youhua,pt1570-r10-4ge tianyi,tyfza1-2p5g tianyi,tyfza1-4ge tianyi,tyfza1-2p5g-asic tianyi,tyfza1-4ge-asic; do run "$b" valid correct '' pass; done
for b in youhua,pt1570-h10-ct-2p5g tianyi,tyfca1-2p5g; do
 run "$b" valid correct "" pass
 run "$b" valid wrong-volume "" fail
done
b=tianyi,tyfza1-2p5g
run unsupported valid correct '' fail
run "$b" invalid correct '' fail
for t in missing wrong-method wrong-part wrong-volume missing-volume missing-part; do run "$b" valid "$t" '' fail; done
run "$b" valid correct /dev/fit0 fail
run "$b" valid correct /dev/fitrw fail
)
(
set -e
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
mkdir -p "$T/dev" "$T/sys/block"
sed -e "s@/dev/@$T/dev/@g" -e "s@/sys/block/@$T/sys/block/@g" fit.sh > "$T/fit.mock"
. "$T/fit.mock"
. ./nand-attach.sh
fitblk() {
 case "$MODE" in
 success) rm -f "$1"; rmdir "$T/sys/block/${1##*/}" 2>/dev/null || :;;
 fail) return 1;;
 gone) rm -f "$1"; return 1;;
 stuck|delay) return 0;;
 esac
}
sleep() { ticks=$((ticks+1)); if [ "$MODE" = delay ] && [ "$ticks" = 2 ]; then rm -f "$T/dev/fit0"; rmdir "$T/sys/block/fit0" 2>/dev/null || :; fi; }
runfit() (
 MODE=$1 expected=$2 ticks=0; rm -f "$T/dev/fit0"; rmdir "$T/sys/block/fit0" 2>/dev/null || :
 case "$MODE" in absent) :;; sysfs) mkdir "$T/sys/block/fit0";; *) touch "$T/dev/fit0";; esac
 if fit_release_dev "$T/dev/fit0" >/dev/null 2>&1; then rc=0; else rc=$?; fi
 [ "$rc" = "$expected" ] || exit 1
 case "$MODE" in stuck|sysfs) [ "$ticks" = 10 ] || exit 1;; delay) [ "$ticks" = 2 ] || exit 1;; esac
 printf 'PASS fit %s\n' "$MODE"
)
for pair in absent:0 success:0 fail:1 gone:0 stuck:1 sysfs:1 delay:0; do runfit "${pair%:*}" "${pair#*:}"; done
find_mtd_index() { [ "$MODE" = missing ] || echo 7; }
nand_find_ubi() { [ -f "$T/attached" ] && echo ubi0; return 0; }
ubiattach() { echo attach >> "$T/calls"; case "$MODE" in attach) touch "$T/attached";; legacy) [ ! -f "$T/formatted" ] || touch "$T/attached";; esac; }
ubiformat() { echo format >> "$T/calls"; touch "$T/formatted"; }
ubimkvol() { echo mkvol >> "$T/calls"; }
runnand() (
 MODE=$1 CI_UBI_NO_FORMAT=$2 expected=$3 formats=$4
 rm -f "$T/attached" "$T/formatted"; : > "$T/calls"
 [ "$MODE" != already ] || touch "$T/attached"
 if out=$(nand_attach_ubi ubi_device 1 2>/dev/null); then rc=0; else rc=$?; fi
 [ "$rc" = "$expected" ] || exit 1
 [ "$(grep -c '^format$' "$T/calls" || :)" = "$formats" ] || exit 1
 [ "$rc" != 0 ] || [ "$out" = ubi0 ] || exit 1
 printf 'PASS nand %s\n' "$MODE"
)
runnand already 1 0 0
runnand attach 1 0 0
runnand fail 1 1 0
runnand missing 1 1 0
runnand legacy 0 0 1
)
printf "PASS all 34 upgrade guard scenarios\n"
