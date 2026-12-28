# Re-seal fifteen records after #190 and #189 — 2026-12-28

The LabelMerge editor tests merged as `4ef1b6d648ccc3acc7b2383067ba01b0f5b8d61b` (#190). The update command and
fresh queue names merged as `40db28173c879326bfbd6e1e2b779ce6ad4834d8` (#189). The last reviewed tree and the merged
tree are identical, and all four checks passed on it in
[run 52381041194](https://github.com/bherila/macos-zpl-label-driver/actions/runs/52381041194), including the hosted
`macos-26` build and tests.

The ledger reported all fifteen source bindings stale after the merges. For every implementation and evidence
reference in those records, the SHA-256 of the bytes from `git show 40db281:<path>` and of the local file matched the
existing digest. All 168 references matched across 96 distinct paths.

All fifteen records move from `7e9a32f2b7c9201aa0c16741751736fa6eeee05d` to
`40db28173c879326bfbd6e1e2b779ce6ad4834d8`. This is a rebind, not a re-verification.

- M2-AC04, M2-AC05, M2-AC13, M3-AC03, M4-AC03, M4-AC04 and M4-AC05 cited the
  [offline editor document](EVIDENCE-OFFLINE-EDITOR-2026-12-28.md) only as their re-seal receipt. This receipt replaces it
  there. It names the earlier chain.
- M2-AC02, M4-AC07, M4-AC08 and M5-AC12 cite that document as their evidence, so they keep it. Only their source
  binding moves, as for M2-AC09, M4-AC02 and M4-AC13, which cite no receipt.
- M2-AC12 is level I. Its [benchmark](M2-OFFLINE-BENCHMARK-2026-12-28.md) was **not measured again**. Since that
  measurement no renderer, extraction or bitmap source changed. The product source changes are optional test paths in
  `LabelSetupApp/main.swift`, a new `FreshQueueName.swift` and a comment in `QueueInstallationTransaction.swift`.

Reference counts, tests, acceptance levels and checked rows are unchanged. No GUI, scheduler, USB, print or release
qualification is claimed.
