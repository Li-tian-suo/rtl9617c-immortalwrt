# TASK-01 质量审计、回归体系与交接

## 范围
本任务负责 RTL9617C 项目的静态质量审计、可重复回归入口、只读设备诊断和交接文档，不承担驱动专项修复合并。

## 会话记录
- 任务编号：TASK-01
- 分支：`audit/quality-handover`
- Worktree：`H:\Deepseek\CODEX\rtl9617c-immortalwrt\rtl9617c-quality-handover`
- 起始 commit：`4ff0c5d7d6881644adc83e7fb94fe56ae8f54239`
- 当前 HEAD：`1cf52f64cac1e02ac68ec57f819fcfcc605b7228`
- 上游基线：`origin/dev/rtl9617c-bugfix`

## 已完成子阶段

### TASK-01-001 基线与历史复核
读取 `BUGFIX_LOG.md`、R11 收尾记录及近期 Git 历史。确认当前基线为 4ff0c5d，历史日志明确区分 CODE_CHANGED、STATIC_REVIEWED、PATCH_APPLY_PASS、BUILD_PASS、RUNTIME_PASS。确认 14 个 6.18 补丁未在完整内核树执行应用验证，不能宣称实机成功。

### TASK-01-002 只读诊断工具
新增 `tools/qa/rtl9617c-diag.sh`。采集系统身份、PON/OMCI、光模块、WiFi、DMA、IRQ、硬件流表、内存、温度及启动日志。输出目录权限为 0700，并对 SN、LOID、密码、密钥、序列字段脱敏。

### TASK-01-003 统一回归入口
新增 `tools/qa/run-regression.sh`。统一执行诊断脚本语法检查、已有 upgrade guard（可执行时）、Git 空白检查及历史日志存在性检查，生成 `.qa-report/report.txt` 和 `report.json`，失败返回非零退出码。

### TASK-01-004 交接文档
新增 `docs/HANDOVER_RTL9617C.md`，记录基线、状态定义、九款设备验证矩阵要求、开放问题及回滚方案。

## 测试结果
- `git diff --check`：通过。
- 正式云编译：未执行。
- 交叉编译：未执行。
- RAM 启动、正式刷机、长期稳定性：未执行。
- 实机诊断：未执行。
- 当前结论：STATIC_PASS；BUILD_PASS 和 RUNTIME_PASS 为 BLOCKED。

## 发现与剩余问题
- 完整补丁序列尚未在目标 6.18 内核树 PATCH_APPLY_PASS。
- 驱动专项的 PON/WiFi/加速、DMA/IRQ、机型差异问题保留给独立专项。
- 当前仓库没有其他公开 TASK 报告可读取，未发现文件冲突。
- PowerShell 环境没有 `sh`/`chmod`，因此未在宿主机直接执行 POSIX 回归入口，仅完成文本审查和 Git 空白检查。设备 SSH 侧应使用 BusyBox `sh` 执行。

## 跨模块依赖
诊断依赖设备上的 `ubus`、`iw`/`iwinfo`、`nft` 和日志接口。回归入口依赖仓库已有 upgrade guard 脚本。驱动问题不得通过本任务修改 userspace 共享接口来掩盖。

## 临时编号
本任务后续临时修复使用 `TASK-01-xxx` 编号，不直接修改全局 BUGFIX 日志。此前已有全局日志保持原样，交由集成会话汇总。