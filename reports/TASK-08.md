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
