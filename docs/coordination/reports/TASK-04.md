# TASK-04 RTL9617C Profile 板级一致性审查报告

## 身份与基线

- TASK 编号：TASK-04
- Worktree：`C:\Users\Administrator\.codex\worktrees\rtl9617c-board-audit\rtl9617c-immortalwrt`
- 分支：`codex/rtl9617c-board-audit`
- 起始 commit：`4ff0c5d`
- 当前 HEAD：`c72be08`（报告补录后将新增提交）
- 远程更新：本轮 `git fetch --all --prune` 因 GitHub SSL 连接重置失败，使用本地已有 `origin/dev/rtl9617c-bugfix` 冻结引用。

## 已完成工作

1. 从 `target/linux/rtl9617c/image/Makefile` 自动识别设备 Profile、DTS 和 `SUPPORTED_DEVICES`。
2. 确认仓库当前实际声明 8 个 Profile，而用户描述为 9 个。对应 DTS 文件同样为 8 个，未凭空补造第九款设备。
3. 审查 PT1500-H10/H01、PT1570-H10-CU、PT1570-R10、TYFZA1 2.5G/4GE 及 FPGA/ASIC 变体的 image recipe 和 DTS 命名关系。
4. 确认 TYFZA1 四个 Profile 均保留 `RTL9617C_FXS_PACKAGES`，PT1500-H10 的 FXS 包集保持独立，PT1500-H01、PT1570 变体未复用错误的 FXS 配置。
5. 新增 `scripts/rtl9617c-profile-consistency.sh`，自动检查 Profile、DTS 文件、board ID 及 TYFZA1 FXS 包集。
6. 更新 `target/linux/rtl9617c/README.md` 说明当前实际为 8 个 Profile，并保留完整差异矩阵。
7. 此会话前已在基线之上提交 `18a02c4`、`c72be08`。此前已写入 `BUGFIX_LOG.md` 的审查记录按 R12 规则保留，由总集成会话统一汇总。

## 验证结果

- `bash scripts/rtl9617c-profile-consistency.sh` 通过，输出 `rtl9617c profiles: 8`。
- `git diff --check` 通过。
- 未执行 kernel 编译、正式云编译、刷机或实机验证。

## 剩余问题与依赖

- 缺少第九个 Profile 的仓库证据，需总集成会话向需求方确认是否存在未同步的设备分支或规格文档。
- 未凭原厂资料猜测 GPIO、Flash/NAND 分区、RF 参数、PHY 或时钟寄存器值，因此没有确认可安全修改的 DTS 板级错误。
- 需继续由总集成会话审查原厂矩阵、MDIO/RTL8221B、时钟引用、升级保护及设备包的实机证据。

## 冲突记录

- 本任务新增/修改文件为 `scripts/rtl9617c-profile-consistency.sh`、`target/linux/rtl9617c/README.md`、`BUGFIX_LOG.md`（此前提交已完成）及本报告文件。
- 当前未发现与其他专项分支的文件冲突。`BUGFIX_LOG.md` 的历史修改不再追加，后续仅使用 TASK 编号。
