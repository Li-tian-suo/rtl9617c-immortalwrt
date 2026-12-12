# TASK-08
- Baseline: `4ff0c5d7d6881644adc83e7fb94fe56ae8f54239`
- Branch / HEAD: `r12/task-08-upstream-sync` / `4ff0c5d`
- Status: STATIC_REVIEWED
- Files and functions checked: all 13 files under `target/linux/rtl9617c/patches-6.18/`; headers, diff boundaries, ordering, duplicate paths, whitespace, and generic patch layout.
- Confirmed issues: TASK-08-001 exact patch application is unverified because kernel source is not populated and formal prepare is prohibited. TASK-08-002 several vendor bundles contain multiple embedded Subject headers, reducing per-change provenance.
- Actual fixes / commits: report-only audit, no source changes justified.
- Test evidence: `git diff --check` passed. No RTL9617C platform patch source path was duplicated across the 13 patch files. No compiler, prepare, cloud build, flash, or protected-partition operation run.
- Unresolved issues: integration must run authorized full prepare against exact kernel source. Patch provenance should be normalized only with upstream mapping and owner approval.
- Cross-module change requests: TASK-11 to run full prepare after integration. Coordinate patch changes with TASK-01/04/05/07.
- Dependencies: exact kernel source, feeds, toolchain, integration review.
- Regression risk: report-only change has no runtime regression.
- Rollback commit: revert the report commit.

## Temporary issue IDs
- TASK-08-001: exact-source patch application unverified.
- TASK-08-002: aggregated vendor patch provenance needs upstream mapping.

## Continuation review
- Status: BLOCKED
- Scope rechecked: upstream source provenance, numeric patch ordering, duplicate paths, and generic-before-target ordering only.
- Exact blocker: `target/linux/generic/kernel-6.18` is a 118-byte pointer file, not a Linux kernel source checkout. The repository contains generic patch directories (`backport-6.18`, `pending-6.18`, `hack-6.18`) but no complete extracted generic patch application tree or kernel sources. Therefore `git apply --check` / quilt application cannot be executed against the target source. Hunk counts are intentionally not used as a substitute.
- Evidence: `Get-ChildItem target/linux/generic/kernel-6.18` shows a regular file; no `Makefile`, `Kconfig`, or kernel source hierarchy is present beneath it. `target/linux/generic/PATCHES.md` confirms generic patches precede target patches.
- Ordering review: RTL9617C patch filenames are monotonically ordered 300, 305, 314, 317, 401, 402, 650-657, 660, 700, 730. No duplicate target source path was found across target patch files in the prior scan. No vendor bundle was split or rewritten.
- Required unblock: provide the exact Linux 6.18 source checkout plus complete generic patch inputs at the intended OpenWrt revision, then run the authorized full patch application and record the exact command/output.
