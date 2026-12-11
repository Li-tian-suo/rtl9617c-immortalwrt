# RTL9617C Bug 修复日志 / 续接工作台账

最后更新：2026-12-08（UTC+8）。本文件是开发分支的事实记录与交接入口，不是实机验收报告。

## 1. 当前基线与约束

- 仓库：`Li-tian-suo/rtl9617c-immortalwrt`；开发分支：`dev/rtl9617c-bugfix`。
- 修复前基线：`4a4995f25c06ab181631332d3a6d29c11c33d830`。
- 当前 master / 开发分支起点：`e10572345a99b790f647e164078768130bc0b64e`。
- 本日志所覆盖的最后代码提交（不含本日志提交本身）：`d3d2c1f5e53cdd2eea880a9611cc62116df7fbe4`。
- 修复历史核对：2026-12-08 GitHub commits/compare；日志前 master 领先关系为 dev ahead=19, behind=0。含 master 两次修复共 21 个提交。日志提交不计入代码修复批次。
- DRV-098 是既有历史编号的终点，不代表 98 个独立 Bug 均已确认修复。历史上编号和批次存在交叉，以提交 SHA 为准。
- 所有 dev 代码修改均为未统一编译的候选修复；不要写为 BUILD_PASS 或 RUNTIME_PASS。开发分支 push 不匹配现有 master 构建触发器；初期两次 master 修改曾触发构建。最近一次代码提交的 push runs 为空。
- 禁止修一处就触发一次编译。完成收尾静态审查后冻结候选版本，经用户同意再统一构建。未经用户确认不得合并 master、触发 workflow_dispatch、刷机、写 EEPROM/factory/OTP 或试写寄存器。
- 保持八个设备 profile、现有 PON/FXS/Wi-Fi/硬件加速及设备树兼容性；保留上游历史与原补丁作者签署记录。

## 2. 验证状态定义

| 状态 | 含义 |
|---|---|
| CODE_CHANGED | 已提交代码修改，尚非修复验收 |
| STATIC_REVIEWED | 对指定函数或补丁进行静态检查，写清范围 |
| PATCH_FORMAT_PASS | 补丁区块行数一致性检查通过 |
| PATCH_APPLY_PASS | 在实际固定版本内核树按完整补丁顺序应用成功 |
| BUILD_PASS | 对应 SHA、profile 的构建成功并留存产物 |
| RUNTIME_PASS | 对应设备与场景的实机日志证明通过 |
| BLOCKED / DEFERRED | 缺少证据、硬件或源码条件，明确限制 |

目前所有下面的代码修复默认为 CODE_CHANGED，静态检查范围见备注。14 个补丁 155 个区块的行数检查在 d13bca5 时通过；PATCH_APPLY_PASS、统一 BUILD_PASS、RUNTIME_PASS 均未取得。

## 3. 历史修复（按提交时间正序）

| 序号 | 提交 | 模块 | 实际改动摘要 | 验证限制 / 后续 |
|---:|---|---|---|---|
| 1 | [`2d90581`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/2d90581a9a64bbde0c65fcd33938258dee08d712) | CI / Feed（master） | 固定 Actions、OpenClash SHA；从 feeds.conf.default 提取 RTL9617C feed SHA 验证；减少重复配置。 | CI 结果未在本次复核；曾触发 push 构建。 |
| 2 | [`e105723`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/e10572345a99b790f647e164078768130bc0b64e) | TRNG / OTP / WDT（master） | TRNG IRQ 失败电源清理、允许零随机字；OTP 防越界；WDT 时钟与可选 IRQ 错误传播。 | 本开发分支基线；此前 push 构建结果未在本次复核。 |
| 3 | [`4f47266`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/4f4726697278df33832bd24de977c6170540eba0) | PON / OMCI | 非线性 SKB 头部拉取和 trim；dying gasp 空指针、临时密钥擦除；PON probe 失败清理。 | 待编译及 PON 模式切换验证。 |
| 4 | [`17fcc7d`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/17fcc7d3f110b7612d383b27e16635d5bfc0520e) | NI DMA / FE | 部分 VP 启动失败回滚；TX prefix/长度校验；FE 延迟任务停用后销毁分类器/NPTv6。 | 待核对 QM 部分启动回滚及工作生产者。 |
| 5 | [`2140f19`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/2140f198cee5fafb8dd7c82cea0e21c10a101804) | Wi-Fi / NPTv6 | Wi-Fi SKB 扩展 COW 与最小以太帧校验；前缀引用溢出保护；FE flush 失败日志。 | 引用上限随后修正；WFO 回收仍待审。 |
| 6 | [`ed2b7c4`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/ed2b7c46e8d7182c2d2fc4e7c1cb8470c54ff4f7) | NPTv6 | 将引用计数上限更正为 U16_MAX。 | 必须与前一提交一起保留。 |
| 7 | [`65da662`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/65da6627b2d068b960a568ae961b57a43ca364d6) | I²C / QoS / QSPI | 最终 NACK、仲裁失败、超时竞争与时钟验证；QoS 失败不提前更新状态；QSPI 长度与 idle 校验。 | 待总线/硬件 QoS 验证。 |
| 8 | [`4ffe1ee`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/4ffe1eeaf24a8a8006d525096de17ed6b7d79029) | FE Tunnel | retiring 状态与表项保留，删除完成前不重用资源；VXLAN 端口耗尽返回 ENOSPC。 | 端口回收、失败重试与串行化待审。 |
| 9 | [`1855880`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/1855880a5e5939a2db2afb51ed9f149cc3bd78af) | Tunnel / Crypto / PCIe | 失败回滚隔离资源；Crypto IRQ 错误与敏感缓冲清理；PCIe reset 错误传播。 | 首个 control 写失败路径是否进入隔离清理需复查。 |
| 10 | [`26ea42e`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/26ea42e33a153dd046a623519bb46459442958d8) | Tunnel DebugFS / USB PHY | FE 锁与 owner 限制 debug 修改；USB2 reset、USB3 上电/注册错误及校准范围检查。 | debugfs 生命周期、USB reset status 兼容性待审。 |
| 11 | [`579cba9`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/579cba919176663f992e716d554ca1c234e8c87e) | SerDes / MIB / USB3 | SerDes DT 解析及寄存器边界；GE 采样失败不置零；USB3 电源引用与互斥锁。 | 核对清零式计数器、USB 重新初始化及上电配对。 |
| 12 | [`da8e2ba`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/da8e2bad7af9d41efd8a0cd5bfcdabfd3564ad07) | PON / Factory | 先注册 IRQ 后启用中断；六项 optional factory 字符串传播 EPROBE_DEFER。 | 只读，不改 factory 内容；待 probe 验证。 |
| 13 | [`27f3421`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/27f3421d66b07da5d07c62ac584923c4b5abe7e4) | XG-PON / BOSA | OMCI 空指针、PLOAM 错误码重置；O5 连续稳定后恢复队列；BOSA 校准范围和页恢复日志。 | TYFZA1 TX fault/O4→O5 根因未确认。 |
| 14 | [`a312c00`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/a312c004ae31bf7f4503b980551ef6d344b90fe8) | GPON / EPON / OMCI | GPON OMCC 状态、OMCI 临时密钥及有效位；EPON 先停止生产者再同步 IRQ/工作。 | 核对 ITU 光事件共用 IRQ 不被 EPON guard 误伤。 |
| 15 | [`5c28739`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/5c28739cd71723344022dcfec7cabf7093314cfa) | Netfilter | TEARDOWN 拒绝 ADD/STATS；IP 长度边界；L2TP/PPTP、DS-Lite/6RD 跨 netns 拒绝卸载。 | 需在实际 6.18.y + generic 补丁树上应用验证，非编译通过。 |
| 16 | [`28c426a`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/28c426a8f71234fbd9240771e6be68ae1e82d1b1) | 补丁整理 I | 基础独立补丁 10→4；总数 33→27。 | 保留修改区块及原作者信息。 |
| 17 | [`94797ca`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/94797cae14e990a80cd8181718bbd25726fcd264) | 补丁整理 II | Reset/SoC/OTP、USB/PCIe、Bridge/SKB、MDIO/PHY 整合；27→20。 | 保留修改区块。 |
| 18 | [`129d2ec`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/129d2ecf09f0aa0fc9e1066d60c555eb0b99b6d2) | 补丁整理 III / PINCTRL (DRV-078) | RNG/Crypto、SPI NAND 芯片支持、PPPoE/teardown；20→17；恢复 DHC PINCTRL_RTD 独立依赖。 | NAND BBT 保持独立。 |
| 19 | [`d13bca5`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/d13bca5adf8445badb2f577ee036854f714d4b7c) | 补丁整理 IV (DRV-079~080) | 标准文件头 35 处；修复 GPHY Makefile hunk 计数；17→14；155 个 hunk 行数检查无错误。 | 未应用到实际内核树；不能标记 PATCH_APPLY_PASS。 |
| 20 | [`fbe36e7`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/fbe36e7970da75a8aa21d6b6d14b0c9efda84580) | I²C / QoS (DRV-081~089) | GPIO 恢复错误处理与释放，拒绝零长度多消息，SMBus QUICK 能力修正；Policer burst 已是 bytes；速率转换防溢出、单规则准入。 | 需核对 Policer 匹配、I²C 时序。 |
| 21 | [`d3d2c1f`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/d3d2c1f5e53cdd2eea880a9611cc62116df7fbe4) | I²C / WDT / QoS (DRV-090~098) | 10-bit 读重复 START、单字节 NACK；WDT 保存休眠前运行状态与 IRQ 停止；Policer 仅端口全匹配、动作校验及统一锁。 | 待复核 I²C NOSTART/STOP、WDT PM/核心 ping、QoS TBF 回滚。 |

## 4. 当前补丁清单（14 个）

目录 `target/linux/rtl9617c/patches-6.18/`；原始 33 → 27 → 20 → 17 → 14，减少 57.6%。

