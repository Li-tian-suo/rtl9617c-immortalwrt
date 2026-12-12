# TASK-06
- Baseline: `4ff0c5d7d6881644adc83e7fb94fe56ae8f54239`
- Branch / HEAD: `r12/task-06-nand` / recorded at delivery
- Status: STATIC_REVIEWED
- Actual NAND/UBI files: `package/base-files/files/lib/upgrade/nand.sh` (`nand_attach_ubi`, `nand_do_upgrade`); `package/utils/fitblk/files/fit.sh` (`fit_release_dev`, `fit_do_upgrade`); `target/linux/rtl9617c/base-files/lib/upgrade/platform.sh` (`platform_check_image`, `platform_do_upgrade`); `scripts/rtl9617c-upgrade-guard-test.sh`; RTL9617C `patches-6.18/401-*` and `402-*`. The matrix-listed `target/linux/rtl9617c/files-6.18/rtl9617c/nand/**` directory is absent in this baseline.
- Confirmed issues: No new confirmed defect. Existing upgrade protection rejects unsupported boards and invalid FIT metadata, clears override variables, fixes UBI/FIT targets, prevents automatic UBI format, and aborts strict upgrades when FIT release fails or remains present.
- Actual fixes / commits: No NAND code change was justified. This branch contains only this scoped audit report. Crypto files, shared `BUGFIX_LOG.md`, and `docs/coordination/**` are intentionally absent from the TASK-06 code boundary.
- Test evidence: `bash scripts/rtl9617c-upgrade-guard-test.sh`
  Output: `PASS all 30 upgrade guard scenarios`
  The full run reported 30 individual `PASS` lines followed by `PASS all 30 upgrade guard scenarios`. Standalone `sh` was unavailable on the Windows host, so the available Bash command was used. No formal build, cloud build, flash, or real UBI/ioctl operation was run.
- Unresolved issues: Real FITBLK ioctl behavior, BusyBox `ash` differences, asynchronous kernel remove-work timing, UBI attach/format behavior on hardware, and power-loss recovery remain unverified. The harness uses shell stubs and temporary files.
- Cross-module change requests: Integration should confirm ownership of `package/base-files/files/lib/upgrade/nand.sh` and `package/utils/fitblk/files/fit.sh` under the shared-upgrade boundary.
- Dependencies: Existing DRV-152/153/154 changes are in the fixed baseline and are not duplicated here.
- Regression risk: Report-only commit. NAND/UBI behavior is unchanged.
- Rollback SHA: `8dd3538267e4d6a23e2d5755e230671d5767385b`. Reverting the original report commit removes the TASK-06 report without touching baseline code.
- Temporary issue IDs: None, because no new confirmed issue was found.
