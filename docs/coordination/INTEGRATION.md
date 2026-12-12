# Integration procedure

1. Confirm every task is based on `4ff0c5d7d6881644adc83e7fb94fe56ae8f54239`, fetch remote branches, and read reports.
2. Review upstream synchronization and public/shared changes first. Reject unreviewed merges, duplicate fixes, missing evidence, and ownership violations.
3. Integrate by dependency order: TASK-08, TASK-05/06/07, TASK-01/02/03/04, then TASK-09/10. Resolve cross-module requests explicitly.
4. Check patch order, duplicate fixes, conflict resolution, Kconfig/Makefile/DTS consistency, and protected-area safety. Assign formal DRV numbers only here.
5. Run the authorized static, patch-apply, precheck, and regression evidence. Record failures honestly. Do not trigger formal cloud builds during task work.
6. Before a single user-approved build, verify all board profiles and fallback paths. Flashing and factory/EEPROM/calibration writes require separate explicit approval.

Branch: `r12/integration`. No task branch is merged merely because it is pushed.

## Coordinator authority

See COORDINATOR.md. The coordinator owns branch admission, code review, formal DRV numbering, integration commits, regression evidence, and release-candidate preparation. A pushed branch is only evidence for review, never automatic merge approval.

