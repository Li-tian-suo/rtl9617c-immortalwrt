# TASK-07
- Baseline: `4ff0c5d7d6881644adc83e7fb94fe56ae8f54239`
- Branch / HEAD: `r12/task-07-drivers` / `0b7692e`
- Worktree: `C:/Users/Administrator/.codex/worktrees/task-07/rtl9617c-immortalwrt`
- Status: BLOCKED

## Files and functions checked

真实路径与任务矩阵旧路径不同，已审查：
- `drivers/crypto/realtek/rtk-taurus-crypto.c`：PE 所有权、队列停止、DMA 映射、AEAD/CBC 长度边界、probe/remove、KAT。
- `drivers/char/hw_random/taurus-trng.c`：ready/result 锁、reset、power-down、hwrng/sysfs 注册和错误清理。
- `drivers/watchdog/taurus-wdt.c`：clock/timeout 算术、reset routing、PM、probe/remove。
- `drivers/i2c/busses/i2c-taurus.c`：消息格式、10-bit/NOSTART、IRQ 状态、GPIO recovery、STOP/BUSY、remove。
- `drivers/usb/phy/phy-taurus-usb2.c`、`phy-taurus-usb3.c`：资源边界、reset、power 引用和错误回滚。
- `drivers/phy/realtek/phy-taurus-serdes.c`：共享 lane 资源、MMIO 边界、锁和错误传播。

## Confirmed issues

- `TASK-07-001`：未确认新的确定性缺陷。AEAD RFC4106 `assoclen` 和解密 `cryptlen < authsize` 已在 `rtk_aead_crypt()` 入口校验，另一个专项分支中向 `rtk_process_aead()` 重复加入同样检查会造成重复实现，未采信。
- Crypto 的 PE/queue 生命周期、TRNG 读锁与 reset、WDT 资源检查、I2C 恢复失败传播、USB/SerDes 资源边界均已有基线修复或明确保守错误路径。硬件 DMA 静止、WDT 编码语义、I2C STOP/BUSY 电气行为仍缺实机证据。

## Actual fixes / commits

本专项未修改驱动源码，避免越权写入 TASK-01/02/03/04/05/06/08 所有路径，也避免重复已有修复。新增本报告作为有范围的静态审计结果。

## Test evidence

- `git fetch origin --prune`：完成。
- 固定基线 worktree 建立成功，工作树初始干净。
- 对 7 个目标驱动生成 SHA256，作为审计快照。
- 使用 `Select-String` 检查 AEAD 长度校验和相关生命周期符号。未执行正式编译、云编译、刷机或硬件写入。
- 未宣称 PATCH_APPLY_PASS、BUILD_PASS 或实机通过。

## BLOCKED items\n\nThe following items are explicitly blocked pending hardware evidence or a reliable runtime trace:\n\n- Crypto DMA idle and PE ownership after SRST.\n- I2C STOP/BUSY electrical semantics and clock-stretching behavior.\n- WDT timeout encoding and hardware reset semantics.\n- SerDes shared-lane ownership and recovery.\n\n## Unresolved issues

1. Crypto SRST 后 DMA 是否完全静止、PE 所有权是否在所有异常路径释放，需要硬件或可靠 trace。
2. TRNG 自检失败后的熵质量、WDT timeout 编码及 I2C STOP/BUSY 需要实机验证。
3. USB3 电源引用、SerDes shared-lane 错误恢复需要多板 DTS 和运行时验证。

## Cross-module change requests

无。任务矩阵要求的真实路径已确认，旧的 `rtl9617c/crypto/**`、`rtl9617c/.../trng*` 等路径在该基线不存在，已记录为路径映射问题。公共 headers、Kconfig、Makefile 未修改。

## Dependencies

依赖 TASK-08 的完整 6.18 patch apply、TASK-09 的静态 precheck 和 TASK-11 的统一集成验证。依赖硬件团队提供 DMA idle、WDT、I2C 和 SerDes 证据后才能关闭剩余风险。

## Regression risk

本提交仅新增审计报告，源码回归风险低。重复采信 AEAD 检查或改变寄存器/复位顺序会引入高风险，明确不做。

## Rollback commit

报告提交前的基线 `4ff0c5d`。回滚本专项报告提交即可，不涉及设备数据。AEAD 长度修复未重复采信，Crypto/TRNG/WDT/I2C/USB/SerDes 源码保持不变。

