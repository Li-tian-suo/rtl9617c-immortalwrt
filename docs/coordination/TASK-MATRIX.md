# Task matrix and ownership

All paths are relative to the repository root. `*` means recursive under the listed directory. A task may read the whole tree, but may modify only its write set. Shared ownership is explicit below.

| Task | Focus | Primary write set | Shared ownership / boundary |
|---|---|---|---|
| TASK-01 | FE/WFO/DMA dataplane | `target/linux/rtl9617c/files-6.18/rtl9617c/fe/**`, `target/linux/rtl9617c/files-6.18/drivers/net/ethernet/realtek/rtl9617c/ni/**`, FE/WFO patches | FE/NI headers here; shared netfilter patches owned TASK-04 |
| TASK-02 | PON TX, O4→O5 | `target/linux/rtl9617c/files-6.18/rtl9617c/pon/**`, `target/linux/rtl9617c/files-6.18/drivers/net/ethernet/realtek/rtl9617c/xgpon/**`, `target/linux/rtl9617c/files-6.18/drivers/net/ethernet/realtek/rtl9617c/omci/**`, PON patches | PON DTS changes require TASK-05 request |
| TASK-03 | Realtek Wi-Fi | `target/linux/rtl9617c/files-6.18/rtl9617c/ni/ni_wifi*`, `target/linux/rtl9617c/files-6.18/drivers/net/ethernet/realtek/rtl9617c/rtl9617c-wifi*`, Wi-Fi patches | Shared NI headers TASK-01; request changes |
| TASK-04 | Hardware acceleration control plane | `target/linux/rtl9617c/files-6.18/rtl9617c/fe/fe_tunnel*`, `target/linux/rtl9617c/files-6.18/drivers/net/ethernet/realtek/rtl9617c/flowtable*`, `target/linux/rtl9617c/files-6.18/drivers/net/ethernet/realtek/rtl9617c/qos/**`, netfilter/bridge offload patches | Shared offload patches and Kconfig owned here |
| TASK-05 | Device tree and board config | `target/linux/rtl9617c/files-6.18/rtl9617c/*.dts*`, `target/linux/rtl9617c/image/**`, `target/linux/rtl9617c/config-6.18` | Public DTSI, image Makefile, board Kconfig owned here |
| TASK-06 | NAND, UBI, upgrade protection | `target/linux/rtl9617c/files-6.18/rtl9617c/nand/**`, `target/linux/rtl9617c/base-files/**`, `target/linux/rtl9617c/patches-6.18/4*`, upgrade scripts | Shared upgrade scripts owned here |
| TASK-07 | Crypto DMA and base drivers | `target/linux/rtl9617c/files-6.18/rtl9617c/crypto/**`, `target/linux/rtl9617c/files-6.18/drivers/net/ethernet/realtek/rtl9617c/trng*`, `target/linux/rtl9617c/files-6.18/drivers/net/ethernet/realtek/rtl9617c/wdt*`, `target/linux/rtl9617c/files-6.18/drivers/net/ethernet/realtek/rtl9617c/i2c*`, `target/linux/rtl9617c/files-6.18/drivers/net/ethernet/realtek/rtl9617c/usb*`, `target/linux/rtl9617c/files-6.18/drivers/net/ethernet/realtek/rtl9617c/serdes*`, related 3xx patches | Public driver headers owned here |
| TASK-08 | Upstream sync and patch hygiene | `target/linux/rtl9617c/patches-6.18/**`, `target/linux/generic/**` only for sync commits | Shared patches primary owner; coordinate with module task |
| TASK-09 | CI and compile precheck | `.github/**`, `config/**`, `configs/**`, `scripts/**` test/precheck files | No formal build; Makefiles only by request |
| TASK-10 | Quality audit and userspace | `package/**` RTL9617C userspace/feed paths, `docs/**`, audit reports | Must not edit driver code; reports are task-owned |
| TASK-11 | Integration | `docs/coordination/**`, `reports/**` and merge commits | Final owner of numbering and integration branch |

If a listed path does not exist in the current checkout, record it as absent and locate the actual RTL9617C path before editing. Public headers, shared DTSI, Kconfig, Makefiles, and shared patches have one owner as shown. Cross-module requests go in the task report.

