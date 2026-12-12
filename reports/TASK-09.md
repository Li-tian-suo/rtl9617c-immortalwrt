# TASK-09
- Baseline: `4ff0c5d7d6881644adc83e7fb94fe56ae8f54239`
- Branch / HEAD: `r12/task-09-ci-precheck` / `4ff0c5d` before this commit
- Status: CODE_CHANGED
- Files and functions checked: `.github/workflows/build-rtl9617c.yml`, `configs/rtl9617c-full.config`, `config/*`, `scripts/rtl9617c-upgrade-guard-test.sh`, new `scripts/rtl9617c-ci-precheck.sh`.
- Confirmed issues: no lightweight CI precheck existed. Existing workflow is limited to master push, manual dispatch, and schedule. Formal build remains out of scope.
- Actual fixes / commits: TASK-09-001 adds a read-only precheck for config/target presence, workflow pin presence, accidental dev-branch trigger, secret-like config entries, and whitespace errors.
- Test evidence: shell execution is blocked in host PowerShell. No cloud build or firmware build executed.
- Unresolved issues: full cross compile, action execution, device boot and long-run tests remain BLOCKED. Makefiles were not touched.
- Cross-module change requests: none. TASK-11 should run this script during integration.
- Dependencies: POSIX `sh`, `git`, repository checkout.
- Regression risk: low, additive read-only script.
- Rollback commit: revert the TASK-09 commit.
## TASK-09-002 execution follow-up
- POSIX command returned exit 1. Config check falsely matched benign CONFIG_*PASSWORD symbols. WSL git diff check was blocked because the Windows worktree .git indirection is invalid under WSL.
- Corrected sensitive-field detection to unprefixed assignment names only.
- Negative-path tests remain blocked without a valid POSIX Git worktree. No build or cloud workflow started.
- Status: BLOCKED. Rollback: revert this commit.
