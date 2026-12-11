# RTL9617C Quality Handover

基线：`dev/rtl9617c-bugfix` / `4ff0c5d7d6881644adc83e7fb94fe56ae8f54239`（2026-12-12）。本分支为独立审计 worktree。

## 状态

- STATIC_PASS：脚本语法、升级 guard 回归和 Git 空白检查通过时可用。
- BUILD_PASS：尚未执行统一交叉编译。
- RUNTIME_PASS：未刷机、未连接实机，当前不可声明。
- BLOCKED：缺少目标工具链、设备或硬件证据的项目。

## 覆盖与证据

BUGFIX_LOG.md 已记录 DRV-098 及之后 DRV-147~154、R11 收尾提交。审计以提交 SHA 为准，日志中的历史编号不视为连续缺陷计数。当前 14 个 6.18 补丁尚未在完整内核树执行 PATCH_APPLY_PASS。

九款设备的验证矩阵应分别执行静态分析、模拟测试、交叉编译、RAM 启动、正式刷机、长期稳定性。每格必须记录 SHA、profile、日志和结论。没有设备证据的格子保持 BLOCKED。

## 工具

设备 SSH 只读采集：`tools/qa/rtl9617c-diag.sh [输出目录]`。SN、LOID、密码、密钥和序列字段会脱敏。统一入口：`tools/qa/run-regression.sh`，生成 `.qa-report/report.txt` 和 `report.json`，失败返回非零。

## 开放问题与回滚

驱动专项（PON/WiFi/加速、DMA/IRQ、机型差异）保留在独立待修清单，避免本次 userspace 审计改动冲突。回滚使用 `git revert <本分支提交>`，禁止直接改写共享分支历史。正式构建、刷机、factory/OTP 写入均需另行授权。