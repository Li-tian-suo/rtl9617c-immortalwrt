# RTL9617C multi-session development rules

## Baseline and branches
- master is the only persistent branch. Historical R12/R13 branch instructions are obsolete.
- Keep a single main checkout and use tags for rollback. Never force-push master.
- Replay local-patches/rtl9617c on complete upstream snapshots and verify the exported tree before publishing.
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
Each task must commit actual code or a documented audit result plus `reports/TASK-xx.md`. The report must include baseline, branch and HEAD, files/functions checked, confirmed issues, actual changes, test evidence, unresolved issues, cross-module requests, dependencies, regression risk, rollback commit, and status. Publish reviewed changes through master.

## Integration
Use `INTEGRATION.md`. Integration reviews upstream/public changes first, resolves dependencies and duplicate fixes, assigns DRV numbers, runs the authorized full regression and only then requests one unified build. No task may merge another unreviewed branch.
