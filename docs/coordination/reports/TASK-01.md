# TASK-01 TYFZA1 PON 专项报告

- 分支：`codex/tyfza1-pon`
- Worktree：`C:\Users\Administrator\.codex\worktrees\tyfza1-pon\rtl9617c-immortalwrt`
- 起始基线：`4ff0c5d`
- 当前 HEAD：`33bb285`
- 远程基线：`origin/dev/rtl9617c-bugfix`

## 已完成

- 获取远程最新开发分支并建立独立 worktree/专项分支。
- 阅读 BUGFIX_LOG、历史提交及 RTL9617C PON、SerDes、BOSA、I2C、OMCI、TYFZA1 DTS/profile 代码。
- 静态确认当前仓库缺少原厂时序/启动日志，无法证明 TX_DISABLE、TX_FAULT、LOS 极性或激光寄存器参数可安全修改，因此保留相关硬件参数。
- 增加只读诊断采集工具 `tools/tyfza1-pon-collect.sh`，增加 `PON_TYFZA1_AUDIT.md`，记录 O1-O5 证据采集方法与剩余根因。
- 保留先前已完成的 `scripts/rtl9617c-pon/` 诊断脚本及 base-files 安装副本。曾追加 BUGFIX_LOG 的历史记录，后续不再直接修改全局日志。

## 验证

- `git diff --check` 通过新增文件检查。
- 未编译、未刷机、未触发云编译。
- 诊断工具为只读，不写 factory、校准区、EEPROM、寄存器或激光控制接口。

## 剩余问题

- 需要原厂从冷启动到 O5 的串口/dmesg、完整运行 DTB、光模块型号和 O1-O5/PLOAM 事件证据。
- 最可能根因依次为板级 GPIO/pinmux 极性与 TX_DISABLE、SerDes 时钟/reset 时序、注册凭据编码/优先级、O4 ranging/PLOAM/ONU-ID/Alloc-ID 交互、BOSA I2C 地址/页切换。
- 尚未发现可由源码和原厂资料共同证明的低风险代码修复。跨任务依赖为总集成会话提供实机证据后再决定是否修改硬件相关逻辑。

## 冲突记录

- 当前未发现与其他任务分支的文件冲突。公共协作规则文件尚未建立，继续按本报告执行。
