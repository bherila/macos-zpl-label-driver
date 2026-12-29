# Re-seal fifteen records after #194 — 2026-12-29

The test queue package merged as `fae38460e164bb026196bde2a6d5e8e48b91f277` (#194). The last reviewed tree and the merged
tree are identical, and all four required checks passed on it in
[run 52401196007](https://github.com/bherila/macos-zpl-label-driver/actions/runs/52401196007), including the hosted
`macos-26` build and tests.

The ledger reported all fifteen source bindings stale after the merge. For every implementation and evidence
reference in those records, the SHA-256 of the bytes from `git show fae3846:<path>` and of the local file matched the
existing digest. All 168 references matched across 97 distinct paths.

All fifteen records move from `285bd1d3629ccc7fd8d96f76688df419ceefdafc` to
`fae38460e164bb026196bde2a6d5e8e48b91f277`. This is a rebind, not a re-verification.

- M2-AC04, M2-AC05, M2-AC13, M3-AC03, M4-AC03, M4-AC04 and M4-AC05 cited the
  [previous receipt](EVIDENCE-RESEAL-AFTER-INSTALLER-SINK-2026-12-28.md). This one replaces it there. The previous one
  names the earlier chain.
- The other eight records cite no re-seal receipt, so only their source binding moves.
- M2-AC12 is level I. Its [benchmark](M2-OFFLINE-BENCHMARK-2026-12-28.md) was **not measured again**. Since that
  measurement no renderer, extraction or bitmap source changed. #194 added a separate installer tool and scripts, let the
  installer accept a printer description that names one program twice, and added a function that removes the installation
  lock's folder. No app or worker calls any of them.

Reference counts, tests, acceptance levels and checked rows are unchanged. The package was installed only on hosted
Macs. No GUI, real-Mac installation, USB, print or release qualification is claimed.