| 编号 | 文件 | hunks（d13bca5） |
|---|---|---:|
| 300 | 300-rtl9617c-platform-gpio.patch | 11 |
| 305 | 305-rtl9617c-system-peripherals.patch | 18 |
| 314 | 314-rtl9617c-usb-pcie.patch | 4 |
| 317 | 317-rtl9617c-rng-crypto.patch | 6 |
| 401 | 401-mtd-nand-bbt-fix-genmask-shift-overflow.patch | 1 |
| 402 | 402-spinand-device-support.patch | 5 |
| 650 | 650-netfilter-flowtable-pppoe-teardown.patch | 9 |
| 654 | 654-netfilter-flowtable-offload-l2tp-pptp.patch | 30 |
| 655 | 655-netfilter-flowtable-work-lifetime.patch | 5 |
| 656 | 656-netfilter-flowtable-offload-dslite-6rd.patch | 28 |
| 657 | 657-netfilter-flowtable-trim-l2-padding.patch | 7 |
| 660 | 660-rtl9617c-bridge-offload.patch | 5 |
| 700 | 700-rtl9617c-ethernet-phy.patch | 23 |
| 730 | 730-net-ethernet-realtek-rtl9617c.patch | 3 |

保留 Netfilter 650/654/655/656/657 顺序，不能因为数量而强行拼接。对比实际内核版本、generic backport/pending/hack 与 target patches；全量 patch apply 前不得宣称合并源码等价。原 NAND 芯片参数、ECC、BBT 布局不做猜测性修改。

## 5. 收尾待办（不是已确认 Bug 列表）

优先级 P0：可能导致启动失败、崩溃、数据路径错误或破坏回退；P1：有明确影响的正确性问题；P2：可后置优化。每项应以源码证据或日志判定 FIXED / NOT_A_BUG / DEFERRED，不要求所有可疑点都改代码。

| ID | 优先级 | 文件 / 模块 | 需检查的证据和验收 |
|---|---|---|---|
| R01 | P0（部分完成） | fe/fe_tunnel.c | 首次 control_write 失败是否走 quarantine；失败释放是否保留 owner/bitmap；retiring、FE 锁、session 数组边界；确认无提前重用。 |
| R02 | P0（部分完成） | ni/ni_wifi.c、rtl9617c-wifi.c、ni_dma.c、ni_qm.c | detach/flush/drain 超时与 DMA free 顺序；DMA/QM 部分启动回滚；RCU、SKB 扩展及引用；不能在硬件仍访问时释放。 |
| R03 | P0（部分完成） | PON / MPCP / OMCI / XG-PON | 复核共用光事件 IRQ、stop/work 锁、密钥有效位与 O5 队列恢复；不更改校准。TYFZA1 O4→O5/TX fault 仅标为 BLOCKED（需原厂与新固件日志及光模块状态对照）。 |
| R04 | P0（已修改，待验证） | I²C | 10-bit read、单字节与多字节 NACK、NOSTART、STOP、IRQ 在超时/恢复/卸载阶段的生命周期；错误情况下总线能释放。标准协议检查与真实硬件验证分别记录。 |
| R05 | P0（部分通过，完整应用 BLOCKED） | kernel patches / Kconfig | 固定实际内核 6.18.y 及 generic patch 树；检查 14 个 target patches 按完整顺序应用、无 reject；复核 upstream API 与 Kconfig/Makefile。 |
| R06 | P1（已修改，待验证） | ni/ni_qos.c | TBF L2/L3 替换失败的旧配置恢复；Policer 匹配、动作、MTU/overhead、并发与端口软件状态；不盲改硬件。 |
| R07 | P1（部分完成） | crypto/realtek/rtk-taurus-crypto.c | DMA 超时清理、workqueue 与 remove、key wipe、PE 共享资源所有权；确定性缺陷才修复。 |
| R08 | P1（部分完成） | TRNG / watchdog / USB3 / SerDes | TRNG 多实例与 COW/读同步；WDT suspend 与 watchdog core ping/clock 状态、nowayout；USB3 power 引用及 reset 状态兼容；设备树解析和边界。 |
| R09 | P1 | MIB / NPTv6 / bridge | clear-on-read 采样错误补偿、prefix refs/重载失败、FDB 老化/锁/设备退出。 |
| R10 | P0 | 全历史回归审查 | 从 e105723 到冻结 SHA 比较，尤其此前修复引入的新类型/API/锁顺序/错误路径缺陷。用实际源码和补丁应用证据收尾。 |
| R11 | P1 | 板级支持 | 八个 profile、DTS、NAND 分区、factory 只读、LuCI/feeds/FXS/无线；每机型保留兼容 ID，不将一机型配置覆盖其他设备。 |

## 6. 收尾计划与退出标准

不设虚假完成时间，不无限扩张扫描范围。建议两轮集中静态审查，而非每次新增随机 Bug。

- 第一轮：R01–R04、R06–R08；只提交能证明的必要修复。找不到硬件证据的项目记录 DEFERRED/BLOCKED，不能冒险修改寄存器行为。
- 第二轮：R05、R09–R11，并交叉复查第一轮及历史修改；检查 patch apply、静态调用关系、配置和 profile。若环境无法执行 patch apply，要显式保留 blocker，由本地准备阶段验证。
- 冻结门槛：没有已确认且未处理的 P0 软件缺陷；所有 P0 候选有结论；已知 blocker 与风险列清；补丁实际应用通过或明确由构建前置准备阶段验证；记录候选 SHA 与可回退 SHA。用户确认后才统一构建。
- 构建：同一冻结 SHA，一次明确的构建计划；先默认 TYFZA1 2.5G、PT1500 H10 2.5G、PT1570 H10 CU 2.5G；其余五个 profile 单独记录，不宣称未编译机型通过。保留构建日志、manifest、sha256sums、profiles.json 和可回退镜像。编译失败只修真实失败原因再重试，不边扫边反复构建。
- 实机：须用户批准刷机；先确认恢复手段。逐机型启动、管理访问、PON 注册/OMCI、LAN/WAN、IPv4/IPv6、VLAN/PPPoE、Wi-Fi、FE/PE/QoS、温度/日志、重启和回退；FXS/USB 按设备存在性验证。禁止写 factory/EEPROM/OTP。TYFZA1 TX fault 未消失前不得宣称 PON 问题解决。
- 最终发布：有对应 SHA、机型和日志的 BUILD_PASS/RUNTIME_PASS；对未测试机型标 UNKNOWN。master 合并需用户批准，注意 master push 会触发构建，避免重复派发。

## 7. 续接规则（每次修改必填）

下一次读取本文件 + GitHub 当前分支 HEAD + compare，先检查 R01，不重复已完成的泛扫。继续使用 `dev/rtl9617c-bugfix`；不要在 master 上逐次提交驱动修复。

每次修复追加记录：日期、Bug ID（下一编号 DRV-144；只有确认缺陷才分配）、优先级、涉及文件/函数、根因证据、最小变更、前后 commit SHA、静态/编译/实机状态、影响机型、风险、回退方式。合并整理提交单独记录，不计为新增 Bug。更新第 5 节对应待办与下一步。

回退：优先对明确有问题的提交使用 git revert（相互依赖的提交按逆序，先检查后续依赖），保留历史；不要默认 force push 或 reset master。开发分支基线 `e10572345a99b790f647e164078768130bc0b64e` 是代码回退点，不是已验证固件。历史最后已知成功构建 47488864821 / ddb0a01c0203a8b81a0faa753c8dddc29fd4d3bf 来自前期记录，本次未重新验证其产物是否仍可获取。

### 后续日志模板

| 日期 / 批次 | ID / 优先级 | 证据与变更 | commit / parent | 验证与影响 | 回退 / 下一步 |
|---|---|---|---|---|---|
| YYYY-MM-DD | DRV-099 / 待定 | 待确认 | 待提交 | NOT_TESTED | 待定 |

当前下一步：R02 WFO 生命周期剩余审查，再 R03/R04。不要开始编译。

### 2026-12-08 收尾第一轮：R01 / R02

代码提交 [`f8fd9a8`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/f8fd9a88723f73a8b50da7d886b745339b702241)；parent `19aec7c90230d6aecb72a734f981edd7c653789c`。

| ID | 优先级 | 文件 / 证据及最小变更 | 验证、影响及回退 |
|---|---|---|---|
| DRV-099 | P0 | fe/fe_main.c: rtl_fe_install_tunnel；fe_hw.c 的 rtl_fe_cls_write_pair 可在 FIB/ODD/EVEN 多阶段写入失败。原先在成功后才 mark_cls，导致 rollback 看见 cls_active=false 时跳过 clear_pair。改为先标记已保留 CLS pair，再执行硬件写入，已有 rtl_fe_delete/retry 路径负责清理，清理失败保留资源。 | CODE_CHANGED；静态核对调用关系，待编译及故障注入/隧道卸载实机验证。涉及全部使用 FE 隧道卸载的机型；回退 f8fd9a8 前需核对依赖。 |
| DRV-100 | P0 | ni/ni_qm.c: rtl_ni_qm_start；五处早期失败直接 return，err_drain 未调用 QM stop。统一 goto err_drain，调用现有 rtl_ni_qm_stop，沿用正常停机 1–2ms settle，再归还 RX page_pool 缓冲。 | CODE_CHANGED；未证明硬件超时后一定静止，待编译及启动失败/重试验证；所有 NI 机型；回退同上。 |

R01 复核：control_write 首次失败已走 err_clear_ctrl（NOT_A_BUG），session 数组长度与循环上限一致；flow_put 保留 bitmap 到 hardware clear/EIF release 成功，retiring 拒绝复用。CLS 部分写入回滚已修改（DRV-099）。隔离槽在硬件清理持续失败时可能耗尽，暂保持隔离，不猜测硬件恢复；FE 全调用锁关系留 R10 复核。R01 标记部分完成，未获得实机 PASS。

R02 复核：QM 启动错误统一停止/回收已修改（DRV-100）。rtl_ni_dma_wifi_vp_stop 忽略排空超时，radio_detach 随后释放 coherent ring；当前 API 为 void 且调用者可能继续释放外部资源，不能只加 return 或延时。需确认 PE 停机契约及 VP idle 保证，再决定隔离/回收策略。Wi-Fi FE flush 失败后的 ID 重用也待检查。R02 仍 OPEN；禁止以本次修改宣称 DMA 安全已验证。

下一步：R02 剩余 WFO 生命周期审查，再 R03/R04；下一确认 Bug 编号 DRV-101。仍不编译、不刷机、不合并 master。

### 2026-12-08 R02：Wi-Fi ID 生命周期

