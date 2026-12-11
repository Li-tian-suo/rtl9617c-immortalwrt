# RTL9617C multi-session development rules

## Baseline and branches
- The coordination baseline is `4ff0c5d7d6881644adc83e7fb94fe56ae8f54239`.
- Every task uses a separate Git worktree and branch named `r12/task-xx-*`. Integration uses `r12/integration`.
- Never edit `master`, the public development baseline, or another task worktree directly. Fetch before reading remote task branches.
- Preserve uncommitted user work. Stop and record a conflict instead of overwriting it.

## Scope and safety
- Do not launch formal cloud or full firmware builds, flash devices, or write factory, EEPROM, OTP, calibration, or similar protected areas.
- Do not guess register values or perform trial-and-error hardware changes. Use source, datasheet, upstream history, or captured logs.
- Do not claim tests that were not run. Use the status vocabulary in the existing BUGFIX_LOG and record exact commands and SHAs.
- A small fix does not end the task. Complete the assigned review and report unresolved items.

## Ownership and changes
- Follow `docs/coordination/TASK-MATRIX.md`. Public headers, shared DTSI, Kconfig, Makefiles, and shared patches have one primary owner.
- If another path is needed, record a cross-module change request before editing it. Do not silently merge another task branch.
- Use temporary IDs such as `TASK-01-001`. Only integration assigns formal DRV numbers.

## Required delivery
Each task must commit actual code or a documented audit result plus `reports/TASK-xx.md`. The report must include baseline, branch and HEAD, files/functions checked, confirmed issues, actual changes, test evidence, unresolved issues, cross-module requests, dependencies, regression risk, rollback commit, and status. Push the task branch when permitted.

## Integration
Use `INTEGRATION.md`. Integration reviews upstream/public changes first, resolves dependencies and duplicate fixes, assigns DRV numbers, runs the authorized full regression and only then requests one unified build. No task may merge another unreviewed branch.
