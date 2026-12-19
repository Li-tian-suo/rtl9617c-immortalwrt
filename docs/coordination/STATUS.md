## 单主线维护

唯一长期分支为 master。下方 R12/R13 分支与并行工作树流程仅供历史追溯。完整同步 crysister 上游后重放 local-patches/rtl9617c，并核对 Git 树。原远程分支按 archive/pre-unify/<原分支名> 标签归档。旧 master e1057234，集成快照 d803cf4e。回退时先在隔离目录读取归档，按需 revert，避免恢复自动构建触发器。

本轮吸收 36c4defd 的机型检查、R13 错误卷测试及 04f0f46a 的双镜像检查。13ef6261 / c859fa74 已有等价补丁。按 32e2b707 扩展 rtl_ni_qm_alloc 的 RX/DQ DMA 末地址检查，越界释放并返回 -ERANGE。ARM64 ni_qm.o 使用 KCFLAGS=-Werror 通过，预检通过，dash 与 BusyBox ash 各 34/34。只允许手动触发云构建。本轮未构建固件或上机。

## R12.1 全量同步（取代下方旧快照）

完整基线 crysister/master 83001fb01da2de1172306b55aa42953a5bf532c1，回退点 955cfbe1de5f4cb64571aa2aa55c67f2c538b6e5。本地差异单独导出到 local-patches/rtl9617c。后续先同步完整上游，再按顺序重放、解决冲突、重新导出并核对树。

- Linux 6.18.64 使用 PATCH="patch -F0" sh scripts/patch-kernel.sh 依次应用 generic backport/pending/hack 和平台补丁。修复 670 idle_cpu 上下文拒绝及 661/662 行号。582+22 全通过，无 fuzz 或拒绝，通用层 208 处偏移，平台零偏移。
- ARM64 局部 make KCFLAGS=-Werror 覆盖补丁修改的 C 对象和 76 个平台对象，ld -r 后仍有 5 个 rtl822x 外部引用。WFO 97594447 对象编译通过，未做完整链接、modpost 或设备验证。
- TYFCA1 增加升级保护、环境分区只读及 Wi-Fi LED 地址声明。10 个 DTS 经 cpp 和 dtc 通过，公共 /soc/soc 仍有 20 条命名警告。预检支持 SUPPORTED_DEVICES +=。sh scripts/rtl9617c-ci-precheck.sh 通过，scripts/rtl9617c-upgrade-guard-test.sh 在 dash 和 BusyBox ash 各通过 32/32。

# R12.1 集成状态

当前分支 r12/integration，回退点 53711d1，代码与测试快照 0e5a1ca9。九项验证结论、复现步骤和风险见 [FINAL-AUDIT.md](FINAL-AUDIT.md)。专项原始报告位于 reports/，历史状态以提交 53711d1 为准。

已完成 597 个补丁严格应用、局部对象编译、八板 DTB、CI 和升级保护模拟。优先处理 TASK-01/04 的 restore 后清理与 TASK-03 的 PE 停机确认。TASK-02 需要冷启动 O1 至 O5 及原厂日志。完整固件构建与设备操作按用户授权执行。