代码提交 [`8dc27b6`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/8dc27b64b647ae2d587e4ee25d3a2028811863a4)；parent `d4f05e1c24382f2c209feb262c7402fe501420c2`。

| ID | 优先级 | 证据与变更 | 验证与风险 |
|---|---|---|---|
| DRV-101 | P0 | ni/ni_wifi.c、ni/ni.h：detach 原先忽略 FE flush / VP drain 错误并清空 RCU 指针，attach 仅凭空指针复用 ID。增加 RTNL 保护的失败 ID 隔离数组，detach 仍完成 RCU 同步与引用释放，并返回错误。 | CODE_CHANGED；异常 ID 隔离直到 NI reprobe，不主动重置硬件；连续异常可能耗尽 60 个 ID，需实机确认。 |
| DRV-102 | P0 | fe/fe_main.c、fe/fe.h：新建 rtl_fe_detach_wifi_port，清除 wifi_id 并保留 flow block 绑定；port_ready 拒绝未附着的 Wi-Fi 端口。 | CODE_CHANGED；DOWN/UP、TC 绑定及 FE 配置禁用路径待回归。 |
| DRV-103 | P0 | rtl_fe_flush_locked 遍历所有目标流，记录首个错误而非立即返回，失败流沿既有 retry 路径清理。 | CODE_CHANGED；影响通用 FE flush，需核对 PON/网口失败重试。 |
| DRV-104 | P0 | rtl_fe_add_wifi_port：改变 wifi_id 之前检查仍引用该端口的流表；存在则返回 EBUSY。 | CODE_CHANGED；异常清理未完成期间可暂时拒绝 WFO 注册；正常流表已清理的 DOWN/UP 路径保留。 |

四项同属一次提交，静态对照 FE port_ready、flush、NI attach/detach、wifi_del 调用；尚未构建或实机验证。回退可 revert 8dc27b6（先检查后续依赖）。影响启用 Wi-Fi/FE 的机型，通用 flush 改动亦需其他 profile 回归。

R02：ID 复用及新流表准入已修改。Radio VP stop 的硬件排空超时及 PE/外部 DMA buffer 生命周期仍 BLOCKED（需要确认实际 PE/WFO 停机契约，不能盲目修改 void API 或假设延时保证 DMA 静止）。下一项 R03 PON 共用中断和状态回归；之后 R04 I2C。下一确认编号 DRV-105。不编译、不刷机、不合并 master。

### 2026-12-08 R03：PON 共用 IRQ 与会话状态回归

代码提交 [`0886f9d`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/0886f9da86732ac01163afda7468dca7856da800)；parent `55d28fe2dd10a8d014a29fdbdc405360d6107b9d`。

| ID | 优先级 | 文件 / 根因及变更 | 验证与风险 |
|---|---|---|---|
| DRV-105 | P0 | pon/epon/mpcp.c: rtl_mpcp_irq_thread 在 pon->lock 之前读取 pending，可能跨模式变更使用旧中断状态。移入同一互斥区，空 pending 先解锁再返回。 | CODE_CHANGED；共用 optical IRQ 及 EPON/GPON/XG-PON/XGS-PON 分支仍保留；待并发模式切换实机验证。 |
| DRV-106 | P1 | pon/itu/omci.c: rtl_xgpon_generate_data_key 在 CMAC 失败时旧 valid 位可能仍为 1，且 encrypted_key 可能已变。生成前清除对应 slot 软件 valid 位，仅成功后置位。 | CODE_CHANGED；不改变密钥算法或硬件寄存器布局；失败后的 OLT 重试待验证。 |
| DRV-107 | P0 | pon/itu/xgpon_recovery.c: rtl_xgpon_halt_locked 可能在 restart 分配失败或 paths invalidate 失败后保留旧 OMCC/key 状态。推进 line epoch，清除 OMCC ready/key valid/state/pending，使用 omci_key_lock 清除 key_ready。 | CODE_CHANGED；不宣称硬件密钥表已清除，待恢复及注册测试。 |

R03 静态复核：EPON mpcp_enabled guard 不覆盖 ITU 光事件分支；XG-PON optical handler 自身检查 xgpon_enabled；health/recovery worker 持 control_lock 与 pon->lock，stop 使用非同步 cancel 避免在 control_lock 下等待同锁 worker。未证明所有调度竞态均消除，留 R10 回归。O5 恢复仍是状态采样检查而非连续硬件监测。TYFZA1 TX fault/O4→O5 根因仍 BLOCKED，需实机对照；不改校准或发射参数。上述代码适用相关 PON 机型，尚未编译及刷机。可 revert 0886f9d，先核对后续依赖。

下一步：R04 I²C 状态机与错误退出；下一确认 Bug 编号 DRV-108。仍不编译、不刷机、不合并 master。

### 2026-12-08 R04：I2C 状态机、IRQ 与错误退出

代码提交 [`41606ab`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/41606ab530ebd3b67dae8e9af9e33947123f823d)；parent `6364ac9fad726e993e1653fb2395dd4badba026c`。

| ID | 优先级 | 文件 / 根因及变更 | 验证与风险 |
|---|---|---|---|
| DRV-108/110 | P0 | i2c-taurus.c: hw_init 不再提前开启 IE0；execute_msg 在设置 active 后启用；IRQ 仅在 block 为真时重新开启，避免超时/空闲后重新开中断。 | CODE_CHANGED；待 probe、超时及 remove 回归。 |
| DRV-109 | P0 | taurus_i2c_intr 原来 DONE 缺失仍推进 FSM；改为不推进并等待正常完成或超时。 | CODE_CHANGED；DONE/INT0 硬件时序需验证。 |
| DRV-111/112 | P1 | xfer 全消息预检查只接受 RD/TEN/DMA_SAFE，地址不超过对应 7/10-bit 范围；移除未广告且不完整的 NOSTART 处理入口。 | CODE_CHANGED；正常组合读写保留，特殊 NOSTART/STOP/RECV_LEN 等明确拒绝；兼容性风险需验证。 |
| DRV-113 | P0 | NACK 时若 ACK_BUSY 仍置位，尝试 STOP 并轮询总线空闲，超时沿既有 GPIO recovery/hw_init 恢复；仲裁失败不主动驱动 STOP。 | CODE_CHANGED；独立 STOP 命令及 BUSY 位语义尚未实机确认，必须列入 R10 回归和硬件验证。 |
| DRV-114 | P1 | block 的异步等待读使用 READ_ONCE，发布和完成写使用 WRITE_ONCE。 | CODE_CHANGED；未声称消除全部 IRQ/timeout 竞争。 |

R04：已对照 Linux v6.18 I2C UAPI 能力位，检查 10-bit 重复 START 和最后一字节 NACK，普通读写路径保持。不能仅凭静态检查认定 STOP/ACK_BUSY、DONE 清除语义与实际 Taurus 控制器一致；如有硬件文档应优先确认。所有使用 I2C 的机型均需测试，尤其 BOSA EEPROM 正常读取和异常总线释放（只读测试）。回退可 revert 41606ab，先检查后续依赖。不改 I2C 频率、校准参数，不编译。

下一步 R06：QoS TBF 部分配置失败后的回滚，随后 R07 Crypto、R08 基础驱动；R05 实际 patch apply 留第二轮。下一确认编号 DRV-115。

### 2026-12-08 R06：QoS TBF 事务回滚

代码提交 [`9562f29`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/9562f290d8d382fb16f40543806232d498564526)；parent `2b3c81d502f33016338dc1bb36731f0bc6fea515`。

| ID | 优先级 | 文件 / 根因及变更 | 验证与风险 |
|---|---|---|---|
| DRV-115 | P1 | ni/ni_qos.c: qos_setup_tbf REPLACE 原先 L2 成功而 L3 失败时，仅在无旧 handle 时尝试关闭 L2，未恢复旧配置。写前在 qos_lock 下读取两侧原始行，失败时按 L3→L2 顺序尝试恢复。 | CODE_CHANGED；未验证实际硬件间接访问和 TBC 动态字段恢复行为。 |
| DRV-116 | P1 | DESTROY 原先可能只关闭一侧，虽保留软件 handle 但两条硬件路径不一致。统一使用事务回滚流程，成功后才清除 handle。 | CODE_CHANGED；需测试普通与 DeepQ 数据路径。 |
| DRV-117 | P1 | 间接访问超时无法判定写入是否生效，保留受影响行的 pending 标记和原始快照，下一次 TBF 操作先尝试恢复，不覆盖待恢复快照；失败日志及 debugfs rollback_pending。 | CODE_CHANGED；恢复仅在本次或后续 TBF 操作尝试，没有新增后台重试；若硬件持续忙，仍需排障。共享全局 shaper enable/IPG 配置不回滚，避免影响其他端口。 |
| DRV-118 | P1 | TBF 速率先除 125 换算 kbps，拒绝小于 1 或超过 65535999 的值，避免原有静默钳位。 | CODE_CHANGED；非整数 kbps 仍采用原有向下取整。 |

R06：核对 Linux v6.18 的 tc_tbf_qopt_offload_replace_params 及 flow_action_entry.police 字段。TBF max_size 并非独立的 token bucket burst 参数；当前 offload API 没有直接提供原始 burst，暂保留已有 max_size 映射，不宣称精确模拟软件 TBF。Policer MTU/overhead 和 peakrate 的完整硬件语义仍缺资料，保留 R10/实机验证项；未擅自调整硬件固定 IPG 或 policer 类型。全局 qos_st 单实例假设需 R08/R10 结合 probe/remove 生命周期复核。涉及启用 TBF 的各机型，特别 LAN DeepQ 路径。回退可 revert 9562f29，先检查后续依赖。尚未编译、未运行故障注入测试。

下一步 R07 Crypto DMA 超时/队列及 remove 生命周期；再 R08 基础驱动。下一确认编号 DRV-119。不编译、不刷机、不合并 master。

### 2026-12-08 R07 / R08：Crypto 与 TRNG 生命周期

代码提交 [`0a460ab`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/0a460ab336b4e3c1e8bc1e076a23ce7548ab6cc5)；parent `4d29656482e558bf22a50c777dc7642857801a72`。

