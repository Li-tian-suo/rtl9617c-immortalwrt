# RTL9617C R13 网络候选分支审计（2026-12-15）

候选：`integration/rtl9617c-r13-net-20261215`。基线与回退点：`78a56c8473a9ec86c190473c4ed639cd01302042`，未改变默认分支。
代码树：`7b6c99459f5b84e790357b014bcf217c1f20c9d9`；以下仅增加审计文档。

## 集成范围

- 以 R13 为第一父，完整合入共享基线 a3da175 上的 WDS 专项 de717aa6。再选取 crysister 的 54ae3720，统一不支持的接口绑定回退（AP/STA 保留，解绑仍进入释放路径）。原有 skb 可写性和以太头长度保护不变。内核已有 701 软件回退补丁。
- 选入 d492fc45，NI 追加内存、Wi-Fi、来源、LAN 四类接收丢包计数。多队列 RSS 配置判断同时检查软/硬流量卸载，仍保留 debugfs 实际状态回退。两次选取的稳定 patch-id 与上游相同。
- 从 R12 TASK-04 的 18a02c40/c72be08a 仅移植机型检查脚本，修复 TYFCA1 合法 += 误报，新增重复机型、空配置和不存在机型的检查。
- 不整合 crysister/master 的 f636d11f（FE 删除与计费、全局 netfilter 补丁、PON 重试跨路径变更，应另行回放与运行验证）、db5d067b（仅针对 TYFCA1 调频，不是 TYFZA1）。07426449 是已选择 WDS 变更的上游合并节点，不重复加入。上游 PT1570-CT 专支 1a99498 已是 R13 祖先。
- 未改固件配置、DTS、分区、PON、频率、feeds、工作流。默认仍为 TYFZA1 2.5G、PT1500-H10 2.5G、PT1570-H10-CU 2.5G。PT1570-H10-CT 有单独源码机型，未在当前工作流 profiles 手动白名单内，非默认产物。

## 验证边界

- `sh scripts/rtl9617c-ci-precheck.sh 78a56c84`：11 项通过；`sh scripts/rtl9617c-upgrade-guard-test.sh`：34 个模拟场景通过；`git diff --check 78a56c84 HEAD` 通过。
- `sh scripts/rtl9617c-profile-consistency.sh`：10 机型通过。隔离副本测试缺失 DTS、缺失 SUPPORTED_DEVICES、重复目标、不存在的 seed、缺失 TYFZA1 FXS 和空 seed，6 个反例均被拒绝。
- packet-steering.sh 语法通过；抽取实际 RSS 判断段，在不读取真实 debugfs 状态的模拟环境下验证 16 组 IRQ/RSS/软硬开关组合。未改主机网络。
- 使用 R13 已回放的 Linux 6.18.64 源码覆盖本次更改文件，独立输出目录 ARM64 GCC 14 编译 ni_main、ni_mib、ni_qm、fe_main、rtl9617c-wifi 5 个对象通过。首次测试的通用 defconfig 使用模块化 IPv6/BRIDGE，导致 FE 和 Wi-Fi 未启用；改用内建 IPv6、BRIDGE、NI、FE、Wi-Fi 后通过。这是局部对象检查，不是完整固件、modpost 或硬件验证。

## 合并前 28 个远端头

独有提交数按 `git rev-list --count 78a56c84..分支` 计算，不等于独有功能数。没有改写这些分支。

| 分支 | HEAD | 独有 | 处理 |
|---|---|---:|---|
| `BRANCH_NAME` | `28e9c61a` | 1 | 审计/协调文档，不覆盖现有记录 |
| `audit/quality-handover` | `e20fe9f8` | 3 | 诊断工具另审 |
| `backup/pre-bugfix-20261205` | `4d8fb438` | 0 | 已在 R13 历史中 |
| `backup/pre-upstream-sync-20261205` | `ae5614a2` | 0 | 已在 R13 历史中 |
| `backup/pre-upstream-sync-20261206` | `ddb0a01c` | 0 | 已在 R13 历史中 |
| `backup/pre-upstream-sync-20261207` | `f1659be1` | 0 | 已在 R13 历史中 |
| `backup/pre-upstream-sync-20261208` | `797e3aa7` | 0 | 已在 R13 历史中 |
| `codex/rtl9617c-platform-review` | `388f8837` | 3 | 涉及 Crypto，另审 |
| `codex/rtl9617c-upstream-maintenance` | `eec1c801` | 2 | 审计/协调文档，不覆盖现有记录 |
| `codex/tyfza1-pon` | `88772a65` | 4 | 含设备端采集工具，暂不引入 |
| `codex/wireless-audit` | `b5363f03` | 3 | 诊断工具另审 |
| `dev/rtl9617c-bugfix` | `177c7fdd` | 0 | 已在 R13 历史中 |
| `dev/rtl9617c-upstream-sync` | `218ac8a2` | 19 | 混有 CI、配置、无线和服务变更，不整合 |
| `master` | `e1057234` | 0 | 已在 R13 历史中 |
| `r12/integration` | `53711d18` | 0 | 已在 R13 历史中 |
| `r12/task-01-fe-ni-wfo` | `9221ce8f` | 2 | 审计/协调文档，不覆盖现有记录 |
| `r12/task-02-pon` | `c8142f4e` | 2 | 审计/协调文档，不覆盖现有记录 |
| `r12/task-03-wifi` | `c330d479` | 2 | 审计/协调文档，不覆盖现有记录 |
| `r12/task-04-board-audit` | `f018c8b2` | 5 | 仅移植机型核查并修正 |
| `r12/task-04-offload` | `c8729d44` | 3 | 审计/协调文档，不覆盖现有记录 |
| `r12/task-05-board` | `64999eaa` | 2 | 审计/协调文档，不覆盖现有记录 |
| `r12/task-06-nand` | `d977802b` | 2 | 审计/协调文档，不覆盖现有记录 |
| `r12/task-06-nand-upgrade` | `e03acf69` | 4 | 混有 Crypto 变更，不整合 |
| `r12/task-07-drivers` | `113eb476` | 2 | 审计/协调文档，不覆盖现有记录 |
| `r12/task-08-upstream-sync` | `41a782e3` | 2 | 审计/协调文档，不覆盖现有记录 |
| `r12/task-09-ci-precheck` | `90cb871c` | 2 | 保留更新的 R13 预检 |
| `r13/prepare` | `b032f328` | 0 | 已在 R13 历史中 |
| `r13/upstream-sync` | `78a56c84` | 0 | 集成基线 |
