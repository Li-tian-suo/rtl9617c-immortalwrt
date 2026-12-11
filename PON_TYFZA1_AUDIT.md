# TYFZA1 PON专项审查记录（2026-12-12）

基线：`origin/dev/rtl9617c-bugfix`，冻结提交 `4ff0c5d`，独立 worktree。

## 已核实

- R11.6 补丁 402/403 已在基线提交 `44c2a95` 整合。BUGFIX_LOG 记录九款设备/分区、FIT/UBI、sysupgrade 保护审查和 62/62 升级保护回归已完成。
- 现有 PON 驱动包含 SerDes ready 门控、reset/clock 依赖检查、PON debugfs 事件环、sysfs SerDes/工厂字段和 BOSA I2C 读取错误传播。未发现可由仓库资料单独证明的 GPIO 极性、TX_DISABLE、laser enable 或寄存器参数错误，因此未修改这些安全敏感项。
- 工厂序列号及可选字段通过 nvmem 读取，空值/缺失字段不能作为已验证的 SN、LOID 或 PLOAM password 来源。仓库没有可证明原厂优先级和编码的完整资料，保留 BLOCKED。
- O1→O5 的实际 OLT PLOAM、ranging、ONU-ID/Alloc-ID 和 OMCI readiness 依赖实机日志。静态源码不能证明历史 O4→O5 失败已解决。

## 只读实机验证

使用 `tools/tyfza1-pon-collect.sh /tmp/pon-log`。脚本只读取 dmesg、logread、PON sysfs/debugfs、GPIO debug、I2C 设备枚举和模块信息，写入临时目录，不访问 MTD/UBI，不重启服务，不写寄存器。

验收顺序：上电时间戳 → PON probe/clock/reset/SerDes ready → BOSA I2C/DDMI → TX fault/LOS/TX disable 电平 → O1/O2/O3/O4/O5 事件 → ranging/ONU-ID/Alloc-ID → OMCI ready → 连续 O5 稳定性。需同时采集原厂与第三方同板日志及 GPIO/光模块电平，才能确认根因。

## 剩余最可能根因

1. 板级 TX_DISABLE/TX_FAULT/LOS 极性或 pinmux 与原厂不一致。
2. BOSA 上电、复位、SerDes ready 与激光开启顺序或延迟不一致。
3. SN/LOID/PLOAM password 长度、编码或优先级不匹配，导致 O4 后鉴权/注册失败。
4. OLT 下发的 Alloc-ID、ranging 或 OMCI MIB 行为差异。

本记录不宣称 BUILD_PASS 或 RUNTIME_PASS。未编译、未刷机。