| ID | 优先级 | 证据与变更 | 验证与风险 |
|---|---|---|---|
| DRV-119 | P0 | rtk-taurus-crypto.c: PE acquire 原先先置 pe_owned 再 flush_work，ISR 可能在当前 ARM 操作仍需 IRQ 时屏蔽中断。改为在 hw_lock 内发布所有权、停 IRQ、初始化；排队请求在 hw_lock 下判断并回退。 | CODE_CHANGED；PE 所有权切换及中断完成须实测。 |
| DRV-120 | P0 | q_lock 下关闭请求准入，并把 queue_work 放在同一锁内，防止 enqueue 与 workqueue 销毁竞争。probe 注册失败及 remove 先 stop_queue。 | CODE_CHANGED；尚未证明所有热拔除及 crypto transform 生命周期安全。 |
| DRV-121 | P1 | PE acquire/release 日志原来在释放 global_lock 后使用 rdev，移到锁保护范围。 | CODE_CHANGED；rtk_crypto_pe_is_owned 的无锁全局指针访问仍留 R10 审查。 |
| DRV-122 | P1 | platform driver suppress_bind_attrs=true，防止普通 sysfs 手动解绑与存量 crypto transform 竞争。 | CODE_CHANGED；明确取消手动 bind/unbind 能力，不代表实际 platform device 删除安全。 |
| DRV-123 | P1 | taurus-trng.c: 全局 hwrng 改为设备内嵌对象，按 dev_name 注册。 | CODE_CHANGED；hwrng 名称改变需检查用户空间依赖；共享 TRNG 电源位仍假设 SoC 单物理实例。 |
| DRV-124 | P1 | TRNG ready 与 RESULTR 消费在 raw spinlock 下重新检查；hwrng/sysfs 使用统一读字 helper，避免复位或并发读穿过 readiness 检查。 | CODE_CHANGED；随机数据质量及复位时序待验证；不改变 quality、校准、硬件自检配置。 |
| DRV-125 | P1 | TRNG 去除无界 in_reset 自旋，使用原 1500us 有界轮询和 -EAGAIN，使用 memcpy 避免不对齐写入。 | CODE_CHANGED；验证 hwrng 核心重试、sysfs 短暂失败及熵采集。 |

R07：确认现有 rtk_wait_done 在 IRQ/poll 超时或 ERR 时执行既有 SRST 初始化；没有资料证明 SRST 后 DMA 已完全静止，故不修改硬件复位参数，不宣称 SG unmap 安全。保留 zero_copy 默认 false；实际 DMA 超时静止保证、PE 卸载顺序、全局指针 lifetime 为 BLOCKED/R10。R08：TRNG 软件问题已处理，Watchdog PM、USB3、SerDes 待收尾；本批未改 WDT。涉及所有相应驱动机型，未编译未实测。可 revert 0a460ab，先核对后续依赖。

下一步 R08 剩余 WDT/USB3/SerDes；再进入 R05/R09/R10/R11。下一确认编号 DRV-126。不编译、不刷机、不合并 master。

### 2026-12-08 R08：Watchdog / USB3 / SerDes 收尾

代码提交 [`ceec620`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/ceec620c0cc4233b51e5fcfc58129daf3a98f642)；parent `761327794aa6708343a541ff415564eff9056742`。

| ID | 模块 | 证据与修改 | 验证 |
|---|---|---|---|
| DRV-126 | WDT | Linux 6.18 watchdog_stop_ping_on_suspend() 使核心 PM notifier 停止 timer/worker，避免驱动关闭时钟后继续喂狗。 | CODE_CHANGED |
| DRV-127 | WDT | remove 先 watchdog_unregister_device 同步核心工作，再停止硬件、屏蔽并释放 IRQ。 | CODE_CHANGED |
| DRV-128 | WDT | 检查 MMIO 至 INT_0 寄存器的最小长度。 | CODE_CHANGED |
| DRV-129/130 | USB3 | devm_gpiod_get_optional / devm_clk_get_optional_enabled 的真实错误不再当作可选资源缺失；NULL 可选资源仍允许。 | CODE_CHANGED |
| DRV-131 | USB3 | DT PHY 地址索引及自动校准访问范围检查在 host reset 前完成。 | CODE_CHANGED |
| DRV-132 | Lane | serdes-reg 非零、长度及对齐，serdes-cfg 全部地址预验证；SGMII 默认寄存器范围检查。 | CODE_CHANGED |
| DRV-133 | Lane | 在共享 power controls 更新前映射可选 SerDes MMIO；配置过程持 core lock 并传播失败。无 serdes-reg 的 PCIe/USB lane 保持可选语义。 | CODE_CHANGED |

R08 已完成本阶段静态处理。对照现有 DTS：watchdog MMIO 0x34，S3 SGMII serdes-reg 长度 0x1000，USB3 两个 PHY MMIO 长度均 0x1000。未进行全 profile DT 编译。仍需验证 watchdog nowayout/PM 策略、reset routing 错误处理、lane shared regmap 写失败回滚及 USB3 电源引用；未声称这些硬件语义已完全解决。R01–R04/R06–R08 均已完成第一轮处理，遗留 BLOCKED 项留 R10/实际硬件验证。回退可 revert ceec620，先核对后续依赖。下一阶段 R05/R09/R10/R11；下一确认编号 DRV-134。暂不编译、不刷机、不合并 master。

### 2026-12-08 R05：固定内核与补丁依赖交叉审查（无代码修改）

审查基线 `2928248f15fc33ae60f5fb4249e3892bb822010f`；下一确认缺陷编号仍为 DRV-134。

- `target/linux/generic/kernel-6.18` 固定 Linux 6.18.64，SHA256 `020d45510c539972e6f14c5c71566878d3b7ef56fb082b3e09134f2ebaade562`。
- `include/quilt.mk` 的 Kernel/Patch/Default 确认先复制 kernel_files，再按 generic-backport → generic pending → generic-hack → platform 顺序应用；不能直接拿 6.18.0 检查目标补丁。
- 14 个目标补丁逐个重计 155 个 hunk 的 old/new 行数，全部一致（PATCH_FORMAT_PASS 仅此范围）。
- 通过 GitHub gregkh/linux v6.18.64 读取基线文件，确认真实枚举为 NF_FLOW_PENDING，不是 NF_FLOW_HW_PENDING；不做错误的符号替换。
- 对 12 个基线文件实施精确上下文的内存中逐 hunk 应用（旧内容必须唯一完整匹配，不允许 fuzz）。只选择了已识别相关 generic patches，按实际目录顺序后应用目标补丁 650/654/655/656/657。结果见下表。不是完整 kernel tree 的 GNU patch/quilt 实际应用。

| 目标补丁 | 目标 hunks | 精确上下文匹配并应用 |
|---|---:|---:|
| 650 PPPoE / teardown | 9 | 9 |
| 654 L2TP / PPTP | 30 | 30 |
| 655 work lifetime | 5 | 5 |
| 656 DS-Lite / 6RD | 28 | 28 |
| 657 L2 padding | 7 | 7 |
| 合计 | 79 | 79 |

第一组 4 文件：include/net/netfilter/nf_flow_table.h、net/netfilter/nf_flow_table_{core,offload,ip}.c；20 个选定 generic hunks、49 个 target hunks 均唯一匹配。第二组 8 文件：drivers/net/ppp/{ppp_generic,pptp}.c、include/linux/netdevice.h、include/net/flow_offload.h、net/l2tp/l2tp_ppp.c、net/ipv6/{ip6_tunnel,sit}.c、net/netfilter/nf_flow_table_path.c；24 个选定 generic hunks、30 个 target hunks 均唯一匹配。第二组第一次漏检通用前置 706-01-v7.3-net-pass-net_device_path_ctx-to-dev_fill_forward_path.patch，导致 706-02 的 path 上下文无法匹配；补入 706-01 后从原始文件重跑通过，属于检查范围问题而非确认的仓库缺陷。合计 44 个选定 generic + 79 个 target hunks = 123 个精确上下文应用通过。未验证所有 generic 叠加、overlay 文件、其余 76 个 target hunks 的真实上下文及编译/API 兼容性。

R05 完整 PATCH_APPLY_PASS 仍 BLOCKED：当前容器没有完整 6.18.64 源码或仓库 clone，github.com / cdn.kernel.org 无 DNS 解析，无法下载源码及执行完整补丁应用。GitHub 文件读取不等于完整构建环境。已准备好配置、源码缓存及必要 host tools 的本地环境，可在候选分支、干净 kernel build tree 上执行 `make -j1 target/linux/prepare V=s`，先确认该目标依赖不启动额外编译，再保存准备阶段日志；核对 6.18.64 tarball hash、完整应用顺序、无 rejects、无 failed/malformed hunks，检查是否出现 fuzz/offset 并逐项审查。若需要准备 host tools，另行征得用户同意；本次未执行此命令，也没有触发 CI。不要将部分上下文检查标成全量 PATCH_APPLY_PASS。当前不为减少数量继续合并补丁。

下一步 R09 MIB/NPTv6/Bridge，再 R10 全历史回归、R11 机型配置，最后汇总冻结门槛。无新 Bug 编号，不修改驱动，不编译、不刷机、不合并 master。

### 2026-12-08 R09：NPTv6 引用复用检查

