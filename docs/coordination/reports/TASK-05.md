# TASK-05 — Board/DTS/Image 审查报告

## 身份与基线
- 分支：`r12/task-05-board`
- Worktree：`C:\Users\Administrator\.codex\worktrees\r12-task-05-board`
- 固定起始 commit：`4ff0c5d7d6881644adc83e7fb94fe56ae8f54239`
- 当前 HEAD：`4ff0c5d`（本报告提交前）
- 范围：TASK-MATRIX 中的 `target/linux/rtl9617c/*.dts*`、`image/**`、`config-6.18`

## 规则文件核对
固定基线中不存在 `AGENTS.md`、`docs/coordination/START-HERE.md`、`REPORT-TEMPLATE.md` 和 `TASK-MATRIX.md`。这些文件在更新后的开发工作树中可读取，TASK-05 写集确认是设备树、镜像和配置。缺失项已记录，未伪造其内容。

## 审查范围与结果
- 检查四个 TYFZA1 DTS：2.5G、4GE、2.5G ASIC、4GE ASIC，以及 `rtk-taurus.dtsi` 公共节点。
- 检查 PON 的 BOSA I²C 节点、`tx-disable-gpios`、`realtek,burst-polarity`、`realtek,los-invert`、工厂 NVMEM cell 映射、SerDes/NI/PCIe 状态和 UBI 分区。
- 检查 `image/Makefile` 的四个 TYFZA1 profile、SUPPORTED_DEVICES、DTS 映射和公共 FIT/sysupgrade 生成链。
- 四个 profile 均显式启用 PON、BOSA 校准和只读 boot/env/env2/static_conf 分区，普通升级目标指向 `ubi_device` 的 `fit` volume。
- 未发现可由原厂资料或当前源码单独证明的 GPIO 极性、PON 寄存器、分区偏移、NAND 参数或镜像映射错误。没有进行猜测性修改。

## 证据与限制
- DTS 静态检查只证明描述的一致性，不能证明板上 TX_DISABLE/TX_FAULT/LOS 实际极性，也不能证明原厂 pinmux、BOSA 上电时序或 O4→O5 注册成功。
- 未编译 DTS/镜像，未执行 dtc、kernel build、FIT 生成或刷机。
- 未操作真实 MTD/UBI、factory、EEPROM、OTP、校准区或寄存器。

## 未解决问题与依赖
1. 需要 TASK-02 提供 PON 驱动对 `tx-disable-gpios`、burst/LOS 属性的消费语义和实机事件日志。
2. 需要原厂 DTS/FIT 或同板 GPIO 实测确认 `gpio_bank0 15` 的 TX_DISABLE 极性。
3. 需要 TASK-06 对九款设备分区和升级保护矩阵作最终交叉核对。
4. ASIC 与 FPGA TYFZA1 的 `cane-fpga`/MDIO 资源差异必须由板级实测确认，不能仅凭节点名称判断。

## 临时编号、回滚与冲突
- 本次临时审查编号：`TASK-05-001`。
- 本次无代码修复，回滚点为起始 commit `4ff0c5d`。
- 未发现 TASK-05 写集内的并发冲突。报告位于协作报告目录，属于交付所需文档。

## 八个 profile 路径清单（TASK-05-002）

| profile | DTS 路径 | image 定义 |
|---|---|---|
| youhua_pt1500_h10_2p5g | `target/linux/rtl9617c/dts/rtl9617c-pt1500-h10-2p5g.dts` | `target/linux/rtl9617c/image/Makefile` |
| youhua_pt1500_h01_2p5g | `target/linux/rtl9617c/dts/rtl9617c-pt1500-h01-2p5g.dts` | `target/linux/rtl9617c/image/Makefile` |
| youhua_pt1570_h10_cu_2p5g | `target/linux/rtl9617c/dts/rtl9617c-pt1570-h10-cu.dts` | `target/linux/rtl9617c/image/Makefile` |
| tianyi_tyfza1_2p5g | `target/linux/rtl9617c/dts/rtl9617c-tianyi-tyfza1-2p5g.dts` | `target/linux/rtl9617c/image/Makefile` |
| tianyi_tyfza1_4ge | `target/linux/rtl9617c/dts/rtl9617c-tianyi-tyfza1-4ge.dts` | `target/linux/rtl9617c/image/Makefile` |
| tianyi_tyfza1_2p5g_asic | `target/linux/rtl9617c/dts/rtl9617c-tianyi-tyfza1-2p5g-asic.dts` | `target/linux/rtl9617c/image/Makefile` |
| tianyi_tyfza1_4ge_asic | `target/linux/rtl9617c/dts/rtl9617c-tianyi-tyfza1-4ge-asic.dts` | `target/linux/rtl9617c/image/Makefile` |
| youhua_pt1570_r10_4ge | `target/linux/rtl9617c/dts/rtl9617c-pt1570-r10-4ge.dts` | `target/linux/rtl9617c/image/Makefile` |

公共依赖路径为 `target/linux/rtl9617c/dts/rtk-taurus.dtsi`、`target/linux/rtl9617c/config-6.18` 和 `target/linux/rtl9617c/image/Makefile`。

## 缺失项

- 固定基线中缺少 `AGENTS.md`、`docs/coordination/START-HERE.md` 和 `docs/coordination/REPORT-TEMPLATE.md`，因此无法在该基线复核这些文件的具体规则内容。
- 没有原厂 DTS/FIT 对照、板上 GPIO 实测、BOSA 上电时序或八个 profile 的编译产物，不能宣称 profile build 或 runtime 通过。
- 未发现缺失的八个 DTS 或 image profile 定义。上述路径均按静态目录和 Makefile 清单核对。

## TASK-02 依赖

TASK-02 需要确认 PON 驱动消费以下 DTS 属性的实际语义和初始化顺序：`realtek,optical-front-end`、`tx-disable-gpios`、`realtek,burst-polarity`、`realtek,los-invert`、PON NVMEM cell 名称及 `status = "okay"`。TASK-05 不改变这些属性，等待 TASK-02 提供 O1→O5、TX fault、LOS、BOSA I²C 和 OMCI readiness 实机证据。
