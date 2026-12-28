# Re-seal ten records after #185 — 2026-12-27

The offline setup app installer merged as `fa97b1b625bf6da65f8d9e97cf58da6d2bb0f4ff`.
The reviewed tree and merged tree are identical. All four checks passed in
[run 52220628148](https://github.com/bherila/macos-zpl-label-driver/actions/runs/52220628148),
including the temporary installation on macOS ARM.

The ledger reported ten stale source bindings after the merge. For every implementation
and evidence reference in those records, the SHA-256 of the bytes from `git show fa97b1b:<path>`
matched the existing digest. All 102 references matched across 65 distinct paths.

All ten level A records move from `d62312655b77a04c394db21dfe3f08d92e5ad24f` to
`fa97b1b625bf6da65f8d9e97cf58da6d2bb0f4ff`. Seven replace the [previous receipt](EVIDENCE-RESEAL-AFTER-D21-CORRECTION-2026-11-10.md)
in place. The previous receipt lists the earlier chain. M2-AC09, M4-AC02 and M4-AC13
had no receipt and change only their source binding. Reference counts stay fixed.

The original tests and acceptance levels remain unchanged. M2-AC12 still lacks a recorded
benchmark at the current revision. No additional GUI, scheduler, USB, print or release
qualification is claimed.
