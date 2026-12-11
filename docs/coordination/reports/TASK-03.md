# TASK-03 平台驱动与 Crypto DMA 审查报告

## 身份与基线

- TASK 编号：TASK-03
- 专项：RTL9617C 平台驱动审查，优先 Crypto DMA
- Worktree：`C:\Users\Administrator\.codex\worktrees\rtl9617c-platform-review`
- 分支：`codex/rtl9617c-platform-review`
- 起始 commit：`4ff0c5d`（本会话建立 worktree 时的远程 `dev/rtl9617c-bugfix` HEAD）
- 当前 HEAD：`f772f31`（含协作报告提交）

## 已完成工作

1. 获取远程 `dev/rtl9617c-bugfix` 最新代码并建立独立 worktree。
2. 阅读 `BUGFIX_LOG.md` 与近期 DRV-001 至 DRV-154 记录，确认 Crypto DMA 停机契约、PE/SRST 所有权仍为开放阻塞项。
3. 审查 `rtk-taurus-crypto.c` 的 AEAD 输入长度路径。
4. 发现 `cryptlen < authsize` 和 RFC4106 `assoclen < 8` 时的无符号下溢风险。
5. 在 `rtk_process_aead()` 的 scatterlist/DMA 访问前加入 `-EINVAL` 校验。
6. 提交 `64cb52b`，提交信息为 `crypto: reject invalid AEAD request lengths (DRV-155)`。

## 修复依据

解密请求的 `cryptlen` 包含认证标签，短于标签时不能计算明文长度。RFC4106 的关联数据必须至少包含八字节显式 IV。原代码在校验前做无符号减法，可能把非法请求扩大为超大 DMA/scatterlist 范围。

## 验证

- `git diff --check` 对代码修改无问题。
- 已检查 guard 位于长度计算、`scatterwalk_map_and_copy()` 和 DMA 路径之前。
- `cppcheck`、`spatch`、`clang`、`shellcheck` 均不可用。
- 未执行完整 kernel 编译、Crypto KAT、实机 DMA、错误恢复或刷机。

## 剩余问题与跨模块依赖

- Crypto DMA 超时后的 SRST、PE 所有权、硬件 DMA 静止契约仍 OPEN。
- Crypto descriptor、DMA mapping、异步队列和 key buffer 生命周期需继续核对。
- FE restore/retry、WFO DMA idle、I2C STOP/BUSY、SerDes/WDT 硬件语义等历史阻塞项不在本次修复中关闭。
- 已修改文件仅 `target/linux/rtl9617c/files-6.18/drivers/crypto/realtek/rtk-taurus-crypto.c`。协作报告和公共规则新增于 `docs/coordination/`，未发现与其他专项的文件冲突。

## 协作备注

本报告不替代全局 BUGFIX_LOG。之前提交已写入全局日志，按当前协作规则交由总集成会话汇总。

