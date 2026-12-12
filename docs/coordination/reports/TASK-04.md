# TASK-04
- Baseline: 4ff0c5d7d6881644adc83e7fb94fe56ae8f54239
- Branch / HEAD: r12/task-04-accel / 4ff0c5d7d6881644adc83e7fb94fe56ae8f54239
- Status: CODE_CHANGED
- Files and functions checked: FE lifecycle, neighbour notifier/work, bridge FDB/MDB flush and ageing, multicast, tunnel, NAPT6, classifier, hardware mirror, QoS and TE flow paths.
- Confirmed issues: No safe register-level defect was proven statically. Lifecycle teardown unregisters notifiers, cancels neighbour work, quiesces FE, then disables accounting and cleanup work. Unsupported bridge multicast-router attributes fall back to software.
- Actual fixes / commits: TASK-04-002 adds a read-only diagnostic script and audit record. No dataplane or register changes.
- Test evidence: Static source scans only. Formal build intentionally not run.
- Unresolved issues: Runtime counters, PPPoE/PON GEM teardown, conntrack integration and IRQ/NAPI contention need hardware traces.
- Cross-module change requests: TASK-01 flow occupancy/eviction semantics, TASK-02 GEM teardown hooks, TASK-05 interface reset notifications.
- Dependencies: Linux 6.18 netfilter, bridge, switchdev, neighbour and fib notifier APIs.
- Regression risk: Documentation and read-only script only.
- Rollback commit: revert TASK-04 commit.