代码提交 [`317e317`](https://github.com/Li-tian-suo/rtl9617c-immortalwrt/commit/317e31756d4c1487d41da0a612dc274837d5513c)。

- DRV-134（P1，CODE_CHANGED）：fe/fe_napt6.c 的 prefix_del 最后一个引用清零失败会保留软件 refs/prefix，但硬件两个字可能已部分清零；prefix_add 原先仅按软件值增加引用。现在在 n->lock 下复用前读取硬件前缀，不匹配返回 -EIO，不增加引用，不尝试猜测性重写寄存器。影响使用 NPTv6 的 profile；尚未编译/实测，可 revert 317e317，先核对后续依赖。
- MIB：rtl_ni_mib_update 在已知 clear-on-read 模式仍进行 pre/raw/post 多次读取，失败时可能丢失已消费计数；需统一采样及累计策略，并确认实际硬件清零语义，暂不改计数映射。
- Bridge：660 补丁的 FDB refresh 有 RTNL assertion、RCU 保护及 dst 校验；尚未验证全部调用点和 FDB 老化竞争，不能标记完成。
- NPTv6 reload 失败后的硬件状态、debugfs 与 teardown 生命周期仍待复查。R09 部分完成，下一编号 DRV-135；继续 R09 后再 R10/R11。未编译、不刷机、不合并 master。

### 2026-12-08 R09：FE/NAPT6 退出竞态

- DRV-135（P0，CODE_CHANGED）：rtl_fe_destroy 原先在停止 bridge、disable FE、停止 cleanup/acct work 后才调用 rtl_fe_napt6_exit 取消全局参数入口；期间 module parameter setter 仍可执行 reload 并重新启用 FE。将全局指针注销拆为 rtl_fe_napt6_unpublish，destroy 入口在取得 fe->lock 前调用，使用既有 reg_lock 等待正在执行的 reload，后续 exit 重复注销安全。保持 reg_lock → fe->lock 顺序；不改变硬件寄存器配置。代码提交 d5799e2（helper）、d2f2d3e（声明）、89d2029（调用），三者必须一起保留，回退按逆序。基线 8c48242。影响所有 FE profile；待编译、并发参数修改/卸载测试。
- NAPT6 reload：enable_locked 失败可能使 FE 保持 disabled，setter 恢复参数值并不等于恢复硬件；目前保留失败后禁用策略，不能在未确认 restore 成功时强行重新开启。destroy 忽略 disable/restore 错误后的 DMA 静止保证留 R10 P0。
- Bridge：已读 fe_bridge.c 的 FDB refresh 两个调用点，均在 worker 的 RTNL 区间，过期删除使用 cookie+gen 匹配；未发现这两个调用点缺 RTNL。FDB 更新与 MAC 漂移竞争尚待实机验证。debugfs 使用正常 debugfs_create_file，destroy 先 remove_recursive 再释放 manager；未发现该入口的确定性 UAF。
- MIB clear-on-read 采样语义仍缺硬件证据，暂不猜测修改。R09 剩余重点为 MIB 与 FE 失败恢复；下一编号 DRV-136，随后 R10/R11。不编译、不刷机、不合并 master。

### 2026-12-08 R09 收尾：FE 错误可观测性及硬件阻塞项

- DRV-136（P1，CODE_CHANGED）：rtl_fe_enable_locked 原先忽略 prepare 失败后的 restore 错误。现在同时记录原始错误与回滚错误，保留原始返回值。提交 73b38d5，parent cf9f369。
- DRV-137（P0 风险的诊断改进，CODE_CHANGED）：rtl_fe_destroy 原先丢弃 disable 返回值；现在输出明确的硬件未确认静止告警。提交 1e30888，parent 73b38d5。此项仅修复错误静默，不是 DMA 安全修复，仍存在释放风险。
- R09 MIB：已知 clear-on-read 路径的多次读取与失败损失须依赖实际寄存器语义确认；不猜测更改，DEFERRED。FE disable 即使有流删除失败仍执行 restore，可能令 cleanup retry 访问已恢复的表；改变顺序亦可能影响硬件停止契约，列为 R10 P0 待解决，不视为已修复。destroy DMA 静止同属未解决风险。
- R09 静态审查阶段收尾（不是验收），未消除上述 blocker。下一步 R10 历史回归，优先核对 FE 所有权、NI/WFO DMA 和错误退出调用链；下一确认编号 DRV-138。两个提交仅诊断变更，可独立 revert，均未编译、未刷机、不合并 master。

### 2026-12-08 R10 第一批：FE/NI 历史回归

基线 e105723，审查起点 f871bdb（ahead=44, behind=0，含日志），compare 中 FE/NI 12 个修改文件；本批仅审查相关 FE/NI 调用链，未完成所有文件回归。

- DRV-138（P0，CODE_CHANGED）：rtl_fe_enable_locked 在 prepare 前检查 fe->flows 非空即 EBUSY，防止失败删除遗留的软件所有权跨 FE 重新初始化。提交 2ad6ba4，parent f871bdb。仅阻止重新启用，不解决 restore 后的 retry 访问旧表问题。
- DRV-139（P1，CODE_CHANGED）：rtl_fe_flush_source_locked 在首个端口失败后原先立即退出，其他同 source 端口不被清理。现在尝试所有端口并保留首个错误，沿用 rtl_fe_flush_locked 的错误聚合。提交 6b35caa，parent 2ad6ba4。影响 PON detach；待多端口及异常删除验证。
- P0 OPEN：FE disable 调用 restore 时可能仍有 failed flows；restore 交还硬件表后 cleanup retry 仍可访问。需要确认停机/同步与间接表访问契约后设计安全的 ownership transition；不能仅延迟 restore 或更改硬件 enable 位就宣称安全。destroy 同样缺硬件静止保证。
- P0 OPEN：NI WFO radio detach 的 VP drain poll 返回值未处理，随后 QM detach/free coherent；现有 Wi-Fi ID quarantine 不保护 radio DMA。需追踪 PE stop、外部 RX buffer 所有权与 NI engine_put 的完整调用链。ARM VP stop 使用全局 reset，但无证明 reset 后 DMA 静止。暂不改变 void API、复位或释放顺序。
- 两项代码修改均未编译/实测，可逆序 revert。下一编号 DRV-140。R10 继续 FE/NI 生命周期，再历史 PON/I2C/Crypto/QoS/基础驱动与补丁回归。不编译、不刷机、不合并 master。

### 2026-12-08 R10 第二批：FE scheduler 与 NI 停机调用链

- DRV-140（P1，CODE_CHANGED）：fe/fe_main.c 中 rtl_fe_prepare 同时写 RTL_L2TM_ES_SCH_CFG0(12/13)，但 rtl_fe_saved_regs 只保存 scheduler 13；restore 遗漏 12。加入原有保存/恢复数组，沿用既有寄存器读写，无新增寄存器地址或配置值。提交 f7e3f97，parent 48559f7；待编译和 FE restart/模式切换验证，可 revert。
- 已核对 ni_main.c：engine_put 仅减少 users，正常端口 bounce 不停止共享引擎；最终 shutdown/remove 才调用 engine_stop。remove 先 rtl_wifi_stop，再注销 QM/端口，随后 engine_stop、FE destroy。FE stop 返回 void，因此底层失败不会阻止 NI 后续停机；不能把 engine_put 当成 DMA reset 保障。
- FE restore/retry P0 仍 OPEN：restore 会恢复原 HASH/ACTION base、控制寄存器、CAM/mask 等；若遗留 flow，cleanup 仍会操作硬件，且最终 remove 可能释放 coherent memory。尚缺可靠停机与所有权交还契约，未修改停机顺序。WFO radio DMA 的 PE 生产者调用链尚未完整追踪，仍 OPEN。不能将 scheduler 修复视为两项 P0 风险关闭。
- 下一步：继续追踪 PE/WFO 上层 stop，核对 FE restore/retry 与最终回收；之后 PON/I2C/Crypto/QoS 等历史回归。下一确认编号 DRV-141。未编译、未刷机、不合并 master。

### 2026-12-08 R10 第三批：FE 残留 cookie 与 WFO QM 生命周期

- DRV-141（P0，CODE_CHANGED）：fe/fe_main.c rtl_fe_destroy 在异常遗留流表路径直接 kfree(flow)，但 flow->hashed 可能仍在 cookies rhashtable，且 FLOW_CLS_DESTROY/STATS 有 RCU lookup。改为先解除 hash 链接，再沿用正常 rtl_fe_delete 的 kfree_rcu；保留已有 rhashtable_destroy 与 rcu_barrier。提交 02a20e2，parent b49422b。仅修复残留流对象的回收顺序，不代表外部 TC callback 或 DMA 生命周期全部安全；待编译与异常删除/卸载验证，可 revert。
- WFO：rtl9617c-wifi.c 的 rtl_wifi_stop 只注销 netdevice notifier、拆除逻辑端点，并未调用 radio_detach；不能将其当作 PE 停止确认。ni_qm.c 的 radio_stop_locked 停止 scheduler，未 pool_ready 时关 EQ，然后固定等待；radio_detach 在 pool_ready 为真时保留 QM pool，但 NI radio detach 仍释放 uplink coherent ring。完整 PE 上层调用方未定位（GitHub 默认分支代码搜索无结果），硬件 drain/idle 契约仍 BLOCKED，不更改寄存器或释放接口。
- FE restore/retry P0 与 WFO DMA 静止 P0 均未关闭。下一步继续按证据核对 PE 调用方或记录阻塞后转入 PON/I2C 历史回归，下一编号 DRV-142。未编译、未刷机、不合并 master。

### 2026-12-08 R10 第四批：I2C 恢复与 PON/OMCI 退出核对

- DRV-142（P2，CODE_CHANGED）：i2c-taurus.c 的 NACK 后 STOP 超时分支忽略 i2c_recover_bus 返回值，而普通传输超时分支已有错误日志。补齐日志，保留原始 NACK 返回和现有重新初始化策略。提交 85230ba，parent 5fe3b57；仅诊断改进，不等于总线恢复成功。
- DRV-143（P1，CODE_CHANGED）：GPIO 总线恢复生成 STOP 时先释放 SCL、再释放 SDA，原先只在九次脉冲结束时检查 SCL，没有检查生成 STOP 时 SCL 是否实际为高。增加该时点读回，低电平返回 EBUSY，读失败传递负 errno，统一释放 GPIO 并恢复 pinctrl。提交 996f178，parent 85230ba；不修改寄存器或 GPIO 电气配置。待实机验证 clock stretching、GPIO 极性及 STOP，不能宣称已解决控制器 STOP/BUSY 硬件语义。
- PON/OMCI 已核对 pon_main.c probe error、shutdown/remove，mpcp.c 初始化/停止，omci_channel.c 收发长度与移除路径，omci.c MIC/dying gasp 停止：现有 IRQ mask/synchronize 和工作取消措施保留；尚未完整证明 NI 收包回调与 OMCI/OAM 销毁的同步，继续检查回调注册/注销链。TYFZA1 O4→O5 发光故障仍未解决。I2C FSM 拒绝零长/不支持 flags、十位读重复 START、超时清 msg、remove 先删 adapter 再释放 IRQ/clock 的保护保留。
- 两个新提交均待编译/实机，可分别 revert。R10 继续 PON RX 生命周期，再 QoS/Crypto 等回归。下一编号 DRV-144；未编译、未刷机、不合并 master。

### 2026-12-09 R10 第五/六批：PON RX 生命周期与 QoS 实例状态

- DRV-144（P1 诊断，CODE_CHANGED）：OAM remove 检查并记录 FE detach 失败，仍执行后续 NI detach。提交 f90b02c，parent 5afc5dd。PON QM 接收在 RCU read lock 下执行，NI detach 清除 endpoint 后 synchronize_net，OAM remove 先 detach 再释放 OAM/OMCI；正常 RX 卸载同步已核对，不代表所有 TX/IRQ 或 FE 硬件清理均安全。
- DRV-145（P1，CODE_CHANGED）：QoS 全局静态 qos_st 跨 NI probe/remove 残留 TBF rollback、handle、policer、EEE、FC 初始化标志。状态结构迁入 ni.h 并嵌入 struct rtl9617c_ni，ni_qos.c 全部访问改为对应 NI 实例；沿用 devm_kzalloc 与现有 qos_lock，不改变硬件编程逻辑或端口 bounce 行为。提交 4b802e9、eee6ea6，必须一起保留/逆序回退，后续可合并。静态核对旧 qos_st 访问消失、实例字段存在；未编译。待验证重绑、TBF/ETS/EEE 及硬件残留配置（软件状态隔离不等于硬件复位）。
- 下一编号 DRV-146；继续 Crypto/TRNG、WDT/USB/SerDes 与补丁回归。FE/WFO DMA、I2C 硬件语义等 blocker 保留。未编译、未刷机、不合并 master。

### 2026-12-09 R10 第七批：Crypto/TRNG 回归

- DRV-146（P2，CODE_CHANGED）：TRNG probe error/remove 原先忽略 power-down 返回值并可能错误输出成功日志；补充失败告警，保留原始错误返回及 IRQ/hwrng/sysfs 注销顺序。提交 6c583c9，parent b41cf85。仅诊断修复，待编译/实测，可 revert。
- Crypto 已核对 probe 注册失败、stop_queue、worker、remove、IRQ 与 transform 生命周期保护；现有 suppress_bind_attrs、队列停止与 flush 保留。硬件 SRST 后 DMA 静止及 PE 所有权最终释放契约仍未验证。时钟 KAT 回滚返回值未完整处理，后续需确认恢复策略；未调整硬件时钟或寄存器。
- TRNG 已核对读锁、reset、IRQ 注销、hwrng_unregister 与 sysfs_remove_group；自检失败后的随机数质量仍需硬件依据，不宣称通过。下一编号 DRV-147；转入 WDT/USB/SerDes 及补丁回归。未编译、未刷机、不合并 master。

### 2026-12-09 R10 第八批：USB2 边界与 WDT/USB3 回归

- DRV-147（P1，CODE_CHANGED）：USB2 probe 校验 portmask 非零且仅含两个有效端口，并按最高使用的 FORCE_MODE 寄存器检查 u2host_reg resource_size；不改变现有寄存器值和复位顺序。提交 ccbebd9，待编译及八板 DTS 配置核对，可 revert。
- WDT：核对 IRQ 注销、PM clock 与 watchdog core 顺序；probe 中 reset routing 错误传播及 delay arithmetic 仍需确认，未更改复位策略。USB3：既有 PHY mask、寄存器范围、power_lock 与 power-off 保护保留。SerDes 独立驱动尚未完整复核，不标记通过。
- 下一编号 DRV-148；完成 SerDes 与补丁依赖、最终差异检查。此前 P0 硬件所有权阻塞保留。未编译、未刷机、不合并 master。

### 2026-12-09 R10 第九批：独立 SerDes 控制资源边界

- DRV-148（P1，CODE_CHANGED）：phy-taurus-lane.c probe 原先未检查 control/power 资源是否至少容纳 u32、是否对齐，也未检查 S3 SGMII 固定 PCS_CONTROL 偏移是否在 control 资源中。统一获取两资源并校验，fallback 保持各自映射，S3 SGMII 额外校验最高固定偏移。提交 892baeb，parent 613cb4b；不修改寄存器配置值。待八板 DTS 兼容检查及编译，独立可 revert。
- SerDes 已复核 lane ID、重复 ID、DT serdes-cfg、映射失败先于供电、mutex；regmap 错误传播与共享 lane 互斥/回滚仍待硬件契约，不宣称上电通过。WDT delay arithmetic 与 routing 错误传播仍未完成，不修改硬件复位参数。
- 基线比较在本轮前为 ahead=62, behind=0；已定位合并补丁 300/305/314/317/402/650/660/700 及 654–657 修改，尚未重新执行全量 apply。下一编号 DRV-149，转入最终补丁/差异核对，WDT 遗留单独核查。未编译、未刷机、不合并 master。

### 2026-12-09 R10 第十/十一批：补丁结构与 WDT 收尾

- 复核 12 个变更后的目标补丁（300/305/314/317/402/650/654/655/656/657/660/700），151 个 hunk 的 old/new 行数一致，无结构错误。仅行数验证，不是全量 kernel patch apply 或 Kconfig/Makefile 编译验证；其余未变化补丁不在本轮计数内。
- DRV-149（P1，CODE_CHANGED）：WDT 延迟乘法使用 u64，在现有字段容量内限幅，拒绝超出 u32 的 clock rate，保留原有编码；提交 1eb0475，parent 990bfb3。待实机核对延迟编码及 DT 参数。
- DRV-150（P1，CODE_CHANGED）：校验 WDT 主资源/复位资源/可选资源长度与对齐，传播 reset routing regmap 错误，在停止运行计数器之前检查 routing，set_timeout 失败恢复旧软件 timeout，probe 检查 start 返回；提交 7173316，parent 1eb0475。保持寄存器配置值，routing 顺序调整需实机验证。两项可逆序 revert。
- R10 静态回归主体收束；尚有 FE restore/retry 与 WFO DMA idle P0、Crypto SRST DMA/PE 契约、PON TX、I2C STOP/BUSY、SerDes shared-lane/错误传播、WDT 硬件语义等阻塞，未关闭。全量 kernel prepare、Kconfig/Makefile 实际验证及编译未执行。R11 八板 DTS/profile 检查为下一阶段，下一编号 DRV-151。未编译、未刷机、不合并 master。

### 2026-12-09 R11 第一至五批：八板配置与 FIT 升级保护

- 八个 profile/DTS 均存在，SUPPORTED_DEVICES 与 DTS 首个 compatible、platform.sh/02_network 白名单匹配。PON/PE 八板、Wi-Fi 六板、FXS 五板按原配置保留。
- DRV-151（P2，CODE_CHANGED）：config-6.18 修正 REALTEK_TAURUS_PER_IRQ 为 REALTEK_TAURUS_PERI_IRQ，与 Kconfig 一致；提交 6d33224。
- 七份有效板级分区布局（PT1500 两板共享 DTSI）一致，boot/env/env2/static_conf 保留只读，ubi_device 起点 0x340000，长度 0xf5c0000，已定义分区未见重叠；所有板 rootdisk 指向 UBI fit，factory 为同分区独立卷。校准区偏移保持原样，未核对实际芯片容量和 factory 内容。
- DRV-152（P0，CODE_CHANGED）：通用 nand_attach_ubi 在 attach 失败后原会尝试 ubiformat，可能丢失同一 UBI 中 factory。增加默认关闭的 CI_UBI_NO_FORMAT=1 opt-in（54487aa）；RTL9617C platform_do_upgrade 重新执行 FIT 检查、清理可选卷覆盖变量、验证 CI_METHOD=ubi/CI_UBIPART=ubi_device/CI_KERNPART=fit，启用 no-format 并固定 CI_ROOTPART=rootfs（2fb52b1）。保持正常 FIT 更新逻辑；两个提交应成对保留，回退逆序。此保护只针对该 sysupgrade 路径，不是所有写入途径的保证；fit_release_dev 超时返回处理及 UBI 更新失败恢复尚未验证。未执行实际升级或 shell 测试。
- 下一编号 DRV-153；下一阶段完成 NVMEM 引用、PON 板级差异与候选冻结检查。未编译、未刷机、不合并 master、不写 factory/OTP/EEPROM。

### R11 第六批：FIT 释放失败保护（续）

- DRV-153（P1，CODE_CHANGED）：fit_release_dev 检查 ioctl 返回和 dev/sysfs 节点，十次等待后仍存在则返回失败；DRv-152 的 CI_UBI_NO_FORMAT=1 模式下 fit_do_upgrade 任一释放失败即停止，其他平台继续保持原调用方行为。提交 25b70b3，parent bbd87e8；可独立 revert。实际回读确认代码。
- 本地 sh 模拟：手工提取修复后的两个函数并将设备路径替换为临时文件、fitblk/nand_do_upgrade/sleep 替换为桩；7/7 PASS（不存在、成功、ioctl失败、失败但节点已消失、超时、仅sysfs残留、旧平台非严格模式）。此为控制流模拟，未测试实际 ioctl、完整 DRV-152 attach 路径、BusyBox 或实机 UBI。没有执行真实 NAND 操作。
- 下一编号 DRV-154；NVMEM 引用和 PON 板级差异待核对。未编译、未刷机、不合并 master、不写 factory/OTP/EEPROM。

### R11 第七批：板级引用检查与升级目标固定

- 8/8 profile 的 nvmem-cells 引用标签存在（源码扫描，含公共 DTSI，非 dtc/实际读取验证）；USB2 portmask=3、USB3 phymask=1 无板级覆盖；PON TX disable 均 GPIO bank0 15 高有效，burst-polarity/los-invert 均为 0，TYFZA1 2.5G 两版 UNI 为 4,2,1,0，其余六板为 3,2,1,0。保持 FPGA/ASIC 和校准差异，不据此宣称 PON TX 修复。
- 本轮实际执行本地 sh 转录函数模拟：DRV-153 8/8（含 fitrw 失败），DRV-152 nand_attach_ubi 5/5（已挂载、挂载成功、严格模式失败、分区不存在、非严格原行为）。测试为临时文件/桩，无真实设备写入。首轮 FIT 测试框架条件运算符优先级错误，修正框架后通过；上轮 7/7 记录缺少可核实执行证据，以本轮 8/8 为准。未覆盖完整 platform/BusyBox/实机。
- DRV-154（P1，CODE_CHANGED）：platform_do_upgrade 清除 CI_KERNPART/CI_UBIPART 残留值，验证 rootdisk 解析后直接调用 fit_release_dev 两次及 nand_do_upgrade，避免 fit_do_upgrade 二次解析覆盖已验证目标。提交 7841a1c，parent 299bd45。依赖 DRV-152/153；待整合 shell 验证，不执行真实 NAND。
- R11 板级静态主体收束，下一编号 DRV-155。仍需最终 diff/候选冻结检查、全量 kernel prepare、实际 DTB 编译/升级保护验证；此前 FE/WFO P0 与硬件语义阻塞保留。未编译、未刷机、不合并 master、不写 factory/OTP/EEPROM。

### 2026-12-10 R11 最终收束与 R12 编译候选冻结

- STATUS: R11_STATIC_COMPLETE_WITH_BLOCKERS；BUILD_NOT_RUN；RUNTIME_NOT_RUN；FLASH_NOT_APPROVED。固定代码/测试候选 df9ffa05163dcdac8e8b3de856e91cd1d0ebe908，回退参考基线 e10572345a99b790f647e164078768130bc0b64e。最终文档提交不改变候选代码，不新建分支、不合并 master。
- 本轮在容器真实执行测试，新增 scripts/rtl9617c-upgrade-guard-test.sh（df9ffa0，blob 32f1d7356770092b17edbc89e78761a19b0d8c24 与本地实际运行文件一致）。platform.sh 与 fit.sh 转录的本地 Git blob hash 分别为 3eb5f3c8d4f78958e8ce81fa98eeba99ddf8262b、1a6b88b39c77d7111cd84eeb9a1a9e135bf10bef，与固定源一致；nand_attach_ubi 使用回读片段，未核验整个 nand.sh blob 的本地副本。dash 与 BusyBox ash 各 30/30：8 个正常 profile、10 个拒绝分支（不支持机型、错误镜像、6 个无效/缺失目标、2 个释放失败），7 个 FIT release 底层、5 个 NAND attach 控制流。首次测试框架 set -e 未正确捕获预期失败，改用 if 后全部通过。仅模拟测试、非真实 UBI/ioctl/FIT 签名验证；以本轮实际执行证据为准，不将此前未能独立核实的 7/7 或 13/13 作为额外覆盖。运行：从仓库根目录 sh scripts/rtl9617c-upgrade-guard-test.sh；busybox ash scripts/rtl9617c-upgrade-guard-test.sh。
- 对 master 和固定基线比较：候选 ahead=76、behind=0、73 个差异文件；DTS/image/Makefile、workflow、factory/OTP 路径无差异；八板 Profile 保留。R11 四项修复 DRV-151–154，未新增驱动修补。DRV-152 两部分与 DRV-153/154 必须共同保留，回退按逆依赖顺序。R10 的 12 个变更补丁 151 hunk 行数检查通过，不等同完整 prepare。
- R12 编译门槛：固定候选 SHA、核对工具链和 feeds、实际 make target/linux/prepare V=s（全量补丁应用），核对 Kconfig/Makefile 及八板 DTB，再统一构建八款设备；记录每项产物、日志、SHA256、失败原因。未启动 Actions/编译。本阶段不授权刷机；构建成功不等于运行安全。
- R13 阻塞保留：FE restore/retry、WFO DMA idle 两项 P0 未关闭，Crypto DMA/PE SRST 契约、TYFZA1 TX、I2C STOP/BUSY、SerDes/WDT 硬件语义、FIT 实际设备释放与 UBI 更新失败恢复需实机或可靠文档验证。禁止把静态候选当作可发布/可刷机版本；不修改原厂数据。下一修复编号 DRV-155，仅针对后续实际验证发现的缺陷，不主动扩大静态审查范围。

### 2026-12-12 R11.5 上游同步（第一批）

- 独立分支 dev/rtl9617c-upstream-sync 从 4ff0c5d7d6881644adc83e7fb94fe56ae8f54239 创建，保留 dev/rtl9617c-bugfix 与 master。固定上游源码 9bde4eed6f7b80ae22a64d5cbf2d3d7f7bddf137，packages 1633aeb8b1a305bf4522eaf9f61f14612ec92061（当前 feed 仍固定 aafa70b）。共同祖先 98420cf5b4b3838f17863eee78af34f3610830a5；初始源码比较上游 29、本地 92 个独有提交，上游 68 个差异文件。
- 已落地：d840ce8（上游 6f37f23，670-export-wfo-kernel-symbols.patch）；afb2500（适配上游 1d8a11b 的 C45 PHY ID fallback，提前判断 realtek,hisgmii，u32 拼接）；a17fb71（上游 0d77cc3/9bde4ee 的 dnsmasq/odhcpd 更新，原子提交 22 个文件，含 9 个补丁重命名，保留所有相关补丁顺序；不包含 TYFCA1 README 行）。未编译或验证硬件功能。
- 对冻结分支基线比较：本次三个代码提交、24 个差异文件（日志前）。未合并上游 Git 历史；当前为选择性导入。NI/WFO、rtw89、CPLL/PE、SerDes、TYFCA1、新 NAND、Packages 尚未导入。共同改动的 ni.h、ni_dma.c、ni_wifi.c、platform.sh、image/Makefile 需逐项三方协调，保留 R10/R11 修复，禁止盲目覆盖。DFS CAC offload 需雷达检测能力及合规确认，暂缓。
- 容器 github.com DNS 不通，不能执行完整 git clone/merge、kernel prepare 或构建。使用 GitHub Git 对象原子提交网络服务组，先核对未引用提交差异再带 expected_sha 更新分支；未主动触发编译。下一阶段以 WFO/NI、rtw89 与 feed ABI 配套为目标，完成后重新冻结候选。此前未关闭的 P0/RUNTIME/FLASH 阻塞仍有效。

### 2026-12-12 R11.5 第二批：NI/WFO + rtw89 + Feed ABI 配套集成

- 658d294：8 文件原子提交。以共同祖先 98420cf 三方逐行 LCS 对比 ni.h、ni_dma.c、ni_wifi.c，分别本地 3/5/5 与上游 6/28/1 编辑区块，无重叠；重构前分别验证 diff 可还原两边原文，合并后回读确认 QoS 实例状态、Wi-Fi ID quarantine、DMA 启动回滚、TX prefix/长度及 skb_copy_bits 错误处理保留。ni_main/ni_port/ni_te_flow 与两 ABI header 采用上游 9bde4ee blob。只是文本合并与关键保护抽查，非行为等价证明。
- 89fa8b2：17 文件原子提交，完整 rtw89 相关改动（两份 AP 固件、package Makefile、12 个无线补丁及 kernel-build.mk），与上游 1d8a11b 的 Git blob 一致；1d8a11b 至 9bde4ee 之间仅 3 提交，明确不导入 9c632f7 的 DFS CAC 快速完成逻辑（缺雷达检测能力/合规验证），故 104/132 使用 pre-DFS 内容。12 个目标无线补丁共 338 hunk 行数校验无误，非实际 apply。校准区域未写入。
- 6733b4b：RTL9617C feed 从 aafa70b 固定到 1633aeb8b1a305bf4522eaf9f61f14612ec92061。核对上游 WFO gitlink d2a53a7f80c40506940fe9a0bb67633745b33e09 (release 11)，支持 ABI 0x00010000/0x00010001；本地 header 为 0x00010001，rtw89 PS/EOSP callbacks 与 WIFI_HAS_DMA_RESET 定义存在。Feed 包含 IPTV V2、PE M2U 等更新，不等于已启用新应用，也未验证全部子模块。后续需清理旧内核头文件缓存、完整 prepare/build。
- NI DMA restart 新 pre/post callback 已接入，但 radio_detach 仍调用 void rtl_ni_dma_wifi_vp_stop 后释放 coherent memory，不能关闭既有 WFO DMA idle P0；FE restore/retry P0 同样未解决。保留硬件验证门槛。
- 相对第一批 HEAD dc19e15：3 个代码提交、26 个文件；相对 R11 冻结日志 4ff0c5d：本次日志前 ahead=7，behind=0，差异文件=51。NI/WFO/rtw89/feed 导入阶段收束，尚未全量源码历史合并。下一批 CPLL/PE、SerDes、板级 DTS、TYFCA1 与升级保护冲突、Xincun NAND；最终重新冻结候选。未主动触发 CI、未编译、未刷机、未合并 master 或原 bugfix 分支。

### 2026-12-12 R11.5 第三批：时钟、SerDes、NAND、九板集成及候选冻结

- 1cb652b：从 9bde4ee 原样导入 clk-taurus.c、gpio-taurus.c、phy-taurus-serdes.c、公共 DTSI、403 Xincun NAND 补丁（共 5 文件，无本地路径重叠）。公共 DTSI 补齐 NI dma-axi 资源，增加 700/800/1050 MHz OPP。NAND 补丁 4 个 hunk 行数校验通过，未实际 apply。时钟/PE 隔离及 OPP、SerDes 新配置尚未经本地硬件验证，不能标记运行通过。
- cd14832：15 文件原子提交，导入 TYFCA1、新旧板级更新、LED/无线/网络脚本、PT1570-H10-CU FXS 及两 FPGA 版 TYFZA1 的 squashfs-tools-unsquashfs 依赖。保留本地 FXS LuCI 和翻译包；TYFZA1 四版不引入上游 GPIO bank2 pin2/3 LED key（原有 PER_SPI/FXS 复用顾虑），其余上游板级变更含温度校准采用上游值，待验证。TYFCA1 仍保留独立 TX disable bank4 pin11、单线 SPI NAND、625/900 MHz OPP 及删除 1100/1150/1200 MHz 的板级限制；不推及 TYFZA1。新增 TYFCA1 的 env/env2/static_conf read-only，沿用 DRV-152/153/154 升级保护。其 DTS/02_network 只映射 lan1/lan2，README 按源码映射说明，实际硬件口数待核实；修复测试脚本增加第九款设备，31 场景完整脚本尚未在本轮执行。板级脚本使用可执行模式。原八板配置不删除。
- DRV-155（P1）66ba73e：整合 upstream HiSGMII revision-aware 配置，C45 cached ID fallback 抽成 match/config_init 共用 helper；提前检查 OF property、u32 拼接、ID 不匹配则拒绝 config_init，避免 fallback match 成功但使用 0xffffffff 判断芯片 revision。保留上游寄存器序列，未做额外猜测写入，待真实 PHY revision/链路验证。
- 九板源码复核：9 个 profile/DTS/compatible、两处精确升级白名单、network 映射、NVMEM 引用标签、boot/env/env2/static_conf 只读、fit/factory 共同 UBI 均存在。首次扫描使用子串计数造成两个 TYFZA1 非 ASIC 名称被 ASIC 名称重复计数；改用逐行精确匹配复核均为 2。测试列表末尾分号需按 shell 分隔符识别，TYFCA1 用实际运行确认。此为源码扫描，不等于 dtc 编译/硬件校准。
- 本轮实际执行本地 platform.sh 模拟，转录文件 git hash-object=5aa0dacd087ef0e76f36484d950507cb4edd5127 与仓库一致；dash 与 BusyBox ash 各 19/19（九板正常入口，十个异常目标/镜像/释放失败）。使用 shell stub，无真实 NAND/设备节点；未运行本轮完整 31 场景脚本、底层 FIT ioctl 或真实 sysupgrade。
- 固定集成代码候选 66ba73e6795629b803e884c8d099558cfdaa1c49。相对旧 R11 冻结日志 4ff0c5d：11 个提交、71 差异文件、behind=0；固定 upstream 9bde4ee 相对共同祖先的 68 个路径均已在本次集成差异中覆盖，额外 3 路径为 Feed pin、测试、日志。路径覆盖不代表所有上游内容/历史已合并；DFS CAC shortcut 明确排除，NI 本地保护及板级差异保留。Feed 固定 1633aeb，WFO ABI 0x00010001。原 dev/rtl9617c-bugfix 与 master 未合并。
- STATUS: R11.5_INTEGRATION_COMPLETE_STATIC_ONLY; BUILD_NOT_RUN; RUNTIME_NOT_RUN; FLASH_NOT_APPROVED。下一阶段 R12 先核对九板构建矩阵（尚未改动 CI workflow）、feeds 子模块/host tools，完整 kernel prepare、DTB、mac80211 prepare，再统一构建；CI 可能因 push 规则自动触发，未主动 dispatch 且本轮未核实 CI 状态。FE restore/retry 和 WFO DMA idle 两个 P0 仍开放，TYFZA1 TX 等硬件风险不关闭。下一修复编号 DRV-156。未实际编译、未刷机、未写 factory/OTP/EEPROM。

### 2026-12-12 R12 第一批：九板 CI 构建准备及完整升级模拟回归

- c9bc6b8：原子提交 workflow 与 full.config 两个文件。九个默认 profile 与 image/Makefile TARGET_DEVICES 完全一致（回读确认 9/9），支持手动逗号列表子集，defconfig 后精确比对请求/实际 profile 集合。修正 dnsmasq_full_dhcpv6 显式 y 为 unset，保留 odhcpd-ipv6only=y，避免覆盖已同步的 IPv6 默认配置。核验七个 src-git feed SHA 及 RTL9617C recursive submodule 状态；实际 feed 拉取未运行。
- 新增 prepare_only 手动入口：安装 host tools/toolchain 后分别执行 target/linux/prepare、package/kernel/mac80211/prepare，pipefail、tee 保存日志，跳过完整固件构建及 release；开发分支禁止 release。默认 full 构建仍保持原编译、产物上传路径；push 自动触发范围仍仅 master，不主动改变触发策略。加入 dash/BusyBox ash 升级保护回归步骤。尚未在实际 Actions runner 验证 YAML、Ubuntu 包依赖、defconfig 和 prepare 目标。
- 本轮实际执行九板完整 mock 回归脚本，dash 31/31，BusyBox ash 31/31（19 platform + 7 FIT + 5 NAND）。本地逐字转录脚本/平台/FIT 三文件 git hash-object 分别 fda930b0a29ea3538f7ac6d6d078299ddf84985d、5aa0dacd087ef0e76f36484d950507cb4edd5127、1a6b88b39c77d7111cd84eeb9a1a9e135bf10bef，与 GitHub blob 一致；nand_attach_ubi 采用回读函数片段，非整文件 hash。模拟未调用真实 NAND 或 FIT ioctl。
- 实际检查当前容器：无完整仓库/内核源码，getent hosts github.com cdn.kernel.org 无结果，dtc 不在 PATH；GitHub 接口没有 workflow_dispatch 新建运行操作。查询 c9bc6b8 与 e0ae861 的 push/workflow_dispatch 运行均为空。R12_PREPARED_CI_CONFIG，PATCH_APPLY_BLOCKED，BUILD_NOT_RUN；需具备权限的 gh CLI 或 Actions 启动固定集成分支的 prepare_only 任务（gh workflow run build-rtl9617c.yml --ref dev/rtl9617c-upstream-sync -f prepare_only=true）。等待实际日志才能继续标记 PATCH_APPLY_PASS/DTB/BUILD_PASS；不制造测试结果。当前代码+CI 候选 c9bc6b8277798a3ffb8a944e5ee9382954489661，原 bugfix/master 未变；未刷机、未发布，FE/WFO P0 仍开放。

### 2026-12-12 R11.6 补丁精简阶段（重新冻结 R12 候选）

- 实际 GitHub 目录清单（固定 2bf1261）：target patches-6.18 16 个；mac80211/patches/rtl 20 个，其中 rtw89 17 个、rtw88 3 个。仅整理目标专用队列，不动 generic/dnsmasq 安全补丁、Netfilter 顺序、Factory/WFO、射频表和调节发射功率的独立补丁。
- 44c2a95：402+403 合并到 402-spinand-device-support.patch，删除 403。取 gregkh/linux v6.18.64 的 spi/Makefile、core.c、xtx.c、spinand.h 原文件，按相关 generic backport/pending/hack 顺序检查 8 份 NAND 补丁，对这四文件实际重放 8 个相关 hunk（434:2、436 HeYangTek:3、487:3；其余 0）；401 不触及这四文件。原 402/403 的 5+4 个 hunk 均精确唯一上下文匹配，重新生成 8 个 hunk 并重放，6 个最终文件逐行完全相同（新增 gsto.c、xincun.c 也一致）。保留作者/sign-off，不改 NAND ID、ECC/OOB 参数。仅针对选定文件与相关补丁的 in-memory exact-context replay，不等于完整 kernel prepare。
- 5fb3ada：无线 104+106、111+112、121+122 分别原子重组。torvalds/linux v7.2 参考文件 mac.c、reg.h、core.h 分别重放前置相关 RTL 补丁（103；104；101/104/105），验证原组合与新组合的精确唯一上下文匹配及最终文本等价；共享文件旧/新 hunk 数分别 31/31、7/7、3/3，25 个非重叠 diff 区块逐字一致。104/106 跨过 105 时确认 106 与 105 修改文件集合无交集；110/120 大型 RF table 文件保留且不触及对应共享文件。三个组合旧/新总 hunk 244/244。保留原补丁说明、作者和签名。未调整校准、发射功率、WFO ABI 等功能，未合并 130/131（不同职责）。实际 backports-7.2.tar.zst 下载失败，未验证发布压缩包及非 RTL backports 补丁的完整应用；参考文件重放不能替代 package/kernel/mac80211/prepare。
- 回读目录确认内核 16→15、rtw89 17→14、RTL 无线总目录 20→17；两目录合计 36→32（-11.1%），内核从原始 33→15（-54.5%）。相对上一个候选 2bf1261 两个代码提交 8 个变更路径，4 个补丁删除、4 个改写，未增添其他补丁。本轮精简收束；新代码/CI 候选 5fb3ada966b458ec2c5b722266e5a7ebf676c914，回退参考 2bf1261822de7ae93979b8ffc86c88439863019f。可先 revert 5fb3ada、再 revert 44c2a95，保持原修复分支/master 不动。
- STATUS: R11.6_CONSOLIDATION_PARTIAL_SOURCE_EQUIVALENCE_PASS; PATCH_APPLY_BLOCKED; BUILD_NOT_RUN; FLASH_NOT_APPROVED。下一步按现有 prepare_only CI 验证全量内核、backports 补丁，再统一构建九板。FE/WFO P0 与硬件验证阻塞不变。未刷机、未写原厂数据、未合并 master、未主动启动 CI。

### R12 第二批：精简候选构建依赖及双镜像验收

- 固定 f4c370f（精简代码 5fb3ada）。通过 GitHub 逐个获取 feeds.conf.default 的 7 个固定 commit，7/7 SHA 存在且一致；读取 RTL9617C feed 1633aeb 完整 tree（not truncated）及 .gitmodules，10 个直接 gitlink 对应仓库 commit 10/10 可读。仅验证提交存在，不代表实际 feeds update/install 或递归依赖已成功。检查 WFO、PE、FXS tools/LuCI 与固定 packages feed 的 squashfs-tools-unsquashfs（安装 sqfscat）定义存在。
- 04f0f46：CI 产物检查由只检查 sysupgrade 存在，改为每个已选 profile 恰好一个非空 squashfs-sysupgrade.itb 与 initramfs-recovery.itb。命名根据 include/image.mk 和 RTL9617C image/Makefile，防止误用 ASIC/非 ASIC 文件及缺失回退镜像仍报告构建成功。容器 Bash 临时文件模拟该新增检查 9/9：九板完整、单板完整、两种缺失、两种空文件、两种重复、ASIC 不可代替非 ASIC；不是实际镜像格式/完整性或构建测试。
- 当前容器实际检查：无完整仓库、只有 Linux 6.12 headers，github.com/cdn.kernel.org getent hosts 无结果，gh/dtc/actionlint 不存在；GitHub Actions workflow active（ID 435956965），查询集成分支 runs total_count=0，未启动新任务。接口无 workflow_dispatch 写操作。R12 仍 BLOCKED 于实际源码下载/构建 runner；不再主动扩展静态审查。代码/CI 候选 04f0f46a821a0c9ae6c37446546fe23b58314962，下一步从集成分支手动启动 prepare_only，再依据真实日志处理错误。未刷机、未发布、未合并 master；FE/WFO P0 风险仍开放。
