# TASK-01

## Identity
- Task: TASK-01, RTL9617C data-plane专项
- Worktree: `rtl9617c-task-01`
- Branch: `r12/task-01-fe-ni-wfo`
- Fixed baseline: `4ff0c5d7d6881644adc83e7fb94fe56ae8f54239`
- Starting HEAD: `4ff0c5d7d6881644adc83e7fb94fe56ae8f54239`

## Governance check
The fixed baseline was checked before source changes. It does not contain `AGENTS.md`, `docs/coordination/TASK-MATRIX.md`, `docs/coordination/START-HERE.md`, or `docs/coordination/REPORT-TEMPLATE.md`. It also has no `docs/coordination/` tree. The user instruction says only paths assigned by TASK-MATRIX may be modified, so no production source file was changed while the assignment matrix is absent.

## Work performed
- Created an independent worktree and branch from the exact fixed baseline.
- Verified clean status and exact HEAD.
- Searched the baseline for required governance files and found none.
- Did not merge, rebase, reset, compile, flash, write factory/EEPROM/OTP/calibration data, or experiment with registers.

## Findings / blocker
The permitted path set for TASK-01 cannot be established from the supplied baseline. The prompt includes a TASK-02 row for PON, but no TASK-01 row or path assignment. Proceeding with FE/NI/WFO edits would violate the path restriction.

## Tests and evidence
Only Git object and filesystem checks were performed. No test result is claimed. No code fix was made.

## Dependencies and risks
- Need the coordination files or an authoritative TASK-01 path assignment before source review can become an authorized code change.
- Do not infer TASK-01 scope from the prior TASK-12 worktree or from the TASK-02 table row.

## Rollback
No production changes. Remove this documentation commit if the coordinator instructs, or retain it as the audit trail.

## Temporary identifiers
No TASK-01-001 fix was assigned because no authorized source path was available.

## TASK-01-001 review
- Scope reviewed: 
i/ni_dma.c, 
i/ni_main.c, 
i/ni_qm.c, 
i/ni_wifi.c, and FE sources under the authorized directories.
- Confirmed source evidence: TX publication uses dma_wmb() before VP write; ring availability reserves guard descriptors; DMA stop disables VPs, resets engine, then drains slots; WiFi VP stop drains before RX buffer release; idle timer uses lock/recheck handshake.
- No additional deterministic defect was found without hardware/register semantics. Potential FE restore/retry and WFO idle interactions remain BLOCKED pending call-site/runtime evidence.
- No production source changed in this substage. No build or runtime test claimed.

