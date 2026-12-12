# RTL9617C R12 总集成审查报告

日期：2026-12-12（Asia/Shanghai）

## 集成基线与提交

- 代码审查基线：`4ff0c5d7d6881644adc83e7fb94fe56ae8f54239`
- 集成分支：`r12/integration`
- 本报告提交前集成 HEAD：`e493779`
- 远程分支：`origin/r12/integration`
- 所有九个专项均核对为从固定基线派生

## 专项准入结论

| 任务 | 最新专项提交 | 审查结论 | 集成处理 |
|---|---|---|---|
| TASK-01 FE/NI/WFO | `9221ce8` | 范围审计，无生产代码修改 | 已纳入报告 |
| TASK-02 PON | `c8142f4` | PON 静态审计，无可由源码单独确认的安全修复 | 已纳入报告 |
| TASK-03 Wi-Fi | `c330d47` | Wi-Fi 生命周期审计，无驱动修改 | 已纳入报告 |
| TASK-04 Offload | `f018c8b` 报告来源 | FE tunnel/QoS 审计，无确认修复 | 只提取干净报告，未纳入污染分支 |
| TASK-05 板级/DTS | `64999ea` | profile、DTS、NVMEM 和分区审计，无猜测性修改 | 已纳入报告 |
| TASK-06 NAND/UBI | `d977802` | 升级保护审计，30 个模拟场景通过 | 已纳入报告 |
| TASK-07 基础驱动 | `113eb47` | Crypto、TRNG、WDT、I2C、USB、SerDes 审计 | 已纳入报告，硬件项保留 BLOCKED |
| TASK-08 上游/补丁 | `41a782e` | 补丁结构审计，完整目标内核应用未验证 | 已纳入报告，保持 BLOCKED |
| TASK-09 CI 预检查 | `90cb871` | 新增只读 CI 预检查脚本 | 已纳入脚本和报告 |

## 集成变更

集成分支仅包含报告归档、协调文档和 TASK-09 只读预检查脚本。TASK-04 污染分支、TASK-06 混入 Crypto 和共享日志的分支均未直接合并。未发现专项提交修改 DTS、Kconfig 或 Makefile。

报告统一存放在 `docs/coordination/reports/TASK-01.md` 至 `TASK-09.md`。

## 已执行验证

- `bash -n scripts/rtl9617c-ci-precheck.sh`：PASS
- `bash -n scripts/rtl9617c-upgrade-guard-test.sh`：PASS
- `git diff --check`：PASS
- TASK-06 报告中的 `bash scripts/rtl9617c-upgrade-guard-test.sh`：记录为 30/30 模拟场景通过
- TASK-09 端到端预检查：未宣称通过，临时工作树运行路径未取得完整证据

## 未解决问题

- FE restore/retry、WFO DMA idle 和硬件 teardown 仍需要运行时证据
- PON TX fault、O4→O5、GPIO 极性、BOSA 和 OMCI readiness 仍需要设备日志
- Crypto DMA SRST/PE 所有权、I2C STOP/BUSY、WDT 编码和 SerDes lane 仍需要硬件证据
- 目标 Linux 6.18 内核树的完整 patch apply 尚未执行
- 正式编译、设备启动、刷机和长期稳定性测试尚未执行

## 安全边界

本阶段没有刷机，没有写入 factory、EEPROM、OTP 或校准分区，也没有触发正式云编译。静态审计结果没有标记为 BUILD_PASS 或 RUNTIME_PASS。

## 回滚

- 集成分支回退点：`177c7fd`，即纳入集成前的开发分支 HEAD
- 集成提交可按逆序回退：`e493779`、`aa735d8`、`9dd553d`、`abb797f`、`bc77878`、`03f8c68`、`27be7b0`、`c84c011`、`e07d1aa`、`7c22516`、`a486097`
- 专项驱动修改未进入本次集成分支

## 发布判断

`r12/integration` 是审查候选分支，尚未达到可发布固件或实机验证版本。进入统一编译前，需要用户批准一次正式构建，并先完成目标内核 patch apply 和 CI 预检查的运行证据。
