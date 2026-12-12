# TASK-03
- Baseline: 4ff0c5d7d6881644adc83e7fb94fe56ae8f54239
- Branch / HEAD: r12/task-03-wifi / 28e9c61
- Status: STATIC_REVIEWED
- Files and functions checked: rtl9617c-wifi.c wifi_ingress, wifi_receive, wifi_add/del, wifi_event, rtl_wifi_start/stop; ni_wifi.c queue stop/start and peer route; rtl9617c-wifi.h ABI.
- Confirmed issues: No safe code defect proven statically. Ingress intentionally falls back on GSO, partial checksum, multicast, unsupported protocols, malformed PPPoE and VLAN-copy failure. Stop unregisters notifier before detaching ports under RTNL.
- Actual fixes / commits: TASK-03-001 scoped audit report only. No Wi-Fi driver modification warranted.
- Test evidence: rg source audit and lifecycle inspection. Formal build and hardware test intentionally not run.
- Unresolved issues: Runtime validation of NI queue quiescence, peer-route teardown, FE peer lifetime, and IRQ/NAPI affinity needs target traces.
- Cross-module change requests: TASK-01 verify shared NI queue ownership and FE peer removal ordering. TASK-04 verify Wi-Fi peer flow flush on FE disable.
- Dependencies: mac80211 netdev notifier, netfilter netdev ingress, NI queue manager and FE peer API.
- Regression risk: Report only.
- Rollback commit: revert task commit.

