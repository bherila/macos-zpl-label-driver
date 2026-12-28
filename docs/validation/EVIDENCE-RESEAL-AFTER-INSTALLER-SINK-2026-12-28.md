# Re-seal fifteen records after #192 and #193 — 2026-12-28

The installer sink for a discard queue merged as `6c73074495d7475016c8e2c1e78e4ea3be4d014f` (#192). The fix to two M1
discard queue scripts merged as `285bd1d3629ccc7fd8d96f76688df419ceefdafc` (#193). The last reviewed tree and the merged
tree are identical, and all four checks passed on it in
[run 52394160444](https://github.com/bherila/macos-zpl-label-driver/actions/runs/52394160444), including the hosted
`macos-26` build and tests.

The ledger reported all fifteen source bindings stale after the merges. For every implementation and evidence
reference in those records, the SHA-256 of the bytes from `git show 285bd1d:<path>` and of the local file matched the
existing digest. All 168 references matched across 97 distinct paths.

All fifteen records move from `40db28173c879326bfbd6e1e2b779ce6ad4834d8` to
`285bd1d3629ccc7fd8d96f76688df419ceefdafc`. This is a rebind, not a re-verification.

- M2-AC04, M2-AC05, M2-AC13, M3-AC03, M4-AC03, M4-AC04 and M4-AC05 cited the
  [previous receipt](EVIDENCE-RESEAL-AFTER-UPDATE-COMMAND-2026-12-28.md). This one replaces it there. The previous one
  names the earlier chain.
- The other eight records cite no re-seal receipt, so only their source binding moves.
- M2-AC12 is level I. Its [benchmark](M2-OFFLINE-BENCHMARK-2026-12-28.md) was **not measured again**. Since that
  measurement no renderer, extraction or bitmap source changed. #192 added separate installer and scheduler targets that
  no app or worker links, and widened access to two declarations of the installation journal.

Reference counts, tests, acceptance levels and checked rows are unchanged. No GUI, scheduler, USB, print or release
qualification is claimed.
