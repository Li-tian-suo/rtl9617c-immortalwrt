# TASK-01 无线专项报告

## 任务身份
- TASK 编号：TASK-01
- 分支：`codex/wireless-audit`
- Worktree：`H:\Deepseek\CODEX\rtl9617c-immortalwrt\wireless-audit`
- 起始 commit：`4ff0c5d`（远程 `origin/dev/rtl9617c-bugfix`）
- 当前 HEAD：`e3da3ec`

## 已完成
- 同步远程开发基线并建立独立 worktree/专项分支。
- 静态审查 RTL9617C Wi-Fi/NI/FE glue、rtw89 适配补丁、板级配置及无线集成入口。
- 新增只读诊断脚本 `tools/rtl9617c-wifi-diagnose.sh`。
- 新增最小静态回归脚本 `tools/rtl9617c-wifi-regress.sh`。
- 已提交 `e3da3ec`。

## 发现与依据
- `ni/ni_wifi.c` 的 `rtl9617c_ni_wifi_radio_detach()` 忽略 VP stop 返回值，随后释放 uplink coherent DMA。
- 外部 WFO feed 的调用方和硬件 idle 契约不在本仓库，直接改变 void API 或释放顺序缺乏证据，列为 BLOCKED/跨模块接口修复建议。

## 验证
- PowerShell 等价静态检查通过。
- 未编译、未运行实机脚本、未刷机、未触发云编译。

## 临时编号
- TASK-01-001：新增无线诊断与最小静态回归脚本。
- 已有 `BUGFIX_LOG.md` 修改来自协作规范建立前，保留不回滚，后续由总集成会话汇总。

## 跨模块依赖与冲突
- 依赖 `rtl9617c-packages` 中 WFO 驱动、固件、LuCI/netifd 实现及原厂 VP idle/stop 契约。
- 当前未发现本任务工作区内冲突。其他专项分支尚未建立公共 coordination 文档。
origin/codex/rtl9617c-platform-review 与 origin/codex/rtl9617c-upstream-maintenance 报告已读取；未发现文件冲突。
