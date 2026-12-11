# TASK-02 — TYFZA1 PON 专项修复

## 会话基线
- 任务：TYFZA1 PON 光接入子系统专项审查与可证明修复
- 分支：`codex/tyfza1-pon`
- Worktree：`C:\Users\Administrator\.codex\worktrees\tyfza1-pon\rtl9617c-immortalwrt`
- 起始基线：`origin/dev/rtl9617c-bugfix` / `4ff0c5d`
- 当前 HEAD：`e23cdaf`

## 已完成工作
- 核实 R11.6 补丁 402/403 已整合，既有升级保护回归记录为 62/62，测试使用模拟设备/临时目录。
- 静态审查 PON、SerDes、BOSA I²C、PLOAM/OMCI、工厂 NVMEM 字段、ready 门控和 debugfs/sysfs 入口。
- 未发现能由仓库资料单独证明的 GPIO 极性、TX_DISABLE、激光控制或寄存器参数错误，未修改安全敏感配置。
- 增加只读采集脚本 `tools/tyfza1-pon-collect.sh`，覆盖启动日志、PON sysfs/debugfs、GPIO、电源/模块枚举和 I²C 设备信息，不写 MTD/UBI、不写寄存器、不重启服务。
- 增加 `PON_TYFZA1_AUDIT.md`，记录初始化链路审查结论、实机验收顺序和剩余根因。

## 提交
- `6d9fee6`：增加 TYFZA1 PON 诊断采集
- `33bb285`：增加审查报告与只读采集器

## 测试与限制
- 未编译、未刷机、未触碰真实 MTD/UBI、factory、校准或激光参数。
- 未取得原厂与第三方同板启动日志、GPIO 实测电平、BOSA DDMI、O1-O5/PLOAM/OMCI 完整证据，因此 TX fault、光模块读取失败和 O4→O5 失败仍为 BLOCKED。

## 剩余问题与跨模块依赖
1. 需要板级/设备树任务提供 TX_DISABLE、TX_FAULT、LOS、laser enable 的原厂极性与 pinmux 对照。
2. 需要 PON/OMCI 运行时任务提供 O1-O5、ranging、ONU-ID、Alloc-ID 和 OMCI readiness 日志。
3. 需要上游/NAND 任务确认 402/403 与九款设备镜像矩阵未被后续整合改动。
4. 可能根因是板级 GPIO 极性、BOSA/SerDes 上电顺序或认证字段编码，不应猜测寄存器参数。

## 临时修复编号
本任务暂无新的代码修复，新增诊断能力记录为 `TASK-02-001`。

## 冲突记录
截至当前未发现跨任务文件冲突。后续若其他任务修改 PON 目录或共享 BUGFIX 日志，将在此记录文件、函数、原因和建议。
