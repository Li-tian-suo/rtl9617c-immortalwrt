# TYFZA1 PON diagnostic capture

The read-only `scripts/rtl9617c-pon/tyfza1-pon-capture.sh` collects PON sysfs state, pinmux/GPIO debug state, filtered kernel messages, and the driver event ring. It performs no writes and does not touch factory, calibration, laser, or register-control interfaces.

Run on a booted TYFZA1 only when evidence is needed:

```sh
RTL_PON_SYSFS=/sys/bus/platform/devices/rtl9617c-pon \
  RTL_PON_LOG=/tmp/tyfza1-pon.log \
  sh /usr/libexec/tyfza1-pon-capture.sh
```

Preserve the log from power-on through O5 (or failure), together with `dmesg`, the active DTB, and the optical module part number. This is intentionally opt-in.