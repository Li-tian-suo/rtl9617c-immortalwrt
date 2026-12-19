## 单主线维护

唯一长期分支为 master。下方 R12/R13 分支与并行工作树流程仅供历史追溯。完整同步 crysister 上游后重放 local-patches/rtl9617c，并核对 Git 树。原远程分支按 archive/pre-unify/<原分支名> 标签归档。旧 master e1057234，集成快照 d803cf4e。回退时先在隔离目录读取归档，按需 revert，避免恢复自动构建触发器。

本轮吸收 36c4defd 的机型检查、R13 错误卷测试及 04f0f46a 的双镜像检查。13ef6261 / c859fa74 已有等价补丁。按 32e2b707 扩展 rtl_ni_qm_alloc 的 RX/DQ DMA 末地址检查，越界释放并返回 -ERANGE。ARM64 ni_qm.o 使用 KCFLAGS=-Werror 通过，预检通过，dash 与 BusyBox ash 各 34/34。只允许手动触发云构建。本轮未构建固件或上机。

# R12 session startup

You are TASK-XX in `Li-tian-suo/rtl9617c-immortalwrt`.

1. `git fetch origin`; create a worktree and branch `r12/task-XX-*` from `4ff0c5d7d6881644adc83e7fb94fe56ae8f54239`.
2. Read `AGENTS.md`, `docs/coordination/TASK-MATRIX.md`, `docs/coordination/REPORT-TEMPLATE.md`, the relevant BUGFIX/HANDOVER logs, and existing reports.
3. Scan the assigned paths before editing. Do not repeat fixes already present in the baseline. Do not build formally, flash, write protected partitions, or guess registers.
4. Complete the whole assigned review. Commit code and `reports/TASK-XX.md`; record exact tests, blockers, dependencies, and rollback. Push your branch if permitted.
5. Tell integration the commit SHA and report path. Do not merge another task branch.

Use temporary issue IDs `TASK-XX-001`; integration assigns DRV numbers.
