## R12.1 全量同步（取代下方旧快照）

完整基线 crysister/master 83001fb01da2de1172306b55aa42953a5bf532c1，回退点 955cfbe1de5f4cb64571aa2aa55c67f2c538b6e5。本地差异单独导出到 local-patches/rtl9617c。后续先同步完整上游，再按顺序重放、解决冲突、重新导出并核对树。

- Linux 6.18.64 使用 PATCH="patch -F0" sh scripts/patch-kernel.sh 依次应用 generic backport/pending/hack 和平台补丁。修复 670 idle_cpu 上下文拒绝及 661/662 行号。582+22 全通过，无 fuzz 或拒绝，通用层 208 处偏移，平台零偏移。
- ARM64 局部 make KCFLAGS=-Werror 覆盖补丁修改的 C 对象和 76 个平台对象，ld -r 后仍有 5 个 rtl822x 外部引用。WFO 97594447 对象编译通过，未做完整链接、modpost 或设备验证。
- TYFCA1 增加升级保护、环境分区只读及 Wi-Fi LED 地址声明。10 个 DTS 经 cpp 和 dtc 通过，公共 /soc/soc 仍有 20 条命名警告。预检支持 SUPPORTED_DEVICES +=。sh scripts/rtl9617c-ci-precheck.sh 通过，scripts/rtl9617c-upgrade-guard-test.sh 在 dash 和 BusyBox ash 各通过 32/32。

# RTL9617C R12.1 集成验证 · 2026-12-20

从 53711d18612c07579888533a1dd2594b8e7df0aa 到 0e5a1ca95edd8f8c64c23e15d9fe0b7eca7a3d23。发布仍受 FE/WFO 停机契约、完整构建和实机验证阻塞。首轮九份报告为历史快照，当前结论以本页为准。

## 上游与取舍

crysister/rtl9617c-immortalwrt 的 98420cf..83001fb0 共 68 个提交，平台目录 62 文件。两端内核均为 6.18.64。选择移植 de717aa6、54ae3720、83001fb0 和 f636d11f 中的 PON、FE 及 659，逐项对应 BUGFIX_LOG 的 DRV-156 至 162。保留本地 OTP 边界、NI 清理及 O5 恢复。上游同时引入 TYFCA1、PT1570 CT、NAND 几何和 NI 深队列。51b21e4e 后因上传冻结出现 038e173d 和 04c705ca 两次调整，ACE 收发策略、GPHY 初始化和新板先留待对应硬件验证。658、661、662 涉及 macvlan、邻居引用和并发，待独立整合。

配套 packages 从固定 aafa70bb 到 95d1d569 相差 57 提交。固定 WFO 2cc0ad4c 的 kmod/rtl9617c-wfo.o 通过 Kbuild。nm -u 未见 idle_cpu 和 skb_attempt_defer_free，暂缓 670。五个 NI 引用在 ni_wifi.c 导出，两个 backend 引用由 mac80211 的 132 补丁提供，完整模块 modpost 仍待验证。wfo_ni_release 清邮箱并 dma_wmb 后直接 detach，内存屏障无法证明设备已停止。

## 实测

