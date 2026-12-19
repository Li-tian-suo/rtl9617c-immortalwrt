## 单主线维护

唯一长期分支为 master。下方 R12/R13 分支与并行工作树流程仅供历史追溯。完整同步 crysister 上游后重放 local-patches/rtl9617c，并核对 Git 树。原远程分支按 archive/pre-unify/<原分支名> 标签归档。旧 master e1057234，集成快照 d803cf4e。回退时先在隔离目录读取归档，按需 revert，避免恢复自动构建触发器。

本轮吸收 36c4defd 的机型检查、R13 错误卷测试及 04f0f46a 的双镜像检查。13ef6261 / c859fa74 已有等价补丁。按 32e2b707 扩展 rtl_ni_qm_alloc 的 RX/DQ DMA 末地址检查，越界释放并返回 -ERANGE。ARM64 ni_qm.o 使用 KCFLAGS=-Werror 通过，预检通过，dash 与 BusyBox ash 各 34/34。只允许手动触发云构建。本轮未构建固件或上机。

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