- Linux tar.xz 的 SHA-256 为 020d45510c539972e6f14c5c71566878d3b7ef56fb082b3e09134f2ebaade562，与 target/linux/generic/kernel-6.18 相符。按 include/quilt.mk 先复制 generic/files 和 rtl9617c/files-6.18，依次运行脚本。首次 596 个补丁，300 的 PINCTRL_RTD1619B 上下文出现 fuzz 2，另有 14 处平台 offset。刷新 300/305/650/660/700，保留 DHC 依赖，再加入 659。最终干净重放 234+274+74+15 共 597 个，零 reject、零 fuzz、平台零 offset。通用层 208 个 hunk 带 offset，尚需随通用版本跟踪。
- Ubuntu WSL，AArch64 GCC 15.2.0。arm64 defconfig 读取时有 RFKILL=m 告警。合并 generic 和平台 config-6.18，启用桥接、流表、无线及 IPv6 等测试选项，olddefconfig 后核对 29 个平台显式启用项。76 个 overlay C 文件在 IP_MROUTE 和 IPV6_MROUTE 双关及双开下 KCFLAGS=-Werror 编译通过。补齐 NET_IPGRE_DEMUX、PPTP、PPP、PPPoE、L2TP、PPPOL2TP、IPv6 tunnel 和 6RD 后，平台补丁直接修改的 15 个 C 文件均编译通过。ld -r 合并平台和 Realtek PHY 主体及补丁表，无重复强定义，nm -u 未留 rtl、rtk、taurus 前缀引用。范围限局部目标。
- cpp 和内核 dtc 生成 8/8 DTB，公共 /soc/soc 每板两条 unit_address_vs_reg 和 simple_bus_reg 告警。该 syscon 和时钟控制器共基址，改名需评估路径及重复地址。
- sh scripts/rtl9617c-ci-precheck.sh 原先因 CRLF 在第 3 行退出。修复后主仓、Windows 绝对 gitdir 指针及含空格的 Linux 临时仓均通过。预检依赖 Python 3 和 PyYAML。多行开发分支触发、浮动 checkout、LOID 赋值、暂存尾空白、缺配置五例均返回失败。
- sh scripts/rtl9617c-upgrade-guard-test.sh 与 BusyBox 1.37 ash 各独立运行。218ac8a 九板 31×2，原八板 30×2。脚本差异仅 TYFCA1 成功例与汇总数。本轮八板新增 TYFCA1 拒绝例，31×2，保留原 8 个成功、10 个拒绝、7 个 FIT、5 个 UBI 用例。九板成功路径仅在九板分支成立。
- TASK-04 的 18a02c4、c72be08 提取 profile 工具，d75fe8c、131219ca、f018c8b 归档审查，d8386f6b、2b4f06d4、c8729d4 采纳计数思路，舍弃原始 FDB 和跨任务记录。TASK-06 的 64cb52b 在工作函数重复入口检查，f772f31e、388f8837 属平台报告，e03acf69 由干净 d977802 取代。Crypto DMA 映射使用映射段数遍历、原 nents 解除，未见本次需要更改的配对。

## 九项验证分工

|任务|源码可解决|编译可验证|模拟可验证|必须实机|
|---|---|---|---|---|
|01|删除重试与 restore 边界|NI、QM|故障注入、计数回绕|VP idle、PE 停机|
|02|PDC、OMCC 重试|PON/BOSA|超时和重入|TX fault、O4→O5、原厂对照|
|03|接口类型回退|WFO/rtw89 ABI|bind/unbind|peer 释放及队列静止|
|04|VLAN 顺序、计数基线|flowtable API|双标签和 QoS 回滚|表项释放及转发|
|05|profile 与兼容 ID|DTB|分区范围|GPIO 极性及光模块|
|06|升级目标限制|NAND、FIT 接口|31 项桩测试|真实 ioctl、掉电恢复|
|07|OTP 延迟探测、DMA 配对|Crypto、WDT、SerDes|错误路径与边界|SRST、熵质量、STOP/BUSY、时钟及 lane|
|08|补丁顺序和来源|严格应用及局部链接|补丁重复检查|板型兼容|
|09|换行及工作树路径|依赖、完整 modpost|五个预检失败用例|系统服务联调|

## 复核与回退

在仓库根目录，K 指向全新解压并校验的内核目录。补丁顺序可按下列命令复现。

```sh
set -eu
export LC_ALL=C ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu-
cp -a target/linux/generic/files/. target/linux/rtl9617c/files-6.18/. "$K/"
for p in generic/backport generic/pending generic/hack rtl9617c/patches; do
    PATCH="patch -F0" sh scripts/patch-kernel.sh "$K" target/linux/$p-6.18
done
```

在设备上用 sh 执行 scripts/rtl9617c-diag.sh，收集端重定向 stdout。建议冷启动和故障后各运行一次，对照 uptime、PLOAM、光状态、IRQ、VP 超时和各子系统错误计数。已用 dash 和 ash 做缺节点冒烟测试。依赖现有 debugfs，optical 通过驱动读取 BOSA 诊断，日志关键词只供定位。仍需专门时序证据判定 DMA 静止、电气行为和 O5。

回退参考 53711d1。按 git log --oneline 53711d1..HEAD 从新到旧逐项 git revert，保留历史。旧回退点 177c7fd 见 53711d1 的首轮报告。未执行正式构建、刷机或保护分区写入。
