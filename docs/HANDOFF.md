# Evidence after the test queue package — 2026-12-29 (latest)

- The maintainer approved merging #194, which merged as `fae3846`. All 168 references across fifteen records
  matched on merged main and their source bindings moved. The M2-AC12 benchmark was not measured again.
  See the [receipt](validation/EVIDENCE-RESEAL-AFTER-TEST-QUEUE-PACKAGE-2026-12-29.md).
- No acceptance row changed. The merge approval does not cover installing the package on a real Mac. The next steps are
  the test Mac ones listed in the entry below.

# Test queue package and uninstaller — 2026-12-28

- For #129, `scripts/make-test-queue-pkg.sh` builds an unsigned Installer package for one queue that **discards every job**,
  with an uninstaller that works without the app or the package. ADR 0005 B4 says how it behaves, `BUILDING.md` how to use
  it. A printer destination is still refused. It is the first thing here that can change a real Mac, so **merging it and
  installing it both wait for the maintainer**.
- At `ea2c591` the package was installed, refused a second time, uninstalled and installed again on a hosted Mac
  ([run 52396529712](https://github.com/bherila/macos-zpl-label-driver/actions/runs/52396529712)), and the hosted `macos-26`
  build and tests passed. Later runs are listed in [#194](https://github.com/bherila/macos-zpl-label-driver/pull/194).
- Not run: a real Mac, the Installer window, Gatekeeper and SIP (hosted Macs have it off), and a job printed through the
  queue. No acceptance row changed. All evidence records need a re-seal after merge.
- Next, on the test Mac: open the package in Installer, uninstall it, and see whether the `usb` backend finds the GC420d
  without a serial number (D24). A printer destination and the product's filter come after that.

# Evidence after the installer sink — 2026-12-28

- #192 merged as `6c73074` and #193 as `285bd1d`. All 168 references across fifteen records matched on merged main and
  their source bindings moved. The M2-AC12 benchmark was not measured again.
  See the [receipt](validation/EVIDENCE-RESEAL-AFTER-INSTALLER-SINK-2026-12-28.md).
- No acceptance row changed. Next for #129 is a package that installs and removes a discard queue. It makes an
  installation possible, so merging it waits for the maintainer.

# M1 discard queue scripts read lpstat correctly — 2026-12-28

- `lpstat -v` leaves out the `file:` of a file address, on Linux and on hosted macOS 26. `m1-discard-file-sink.sh` and
  `check_m1_ipp_readback.py` expected it, so they would have refused a correct discard queue: the first would have stopped
  its installation halfway and then refused to remove the queue. Neither has a recorded run against a real queue.
- Checked with replayed output only. No queue was installed, and no acceptance row changed. All evidence records need a
  re-seal after merge.

# Installer sink for a discard queue — 2026-12-28

- For #129, `LabelInstaller` puts the driver files and one queue in place and removes them again, and
  `LabelScheduler` holds its queue half. ADR 0005 B3 says how it behaves and what it does not guarantee. It
  **refuses a printer destination**, so its queues discard their jobs. No app, tool or package uses it.
- `scripts/test-scheduler-queue.sh` tests it against a real scheduler: a private one on Linux in every pull request, and
  Apple's own on a hosted Mac from the manual spike workflow, with a full install and uninstall. The runs are listed in
  [#192](https://github.com/bherila/macos-zpl-label-driver/pull/192). Hosted Macs have SIP off. No printer was involved.
- No acceptance row changed. All evidence records need a re-seal after merge.
- Next: whether the macOS `usb` backend finds the GC420d from an address without its serial number (D24) needs the test
  Mac. Then the package and uninstaller; anything that makes a printer installation possible waits for the maintainer.

# Evidence after the update command and editor tests — 2026-12-28

- #190 merged as `4ef1b6d` and #189 as `40db281`. All 168 references across fifteen records matched on merged main and
  their source bindings moved. The M2-AC12 benchmark was not measured again.
  See the [receipt](validation/EVIDENCE-RESEAL-AFTER-UPDATE-COMMAND-2026-12-28.md).
- No acceptance row changed. Next, build the scheduler sink against a discard target (#129). A person still needs to
  check #119 and #133 on macOS 27.

# Update command and fresh queue names — 2026-12-28

- `make update` (M5.1) builds the latest published release from source and replaces the installed app. It
  downloads no binary and replaces only an app built from unmodified, older source. There is no published release yet, so an update
  from a real release has not been run.
- For #129, ADR 0005 B1 and `FreshQueueName` settle how an install knows it created its queue: the name has 32
  random hex digits. An IPP event subscription was tried first and Apple's scheduler does not support it.
- Evidence: hosted `macos-26` build and tests at `9f371cf` (477 LabelMac tests and the temporary app replacement),
  [run](https://github.com/bherila/macos-zpl-label-driver/actions/runs/52374573719). 492 LabelCore and 315 Python tests
  on Linux at `e348cee`. Scheduler probes [one](https://github.com/bherila/macos-zpl-label-driver/actions/runs/52374570509)
  and [two](https://github.com/bherila/macos-zpl-label-driver/actions/runs/52375312444), against a local listener. Both runs
  are marked failed because the scheduler's own backup changes the before and after snapshot, as in November.
- No sink, installer or package exists, and no acceptance row changed. All evidence records need a re-seal after
  merge. Next, build the sink that conforms to `ManagedQueueInstallationSink` against a discard target (#129).

# Editor tests with LabelMerge PDFs, and #119 — 2026-12-28

- Source `629f1be` adds six synthetic PDFs drawn by LabelMerge's own code (`4fc0712`) and runs them through document
  opening, the editor model, the render worker and the packed bitmap. Thermal 4x6 opens assisted at native size.
  Letter proofs crop to the native label without the cut marks. All six Avery 5164 labels match their one-up pages.
  The proof has no label border, so assisted opening refuses it and it needs the manual workflow.
- #119 did not reproduce on hosted macOS 26.7.3, also not with the editor pane from before #118. It was seen on 27.0,
  which was not tested, so it stays open. No layout code changed. `SetupWindowLayoutTests` checks every run-loop
  commit in real windows, so it guards against this kind of fault but is not proof of a fix.
- Evidence: hosted `macos-26` [run](https://github.com/bherila/macos-zpl-label-driver/actions/runs/52374624898), 482 LabelMac
  and 488 LabelCore tests in debug and release. Mutations in [A](https://github.com/bherila/macos-zpl-label-driver/actions/runs/52370365779)
  and [B](https://github.com/bherila/macos-zpl-label-driver/actions/runs/52372492304) failed the new tests. The cut-mark ink check and
  the window test's column-overlap and list-paint checks were not proved by mutation.
- No acceptance row changed. Next, a person opens a PDF through the real open panel on macOS 27 (#119, #133).
  Evidence records need a re-seal after merge.

# Evidence after offline recovery and editor checks — 2026-12-28

- Merged #187 as `7e9a32f2b7c9201aa0c16741751736fa6eeee05d`. All 102 prior references matched.
  Ten records rebound, four new automated records and a release benchmark for #130.
  See the [receipt](validation/EVIDENCE-OFFLINE-EDITOR-2026-12-28.md) and [measurement](validation/M2-OFFLINE-BENCHMARK-2026-12-28.md).
- Next, exercise the GUI in a supervised session (#119, #133) and prove scheduler
  ownership and safe removal on a disposable Mac (#129, #162). The product has
  no live queue installer. No device or physical acceptance changed.

# Offline queue recovery and editor checks — 2026-12-28

- Source `4b1e32988d03` advances #162 and #129. The coordinator holds a single management lock
  across capture, installation and rollback or a recovery pass. Recovery requires a matching
  receipt and independent inventory and refuses unknown or outstanding jobs on a present queue.
  The descriptor-relative journal and process lock were tested in temporary directories.
  Only cooperating writers are serialized. A scheduler adapter must still protect queue creation,
  jobs and teardown against external changes. No privileged integration or device access.
- For #130 the editor tests pin the original PDF, packed preview, graphic bytes and profile
  identifiers. A centered 4×6 region on Letter excludes trim marks and matches native stock.
  AppKit split panes passed first layout and resize checks. #119 and #133 still need observation
  in the running app. Invalid signing arguments are now rejected before platform detection.
- Apple Silicon, macOS 27.3.1, Swift 6.4.4. Preflight, whole manifest, 302 Python, 488 LabelCore
  and 477 LabelMac debug tests passed. Removing the intent, lock lifetime, root identity or receipt
  comparison checks, substituting preview data for original bytes, changing the profile filename,
  shifting the trim or clearing the PBM each failed its targeted test. Originals restored.
- Next, recheck all evidence hashes and measure the release benchmark on merged main.
  GUI acceptance, a real installation and physical output remain unverified.

# Evidence after the offline app install — 2026-12-27

- [#185](https://github.com/bherila/macos-zpl-label-driver/pull/185) merged as `fa97b1b`.
  All four checks passed. All 102 references across ten records matched on merged main.
  See the [receipt](validation/EVIDENCE-RESEAL-AFTER-LOCAL-APP-INSTALL-2026-12-27.md).
- No new acceptance claims. Next, test the editor with a synthetic PDF. Queue installation
  remains separate in [#129](https://github.com/bherila/macos-zpl-label-driver/issues/129).

# Offline setup app installation — 2026-12-27

- Source `51dcd7adccf7` adds first-install and launch shortcuts for the offline editor (M5.1 and M5.6).
  No acceptance boxes changed. A user-local app copy grants no scheduler or hardware capability.
- Local Apple Silicon, macOS 27, SDK 27, Swift 6.4. Repository preflight, manifest audit, 301 Python
  tests, 486 LabelCore tests and 471 LabelMac tests passed. Both accelerator configurations passed.
  A temporary install with spaces matched the built app. Existing directories, dangling links,
  a linked destination directory, simulated sudo and a damaged worker were refused. Removing the
  exclusive rename or signature guard in disposable copies made the corresponding test fail.
- GUI, clean-machine installation, CUPS installation and physical output remain unverified.
  Next, try the native fixture in the installed editor. The queue transaction remains open in
  [#129](https://github.com/bherila/macos-zpl-label-driver/issues/129). Re-seal after merge.

# #130 recorded and re-sealed; D21 corrected — 2026-11-10

| PR | Slice | Squashed to |
|---|---|---|
| #182 | records for M2-AC09, M4-AC02, M4-AC13 and a seven-record re-seal | `69a944a` |
| #183 | correct D21: M2-AC12 is supported, not expected to be unchecked | `d623126` |

- The evidence gate reads **10 qualified**; `M2-AC12` is the only checked row with no record (needs a benchmark rerun on the Mac at the tip).
- Issues #130, #101 and #162 have progress comments. #101 stays open: the review was an agent's, and it asks for a human pass.
- **Open for the maintainer or a later session:** re-tick the four unchecked rows by adding tests (`M2-AC02`, `M4-AC07`, `M4-AC08`, `M5-AC12`); restate `M3-AC07` and `M5-AC05` for the one-queue model (needs review of the exact text); build the D18 install lock and receipt (#129); a supervised look at the two reopen buttons (#133).
- Receipt: `docs/validation/EVIDENCE-RESEAL-AFTER-D21-CORRECTION-2026-11-10.md`.

# #130 second slice, two coverage gaps closed, strict reopen — 2026-11-10

| PR | Slice | Squashed to |
|---|---|---|
| #178 | strict-by-default saved-workflow reopen (the maintainer's decision on #101 finding 2) | `2d196cf` |
| #179 | test: off-origin, non-square region through every page rotation | `358ed07` |
| #180 | test: the renderer's own input-size bound at all three entry points | `36cb890` |
| #181 | map correction: M2-AC09, M4-AC02 and M4-AC13 move to `automated-macos` (a guard test exposed it) | `3287cc0` |

- Merged under the maintainer's standing authorization for green slices, with risk-posture changes still held for them.
- **Two real coverage gaps found by mutation and closed before recording:** swapping the rotation axes passed all of LabelCore (every rotation test used a region at the origin), and removing the renderer's input-size guard passed all of LabelMac.
- **Hosted-runner mutation technique:** dispatch the manual `Compatibility candidates` workflow on a throwaway commit pushed to the session branch while no PR is open, then restore the branch. Three runs: 42720591733, 42724264541, 42727883606.
- **Recorded (level A):** `M2-AC09`, `M4-AC02`, `M4-AC13`, bound to `3287cc0` (Swift-identical to `36cb890`, the run's commit). Seven records were qualified before; ten now.
- **Still open under #130:** `M2-AC12` (a rerun on the Mac at the tip would qualify it; D21's wording about it is wrong and needs a source-slice correction). #130 can close after that, or once the maintainer decides it stays reported.
- **Unchecked rows to re-tick by adding tests, not wording** (maintainer's decision): `M2-AC02`, `M4-AC07`, `M4-AC08`, `M5-AC12`.
- Receipts: `docs/validation/M2-M4-HOSTED-MACOS-EVIDENCE-2026-11-10.md` and `EVIDENCE-RESEAL-AFTER-HOSTED-MACOS-SLICES-2026-11-10.md`.

# #130 ledger work, first slice — 2026-11-09 (latest)

- **Recorded (level A, mutation-proven):** `M4-AC03`, `M4-AC04`, `M4-AC05`, bound to `3d5f345`.
- **Unchecked (evidence does not support the wording):** `M2-AC02`, `M4-AC07`, `M4-AC08`, `M5-AC12`.
- **Still checked with no record:** `M2-AC09`, `M4-AC02`, `M4-AC13` (need hosted macOS evidence) and
  `M2-AC12`. **#130 stays open.**
- **Correction to D21:** it said `M2-AC12` was expected to be unchecked. That was wrong. Its baseline names the
  machine and records all four measurements; it just cannot be bound to the current tip without a rerun.
- Receipt: `docs/validation/M4-LEDGER-RECORDS-AND-UNCHECKS-2026-11-09.md`. The per-row analysis was an
  agent's, with every claim re-verified against the tree.
- The mutation for the unaccounted-page guard **crashes** the test process (`preconditionFailure`) instead of
  failing an assertion; a first sweep misread that as "no failure".

# Review fixes merged and records re-sealed again — 2026-11-09 (latest)

| PR | Slice | Reviewed head | Squashed to |
|---|---|---|---|
| #173 | re-seal after #169–#172 | `f8898b3` | `c9368da` |
| #174 | reloadForCorrection admits the stored revision's planned labels | `b389a63` | `37d2431` |

- #172 (merged earlier) fixed finding 1 of the agent review of #101. #174 fixes its minor finding. Both are source slices and both compiled and passed on hosted macos-26, but **neither was mutation-tested** (needs a macOS host).
- #101 stays open for finding 2, a maintainer decision: the app's only reopen button always uses `.offlineCandidate`.
- #146 is closed with D20.
- `EVIDENCE-RESEAL-AFTER-RELOAD-ADMISSION-2026-11-09.md` rebinds all four records to `37d2431`; 51 of 51 cited paths match.

# Spike, uninstall verifier and a security fix merged; four records re-sealed — 2026-11-09 (later)

Merged on the maintainer's instruction to merge and continue. **No byte was sent to any printer.**

| PR | Slice | Reviewed head | Squashed to |
|---|---|---|---|
| #169 | decisions D15–D22 and the manual hosted queue spike | `1239de2` | `1e61bfa` |
| #170 | spike snapshot fixes, findings, D23 and D24 | `f2923d9` | `303d3fe` |
| #171 | `UninstallVerification` (D19) | `781afa2` | `b43dd02` |
| #172 | renderer full-page bound applied at planned-label admission | `3803639` | `041afb5` |

- **Spike** (`docs/validation/M1-HOSTED-QUEUE-SPIKE-2026-11-09.md`):
  - SIP is **disabled** on hosted runners.
  - Backend delivery outlived the filter by 4 s in 3 of 3 runs. That led to D23: one queue per printer.
  - cupsd's `printers.conf.O` keeps the removed queue's `DeviceURI`. That led to D24: no serial in the URI.
- **#101 agent security review:**
  - Finding 1 is fixed by #172.
  - Finding 2 is **open with the maintainer**: the app's only reopen path always uses `.offlineCandidate`.
  - Finding 3 is a record correction: the default policy is stricter than the old guard, not byte-identical.
- **Re-seal:** `EVIDENCE-RESEAL-AFTER-SPIKE-AND-UNINSTALL-SLICES-2026-11-09.md` rebinds all four records to
  `041afb5`. 51 of 51 cited paths match.

**Still owed:**
- #130 per-row ledger work.
- ADR 0005 updated for D18 and D23.
- Closing #146 with the D20 rule.
- Restating `M3-AC07` and `M5-AC05` for the one-queue model. This needs maintainer review and is not edited yet.

# Dependency bump merged and four records re-sealed after #166 and #167 — 2026-11-09

On the maintainer's request to fix forward and merge dependency updates. Nothing was printed, installed
or authorized, and **no byte was sent to any printer**.

| PR | Slice | Reviewed head | Squashed to |
|---|---|---|---|
| #167 | `actions/upload-artifact` 7.0.1 → 7.0.2, with its manifest digest refreshed | `579da37` | `9dd834e` |

- **Dependabot #165** failed `repository-preflight` with `STALE-DIGEST .github/workflows/ci.yml`:
  dependabot cannot refresh `MANIFEST.sha256`. Its commit was cherry-picked unchanged into #167 with the
  refresh, the pin was checked with `git ls-remote` to be `refs/tags/v7.0.2`, and #165 was closed as
  superseded. #167's run 42683401956 was green with `swift-macos-arm64` executed. Every other pinned
  action is at its latest tag and there are no remote SwiftPM dependencies.
- **Scheduled `Evidence staleness` was red on `main` from 2026-11-07** (runs 48–50), because #166
  removed `CLAUDE.md`, a source path, staling `M2-AC04`, `M2-AC05`, `M2-AC13` and `M3-AC03`. Main's `CI`
  workflow itself stayed green. `docs/validation/EVIDENCE-RESEAL-AFTER-CLAUDE-MD-AND-UPLOAD-ARTIFACT-2026-11-09.md`
  rebinds all four to `9dd834e`: 51 of 51 cited paths re-hashed identical, and the new receipt replaces
  the previous one in each record rather than being appended.

**Still owed, unchanged:** the eleven checked rows with no ledger record (#130), and everything blocked
on a test Mac, a supervised GUI session or the GC420d (#89, #90, #133, #136). Open design issues #129,
#146 and #162 are untouched.

# Five slices merged, four records re-sealed, and the portable suite runs on every PR — 2026-09-22

All five merged on the maintainer's explicit authorization. Nothing was printed, installed or authorized,
and **no byte was sent to any printer**. Every merge was green on its exact head, with `swift-macos-arm64`
executed rather than skipped.

| PR | Slice | Reviewed head | Squashed to |
|---|---|---|---|
| #163 | portable Swift and accelerator checks on every pull request | `e6fb35c` | `fb7c9f9` |
| #150 | portable, inert queue installation transaction model (M1, #129) | `187d5a1` | `cb5b562` |
| #156 | execution-surface map, reconciled with #163 | `45be538` | `4b16baa` |
| #160 | `actions/cache/save` 4.3.0 → 6.1.0 | `477e1fb` | `a5e50a0` |
| #161 | `actions/cache/restore` 4.3.0 → 6.1.0 | `cf5b6e5` | `55a67f8` |

## #150: two recovery-state findings fixed before merge

An external review of `906a16b` found two source-derived counterexamples. Both were **reproduced failing
on the unmodified head** before anything changed:

- **A failed retraction restored deletion authority.** After `createFile` returned `alreadyPresent`, a
  failed journal write put the pending mark back in memory. Once the fault cleared, automatic rollback
  deleted a foreign file that matched the plan. A `createFile` throw, which the seam defines as no
  effect, left the same mark. What the journal last recorded and what this invocation may delete are now
  kept apart: the retraction stays in the record, and recovery's compare-and-swap before its first removal
  carries it to storage. `unknown` still keeps its mark.
- **An uncertain root reservation could report a clean rollback.** `.unknown`, or a reservation under an
  unexpected parent, left an empty inventory whose empty recovery plan ran to `rolledBack`. It now enters
  residual `protectedRootReservationUnverified`, and both rollback entry points return that on every call
  without touching the seam.

An encoder-agreement test now pins `maximumCanonicalByteCount` against every journal actually written,
across the legal progressions and at boundary-sized intents. The estimator reads its widths from the
types that validate them. All six guard mutations and four estimator mutations fail a named test. The
estimator mutations are caught by the formula-equality assertion, **not** by an encoding exceeding the
bound: the bound's deliberate slack absorbs a small undercount, and the test says which assertion carries
the claim.

`testEveryStepIsJournalledAsPendingBeforeItsEffect` used a throw to model an interruption, which the
retraction contradicts. It now uses `unknown` and also checks the journal as it stood at the effect.

**Still open, and not closed by this:** the held cross-process claim described once under *Unheld claims*
at the top of `QueueInstallationTransaction.swift`, tracked in #162. A held coordination mechanism,
post-restart ownership evidence and protection from uncooperative writers are three different
obligations. ADR 0005 remains *proposed*, and `LabelCore` still ships no conforming sink.

## #163 and #156: what CI reaches is now what the map says

Before #163, a documentation-only pull request ran **no** Swift test and **no** accelerator check.
`portable-ubuntu-arm64` now runs both on every pull request, in debug only, with no gate. #156's map was
reconciled on top of it: `automated-swift` moves to every-pull-request, giving **31 / 10 / 49** (was
8 / 33 / 49). Two limits are recorded in `derivedFrom.portableJob` rather than rounded away:
- the release-configuration pass still needs the gated macOS job;
- `automated-macos` does not move, because its executors cannot run on Linux.

These are places a pass can be obtained, never passes. The older `50 of 90` and per-surface list further
down this file are historical and superseded by `docs/VALIDATION-PLAN.md`.

## Re-seal

`docs/validation/EVIDENCE-RESEAL-AFTER-FOURTEEN-SLICES-2026-09-22.md` rebinds `M2-AC04`, `M2-AC05`,
`M2-AC13` and `M3-AC03` from `1471eda` to `55a67f8`. Fourteen source merges (#149–#161) had staled all
four, nine of them before this session. **49 of 49** cited paths re-hashed identical. The receipt
replaces the 2026-09-20 one in `M2-AC04` and `M2-AC13`, and is added to `M2-AC05` and `M3-AC03`, which
cited none.

## Owed next

- Confirm on the first `main` push run after #160 that the new cache-save action actually uploads. A PR
  run never saves.
- Confirm on merged `main` that the four records survived this slice's own squash merge
  (`evidence_currency.py --gate-stale` on a clean checkout of `main`).
- #162: the held-claim design for ADR 0005. It is the maintainer's decision.
- #156's follow-up: represent criteria needing several executions explicitly, so "all required" is
  distinct from genuinely alternative evidence paths. That is a separate schema change.
- Unchanged: GUI, installed scheduler, administrator, USB transport, physical output and every release
  gate remain NOT RUN.

# Seven slices, a hosted macOS run, and the first two new ledger records in a week — 2026-09-20

All seven merged. Nothing was printed, installed or authorized, and **no byte was sent to the printer**.
The GC420d was attached and power-cycled during the session for #128's reattachment checks; that work is
host observation of the I/O Registry, which opens no device.

| PR | Slice | Squashed to |
|---|---|---|
| #140 | `AGENTS.md`: a re-seal replaces the receipt it cites, never appends one | `5057a1f` |
| #142 | GC420d serial survives unplug/replug, power-cycle and a port move | `a3f64c0` |
| #141 | the offline ticket's error surface closed without flattening it | `96995e3` |
| #144 | ADR 0005: the queue installation transaction and privileged boundary | `ab8115c` |
| #143 | a scheduled staleness watch that gates nobody | `8f0c883` |
| #123 | per-unit USB identity qualified from read-only registry metadata | `b8d0883` |
| #145 | a registry read stops being recorded as an installation declaration | `1471eda` |

## The ledger grew from two records to four

`M3-AC03` and `M2-AC05` now have records. Both were blocked on the same thing — a hosted `macos-26` run,
tracked in #103 — because their enforcement lives in `Packages/LabelMac`, which does not build on Linux.
See `docs/validation/M3-HOSTED-MACOS-CONTROL-COVERAGE-2026-09-20.md`, which carries the mutation proofs.

**Both proofs are worth reading before trusting either record.** For `M2-AC05` the obvious place to look,
`WorkerBitmapBindingTests.swift`, does *not* cover the byte-for-byte guard: it has one test, for dimension
and allocation bounds, whose positive case still passes with the guard deleted. The real coverage is in the
two render-parent suites, and deleting the guard fails exactly two named tests out of 440. A reader who
checked only the unit named after the file would have concluded the opposite, in either direction.

## Three findings that contradict #103 as written

An issue describes a past tree. All three were verified against `1471eda` before anything was built.

1. **The duplication #103 named as root cause is already fixed.** `^MMD`, `^MMP,N` and `~JK` do not appear
   in `FinishingFramedOutput.swift` — `grep -c` returns `0`. They live in `ZPLControlProtocolCoverage.swift`
   and the LabelMac file derives from them, guarded by
   `testNoEmittingSourceRestatesAFinishingLiteral`, which reads the emitting sources as text and runs on
   every host including Linux.
2. **F04 does not follow automatically.** #103 says it does, "since `M3-AC01` and `M3-AC02` are already
   satisfied with current digest-bound records". They have no records at all, and both boxes are unchecked.
   F04 stays pending on both.
3. **`M3-AC04` is not closed by this run.** Ordinary output carrying no reset, calibrate, save, erase or
   firmware command is asserted over the LabelCore control encoders but over nothing that
   `FinishingFramedOutput` assembles. Every component of those bytes comes from a covered source, which is
   an argument from composition rather than an executed test. One added assertion in the framed-output test
   closes it; that is a source change, so it is a separate slice.

## The receipt-replacement rule, used for the first time

#140 wrote the rule into `AGENTS.md` after `M2-AC13`'s fifth receipt made 17 entries against a 16-entry cap
and preflight refused it. This re-seal is the first to follow it:
`docs/validation/M2-RESEAL-AFTER-SEVEN-SLICES-2026-09-20.md` **replaces** the 2026-09-19 receipt in both
records rather than joining it, and names the whole chain by path so nothing becomes unauditable.
`M2-AC13` stays at 13 evidence entries instead of climbing to 14.

Seven merges, one re-seal. Seven re-seals would have been seven slices doing one slice's work, and each
would have staled on the next merge before anyone read it.

## What a green hosted run still does not establish

`M3-AC10` owns observed cut and peel behaviour at level H and stays open; the reference unit has no cutter
and no peeler. `M3-AC07` through `M3-AC09` are level I and need real processes against an installed queue,
which #129 and ADR 0005 say does not exist yet. The five other criteria #103 lists as blocked on this same
run — `M2-AC01`, `M2-AC06`, `M3-AC01`, `M3-AC02`, `M3-AC04` — are deliberately not claimed here. Asserting
five more on the strength of one green run is the shortcut this ledger exists to prevent. They stay in #103.

# First work on the maintainer's Mac, and the re-seal that followed — 2026-09-19

The session moved from a Linux container to the maintainer's Mac (Apple Silicon, macOS 27.0) with the
GC420d attached by USB. That made three things possible that had not been, and corrected one thing that
had been said too strongly. Nothing was printed, installed or authorized, and **no byte was sent to the
printer**.

| PR | Slice | Squashed to |
|---|---|---|
| #127 | USB identity observed read-only; probe; README; `AGENTS.md`; the stranded GUI record | `286b212` |
| #137 | two regression tests salvaged from the GUI session's worktree | `9fe4d48` |
| #138 | `docs/BUILDING.md` | `9aa0a21` |

## What is now known

**The GC420d publishes a USB serial number** — 12 characters, digits and upper-case, not a placeholder —
under the key names #123 reads. Had it not, #123 would have been correct and unblocked nothing. The serial
and every digest of it are recorded nowhere; `scripts/usb_identity_probe.py` never prints one.

**#123's real code path works on real hardware.** An uncommitted throwaway test on #123's branch drove the
real IOKit discovery and the real CryptoKit qualification headlessly: outcome `qualified`, identity
redacted, re-qualification idempotent, and `canInstallQueue` still `false` on identity alone. Before this
that code had only run against an injected registry seam.

**`(EPL)` in the USB product string is a plug-and-play identity string, not a language statement.** The
GC420 lists EPL2 and ZPL II together (R26), and the maintainer reports `lpr -l` prints ZPL correctly. The
real hazard is EPL Line Mode, recorded in `docs/hardware/GC420D.md` and tracked as #136. R47 states which
pages were actually read and which could not be.

## The correction

**There is no install action behind `canInstallQueue`.** Its only consumer is a status icon; `Sources/`
contains no `lpadmin`, `SMAppService`, authorization call or `installQueue`. Earlier notes here and on #89
said identity qualification would make 23 criteria testable. It makes them not structurally impossible;
the installation path itself is unbuilt. Corrected on #89 and #123 and tracked as #129.

## Two things that were nearly lost

Both surfaced only because each target was inspected before being deleted during local cleanup.

The 2026-09-18 GUI session's validation record had sat untracked in a detached worktree for a day. It is
committed verbatim with a dated addendum that says which of its two contradictory statements about the
printer stands and gives the disposition of every observation.

That worktree also held two tests the GUI session wrote with no toolchain and never compiled. One pins
something `main` lacked: an edit binding captured before a focus-only commit must still be valid for a real
edit afterwards. Both pass on `main` and both fail with the no-op guard removed. A third worktree's
detached HEAD was the only reference to 159 commits; `archive/swift-cache-35bb92f` preserves them.

## Re-seal

`M2-AC04` and `M2-AC13` re-bound to the tip of `main` after #127, #137 and #138. 33 of 33 cited paths
re-hashed and matching, so `sourceSHA` is the only field that moved. #138 was landed before this re-seal
deliberately: a build guide under `docs/` is a source path and would have staled it within minutes. See
[2026-09-19 re-seal](validation/M2-RESEAL-AFTER-USB-BINDING-AND-BUILD-GUIDE-2026-09-19.md).

**The re-seal procedure changed, because it had to.** The ledger bounds each record's reference lists at 16
entries, and every re-seal so far appended its own receipt to both records. `M2-AC13` holds 12 entries of
real evidence, so its fifth receipt was its 17th entry and preflight refused it. A record now cites **only
the latest receipt**, which names the chain of earlier ones. The cap was not raised: it is a deliberate
bound, raising it only postpones the same failure, and it would be a `scripts/` change that stales the
ledger. No evidence of either criterion was removed — a receipt records that a rebind was safe, not that a
criterion holds — and the four earlier receipts stay in the repository, manifest-covered and named. The
next agent should replace the cited receipt, never append one; `AGENTS.md` should say so at its next edit.

Not held for #123. That PR waits on a reattachment check needing a person at the printer (#128), and a
stale `main` should not wait indefinitely on a held pull request. Merging it owes one further re-seal;
#134 stays open for that.

## Open, by what blocks it

- **Hands on the printer:** #128 (reattachment stability, gates #123), #136 (Line Mode), #90.
- **A supervised GUI session:** #133 (the #118 fixes have never been seen on screen), #119, #80.
- **A maintainer decision:** #130 (eleven checked boxes with no record), #101 and #93 (security review).
- **Nothing — buildable now:** #129 (design the install path), #131, #132, #135, and #103's evidence slice.

# Manifest scope decided, and the first re-seal under enforcement — 2026-09-19

`MANIFEST.sha256` is now whole-tree and enforced. ADR 0004's recommended option 1 was taken in the
staging it prescribes: `--enforce-covered` first, which changed no build outcome because all three of
its failure counts already read zero, then the 164-entry backfill and `--enforce-coverage`. Coverage
went from 356 of 521 tracked files to 521 of 522, the one uncovered path being `MANIFEST.sha256`
itself. Issue #87 is answered: [2026-09-19 whole-tree manifest](validation/M6-MANIFEST-WHOLE-TREE-2026-09-19.md).

Option 1 rather than the alternatives because the ADR's own measurements rule them out, not because
whole-tree sounds tidier. The archive-scoped reading is contradicted by the file's history — coverage
began at exact parity, 280 entries over 281 tracked files, and held within one entry for twenty
commits until `56fdc7b` added 116 tracked files with zero entries and nothing resumed it. Retiring it
is incoherent while `source_is_unchanged` reads the manifest directly and the ledger binds 31 files
rather than 521.

## The cost is real, and the helper is why it is payable

Option 1 makes every PR touching a covered file refresh the manifest, which at whole-tree coverage is
nearly every PR. That cost demonstrated itself immediately: enabling the gate edited `ci.yml`, which
is covered, and the gate failed *that very commit* on its own stale digest.

`scripts/refresh_manifest.py` pays it in one command, and shipping it with the gate rather than after
it was the point. It imports every path rule, size cap and `O_NOFOLLOW` defence from `manifest_audit`
instead of restating them, so the reading and writing halves cannot drift apart — the same failure
mode #122 fixed in the ZPL literals, applied before it could happen. It never removes an entry,
because widening is permitted and shrinking is corrupted integrity metadata, and it leaves an absent
or unreadable file at its recorded digest rather than rewriting it to a placeholder, which would turn
an integrity failure into a clean build.

The first evidence slice written under the new regime — the re-seal below — is the test of that. It
adds one validation document and edits four covered files; under the old regime that meant
hand-hashing five paths and hoping. Here it was `git add -A && refresh_manifest.py --backfill`, which
reported exactly what it changed, and both gates passed first time.

One sharp edge, now in `CONTRIBUTING.md`: `--backfill` reads the git index, not the working tree, so
a new file must be staged before the refresh can see it. An unstaged validation document is silently
uncovered and the *coverage gate* fails the build rather than the refresh — the right order, but only
obvious once.

## What whole-tree coverage does not buy

Carried forward from the ADR because it bears on how much to value this: coverage is an **integrity**
control, not a **currency** control. `source_is_unchanged` decides currency from the diff, so a change
to a previously uncovered Swift source already invalidated every record exactly as a covered one did.
What this adds is that one command now answers "has any tracked byte changed without being recorded".
It does not tighten acceptance enforcement, and claiming otherwise would overstate it.

## Re-seal

`M2-AC04` and `M2-AC13` re-bound to `87cbd247161f30b51a05c59047a4bd4fbd4690b4`. Eleventh and twelfth
instances of the sequencing rule. 31 of 31 cited paths re-hashed and matching; #125 touched none of
them, so `sourceSHA` is the only field that moved. The manifest backfill itself invalidated nothing —
it is an exempt path and a widening refresh, which `manifest_describes_tree` explicitly permits.

## Owed next

PR #123, USB identity qualification for issue #89, remains **open and deliberately held** for
maintainer review. It is green with a clean Codex security review at `cb732c1`, and moving queue
installation from structurally impossible to possible is a risk-posture decision rather than a
code-correctness one. Merging it owes a thirteenth re-seal, which costs nothing.

The question that decides whether #123 unblocks anything in practice is still unanswered and still
cheap: **whether a GC420d publishes a USB serial number at all is unobserved.** If it publishes none,
the correct output is `serialNumberAbsent` and installation stays blocked — the design working, with
23 criteria shut behind a different wall.

# Three parallel tranches, two merged, one held — 2026-09-19

Three isolated worktrees branched from `eb70ca7`, one branch and one PR each, no shared source file
between any two. `MANIFEST.sha256` was the only file all three touched and it merged without conflict.

| PR | Slice | Squashed to | Hosted macos-26 |
|---|---|---|---|
| #121 | schema-v3 worker ticket rejection paths | `dbf66ff` | LabelCore 327 / LabelMac 417 |
| #122 | one authoritative ZPL finishing literal table | `ab41094` | LabelCore 328 / LabelMac 415 |
| #123 | USB identity qualification (#89) | **held, open** | LabelCore 338 / LabelMac 428 |

All debug and release, 0 failures. #123 is deliberately held for maintainer review: it is green with a
clean Codex security review, but it moves queue installation from structurally impossible to possible,
which is a risk-posture decision rather than a code-correctness one.

## Two issues were closed by measurement rather than by work

**#104 was already satisfied** and is closed. The dither test iterates the exact widths it named,
`MonochromeConversion.swift` is bound to the M2-AC04 record, and the box is checked. Nothing was built.

**#93 gap 1 was three-quarters stale.** It says four things are untested; three of them were covered by
`29b3fb3` (#95), which merged at 16:23 UTC on 2026-09-18, after the issue was filed at 09:45 UTC, and
nobody updated the issue. Only the negative cases were genuinely missing, and #121 built only those.
The lesson generalises: an issue describing a gap is a claim about a past tree, and the tree moves.

## #103's drift turned out to be benign, and saying so was the finding

The issue suspects the two finishing-mapping sites had diverged. They had not. Site by site, every
literal either route emits was already in the coverage rows, and both differences are deliberate:
`^MMC` alone schedules no cutting policy so the offline route emits no trigger, and the offline route
has no prepeel fact so it cannot select `^MMP,N`. **No emitted byte changed** in #122 — verified case
by case against the previous hardcoded switch.

What #103 actually names is an *evidence*-coverage drift: the production literals live in LabelMac,
which does not build on Linux, so nothing executed could catch a regression in them. The fix is the
test that closes it — `testNoEmittingSourceRestatesAFinishingLiteral` reads the five emitting sources
*including the LabelMac one* and fails naming file, line and literal on a restatement. That is a
Linux-executable test pinning a LabelMac source invariant, which is the shape this repository needs
more of. It was proven to bite by restoring a hardcoded `^MMD` and observing the named failure.

The unification deliberately did **not** merge the two routes: `offlineInspection` can never return
the delayed-cut literals and `framedMode` can never return `^MMC`. Merging them would have been a real
bug wearing the shape of a cleanup.

## `--gate-stale`: recommend keeping it off the required check

The prerequisite is met again — `--gate-stale` exits 0 on this tree. The recommendation is still not to
enable it on `push`, on principle rather than preference.

A required per-PR check should answer *"is this change safe to merge?"*. Staleness is not a property of
the change; it is a property of the repository's bookkeeping at that instant, created by the sequencing
rule itself. A source slice cannot avoid staling records, because the rule forbids re-sealing in the
same commit. Gating would fail PRs for a condition their authors are forbidden from fixing, and would
make a red `main` routine: ten merges today each opened that window, some for hours. A check that is
red as a matter of course teaches reviewers to ignore it.

What the gate is good for is a re-seal that is *forgotten* — a periodic question, not a per-commit one,
answerable by a scheduled non-required run without blocking anyone. Instances one through ten were each
predicted in the source PR and then closed, so nothing has been forgotten yet.

## Owed next

Merging #123 will stale `M2-AC04` and `M2-AC13` again and owe an eleventh re-seal. #87's manifest
backfill (160 of 516 tracked files uncovered) remains the open maintainer decision in
`docs/adr/0004-manifest-integrity-scope.md`; ADR 0004 recommends option 1, staged.

The open question that decides whether #89 is actually unblocked: **whether a GC420d publishes a USB
serial number at all is unobserved.** If it publishes none, #123's correct output is
`serialNumberAbsent` and installation stays blocked — the design working, and the 23 criteria shut
behind a different wall. One command on a Mac with the printer attached settles it.

# Re-seal M2 after the editor and CI slices — 2026-09-19

Records bind source `201ab1cd93b6e32f02f14e516268c86b6931c534`, the tip of `main`. This slice touches
only the paths `source_is_unchanged` exempts, so the binding survives squash merge.

No new claim. `M2-AC04` and `M2-AC13` are re-bound after five merges changed non-exempt paths:
`#111` and `#114` and `#117` (`.github/`, `scripts/`), `#112`/`#113`/`#115` and `#118` (`Packages/`).
The seventh and eighth instances of the sequencing rule. Measured on `main` at `201ab1c` before this
slice, both read checked, digest-valid, **not** current, at the prescribed level — verdict
`stale-source`. Neither was ever digest-invalid or below its level; only currency lapsed.

This is a rebind, not a re-verification, and the distinction matters. All 27 cited implementation and
evidence paths across the two records were re-hashed at `201ab1c` and **27 of 27 match**: none of the
five merges touched a cited path. `#117` changed `scripts/check_repo.py` and
`scripts/tests/test_preflight.py` while `M2-AC13` cites a disjoint set of `scripts/` files, and `#118`
changed `Packages/LabelMac/` while both records cite `Packages/LabelCore/` only. `sourceSHA` is the
only field that moved. A re-seal that quietly re-hashed a changed implementation file would be
promoting a new claim under an old one, so the check is recorded rather than assumed. See
[2026-09-19 re-seal after editor and CI slices](validation/M2-RESEAL-AFTER-EDITOR-AND-CI-2026-09-19.md).

`evidence_currency.py --gate-stale` now exits 0 on this tree: **no stale record remains**. That was
the condition recorded as the prerequisite for enabling the gate on `push`, and it is met. Enabling
it is still a separate maintainer decision and this slice does not change the workflow — the
open question in `docs/TRACEABILITY.md` stands, but it can now be taken without turning `main` red
on arrival, which was the whole reason it was deferred.

Unchanged by this slice: the eleven checked rows carrying no ledger record at all, including the
level-I `M2-AC12`, are still reported and still uncorrected. GUI, installed scheduler, administrator,
USB, printer and every release gate remain NOT RUN.

# Four parallel workstreams, four merged PRs — 2026-09-19

Four isolated worktrees branched from `c3bbc5c`, one branch and one PR each, no shared source file
between any two. Every branch was merged forward onto `c3bbc5c` and re-gated at the merged head.
`git merge-tree` predicted all four mergeable with `main` and pairwise mergeable with each other, and
the squash merges confirmed it: the file-ownership split held, and the only conflict in the batch was
the expected `MANIFEST.sha256` collision between #114 and this reconciliation, resolved by re-hashing
the merged files rather than choosing a side.

All four were merged on the maintainer's explicit authorization, relayed through a supervised local
session and scoped to #112–#116. No branch protection was bypassed, nothing was published, and
repository visibility is unchanged.

**No acceptance ID advances in any of the four, and no evidence level is claimed.** None of them
touches `docs/ACCEPTANCE-EVIDENCE.json` or a milestone `ACCEPTANCE.md`. GUI, installed scheduler,
administrator, USB, printer and release remain NOT RUN throughout.

| PR | Slice | Branch | Reviewed head | Hosted CI | Squashed to |
|---|---|---|---|---|---|
| #112 | finishing preview budget (closes #97) | `codex/m3-finishing-preview-budget` | `cfea939` | passed | `3324241` |
| #113 | typed finishing admission | `codex/m3-finishing-admission` | `7d2ed1c` | passed | `f5f5a8f` |
| #114 | evidence currency diagnostics | `codex/m6-evidence-currency` | `28b55ad` | passed | `e180f13` |
| #115 | inert delivery provider | `codex/m3-accepted-finishing-provider` | `7426eca` | passed | `c940d1e` |

## What each slice does

**#112** removes three of the four accepted-job loads `finishing-preview` performed, and replaces two
uncoordinated sixty-second clocks with one `FinishingDeadline` governing inspection, preparation and
export. A verified `ValidatedAcceptedFinishingContext` is threaded from inspection into preparation,
so the accepted record is loaded once and worker analyses drop from five to two. The catalog-identity
check before and after inspection is preserved; cancellation, timeout, uncertain publication and the
replay veto are unchanged. One disclosed behaviour change: a mid-preview mutation is no longer caught
by a later reopen. That is net favourable — four independent reads could each observe different bytes,
so the export was not necessarily built from the bytes that were inspected.

**#113** adds `ResolvedFinishingJobTicket`, where one validation path serves both construction and
record loading, so a stored record cannot enter through weaker checks than an accepted job. Ordinary
admission is deliberately not widened: profile 8 still fails `VirtualQueueDefinition` with
`invalidDefaults` and `ResolvedJobTicket` with `invalidReference`. Unevidenced pitch fails rather than
defaulting, and a GC420d profile requires the model-documented 8 dots/mm, so nominal `203/25.4` is
rejected rather than substituted. Coverage was proven by mutation: three guards were each removed and
byte-restored, producing one focused failure apiece.

**#114** separates four things the report previously conflated — checked checkbox, digest-valid record,
current source, and prescribed evidence level — and adds two read-only CI diagnostics. Measured on
`main` at `c3bbc5c`: **13 checked boxes, 2 digest-valid records, 0 current, 0 qualified**, and eleven
of the thirteen carry no ledger record at all, including `M2-AC12`, which is a level-I row. Those
eleven are reported, not corrected; fixing them is a maintainer call. `STALE-SOURCE` reports but does
not gate, because a source slice necessarily stales every record and gating it would make deleting
records the cheapest path to green.

**#115** adds a bounded inert delivery provider that holds both the artifact and physical-device
leases across every wait, revalidating ownership after each file and each status read, with distinct
terminal states for success, cancellation, timeout, partial transmission and ambiguous publication.
`establishesPhysicalCompletion` is a hard `false` for every case and `authorizesBoundedRetry` is true
only for a proven pre-attempt refusal. Durable records survive restart-like cold reopen; absence of a
record is observation only, never retry authorization.

## The Linux boundary, restated because it shaped the work

`LabelMac` declares `platforms: [.macOS("26.0")]` and imports CryptoKit, Darwin and CoreGraphics, so
it cannot be compiled on the Linux host these slices were written on: `swift build` exits 1 with
`no such module 'CryptoKit'`. #112 and #115 were therefore written blind and their hosted `macos-26`
run was their first compilation. #113 and #114 are portable and were actually executed locally.

Hosted `macos-26` arm64 results, debug and release, at each PR head: #112 `ae48672` LabelCore 313 /
LabelMac 403, #115 `5e71410` LabelCore 313 / LabelMac 400, both 0 failures. #113 `2555182` and #114
`b3f7b5a` also passed the same job. Locally on Linux: LabelCore 325 tests at #113 (313 before, 12
added), 144 Python tests at #114 (108 before, 36 added).

That boundary produced exactly one real failure, on #115, and it is worth recording because the
diagnostic was misleading. Two call sites passed a step observer as an unlabeled trailing closure:

```swift
ObservingProvider(inner) { index, ownership in ... }
```

Under SE-0286 an unlabeled trailing closure matches by scanning forward from the first unfilled
parameter, so it bound to `beforePrepare` (one argument) rather than `beforeStep` (two). With that
closure failing to type-check, `index` was inferred as `FinishingDeviceOwnership`, which is why the
same job also reported `==` requiring `FinishingDeviceOwnership: BinaryInteger`, and why `.uncertain`,
`.cancelledAfterAttempt` and `.ownershipLost` each read as `type 'Equatable' has no member`. All of
those members exist. They resolved against a broken contextual type, not a missing one. The fix is two
explicit `beforeStep:` labels; no source file changed and no assertion was relaxed, skipped or removed.

The general lesson for the next agent: a wall of LabelMac type errors from hosted CI is usually one
mismatch and a cascade. Find the first error in source order and fix that before believing any of the
others.

## Manifest scope, and the drift this batch found

Merging #111 changed `ci.yml`, `HANDOFF.md` and `PROGRESS.json` — all three already covered by
`MANIFEST.sha256` — without refreshing their digests. #114's new `manifest_audit.py` caught them as
`STALE-DIGEST` on the merged result, and they are refreshed there, so the audit reports 0 stale,
0 absent, 0 untracked over 356 covered files. That is a refresh of entries the manifest already
carries, not a widening of scope: the 143 omitted paths stay omitted, because what the manifest is
*for* is the maintainer decision recorded in `docs/adr/0004-manifest-integrity-scope.md`. Refs #87.

## Next

`#111` staled `M2-AC04` and `M2-AC13` (`.github/` is not an exempt path), and `#114` has now staled
them again (`scripts/` is not either) — the fifth and sixth instances of the sequencing rule recorded
above. Both are now stale against merged `main`, so the re-seal slice is owed immediately rather than
conditionally. `--gate-stale` stays off until that re-seal lands and `evidence_currency.py --gate-stale`
is observed exiting 0 on `main`; enabling it before then would make the gate red on arrival, which is
the outcome the flag was scoped to avoid.

Still unobserved and unchanged by this batch: real scheduler fidelity, installed queue management,
privileged authorization, GUI and accessibility, USB transport, physical output, and every release
gate. Issue #80 Part B still needs a human at a Mac.

# CI-tested macOS artifact — 2026-09-19

The macOS job now packages the exact local-ad-hoc setup app produced and verified by `scripts/build-local-app.sh` on successful pushes to `main`. Pull requests still test without publishing a bundle. The artifact carries a SHA-256 checksum and source/signature/scope metadata, retains for three days, and does not claim installation, scheduler, GUI, Gatekeeper or printer validation. See [CI artifact evidence](validation/M0-CI-MACOS-ARTIFACT-2026-09-19.md). That upload is now confirmed: the `main`-push run `35418621252` at `c3bbc5c` uploaded `label-printer-driver-setup-c3bbc5c...` at 3469450 bytes, expiring after the specified three days, and the preceding pull-request run published nothing. Confirming the upload path closes that qualifier and nothing else -- the bundle establishes no installation, Gatekeeper, scheduler, GUI, USB or printer qualification, all of which remain NOT RUN.

# Re-seal after the report-deadline change — 2026-09-19

Records bind source `9527188af32226ab1f2117ed2d332980d4db8e0f`, the tip of `main`, on
`claude/determined-sagan-frse18`. This slice touches only the paths `source_is_unchanged` exempts, so
the binding survives squash merge.

No new claim. `M2-AC04` and `M2-AC13` are re-bound after #109 changed
`scripts/traceability_report.py`, which is not an exempt path. Measured on `main` at `9527188` before
this slice:

```
criteria: []
   M2-AC04 valid True current False
   M2-AC13 valid True current False
```

`valid` stayed true because neither record cites a file #109 touched — only the currency rule tripped.
Worth keeping that distinction: the records were never wrong, they simply stopped vouching for a tree
they had not seen. **The report now reads 0 of 21 requirements and 2 criteria again**, with distinct
pending acceptance IDs at 80 of 82 mapped.

## Third time, so it is the rule now

Evidence cannot land with the source it describes, and cannot survive source landing after it:

- A record written in the same commit as its source cannot bind that commit, because a squash merge
  does not descend from a branch commit.
- A record bound to an earlier commit stops being **current** the moment any non-exempt path changes,
  and stops being **valid** if the changed file is one it cites.

So every source slice is followed by an evidence slice against the merged result, and the report dips
in between. That dip is the ledger correctly declining to vouch for bytes it has not seen. The
instances so far: #105 → #106, and now #109 → this. Each dip was predicted in the source PR's own
description and then measured on `main` rather than assumed.

**This is worth mechanising.** A check that fails when `main` carries a record whose `currentSource` is
false would turn a silent dip into a visible one — the report already computes exactly that field, so
the check is a few lines over its output. Not added here, because it would itself be a `scripts/`
change needing its own re-seal; it belongs in its own pair.

Changed requirements: none. `F06` still needs `M2-AC02`, `M2-AC03`, `M2-AC05`, `M2-AC11` and
`M6-AC05`; `F20` still needs `M0-AC11`, `M3-AC13`, `M4-AC13` and `M6-AC13`.

Tests actually run at the bound commit. Linux x86_64, Swift 6.1.2:
`python3 scripts/run-accelerator-checks.py` passed end to end — 313 LabelCore tests, 0 failures; 132
cross-language ZPL/PBM/analytic round-trips; 180 independent ASCII compression round-trips; 12
encoding-benchmark CLI cases; 15 inert CUPS ABI, 14 inert filter ABI and 1 filter-to-discard pipeline
case. `python3 -m unittest discover -s scripts/tests`, 108 tests, OK — three more than before #109,
which are its own regressions, so this run exercises the changed reporting path as well as the
records' evidence. `check_repo.py` passed. Both records report no unbound implementation owner under
the mechanical audit.

What this does not establish. Linux, evidence level A, two criteria out of ninety. Everything
asserting what the product emits, accepts or refuses still has an enforcement site in LabelMac and
cannot be closed from here. Core Graphics, LabelMac, macOS printing, the scheduler, signing, USB, the
GUI and any GC420d behaviour remain NOT RUN.

## State of the repository after this slice

Every open thread that can be closed from Linux is closed. `main` carries the whole implementation:
the `codex/*` branches are stale history, not work in progress — every `Packages/` file on each of
them already exists on `main`, and diffing `main` → branch is overwhelmingly deletions.

The next step is not another Linux slice. It is **#103**: one `macos-26` run of
`bash scripts/host-preflight.sh` then `bash scripts/ci-swift.sh` unblocks eleven criteria at once,
including all three `F04` needs, and is Phase A of
`docs/validation/GC420D-TAHOE-FIRST-RUN.md` with no device attached. Phases B–D need explicit consent
naming the GC420d and a finite label budget; the plan proposes three labels maximum for the first
smoke test.

Blockers: #103 is the gate for most of the ledger. #89, #80 and #90 remain the gates for GUI,
installed and physical evidence. #101 and #93 gap 2 need human security review.

# One shared deadline for the traceability report — 2026-09-19

Source at `main` `872adb3`, on `claude/determined-sagan-frse18`. Closes #91, refs #87.

**This change is not originally mine.** It was written in another session as #107 on
`claude/funny-gauss-9euxrr`, which was closed unmerged because it forked at `78acd9b` and went
`mergeable_state: dirty` against `HANDOFF.md`, `PROGRESS.json` and `MANIFEST.sha256` after #102 and
#105 rewrote them. The two script files it changes are byte-identical between `78acd9b` and `main`, so
they port cleanly; only the bookkeeping conflicted, and that is rewritten here rather than merged.

`manifest_describes_tree` hashed every manifest entry in its own `git cat-file blob` subprocess with an
independent 30-second timeout. A valid manifest may hold `MAXIMUM_MANIFEST_ENTRIES` (4096) entries, and
`source_is_unchanged` runs once per evidence record bound to a distinct ancestor, each walking a full
manifest — so the walk was bounded at 4096 × 30s ≈ 34 hours per revision, inside a `build_report`
budget of 60 seconds whose `check_budget()` was consulted only *between* its own calls, never during
the loop that could outlast it by three orders of magnitude. The practical failure is a manifest-only
change timing out CI instead of producing the bounded rejection the exemption exists to fail closed
with.

A `Deadline` now carries one wall-clock budget for a whole report. `timeout(ceiling)` returns the
smaller of the call's own ceiling and what is actually left, or `None` once spent, so no subprocess can
outlive the report that started it. It threads through `build_report` → `source_matches` →
`source_is_unchanged` → `manifest_describes_tree` → `manifest_entries`, and is drawn once per hashed
entry inside the loop. Exhausting it returns `False`, never `True`: a manifest too large to verify in
the remaining budget **denies** the exemption rather than inheriting it.

**Verified rather than taken on trust.** The port was validated in a throwaway worktree at `main`
before being committed here: 108 Python tests pass (105 before, three added), `check_repo.py` passes,
and the report keeps its shape at 21 requirements and 90 acceptance rows. The original slice claimed
its regression catches the defect; that was checked independently by restoring the per-entry
`timeout=30` in the hash loop, which fails
`test_manifest_verification_is_bounded_by_the_shared_report_budget` with `AssertionError: 5 != 3` —
the advertised failure, on the specific loop the change bounds.

One observation from the original slice is now out of date and should not be carried forward: it
reported 31 of 347 `MANIFEST.sha256` entries with digests not matching their content at `78acd9b`.
Measured on `main` at `872adb3`, all **347 entries match**. The re-sealing in #102, #105 and #106 fixed
that drift.

## This stales both records, and that is expected

`scripts/` is not among the paths `source_is_unchanged` exempts, so landing this invalidates `M2-AC04`
and `M2-AC13` — the report will read 0 criteria on `main` until they are re-bound. Third instance of
the sequencing rule already recorded here: evidence follows source, in its own slice against the merged
result. The re-seal is the next commit after this one, not part of it.

Changed requirements: none. No acceptance or requirement ID advances — this is a robustness bound on a
read-only reporting script, not evidence for any criterion.

Tests actually run. Linux x86_64, Python 3: `python3 -m unittest discover -s scripts/tests`, 108 pass,
0 failures; `python3 scripts/check_repo.py` passed; `python3 scripts/traceability_report.py` exit 0
with unchanged shape. Swift suites are unaffected — neither changed file is Swift, and neither is in
`MANIFEST.sha256`.

What this does not establish. Read-only reporting only. `traceability_report.py` inspects git objects
and repository files; it writes nothing, takes no privilege and performs no device or network I/O.
Nothing here approaches macOS integration, GUI, installation, scheduler, hardware or release, all of
which remain NOT RUN.

Blockers: #103 remains the gate for eleven criteria including all three `F04` needs. #89, #80 and #90
remain the gates for GUI, installed and physical evidence. #101 and #93 gap 2 need human security
review.

# M2-AC04 recorded and M2-AC13 re-sealed — 2026-09-19

Records bind source `8ab3429d4bd96db326cdd0ddaed44229f30c8100`, the tip of `main`, on
`claude/determined-sagan-frse18`. This slice touches only the paths `source_is_unchanged` exempts, so
the binding survives squash merge.

This is the evidence half of #104, and it exists as its own slice for a structural reason worth keeping.
#105 added the ordered-dither vectors at `M2-AC04`'s named widths, which is a LabelCore source change,
and that same change invalidated `M2-AC13`: the record cites `MonochromeBitmapTests.swift`, so both its
digest and its currency broke. Measured on `main` immediately after #105 merged, the report read **0
criteria**, with `M2-AC13` at `referencesValid: false, currentSource: false` — exactly what #105
predicted in its own description.

**The report now reads 0 of 21 requirements and 2 criteria** — `M2-AC04` and `M2-AC13` — with distinct
pending acceptance IDs at 80 of 82 mapped. `M2-AC04` is newly declared complete; `M2-AC13` is the same
claim re-bound to the new base.

`M2-AC04` binds all three layout owners: `BitmapLayout` for stride, `MonochromeBitmap` for the
tail-padding guard and the threshold packer, `MonochromeConversion` for the dither packer. Its coverage
was proven by mutation before the record was written — replacing
`packed[y * layout.bytesPerRow + x / 8]` with `packed[y * layout.bytesPerRow]`, identical for any width
up to 8, leaves all three pre-existing dither tests green and fails both new ones across 41 assertions.

`MonochromeConversion` is now bound to `M2-AC13` as well. The previous slice deliberately left it
unbound, because binding the dither branch would have imported an untested path into a record that did
not depend on it. #105 closed that gap — 813 dots is covered directly — so the exemption no longer
applies and the residue in the mechanical audit is gone. Both records now report no unbound owner.

## The sequencing rule this pair establishes

Evidence cannot land with the source it describes, and cannot survive source landing after it:

- A record written in the same commit as its source cannot be bound to that commit, because a squash
  merge does not descend from a branch commit — the ancestry check fails on `main`.
- A record bound to an earlier commit stops being current the moment any non-exempt path changes, and
  stops being valid if the changed file is one it cites.

So **every source change is followed by an evidence slice against the merged result**, and the report
dips in between. That dip is not a regression to be hidden; it is the ledger correctly declining to
vouch for bytes it has not seen. Worth considering as a CI check of its own: a re-seal reminder when
`main` carries records whose `currentSource` is false.

Changed requirements: none. `F06` still needs `M2-AC02`, `M2-AC03`, `M2-AC05`, `M2-AC11` and `M6-AC05`;
`F20` still needs `M0-AC11`, `M3-AC13`, `M4-AC13` and `M6-AC13`.

Tests actually run. Linux x86_64, Swift 6.1.2, at the bound commit:
`python3 scripts/run-accelerator-checks.py` passed end to end — 313 LabelCore tests, 0 failures,
`MonochromeBitmapTests` at 19; 132 cross-language ZPL/PBM/analytic round-trips; 180 independent ASCII
compression round-trips; 12 encoding-benchmark CLI cases; 15 inert CUPS ABI, 14 inert filter ABI and 1
filter-to-discard pipeline case. `check_repo.py` and the 105 Python tests pass.

What this does not establish. Linux, evidence level A. `QuartzPDFToMonochrome` is how the dither packer
is reached for a real page on macOS, and it is not covered here. Nothing in this slice touches the
eleven criteria waiting on #103. Core Graphics, LabelMac, macOS printing, the scheduler, signing, USB,
the GUI and any GC420d behaviour remain NOT RUN.

Blockers: #103 remains the gate for most of the ledger — one `macos-26` run unblocks eleven criteria
including all three `F04` needs. #89, #80 and #90 remain the gates for GUI, installed and physical
evidence. #101 and #93 gap 2 need human security review.

# Ordered-dither adversarial-width vectors — 2026-09-19

Source at `main` `067672b`, on `claude/determined-sagan-frse18`.

#104. `M2-AC04` names widths 1, 7, 8, 9, 811, 812 and 813 for the one-bit layout, and
`MonochromeConversion`'s `photographicOrderedDither4x4` branch packs rows itself rather than delegating
to `MonochromeBitmap.threshold`, yet it was exercised only at widths 2 and 4. This slice adds the
vectors. It does **not** re-check the criterion; see the currency note below for why that has to be a
separate commit on a later base.

Two tests, both in `MonochromeBitmapTests`:

`testPhotographicDitherAdversarialWidths` covers each named width at height 5, so `y & 3` wraps past
the four-row screen. Pure black is below every Bayer threshold (the lowest is 8) and pure white above
every one (the highest is 248), which pins stride, MSB-first placement and the white tail without
re-deriving the screen. A third vector blacks only the first and last column, so a packer shifting from
the wrong end returns indices mirrored within their byte.

`testPhotographicDitherScreenPhaseHoldsAcrossByteBoundaries` uses uniform mid gray at 813 dots. Row 0
ranks columns by `x & 3` as 0, 8, 2, 10, so 128 is black exactly where the rank is at least 8 — the odd
columns — across the whole row. That pins the screen phase against the column index rather than the
byte offset.

Both decode set bits MSB-first and compare against an independently computed column set, rather than
asserting bytes the implementation could agree with by construction.

**The coverage claim is proven by mutation, not asserted.** Replacing
`packed[y * layout.bytesPerRow + x / 8]` with `packed[y * layout.bytesPerRow]` — always the row's first
byte, identical for any width up to 8 — leaves all three pre-existing dither tests green and fails both
new ones, 41 assertions in total. An LSB-first shift is also caught, though that one
`MonochromeBitmap.init` already rejected through its tail-padding guard.

## Currency note: a source change invalidates every record until it is re-sealed

`source_is_unchanged` treats any diff outside evidence metadata, `docs/validation/*.md`,
`docs/milestones/*/ACCEPTANCE.md` and `MANIFEST.sha256` as a source change. `M2-AC13` binds
`78acd9b`, and this slice adds a LabelCore test file, so once it lands the diff from `78acd9b` to `main`
touches a non-exempt path and that record stops being current. **The report will read 0 criteria on
`main` after this merges, down from 1, because a test was added.**

That is a property of the ledger design rather than a defect in this change, and it is worth stating
because it constrains how every future slice is sequenced: records cannot be written in the same commit
as the source they describe, since a squash merge does not descend from the branch commit, and they
cannot survive a later source change on the same base. Evidence therefore always follows source, in its
own PR against the merged result. The follow-up re-binds `M2-AC13` to this slice's merge commit and adds
the `M2-AC04` record with `MonochromeConversion` bound.

Changed requirements: none. `M2-AC04` stays unchecked and `F06` stays pending; this slice supplies the
missing coverage, not the declaration.

Tests actually run. Linux x86_64, Swift 6.1.2: `python3 scripts/run-accelerator-checks.py` passed end
to end — 313 LabelCore tests, 0 failures; 132 cross-language ZPL/PBM/analytic round-trips; 180
independent ASCII compression round-trips; 12 encoding-benchmark CLI cases; 15 inert CUPS ABI, 14 inert
filter ABI and 1 filter-to-discard pipeline case. `MonochromeBitmapTests` alone is 19 tests, up from
17.

What this does not establish. Linux, evidence level A. The dither packer's behaviour on a real page
still runs through `QuartzPDFToMonochrome` on macOS, which these tests do not reach, and nothing here
touches the eleven criteria waiting on #103. Core Graphics, LabelMac, macOS printing, the scheduler,
signing, USB, the GUI and any GC420d behaviour remain NOT RUN.

Blockers: #103 remains the gate for most of the ledger. #89, #80 and #90 remain the gates for GUI,
installed and physical evidence. #101 and #93 gap 2 need human security review.

# Acceptance evidence bound to executed runs — 2026-09-18

Records bind source `78acd9bde132211e0af9fdba01b9795f5d98d35b`, the tip of `main`. Work happens on
`claude/determined-sagan-frse18`, whose commits change only evidence metadata, validation documents,
milestone checkboxes and the derived manifest — the paths `source_is_unchanged` exempts — so no branch
commit needs to be cited and the binding survives squash merge.

The checkbox view and the evidence ledger disagreed (#86). Twenty criteria were checked in
`docs/milestones/*/ACCEPTANCE.md`, while `docs/ACCEPTANCE-EVIDENCE.json` held four records covering two
IDs, both at stale source SHAs. `traceability_report.py` counts a criterion only when the box is
checked **and** a digest-bound record is current, so the report read 0 of 21 requirements and 0
criteria satisfied. The ledger agreed with nothing.

One record now satisfies its criterion: `M2-AC13`. The report reads **0 of 21 requirements and 1
criterion**, with distinct pending acceptance IDs at 81 of 82 mapped.

Nine declarations that were checked before this slice are now unchecked, because the evidence does not
support them: `M3-AC13`, `M3-AC03`, `M3-AC04`, `M2-AC05`, `M2-AC01`, `M2-AC04`, `M2-AC06`, `M3-AC01`
and `M3-AC02`.

**The ledger got much smaller, and that is the finding, not a failure of the slice.** A ledger that
overstates is worse than an empty one, because the overstatement is invisible until something depends
on it. Ten review rounds took this from a claimed satisfied requirement and ten records down to one
record — every step of the way by checking a specific claim against the specific source that
implements it.

## The rule, and what it turned out to mean

Ten rounds converged on one sentence:

> **A criterion is only as bound as its least-covered implementation site.**

Applied honestly on Linux, that rule has a consequence worth stating plainly, because it shapes every
future batch: **only criteria whose every owner is portable can be closed here.** Anything asserting
what the product does — what it emits, what it accepts, what it refuses — has an enforcement site in
LabelMac, which cannot compile on Linux. `M2-AC13` survives precisely because it is a statement about
arithmetic rather than behaviour.

Consequences of the same rule, each learned from a specific finding: a digest proves which source is
present, not that it passed. A whole-package run does not make an unbound file evidence for a
criterion; the binding has to be explicit. A suite that exercises a policy object directly does not
cover the wiring that calls it. And a test that imports a helper does not bind the helper.

## What `M2-AC13` rests on

`python3 scripts/run-accelerator-checks.py` passed end to end on Linux x86_64, Swift 6.1.2, before any
record was written: 311 LabelCore tests with 0 failures; 132 cross-language ZPL/PBM/analytic
round-trips; 180 independent ASCII compression round-trips; 12 encoding-benchmark CLI cases; 15 inert
CUPS ABI, 14 inert filter ABI and 1 filter-to-discard pipeline case. Plus the Python oracle modules and
`check_repo.py`. Recorded in `docs/validation/M2-M3-CITED-SUITE-EXECUTION-2026-09-18.md`.

The record binds every owner of the arithmetic it claims: `PhysicalGeometry` for the inch-to-dot
conversion, `BitmapLayout` for the 102-byte stride and 124338-byte total, `MonochromeBitmap` for tail
padding, `ZPLGraphicEncoder` for the 321/321/321/256 band plan, `docs/reference-target.json` for the
planning data, and `scripts/check_reference_target.py`, which derives the dimensions and enforces the
distinct 832-dot head extent, the unknown gap and liner values and the nominal-DPI separation — most of
the oracle lives there rather than in the JSON. `PhysicalGeometryTests.testGC420dPhysicalPitchOracle`
is the only test driving the implementation from 4×6 inches at 8 dots/mm.

`MonochromeConversion` is deliberately not bound, although the mechanical audit below lists it: the
record's padding claim is enforced by `MonochromeBitmap.init` for both packers, and binding the dither
branch would import #104's coverage gap into a record that does not depend on it.

## Checking the rule mechanically

The rule is only useful if it can be checked rather than asserted, so records are audited by parsing
every top-level type declared in `Packages/LabelCore/Sources/LabelCore`, mapping each to its declaring
file, and listing files a record's cited tests reference but its `implementation` list does not bind.
That found real owners before review did. It over-reports — fixture and context types a test
constructs are not owners of the claim — so its residue is recorded rather than silently dropped.

What it cannot find is the LabelMac half, which is what actually decided this slice. That needs
reading the product path for each criterion and asking where the claim is enforced.

## Why nine were withdrawn

`M3-AC13` requires the reference profile to constrain pitch, and `gc420dUSBReference` carries no
`DotResolution`, no `dotsPerMillimeter` and no native-pitch field, so a caller can pair it with an
arbitrary raster pitch. That is a pre-existing declaration the evidence never supported.

`M2-AC04`'s second site is portable: `MonochromeConversion`'s `photographicOrderedDither4x4` branch
packs rows itself rather than delegating to `MonochromeBitmap.threshold`, and is exercised only at
widths 2 and 4 while the criterion names 1, 7, 8, 9, 811, 812 and 813. `MonochromeBitmap.init`
validates tail padding for both packers, so that much is safe, but MSB-first placement at those widths
is not established for the dither path. Closing it needs new test vectors, which is a LabelCore source
change and therefore a separate PR — this one must touch only the exempt paths. Tracked in #104.

The other seven have a production site in LabelMac. All are tracked in #103; one hosted macOS run
closes them.

| ID | LabelMac site | What it does that no bound test covers |
|---|---|---|
| `M2-AC01` | `QuartzPDFRenderer.geometry(of:)` | intersects crop and media boxes and reads `/UserUnit` and `rotationAngle` before constructing `PDFPageBox`; the portable tests construct `PDFPageBox` directly |
| `M2-AC05` | `WorkerBitmapBinding` | re-encodes the accepted bitmap and requires `diagnosticFormat(bitmap) == output.zpl` before either render parent takes worker output |
| `M2-AC06` | `FinishingRasterPreparation` / `FinishingFramedOutput` | makes the profile-bound `validateRaster` call, then writes the bitmap with a generic `ZPLGraphicEncoder`, bypassing `ZPLPreparedLabelEncoder` |
| `M3-AC01` | `FinishingFramedOutput.prepare` | invokes the capability gate — `qualification.validate` — immediately before selecting and emitting `^MMD`, `^MMP` or `^MMR`; drop the call and an unverified accessory command is emitted with every LabelCore policy test still green |
| `M3-AC02` | `FinishingRasterPreparation.validateControls` | re-resolves the explicit finishing choices against the retained profile and rejects a mismatch; drop it and a queue-level choice can be substituted undetected |
| `M3-AC03` | `FinishingFramedOutput` | emits the production `^MMD`, `^MMP,N` and `~JK` sequences; `FinishingControlQualification` is bounded offline inspection and states it emits no `~JK` |
| `M3-AC04` | `FinishingFramedOutput` | constructs ordinary output for cut, peel and rewind jobs |

`M3-AC01` and `M3-AC02` are the closest calls, and the reasoning is recorded because it could
reasonably have gone the other way. Those two LabelMac sites are *callers* of bound LabelCore policy,
not independent reimplementations of it, unlike `WorkerBitmapBinding` or `FinishingFramedOutput`'s
mode literals. The argument for keeping them was that a caller is wiring, not an implementation of the
claim. It was rejected because both criteria are stated in terms of what the product does — controls
"are not enabled silently", every explicit choice "is range/combination checked" — and both
enforcement points are in code no executed test here reaches.

## Three ordering traps, all hit

`source_is_unchanged` tolerates only evidence metadata, `docs/validation/*.md`,
`docs/milestones/*/ACCEPTANCE.md` and `MANIFEST.sha256`, so records must land in commits touching
nothing else or they invalidate themselves immediately.

1. **Bind an ancestor of wherever the record will be evaluated.** `M3-AC03` was first bound to a branch
   commit, which a squash merge does not descend from, so `merge-base --is-ancestor` would have failed
   and the record would not have counted on `main` at all. Binding the base commit survives any squash.
2. **Regenerate `MANIFEST.sha256` last.** Touching it makes `source_is_unchanged` consult
   `manifest_describes_tree`, which rejects untruthful digests, so refreshing it before a later
   documentation edit invalidates every record it was meant to support.
3. **The ledger's own digests seal last too.** A one-word correction to a validation document after its
   digest was recorded invalidated all five records citing it, and the report silently dropped from
   nine satisfied criteria to four with `referencesValid: false`. The general rule: make every content
   edit, then reseal `docs/ACCEPTANCE-EVIDENCE.json`, then `MANIFEST.sha256`, then re-run the report on
   a clean tree — a dirty workspace reports nothing as current.

Changed requirements: none is satisfied. An earlier revision of this slice claimed F04, which needs
`M3-AC01`, `M3-AC02` and `M3-AC03`; all three are now withdrawn.

Tests actually run. Linux x86_64, Swift 6.1.2, as listed above, at the working tree of this branch,
which differs from the bound `78acd9b` only in documentation — so no Swift or Python source differs.

What this does not establish. Recording evidence is a maintainer declaration with checked references,
which is what the report itself says — not independent semantic verification, and not hardware. A
hosted macOS run is now the single largest gate on this ledger, covering eleven criteria: the seven
above plus `M2-AC02`, `M4-AC02`, `M4-AC04` and `M4-AC07`. `M2-AC12` is level I and needs a named
reference Mac; `M4-AC03`, `M4-AC05`, `M4-AC08`, `M4-AC13` and `M5-AC12` need their mapping derived from
documents naming types since renamed. `M2-AC04` needs new LabelCore test vectors (#104). Hardware and
release criteria remain unrecorded and NOT RUN.

Next step is not another Linux batch. It is #103: one `macos-26` run recorded as a validation document
unblocks eleven criteria at once, including all three F04 needs.

Blockers: #103 is the gate for most of this ledger. #89, #80 and #90 remain the gates for GUI,
installed and physical evidence. #101 and #93 gap 2 need human security review.

# Editable output stock and margins — 2026-09-18

Source `809192f98e4ec478d1d6acbdd7e445b316acc127` on `claude/determined-sagan-frse18`, over `main` `10fd18c`. The slice opened at
`118a8d5`; the six commits after it are admission corrections from review, described below.

The last of checkpoint `eb71a41`. **After this the checkpoint is fully absorbed**: only four files
still differ from it, and each carries an improvement made during this work rather than unlanded
checkpoint content — the extracted `OfflineExtractionWorker.ticketJSON`, the reattached
`recordFailure` doc comment, and the two test suites added in `29b3fb3`.

`WorkflowEditorModel` gains `setOutputStock` and `setOutputMargins`. Both perform every fallible step
— canvas rebuild, draft edit, placement planning — before committing the draft and canvas and
invalidating review, so a rejected edit leaves no partial state. `WorkflowEditorView` grows the
fields that drive them.

`report(_:)` previously assigned `String(describing: error)` straight to user-facing state, which
surfaces arbitrary error text. It now maps editor errors to a fixed localized vocabulary — the same
diagnostic-hygiene change made for `LabelCoreLab` in `2b6131f`. Remaining user-facing strings move to
`String(localized:)`, and `USBRegistryDiscoveryView`'s status messages are wrapped with no wording or
diagnostic content changed.

`WorkflowStockOpeningPolicy` is the one behaviour-widening change here and is flagged for reviewer
attention rather than buried. Opening a saved profile still requires the configured reference stock
by default: the policy defaults to `.configuredReference`, and that path is byte-for-byte the
previous guard. The new `.offlineCandidate` case admits changed stock for explicit offline
correction, and still validates the geometry by constructing a `DotCanvas` from it. Printer and media
qualification remain a separate acceptance boundary that this does not cross.

Changed requirements: M2 imaging-engine and M4 label-extraction gain editable destination geometry
with bounded admission. Neither milestone is declared complete.

Tests actually run. Linux x86_64 Swift 6.1.2: LabelCore 311 tests, 0 failures — unchanged, because no
LabelCore file is touched. `check_repo.py` and 105 Python tests pass. All ten changed files parse and
the `RepoType.member` check passes. The slice adds roughly 300 lines of tests across the editor,
bootstrap, document-opening and accepted-job-store suites.

**What this does not do, stated precisely because the distinction is easy to blur.** Hosted CI
compiles this code and runs the model tests, so the editor's logic is covered. It cannot qualify
rendered interface behaviour — that is GUI acceptance, issue #80 Part B, and it needs a human at a
Mac. Landing the code does not advance that row, and a green CI run on this slice must not be read as
GUI qualification. Installation, scheduler, hardware and release rows are untouched and remain NOT
RUN.

## Admission corrections after `118a8d5`

Six review rounds found nine issues, all on the candidate-stock admission introduced by this slice,
and all traceable to one substitution: the **output stock was used as a surrogate for the extraction
source**, so the probe saw neither region geometry nor rotation while the renderer plans the actual
region. Recording the shape rather than only the fixes, because the first three rounds were spent
patching symptoms before the cause was named.

- `73d1089` — pixel product. `DotCanvas` bounds width, height and packed bytes but not their product.
- `c2dd232` — margin quantization. Margins round to dots independently, so positive physical area can
  still inset the whole canvas.
- `208401b` — region placement. Fixed the cause, but applied it only in `makeModelUsingWorker`.
- `69f6371` — completed it. The derivation is now one shared `QuartzPDFRenderer.admitPlannedLabels`
  used by all three sites, and canvas admission asks `ZPLGraphicEncoder` to band the layout rather
  than repeating its 32,000-dot bound.
- `2fecc63` — admission was point in time, so a later crop could invalidate an already admitted
  canvas. The invariant moved to the `save()` boundary, which is what persists a revision, rather
  than guarding one more mutation.
- `809192f` — that boundary checked placement but not the canvas, so a canvas rebuilt by
  `reloadForCorrection` could still be persisted unrenderable. `save()` now applies both, and the
  reload admits its rebuilt canvas before committing the draft.

CI failed once, on `208401b`, in a test of mine that built a candidate profile it never saved, so
`correctionDraft` threw before the validation under test ran. That scenario is now exercised directly
against the shared admission instead of through store and worker plumbing.

Each scenario was confirmed on Linux before being asserted: 4,800 × 7,200 at 34,560,000 pixels against
a 33,554,432 budget; 0.45 and 0.54mm margins leaving 0.01mm physically but 4 + 4 dots on an 8-dot
canvas; 800 × 40,000 at 32,000,000 pixels throwing `coordinateLimit`; and a 0.1-width letter crop on
1000 × 0.1mm stock where the surrogate probe passes while the real region throws
`placementExceedsLimit`.

Blockers: nothing remains unported from `eb71a41`. Open work is GUI acceptance (#80 Part B), the
redundant-analysis budget issue (#97), and gap 2 of #93, which needs a human security look at
`OfflineConversionTicket.init(jsonData:)` because an explicit `@codex security review` request
reliably starts a code review instead.

# Bounded raw TCP host admission — 2026-09-18

Source `90166cb454e4d4c4d96535e597842ac301224e9d` on `claude/determined-sagan-frse18`, over `main` `2b6131f`.

The last non-GUI work from checkpoint `eb71a41`. It was deliberately kept out of `666c04d`, because
it is a security fix unrelated to the finishing subsystem that slice landed, and bundling it there
would have buried it.

`RawTCPEndpoint` bounded its host by grapheme count, which does not bound memory: a single cluster
may carry arbitrarily many combining marks, so a 253-grapheme host can hold far more than 253 bytes.
The budget now counts UTF-8 bytes, and takes a 254-byte prefix before counting so an oversized input
is rejected without measuring all of it.

Host admission also rejects the URI delimiters `/ @ ? #` and backslash. The field is a bare host, and
accepting user-info, path, query or fragment syntax there invites a host that reads as one
destination and resolves as another. Bare forms including IPv6 literals such as `::1` continue to be
accepted, and every host used anywhere in this repository was checked against the new rule before
porting it: none is affected.

The tests exercise both bounds directly rather than by proxy — a single multi-byte cluster that
exceeds the byte budget while counting as one character, 253 ASCII bytes passing where 254 fail, each
rejected delimiter throwing `invalidHost` while bare hosts round-trip, and the endpoint's reflected
description not containing the host. They also cover late callbacks being unable to revive a settled
send or complete twice.

Changed requirements: M1 printing-integration and M3 printer-controls gain bounded network endpoint
admission. Neither milestone is declared complete.

Tests actually run. Linux x86_64 Swift 6.1.2: LabelCore 311 tests, 0 failures — unchanged, because no
LabelCore file is touched. `check_repo.py` and 105 Python tests pass. Both changed files parse and
the `RepoType.member` check passes.

What Linux did not and cannot establish. Both files are LabelMac, which does not build on Linux, so
hosted macos-26 CI is the only gate that compiles or runs them. **No delivery is exercised against a
real printer by any of this**; the tests bind loopback only. Installed, scheduler and hardware rows
remain NOT RUN.

Blockers: what remains of `eb71a41` is GUI only — `FinishingInspectionView`, `WorkflowEditor`,
`WorkflowEditorBootstrap`, `WorkflowDocumentOpeningModel`, `USBRegistryDiscoveryView` and their
tests, for #80 Part B, which hosted CI cannot qualify. Issues #93 gap 2 and #97 remain open.

# Bounded legacy status fields and consolidated geometry admission — 2026-09-18

Source `61c0a8667673a0dd9ceb801571846b90847a75f3` on `claude/determined-sagan-frse18`, over `main` `666c04d`.

The remaining LabelCore work from checkpoint `eb71a41`. Unlike the three slices before it, every file
here is portable, so it is verified by **running** the tests rather than by hosted CI alone.

`LegacyHostStatusDecoder` bounds the R44 function-settings field to its documented eight-bit range.
The field is discarded, but discarding it must not admit a reply outside the documented grammar.
`LabelCoreLab` replaces `NSError`-with-message-as-domain throws with a typed `LabFailure` carrying a
fixed diagnostic vocabulary, so filesystem failures cannot print caller paths.

`PDFPageBox.init` delegates its finite, positive-extent and corner-overflow admission to
`PDFSourceRect.validated` rather than repeating it inline.

**A correction, because the opposite was believed earlier in this work.** This pair was previously
assessed as a case where the checkpoint would revert `main`'s corner-overflow guard and delete both
guarding tests, and it was skipped on that basis — it was cited as the example that justified strict
per-file diffing over a wholesale copy. The per-file discipline was right and remains right, but this
specific conclusion was wrong. `PDFSourceRect.validated` has been on `main` since #46, performs the
same finite, corner and positivity checks and throws the same errors, and the test diff is a
reordering plus an explanatory comment with no test removed. The guarding tests pass unchanged under
the delegated form, which is checked directly rather than assumed. The general lesson is the mirror
of the one recorded for `^PW` in `03f38af`: "the checkpoint looks dangerous here" is also a hypothesis
to check against the source, not a reason to skip indefinitely.

New coverage worth naming: exact integer identity for ticket queue references at
`9_007_199_254_740_993` and `Int.max`. That is the precision boundary the token-preserving decoding
work exists to protect, and it had no ticket-level test until now.

Changed requirements: M1 printing-integration gains the bounded legacy status field; M2
imaging-engine gains the consolidated geometry admission and the exact-identity ticket coverage.
Neither milestone is declared complete.

Tests actually run. Linux x86_64 Swift 6.1.2: LabelCore 311 tests, 0 failures, in **both debug and
release**, up from 304. `PDFPageGeometryTests` passes its 7 tests under the delegated validator.
`check_repo.py`, 105 Python tests and the offline accelerator suite pass.

What this does not establish. No LabelMac file is touched, so nothing here bears on the macOS app,
and Linux results cannot qualify macOS, GUI, signing, scheduler or hardware behaviour regardless.
Those rows remain NOT RUN.

Blockers: what remains of `eb71a41` is the GUI work for #80 Part B (`FinishingInspectionView`,
`WorkflowEditor`, `WorkflowEditorBootstrap`, `WorkflowDocumentOpeningModel`, `USBRegistryDiscoveryView`
and their tests), which CI cannot qualify, and `RawTCPDelivery`'s host-validation hardening with its
tests, which is a security fix deserving its own slice. Issues #93 gap 2 and #97 remain open.

# Accepted-finishing stores and headless inspection — 2026-09-18

Source `1a4a8a96ea87a09b22ec81f13310d360093a479e` on `claude/determined-sagan-frse18`, over `main` `29b3fb3`.

The accepted-finishing subsystem from checkpoint `eb71a41`, and with it the last non-GUI part of the
LabelMac work tracked in issue #88. Three stores persist accepted finishing state; recovery, prepared
and framed job types carry it through preparation; `InertAcceptedFinishingDelivery` and
`PackedFinishingPreviewExport` produce output without touching a printer.
`FinishingInspectionModel`, `FinishingInspectionCommand` and `FinishingPreviewCommand` land as
headless surfaces wired into `LabelDriverCLI`.

`FinishingInspectionView` is deliberately excluded. It is the only file in the group that imports
SwiftUI and AppKit, CI cannot qualify a GUI surface, and it belongs with the GUI work in #80 Part B.
Splitting there is what let the rest of the group land under evidence CI can actually produce.

Three types gain `RedactedDiagnosticValue` conformance, which is precisely what
`PublicationDiagnosticRedactionTests` needs; that test was excluded from both `7645b26` and `03f38af`
for exactly this missing dependency, and it now lands with it. `PrivateImmutableDirectory` gains an
optional `createIfMissing` and a `notFound` error so a reader can distinguish an absent directory
from a failure, without changing existing call sites.

The scoping method changed after #95, and it is the reason this slice holds together. That slice was
scoped by which files *declare* the new types, which missed `OfflineLayoutWorker` — whose only change
was two call sites — and left `WorkerProtocolJSON`'s layout paths dead until Codex review caught it.
This slice was scoped by which files *reference* the new types. That is how the three
`RedactedDiagnosticValue` conformances and the CLI wiring were found, and how
`FinishingQueueStoreTests`' dependency on the inspection surfaces surfaced before a push rather than
after one.

Changed requirements: M4 label-extraction and M5 product-distribution gain accepted-finishing
persistence, recovery and headless inspection evidence. Neither milestone is declared complete.

Tests actually run. Linux x86_64 Swift 6.1.2: LabelCore 304 tests, 0 failures — unchanged, because no
LabelCore file is touched. `check_repo.py` passed and 105 Python tests passed. All 17 changed files
parse under `swift-frontend -parse`. The `RepoType.member` check passes, and was re-verified
non-vacuous against a seeded defect after fixing a regex that missed single-line enum case lists —
the first run reported two false positives on `FinishingInspectionCommand.Error`, which were a defect
in the check rather than in the code.

What Linux did not and cannot establish. **Every file in this slice is LabelMac, which does not build
on Linux.** Nothing here has been compiled or executed; hosted macos-26 CI is the only gate that will
do either. It also qualifies no GUI, installation, scheduler or hardware behaviour: those rows stay
NOT RUN, and a green run must not be read as promoting them. The inert delivery path and the preview
export touch no printer.

Blockers: `FinishingInspectionView` and the remaining editor work (`WorkflowEditor`,
`WorkflowEditorBootstrap` and their tests) are GUI surfaces for #80 Part B. `RawTCPDelivery`'s host
validation hardening and its tests are an unrelated security fix and should land as their own slice.
Gap 2 of #93 remains open and is recorded there.

# Worker protocol decoding and returned-bitmap binding — 2026-09-18

Source `910044282884441d7400aa1f75c215216a939c3b` on `claude/determined-sagan-frse18`, over `main` `03f38af`.

The LabelMac worker-boundary primitives from checkpoint `eb71a41`, landed together because they are
mutually dependent, and with them the three hunk-level compromises recorded in `6d5f86b` restored to
their intended forms. `WorkerProtocolJSON` admits integer-typed fields from preserved numeric tokens
before Foundation decoding, so a fractional token cannot become an integer by floating-point rounding
at a process boundary; geometry stays on the normal `Double` path and Codable keeps its missing and
type checks. `WorkerBitmapBinding` accepts only the canonical packed bitmap actually encoded into the
diagnostic graphics envelope, checking declared schema, dimension bounds, both byte counts, the PBM
header and the re-encoded envelope against the returned ZPL. `OfflineRenderWorker` binds a successful
artifact to the immutable ticket staged for that child, rebuilding the canvas from the ticket rather
than trusting the reported dimensions, and reports the Darwin `RUSAGE_SELF` peak under a declared
ceiling.

Restoring the compromises is a strengthening, not a like-for-like swap. `OfflineExtractionWorker`
previously validated the returned bitmap with an inline copy written for `6d5f86b`; the delegated
`WorkerBitmapBinding.validate` is a strict superset of it, adding the schema, dimension-bound and
byte-count checks the inline copy lacked, with errors still normalised to `invalidWorkerBitmap` so no
caller sees a new error type.

Two defects found while porting rather than carried in. The checkpoint had inserted
`currentWorkerMaximumResidentBytes` inside `recordFailure`'s doc comment, leaving `recordFailure`
undocumented and the getrusage note attached to the wrong declaration; the comment is reattached.
And `OfflineExtractionWorker` built its wire ticket inline inside `render`, so the schema branch was
unreachable without spawning a worker — which is why issue #93 could record it as untested. It is
extracted as `ticketJSON`, and gap 1 of #93 closes with the three tests that issue asked for: a
zero-margin plan still emits the byte-identical v2 ticket, a non-zero margin emits schemaVersion 3
carrying every edge, and the emitted ticket round-trips back through `OfflineConversionTicket`.

Changed requirements: M2 imaging-engine and M4 label-extraction gain worker-boundary admission and
returned-artifact binding evidence. Neither milestone is declared complete.

Tests actually run. Linux x86_64 Swift 6.1.2: LabelCore 304 tests, 0 failures — unchanged, and that
is the point, because no LabelCore file is touched. `check_repo.py` passed and 105 Python tests
passed. Every changed Swift file parses under `swift-frontend -parse`. A `RepoType.member` check,
verified non-vacuous by seeding the exact defect that broke CI in #92 and confirming it fires,
reports no reference to an unlanded member.

What Linux did not and cannot establish. **Every file in this slice is LabelMac, which does not build
on Linux.** Nothing here has been compiled or executed anywhere yet; hosted macos-26 CI is the only
gate that will do either. Parsing and symbol-resolution checks catch the #92 failure mode, not type
errors, so a CI round trip is plausible rather than a surprise. Hosted CI also qualifies no GUI,
installation, scheduler or hardware behaviour: those rows stay NOT RUN, and a green run must not be
read as promoting them.

Blockers: gap 2 of #93 stays open — the schemaVersion 3 parsing path still has no security review,
and adding tests does not substitute for one. The remaining #88 sub-slices are the accepted-finishing
stores, which carry `PublicationDiagnosticRedactionTests` and `AcceptedFinishingJobStore`, and the
finishing inspection UI, which is a GUI surface that CI cannot qualify at all.

# Control protocol coverage and bounded width declarations — 2026-09-18

Source `4237e45ba2e9a83bf74466aab94940f71b092e4f` on `claude/determined-sagan-frse18`, over `main`
`6d5f86b`.

Three related pieces from checkpoint `eb71a41`, all LabelCore and therefore verifiable on Linux
rather than resting on hosted CI. `ZPLControlProtocolCoverage` records, per documented control, the
implemented range and the model limits still requiring separate qualification. It needs two new
fields on `ZPLControlProtocol`, `implementedRange` and `modelLimits`, carrying conservative defaults
so every existing construction stays valid and no unqualified capability is implied.
`VirtualQueueError` gains its `RedactedDiagnosticValue` conformance, excluded from `7645b26` to keep
that slice to decoding only. `ZPLDocumentedControlEncoder` bounds `^PW` declarations to the
documented 2...32000 subset on both the requested value and the model's declared maximum, so a
profile declaring `maximumPrintWidthDots` of `Int.max` cannot drive a width outside the documented
protocol range.

A judgement worth recording, because it nearly went the other way. The `^PW` bound first read as
something `main` had deliberately relaxed after the checkpoint, which would have made porting it a
revert of a considered decision. The history says otherwise: commit `8dcc241`, "fix(controls): reject
width declarations beyond bounded geometry subset", introduced the tightening on the checkpoint line,
and `main`'s looser form arrived earlier with #81. It is an unlanded fix rather than a reverted one,
so it lands with the test that guards it. The general lesson for the remaining slices in issue #88 is
that "`main` looks deliberately different" is a hypothesis to check against history, not a reason to
skip.

Changed requirements: F03 speed and darkness controls and F04 thermal, tracking, dimensions and
offsets gain documented coverage metadata; F15 privacy gains the queue-error redaction. M3-AC03
control coverage and M3-AC12 privacy and permissions are exercised; neither is declared complete and
recording stays blocked on issue #86.

Tests actually run. Linux x86_64 Swift 6.1.2: LabelCore 304 tests, 0 failures, debug and release, up
from 300. `check_repo.py` passed, 105 Python tests passed, `run-accelerator-checks.py` passed. No
LabelMac file is touched, so unlike the two preceding slices nothing here depends on hosted CI to be
exercised at all.

Blockers: `PublicationDiagnosticRedactionTests` is excluded because it references
`AcceptedFinishingJobStore`, which is not landed; it belongs with the LabelMac subsystem slice in
issue #88. That subsystem also carries `WorkerBitmapBinding` and `WorkerProtocolJSON`, which would
let `OfflineConversion`, `OfflineExtractionWorker` and `OfflineRenderWorkerTests` take their intended
checkpoint forms instead of the three hunk-level compromises recorded in `6d5f86b`.

Next step: the LabelMac `AcceptedFinishing` subsystem, 14 sources of which `FinishingInspectionView`
is GUI surface that CI cannot qualify (issue #89). No printer, installation, scheduler, GUI or
release acceptance is claimed.

# Output margins carried through rendering, tickets and queues — 2026-09-18

Source `76a2a01bc7df48fc8b4966f0b5b48055e2df5339` on `claude/determined-sagan-frse18`, over
`4b9509c` and `main` `7645b26`.

Review of `edda991` found the preceding slice's margins inert. `PlannedExtractionLabel` carried them
and `PagePlacementPlanner` honoured them, but no rendering path supplied them, so the only caller of
`PagePlacementPlanner.plan` planned with the default `.zero` and final PBMs, previews and ZPL still
centred across the whole stock. Two adjacent contracts made it worse than inert:
`OfflineConversionTicket` rejected schemaVersion 3 outright, so a margin-bearing ticket would have
failed the render rather than ignoring the margins, and `FinishingQueueDefinition` required
`workflowProfile.schemaVersion == 2`, rejecting any margin-bearing workflow with `invalidReference`
before preparation.

The chain is complete at this commit. `QuartzPDFRenderer.Request` carries `outputMargins`, passes
them to the planner, and clips to the margin-inset visible rect rather than the full target.
`QuartzPlannedExtraction` forwards the planned label's margins. `OfflineExtractionWorker` emits
schemaVersion 3 with an `outputMargins` object only when margins are non-zero, so zero-margin tickets
stay byte-identical. `OfflineConversionTicket` admits versions 1 through 3, requires version 3 for any
non-zero margin and rejects margins that consume the stock. `FinishingQueueDefinition` admits
workflow schemaVersion 2 or 3 and additionally binds profile and workflow schema versions to each
other. `WorkflowProfileTransfer.readImport` and `WorkflowProfileStore.correctionDraft` carry
schemaVersion and margins forward, so importing a margin-bearing profile or taking a correction
revision no longer silently resets margins to zero.

Changed requirements: F09 extraction geometry and F12 immutable per-job choices now reach output.
M2-AC01 geometry, M2-AC05 exact preview and M4-AC02 extraction geometry are exercised; none is
declared complete, and recording stays blocked on issue #86.

Ported per-file from checkpoint `eb71a41` after diffing both directions. Two files needed hunk-level
merges rather than a copy because the checkpoint versions reference types not yet landed:
`OfflineConversion` keeps this tree's `JSONDecoder` rather than `WorkerProtocolJSON`, and
`OfflineExtractionWorker` keeps this tree's inline PBM-header and ZPL cross-check in `validate`
rather than delegating to `WorkerBitmapBinding`. Both unlanded types stay tracked in issue #88. Every
changed LabelMac file was checked for references to unlanded symbols; there are none.

Tests actually run. Linux x86_64 Swift 6.1.2: LabelCore 300 tests, 0 failures, debug and release, up
from 298. `check_repo.py` passed, 105 Python tests passed, `run-accelerator-checks.py` passed. Every
changed Swift file parses under `swift-frontend -parse`.

Blockers: LabelMac cannot be built or tested on Linux, so the rendering, ticket, transfer and store
changes rest entirely on hosted `macos-26` CI; no macOS pass is claimed until it reports. The
margin-inset visible-rect clip and the v3 worker ticket are exactly the paths Linux cannot exercise.

Next step: the remaining checkpoint slices in issue #88 - `ZPLControlProtocolCoverage`, the
`RedactedDiagnosticValue` conformances, then the LabelMac `AcceptedFinishing` subsystem that carries
`WorkerBitmapBinding` and `WorkerProtocolJSON`. No printer, installation, scheduler, GUI or release
acceptance is claimed.

# Qualified output margins on workflow schema 3 — 2026-09-18

Source `4b9509c291035f9ab8e92400503311cef5247e71` on `claude/determined-sagan-frse18`, over `main`
`7645b26`.

User-requested blank space within nominal stock had no representation: every workflow profile was
schemaVersion 2 with no margin concept, so `PagePlacementPlanner` always centred within the whole
canvas. `OutputMargins` carries left, top, right and bottom millimetres and rejects non-finite or
negative values; schemaVersion 3 profiles carry it and version 2 profiles keep zero margins. The
planner fits and centres within the inset area, converting each margin through the canvas resolution
under the existing one-dot quantisation policy and reporting `invalidMargins` when insets overflow or
leave no printable area. `DotCanvas.replacingPhysicalSize` rebuilds destination geometry under the
original pitch and admission budgets, so a stock change cannot grant a larger allocation, and canvas
equality stays bound to rendered geometry rather than those budgets. `ResolvedJobTicket` admits
workflow schemaVersion 2 or 3 and binds every planned label's margins to the profile.

This closes the gap recorded in the `399f75b` entry below, where two `ResolvedJobTicket` hunks were
excluded because `WorkflowProfile.outputMargins` did not exist. `WorkflowProfileJSON` number decoding
also moves onto `TokenPreservingJSON`, superseding the `NSDecimalNumber` `stringValue` workaround:
parsing the original numeric token is exactly what that workaround approximated, and the ULP-level
cases are covered by `testEditedFractionalCoordinatesPreserveExactIdentityAcrossReload`.

Changed requirements: F09 letter/A4 extraction geometry and F12 utility defaults and immutable
per-job choices gain a margin dimension. M2-AC01 geometry and M4-AC02 extraction geometry are
exercised by new cases but neither is declared complete; recording stays blocked on issue #86.

Ported per-file from checkpoint `eb71a41` after diffing both directions on every file, never copied
wholesale. A wholesale copy of the diverged LabelCore set builds and passes 311 tests while silently
reverting main-side fixes and deleting the tests that guard them, `PDFPageGeometry`'s
corner-overflow guard among them; that hazard is recorded on issue #88. The guard and its two tests
are verified present at this commit.

Tests actually run. Linux x86_64 Swift 6.1.2: LabelCore 298 tests, 0 failures, debug and release, up
from 290. `check_repo.py` passed. 105 Python tests passed. `run-accelerator-checks.py` passed with
132 cross-language ZPL/PBM/analytic round trips, 180 independent ASCII round trips, 12 benchmark CLI
cases, 15 inert CUPS ABI, 14 filter ABI and 1 discard pipeline case. LabelMac cannot be built on
Linux, so hosted `swift-macos-arm64` is the qualifying gate and no macOS pass is claimed until it
reports.

Blockers: the remaining checkpoint slices in issue #88 - the `RedactedDiagnosticValue` conformances
beyond `ReferenceWorkflows` and `WorkflowProfileDraft.Error`, `ZPLControlProtocolCoverage`, and the
14-file LabelMac `AcceptedFinishing` subsystem, which only hosted CI can exercise and whose
`FinishingInspectionView` is GUI surface that CI cannot qualify at all.

Next step: `ZPLControlProtocolCoverage` and the redaction conformances, then the LabelMac subsystem.
No printer, installation, scheduler, GUI or release acceptance is claimed.

# Manifest-validated evidence currency — 2026-09-18

Source `52b7a451b4b1e30b1bf9ab723c6bebb3fe5fd0d1`, over `29c55f8` and `399f75b` on
`claude/determined-sagan-frse18`.

Follow-up to the exemption recorded below, which was too permissive in two ways. Review of `29c55f8`
established that `manifest_describes_tree` verified the entries a manifest still listed but never
compared the path set, so a commit deleting a line kept every older acceptance record current over
reduced integrity coverage. Reproduced before changing anything: dropping the first entry returned
true from both `manifest_describes_tree` and `source_is_unchanged`. Separately, every blob was
buffered in one `cat-file --batch` allocation before any size check, so a manifest repeating one
large entry could request far more than the tree holds within the 4096-entry allowance.

The manifest at the evaluated commit is now parsed as well, and a refresh must cover every path the
baseline covered: widening coverage stays legitimate, shrinking it fails currency like any other
source change. Parsing rejects duplicate paths, a `--batch-check` pass resolves each entry to a blob
identity and size under per-blob and cumulative ceilings before any content is read, and blobs are
then read one at a time rather than collected as a batch.

Changed requirements: F15 bounded parsing and F17/F19 evidence integrity. The integrity boundary
moves, so no acceptance criterion is declared complete and the recording work stays blocked on
issue #86.

Tests actually run: `check_repo.py` passed; 105 Python tests passed, covering a truthful
same-coverage refresh, a widened refresh, a dropped entry, a duplicated path, a wrong digest, an
entry naming an absent path, and a real source change carried with a truthful manifest;
`traceability_report.py` ran clean. Removing only the coverage-shrink guard fails the dropped-entry
case. Hosted run 35326640646 on `52b7a45` passed `repository-preflight`, `swift-macos-arm64` and
`ci-required`.

Blockers: the exemption is only as good as the manifest's scope, and that scope is unresolved - it
omits 123 tracked paths at this head (issue #87). Until that is settled, a truthful manifest still
proves nothing about files it never covered.

Next step: the workflow-v3 output-margins slice in issue #88. No printer, installation, scheduler,
GUI or release acceptance is claimed.

# Exact profile JSON decoding — 2026-09-18

Source `399f75b5f249f71b0faf9df1ca1cb6deb04c4bd4` on `claude/determined-sagan-frse18`, over
reconciliation `dd8778d` and `main` `56fdc7b`.

Profile, queue and ticket codecs decoded through `JSONSerialization`, which routes every number
through `Double`. On swift-corelibs-foundation that loses exactness, so ten profile round-trip tests
failed on Linux with deltas near 2.8e-14 while passing on macOS, where the platform parser happens to
be exact. The portable package was portable by accident. `TokenPreservingJSON` keeps each number's
original token until typed admission, with `ExactJSONInteger` for exact integers, and applies its own
byte, depth and node limits where `JSONSerialization` applied none. Eight decoders moved onto it:
`PrinterProfileJSON`, `PrivateOffsetJSON`, `PrivatePhysicalGeometryJSON`, `FinishingQueueJSON`,
`AcceptedJobState`, `ActiveVirtualQueueSelection`, `ResolvedJobTicket`, `VirtualQueueDefinition`.

Changed requirements: F15 bounded parsing and F12/F13 immutable profile identity are strengthened;
no acceptance criterion is declared complete by this slice. M3-AC02 settings validation and M3-AC12
privacy/permissions gain exactness and explicit parse bounds, and both remain unrecorded pending
issue #86.

Tests actually run. Linux x86_64 Swift 6.1.2: LabelCore 290 tests, 0 failures, debug and release, up
from 282 tests with 27 failures. `check_repo.py` passed. 105 Python tests passed. Accelerator suite
passed: 180 independent ASCII round trips, 12 benchmark CLI cases, 15 inert CUPS ABI, 14 filter ABI,
1 discard pipeline case. Hosted run 35323558351 on `399f75b`, macos-26 arm64 Swift 6.3.3, passed all
three checks with LabelCore 290/0 and LabelMac 334/0, zero `error:` lines, `minos 26.0`,
`Signature=adhoc`, "No printer accessed". Hosted `swift-macos-arm64` is the only gate for LabelMac,
which cannot build on Linux.

Blockers and exclusions. Two checkpoint changes were deliberately excluded because they depend on
work not yet landed: `VirtualQueueError` keeps its current shape rather than the `eb71a41`
`RedactedDiagnosticValue` conformance, and `ResolvedJobTicket` keeps the workflow `schemaVersion == 2`
bound rather than the checkpoint's `2...3` range and `outputMargins` plan check, which need a
`WorkflowProfile.outputMargins` member this tree does not have. Taking that file wholesale fails to
compile. No printer, installation, scheduler, GUI or release acceptance is claimed or implied.

Next step: the workflow-v3 output-margins slice tracked in issue #88, which adds `OutputMargins` and
then restores both excluded changes. Per-file merging is mandatory there: a wholesale copy from the
checkpoint regresses `main`-side fixes and removes the tests that would catch it, as recorded on that
issue.

# Acceptance ledger reconciliation — 2026-09-18

Stack merge campaign is complete: `main` is `56fdc7b` with PRs #1-#84 landed as 70 squash commits,
zero merge commits and no open PRs. Hosted run 35319736124 is green on all three checks
(`repository-preflight`, `swift-macos-arm64`, `ci-required`).

All 90 acceptance criteria are now classified by the evidence each actually requires. The repository
levels stay verbatim; the 39 `I` criteria are subdivided by required session, because that decides
what can proceed while the printer is unavailable: 30 automated, 8 repository/CI, 12 macOS-native
(hosted `macos-26`), 10 GUI, 17 installed, 10 physical, 3 release. **50 of 90 are reachable without
the printer or an interactive Mac; 27 wait on the test Mac, 10 on the named GC420d, 3 on the release
gate.** Hardware and release rows stay `not-run`; neither passing CI nor the inert `labelprobe`
discard sink promotes them. Full table:
[acceptance ledger](validation/M0-ACCEPTANCE-LEDGER-2026-09-18.md).

Two integrity defects were found and one is fixed here.

Fixed: `source_is_unchanged` in `scripts/traceability_report.py` treated `MANIFEST.sha256` as a
source change. Recording acceptance evidence must refresh that manifest, so every evidence record was
invalidated by the very commit that recorded it, leaving `readyForMaintainerReview` unreachable. The
manifest holds only digests of other files and cannot mask a real change, because a changed file is
compared under its own path; it now joins the evidence-metadata exemption, with a regression test that
fails without the fix and still rejects a source change made alongside a manifest refresh.

Reported, not changed: `MANIFEST.sha256` omits tracked files, and the totals move with this branch,
so both points are stated exactly. On `main` at `56fdc7b` it held 347 entries against 465 tracked
paths, omitting 118 files of which 52 were Swift. At this branch head it still holds 347 entries
against 470 tracked paths, omitting 123 files of which 56 are Swift. The five-file increase is this
branch's own additions - `ExactJSONInteger.swift`, `TokenPreservingJSON.swift`, their two tests and
the acceptance-ledger receipt - so only the 118 are pre-existing drift and the remaining five are
newly uncovered here. The 43 stale digests found on `main` were separate, and were pre-existing
rather than rebase damage: the original pre-restack PR #81 head `3a27181` carried exactly the same
43. They are refreshed here; no omission is added. Nothing verifies the manifest either -
`check_repo.py` does not check digests and `ci_scope.py` only excludes it from scope classification -
and its documented scope is the revision-2 packaged archive rather than the working tree, so
restoring whole-tree coverage stays a maintainer scope decision, tracked in issue #87.

`PROGRESS.json` recorded `automatedValidation: not-run` for M1-M6 while the suites were in fact
executing and passing. Those rows now read `pass`, scoped explicitly to suite-level execution at
`56fdc7b` - per-criterion evidence records remain pending and the ledger says so per criterion.

The acceptance checkbox view and the structured ledger still disagree: 20 criteria are checked in the
`ACCEPTANCE.md` tables but `ACCEPTANCE-EVIDENCE.json` holds records for only 2, so
`traceability_report.py` reports 0 of 21 requirements satisfied and 82 pending criteria. Closing that
gap needs a digest-bound record per criterion; 11 criteria have their coverage verified and are ready
to record. No printer, installation, scheduler, GUI or release acceptance is claimed.

# Swift CI cache — hosted evidence 2026-09-18

PR #84 squash `654fd304f7f80f0bf94296f2dd731b50d665f8c1` passed hosted
PR/main gates and seeded a 369 MB compressed cache. Main alone saves; PRs
restore and still run every required check. Three-day retention and 10 GB cap
are verified. Unchanged #61 source native gate improved from 6m10s to 5m01s;
whole Mac job 6m20s to 5m25s including restore. Queue time is separate. See
[exact cache evidence](validation/M0-SWIFT-CACHE-2026-09-17.md). No printer,
installation, scheduler, GUI or release acceptance is inferred.

# Inert finishing lease source checkpoint — 2026-09-17

Implementation 3a5b79a6d543c749fb6998379af594c70582d84f passed local89/272/324 full gate.
Next source/remote/PR equality and exact hosted verification. Actual accepted adapter,
file/status/pitch/ticket integration and persistent recovery remain open.

# Inert finishing lease lifetime — 2026-09-17

Finite discard coordinator now holds the existing shared kernel lease through all
finishing file/status steps, including last peel removal. Nine focused/restored native
cases passed; early status-wait release failed45assertions then source byte-restored.
Full finite900s session42783 passed ownexit0:89Python/272Core/324native debug/release
plus independent/inert/signature/packaged checks; artifact artifacts/setup-app.DeJXCW;
log /tmp/zpl-inert-finishing-lease-full.log. Next commit/push/exact hosted readback;
source/disclosure review passed and restored coordinator hash unchanged; see
validation/M3-INERT-FINISHING-LEASE-2026-09-17.md. Actual accepted device/ticket/pitch,
file/status adapter, persistence/recovery and installed/physical gates remain open.
Frozen B unchanged; no printer/admin/merge/binary action.

# Finishing delivery accounting source checkpoint — 2026-09-17

Implementation d02212eff311358675ea3bb65a1f7389f64e3240 passed the local89/272/324 full gate.
Next verify source/PR/remote equality and exact hosted CI. Actual correlated status,
file delivery, persistent recovery, lease and accepted admission remain open.

# Finishing delivery accounting — 2026-09-17

Local tracker now preserves exact file/step order and post-attempt uncertainty through
status and final peel-removal waits. Nine focused/restored native cases passed; zero-byte
attempt regression independently failed then source restored. Full finite900s gate session75954 passed ownexit0:89Python/272Core/324native
debug/release plus independent/inert/signature/packaged checks. Artifact
artifacts/setup-app.8BT8lP; log /tmp/zpl-finishing-delivery-full.log. Source/disclosure
review passed and restored tracker hash unchanged; next commit/push/readback;
see validation/M3-FINISHING-DELIVERY-ACCOUNTING-2026-09-17.md. No actual sender/status/
lease or accepted adapter integration; M3-AC09 remains open. Frozen B unchanged.

# Qualified finishing framing source checkpoint — 2026-09-17

Implementation b76cfd3903d05076ded9074a3e3d3ae06b847d3c passed the recorded local 89/272/324 full gate.
Next verify source push, PR equality and exact hosted run. No physical/admin/merge/
binary publication. Actual sender/status/lease and accepted admission remain open.

Finishing framing full gate session6593 completed ownexit0: 89 Python/272 Core/324
native debug/release, independent oracle, inert ABI/pipeline, metadata/signature and
packaged-worker equality checks passed. Artifact artifacts/setup-app.P5wHzx.
Previous published 07ef316 exact hosted run35229621380 passed; new slice hosted pending.

# In-memory qualified finishing output framing — 2026-09-17

Local framed candidates now preserve actual original-source graphics, exact profile/
normal controls, quantity1 expanded labels, delayed-cut files and required status waits.
Additional qualification binds the complete profile and independently gates delayed
mode/readiness/completion, file delivery, peel removal/prepeel syntax and non-RFID scope.
Six Core/nine native focused and restored cases passed; quantity2, ^MMC substitution and
same-model profile-binding omissions failed independently then byte-restored. See
validation/M3-FINISHING-OUTPUT-FRAMING-2026-09-17.md. Full gate and source/disclosure
review passed; next same-PR source commit/readback. No delivery adapter consumes these
steps; actual status/file/lease/uncertainty, accepted queue/ticket/device/pitch/persistence
and manual/hardware qualification remain open. Ordinary8 remains gated. Frozen B unchanged.

# Bound normal-control encoding source checkpoint — 2026-09-17

Implementation 7481e23c1deb63252b70f76ec9775fbd8233e098 passed the recorded local finite gate.
Next verify pushed source/PR equality and exact hosted run; no merge/binary release.

# Finishing normal-control encoding terminal gate — 2026-09-17

Full finite900s session87326 completed ownexit0:89Python/272Core/323Mac debug/release,132 strict and180 ASCII oracle round trips per mode, finite benchmark/inert ABI/pipeline checks, ARM/minimum26 metadata, nested local ad-hoc signatures, unavailable Developer-ID negative and packaged-worker PBM/ZPL equality. Artifact artifacts/setup-app.I8weej. No printer accessed.
Six Core/eight native restored focused cases passed; thermal omission failed then
byte-restored. Source/disclosure review passed. Next commit/push and verify remote/
PR equality and exact hosted run. Mechanical format/cut/file/peel policy, accepted
queue/ticket/device/pitch context and manual/hardware gates remain open. Ordinary
schema8 admission stays gated. Frozen B unchanged; no merge/binary publication.

Normal-control encoding source/disclosure review passed; restored encoder hash unchanged.
Same finite full gate session87326 passed272Core debug/release; native/package stages
remain live. Keep source unpublished until own terminal result; no full/hosted pass claimed.

Finite900s full gate live session87326, log `/tmp/zpl-finishing-normalization-full.log`.
Poll the same process; source unchanged since restored focused ownexit0.

# Bound normal-control finishing prefix — 2026-09-17

Local preparation now retains a sealed profile/plan/effective-controls/normal-bytes
context from the shared ordinary encoder. Schema8 thermal is explicit; finishing/
format/quantity/cut triggers are outside this prefix. Six Core/eight native restored
focused cases passed; thermal omission reproduced failures then source byte-restored.
See validation/M3-FINISHING-NORMAL-CONTROL-ENCODING-2026-09-17.md. Next finite900s
full gate, source/disclosure review and same-PR source commit/readback. Mechanical
output policy, accepted ticket/queue/device/pitch and manual/hardware gates open.
Source remains local only; frozen B unchanged.

# Effective-control preparation source checkpoint — 2026-09-17

Implementation 6baef390eeea89b90e711125eed8ffb68bf90bbb passed the recorded local finite gate.
Next verify pushed source/PR equality and hosted run. No merge/binary release.

# Effective controls in finishing preparation terminal gate — 2026-09-17

Full finite900s session25902 completed ownexit0:89Python/272Core/323Mac debug/release,132 strict and180 ASCII oracle round trips per mode, finite benchmark/inert ABI/pipeline checks, ARM/minimum26 metadata, nested local ad-hoc signatures, unavailable Developer-ID negative and packaged-worker PBM/ZPL equality. Artifact artifacts/setup-app.yFKWag. No printer accessed.
Eight restored focused cases passed; omitted equality and home/shift forwarding each
failed independently then byte-restored. Source/disclosure review passed. Next commit/
push and verify exact remote/PR head and hosted run. Ordinary mechanical encoding,
accepted ticket/queue/device/pitch context, cut/file boundaries, peel waits and manual/
hardware gates remain open. Frozen B unchanged. No merge or binary publication.

Source/disclosure review passed; both restored source hashes unchanged. Same finite
full-gate session25902 passed272Core debug/release; remaining inert/native/package
stages live. Keep unpublished until terminal own exit; no full/hosted pass claimed.

Finite900s full gate live session25902; log `/tmp/zpl-finishing-controls-preparation-full.log`.
Poll same process; no source change since restored focused ownexit0.

# Finishing preparation effective-control integration — 2026-09-17

Local source preparation now resolves valid effective controls before workers,
retains them with exact profile/policy/source/raster context, and applies qualified
known containment including offsets. Eight focused/restored cases passed; control
substitution and home/shift forwarding faults independently failed then byte-restored.
See validation/M3-FINISHING-PREPARATION-CONTROLS-2026-09-17.md. Next finite900s full
gate, review/disclosure and same-PR source commit/readback. No accepted queue/ticket/
device, pitch, mechanical wire/cut/peel or manual/physical acceptance inferred.
Source remains local only; frozen B unchanged.

# Shared finishing resolution source checkpoint — 2026-09-17

Implementation 74b030ed45766b4e1df0caa35900d9449a68d796 passed the local finite gate recorded below.
Next verify source publication/readback and exact hosted run; no merge/binary release.

# Shared finishing resolution terminal gate — 2026-09-17

Full finite900s session15513 completed ownexit0:89Python/272Core/323Mac debug/release,132 strict and180 ASCII oracle round trips per mode, finite benchmark/inert ABI/pipeline checks, ARM/minimum26 metadata, nested local ad-hoc signatures, unavailable Developer-ID negative and packaged-worker PBM/ZPL equality. Artifact artifacts/setup-app.GmXaIw. No printer accessed.
Six restored focused cases passed; normal-validation omission failed12 assertions and
policy-equality omission failed2. Source/disclosure review passed. Next commit/push
and verify remote/PR equality and exact hosted run. Mechanical encoding, accepted
queue/ticket/device context, qualified pitch/framing/cut/peel and manual/physical gates
remain open. Frozen B unchanged. No merge or binary publication.

Shared finishing resolution source/disclosure review passed; restored SHA unchanged.
Same finite full-gate session15513 passed272Core debug/release; native/package stages
remain live. Source remains local only; no full pass or hosted pass claimed.

Full finite900s gate live under session15513, log `/tmp/zpl-finishing-resolution-full.log`.
Poll the same handle; source unchanged since restored focused result.

# Shared finishing control resolution — 2026-09-17

Local schema8 offline resolution checks the complete stored finishing policy and
selected effective mode, then shares normal control precedence/validation with
ordinary jobs. Ordinary profile8 encoders remain gated. Six focused/restored cases
passed; omitting normal validation failed12 assertions, policy equality failed2.
See validation/M3-FINISHING-CONTROL-RESOLUTION-2026-09-17.md. Next finite900s full
gate, source/disclosure review and same-PR commit/readback. No mechanical encoding,
accepted queue/ticket/device binding or manual/physical acceptance inferred.
Frozen B unchanged; source remains local/unpushed.

# Original-source preparation source checkpoint — 2026-09-17

Implementation 181cf15534dd60c98e3b7c1978accbeaa6d2e575 passed the local finite gate documented below.
Source publication/readback and hosted verification follow; no binary release or merge.

# Original-source finishing preparation terminal gate — 2026-09-17

Full finite900s session77319 completed ownexit0:89Python/270Core/323Mac debug/release, independent strict and ASCII oracles, finite benchmark/inert ABI/pipeline checks, ARM/minimum26 metadata, nested local ad-hoc signatures, unavailable Developer-ID negative and packaged-worker PBM/ZPL equality. Artifact artifacts/setup-app.0bWZBw. No printer accessed.
Eight restored focused cases passed; source-hash omission reproduced independent
same-size substitution failure. Source review and disclosure scan passed. Next commit
and verify pushed source/PR exact head and its hosted run. Accepted ticket/queue/device
binding, qualified pitch, normalized mechanical bytes/file framing, peel waits and
manual/hardware gates remain open. Frozen B unchanged; no merge/binary publication.

Full-gate session77319 remains live:89Python/270Core debug-release and323Mac
debug passed zero failures; native release/packaging pending. Source/disclosure review
passed with restored hash unchanged. Keep local slice unpublished until own full exit.

Restored eight focused cases passed ownexit0; full finite900s gate now live
under session77319, log `/tmp/zpl-finishing-source-full.log`. Poll the same process;
do not restart on observation timeout or claim full success before own terminal exit.

# Original-source finishing preparation — 2026-09-17

New local preparation renders original PDF bytes via isolated analysis/render workers,
retains complete extraction/copy order and source/canvas/conversion provenance, and
binds actual packed inputs to the exact finishing job. Eight focused cases passed;
omitted source hash reproduced same-size mutation acceptance, then source restored.
See validation/M3-FINISHING-SOURCE-PREPARATION-2026-09-17.md. Next restored focused
and finite900s full gate; source remains unpublished. Canvas pitch, accepted ticket,
normalized mechanical bytes/wire boundaries, peel waits and manual/physical gates
remain open. Frozen B unchanged. Published raster checkpoint186a76f hosted35226005783
was last observed in progress; no pass claimed.

# Ordered raster binding terminal gate — 2026-09-17

Full finite900s gate completed ownexit0:89Python/270Core/322Mac debug/release, independent oracle/finite inert ABI and pipeline checks, ARM/minimum26 metadata, nested local ad-hoc signatures and packaged-worker PBM/ZPL equality. Artifact artifacts/setup-app.JX0Qc6. No printer accessed; no scheduler/GUI/installation/physical acceptance inferred.
Previous published checkpoint61c17fb hosted35224479619 completed success at exact head.
Budget audit and raster binding are separate source commits; next verify pushed head
and its hosted run. Original-source provenance, normalized mechanical command framing,
peel waits and adapter/manual/hardware gates remain open. Frozen B unchanged.

# Full barcode correctness-site budget audit — 2026-09-17

Raster full gate failed release321 on existing saved-barcode analyzer timedOut;
89/270debug-release and321native debug pass, no full pass. Four real-barcode
correctness scenarios now use shared NativeBarcodeCorrectnessBudget (existing60s
production bound), with site-enumeration audit2/1/3/4 calls. Dedicated short-deadline
tests unchanged. Focused budget/layout/opening/pipeline/render suites then finite
900s full gate run under session9657; poll same handle. Full log
`/tmp/zpl-finishing-raster-full-budget-audit.log`. Source/budget restructure remain
local/unpushed; no timing root-cause or physical acceptance claimed. Next inspect
terminal evidence, separate budget fix from raster feature commits, disclosure gate.
Frozen B unchanged. No printer/admin/merge/binary release.

# Ordered finishing raster inputs — 2026-09-17

Local FinishingRasterBinding now hashes actual packed input dimensions/layout/bytes
and whole order against the immutable profile/count/mode/schedule job context.
Changed pixels/order/dimensions or job context fail; bounded geometry/byte totals
and cancellation are separate gates. Seven focused/restored native cases passed
ownexit0; omitting dimensions from the digest reproduced a failing independent
same-bytes/changed-width assertion, then byte-restored source. Full finite900s gate
is live under session30468, log `/tmp/zpl-finishing-raster-full.log`; poll same handle.
See `validation/M3-FINISHING-RASTER-BINDING-2026-09-17.md`. This does not prove
original-PDF provenance, encoded bytes or physical delivery. Ordinary profile8 remains
rejected. Next inspect terminal gate and review/push; source currently local only.
Manual/physical gates and frozen B unchanged. No printer/admin/merge/binary release.

# Profile-bound finishing source checkpoint — 2026-09-17

Implementation `7c97afa8df33852f181bcd30f0fc0b59ec6f958e` is locally validated as recorded below.
Publish source checkpoint, verify remote/PR equality and observe exact hosted run.
Remaining ordinary/prepared-order/delivery/manual gates unchanged; frozen B unchanged.

# Profile-bound finishing terminal local gate — 2026-09-17

Full finite CI-equivalent gate passed ownexit0:89Python/270Core/318Mac debug/release
plus independent/inert/native/signature/packaged checks. Artifact `artifacts/setup-app.w04t7p`.
Four focused/restored cases passed; omitted reference equality failed four independent
reference components. Disclosure scan and manual source review passed. Next commit/
push this slice and verify remote/PR exact head and hosted run. Binding is limited
to profile/count/mode/schedule; prepared raster-order and transmission authority
remain work. Profile8 ordinary output still rejected. Frozen B unchanged.

# Profile-bound finishing intentions — 2026-09-17

Local PrinterProfileStore planning now verifies the exact full profile reference
and constructs intents from its immutable profile8 configuration. Retained inputs
reject reference/count/mode/schedule substitution; newer revisions cannot change
old limits. Four focused native cases passed ownexit0; removing reference equality
reproduced four failures, then byte-restored four focused pass. Full finite900s gate
is live under session87489, log `/tmp/zpl-profile-bound-finishing-full.log`;
poll same handle. No full pass/source push yet. See
`validation/M3-PROFILE-BOUND-FINISHING-PLAN-2026-09-17.md`. Count/reference binding
is not prepared raster-order or delivery authority. Ordinary profile8 remains
rejected until job/normalization/transport integration. Physical/manual gates open.
Frozen B unchanged. No printer/admin/merge/binary release.

# Finishing profile source checkpoint — 2026-09-17

Implementation `44e6893d7ffc7dfb97180919227196cd9ef0a08d` follows separate test-budget commit4af29a3.
Local full89/270/314 and restored270Core passed ownexit0 as recorded below.
Push/readback source checkpoint next; new exact hosted validation is separate.
Ordinary profile8 remains gated pending job/normalization/delivery integration.

# Finishing profile8 terminal local validation — 2026-09-17

Full finite CI-equivalent gate passed ownexit0:89Python/270Core/314Mac debug/release
plus independent/inert/native/signature/packaged checks. Artifact `artifacts/setup-app.FwiqW0`.
Exact-media profile binding fault reproduced ownexit1, source byte-restored,
all270Core restored pass. Four ordinary admission calls failed before sharedguard;
profile8 remains storage-only. Two correctness test budgets explicitly align to
existing production60s; dedicated short-deadline/cancellation cases unchanged.
Prior native timeout causes remain unestablished, not claimed repaired. Next
coherent commits/source push and exact hosted readback after disclosure review.
Ordinary finishing job/encoder/delivery integration and physical gates remain open.
Frozen B unchanged. No printer/admin/merge/binary release.

# Barcode-budget focused evidence and hosted prerequisite — 2026-09-17

Layout9/pipeline16/render-worker11 focused tests passed ownexit0, including short
deadline and cancellation cases. Full gate session67662 remains live; poll same
handle. Explicit correctness success budgets changed5->existing bounded default60;
production limits and dedicated short-deadline cases unchanged. Prior failures
and unestablished timing cause remain recorded. Published checkpointa8c8db3 exact
hosted35221905583 passed, not evidence for local profile8/admission/budget changes.
No source publication yet; frozen B unchanged.

# Barcode correctness-budget restructure — 2026-09-17

Profile8 full-final gate failed ownexit1 on existing barcode pipeline timedOut.
Cause remains unestablished. A temporary60s diagnostic passed and source restored.
Two real-barcode correctness cases now explicitly use the existing production60s
bounded default, preserving every semantic assertion. Dedicated0.05s worker and0.1s
preparation deadline tests are unchanged. This is a test-budget change, not a
production timeout/performance fix. See `validation/M2-BARCODE-CORRECTNESS-BUDGET-2026-09-17.md`.
Layout-worker/pipeline/render-worker focused suites then full finite900s gate run
under session67662; poll that handle. Full log `/tmp/zpl-finishing-profile-full-budget.log`.
Profile8/new guards remain local/unpushed. Next inspect focused/full terminal,
media-binding negative, staged/tree disclosure review and coherent source commits.
Frozen B unchanged. No printer/admin/merge/binary release.

# Profile8 admission constraint implemented — 2026-09-17

New four-call regression failed without the guard, then all270 Core passed ownexit0
with shared ordinary profile-version admission in control resolution and encoding.
Both bitmap encode and profile prepare exercise it; qualified profile7 stays valid.
Strict boolean negatives enumerate accessory and stock paths. Profile8 storage
remains available but ordinary controls cannot resolve/encode until full mechanical
binding is implemented. Initial full gate failed ownexit1 on existing native
barcode-child timeout (89/269 Core debug/release pass, native debug314 one failure);
no cause established or deadlines changed. Updated full finite900s gate is live
under session82592, log `/tmp/zpl-finishing-profile-full-final.log`; poll that handle.
No publication yet; next inspect terminal, finish media-binding regression and
disclosure review before source push. Frozen B unchanged.

# Profile8 pre-publication boundary finding — 2026-09-17

The current full gate remains live under session58188. Review found that storage-
only profile8 requires explicit direct control-resolution and ordinary-encoder
version rejection in addition to existing queue/ticket profile7 role checks.
Thermal normalization is profile7-only, so direct profile8 encoding cannot be
admitted by compile/storage success. After terminal gate, add shared unsupported-
version guards and meaningful regression coverage for both encoding entry paths
and resolution, then rerun affected/full checks before pushing. No source push or
mechanical acceptance yet; frozen B unchanged.

# Immutable finishing profile8 declarations — 2026-09-17

Local source adds strict bounded immutable profile8 finishing configuration, with
exact media, model/inventory consistency, enabled stock gates and finite schedule
bounds. Legacy canonical fields remain exact; queue6/ticket7 still reject profile8
and ordinary non-tear controls. All269 Core passed ownexit0. Native cold-store
readback/conflicting-policy test runs before finite full gate under session58188;
poll the same handle. Logs `/tmp/zpl-finishing-profile-native-focused.log` and
`/tmp/zpl-finishing-profile-full.log`. No full pass or publication yet. See
`validation/M3-FINISHING-PROFILE-PERSISTENCE-2026-09-17.md`. Next inspect terminal
results, reproduce independent media-binding regression, restore byte-for-byte,
then source review/push. Ordinary mechanical binding and physical gates remain.
Frozen B unchanged. No printer/admin/merge/binary release.

# Finishing stock implementation checkpoint — 2026-09-17

Implementation `c1a0ff7e1b7000674eb1b96c415890af9f8afbe5` is locally validated as recorded below.
Publish source checkpoint and read back remote/PR head; hosted result remains separate.

# Finishing stock-plan terminal validation — 2026-09-17

Full finite CI-equivalent recheck passed ownexit0:89Python/266Core/313Mac
debug/release plus independent/inert/native/signature/packaged checks. Artifact
`artifacts/setup-app.DaVytl`. Prior native deadline failures remain recorded and
cause unestablished; no deadlines/assertions/source were changed to obtain green.
Exact-media binding fault reproduced and byte-restored266Core passed. See
`validation/M3-FINISHING-STOCK-PLAN-2026-09-17.md`. Ready for source review/push
after disclosure gate, not mechanical acceptance. Next ordinary schema binding
and qualified delivery boundaries; M1/GUI/accessibility/USB/physical gates remain.
Frozen B unchanged. No printer/admin/merge/binary release.

# Finishing prerequisite hosted readback — 2026-09-17

Exact hosted run35220870087 completed successfully at checkpoint
2ca28a5f044625bd2b422a07a22cec9f267cbfca. This covers the published finishing
mode/accessory and cut-boundary prerequisite, not the local stock-plan slice.
Local stock-plan full recheck remains live under session46907.

# Worker deadline diagnosis follow-up — 2026-09-17

Existing five-second layout/barcode deadlines and assertions are unchanged. Nine
debug layout-worker tests passed ownexit0; the previously failing original-source/
changed-anchor pipeline passed release1.35s and debug1.72s ownexit0. Prior two
timeouts remain recorded; cause unestablished. Full finite900s recheck is live
under tool session46907, log `/tmp/zpl-finishing-stock-full-recheck.log`. Poll the
same handle; do not restart merely from observation timeout. Local stock-plan
changes remain unpushed. Next inspect terminal full result and publish only after
required green checks and disclosure review. Frozen B remains unchanged.

# Finishing stock and output plans — 2026-09-17

New local source ties per-mode stock suitability to the exact media snapshot and
combines enabled/model/accessory, stock and explicit schedule validation for the
complete engine-expanded output count. Unknown/model-only declarations cannot
admit stock; non-cut modes cannot silently drop a cut schedule. Four focused tests
passed own exit0; deliberately removing media binding reproduced the regression,
then byte-restored all266 Core passed ownexit0. Full gate failed ownexit1:
89Python/266Core debug/release passed, but native debug313 had one existing
barcode-anchor preparation deadline failure. Focused recheck also timed out in
OfflineRenderWorker. No cause or broad pass established; source remains local,
unpushed. Next inspect finite worker timing and diagnose before full-gate rerun;
do not weaken deadlines. Previous checkpoint2ca28a5 hosted35220870087 still live.
See `validation/M3-FINISHING-STOCK-PLAN-2026-09-17.md`. Ordinary mechanical jobs,
qualified delivery boundaries and physical behavior remain open. Frozen B unchanged.

# Finishing qualification and cut intentions — 2026-09-17

Implementation `b768a172cd78d43e2d2046ec7df8894357c43cc6` is locally validated and adds explicit enabled/model/accessory gates for bounded
offline finishing-mode fragments and independently qualified engine-output cut
boundary planning, including explicit final partial-batch behavior. No cut schedule
is equated to a mode fragment or unqualified delayed-cut/file delivery boundary.
Six focused Core cases passed ownexit0; full finite CI-equivalent gate passed
ownexit0:89Python/262Core/313Mac debug/release plus independent/inert/signature/
packaged checks. Model-documentation-as-installation fault reproduced all three
accessory assertions; source restored byte-for-byte and all262Core passed ownexit0.
See `validation/M3-QUALIFIED-FINISHING-POLICY-2026-09-17.md`. Ordinary integration,
stock compatibility, native finishing and physical/accessory waits/faults/isolation
remain work; profile7/queue6/ticket7 still tear-off only. No printer/admin/merge/
binary release. Frozen B unchanged. Previous6c8e16a remote/PR81 confirmed;
exact hosted35219619085 completed successfully at6c8e16a, not finishing evidence.

# Thermal utility publication readback — 2026-09-17

Source140dd0e/checkpoint6c8e16a8bd1bac2bfd3c1c0ca474b17af6c0a3ed pushed;
remote branch andPR81 head read back equal to6c8e16a. Exact hosted35219619085
observed in progress, not pass evidence. Preceding8eca8ef run35218734631 passed
at its exact source. Full local89/256/313 ownexit0 and restored37focused ownexit0
are automated evidence only. Next finishing policies and remaining native queue/
profile/installer management; manual GUI/accessibility/M1/USB/physical gates open.
No printer/admin/merge/binary release; B frozen bytes unchanged.

# Qualified thermal utility drafts — 2026-09-17

Validated source140dd0ec5a7355bedab2cca12929dcd1ff220b1a preserves configured transfer/direct defaults, exposes
only evidenced model choices, retains incompatible drafts and distinguishes model
support from declared media/ribbon. Unknown declarations/confirmation flags cannot
admit defaults or fabricate observations. Native picker/hint and profile7 stock
text are explicit; legacy GC420d remains direct-only. Initial37 focused cases passed
ownexit0 including five new thermal cases; support-fact assertions added before
native full-gate compilation. Full finite CI-equivalent gate passed ownexit0:89Python/256Core/313Mac
debug/release plus independent/inert/signature/packaged checks. Forced-direct
thermal regression failed ownexit1; source restored byte-for-byte and all37
focused cases passed ownexit0. See
`validation/M5-QUALIFIED-THERMAL-EDITING-2026-09-17.md`. Manual GUI/accessibility,
finishing, M1/installed/USB/physical gates remain open. Published8eca8ef thermal job
binding remote/PR81 confirmed; hosted35218734631 last observed live. No printer/
admin/merge/binary release; frozen B unchanged.

# Thermal job publication readback — 2026-09-17

Source5698f2f/checkpoint8eca8efae392b2f8a6bbe20f0ae0fdf22527b5b7 pushed.
Remote branch andPR81 head read back equal to8eca8ef. Exact hosted35218734631
observed queued, not pass evidence. Priorbe681ca run35218292332 last live;
preceding4970335 run35217368100 passed. Full local gate89/256/308 ownexit0 and
restored256Core ownexit0 remain automated evidence only. Next qualified thermal
utility editing/finishing; installed/M1/GUI/USB/physical gates remain open.
No printer/admin/merge/binary release. Part B unchanged.

# Immutable thermal jobs — 2026-09-17

Validated source5698f2f34ba5322af9bb86789033cd952806d204 adds queue6/ticket7 thermal defaults/references, explicit
profile7 method requirement and ordinary per-label ^MTD/^MTT with declared consumables
in prepared/delivery snapshots. Legacy formats/bytes and GC420d transfer rejection
remain unchanged. All256Core and52 focused native cases passed ownexit0, including
original-PDF two-label direct-thermal inert transmission. Full finite CI-equivalent
gate passed ownexit0:89Python/256Core/308Mac debug/release plus independent/inert/
signature/packaged checks. Omitted ordinary thermal command fault failed both
method assertions; source byte-for-byte restored and all256Core passed ownexit0. See `validation/M3-IMMUTABLE-THERMAL-JOBS-2026-09-17.md`. Qualified thermal
utility controls, finishing, M1/installed/GUI/USB/physical qualification remain open.
Preceding profile sourceb24a618/checkpointbe681ca pushed; remote/PR81 exact
readback confirmed, hosted35218292332 live, not pass evidence. Preceding4970335
hosted35217368100 passed exact source. No physical/admin/merge/
binary action; B unchanged.

# Exact thermal profile7 persistence — 2026-09-17

Local unpushedb24a618fa421e58e35a30e138e8a59ceb1d83a2e source adds required private thermal observations and independent
direct-thermal fact, configured-default consumable validation, strict boolean/evidence
JSON, legacy exactness and utility save/restart preservation. Five initial focused
Core and8 native editing cases passed ownexit0; sixth Core case adds generic-reference
versus legacy-queue admission combination. Full finite CI-equivalent gate passed ownexit0:89Python/252Core/307Mac
debug/release plus independent/inert/signature/packaged checks. Omitted-save
thermal snapshot fault failed ownexit1, source byte-for-byte restored and all8
editing cases passed ownexit0.
See `validation/M3-THERMAL-PROFILE-PERSISTENCE-2026-09-17.md`. Profile7 is deliberately
not admitted to queue1..5/ticket2..6; ordinary thermal integration is next. Reference
GC420d and frozen B unchanged; no physical/admin/merge/binary action.
Previous policy62dd3c5/checkpoint4970335 pushed, remote/PR81 exact readback
confirmed. Exact hosted35217368100 live, not pass evidence; persistencecacca16
hosted35216715041 passed at its exact source.

# Qualified thermal consumable policy — 2026-09-17

Local unpushed62dd3c5000ac746e79c2e28c9157eb19d5c1d09a source adds independent model/matching loaded-media/ribbon
validation and bounded offline thermal fragments. Four focused tests passed
own exit0; full finite CI-equivalent gate passed own exit0:89Python/246Core/306Mac
debug/release plus independent/inert/signature/packaged checks. Ribbon-check fault
failed both method combinations; source byte-for-byte restored and all246Core
tests passed own exit0. See
`validation/M3-QUALIFIED-THERMAL-POLICY-2026-09-17.md`. Ordinary revision binding,
prepared-job/encoder integration and utility controls remain work; GC420d stays
direct-thermal only. No physical/admin/merge/binary action. Part B unchanged.
Preceding persistence cacca16 pushed; remote/PR81 exact readback confirmed.
Hosted run35216715041 in progress, not pass evidence. Preceding8b70383
hosted run35216048756 passed at its exact source.

# Persistent immutable utility defaults — 2026-09-17

Current unpublished source adds native save/reopen/refresh, latest canonical startup
restore and private bounded profile catalog. Saves capture all effective defaults,
preserve qualification and old revisions, advance beyond historical/latest revision
and replace the model only after exact readback. Invalid/uncertain operations retain
draft; no automatic retry. Fifteen focused tests passed ownexit0, including schema6
geometry/offset/motor/darkness zero, historical/restart, nested observation and full
capacity/symlink/canonical protections. Full finite CI-equivalent gate passed ownexit0:89Python/242Core/306Mac debug/release plus independent/inert/signature/packaged checks. See
`validation/M5-PERSISTENT-UTILITY-DEFAULTS-2026-09-17.md`. Utility user storage is not
privileged spooler/installed queue management. GUI/accessibility/M1/hardware gates
remain, plus thermal/finishing work. Preceding offset editor8b70383 published and fully validated89/242/296; remote/PR
exact readback confirmed, new35216048756 hosted live, not pass evidence.
Preceding272fc90 hosted35215154447 passed exact source. No printer/
admin/merge/binary action. B frozen bytes unchanged.

# Qualified signed offset utility drafts — 2026-09-17

Published8b70383 setup source adds independently qualified black-mark/shift/top
signed whole-dot drafts, configured inheritance, explicit zero and retained invalid
text with actionable errors. Mark mode/offset combination is validated. Bound
geometry/motor/darkness and reference unknown qualification survive.24focused setup
tests passed ownexit0;full finite CI-equivalent gate passed ownexit0:89Python/242Core/296Mac debug/release plus independent/inert/signature/packaged checks. See
`validation/M5-QUALIFIED-OFFSET-EDITING-2026-09-17.md`. Persistent native default/profile
management, installed dialog, keyboard/VoiceOver, thermal/finishing and physical
qualification remain. Preceding272fc90 offset snapshot slice published and locally validated89/242/292;
remote/PR exact readback confirmed, new35215154447 hosted live, not pass evidence.
Preceding64272f0 hosted35214380345 passed at its exact source.
No printer/admin/merge/binary action. B frozen bytes unchanged.

# Immutable offset binding and known placement — 2026-09-17

Published272fc90 source adds profile6/queue5/ticket6 exact qualification/default
persistence, per-field offset precedence, explicit mark mode/offset qualification,
ordinary encoding before graphics and shared signed packed-raster containment.
Legacy schemas/reference qualification remain unchanged.242 Core and21 focused
native/setup cases passed exit0, including two original-PDF inert output regions
whose stored/prepared offsets agree. Full finite CI-equivalent gate passed ownexit0:89Python/242Core/292Mac debug/release plus independent/inert/signature/packaged checks. Ignored-offset fault failed1 case/nine assertions; byte-for-byte restoration and full242Core positive verified.
See `validation/M3-PERSISTED-OFFSETS-2026-09-17.md`. Offset selectors/native persistent
default management, thermal/finishing, M1 adapter/install and physical gates remain.
Precedinga2de872 hosted35213680526 passed exact source; prerequisite64272f0 remote/PR
readback confirmed, hosted35214380345 live, not pass evidence. No third cloud review,
printer/admin action, merge or binary release. Part B frozen candidate unchanged.

# Independently qualified offset policy — 2026-09-17

Published64272f0 policy separately qualifies model intervals for black-mark
offset, horizontal shift and label top; explicit zero survives, unsupported/unknown
intervals stay absent, black-mark mode requires explicit offset plus separate
tracking qualification. Five focused Core cases passed exit0. Full finite gate
passed ownexit0 89Python/236Core/290Mac debug/release, independent/inert/signature/packaged checks. See `validation/M3-QUALIFIED-OFFSET-POLICY-2026-09-17.md`.
Persistence/default/prepared placement/UI integration remains work. Source setup
slice publisheda2de872 and validated89/231/290; remote/PR exact readback confirmed.
Preceding65314a1 hosted35212808079 passed; new35213680526 observed queued, not pass evidence. No admin/printer/merge/binary action.

# Qualified geometry draft editing — 2026-09-17

Publisheda2de872 source adds evidenced schema5 tracking/geometry session drafts
with whole-dot ranges, blank per-field inheritance and explicit zero home values.
Invalid text stays visible and blocks readiness; incomplete home/continuous length
and inherited-length tracking conflicts fail rather than dropping settings.
Reference choices stay unavailable; current device settings remain unknown.
19 focused setup tests passed exit0, including five new geometry combinations.
Full CI-equivalent gate passed ownexit0: 89Python/231Core/290Mac debug/release, independent/inert checks, ad-hoc signatures and packaged-worker equality.
Preceding65314a1 hosted35212808079 remains in progress; defer source push until terminal to preserve that exact-head result.
See `validation/M5-QUALIFIED-GEOMETRY-EDITING-2026-09-17.md`. Installed dialog,
GUI/keyboard/VoiceOver, persistent default management and USB/physical qualification
remain open. No printer/admin/merge/binary action. Part B frozen bytes unchanged.

# Immutable physical geometry/tracking implementation — 2026-09-17

Published source `65314a16e1b9f6f9e22ab2d5f63c291eb2c65cd1` on PR #81 binds separately qualified physical limits and defaults
in profile5/queue4/ticket5, resolves each field independently and rejects incomplete
home/mode/length/conflicting defaults. Gap and continuous mappings are explicit;
black-mark offset and sensed-stock length remain unavailable. Known containment
runs on both encoding entry points before original graphics; width/home/mode/length
controls precede first field separator. Legacy formats and reference remain unchanged.
Setup edits retain geometry/tracking/darkness; configured tracking is not current state.

231Core and15focused native/setup cases pass, including two original-PDF synthetic
regions whose complete stored/prepared/inert controls agree. Whole-object precedence
fault reproduced1 failure; restored per-field resolution passes. A profile5 version
in a queue slot reproduced1 missing rejection, now guarded by slot-specific limits.
Remote branch and PR head read back at that exact SHA. Hosted run35212808079 is queued, not pass evidence.
Full CI-equivalent gate passed exit0: 89 Python/231 Core/285 Mac debug/release, independent/inert checks, ad-hoc signatures and packaged-worker equality. See
`validation/M3-PERSISTED-PHYSICAL-GEOMETRY-2026-09-17.md` for exact limits,
remaining black-mark/shift/top/thermal/finishing/UI implementation and installed/
USB/physical gates. Partial M3-AC02/03/11,M2-AC08,M4-AC12,M5-AC04 only. No
printer/admin/merge/binary release. B stays frozen. Precedingb9c6e5c hosted35211447478
passed at its exact source; it does not cover this new implementation.

# Physical geometry qualification policy — 2026-09-17

Published source `b9c6e5c7e93f029e60916a6b91fab772018eff66` on PR #81. Remote branch and PR
head read back exact. Changed-head hosted35211447478 is live; no pass claim.
Precedingcd86738 hosted35210640524 passed at its exact source.

Current component validates separately qualified width/continuous
length/home-X/home-Y limits and resolves every supplied physical field. It rejects
empty/incomplete/unavailable/out-of-range geometry and requires explicit qualified
continuous mode/length pairing. Known packed containment uses guarded subtraction,
including known nonzero home; unknown shift/home state is not a claimed zero.
Five focused cases passed; full CI-equivalent gate exit0:
89 Python / 224 Core / 283 Mac debug/release, both132 original and180 ASCII round-trips, twelve benchmark CLI cases, fifteen inert ABI cases, native builds, nested local-ad-hoc signatures, ARM/minimum26 metadata and packaged PBM/ZPL equality. This reusable offline
policy/fragment bridge is not ordinary profile admission. Next coherent strict
profile/queue/ticket slice must bind all limits/defaults, resolve fields individually
and call raster containment before original graphics/first field separator.
See `validation/M3-PHYSICAL-GEOMETRY-POLICY-2026-09-17.md`. Additional partial
M3-AC02/03,M2-AC08 only. Reference remains unchanged; Part B stays frozen.

# Offline continuous tracking/length fragment — 2026-09-17

Published source `cd86738a9368dee56dac7cd80021bc51693c389a` on PR #81; remote and PR head
read back exact. Changed-head hosted35210640524 is queued, not pass evidence.

Current fragment pairs explicit continuous mode with a positive
model-memory-bounded length; R46 records official indexed provenance, direct-fetch
limitations and unchanged optional scope flag. Y/N both apply to explicitly
continuous media; no second-argument delimiter is guessed. Competing tracking
modes, unknown qualification, absent bounds and output limits fail closed.
Seven focused tests pass. The initial full run failed the old complete-kind test
input enumeration; that coverage assertion was retained and extended. Corrected
full gate passed exit0: 89 Python / 219 Core / 283 Mac debug/release, both132 original and180 ASCII round-trips, twelve benchmark CLI cases, fifteen inert ABI cases, native builds, nested local-ad-hoc signatures, ARM/minimum26 metadata and packaged PBM/ZPL equality. See `validation/M3-CONTINUOUS-LENGTH-FRAGMENT-2026-09-17.md`.
This is partial M3-AC03/04/12 only; ordinary profile4 admission stays unchanged.
Next slice is coherent qualified geometry/memory/default/profile/queue/ticket
integration before packed graphics, not claiming sensed-stock length semantics.

Published editor348b367 remote/PR head read back exact, source hosted35209880271
passed at that exact source. Its local89/217/283 full gate passed. Preceding83cfaa8 hosted35209283943
passed exact. Part B is separately frozen; no printer/admin/merge/binary release.

# Offline qualified darkness editor — 2026-09-17

Current source preserves configured darkness in returned workflow defaults and
exposes absolute0..30 only for supported/evidenced profile4 qualification.
Invalid values preserve selection; nil uses configured fallback or no explicit
control. Editing darkness retains independent qualified motor defaults. Factory
reference darkness remains unknown with no selector; no revision or device change.
Old model regression reproduced2 assertion failures; all13 focused native setup
cases passed. Full CI-equivalent gate passed exit0:
89 Python / 217 Core / 283 Mac debug/release, both132 original and180 ASCII round-trips, twelve benchmark CLI cases, fifteen inert ABI cases, native builds, nested local-ad-hoc signatures, ARM/minimum26 metadata and packaged PBM/ZPL equality. See
`validation/M5-QUALIFIED-DARKNESS-EDITING-2026-09-17.md`. Additional partial
M5-AC04/10 and M3-AC02/03 only; keyboard/VoiceOver/system-dialog/installed/physical
acceptance remains open. Part B is separately frozen unchanged.

# Qualified absolute darkness persistence — 2026-09-17

Published source `83cfaa8de97fe933f7884d79d63b64add8dc49dc` on PR #81. Remote branch and PR
head read back at that exact SHA. Changed-head hosted run35209283943 is queued;
preceding editor success is separate evidence. No cloud verdict covers this source.

Current feature adds profile4/queue3/ticket4 darkness persistence and
qualified ordinary encoding (^MD0 then ~SDnn). Earlier canonical formats remain
strict, and reference GC420d darkness stays unknown. Nearest independent constraint:
absolute values survive immutable default binding and normalize relative adjustment.
Old-code regression reproduced3 failures; preliminary serializer round trip failed2
assertions and motivated versioned persistence before publication. Seven focused
Core cases and the combined native two-label inert case passed; full gate exit0:
89 Python / 217 Core / 279 Mac debug/release, both132 original and180 ASCII round-trips, twelve benchmark CLI cases, fifteen inert ABI cases, native builds, nested local-ad-hoc signatures, ARM/minimum26 metadata and packaged PBM/ZPL equality.
See `validation/M3-QUALIFIED-DARKNESS-2026-09-17.md` for exact tests and remaining
UI/installed/physical gates. No administrator action, printer I/O or merge/release.
Frozen Part B is unchanged; editor18a03c3 hosted35208318962 passed at that exact head; this feature is a separate checkpoint.

# Offline motor default editor — 2026-09-17

Current source preserves configured print/feed/backfeed defaults while editing,
exposes separate qualified choice sets and validates effective tuples against
the ordinary encoder. Incomplete drafts remain editable but block installation
readiness even with synthetic observed identity and confirmed stock/tear-off.
Fallback labels describe configured defaults or no explicit setting; they do
not promise unchanged physical state. The actual readiness reason is exposed.

Old-code regression reproduced six assertion failures; nine focused native
tests passed. Full CI-equivalent validation passed exit0: 89 Python / 210 Core / 278 Mac debug/release; both 132 original and 180 ASCII oracle round-trips, 12 finite benchmark CLI cases, 15 inert CUPS ABI cases, native builds, nested local-ad-hoc signatures, ARM/minimum26 and packaged PBM/ZPL equality. See
`validation/M5-MOTOR-DEFAULT-EDITING-2026-09-17.md`. Partial M5-AC04/10 and
M3-AC02/03 only. No manual GUI/accessibility/queue/physical evidence.
Preceding published4a647fe hosted35207150736 completed successfully at that
exact head. This new editor source is not covered by that hosted checkpoint
or the two earlier cloud review passes. Frozen Part B is unchanged.

# Next model-backed control evidence — 2026-09-17

Public GC420d User Guide P1052685-001, printed pages30 and84, explicitly lists
~SD as the darkness control (official `gc420d-ug-en.pdf`, indexed primary source
checked live). Combined with R45 integer command semantics and additive ^MD,
this provides a model-backed basis for the next ordinary darkness integration.
It does not establish the installed current value or physical quality. Do not
copy the published nominal default into observations. Next slice must carry
qualified darkness through defaults/private schemas/queue/ticket/encoder and
normalize relative adjustment when setting an explicit absolute value. No
factory profile, acceptance box or support row is promoted by this research.
Refined persisted motor-source full gate passed separately.

# Qualified persisted motor speed implementation — 2026-09-17

Published source `4a647fe` on PR #81 after full local gate exit0. Remote branch
and PR head were independently read back at that exact SHA. Hosted run35207150736
is queued for this new source; preceding436f413 success is a separate checkpoint.
No independent cloud verdict covers this new source.

Separate qualified feed/backfeed capabilities/defaults now resolve per field,
persist in explicit profile3/queue2/ticket3 formats, bind immutable prepared jobs
and reach the native inert pipeline as one complete ^PR tuple. Legacy bytes and
unknown reference facts remain unchanged. 210Core debug tests and the earlier new native
case passed; missing-workflow handoff and preliminary-reader regressions were
reproduced then restored/fixed. Initial full gate passed89/209/274 before refinement. The two-test secondary
state/default-drop regression reproduced3 failures; refined motor metadata now
uses notExplicitlyControlled and decoded controls must match effective bound
defaults. All210Core tests pass; refined full native gate passed exit0:89/210/274debug/release plus both oracles,
twelve CLI cases, inert ABI/pipeline, native/signature/ARM/min26/packaged equality. See
`validation/M3-PERSISTED-MOTOR-SPEEDS-2026-09-17.md` for exact boundaries and
remaining gates. Additional partial M3-AC02/03/11,M2-AC08,M4-AC12 only; no
physical isolation/qualification or production adapter claim. B remains frozen.
Preceding published436f413 hosted run35205027228 passed; new source not covered
by that checkpoint or the earlier final cloud review.

# Offline documented control encoder — 2026-09-17

Published source436f413 on PR #81; changed-head hosted run35205027228 is
active. Earlier exactdf657e9 hosted run35204155422 passed. These are separate
source checkpoints; no cloud verdict covers the new encoder.

New explicit typed fragment mapping covers print/feed/backfeed, absolute integer
darkness with relative normalization, thermal method, gap/mark tracking, home,
shift, top, width and tear-off using R45 primary public tables. Each requested
kind requires supported qualification; model bounds apply independently. Input
conflicts/duplicates/output limits fail without returned partial bytes. Five
focused tests pass, original accelerator passed. Full native gate passed exit0:
89Python/202Core/273Mac debug/release, both132/180 oracles, twelve CLI cases,
inert ABI/pipeline and nested signatures/ARM/min26/packaged equality.
Ordinary GC420d admission is unchanged; this is not a qualified/persisted profile
or production adapter. Remaining codec/snapshot integration, continuous length
semantics, accessory hardware and physical isolation are explicit in
`validation/M3-DOCUMENTED-CONTROL-ENCODING-2026-09-17.md`. Partial M3-AC03/04/12;
M3-AC03 stays unchecked. B remains frozen. No printer/scheduler/privilege action.

# Control coverage audit and next implementation — 2026-09-17

Source inspection at published df657e9 identifies the full ordinary control gap:
only tear-off and print speed are currently emitted; darkness/tracking/geometry
fail explicitly and feed/backfeed speeds have no typed request/default fields.
See `validation/M3-CONTROL-COVERAGE-AUDIT-2026-09-17.md`. M3-AC03 stays unchecked.
Next independent slice is cited offline typed control representation/validation,
including all snapshot/codec boundaries, while preserving unqualified production
reference rejection. Actual backend/USB integration still follows ADR 0003 and
M1 evidence. B candidate unchanged. No broad completion claim.

# Current offline status decoder slice — 2026-09-17

On the existing PR #81 branch, a pure bounded legacy ~HS decoder exposes typed
observations only after explicit support, with distinct unavailable states for
unknown/unsupported/missing input. Fixed-width three-string framing, 64KiB cap,
flags, reserved constants and numeric fields validate before any snapshot.
Opaque fields are discarded and default diagnostic descriptions/dumps redact
snapshot data. No query, I/O, profile mutation or print-completion inference.
Six focused tests pass, including all nonempty truncated prefixes and twelve
independent flags; zero-batch status does not confirm or replay a transmitted job.
See `validation/M3-OFFLINE-HOST-STATUS-2026-09-17.md` and R44 provenance.
Full local checks passed exit0: 89Python/197Core/273Mac debug/release, both
independent oracles, twelve CLI cases and inert/signature/packaged checks.
Published at df657e9 on PR #81 after preceding exact406d6a4 hosted
run35203016675 passed, including packaged worker equality and native checks.
Exact status-source run35204155422 passed with retained native/oracle/packaged
evidence; new documented-control source hosted checks pending. No later-source independent
review claim. Actual GC420d
status/channel/freshness/coordinator and physical evidence remain unobserved.
Additional partial M3-AC01/09/12 only. Frozen B candidate unchanged; no privilege,
queue, device, merge, third review request or binary release action.

# Latest hosted checkpoint and next status work — 2026-09-17

Hosted run35202180091 passed at exact `c3e03af`, with retained log confirming
273 native tests, both132/180 oracles, twelve benchmark CLI cases and packaged
worker equality. The following compression performance source passed its full
local89/191/273debug/release gate and is now ready for publication on PR #81.
The earlier cloud review remains scoped to a370e05/base77c29ff.

Next independent task: bounded offline legacy host-status decoding. Public Zebra
~HS framing returns three strings; some fault conditions suppress replies.
Missing/unsupported/unverified replies must remain unknown, never healthy or
zero. General status is not a job-specific print receipt. The decoder must drop
opaque private fields, validate framing/counts/flags, reject oversized/truncated/
malformed input, preserve observations separately from configured defaults,
and add no device query or transport I/O. Current GC420d query/channel support
remains unobserved. First physical compression remains OFF; B remains frozen.

# Current experimental compression performance slice — 2026-09-17

Published previous lease/benchmark stack at `c3e03af` on PR #81. Its exact-head
hosted run35202180091 remains active; previous8c041aa hosted success is separate.
The next performance slice avoids per-run temporary Data and per-byte nibble
arrays without changing command bytes, count/literal choices or output limits.
Six compression tests pass before/after, including new explicit count boundaries.
A second twenty-iteration reference report observes analytic ASCII p95 falling
from45.358ms to8.795ms while all six output sizes remain unchanged. This is
informational; analytic compression still costs about2.4x plain encoding for
roughly5% output reduction, so production and first physical compression stay OFF.
See `validation/M2-COMPRESSION-FASTPATH-2026-09-17.md` and raw reports.
Full local checks passed exit0: 89Python/191Core/273Mac debug/release, both
unchanged oracles, twelve CLI cases and inert/signature/packaged checks.
Publication waits for the already-active preceding hosted run. Cloud
review applies only to a370e05/base77c29ff; no later source verdict is inferred.
Frozen B remains unchanged; no queue/privileged/device mutation or publication.

# Current encoding benchmark slice — 2026-09-17

Exact-head hosted run 35200866409 passed at preceding `8c041aa`; its retained
log confirms native 269-test suites, both oracles and packaged worker equality.
The validated lease commit is still local, waiting to publish with this coherent
benchmark follow-on. A finite lab command measures plain/ASCII encoding on three
synthetic 4x6 patterns, checking full byte equality outside each timed interval.
Twelve release CLI cases and three Python schema tests pass. Twenty-iteration
reference report shows very large savings for repeated content, but only about
5% bytes and roughly13x slower encoding on the analytic pattern. Production
selection remains plain hex; no hardware/firmware throughput claim.
See `validation/M2-ENCODING-BENCHMARK-2026-09-17.md` and its exact raw report.
Full local checks passed exit 0: 89 Python / 190 Core / 273 Mac debug/release,
both independent/inert/signature/packaged checks and twelve CLI benchmark cases
per configuration. Both coherent commits are ready to push. The preceding
hosted pass does not validate the
later lease/benchmark source; second cloud review covers only a370e05/base77c29ff.
B remains unchanged and separately frozen. No merge/release.

# Current lease namespace admission slice — 2026-09-17

Previous diagnostic fix was pushed as `8c041aa` on PR #81. Exact-head hosted
run 35200866409 remains active; no hosted success is inferred. The next safe
follow-on validates a private effective-user-owned 0700 lease root and empty
0600 lock, opens descriptor-relative and checks both named inode bindings
before/after flock. Old six-test run reproduced five failures; all eight fixed
lease tests pass, including replacement at opened/locked checkpoints and
reacquisition after rejection. Required full local gate passed exit 0:
86 Python / 190 Core / 273 Mac debug/release, both independent/inert/signature/
packaged checks. Publication waits for the already-active hosted run.
See `validation/M3-LEASE-NAMESPACE-ADMISSION-2026-09-17.md`.
The trusted owner must preserve the namespace throughout delivery; installed
scheduler/ownership/USB/physical claims remain open. Additional partial
M3-AC07/08/12 only. Do not supersede the active hosted run merely to publish.
Second cloud review covers a370e05/base77c29ff, not these later source changes.
B remains its original separately frozen candidate; no privileged action here.

# Current identity diagnostics slice — 2026-09-17

Prior complete-job handoff was pushed as `052e83e` on PR #81. Exact-head hosted
run 35200301828 is active; earlier a370e05 run was superseded/cancelled, not passed.
A new shared diagnostic policy covers StableConnectionIdentity, RawTCPEndpoint
and USBPrinterObservation. Three old-code tests reproduced fourteen assertion
failures; corrected 14 profile / 15 TCP / 6 registry focused tests pass.
Typed values, private codec and transport behavior remain explicit and unchanged;
routine descriptions and structural dumps expose no stored identity fields.
The full required local gate passed exit 0: 86 Python / 190 Core / 269 Mac
debug/release, both independent/inert/signature/packaged checks. See
`validation/M3-IDENTITY-DIAGNOSTIC-REDACTION-2026-09-17.md`.
Additional partial M3-AC12 only. Second cloud review is clean at a370e05/base
77c29ff and does not cover later complete-job/redaction source. No merge/release.
The frozen B candidate is not replaced by normal package builds.

# Current complete-job delivery handoff — 2026-09-17

Published previous delivery fix: `a370e05` on PR #81, base `77c29ff`.
Exact-head hosted run 35199700601 is active, with preflight success and native
checks running. The second/final review is clean at base `77c29ff` / head
`a370e05`: reviewer thumbs-up, no inline findings or review threads. That
review does not cover the following new source changes.
The next coherent follow-on binds `PreparedJobPayload` bytes/profile directly
into the existing tracker and TCP adapter. Nine focused portable and fourteen
native TCP tests pass, including pre-write equal-size substitution rejection,
exact ordered two-label loopback equality and all failure-boundary snapshots.
The required full local gate passed exit 0: 86 Python / 189 Core / 267 Mac
debug/release, both independent/inert/signature/packaged checks. This follow-on
is ready for publication; its changed-head hosted evidence remains pending.
See `validation/M3-COMPLETE-JOB-DELIVERY-BINDING-2026-09-17.md`.
No production lease/scheduler/USB/physical claim is made. B remains a separately
frozen administrator experiment, not replaced by these rebuilds.

# Current independent delivery slice — 2026-09-17

On the existing PR #81 branch, the shared delivery loop now bounds each copied
write window to 64 KiB and treats invalid sink byte counts as delivery uncertainty,
including a known zero-byte prefix. This preserves exact immutable payload order
and prevents automatic replay based on invalid accounting. The old eight-test
focused run reproduced 12 assertion failures; all eight corrected tests pass.
Required full local checks passed exit 0: 86 Python / 188 Core / 265 Mac
debug/release, both independent/inert/signature/packaged checks. The fix was pushed as `a370e05`; its exact-head hosted checks and second
review was clean at that exact pair; hosted outcome remains pending.
See `validation/M3-BOUNDED-WRITE-WINDOWS-2026-09-17.md`.
PR #81 first review is clean at head `52ba93f` / base `77c29ff`: reviewer
thumbs-up, no inline findings or review threads. Hosted run 35198999638 remains
verified active at that head; no hosted outcome is inferred. The separately frozen B
candidate remains at its original hashes/checkpoint while the maintainer performs
the administrator step. No queue/job/device/privileged mutation is inferred.

# Current GUI blocker correction — 2026-09-17

Issue #80's native allocation regression reproduced height 0 in the old editor.
The fixed editor reserves a finite viewport and scrolls details inside it;
31 focused native editor/bootstrap/layout tests pass, including three widths.
Visible millimeter labels retain the existing generation-bound callbacks.
Corrected app build/signatures/packaged equality passed exit 0; the local
maintainer retest candidate is `artifacts/setup-app.N8tFGX`. Full local gate at source `f665d36` passed exit 0: 86 Python / 185 Core /
265 Mac debug/release with both independent/inert/signature/packaged checks;
first review is clean at `52ba93f` / `77c29ff`, with hosted checks running.
The maintainer reports **issue #80 part A passed** on macOS Golden Gate
27.0 with that local artifact. Full accessibility, Tahoe, scheduler, download
and physical acceptance remain open. See `validation/M5-EDITOR-LAYOUT-2026-09-17.md`.
The withdrawn preview must not be used for acceptance. No replacement public
release, queue, device or administrator action is authorized by this correction.

# Active independent implementation — 2026-09-17

The maintainer attempted the separate issue #80 manual Mac test and reported
corrupted/overlapping layout after PDF selection in the withdrawn preview;
that failure was corrected and local section A subsequently passed on macOS27.
The broken preview release and GitHub tag were removed at their explicit
request and read back absent. Implementation continues. No additional queue/device/privileged action is
inferred from that parallel activity.

M2.5 experimental ASCII compression is in progress on
`codex/m2-ascii-graphic-compression`, based on PR #79 `77c29ff`.
The ordinary prepared-job path remains plain hex, and the original oracle is
unchanged. Five focused Swift and four Python tests pass. Full local CI-equivalent
checks passed exit 0: 86 Python / 185 Core / 264 Mac debug/release, both
independent/inert/signature/packaged checks. Actual local host is macOS 27.0,
not a new Tahoe qualification. PR #81 first review at `52ba93f` / `77c29ff`
is clean; exact-head hosted CI is running.
See `validation/M2-ASCII-COMPRESSION-2026-09-17.md`. Firmware/profile selection,
broader GUI/accessibility, administrator scheduler and physical gates remain
unperformed; the specific corrected local offline section A passed.

# Current implementation handoff — revision 3

Swift CI cache slice: see [cache evidence](validation/M0-SWIFT-CACHE-2026-09-17.md).
Main pushes alone save toolchain-isolated build caches; PRs restore only. All
existing validation remains mandatory. Hosted cold/warm timings remain pending.


PR #58 second-pass finding 4025638071 exposed review resurrection after an
unsaved edit/undo. The current correction clears acknowledgements on every
successful draft mutation/reload and binds displayed review to a checked edit
generation, rejecting old callbacks even when profile/bitmap values match again.
40 focused native tests passed, including the real-worker undo regression.
At `501cdf1`, full local validation passed exit 0 with 67/173/213 debug/release,
accelerator/independent/inert/signature and packaged-worker equality checks.
Corrected hosted CI is pending. Hosted 35091595114 passed the preceding
`a1e1f58`, not this correction. No third review request or merge is authorized.
The dependent profile-transfer slice remains held until this fix is integrated.

PR #59 capacity correction `a1cf439` passed the full local gate exit 0 with
67/173/223 debug/release, accelerator/independent/inert/signature and packaged
worker equality checks. This supersedes corrected-local-gate pending statements
below. Corrected hosted/second review pending; no installed/GUI/hardware result.

PR #59 first finding 4025900013 is corrected locally with atomic bounded-category
capacity admission: public workflow saves hold a validated directory-relative
nonblocking flock through count/rename and preserve the unchanged 256-record cap.
Exact retries remain reconcilable at capacity; contention and capacity errors
are distinct, with no automatic retry or destructive repair. 39 focused native
tests passed; full corrected local gate/hosted/second review pending. See
`validation/M4-PROFILE-TRANSFER-2026-09-16.md`. Discovery WIP `30c1b46` is pushed
but has no PR; integrate this correction and run its combined gate before promotion.

Issue #78 speed-boundary fix is in progress on `codex/m3-control-speed-boundary`,
based on PR77 `7d54fe3`. A public-profile/resolution old-code regression reproduced
three rejected-speed assertion failures; the baseline encoder now independently
enforces documented2/3/4, without clamping. All19focused control tests pass; full
local `bff05f4` passed exit0: 82 Python/180 Core/264 Mac debug/release, both
independent/inert configurations, signatures and packaged equality. Own hosted
35127863509 passed exact `a2c49ff` with inspected both180Core/264Mac, both14filter,
signature and packaged-byte logs. First review clean at base `7d54fe3` / head
`a2c49ff`, no findings/threads. Later evidence-only checks are not inferred from
this prior run. See `validation/M3-CONTROL-SPEED-BOUNDARY-2026-09-16.md`.
No physical qualification or expanded model/control support is claimed.

Issue #76 follow-up is in progress on `codex/m3-config-root-alias`, based on
PR #75 `cb86196`. A native one-test/six-failure old-code regression shows all
three public immutable configuration stores accept final-dot aliases. The shared
initializer now rejects them before mkdir/open; all 35 focused store tests pass.
Full local `8ac3bbe` gate passed exit0: 82 Python/178 Core/264 Mac debug/release,
both independent/inert configurations, signatures and packaged equality. Own
hosted35125332565 passed exact `48c07b4` with inspected264Mac/both14filter/
signature/packaged logs. First review clean at base `cb86196` / head `48c07b4`,
no findings/threads. No records/schema/bitmap/oracle or M1 frozen bytes change.
Later evidence-only publication checks are not inferred from this prior run.
See `validation/M3-CONFIGURATION-ROOT-ALIASES-2026-09-16.md`.

M1 direct null-output correction is in progress on `codex/m1-null-output-descriptor`,
based on PR #74 `3852e21`. The new native direct-stdout regression fails on the
old frozen filter; public upstream CUPS uses this output route for the null URI.
The exception is restricted to matching root-owned kernel-null identity, not
generic character devices or POLLNVAL. Original pipe deadlines remain required.
See `validation/M1-NULL-OUTPUT-DESCRIPTOR-2026-09-16.md`. All 14 focused filter
cases and full `ead620c` local gate passed exit 0: 82 Python/178 Core/263 Mac
debug/release, both independent/inert runs, signatures and packaged equality.
Draft PR #75 exact `f691d24` hosted 35123623789 passed; inspected logs verify
both native configurations, both 14-case filter runs, signatures and packaged
equality. First review is clean at base `3852e21` / head `f691d24`, no findings
or threads.
Latest evidence-only `cb86196` hosted35124659080 also passed, with fetched logs
verifying both263Mac configurations, both14filter cases, signatures and packaged
equality. This supersedes any older latest-head running status; frozen bytes are
unchanged. The finite M1 experiment still awaits the actual OS administrator session.
A separate private corrected copy has matching hashes and passes
signature/PPD checks, read-only preflight/absent-queue query and direct-null
committed-fixture file/stdin ABI. It remains NOT APPROVED FOR INSTALLATION,
pending OS administrator session and finite baseline; snapshot ownership is not
privileged provenance. The previous frozen candidate is superseded for execution.
No scheduler job, queue installation, device access or physical print occurred.

PR #74 follow-up: final dot-root aliases are rejected before namespace creation.
The new regression reproduced three failures, then all 53 focused native store
tests passed. This source guard is newer than the historical 5ff59b1/a3952ba
full/hosted/first-review checkpoints below. Corrected full `d2b8085` passed exit 0:
82 Python/178 Core/263 Mac debug/release, both independent/inert runs, signatures
and packaged equality. Corrected exact `3852e21` hosted 35122588722 passed;
fetched logs verify both native configurations, signatures and packaged equality.
Second review is clean at base `b4d78e8` / head `3852e21`, with reviewer thumbs-up
and no inline findings/threads. No third review or merge.
Prior evidence-only 6fe7508 hosted 35119811256 passed, but did not
contain the guard. No installer, queue/job or physical-printer action occurred.

The accepted-job namespace slice now requires accepted-jobs/root/containing
directory barriers on initial and identical publication, with descriptor/name
bindings before and after synchronization. Three old-code regressions reproduced
nine assertion failures; corrected 51 tests passed, then the added during-barrier
replacement test brought the passing focused set to 52. All failures retain
explicit commit uncertainty, exact source bytes and advanced lifecycle state.
Full local gate at `5ff59b1` passed exit 0: 82 Python/178 Core/262 Mac
debug/release, both independent accelerator/inert runs, signatures and packaged
PBM/ZPL equality. Own hosted 35118943004 passed at exact `a3952ba`, with fetched
logs verifying both native configurations and independent/inert/signature/
packaged checks. First review is clean at base `b4d78e8` / head `a3952ba`,
with reviewer thumbs-up and no findings/threads. No merge; no scheduler/USB/physical acceptance is
inferred. See `validation/M3-ACCEPTED-NAMESPACE-BARRIERS-2026-09-16.md`.

Parent #73 latest `b4d78e8` hosted 35116981496 passed with inspected 82 Python/
178 Core/258 Mac debug/release and independent/inert/signature/packaged checks.
Source review is clean at base `fa6c247` / head `03992fd`; later edits are evidence
only. No merge. This supersedes the earlier latest-head pending status.

The new developer-only readback helper reuses native CUPS, with a verified local
socket, controlled environment, cumulative 20-second/output bounds and immutable
read-only request literals. It can inspect only absent experimental queue or
the exact expected held PDF; no mutations exist. All 15 final focused Python tests,
including the real native Unix-socket HTTP fixture, and the live absent-queue
query passed. First full `66ab5db` gate passed 81/178/258 debug/release, but a
subsequent thrown termination fault reproduced an unbounded context-wait fallback.
Explicit bounded cleanup corrects it, with distinct termination-unconfirmed
failure and closed pipes. Corrected full gate at `eb46f13` passed exit 0:
82 Python/178 Core/258 Mac debug/release, both accelerator runs, inert ABI and
pipeline checks, local signatures and packaged-worker PBM/ZPL equality. Own
hosted run 35115902706 passed at published `03992fd`: fetched logs verify the
same native counts, accelerator/inert checks, signatures and packaged equality.
First review is clean at base `fa6c247` / head `03992fd`, with reviewer thumbs-up
and no findings/threads. No merge. Actual held-job mode remains
NOT RUN. See `validation/M1-READONLY-IPP-READBACK-2026-09-16.md`.

Parent #72 exact `fa6c247` hosted 35112614847 passed with 178 Core/258 Mac
debug/release, 12 filter ABI cases per mode, signatures and packaged equality.
First review is clean at base `889472c`, no threads/findings; no merge. The private
warning-filter candidate checks pass, but noninteractive OS authorization is
unavailable. No administrator apply, queue/job or device I/O occurred. These
terminal results supersede the historical pending publication entries below.

The current M1 preparation slice corrects a real observability mismatch: the
host uses LogLevel warn, but the previous INFO filter marker is documented as
error-log-visible only at debug2. The discard-only filter now warns once that
the experiment produced no physical printing, with exact safe schema-2 metadata
and an ABI-validated numeric job ID for private scheduler correlation. All 12
focused filter ABI cases and one inert pipeline passed. Full local gate at
`a5fa614` passed exit 0: 67 Python/178 Core/258 Mac debug/release, both
accelerators with 12 filter cases per mode, independent/inert/signature and
packaged-worker PBM/ZPL checks. Own hosted/review await publication.
No global logging is changed and no installation/job
is run. The earlier private frozen snapshot is marked superseded, not replaced;
new review/validation/freeze is required before execution. See
`validation/M1-DISCARD-OBSERVABILITY-2026-09-16.md` and updated finite procedure.

Parent PR #71 exact `889472c` hosted 35111712826 passed; fetched logs verify
178 Core/258 Mac debug/release, local signatures and packaged-worker PBM/ZPL
equality. Its actual final-dot synthetic barcode tests pass on hosted macOS too;
no installed/physical acceptance or merge is inferred.

The new test-only quality slice decodes the supplied synthetic Code128 and QR
symbols from all three final 813 x 1219 bitmaps at one pixel per printer dot.
All 15 focused pipeline tests passed, including six exact payload checks and
a same-size blank negative control. Full local gate at `c9f58fb` passed exit 0:
67 Python/178 Core/258 Mac debug/release, both accelerators, independent/inert
checks, local signatures and packaged-worker PBM/ZPL equality. Own hosted CI
awaits publication; no extra review for this test/documentation-only slice.
Product rendering/encoding/detection code, fixtures and the independent decoder
are unchanged. See `validation/M2-FINAL-BITMAP-BARCODES-2026-09-16.md`.
No physical image-quality acceptance is added.

PR #70 exact `59f6158` hosted run 35110010986 passed: logs verify 178 Core and
257 Mac debug/release, local signatures and packaged-worker PBM/ZPL equality.
PR #69 corrected exact `c0619e4` hosted run 35109064959 also passed with 253
Mac debug/release and signature/packaged checks; its second review is clean.
These verified terminal results supersede the historical pending entries below.
Neither PR was merged. Administrator M1, maintainer GUI, actual production
identity/access, USB and physical printing remain unverified.

The current test-only TCP slice adds explicitly loopback-bound native peers for
real stopped-reader backpressure, reset after observed prefix, exact prepared
format reassembly across variable reads, and owned non-listening-port failure.
The production adapter/state machine are unchanged. Twelve focused tests and the
final descriptor-hygiene repeat passed. Parent PR #69's reviewed crop/media fix
is inherited; all 61 combined focused native tests passed exit 0. Combined full
local gate at `b9c0255` passed exit 0: 67 Python, 178 Core and 257 Mac
debug/release, accelerator/independent/inert checks, signatures and packaged-worker
PBM/ZPL equality. Own hosted CI awaits publication; no extra correctness review
for this test/documentation-only slice.
M3-AC05 stays open and no
network-printer/scheduler/USB support is inferred. See
`validation/M3-REAL-LOOPBACK-FAULTS-2026-09-16.md`.

PR #69's first review finding 4027048607 is reproduced and corrected: native
page geometry and direct selected rendering now share the effective CropBox /
MediaBox intersection. Three every-dot regressions cover expanded crops,
effective-coordinate selection, non-square partial overlap and disjoint rejection.
All 49 focused native renderer/extraction/pipeline tests passed exit 0. Corrected
full local gate at `68264a6` passed exit 0: 67 Python, 178 Core and 253 Mac
debug/release, accelerator/independent/inert checks, local signatures and packaged
worker equality. Corrected hosted/second review await publication.

worker equality. Corrected exact `c0619e4` hosted 35109064959 is live; second
review is clean at unchanged base `4a857a4`. Finding 4027048607 is replied to,
usefully voted and resolved; no merge.
Original exact `03ea2fc` hosted 35106871876
passed 178 Core/250 Mac debug/release and signature/packaged checks, but did not
cover this edge case. See `validation/M4-CROP-INTERSECTION-REVIEW-2026-09-16.md`.

The current test-only TCP slice adds explicitly loopback-bound native peers for
real stopped-reader backpressure, reset after observed prefix, exact prepared
format reassembly across variable reads, and owned non-listening-port failure.
The production adapter/state machine are unchanged. Twelve focused tests and the
final descriptor-hygiene repeat passed; full gate awaits the parent PR #69
crop/media review correction. This local work is preserved, not published ready.
M3-AC05 stays open and no
network-printer/scheduler/USB support is inferred. See
`validation/M3-REAL-LOOPBACK-FAULTS-2026-09-16.md`.

The current automated extraction slice exercises the supplied native, Letter and
A4 originals through separate immutable workflow bindings and the complete
accepted/prepared/inert pipeline. It preserves source geometry and original
bytes while binding the same 4x6 stock; changed-size/layout and absent bindings
fail before acceptance. Direct selected-rectangle mapping removes avoidable
full-sheet expansion rounding: Letter/A4 now agree at every dot and complete
ZPL byte. All 46 focused native renderer/extraction/pipeline tests passed exit 0.
Full local gate at `4ebfd859` passed exit 0: 67 Python, 178 Core and 250 Mac
debug/release, both accelerator modes, independent/inert checks, local
ARM/minimum-26 signatures and packaged-worker PBM/ZPL equality. M4-AC13 is now
automatically evidenced; M4-AC01's full editor/option path and every I/H gate
remain open. Own hosted CI/review await publication. See
`validation/M4-THREE-REFERENCE-PIPELINE-2026-09-16.md`.

PR #68 exact `4a857a4` hosted run 35104542457 passed: logs verify 178 Core/248
Mac debug/release, local signatures and packaged-worker equality. First review
is clean at base `3c159cf`; no merge. PR #67 exact `3c159cf` hosted 35103403532
passed with 247 Mac debug/release and signature/packaged checks, first review
clean. These current results supersede the earlier pending publication entries.

Private printer-profile version 2 adds explicit validated configured defaults;
version 1 retains its canonical bytes and empty defaults. Resolution now follows
job > workflow > printer, never read-only observations. The real immutable
accepted/prepared store path retains speed 2 after a later default-4 revision and
active-queue change; wrongly relabeled schema references fail. Thirty-five core
and 63 native focused tests passed, including read-only observation isolation;
Full local gate at `00180d3` passed exit 0: 67 Python, 178 Core and 248 Mac
debug/release, both accelerator modes, independent/inert checks, signatures and
packaged-worker PBM/ZPL equality. Own hosted/review remain pending. No new unqualified
controls, migration, queue install or physical acceptance. See
`validation/M3-CONFIGURED-PRINTER-DEFAULTS-2026-09-16.md`.

The actual setup app now offers an explicit state-only offline diagnostic copy
action. A fixed boolean allowlist excludes documents, identifiers, paths and raw
errors, and explicitly establishes no scheduler/install/hardware acceptance.
Implementation `9691a61` passed the full local gate exit 0: 67 Python, 173 Core
and 247 Mac debug/release, accelerator/independent/inert checks, local signatures
and packaged-worker equality. The UI-only clipboard-sharing notice correction
`97c8a1c` passed all three focused tests and rebuilt-app/nested-worker signature
and PBM/ZPL checks; artifact `artifacts/setup-app.8rTnRO` is local only. Own
hosted CI/review remain pending. GUI clipboard operation is NOT RUN. See
`validation/M5-OFFLINE-DIAGNOSTICS-2026-09-16.md`. The earlier maintainer manual
editor check still uses its separately pinned artifact and does not require this
new action or another build.

Current parent results: PR #63 corrected exact `2d90797` hosted 35100917390
passed and second review is clean. PR #64 exact `0697595` hosted 35101596096
passed and first review is clean. PR #65 exact `be346a8` hosted 35102242434
passed with 244 native tests debug/release, signatures and packaged equality
verified in logs. Documentation PR #66 exact `03a8d8f` hosted 35102473931 passed.
No merges occurred; actual GUI, administrator M1, production identity/access,
USB delivery and physical acceptance remain unproven.

## Earlier slice checkpoints — historical status

The following entries preserve the sequence of work. Their pending/live claims
describe those earlier checkpoints, not current blockers; the verified current
results above supersede them. Unperformed GUI, scheduler and hardware criteria
remain open and are never superseded by portable or hosted test success.

The finite offline editor check now has Finder-only steps, exact supplied Letter
crop values, artifact identity and a short result template in
`validation/M5-OFFLINE-EDITOR-READINESS-2026-09-16.md`. The maintainer has offered
to perform it; observations remain NOT RUN. Hardware confirmations must stay
unchecked and no queue, scheduler job, unattended approval or print is permitted.
Documentation-slice validation passed: repository preflight, 67 Python tests,
173 Core and 244 Mac debug tests. No product source changed. PR #64 hosted run
35101596096 passed exact `0697595`, with 243 native tests debug/release and
signature/packaged equality verified in logs; its first review is clean. PR #65
hosted 35102242434 remains live. No installed or physical acceptance follows.

An additional actual-size `/UserUnit` discriminator holds raw page geometry and
vector artwork constant and verifies every dot as units 1 and 2 produce different
physical extents. All 26 renderer tests and the pre-change accelerator suite passed;
Full local gate at `c93e572` subsequently passed exit 0: 67 Python, 173 Core
and 244 Mac debug/release, both accelerator modes, independent/inert checks,
local signatures and packaged-worker PBM/ZPL equality. Own hosted publication
remains pending. Existing compensated fixtures and oracle are unchanged. See
`validation/M2-USERUNIT-EXTENT-2026-09-16.md`.

Parent PR #63 corrected hosted run 35100917390 passed exact `2d90797`, including
237 native Mac tests debug/release, local signatures and packaged equality.
Second review is clean at unchanged base/head; its sole evidence finding is
resolved. PR #64 hosted run 35101596096 and first review remain live. No merge
or scheduler/GUI/physical acceptance follows.

Native location-only barcode integration reuses the corrected Quartz analysis
raster and existing deadline-supervised child. Explicit version-2 requests bind
barcode facts to requested pages; default border-only behavior stays version 1.
Saved-profile reopening and synthetic accepted/prepared/inert delivery now request
the detector where immutable barcode checks require it. Thirty-seven focused
native tests pass, including independent supplied QR placement, observed-empty
instructions, unchanged original-source prepared bytes and pre-acceptance mismatch
rejection. Implementation `7dd55d3` passed the full combined local gate exit 0:
67 Python, 173 LabelCore and 243 LabelMac tests in debug/release, both accelerator
modes, independent/inert checks, local signatures and packaged-worker PBM/ZPL
equality. Own hosted/review are pending; network-disabled,
minimum-runtime, GUI and physical acceptance remain open. No payload fields are
read and no barcode bounds become a guessed crop. See
`validation/M4-NATIVE-BARCODE-LOCATIONS-2026-09-16.md`.
The earlier owned barcode stash has been restored after the placement local gate
passed; it is not an outstanding recovery item.

Placement implementation `38fcee1` passed the full local gate exit 0:
67/173/237 debug/release, both accelerator modes, independent/inert checks,
local-ad-hoc signatures and packaged-worker PBM/ZPL equality. This clears the
local combined-gate hold below. Hosted run 35100066256 passed exact f1912b3
with 237 Mac tests debug/release and signatures/packaged equality; first review
found a stale local-gate clause corrected here. Second review, GUI, scheduler,
physical/scanner acceptance remain pending. Existing prepared bytes are not
replayed, and former analysis anchors are not silently migrated/requalified.

Shared Quartz placement correction reproduces/fixes centered raw-point-sized
rendering instead of planned dot enlargement, incomplete unequal-pitch extent,
and reversed odd top/bottom spare-dot placement. Thirty-four focused native tests
pass, including independent supplied-fixture frame coordinates at 8 dots/mm.
The original fixture and corrected actual Quartz image were visually inspected;
no physical/scanner result follows. Full combined local gate and preceding
exact-head hosted CI passed as recorded above; correction review remains pending.
See `validation/M2-EXPLICIT-QUARTZ-PLACEMENT-2026-09-16.md`.
The barcode work resumed after the shared fidelity fix passed and is now committed;
there is no outstanding stash. Parent #62 exact 4a39317 hosted 35098760337
passed; second review is clean at unchanged base/head and both findings resolved.

PR #62 first-review remediation invalidates displayed draft edit callbacks when
a revision is successfully saved; an idempotent saved retry does not advance
the generation. Eighteen focused editor tests and the full local gate passed
exit 0: 67 Python, 173 LabelCore and 234 LabelMac tests in debug/release,
independent/accelerator/inert checks, ad-hoc signatures and packaged-worker
equality. Hosted run 35097361258 passed the preceding exact 373c119 head;
the correction requires new exact-head hosted validation and second review.
Native interaction, administrator installation and printer evidence remain open.

Displayed-region edit fix `308f1c9` passed the full local gate exit 0 with
67/173/233 debug/release, accelerator/independent/inert/signature and packaged
worker equality checks. Its pre-fix wrong-target regression failed as recorded;
43 focused tests pass after correction. Parent #61 hosted 35096482907 passed
`9b66565` and first review is clean at unchanged base/head. Own hosted/review
and native interaction remain pending; no installed/physical result follows.

Local displayed-region binding correction reproduces/fixes stale measurement
callbacks editing a newly selected region. Native numeric/rotation/reorder/add/
remove/draw actions now bind region and edit generation; the measurement callback
retains displayed page geometry and drawing retains its starting binding.
43 focused editor/opening/bootstrap tests passed after the pre-fix regression
failed. The full combined local gate passed as recorded above; native interaction remains pending. See
`validation/M4-DISPLAYED-EDIT-BINDING-2026-09-16.md`. Parent #61 hosted/first
review completed as recorded above; no GUI/scheduler/printer evidence is added.

Integrated read-only discovery `84d397e` passed the full local gate exit 0 with
67/173/231 debug/release, accelerator/independent/inert/signature and packaged
worker equality checks. 38 focused native tests and one finite actual-reader
empty-match smoke passed. Combined local publication hold is cleared; own
hosted/review, positive-device resolution and GUI acceptance remain pending.
No service connection, identity qualification, installation or printer I/O.

Discovery integration `7ee1212` passes 38 focused native discovery/setup/store/
transfer tests. A single hard-timeout count-only smoke of the actual native
reader succeeded with zero matching interfaces/observations; positive-device
resolution and GUI remain NOT RUN. Full combined gate pending. No USB service
connection, identity qualification or printer command occurred.

The pushed parent capacity correction `6234f06` is now integrated into discovery
WIP; run its full combined gate before promotion. Parent corrected hosted run
35095948906 and second review were confirmed live. This supersedes earlier
pre-fix hold/pending status below; no parent clean review is claimed yet.

Local native read-only discovery implementation now connects a user-initiated
scan/session interface picker to setup without qualifying identity or enabling
installation. Native build and 13 focused reader/model/setup tests passed; full
combined gate is pending. Hold the discovery PR while parent #59 first finding
4025900013 is fixed: publication must enforce workflow catalog capacity under
concurrent writers. See `validation/M5-READ-ONLY-USB-DISCOVERY-2026-09-16.md`.

Finite native read-only USB registry matching returned success with empty/null
iterators for host device and interface classes in this execution context. No
device connection/serial/property-table access or printer command occurred.
This does not prove physical disconnection or qualify a stable identity; product
discovery remains unimplemented. The public SDK's successful-empty contract is
recorded with a finite reproduction in
`validation/M5-USB-REGISTRY-PREFLIGHT-2026-09-16.md`.
Parent #58 corrected hosted 35093979617 passed exact `730d65b`; logs confirm
213 native debug/release tests, signatures and packaged-worker equality.
Own #59 hosted 35094427805 and first review remain live at `04202d9`.

Latest combined transfer checkpoint `f60d11a` integrates parent review correction
`730d65b` and passed the full local gate exit 0: 67/173/219 debug/release,
accelerator/independent/inert/signature and packaged-worker equality checks.
46 focused native tests passed. Publication hold for the combined local gate
is cleared; dependent draft PR, own hosted CI/review and native-dialog validation
remain separate gates. Parent corrected hosted 35093979617 is still live.
This supersedes older held/pending combined-gate checkpoints below.

Latest local slice connects capped canonical workflow JSON import/export through
native dialog adapters. Imports get a fresh unqualified identity; exports verify
the exact own-store saved snapshot. Publication uncertainty retains/reconciles
the same candidate, not a duplicate import. Nineteen focused native tests passed,
including real-worker preservation of the current editor/preview/local approval.
At `8067779`, full local 67/173/216 debug/release gate passed exit 0 with independent,
inert, signature and packaged-worker checks. PR #58's exact-profile/displayed-preview
review correction is now integrated from `a1e1f58`; 45 combined focused native
tests passed. Combined `ac504a7` full local 67/173/218 gate passed exit 0 with
independent/inert/signature/packaged checks. Publication held again on parent #58
second-review finding 4025638071 (undo can resurrect value-bound review); fix on
that branch and integrate before publication. Parent corrected hosted 35091595114
passed `a1e1f58`; no clean second review or GUI acceptance claimed. The same finite
AX access failure occurs in an inert minimal SwiftUI fixture, with an owned
WindowServer window and no remaining live instance; cause remains unresolved. See
`validation/M4-PROFILE-TRANSFER-2026-09-16.md`. No queue,
privilege or device I/O. Noninteractive administrator authorization remains absent.


PR #58 second-pass finding 4025638071 exposed review resurrection after an
unsaved edit/undo. The current correction clears acknowledgements on every
successful draft mutation/reload and binds displayed review to a checked edit
generation, rejecting old callbacks even when profile/bitmap values match again.
40 focused native tests passed, including the real-worker undo regression.
At `501cdf1`, full local validation passed exit 0 with 67/173/213 debug/release,
accelerator/independent/inert/signature and packaged-worker equality checks.
Corrected hosted CI is pending. Hosted 35091595114 passed the preceding
`a1e1f58`, not this correction. No third review request or merge is authorized.
The fix is now integrated at `7cbbd56`; 46 combined focused native tests passed.
Its full gate must pass before publication; the earlier 218-test gate predates
this fix.

PR #58 first review found restored full-page regions could be approved without
explicit bounds/preview review. Same-branch correction requires acknowledgement
of every region's current packed preview, bound to the complete current profile;
editing/reopening makes prior acknowledgement stale. The button binds its displayed
profile and packed preview, rejecting stale clicks. 39 focused native tests passed.
Initial `5fb351e` full local 67/173/211 debug/release gate passed exit 0 with all
independent/inert/signature/packaged checks; final `a51780f` gate passed exit 0
with 67/173/212 debug/release and all independent/inert/signature/packaged checks.
Corrected hosted/second review pending. See
`validation/M4-EXPLICIT-PAGE-REVIEW-2026-09-16.md`. Original hosted run 35089709098
passed exact `39b2936`; it does not validate the correction. Parent #57 latest
35089708869 passed exact `626122d`; its source first review was clean at `5d9c2c2`.

Latest local slice connects capped canonical workflow JSON import/export through
native dialog adapters. Imports get a fresh unqualified identity; exports verify
the exact own-store saved snapshot. Publication uncertainty retains/reconciles
the same candidate, not a duplicate import. Nineteen focused native tests passed,
including real-worker preservation of the current editor/preview/local approval.
At `8067779`, full local 67/173/216 debug/release gate passed exit 0 with independent,
inert, signature and packaged-worker checks. Publication held on PR #58's first
review finding 4025449342: native-UI approval needs exact-profile region bounds/
preview review, including restoration/reopening. Fix on #58 and integrate before
publishing this dependent slice. See `validation/M4-PROFILE-TRANSFER-2026-09-16.md`. No queue,
privilege or device I/O. Noninteractive administrator authorization remains absent.

Latest local slice connects explicit non-label page confirmation and full-page
restoration to the editor's existing typed planner. Page geometry/anchors remain
validated; stale confirmation and last-output-page actions fail without mutation.
Skipped pages remain listed with reasons, and restoration appends a new region
requiring bounds/preview review. Eight portable draft and twelve native editor
tests passed, including real-worker restored preview and immutable saved history.
At `207bdb6`, full local gate passed exit 0 with 67/173/210 debug/release,
independent/inert/signature and packaged-worker equality checks. Own hosted/review
pending. Parent PR #57 hosted 35088846529 passed `5d9c2c2` and first review is clean;
subsequent `626122d` changes evidence only. See
`validation/M4-EXPLICIT-PAGE-HANDLING-2026-09-16.md`.

Latest local slice separates offline editor availability from physical readiness.
Hardware confirmations remain false; installation independently requires both
stock/tear-off confirmations plus discovered identity. Five focused setup tests
passed, including a synthetic identity's four confirmation combinations. Full
pre-merge gate passed at `753fa5a` (67/171/205 debug/release plus independent,
inert, signature and packaged-worker checks); combined `079163a` gate passed
exit 0 with 67/171/209 debug/release and all independent/inert/signature/packaged
checks. Own hosted/review pending. See
`validation/M5-OFFLINE-EDITOR-READINESS-2026-09-16.md`.
Important correction: the earlier nonempty AXWindows result had AXApplication
role and exposed menus, not a verified AXWindow. Both direct and new-instance
Launch Services probes failed the stronger window check. No GUI pass is claimed;
the exact test app namespace has no live instances. Parent PR #56 hosted run
35085759520 passed exact `ef26682`; corrected run 35088390875 remains live,
and second review is clean at unchanged base/head. PR #57 hosted/first review live.
New combined-build Launch Services probes observed one owned layer-zero
WindowServer window each, but AXWindow/control access remains unavailable.
This is stronger evidence of window creation, not GUI/VoiceOver acceptance;
both finite probes closed only owned instances, with no matching live processes
in subsequent exact-artifact inventories. See the same readiness evidence.

PR #56 first review found historical-revision collision, equal-dimension foreign
stock acceptance and unavailable detectors mislabeled as layout changes. Local
same-branch fixes use trusted latest-observed revision allocation for opening,
reload and saved edits; validate stock identity plus dimensions; reject non-border
detectors before worker admission. 52 focused native tests passed; at `4d430c3`,
the complete fail-fast local gate log confirms 67/171/208 debug/release,
independent/inert/signature and packaged-worker checks. Corrected hosted CI and
second review were pending at that initial checkpoint. See
`validation/M4-SAVED-REOPENING-REVIEW-2026-09-16.md`.
Corrected hosted run 35088390875 subsequently passed exact `e00a630`, with
208 native tests debug/release, signatures and packaged-worker equality verified;
second review is clean. No installation or physical result follows from that.
Original hosted run 35085759520 passed exact `ef26682`; it does not validate these fixes.

Latest local slice separates offline editor availability from physical readiness.
Hardware confirmations remain false; installation independently requires both
stock/tear-off confirmations plus discovered identity. Five focused setup tests
passed, including a synthetic identity's four confirmation combinations. Full
gate pending. See `validation/M5-OFFLINE-EDITOR-READINESS-2026-09-16.md`.
Important correction: the earlier nonempty AXWindows result had AXApplication
role and exposed menus, not a verified AXWindow. Both direct and new-instance
Launch Services probes failed the stronger window check. No GUI pass is claimed;
the exact test app namespace has no live instances. Parent PR #56 hosted run
35085759520 passed exact `ef26682`; independent review remains live.

Latest local slice connects saved-revision listing and Reopen with PDF in setup.
It validates the selected immutable snapshot and all original source pages/layout
through the real worker/planner before creating an unsaved correction revision.
Old qualification is retained, never inherited. The bounded descriptor-relative
catalog ignores unpublished staging and rejects unsafe/malformed candidates.
48 focused native tests passed. Initial `3118dbb` passes full local 67/171/203
debug/release, independent/inert/signature/packaged-worker checks. Final
`b836b42` passed full local 67/171/204 debug/release plus all independent/inert,
signature and packaged-worker checks. Own hosted/review pending. See
`validation/M4-SAVED-WORKFLOW-REOPENING-2026-09-16.md` for limits and finite unrun
GUI procedure. Parent PR #55 run 35084288575 passed exact `55dd7d2`, and its first
independent review is clean. No scheduler, installation or physical result added.
Native AX trust is available. A finite direct-executable GUI probe observed our
an AXApplication/menu element, not a verified AXWindow; expected-control lookup failed. All owned instances were
closed/reaped, with no button actions or hardware assertions. GUI acceptance is
unproven. Next: separate offline editing from actual stock/tear-off confirmation
and resolve the bounded accessibility traversal rather than fake hardware facts.

Current local slice connects add/remove region controls to the typed draft, with
global order, original-source child previews and immutable revisions preserved.
The last region on a page cannot be removed implicitly. At `fafd7a1`, six portable
draft and eleven native editor focused tests plus full local 67/171/194
debug/release, independent/inert/signature/packaged-worker checks passed. Own
hosted CI/review pending. See
`validation/M4-MULTIPLE-REGION-EDITOR-2026-09-16.md`. Parent PR #54's hosted run
35083659869 passed exact `2bf83ba`, and its first independent review is clean.

Latest local slice: source-page dragging now commits normalized extraction
bounds through the existing editor model, with captured region/viewport guards.
Saved-workflow edits advance an immutable revision without overwriting the old
record. Implementation `3c5b7d6` passed two portable selection and ten native
editor focused tests plus the full local 67/169/193 debug/release gate,
independent/inert/signature and packaged-worker checks. Own hosted/review pending.
See `validation/M4-DRAWN-REGION-SELECTION-2026-09-16.md` for limitations
and the finite, unrun GUI procedure. Parent PR #53 at `64a22f3` has passing
hosted run 35082704430 and a clean independent review. No queues or hardware used.

Use the implementation accelerator in [ACCELERATOR.md](ACCELERATOR.md), then the
existing milestone sequence. This revision extends revision 2 without changing
the confirmed GC420d/USB/4x6/tear-off, Tahoe 26, MIT or local-signing baseline.

M0.1 bootstrap is recorded at
`d4dad6d32c0da501e48df45404a8e19b3377d5a9`: the public
`bherila/macos-zpl-label-driver` repository was created with `main` at that
commit after a staged disclosure scan. The repository name replaces the former
generic target throughout the handoff.

On 2026-09-15, the local Tahoe ARM host passed accelerator debug/release
validation (including 34 Python tests, 47 LabelCore tests, 132 independent
ZPL/PBM/analytic round-trips, and 15 inert CUPS ABI cases). LabelMac's Core
Graphics smoke passed in debug and release; the arm64 diagnostic built with a
26.0 deployment target, was ad-hoc signed, verified, and run inertly. These
facts advance M0 automated/native-signing evidence only; they do not establish
installed scheduler, option propagation, document fidelity, hardware, or
release acceptance.

The finite M1 discard-queue experiment is authorized, but it has not run because
noninteractive administrator authorization is unavailable on the observed host.
No queue, protected path, global scheduler setting, or printer was changed.

M1 preflight on Tahoe ARM is recorded in
[M1-TAHOE-CAPTURE-2026-09-15.md](validation/M1-TAHOE-CAPTURE-2026-09-15.md).
The candidate PPDs now pass native `cupstestppd -v` with standard full-bleed
media names, and the inert probe's release build/signature were verified. The
only attempted installation action was a non-interactive authorization check,
which was denied; no backend, queue, printer operation, or global CUPS change
occurred. M1 installed-scheduler evidence remains blocked until the local
supported administrator authorization path is completed.

Reusable components now exist: canonical monochrome packing/threshold/PBM, bounded
uncompressed graphic fields, copy ordering, an offline vector CLI, an inert CUPS
ABI probe, three candidate PPDs and original synthetic PDF/HTML fixtures. Do not
rewrite these as empty skeletons. Run the offline suite before and after changes.

The portable suite is tested on Linux in debug/release; Apple-specific targets
and all actual printing remain untested here. See [ACCELERATOR-VALIDATION.md](ACCELERATOR-VALIDATION.md).
The Quartz PDF renderer, typed GC420d baseline controls, delivery-state model,
raw-TCP simulator path, cross-process lease primitive, and offline conversion CLI
are implemented with the partial evidence recorded below. The accepted production
CUPS adapter, USB delivery, extraction engine/editor, installer, and physically
qualified printer profile are not implemented or accepted.

Installation, queue changes, hardware operations, merge and publication still need
the existing authorizations. The probe supports **only** a clearly named discard
queue; successful observation must never be called a printed label. Next high-value
experiment is native Tahoe scheduler admission/options and complete source capture.

M2.1 physical geometry begins at
`e7df7ecf63f7eb71129f760802c2eca229613310`. `LabelCore` now has typed
millimetres, independent horizontal/vertical dots-per-millimetre resolution,
the documented positive half-away-from-zero dot rounding policy, and bounded
dot-canvas planning. The 4×6 GC420d planning oracle is regression-tested as
813×1219 dots, 102 bytes per row, and 124338 packed bytes. This does not yet
perform PDF box/rotation/UserUnit transformation, Quartz rendering, document
capture, queue installation, or printer delivery.

M2.1 PDF page planning extends that portable contract at
`0a4ec84c4e6a1c99cc8a4db8b62db5b361b6a60a`. `NormalizedRect` is constrained
to the upright top-left effective page box and maps once to a clipped original
PDF-box rectangle for each supported rotation. `/UserUnit` affects only
effective physical-size conversion. This is a tested planning contract; Quartz
rendering and real-PDF integration remain M2.2 work.

M2.2 begins at `dd0667288c14377e467c7f226ffdfc4085c14244`. The unprivileged
Quartz renderer accepts bounded original PDF bytes, draws one selected page to
top-to-bottom grayscale with a white background and uniform fit, and rejects
malformed, encrypted, out-of-range, annotation-bearing, or over-limit input.
Native debug and release tests verify a generated source PDF and the output-row
orientation. The renderer does not yet provide packed monochrome output, full
annotation flattening, a cancelable worker boundary, CUPS integration, or any
printer delivery.

M2.3 exact preview begins at `d8a9cbccc7dce8688945eda5df55f404a337be44`.
`MonochromeBitmap` now expands its own canonical packed, top-to-bottom,
MSB-first bytes into a display-oriented grayscale preview while excluding
non-image tail padding. A regression uses a non-byte-aligned, multi-row bitmap
to prove the exact black/white mapping. This advances the preview primitive
only; it does not yet bind Quartz output to thresholding, provide a documented
dither policy, encode a complete production format, or deliver a job.

M2.3 now binds bounded Quartz output to that canonical bitmap at
`87ade157098e340483c96dadbaf8eee017dec5bc`. `QuartzPDFToMonochrome` consumes
the original-PDF renderer's top-to-bottom grayscale `Data` with its exact
stride and applies the deterministic threshold directly into the encoder-input
bitmap; no thumbnail, preview, resampling, or I/O participates. Portable
stride/threshold tests and a native generated-PDF end-to-end test cover the
non-byte-aligned final row and preview equivalence. Dithering, mixed-content
policy, broader PDF-semantic fixtures, complete ZPL preparation, cancellation,
queue integration, and printer delivery remain unimplemented or unvalidated.

M2.3 conversion policy begins at `a62bb9914b79512d25c6b52ed6fa74d1e876da09`.
`MonochromeConversion` makes the choice explicit: text/barcode content uses a
documented strict cutoff, while photographic content uses a fixed, top-left
anchored 4×4 ordered screen. Both consume validated top-to-bottom grayscale
data and produce the same bounded canonical bitmap. Regression cases cover the
cutoff boundary, dither phase, pure black/white endpoints, source-stride
validation, and non-byte-aligned output. A typed job-ticket schema that binds
this policy to user configuration, mixed-region segmentation, physical output,
and scanner validation remain future work.

M2.2 fixture evidence extends at `4c5951bed6f7d5484901e7119c98bf1b2f390140`.
The native test now consumes the supplied, integrity-checked `user-unit` PDF
rather than a regenerated equivalent. Its two physically equivalent pages
produce the identical thresholded packed bitmap—the actual encoder input—even
though Quartz's antialiased grayscale edge samples are not a stable raw-raster
golden. This is a focused original-source/UserUnit regression, not a complete
claim for all PDF semantics, crop extraction, annotation appearance, or physical
label fidelity.

M2.2 crop-box-origin coverage extends at `a05ece360ab1a780b1ab74f37e9c03b7f889c12d`.
The same native packed-bitmap oracle now consumes the supplied `box-origins`
fixture. Its shifted-positive and shifted-negative effective crop boxes yield
identical final packed dots, proving that the Quartz path does not treat a
nonzero page origin as printable content displacement. This remains a focused
full-page fixture check; selected-region clipping and physical placement still
need their separate contracts and evidence.

M2.2 source-document bounds extend at `8134fecb5ae36495cb7427cb81a6c19103e2766e`.
`QuartzPDFRenderer.Request` now bounds source-page traversal independently of
input bytes and output pixels, defaulting to the documented 1,000-page project
limit. Documents over that cap and invalid zero/negative limits fail before page
lookup, rendering, or bitmap allocation; native debug and release regressions
exercise the error. This does not yet provide the separate 60-second isolated
render-worker deadline or cancellation boundary.

M2.6 offline conversion begins at `a07a42b888655a02f757b06898caeaf2cdc5228f`.
The new `label-driver` executable accepts only an explicit, version-1 offline
ticket (page, physical size, dots/mm and monochrome policy), renders the
original PDF, derives the canonical packed bitmap, writes its exact PBM preview,
and emits a bounded uncompressed graphics envelope. Output paths are command
line arguments rather than ticket data; `convert` refuses overwrites, while
`validate` writes nothing. A live synthetic 4×6 conversion produced 813×1219
dots and the independent decoder reconstructed its PBM payload in the expected
321/321/321/256 bands. The JSON result explicitly records no printer I/O and
that the envelope lacks production state normalization. This is not a CUPS
filter, device transport, profile schema, or printer-ready workflow.

At `3ae8d4912f53ad2940f1995c864743e9a4b2d28d`, `convert` also preflights both
the ZPL and preview destinations before it creates either artifact. A known
preview-name collision now exits 73 with no stdout payload and leaves the ZPL
path absent; a post-preflight filesystem race remains reported honestly rather
than being represented as a complete conversion.

At `a017234e1ba2ae99a18879c5ae74e60bd9c8c0cf`, a native executable-level
regression invokes the real `label-driver` binary. It proves `validate` creates
no artifacts, `convert` creates exactly the requested ZPL/PBM pair, and a
repeat conversion exits 73 with no stdout payload. The test uses only a
temporary directory and a synthetic PDF/ticket; it does not enumerate or
contact a printer.

At `d6e6a8627805605fc15e806bac5dc782543705fa`, `--json` errors gained stable
stderr records with `USAGE`, `INPUT_ERROR`, or `OUTPUT_ERROR` codes while
retaining conventional nonzero exits. The executable regression confirms that
a malformed ticket returns exit 65, writes nothing to stdout, and yields an
`INPUT_ERROR` JSON object on stderr. This establishes only the offline CLI
contract; a CUPS filter's stdout/stderr contract remains unproven.

M3.1 begins at `9a6e0fb391f3b54f994d453cd53edbba2667a4dc`. `LabelCore` now
has a versioned, typed GC420d USB reference profile with provenance-bearing
tri-state facts. Documented model facts remain distinct from installed-unit
observations: thermal transfer is unsupported, model cutter/peeler/rewind
facts remain unknown where the documentation does not establish them, while
the reported installed cutter is absent and the selected tear-off setup is
explicit. Current speed, darkness and tracking remain `nil`; no missing value
becomes a guessed default. Portable regression vectors permit only documented
2/3/4 ips and direct thermal/tear-off, reject transfer/cut/peel/rewind/speed
5, and reject explicit darkness or tracking until their installed values and
mapping are qualified. This partially advances M3-AC01, M3-AC02 and M3-AC13
at automated evidence only. It emits no ZPL controls, device query, persistent
command, queue change, or transport I/O; M3-AC03 through M3-AC12 remain open.

The next safe M3 slice is deterministic settings resolution and a
protocol-provenance table, retaining `leave unchanged` for unobserved values.
It must not promote the offline diagnostic graphics envelope to production
control output or contact the USB device.

At `0ed6031e90975a494945bcad73c44dc67c29d2c3`, control resolution now has one
typed precedence rule: explicit job choice, then immutable workflow defaults,
then the configured installed-device value. The resulting record includes the
profile schema/revision and uses an explicit `leaveUnchanged` case rather than
inventing a current speed, darkness, or tracking value. The reference profile
therefore resolves direct thermal and selected tear-off, while its unobserved
speed/darkness/tracking settings remain unchanged. Regression tests prove
revision binding, precedence, and rejection of an unsupported workflow speed.
This advances only the portable portion of M3-AC02/M3-AC13; it creates no ZPL,
transport traffic, persistent configuration, or device I/O. The next slice is
a cited control-protocol table and bounded encoder, with ordinary-job output
forbidden from reset, calibration, save, erase, or firmware commands.

At `37d1a0e88bba2bac5e014b519c685b95db00fc80`, the core has a bounded,
typed session-control encoder with a compact protocol table. For the reference
profile, it emits only `^MMT` for the selected tear-off mode and `^PR` for a
validated 2/3/4 ips choice; both entries point to their documented sources.
Darkness, tracking, dimensions, offsets, copies and all unqualified accessory
controls remain unencodable. Regression vectors prove the exact small output,
the output cap, source identifiers, and absence of reset/calibrate/save/erase,
firmware, image-threshold, media-size, copy, or storage commands. This is
portable partial M3-AC03/M3-AC04/M3-AC13 evidence only: it is not a complete
production label envelope and has no queue, USB, network, or physical result.

M3 delivery-state work begins at `5026353212f7d26933904cc6d93ec711a0339601`.
The portable tracker distinguishes accepted, prepared, waiting, transmitting,
transmitted, device-confirmed, uncertain, failed-before-transmission, and
cancelled-before-transmission states while binding the profile revision and
expected byte count. A completed local write is not physical confirmation.
Only a failure before any transmission may be automatically retried; partial
write, post-send disconnect, crash, and cancellation ambiguity become
`uncertain` and require explicit review. Regression tests cover these paths and
invalid state/byte transitions. This is portable partial M3-AC09 evidence only;
no scheduler retry behavior, backend, USB, network, or physical test has run.

At `f20620d`, `BoundedDelivery` connects a bounded byte-sink contract to the
delivery tracker. It consumes short writes until all expected bytes are locally
accepted, rejects zero and out-of-range write counts, marks failure before any
accepted byte as retryable, and converts later failures to `uncertain`. Its
in-memory regressions cover 2+2+1 byte delivery, a zero-byte pre-send failure,
and a zero-byte failure after two accepted bytes. This is partial portable
M3-AC05/M3-AC09 evidence only; it is not raw TCP, USB, scheduler, or hardware
validation.

At `cbb62f842b932a41ec3ab046efb076c711476290`, a prepared-label encoder joins
typed baseline controls and the canonical graphics writer in exactly one
bounded `^XA`/`^XZ` envelope. Its regression checks the complete golden
sequence, single-wrapper invariant, total-budget preflight, and the continued
absence of copies, reset/save, darkness, media-size, and storage commands.
This avoids treating the old diagnostic envelope as production output, but is
still only portable prepared-output evidence: no transport, scheduler, USB,
network, or physical printer acceptance has occurred.

At `422a0c72eff6420f57658db2f9d21e401c2f60c9`, the prepared-label encoder
removed forced construction of its default subencoders. Defaults now propagate
configuration errors through the throwing initializer rather than crashing if
future bounds change. The existing 81-core-test suite passes; this is a safety
fix with no device or transport effect.

At `25f33ed79ff8ccb669854f446c647399dba5da74`, M3.3 gains an explicitly
configured `Network.framework` raw-TCP delivery boundary. It validates a
bounded host/port and timeout without scanning or logging endpoints, sends one
prepared byte stream, and records only local transport completion. The
localhost-only regression uses an ephemeral listener to prove the exact payload
arrives and that the result is `transmitted`, never device-confirmed. A timeout
or send failure after invoking the network send operation now maps to the new
zero-count *uncertain attempt* state: zero is unknown rather than a safe retry
signal. Endpoint and timeout rejection vectors also pass. This advances only
portable/macOS simulation portions of M3-AC05 and M3-AC09. It has no printer
discovery, printer connection, USB path, scheduler/backend integration,
cross-process coordination, status protocol, or hardware evidence.

The full local gate passed on Tahoe ARM after this slice: accelerator checks;
repository preflight; 34 Python tests; 82 LabelCore tests; 11 LabelMac tests
(including the loopback TCP vector); and `scripts/ci-swift.sh` (132
cross-language ZPL/PBM/analytic round-trips, with its documented inert output).
The expected malformed-PDF Core Graphics diagnostic was observed in its
negative test. The next safe M3 work is a bounded simulated-fault harness for
the remaining raw-TCP failure modes, followed by the separate cross-process
ownership boundary; neither unlocks USB or physical acceptance.

At `f579d3164a8ce84ef422cc681461573b4bb5e816`, M3.5 begins with a
macOS-only `flock` lease keyed by a validated stable physical-device identity.
The on-disk filename is SHA-256-derived rather than the supplied identity;
creation rejects non-regular or linked files, and the lock is tied to an open
descriptor so the kernel releases it on close or process exit rather than a
stale PID-file convention. The inert diagnostics tool has a bounded
`--hold-device-lease` probe with no device, network, queue, or document
operation. Its regression starts a real child process, proves a second holder
is rejected, terminates the child, and proves immediate reacquisition. It also
covers explicit release, alias collision, opaque naming, and unsafe inputs.
This is partial M3-AC07/M3-AC08 automated/macOS primitive evidence only: no
two CUPS queues, maintenance path, transport lifetime, or actual device output
has used the lease, so the integration acceptance items remain unchecked.

The full local gate passed after this slice: accelerator checks; repository
preflight; 34 Python tests; 82 LabelCore tests; 13 LabelMac tests (including
loopback TCP and child-process lease regressions); and `scripts/ci-swift.sh`
(132 inert cross-language ZPL/PBM/analytic round-trips). The expected malformed
PDF Core Graphics diagnostic was observed in its negative test. Next, retain
the lease as an unintegrated primitive until M1 establishes a scheduler backend
contract; continue the raw-TCP loopback fault harness without treating either
path as USB, queue, or physical-printer proof.

At `d4233ede88d548cdd58b8526cc87e32e4e416535`, raw-TCP outcome resolution is
now a deterministic seam shared by the Network.framework adapter and
regressions. The loopback listener still proves a real local stream transfer;
the new fault vectors prove every adapter outcome maps to an honest receipt:
pre-send connection/timeout failures are retryable, while a timeout or send
failure after the send attempt is `uncertain(bytesAccepted: 0)` and cannot
become device-confirmed. This improves partial M3-AC05/M3-AC09 automated
evidence only. Network.framework still owns real stream segmentation and its
callback cannot reveal a peer byte count; no synthetic result is presented as
USB, scheduler, device-status, or physical-print evidence.

At `5a9be59d8e93e8a0b1f8cd3ca3e549e21dcfbed9`, M1.1 gains a separate inert
Swift CUPS filter executable, `labelcapture-filter`, to pair with the existing
discard-only `labelprobe` backend. It accepts the documented positional job ABI,
validates bounded input/options before streaming the exact original bytes to
stdout for the next stage, and emits only sanitized stderr metadata. It has no
destination selection, retained payload, network/device access, recursive
scheduler call, or installation behavior. Its user-space vectors prove file and
stdin preservation plus safe rejection of unknown options, symlinks, oversized
regular files and empty input; the existing probe remains the only allowed
`labelprobe://discard` backend. This is portable implementation evidence toward
M1-AC09 only, not scheduler execution, page-fidelity, dialog-option, sandbox,
installation, transport, or local-signing acceptance. The M1 experimental queue
remains uninstalled pending the separately recorded administrator-authenticated
Tahoe procedure.

At `ad069255898e4a0e97684fc534cd82dd90aedfb9`, the offline accelerator suite
adds a finite filter-to-discard-backend pipeline vector. It connects the real
`labelcapture-filter` stdout to the real `labelprobe` stdin, then proves exact
byte counts and all four typed experimental controls survive the pipeline while
the synthetic private marker remains absent from both diagnostics. The backend
still reports no physical output and the filter retains no payload. This is
additional portable M1.1 plumbing/privacy evidence only; neither process was
run by CUPS, installed, or connected to a printer.

The sanitized host preflight at `docs/validation/M1-TAHOE-HOST-PREFLIGHT-2026-09-15.md`
records Tahoe 26.6.2/ARM, a running local scheduler, and a pre-existing physical
configuration without retaining its identifiers. CUPS reports a root-owned
server executable area and no supported writable add-on placement was established
from the read-only inspection. No artifact/queue/default/printer changed. This
is a real M1 architecture blocker, not permission to copy binaries into a
system directory or to weaken the authorization boundary; all M1 acceptance
items remain unchecked.

At `aa909f6`, the host-preflight blocker now cites the public CUPS `ServerBin`
contract: filters/backends reside under the scheduler-configured binary directory
and changing that setting requires a scheduler restart. That supports the existing
decision not to redirect CUPS globally merely to install this experiment; it is
not evidence of a supported Tahoe add-on path or scheduler admission.

At `d0581646b4567b829a8e5f8ed28cc70652e7b4e9`, the inert capture filter gained
a small C bridge to CUPS `cupsParseOptions`/`cupsGetOption`. It parses the real
CUPS option wire string and cross-checks the result against the existing strict
experiment choices, retaining duplicate/invalid-value rejection rather than
silently taking a parser-selected value. This advances source-level M1 option
handling only; it is not the product ticket schema, installed filter evidence,
or proof that Tahoe's dialog exposes or propagates a given option.

At `8c22965`, `PrinterProfile` construction now rejects blank/control-character
model identifiers, nonpositive documented speed choices, and nonpositive
observed current speeds before a profile can bind a job. Regression vectors
cover each rejection. This is additional portable M3-AC01/M3-AC02 evidence
only: it does not infer a darkness range, tracking mode, media dimensions,
offset, current device setting, protocol command, scheduler result, or physical
printer behavior. The immediately preceding hosted macOS 26 ARM run for
`34a3d88` completed successfully; it validates that earlier CUPS option-parser
slice, not this new commit. Next safe action is to run the full local Mac gate
for this profile slice and then queue its own hosted CI run; USB, CUPS
installation, and physical-device acceptance remain blocked on their separate
evidence.

At `a520fb6`, the real inert-filter ABI regression now passes quoted known
option values through both CUPS parsing and the strict experiment schema.
The test still uses synthetic bytes and the discard-only next stage, and checks
that its private marker is absent from diagnostics. This is a small additional
portable M1 option-wire regression only: it is not scheduler execution,
print-dialog propagation, payload capture, installation, device access, or
physical-printer evidence.

At `722dd5e`, the versioned printer profile now binds a typed media record.
The GC420d reference records only the reported pre-cut nominal 4×6-inch face;
configured tracking and calibrated printable width/length/origin remain
explicitly unobserved. A calibration object rejects nonpositive dimensions,
and the regression proves the nominal face cannot be treated as calibration.
This is portable partial M3-AC01/M3-AC02/M3-AC13 evidence only. It does not
emit `^LL`, `^PW`, `^LS`, or any position command; no imageable area, gap,
tracking setting, current printer state, scheduler result, or physical output
has been inferred or observed. Next safe M3 work is to connect this immutable
media snapshot to prepared-job state without enabling unqualified controls.

At `a390ab4`, `DeliveryTracker` gained a typed-profile initializer that copies
the profile schema version, revision, and media record into its receipt at
acceptance. The regression proves a later profile revision cannot rewrite that
receipt; revision-only transport callers remain explicitly snapshot-less rather
than fabricated. This is portable partial M1-AC07/M3-AC01/M3-AC09 evidence
only. It does not yet bind a real scheduler job, persist/recover a held job,
choose a transport, emit a media command, install a queue, or establish device
delivery/physical acceptance.

At `fcfc264`, explicit width, length, and origin requests gained a typed
control representation. Nonpositive dimensions fail at construction; valid
requests from either job or workflow defaults fail against the GC420d reference
until a measured calibration and cited ordinary-job mapping exist. This closes
the silent-drop path without turning the 813×1219 planning face into `^LL`,
`^PW`, or offset output. It is portable partial M3-AC02/M3-AC03/M3-AC04/
M3-AC13 evidence only. Darkness/tracking/media command qualification, queue
option propagation, USB delivery, and physical validation remain open.

At `2dac751`, `ZPLPreparedLabelEncoder.prepare` now resolves controls from one
typed profile and returns bounded bytes paired with that exact immutable
profile/media snapshot. `DeliveryTracker(preparedLabel:)` receives the same
snapshot and derives its byte count from those prepared bytes. Regression
proves the single-envelope payload and receipt preserve revision 23 together.
This is portable partial M1-AC07/M3-AC01/M3-AC09 evidence only; it has no
spooler persistence, scheduler hold/release result, process-wide ownership,
USB/network delivery, status receipt, or physical output evidence.

At `e716fe6`, the raw-TCP adapter gained a preferred `PreparedLabel` handoff.
It delivers those exact bytes while preserving the embedded profile/media
snapshot in every result state. The older revision-only API remains explicitly
snapshot-less for compatibility; it cannot fabricate a profile. The loopback
and deterministic-fault seams prove local transmission and conservative failure
states only. This is portable/macOS-simulation partial M1-AC07/M3-AC05/M3-AC09
evidence, not a network-printer, USB, scheduler, status, or physical result.

At `ab97ab3`, the immutable profile gained a typed connection record. The
reference declares USB transport while keeping its stable identity unobserved;
when a future local identity is supplied, it is bounded, opaque, and redacted
by default. Regression verifies invalid inputs and string/debug redaction.
The initial LabelMac test run after this profile-layout change hit a signal-11
in stale cross-package SwiftPM artifacts; cleaning both package build products
and rebuilding reproduced no crash (88 LabelCore and 17 LabelMac tests passed).
This is portable/macOS automated partial M3-AC01/M3-AC12/M3-AC13 evidence
only: it does not enumerate USB, reveal an identifier, establish a coordinator
key, install a backend, send a command, or qualify physical delivery.

At `6f6e190`, profile construction rejects a connection transport that differs
from the installed-hardware transport. The regression proves a raw-TCP
substitution cannot be paired with the GC420d USB reference. This is portable
partial M3-AC01/M3-AC13 evidence only; it does not make USB delivery available
or test any connection identifier, queue, scheduler, or physical device.

ADR 0003 records the current M1 go/no-go boundary: the portable CUPS filter,
discard probe, option parsing, prepared-profile snapshot, and lease tests do
not establish a supported Tahoe placement, scheduler admission, or local
ad-hoc installer authorization path. The production adapter remains
unselected. It explicitly prohibits installing the discard queue, copying into
a scheduler directory, changing scheduler configuration, or starting an IPP
alternative merely to infer native behavior. This advances M1-AC12
configuration/decision evidence only; M1-AC01 through M1-AC11 and M1-AC13
remain unchecked. The next finite action is a reviewed Tahoe placement and
narrow authorization design, followed only then by the reversible discard-queue
experiment.

The inert filter's portable ABI harness now holds an open stdin pipe, sends
`SIGTERM`, and verifies bounded non-success termination without diagnostic
payload leakage. It also supplies a closed stdout reader and verifies that the
filter's ignored `SIGPIPE` becomes a non-successful bounded write failure,
again without reflecting private input. The harness now has eight cases. This
is additional partial M1-AC09 preparation only: it does not establish CUPS
signal delivery, scheduler cleanup, installed queue behavior, or a physical
printer result. The next safe action remains a reviewed Tahoe placement and
narrow authorization design before any discard-queue installation.

The reviewed M1 installation candidate is now
`scripts/m1-discard-file-sink.sh`. It leaves the custom `labelprobe` backend
uninstalled rather than placing it under `ServerBin`. With a separate
interactive administrator approval, its fixed allowlist can stage only the
locally ad-hoc-signed filter below an owned local printer directory, create only
`LabelProbe_DISCARDS_JOBS`, and point that queue at CUPS' existing
`file:///dev/null` sink. It never changes a default, global scheduler setting,
or physical destination. The supplied candidate PPD is generated in a private
temporary directory with only its two PDF filter-program declarations replaced
by the fixed absolute filter path; removal first verifies the exact sink and
then removes only the recorded owned artifacts. Plan mode, PPD materialization,
and fixed-boundary regressions pass. Administrator authentication is currently
unavailable, so no queue, protected file, scheduler, or device was changed.
This is M1 portable/procedure preparation only; actual scheduler admission,
dialog behavior, document fidelity, cancellation, profile snapshots, and
local-signing feasibility all remain unchecked until the finite Tahoe experiment
runs.

The post-staging failure path was corrected before any administrator session was
used: Bash commands guarded by `||` do not invoke the `ERR` trap, so strict PPD
validation or queue-URI readback could otherwise have bypassed automatic
cleanup. Those two paths now call the same fixed-target cleanup routine
explicitly; trap-driven failures use it as well. Regression assertions cover
both calls. This remains source-level transaction safety evidence only, with no
queue or protected artifact created.

The first hosted run for the initial transaction commit failed in the Linux
repository-preflight job because that standard runner has no `cupstestppd`.
The PPD-materialization test now uses that validator when available and still
asserts the exact generated declarations everywhere; Tahoe's transaction itself
continues to require pre-stage and post-stage `cupstestppd` validation. This is
a test-environment correction, not macOS evidence.

The discard-queue transaction now verifies its protected ownership fields and
the staged filter SHA-256 before removing files. Removal may safely resume when
the owned queue is already absent, but refuses a present queue whose URI no
longer matches the fixed inert sink. Apply also reads back that the experiment
did not become the system default and invokes fixed-target cleanup if it did.
These guards close replacement and partial-removal hazards in the candidate
procedure; they remain unexecuted source-level evidence until an administrator
is present for the authorized Tahoe experiment.

The transaction also snapshots the selected user-writable filter into its
private temporary directory before validation, computes the approved SHA-256
from that snapshot, stages only those bytes, and compares the protected copy to
the approved hash before creating a queue. The ownership record receives that
same hash. This closes the earlier verify/copy/hash substitution window without
claiming that an ad-hoc signature authenticates a publisher. The check remains
unexecuted under administrator authorization.

The supplied candidate PPD is now copied into the same private temporary
directory before validation and rendering, so a user-writable source change
cannot alter the generated privileged transaction between those two steps.
The generated PPD remains a narrow transformation of that snapshot and is
strictly revalidated after the fixed filter is staged.

The candidate now rejects a merely valid but wrong signing/platform artifact:
before staging and again afterward it requires `Signature=adhoc`, no certificate
authority, an arm64 Mach-O slice, the macOS platform, and an exact 26.0 minimum
load command. This validates the declared M1 experiment artifact contract; it
does not establish scheduler admission or public trust.

That artifact check is exposed as the read-only `--validate-filter` mode and is
part of `scripts/ci-swift.sh` for the real release `labelcapture-filter`. Its
first local execution caught an incorrect `lipo -verify_arch` argument order;
after correction, the same built artifact passed ad-hoc identity, no-authority,
arm64, macOS-platform, and 26.0-minimum checks. This is actual local artifact
metadata evidence, still not scheduler execution.

At `f6cb7fb`, the privileged experiment was narrowed to the exact SHA-256 byte
sequences of the three supplied candidate PPDs. Validation also requires exactly
the two expected `cupsFilter2` declarations and rejects legacy `cupsFilter`
directives. The ownership record now retains the source PPD hash, has an exact
six-line shape, and removal rejects a missing or symbolic-link filter. Local
validation passed 38 Python tests, 89 LabelCore tests, 132 independent encoder
round trips, 15 backend ABI cases, eight filter ABI cases, and one inert
filter-to-discard pipeline case. This is source-level transaction safety evidence
only; administrator-backed scheduler admission remains not run.

At `b820b18`, a pre-install review caught that Bash would run the EXIT trap only
after the apply function's local temporary-path variable left scope. Under
`set -u`, that could preserve the private filter and PPD snapshots. The path is
now process-scoped, fixed below `/private/tmp`, and guarded before recursive
removal; a real invalid-artifact invocation proves pre-authorization cleanup.
The protected experiment root is also a single owned directory, so removal
cannot strand a parent created by `mkdir -p`. Local validation passed 39 Python
tests, 89 LabelCore tests, 132 independent encoder round trips, 15 backend ABI
cases, eight filter ABI cases, and one inert pipeline case. No administrator
authorization, queue, protected file, scheduler job, or device access occurred.

At `33e5edd`, rollback became ownership-conservative under concurrent or partial
state changes. It removes the named queue only while its URI still equals the
inert sink, removes staged files only after exact root/record/hash checks, and
requires the recorded source PPD hash to remain one of the three supplied
candidates. Missing or altered state is retained with a warning for finite
diagnosis rather than guessed to be owned. The root is created without `-p`, and
staging flags are set before writes so partial operations enter the guarded
cleanup path. The offline accelerator suite remains green with 39 Python and 89
LabelCore tests plus all independent ABI/oracle checks. These are unprivileged
source and regression results only; the privileged branches remain not run.

At `724cb13`, the concrete fixture corpus gained a deterministic interactive
AcroForm document containing one canonical text field, one Widget annotation,
and a nonempty normal appearance stream. Generator and manifest checks reopen
and verify the field value and appearance; a 144-DPI Poppler rendering was
visually inspected with the value visible and unclipped. The Tahoe Core Graphics
test proves `QuartzPDFRenderer` rejects this document as
`annotationsUnsupported` before rasterization rather than silently omitting the
appearance. LabelMac passed 18 tests, the fixture corpus passed at 18 PDFs/28
pages plus three HTML files, and the offline accelerator suite remained green.
The optional whole-corpus barcode recheck was NOT RUN because the local ZBar
shared library is absent; no dependency was installed globally. This is partial
automated M2-AC03/M2-AC09 evidence only, not application, scheduler, physical,
or general PDF-form acceptance.

At `69e7c6e`, Tahoe Core Graphics regressions now inspect actual semantic pixels
from the supplied transparency and embedded-raster fixtures. The transparency
sample must composite to a bounded intermediate gray against the renderer's
explicit white background while the adjacent pixel remains white. Both the
low- and high-resolution embedded raster pages must retain black and white
structure in their declared physical region. All 20 LabelMac tests pass. This
adds partial automated M2-AC03 evidence; it does not establish every PDF blend
mode, low-resolution warning UX, application capture, or physical image quality.

At `11d9c70`, the mixed-size two-page fixture now has a per-page placement oracle.
At the same final dot canvas, the native 4x6 page's full-face border and the
Letter page's inset label border must appear at distinct measured columns. This
would fail if the renderer reused the first page's geometry or treated
application-facing Letter stock as a native label. It is additional partial
automated M2-AC02/M2-AC03 evidence only; M1 must still establish what each real
application supplies to the queue.

At `c7f4a5e`, offline conversion no longer writes printer-language output before
its exact packed-bitmap preview. The CLI rejects identical destinations, writes
the preview first, and removes that owned preview if the subsequent ZPL creation
fails. A real overlong-filename failure injected after destination validation
proves neither file remains; a second regression proves an aliased output pair
writes nothing. All 23 LabelMac tests pass. This is partial automated M2-AC05/
M2-AC09/M2-AC10 evidence for the offline CLI only. It is not a crash-atomic
multi-filesystem transaction, scheduler filter contract, or delivery result.

At `5aec8ee`, each final CLI output is now published by a same-directory staged
file and Darwin `renameatx_np(..., RENAME_EXCL)`. This preserves no-overwrite
behavior while ensuring a final preview or ZPL path never exposes a partially
written file. Preview still commits before ZPL, so a crash between final renames
can leave a complete preview but not a final ZPL without its preview; ordinary
second-write failure removes the preview and leaves no staging artifacts. The
first attempt to combine Foundation `.atomic` and `.withoutOverwriting` aborted
with an explicit unsupported-options failure and was replaced before commit.
All 23 LabelMac tests pass. This strengthens partial M2-AC09/M2-AC10 evidence;
the two-path pair is intentionally not claimed as one cross-filesystem atomic
transaction.

At `3fcca54`, the CLI validates regular-file type and byte size before mapping
either the PDF or job ticket, then rechecks the mapped byte count to close a
change-during-read over-limit path. Offline conversion now names its 100 MiB PDF
cap and passes it explicitly into the Quartz request; job tickets have a separate
64 KiB cap. Sparse 100 MiB-plus-one PDF and 64 KiB-plus-one ticket regressions
both fail with input exit 65 before preparation or output. All 24 LabelMac tests
pass. This is partial automated M2-AC09/M2-AC10 evidence; it is not the required
cancelable worker deadline or protection against every hostile filesystem.

At `7963306`, the real offline CLI now delegates PDF parsing, Quartz rendering,
monochrome conversion, and diagnostic ZPL preparation to a separate unprivileged
`label-render-worker`. The parent creates a mode-0700 private scratch directory,
passes only that directory with fixed protocol filenames, bounds and reads regular
artifacts without following symbolic links, and removes scratch on every normal,
failure, timeout, and cancellation return. A 60-second page deadline terminates
only the owned worker, with SIGKILL escalation after a bounded grace period; CLI
SIGINT/SIGTERM feeds the same cancellation path. Worker result, preview, and ZPL
sizes are independently capped and validated before the existing exclusive final
publication path can run. Native debug and release suites passed 28 tests,
including real worker success, malformed-input failure, forced timeout, explicit
cancellation, and executable-level conversion. The complete offline accelerator
suite also passed (39 Python tests, 89 LabelCore tests, 132 independent round trips,
15 backend ABI cases, eight filter ABI cases, and one inert pipeline case). All
three command-line products built arm64 with minimum macOS 26.0 and passed local
ad-hoc signature verification; only the inert diagnostic was executed by that
signing smoke. This is substantive automated M2-AC09/M2-AC10 evidence, but installed
CUPS cancellation/stdout behavior, hostile worker compromise containment, physical
output, and clean-host admission remain unverified, so neither item is checked.

At `28e24fe`, worker failures gained a separate bounded, versioned, allowlisted
failure record. The subprocess never serializes framework descriptions, paths, or
document content; the parent trusts the record only after a normal nonzero exit and
otherwise reports a generic worker failure. The CLI now preserves stable categories
for invalid tickets, malformed/unsupported input, encryption, unsupported annotations,
page selection, limits, geometry, and rendering/preparation failure. Real subprocess
tests prove malformed PDF and invalid-ticket categories, and unit classification keeps
encrypted input distinct from malformed input. Native debug and release suites pass
30 tests. At that commit an encrypted PDF fixture was still absent, so encryption
had classification coverage only; `fb66dad` below closes that fixture gap. This
advances partial M2-AC09/M2-AC10 evidence without closing either acceptance item.

At `fb66dad`, the synthetic corpus gained a reproducible password-protected PDF,
derived from the existing native vector label and indexed with public test-only
credentials. The development-only generator uses qpdf static-ID, non-AES 128-bit
encryption solely to keep fixture bytes deterministic; this is explicitly not a
runtime dependency or cryptographic recommendation. Two consecutive regenerations
produced SHA-256 `94d4b9018a89f8972dadeaeade0add2bb3844a3757bb218a82657c622c504031`,
and qpdf found no syntax or stream errors with the fixture password. Quartz rejects
the concrete file as encrypted. The real worker preserves that category, while a
truncated derivative of the concrete native fixture is rejected as unsupported.
An executable CLI regression proves encrypted `convert` exits 65 with
`INPUT_ENCRYPTED`, empty stdout, and no final ZPL or PBM. The first expanded-suite
run correctly failed its stale 18-PDF/28-page count oracle; after updating that
explicit expectation to 19/29, all 39 Python checks, 89 LabelCore tests, 132
independent round trips, ABI/pipeline checks, and 33 release LabelMac tests passed.
This adds concrete partial M2-AC09/M2-AC10 evidence; supported password entry or
decryption is not implemented or claimed.

At `bc63ae8`, the CLI source/ticket reader and parent-side worker-artifact reader
were unified behind a descriptor-based bounded regular-file primitive. It opens the
final component with `O_NOFOLLOW`, verifies type and declared size on the same file
descriptor, reads at most the configured cap plus one sentinel byte, and rejects
identity, size, modification-time, or change-time drift before returning bytes.
Private worker artifacts additionally require current-user ownership and exactly one
hard link. Regressions cover exact-limit reads, over-limit rejection, invalid caps,
symbolic links, directories, hard-linked private artifacts, and a real CLI symlinked
PDF rejection. Native debug and release suites pass 36 tests; the focused final
reader rerun passes three tests. This adds partial automated M2-AC09/M2-AC10
filesystem-safety evidence, not a claim that every hostile filesystem or installed
CUPS spool-file behavior has been qualified.

At `46a6ec0`, cancellation is exercised through the real CLI signal boundary rather
than only by calling the worker coordinator. The regression launches an under-limit
8,192×4,000-dot photographic conversion, waits until the CLI has created its private
worker scratch, sends SIGTERM to the CLI, and requires a normal exit 130 with the
stable `CANCELLED` error. It also proves stdout is empty, neither final ZPL nor PBM
exists, and the newly observed scratch directory is removed. The test passes alone
and in the complete 37-test LabelMac debug and release suites. This strengthens
automated M2-AC09/M2-AC10 evidence for the offline executable; installed scheduler
signal delivery and filter exit interpretation still require M1 integration evidence.

At `b404f0c`, PDF placement became an explicit physical contract instead of an
implicit pixel fit. `PagePlacementPlanner` provides centered `fit` and
`actualSize` policies, converts through independent horizontal and vertical dot
pitch, bounds target dimensions, and reports the visible clipped rectangle. The
Quartz renderer derives each selected page's effective crop-box size from its
origin, rotation, and `/UserUnit`, then renders once into the planned dot rect;
the version-1 offline ticket carries the policy and continues to default to fit
when the field is absent. Portable regressions prove non-square-pitch fitting,
actual-size clipping, and that changing only `/UserUnit` changes physical extent.
Native regressions prove compensated geometry remains identical, square content
is not distorted on a non-square-pitch canvas, and existing transparency,
raster, origin, and mixed-page semantics remain intact. Debug/release suites pass
93 LabelCore and 39 LabelMac tests, and the full offline accelerator passes. This
adds partial automated M2-AC02/M2-AC03 evidence only; extraction placement,
installed application capture, scheduler fidelity, and physical output remain
unverified.

At `c2f0c1a`, the M1 candidate assets and capture-filter output path were
reconciled with review findings R6/R7. All three PPDs now use consistent
full-bleed media keys; their new exact SHA-256 values are pinned by the
transaction, and a read-only validation mode accepts every supplied candidate
while rejecting a one-byte mutation before authorization. The filter recognizes
its configured `application/vnd.labelprobe` final MIME and makes stdout
nonblocking before delivery. Its poll loop continues through temporary
backpressure until the actual deadline, handles short writes, and never enters a
deadline-free blocking write. Process regressions fill the output pipe, prove a
consumer delayed beyond one poll interval succeeds, prove a permanently stalled
consumer fails at the ten-second bound, and retain the closed-consumer failure
case. The offline accelerator passes with 42 Python checks, 93 LabelCore tests,
132 independent round trips, 15 backend ABI cases, ten filter ABI cases, and one
inert pipeline case. This closes the identified source-level R6/R7 defects; it
does not establish scheduler admission, installed filter behavior, physical
output, or transaction safety. R1/R2 still prohibit `--apply`.

At `be6842b`, review findings R1/R2 received a source-level transaction
remediation. Every scheduler query, queue mutation, disable/reject action, and
removal now uses one endpoint discovered under a controlled environment,
accepted only as a reachable root-owned local Unix socket, passed explicitly to
the CUPS command, and recorded in the protected intent. Client endpoint
overrides are rejected. Queue absence is derived only from a successful complete
inventory; query failure is distinct. The root namespace is rechecked after
interactive authorization and reserved atomically, then an eight-field intent
record precedes filter/queue mutation. Recovery verifies current ownership,
removes and rechecks the queue before touching the exact-hash filter or record,
uses noninteractive authorization, and reports residual state on conflict or
failure. INT/TERM/HUP feed the same EXIT recovery path; uncatchable termination
has a narrow documented manual route. Behavioral harnesses inject lost responses
at each mutation, cleanup/auth/query failures, changed URI, pre-existing
resources, altered/partial state, and TERM. The read-only Tahoe preflight
selected `/private/var/run/cupsd` and confirmed the experiment namespace absent.
Repository checks and 53 Python tests pass; the complete offline suite remains
green with 93 LabelCore tests. This addresses R1/R2 at source/harness level only.
`--apply` and `--remove` remain NOT RUN pending review and exact-head CI, so
scheduler acceptance is not claimed.

At `01406ca`, review findings R3/R5 received portable correctness fixes.
`BoundedDelivery` now validates the tracker's initial state and, for prepared
labels, the exact bound payload before the first sink call. Reusing a transmitted
tracker, delivering through an unprepared tracker, or substituting equal-length
bytes therefore produces zero external writes. Accepted-byte totals may only
increase. The byte-sink contract now explicitly excludes transports whose thrown
errors cannot establish that the current call accepted zero bytes; those require
the separate uncertain-attempt state. Both monochrome conversion paths now index
`Data` relative to its actual `startIndex`, with regressions proving sliced and
rebased buffers match. Focused tests pass 29 cases; complete debug and release
LabelCore suites pass 97 cases. The complete offline accelerator also passes 53
Python checks, 132 independent round trips, 15 backend ABI cases, ten filter ABI
cases, and one inert pipeline case. This closes the reviewed R3/R5 defects at the
portable automated-test level; it does not establish live transport, scheduler,
or physical-printer behavior.

At `e700f2c`, review finding R4 received a native transport-concurrency fix.
One serial attempt state machine now owns connection start, send admission,
timeout, task cancellation, connection termination, send completion, and final
settlement. The send call occurs on that serialized boundary immediately after
admission, eliminating the stale split-lock classification that could previously
report a retryable pre-send timeout after send had begun. Cancellation before
send becomes an explicit cancelled-before-transmission receipt; cancellation or
timeout after admission is uncertain and cannot authorize automatic replay.
Deterministic semaphore-barrier regressions enqueue timeout and cancellation
while the admitted send is paused, and a real loopback task proves Swift task
cancellation enters the state machine. The cancellation test passed five
repeated focused runs; complete LabelMac debug and release suites each pass 43
tests. This closes R4 at native automated-test level only. Network-framework
loopback does not establish a printer receipt, production endpoint reliability,
USB behavior, or physical output.

At `f1e2976`, review finding R9 and the remaining empty-annotation-array gap
received focused fixes. Installed speed, darkness, and tracking readings are now
named observations and are excluded from the job/default precedence chain.
Consequently, learning a device value cannot emit an otherwise unrequested
command or make a leave-unchanged job fail. Explicit documented speed remains
available; explicit darkness and tracking remain rejected until their commands
and installed-media semantics are qualified. The native annotation check now
rejects only a nonempty `/Annots` array: a synthetic empty-array page renders its
content, while the concrete interactive form fixture still rejects. Core debug
and release suites pass 98 tests; native debug and release suites pass 44 tests.
This closes R9 and the identified annotation edge case at automated-test level,
without claiming observed printer settings, application capture, or physical
output have been validated.

At `6fcb63e`, M2 gained a reusable offline release benchmark with unit-tested
macOS timing parsing and explicit nearest-rank percentile semantics. A clean
worktree run on Apple Silicon MacBookPro18,3, macOS 26.6.2, Xcode 26.6 used the
fixed native-vector fixture and version-1 4×6/8-dots-per-mm ticket for one cold
and twenty separate warm CLI/worker processes. Output remained 813×1219 dots
and 248,814 bytes. Cold time was 120.850 ms; warm median was 118.812 ms, warm
p95 was 123.138 ms, and maximum warm command RSS was 14,106,624 bytes. This
passes the proposed under-500-ms and under-256-MiB engineering targets and
records M2-AC12 for the offline scope. The committed evidence explicitly does
not cover scheduler overhead, USB transfer, printer mechanics, first-label time,
sustained physical rate, or release regression budgets.

At `3ad4bf0`, the clean exact head passed the complete local macOS CI-equivalent
sequence: 56 Python tests, 98 LabelCore tests in each configuration, 132
independent ZPL/PBM/analytic round trips, 15 backend ABI cases, ten filter ABI
cases, one inert pipeline case, and 44 LabelMac tests in each configuration.
The named test and oracle mapping is recorded in
`docs/validation/M2-AUTOMATED-CORE-2026-09-15.md`; it closes M2-AC01, M2-AC02,
M2-AC04, M2-AC05, M2-AC06, M2-AC09, and M2-AC13 at automated level only.
M2-AC03/07/08/10/11 remain open for their prescribed integration, compression,
ownership, filter, or physical evidence. No scheduler, printer, transport, or
system configuration was accessed by this validation.

At `7ee78db`, a conservative M3 audit plus an exact-head local rerun closed four
portable acceptance rows. All 98 LabelCore tests passed, including typed
capability/evidence distinctions, rejection of every unqualified baseline
request, exact safe control output, immutable prepared-label snapshots, and the
GC420d USB/direct-thermal/tear-off negative-option matrix. The eight focused
native raw-TCP tests also passed but were not used to claim installed transport
acceptance. `docs/validation/M3-AUTOMATED-CONTROLS-2026-09-15.md` records
M3-AC01, M3-AC02, M3-AC04, and M3-AC13 as automated passes. Full command
coverage, network fault completeness, USB, cross-process integration,
scheduler-visible uncertainty, privacy/status framing, and physical behavior
remain open at their prescribed evidence levels.

At `306bb32`, M4.1 gained a bounded immutable extraction profile and planner
instead of a parallel placeholder. It reuses `NormalizedRect`, `PDFPageBox`,
and `LabelOrderPlan`; keeps expected input-sheet geometry separate from named
output stock; permits only uniform fit; maps regions through the canonical
origin/rotation transform; preserves an explicit global label order through
collated/uncollated expansion; and requires every source page to be extracted
or explicitly reported as a non-label skip. Changed Letter/A4 geometry,
missing/unaccounted pages, duplicate identifiers/orders, invalid copy policy,
and count overflow fail before rendering or delivery. The full offline
accelerator passes with 104 LabelCore and 56 Python tests. This is partial
M4-AC01/02/03/04/05/13 evidence only; no M4 acceptance row is checked until
reference workflows, validators, native rendering/preview, import, UI, queue,
browser, and physical evidence satisfy their exact criteria.

At `4977e67`, the initial named workflow set binds native 4x6, Letter, and A4
application-facing geometries to the same nominal GC420d 4x6 stock without
inventing carrier crops. Native 4x6 has a validated full-page plan. Letter and
A4 are explicitly `requiresTeachOnce` and cannot yield regions, bitmaps, or
payloads until a reviewed profile exists. Input widths remain distinct at
101.6, 215.9, and 210 mm, and native rejects a Letter page. Four focused tests
and all 108 LabelCore tests pass. This adds partial M4-AC01/04/13 evidence only;
structural matching and profile persistence remain the next portable work.

At `60c1551`, extraction rules gained bounded local structural-anchor
validation without making analysis output a print source. Observations contain
only typed anchor kinds and normalized rectangles, not decoded barcode data.
Analysis-not-run, observed no-match, shifted layout, and competing candidates
fail distinctly before a plan exists. A successful match still derives the
render rectangle from the original page box and immutable profile region. The
full accelerator passes with 112 LabelCore and 56 Python tests. This is partial
M4-AC04/07 evidence; profile persistence and native fixture-backed analysis are
still required.

At `73a881d`, M4 gained an exact version-1 workflow-profile JSON contract with
a non-raisable 256 KiB cap and explicit allowlists at every object level. It
round-trips typed regions, rotations, page policies, stock, revisions, and
structural anchors while rejecting malformed/oversized input, unknown schema,
wrong or out-of-range numeric types, unsupported enums, and every unknown
field. Regressions explicitly attempt raw-command, filesystem-path, and
embedded-document fields at top-level and nested locations. The full
accelerator passes with 116 LabelCore and 56 Python tests. This closes M4-AC08
at automated level only; UI storage/import interaction and later migrations are
not claimed.

At `69dd2f5`, M4 connected immutable planned regions to the native Core
Graphics path. The renderer re-derives and verifies geometry from the original
PDF, selects the canonical upright region, applies only physical uniform fit,
and draws vectors directly into the final dot canvas. It handles all four
right-angle output rotations and a source page with `/Rotate 90`, rejects stale
plan geometry, output-stock mismatch, and unbounded transforms, and creates its
PBM preview from the exact packed bitmap passed to the encoder. Six focused
native tests and the complete debug/release CI-equivalent sequence pass. This
closes M4-AC02 and M4-AC07 at automated level; native analysis generation, UI,
application/browser capture, scheduler integration, and physical output remain
unverified.

At `5ae58ea`, M4 gained a bounded offline structural-border analyzer. A private
aspect-correct Core Graphics analysis raster feeds portable deterministic line
and border detection with hard input, pixel, feature, candidate, and work
ceilings. It returns typed normalized anchors only and cannot become final
render input. Five focused portable tests cover exact coordinates, broken
borders, padded/sliced data, invalid inputs, and work exhaustion. Three native
tests use the committed Letter and changed-layout fixtures: the original
profile matches, while the shifted fixture fails with the exact missing-anchor
reason before planning. The full CI-equivalent sequence passes 121 LabelCore
and 53 LabelMac tests in both configurations. This closes M4-AC04 at automated
level. The analyzer currently recognizes borders only; confirmation/qualification
state, candidate discovery UI, installed offline behavior, queues, browsers,
and physical output remain open.

At `b3b2a32`, M4 added an explicit unattended-workflow qualification boundary.
Parsing or structurally matching a profile now yields `confirmationRequired`
unless an explicit user-confirmation operation produced a qualification for the
exact immutable profile value. Every page must have structural checks before it
can be qualified; imported JSON cannot carry qualification state; revision or
geometry changes require confirmation again; and geometry/anchor mismatches
fail before qualification is considered. Five focused tests and all 126
LabelCore tests pass. This is partial automated M4-AC09/M4-AC12 evidence only:
durable local storage, UI confirmation, installed offline operation, queue
binding, and recovery still require their prescribed integration evidence.

At `df06929`, M4 added a private native profile store with immutable revisions
and separately persisted unattended-use qualification. Profile identifiers are
hashed rather than used as paths. Owner-only no-follow directories,
descriptor-relative regular-file reads, exclusive temporary files, complete
writes, file/directory `fsync`, and exclusive atomic rename prevent partial or
silent replacement. Concurrent conflicting writers leave one complete winner;
same-byte saves are idempotent. Import/save alone cannot create qualification,
which binds the exact canonical profile digest and fails closed on missing,
changed, malformed, or tampered state. Six focused tests and the complete
CI-equivalent sequence pass with 126 LabelCore and 59 LabelMac tests in both
configurations. This is partial M4-AC06/08/09/12 evidence; editor UI, container
selection, installed identity, queue binding, and restart recovery remain open.

At `05eb16d`, M4 gained portable teach-once draft state over the immutable
profile contract. Canonical normalized region/rotation edits create a new
revision, global reorder spans source pages, invalid edits are nonmutating, and
revision overflow fails. A three-region/two-page draft survives exact JSON
save/reopen and plans two collated copies as B,A,C,B,A,C; the shared planner
also retains its uncollated and explicit non-label-page oracles. Four focused
draft tests and all 130 LabelCore tests pass. This closes M4-AC03 and M4-AC05
at automated level and adds partial M4-AC06 evidence only. Rendered native
editor controls, keyboard operation, exact-preview presentation, and installed
save/reload interaction remain open.

At `7c5e58b`, M4 gained reusable native SwiftUI teach-once components and a
main-actor editor model. The view exposes explicit millimeter geometry,
right-angle rotation, global ordering, keyboard shortcuts, distinct input/output
media summaries, accessible errors, and separate save versus unattended
approval. Preview planning consumes analyzed original-page geometry and renders
the original PDF through the exact packed bitmap/encoder path. Four native tests
prove black/white region correction changes packed bytes, invalid edits are
nonmutating, save/approval stay separate, and reload creates the next revision.
The complete CI-equivalent sequence passes 130 LabelCore and 63 LabelMac tests
in both configurations. This is partial M4-AC01/06/09/12 evidence only: the
components still need a signed setup-app host, document-open flow, hands-on
keyboard/accessibility evidence, queue binding, and installed recovery proof.

At `75c2aee`, M5 gained its first native SwiftUI app host and a bounded local
PDF-open path. Native 4x6 pages become full-page drafts without requiring an
artificial border; Letter and A4 pages use the existing bounded structural
analyzer; ambiguous two-label sheets, mixed page geometry, unexpected pages,
and over-cap documents fail before a draft is created. The app reuses the M4
editor, immutable profile store, original-PDF renderer, and exact packed
preview, while save and unattended approval remain separate. Seven focused
bootstrap tests and the complete CI-equivalent sequence pass with 130 LabelCore
and 70 LabelMac tests in both configurations. The release app bundle is thin
ARM64 with macOS 26.0 minimum, explicitly labeled local-ad-hoc, and verified
after signing both its executable and containing bundle. An explicit future
Developer-ID selection fails before build/signing rather than downgrading.
This closes M5-AC12 at automated level only. The app has not been installed or
launched for hands-on UI, accessibility, quarantine, helper, scheduler,
restart, or physical-printer acceptance.

At `349731e`, the setup app gained a conservative reference-printer setup
surface derived from the typed GC420d profile. It distinguishes reported
USB/stock/tear-off facts from an unobserved stable device identity, exposes
only the documented 2/3/4 inches-per-second choices, and labels that choice as
an unsaved session draft that changes no printer setting. Cutter is unavailable
for this setup; peeler, darkness, and installed tracking remain explicitly
unknown or unqualified. Stock and tear-off confirmation gate local workflow
editing, but queue installation stays unavailable because no device identity
was discovered. Four focused tests and the complete CI-equivalent sequence pass
with 130 LabelCore and 74 LabelMac tests in both configurations. The signed app
also launched as a normal process and quit cleanly. UI automation could not
start on this host, so visual layout, keyboard traversal, VoiceOver, discovery,
saved defaults, install, scheduler, restart, and hardware behavior remain
unverified; no M5 acceptance row is newly closed by this slice.

At `d502d49`, M5 gained a portable virtual-queue definition. Each queue binds
the exact immutable workflow and printer profile schema/revision/digest, uses a
deterministic scheduler-safe name, and targets an opaque physical-device
coordination digest shared by every workflow for that device. Version 1 admits
only direct-thermal, tear-off, and an optional speed already validated by the
bound printer profile; it rejects unqualified controls, unknown fields, paths,
raw commands, document payloads, duplicate identities, and oversized data. Six
focused tests and the complete CI-equivalent sequence pass with 136 LabelCore
and 74 LabelMac tests in both configurations. This is partial automated
M5-AC04/05/07 evidence only. No queue was created, no administrator path ran,
and scheduler defaults, unrelated printers, restart recovery, system-dialog
propagation, installed serialization, USB delivery, and physical output remain
unverified.

At `ff0f2dc`, M5 gained private immutable storage for virtual-queue intent.
Saving or loading a queue reopens the exact workflow schema/revision/digest and
requires the separate user qualification for that exact value. It also checks
the printer schema/revision and a caller-supplied exact printer digest; a future
trusted printer-profile store still needs to own that digest. Owner-only
no-follow directories, bounded regular-file reads, complete writes, file and
directory `fsync`, and exclusive atomic rename make same-byte publication
idempotent and different-byte publication a conflict. Five focused tests cover
reference mismatch, missing qualification, tampering, unsafe roots, and
concurrent conflicting writers. The complete CI-equivalent sequence passes 136
LabelCore and 79 LabelMac tests in both configurations. This is additional
partial automated M5-AC05/07 evidence only. Active-revision selection,
scheduler publication, install/update/restart recovery, unrelated printer and
default preservation, and cross-queue delivery remain unverified.

At `87c7e8c`, the typed printer profile gained an exact bounded private JSON
contract. It preserves capability evidence, installed observations, media and
calibration, transport, and private stable connection identity while public
identity descriptions remain redacted. Deterministic ordering and exact keys
make the bytes suitable for immutable digest binding; malformed observations,
invalid evidence, unknown fields, duplicate speeds, bad types, and size-limit
violations fail closed. Five focused tests round-trip both the GC420d reference
and a fully observed synthetic profile. The complete CI-equivalent sequence
passes 141 LabelCore and 79 LabelMac tests in both configurations. This is
partial automated M3-AC01/13 and M5-AC05/07 evidence only. The immutable native
printer-profile store, real discovery/observation, active queue selection,
scheduler publication, USB delivery, and hardware validation remain open.

At `3fc7e58`, M5 gained a private immutable printer-profile store, and virtual
queues stopped accepting a free-standing printer digest from their caller. The
store hashes the canonical profile bytes and returns the exact reference used
by queue intent. Queue load reads that bounded reference from the same bytes,
resolves the exact stored profile, completes the full queue decode, and then
revalidates the qualified workflow. A shared owner-only descriptor-relative
primitive provides bounded no-follow reads, stable metadata checks, complete
writes, `fsync`, and exclusive atomic publication for printer profiles and
queue intents. Nine focused store/queue tests cover wrong digests, malformed
and tampered files, invalid identities, immutable and concurrent conflicts, and
exact round trips. The complete CI-equivalent sequence passes 141 LabelCore and
83 LabelMac tests in both configurations. This remains partial automated
M3-AC01/13 and M5-AC05/07 evidence: discovery, active revision selection,
scheduler publication, lifecycle recovery, USB, and hardware remain open.

At `087458d`, M5 gained a portable active-queue revision contract. An active
selection targets the exact immutable queue schema/revision/digest and records
a generation plus prior digest for a future compare-and-swap publisher. Initial
and later history invariants fail closed, as do unknown fields, embedded paths,
commands/documents, bad scalar types, and size-limit violations. Queue saves now
return their canonical immutable reference, and reference loads reject a wrong
digest, so a held job can retain its exact queue revision independently of a
later active selection. Four focused contract tests and updated queue-store
coverage pass; the complete CI-equivalent sequence passes 145 LabelCore and 83
LabelMac tests in both configurations. This is partial automated M5-AC05/07
evidence only. Native compare-and-swap persistence, crash recovery, scheduler
publication/rollback, held-job integration, restart behavior, and system state
preservation remain open.

At `aa11db9`, M5 gained private compare-and-swap persistence for that active
queue pointer. Each update resolves the exact immutable queue, printer, and
qualified workflow references, takes a per-queue descriptor-relative `flock`,
compares the complete expected selection, advances its generation/history, and
atomically replaces bounded canonical bytes with file and directory `fsync`.
Stale writers, fabricated digests, malformed or tampered bytes, unsafe storage,
and repeated revisions fail closed; a post-rename directory-sync failure is
explicitly uncertain rather than advertised as safe to retry. Four new focused
tests bring the queue/store group to nine tests and the complete CI-equivalent
sequence passes 145 LabelCore and 87 LabelMac tests in both configurations.
This is additional partial automated M5-AC05/07 evidence only. Scheduler
publication and rollback, held-job capture, UI defaults, restart repair,
uninstall, system-state preservation, and all administrator/hardware evidence
remain open.

At `d6c4130`, M3/M5 gained a bounded deterministic accepted-job ticket. The
ticket binds the exact immutable queue, workflow, printer profile, physical
device coordination digest, and active-selection generation; records source
identity and bounded intake provenance; makes final ordering and skipped pages
explicit; assigns copies, page ranges, extraction, orientation, and scaling to
exactly one owner; and snapshots fully resolved printer controls including the
media-geometry request. Full decode requires resolution of every exact immutable
reference and independently re-derives the output plan, so changed revisions,
ordering, ownership, unsupported controls, unknown fields, oversized data, and
overflowing copy expansion fail closed. Eight focused tests and the complete
CI-equivalent sequence pass with 153 LabelCore and 87 LabelMac tests in both
configurations. This is partial automated M3-AC02/12 and M5-AC05/07 evidence
only. The ticket is not yet a persistent accepted-job record or scheduler intake
boundary; held-job release, restart recovery, retention, system-dialog option
propagation, cross-process delivery, and all administrator/hardware evidence
remain open.

At `8bd8c32`, M3/M5 gained private immutable persistence for accepted-job
semantics. Save and load both re-resolve the exact queue, workflow, and printer
revisions and rerun complete ticket validation; canonical bytes and the
requested acceptance identity must match. Acceptance IDs are hashed on disk,
same-byte saves are idempotent, and different or concurrent bytes conflict
without replacing the winner. A focused regression advances the active queue
to a later immutable revision and proves the accepted ticket still reloads its
earlier queue and generation. Five focused tests and the complete CI-equivalent
sequence pass with 153 LabelCore and 92 LabelMac tests in both configurations.
This is partial automated M3-AC12 and M5-AC05/07 evidence only. The store holds
no source or rendered payload, and scheduler intake, source-spool ownership,
job-state/cancellation persistence, retention, restart recovery, publication,
delivery, and administrator/hardware evidence remain open.

At `e2b6332`, accepted-job persistence became an atomic ticket/source bundle.
The canonical resolved ticket and its exact original PDF bytes are fully
written and synchronized in an owner-only temporary directory before one
exclusive directory rename publishes the pair. Source count and digest are
checked before publication and on every load, exact immutable references are
re-resolved, and owner-only no-follow directory plus regular single-link file
checks constrain reloads. Injected failures at three pre-commit boundaries
leave no visible or temporary bundle; a failure after rename reports an
uncertain commit while preserving a complete recoverable bundle. Nine focused
tests and the complete CI-equivalent sequence pass with 153 LabelCore and 96
LabelMac tests in both configurations. This is additional partial automated
M3-AC12 and M5-AC05/07 evidence only. Descriptor-bound scheduler intake,
job-state/cancellation persistence, retention and deletion policy, held-job
release, restart recovery, cross-process delivery, and all administrator and
hardware evidence remain open.

At `ac6a178`, M3 gained a bounded canonical accepted-job state contract.
Accepted, prepared, waiting, transmitting, transmitted, device-confirmed,
uncertain, failed-before-transmission, and cancelled-before-transmission remain
distinct. Prepared and later states bind one payload digest and length; byte
progress cannot move backward, a transmitted job is not device-confirmed, and
uncertainty is terminal. Each update increments a generation and names the
prior canonical record digest so a future compare-and-swap store can reject
stale writers and broken histories. Six focused tests and the complete
CI-equivalent sequence pass with 159 LabelCore and 96 LabelMac tests in both
configurations. This is partial automated M3-AC09/12 and M5-AC07 evidence only.
Persistence, cancellation-token authorization, scheduler result mapping,
restart recovery, and all installed/hardware evidence remain open.

At `fc2c8de`, accepted-job state became private compare-and-swap persistence.
The initial canonical accepted record is part of the same exclusive directory
publication as the ticket and original PDF. Later updates take a per-job
cross-process lock, compare the complete expected record, bind the next
generation to the exact prior canonical digest, and atomically replace the
owner-only state file. Concurrent writers have one winner; post-rename failure
is uncertain and recoverable. Cancellation is a separate operation whose
bounded raw capability must hash to the ticket's stored digest using
constant-time comparison; ordinary transitions cannot forge cancellation, a
wrong capability has zero state effect, and raw capabilities are not persisted.
Fourteen focused tests and the complete CI-equivalent sequence pass with 159
LabelCore and 101 LabelMac tests in both configurations. This is additional
partial automated M3-AC09/12 and M5-AC07/09 evidence only. Scheduler intake,
prepared-artifact integration, scheduler retry mapping, restart recovery,
retention/deletion policy, and all installed/hardware evidence remain open.

At `acf11ab`, M3 gained a complete ordered prepared-job payload contract. The
contract requires exactly one typed production-encoder result per resolved
output label, preserves that order, requires one immutable printer-profile
snapshot across every label, rejects empty labels, and preflights the aggregate
64 MiB bound before concatenation. Direct public construction of individual
prepared labels is removed, narrowing public creation to the typed encoder.
Seven focused tests and the complete CI-equivalent sequence pass with 163
LabelCore and 101 LabelMac tests in both configurations. This is partial
automated M3-AC02/09 and M5-AC07 evidence only. Persistent artifact publication,
the accepted-to-prepared atomic boundary, real multi-page rendering, scheduler
intake, delivery, and all installed/hardware evidence remain open.

At `9dfe442`, prepared output became a durable, state-authorized artifact. The
typed payload now binds each encoder result to the exact resolved output
identity and preserves the resolved controls used to generate its bytes.
Publication verifies output order, controls, and the immutable printer snapshot
against the accepted ticket, then synchronizes an exclusive owner-only
`prepared.zpl` before atomically advancing `accepted` to `prepared` with its
exact digest and count. Digest-only preparation through the general state API
is rejected. Pre-state faults leave an inert exact-retry-only orphan; different
bytes conflict. Post-state-rename failure is uncertain and recoverable. Every
payload-bearing read and later transition revalidates the artifact, including
regular-file, owner, mode, link-count, stable-metadata, size, and digest checks.
Seven core and eighteen store-focused tests plus the complete CI-equivalent
sequence pass with 163 LabelCore and 105 LabelMac tests in both configurations.
This is additional partial automated M3-AC02/09/12 and M5-AC07/09 evidence only.
Scheduler intake, real multi-page preparation orchestration, held-job release,
delivery/result mapping, restart enumeration, retention/deletion policy, and
all administrator/hardware evidence remain open.

At `8a7fef8`, the imaging decision became part of the immutable job contract.
Workflow schema 2 requires the exact monochrome policy and parameter; accepted
ticket schema 2 copies it and rejects divergence from the referenced workflow.
Prepared payload publication also requires the ticket policy before it can
create an artifact, and verified prepared loads return that binding. The native
editor no longer carries an independent conversion default: exact-bitmap
preview uses the draft profile's policy. Legacy schema-1 workflow/ticket bytes
fail closed instead of acquiring a guessed threshold. The complete
CI-equivalent sequence passes with 164 LabelCore and 105 LabelMac tests in both
configurations. This is additional partial automated M2-AC05/09, M3-AC02/12,
M4-AC06/09, and M5-AC07/09 evidence only. Explicit pre-release profile
recreation, real accepted-job rendering, scheduler intake, installation,
transport, and all physical evidence remain open.

At `c9a652e` plus review remediation `92606bb`, the M1 discard transaction
closes the remaining competing-
invocation rollback defect identified as R10. Automatic rollback is enabled
only after this invocation successfully reserves the protected root and then
requires the exact random transaction identifier from its protected intent.
It cannot adopt a generic matching record. Catchable signals are deferred
across effective root creation until rollback eligibility is recorded, and
explicit recovery accepts only the exact current or immediately preceding
record shape. A queue found by the late absence
check, or one left after an ambiguous queue-create result, is retained with
the filter and intent instead of being deleted. Explicit `--remove` remains a
separate record-validated recovery operation. Four contention regressions join
the existing mutation-boundary and signal harness. The complete local
CI-equivalent sequence passes with 62 Python, 164 LabelCore, and 105 LabelMac
tests in both configurations, plus 132 independent round trips, 15 backend ABI
cases, 10 filter ABI cases, and one inert pipeline case. This is source-level
M1 transaction safety evidence only. No administrator authorization, queue,
protected path, scheduler job, system setting, or printer was changed; all M1
integration acceptance remains open.

At `9019eb6`, the final PR #30 review findings were addressed conservatively.
Because the scheduler create operation can also modify an existing destination,
neither command success nor matching URI readback is treated as exclusive queue
acquisition. Automatic rollback now retains any present queue and its protected
recovery evidence; only explicit record-validated recovery may remove it. New
regressions cover a successful create-or-modify race and TERM during queue
readback, with zero destructive action against the ambiguous queue. The Python
suite now has 64 passing tests. No administrator authorization, queue, protected
path, scheduler job, system setting, or printer was changed.

At `88fb87e`, bounded ingestion closes review finding R14. All prospective
regular-file reads use one shared nonblocking, no-follow descriptor-open rule
before validating type, owner, link count, permissions, size, and stable
metadata. This covers path-based CLI PDF/ticket input and descriptor-relative
state, prepared-payload, workflow, printer-profile, queue, and active-selection
records. Native subprocess regressions impose a two-second hard deadline on
FIFOs with and without a writer; separate real CLI cases verify FIFO PDF and
ticket rejection before worker startup. Local validation passes with 60 Python,
164 LabelCore, and 107 LabelMac tests, plus the complete offline accelerator
suite. This is partial automated M2-AC09/10 and M3-AC09/12 evidence only. It is
not scheduler intake, installed-spooler, transport, or physical-printer
evidence, and no system or printer state changed.


At `9019eb6`, the final PR #30 review findings were addressed conservatively.
Because the scheduler create operation can also modify an existing destination,
neither command success nor matching URI readback is treated as exclusive queue
acquisition. Automatic rollback now retains any present queue and its protected
recovery evidence; only explicit record-validated recovery may remove it. New
regressions cover a successful create-or-modify race and TERM during queue
readback, with zero destructive action against the ambiguous queue. The Python
suite now has 64 passing tests. No administrator authorization, queue, protected
path, scheduler job, system setting, or printer was changed.

At `5a1d04a`, review finding R11 is closed at the native persistence boundary.
Lifecycle state schema 2 names the digest of the exact canonical accepted
ticket, and `AcceptedJobStateStore` is constructed from a stable
descriptor-backed `AcceptedJobStore` capability. Ticket authorization, state
comparison, prepared-artifact validation, and mutation now occur under the same
locked bundle descriptor. Cross-store tests prove that two valid repositories
sharing an acceptance identifier cannot lend cancellation tokens or expected
states to one another, and a path-replacement test proves that a bound store
cannot be redirected to a new repository at the old pathname. Local validation
passes with 64 Python, 164 LabelCore, and 109 LabelMac tests, including 20
focused lifecycle tests. Review remediation `8a3ef38` additionally migrates
canonical schema-1 lifecycle records only under the descriptor-bound bundle
lock after binding them to the verified ticket digest. Waiting jobs remain
cancellable, and transmitting or uncertain jobs retain exact byte progress.
The complete local sequence now passes with 64 Python, 165 LabelCore, and 111
LabelMac tests. R12 and R13 remain open; no scheduler, transport,
administrator, or hardware path was exercised.

At `1e51a8b`, review finding R12 is closed at the accepted-bundle publication
boundary. An identical save retry now repeats the accepted-jobs parent-directory
sync before acknowledging success; sync failure remains `commitUncertain` even
when exact bytes are visible. Regressions inject that actual barrier, cover
persistent failure and later recovery, pause one writer between rename and sync
while a duplicate writer confirms durability, and prove that retries never
reset an already-prepared lifecycle record. Local validation passes with 64
Python, 165 LabelCore, and 114 LabelMac tests, including 25 focused store tests.
This does not claim universal power-loss persistence, scheduler acceptance, or
hardware evidence.

At `f42226d`, review finding R13 is closed at the immutable configuration-store
boundary. Workflow profiles, unattended qualifications, printer profiles, and
virtual queues share a publisher that distinguishes pre-rename failure from a
visible but durability-unconfirmed commit. The latter carries the exact ID,
schema, revision, and canonical digest. Identical retries repeat the real
directory barrier; conflicts remain conflicts. Fault injection proves no final
record before rename, persistent uncertainty after rename, exact-byte recovery,
and later successful reconciliation. The complete local sequence passes with
64 Python, 165 LabelCore, and 119 LabelMac tests in debug and release. The
R10-R14 source findings are now addressed, but review and hosted exact-head CI
remain separate gates. No administrator, scheduler, transport, or hardware path
was exercised.

Review remediation `f4bb7f8` extends that durability boundary to the stable
store root. Every successful immutable publication now syncs both the category
directory containing the renamed record and its parent store directory. A
targeted fault test proves that successful category sync followed by failing
root sync returns exact commit uncertainty, leaves recoverable bytes, and
requires an identical retry to complete both barriers. The complete local
sequence passes with 64 Python, 165 LabelCore, and 120 LabelMac tests in debug
and release. This remains host-filesystem barrier evidence, not an
unconditional device-level power-loss claim.

Second-pass review remediation `c4798ef` completes the pathname publication
boundary. After syncing the record category and store root, publication reopens
the root through its containing directory, verifies the inode matches the
already validated root descriptor, and syncs that containing directory before
success. Exact visible bytes are now reconciled before fallible temporary-file
staging, so an ambiguous retry cannot be downgraded by a redundant staging
failure. Two targeted regressions cover both cases; LabelMac reaches 121 tests
in debug and release on the PR #34 stack.

At `c2e6e53`, M3 gains its first connected persisted-delivery path while
remaining deliberately inert. It reloads the exact accepted ticket and
prepared artifact, acquires the common physical-device lease, persists
zero-byte transmitting intent before any discard-sink action, advances bounded
monotonic byte progress, and records transmitted versus zero/partial uncertain
outcomes. Lease contention and invalid or repeated attempts have no sink side
effects. Seven new regressions bring LabelMac to 127 tests in debug and release;
the complete local sequence remains green with 64 Python and 165 LabelCore
tests. This is partial automated M3-AC05/07/08/09/12 evidence only. No CUPS,
TCP, USB, daemon, scheduler retry mapping, administrator path, or printer was
used, so all prescribed integration and hardware rows remain open.

Follow-up `297c6aa` removes the remaining caller-selected lease identity from
that path. `StoredPreparedJob` now carries the physical-device coordination ID
from the verified immutable ticket, and delivery derives its lock identity only
from that value before acquiring the lease. The existing contention regression
now holds the ticket-bound domain, proving that delivery cannot select an alias
to bypass the shared boundary.

Review remediation `e977b33` closes the two remaining first-pass findings. A
job durably left in `waiting` can resume because no sink action is permitted
before the subsequent transmitting-intent commit, while the ticket-derived
lease excludes a still-live prior owner. Lease contention is now explicitly
retryable because it changes neither lifecycle nor sink. The focused suite has
33 passing accepted-job tests and the complete LabelMac suite has 128 tests.
After merging PR #34 remediation `c4798ef`, exact combined head `9401b39`
passes 64 Python, 165 LabelCore, and 129 LabelMac tests in debug and release,
plus all independent oracle, ABI, inert-pipeline, and local-signature checks.

Second-pass review remediation `7929944` aligns pre-send retry classification
with durable lifecycle state. A fault before transmitting intent now reports
the retryable `failedBeforeTransmission` outcome while leaving the job in
`waiting`; it no longer writes a terminal state that rejects the advertised
retry. The regression retries the same acceptance ID and reaches
`transmitted`, with no first-attempt sink action. The focused accepted-job
suite passes all 33 tests.

At `5a34971`, the previously separate intake, rendering, preparation, and inert
delivery components gain one synthetic connected path. It reads an already
opened PDF with bounded descriptor-relative `pread`, so pathname replacement
cannot redirect the accepted bytes or alter the caller's file offset. The path
resolves the active immutable queue/profile chain, rejects layout and
unexpected-page mismatches before acceptance, persists the exact original PDF,
renders each planned region at the documented GC420d 8 dots/mm reference
pitch, publishes the complete typed prepared payload, and reaches only the
persisted in-memory discard delivery. A committed vector PDF completes through
`transmitted`; a multi-page mismatch publishes no accepted bundle. Three new
tests bring LabelMac to 132 tests in debug and release. This is synthetic
automated evidence only: no installed scheduler, production worker deadline,
IPC identity, transport, USB, administrator path, or printer is proven.

First-pass review remediation `6e11d16` makes that path bounded and genuinely
retryable. Per-label encoding now receives only the remaining portion of the
64 MiB job budget, so a large valid plan cannot eagerly retain gigabytes before
the aggregate check. Exact accepted-bundle lookup distinguishes absence from
an unsafe present record; prepared/waiting retries validate the source and
cancellation capability, repeat the durability barrier, reuse the stored
payload, and remain bound to the accepted queue even after active selection
changes. The workflow stock must also match the profile's observed loaded face
before acceptance. Five new regressions bring LabelMac to 137 tests in debug
and release. The complete exact-head gate also passes 64 Python, 165 LabelCore
debug/release, 132 independent round trips, all ABI/inert-pipeline checks, and
local ad-hoc product signature verification.

Second/final review remediation `887ddf5` preserves terminal delivery evidence
across a lost caller response. Exact re-entry into a persisted `uncertain` job
validates the immutable prepared artifact and returns the recorded accepted-byte
count without invoking delivery; persisted `transmitted` state is likewise
returned without a second sink pass. Re-entry also requires the ticket's queue
ID. Two regressions bring the focused/debug LabelMac suite to 139 tests; the
complete exact-head gate also passes 64 Python tests, 165 LabelCore tests in
debug and release, all 139 LabelMac tests in debug and release, 132 independent
round trips, all ABI/inert-pipeline checks, and local ad-hoc product signature
verification. Per the two-pass policy, no third review will be requested.

At `65dce21`, the first restart-recovery primitive reconciles one known
accepted-job ID without adding scheduler or printer I/O. It validates the exact
prepared artifact and acquires the same ticket-derived physical-device lease
as delivery before converting an abandoned `transmitting` record to terminal
`uncertain`, preserving the last known accepted-byte count. A held lease leaves
state unchanged; prepared/waiting jobs remain merely ready, and terminal
transmitted/device-confirmed/uncertain evidence is read without replay or
mutation. Four regressions bring LabelMac to 143 tests in debug and release.
The complete exact-head gate also passes 64 Python tests, 165 LabelCore tests in
debug and release, 132 independent round trips, all ABI/inert-pipeline checks,
and local ad-hoc product signature verification. This is partial automated
M3-AC09 evidence only: installed restart discovery, worker IPC, scheduler retry
mapping, transport, USB, and physical output remain unverified.

First-review remediation `75fca07` closes the ready-to-transmitting race. A
deterministic barrier advances the job after recovery's first read; the second
read now routes the observed transmitting state through the same physical-device
lease rather than returning an ownership-blind error. The focused recovery set
and all 144 LabelMac tests pass in debug and release. The exact-head complete
gate also passes 64 Python tests, 165 LabelCore tests in debug and release, 132
independent round trips, all ABI/inert-pipeline checks, and local ad-hoc product
signature verification. The second/final review is next.

Second/final review remediation `616a5d8` handles cancellation and pre-send
failure published between the same two reads. Recovery boundedly reloads the
monotonic lifecycle and returns the newer payload-free terminal outcome rather
than surfacing an avoidable invalid-state error. Two deterministic regressions
bring LabelMac to 146 tests in debug and release; the complete exact-head gate
again passes 64 Python tests, 165 LabelCore tests in debug and release, 132
independent round trips, every ABI/inert-pipeline check, and local ad-hoc
signature verification. Both permitted review passes are now reconciled; no
third review will be requested.

At `b45f93b`, restart discovery connects the pinned accepted-jobs directory to
the per-job recovery primitive. The bounded inventory verifies final hash names,
canonical ticket/source/state and immutable references, distinguishes owned
UUID staging directories from invalid artifacts, reserves cumulative source
read budget before ingestion, and checks declared prepared totals. The sweep
revalidates jobs independently in stable ID order and can reconcile a discovered
abandoned send without deletion or replay. Prepared reads now reject sizes
larger than their exact lifecycle binding before allocation. Six regressions
bring LabelMac to 152 tests in debug and release; the complete gate also passes
64 Python tests, 165 LabelCore tests in debug and release, 132 independent round
trips, all ABI/inert-pipeline checks, and local ad-hoc signature verification.
This is partial automated M3-AC09/12 evidence, not an atomic concurrent snapshot,
installed worker startup, scheduler mapping, retention/deletion, or printer pass.

PR #38 completed both permitted independent code-review passes cleanly at
`53c6b99`, with no inline findings. Hosted run `35069104708` passed that
same exact head by manual dispatch: repository preflight, macOS ARM, and
`ci-required` are green. Its log confirms the 64/165/152 suites, independent
oracle, ABI/inert-pipeline checks, and ad-hoc signatures. Stacked PRs do not automatically
trigger the workflow because its PR branch filter names only `main`.

The M1 read-only scheduler, filter-signature, and three pinned-PPD checks were
refreshed at `53c6b99`: all passed, with the experiment namespace absent and no
system state changed. Administrative apply/remove and held-job submission remain
NOT RUN; no scheduler or physical acceptance follows from these prerequisites.

At `79411af`, the CI pull-request trigger now covers stacked target branches,
while push builds remain restricted to `main`. The standard hosted runners,
read-only tokens, pinned actions, finite timeouts, cancellation, and fail-closed
aggregate remain unchanged. Repository preflight, 65 Python tests, 165 LabelCore
debug tests, and 152 LabelMac debug tests pass. Automatic PR #39 run
`35069832168` passed exact head `aaf8425` with repository preflight, macOS ARM,
and `ci-required` green; its log confirms 65 Python tests, 165 LabelCore and
152 LabelMac tests in debug and release, 132 independent round trips, all
ABI/inert-pipeline checks, and local ad-hoc signatures. This proves automatic
execution against a stacked target, not fork or deliberate-failure acceptance.
This configuration-only slice does not need
a separate correctness review or change printing behavior.

The M1 recovery guide now matches the reviewed `9019eb6` script boundary:
automatic rollback never removes a present queue, including after successful
create/readback, because queue creation is not exclusive. It retains all
recovery artifacts for explicit record-validated removal. This documentation
correction changes no script behavior and provides no new M1 integration pass.
Local repository preflight and 65 Python, 165 LabelCore debug, and 152 LabelMac
debug tests passed on the existing Tahoe host. Release tests are unchanged from
the preceding hosted run; they were not rerun for this documentation-only diff.

PR #40 automatic run `35070491708` revealed that the mandatory manifest update
caused native compilation even for a documentation-only diff. The scope
classifier now permits `MANIFEST.sha256` alongside only recognized documentation,
while manifest-only, code, workflow, unknown, and empty diffs still compile.
Repository preflight and 67 Python tests pass, including both new classification
regressions. This advances M0-AC06 implementation only; the hosted docs-only
skip/aggregate result remains to be proven after this classifier is available
in a PR base. No product code or scheduler behavior changed.

Classifier implementation `431f0d6` additionally passed 165 LabelCore and 152
LabelMac debug tests with pipe-failure propagation. The documentation-only
follow-up records the concrete manifest regression and supplies the intended
hosted skip/aggregate probe against that implementation branch. Its result is
now proven at exact `83aec67` by automatic PR #42 run `35070738539`:
repository preflight passed, native macOS skipped, and `ci-required` passed.
Its log confirms the false scope and skipped native aggregate inputs; Linux
ran 67 Python tests with one platform-specific skip. Deliberate-failure and
fork acceptance remain separate.

PR #41 full automatic run `35070667206` passed exact `431f0d6`; inspected logs
confirm 67 Python, 165 Core and 152 Mac tests in debug/release, 132 independent
round trips, every ABI/inert check, and ad-hoc signatures. PR #40 run
`35070491708` also completed successfully. The docs-only evidence head
`84ac6da` additionally passed run `35070883055` with native skipped and the
aggregate green. No installation or physical acceptance follows.

The isolated M0-AC06 probe at `11084e3` deliberately failed one Python test.
Automatic draft PR #43 run `35071242478` failed repository preflight and
`ci-required`, with native macOS skipped. Its log confirms the intentional
marker, test exit 1, and aggregate `REPOSITORY_RESULT=failure`; thus a failed
test does not produce a false green. Only the injected test was then removed.
Repository preflight and the normal 67 Python tests pass again. Hosted recovery
run `35071315857` passed exact `e464491` with native skipped and the aggregate
green; separate local Core 165 and Mac 152 debug tests passed. Both finite
M0-AC06 outcomes are now observed; fork/protection evidence remains separate.
No product, installation, scheduler, or printer
behavior changed; never merge the historical failing head.

The first administrator procedure is now explicitly limited to one held
synthetic PDF, one release, a 60-second observation deadline, and immediate
validated removal in `M1-SINGLE-JOB-ADMISSION.md`. It requires exact final filter
chain/URI verification before submission, brief acceptance while disabled,
immediate rejection, job-correlated filter metadata, and unchanged baselines.
It remains NOT RUN and grants no new privilege/device consent; broader M1
application/fidelity/restart/identity evidence stays open.

The isolated offline worker now rejects pre-cancelled bounded requests before
executable inspection/source staging and rechecks before child launch. A focused
regression preserves the distinct cancellation error; live-child termination
tests remain passing. The full local gate completed with 67 Python, 165 Core
and 153 Mac tests in debug/release, all independent oracle/ABI/inert checks,
and ad-hoc signatures. This is M2-AC09 evidence only, not atomic transport
arbitration or isolated-region integration into the synthetic pipeline.
PR #45 independent review completed cleanly at `cf379e8` against `42a4c80`.
Automatic hosted run `35071875026` passed the same exact head; inspected logs
confirm full 67/165/153 suites, all oracle/ABI/inert checks, and ad-hoc
signatures. No repeat review, merge, installation, or printer acceptance follows.

The existing isolated worker now accepts explicit extraction ticket schema 2:
upright normalized region, expected source rectangle, validated right-angle
rotation, and uniform fit. Schema 1 remains full-page only; unknown versions
remain rejected. Real-worker regressions prove exact direct/child region output,
rotation discrimination, and changed-source geometry rejection. The full local
gate passed 67 Python, 166 Core and 156 Mac tests in debug/release, all oracle,
ABI/inert cases, and ad-hoc signatures. Hosted CI/review and persisted-intake
connection remain pending; no scheduler or physical acceptance follows.

Synthetic intake now prepares each planned region through the bounded existing
worker, validates exact PBM dimensions/header/count/padding and regenerated
diagnostic encoding, then applies immutable production controls in the parent.
No in-process raster fallback remains. Full local validation passed 67 Python,
166 Core and 158 Mac tests in debug/release, oracle/ABI/inert checks, and ad-hoc
signatures. Ten focused tests passed. Page/structural PDF analysis remains
in-process, and deadlines are per child rather than whole-job. Hosted CI/review
and all scheduler/USB/installation evidence remain separate gates.

PR #46's extraction worker contract passed independent review and automatic
hosted run `35072850127` at exact `e8ae1fd`; inspected logs confirm the
67/166/156 debug/release suites, independent checks, and ad-hoc signatures.
PR #47's connected intake review completed cleanly at code head `38cef69`.
Automatic hosted run `35073499862` passed cumulative head `2e592f9` with all
three required jobs green. No scheduler or physical acceptance follows.

The next connected intake slice moves page-box/structural analysis into the
existing bounded child, with checked source-bound layout facts and explicit
output/anchor ceilings. Original bytes still feed final rendering. Focused
worker/layout/intake tests pass; the full local gate passed 67 Python, 166 Core
and 163 Mac tests in debug/release with all oracle/ABI/inert and signature checks.
Hosted run `35074656870` passed exact code head `67347e6`, with suite/signature
counts confirmed in logs; independent review completed cleanly at the same
head. Evidence is recorded
in `M3-ISOLATED-LAYOUT-ANALYSIS-2026-09-16.md`. Per-child deadlines are not a
whole-job bound, and installed scheduler/identity evidence remains open.

The shared preparation-budget slice uses one monotonic deadline for initial/retry
analysis and all label workers, with distinct processing interruption errors.
It does not renew time per label, manufacture persisted cancellation, or promise
to interrupt filesystem calls. Twenty-nine focused tests passed; the full local
gate passed 67/166/167 debug/release with all independent and signing checks;
hosted run `35075349804` and independent review passed exact code head `769f0c6`.
Counts/signatures were confirmed in logs. Evidence is recorded in
`M3-SHARED-PREPARATION-BUDGET-2026-09-16.md`.

The setup Preview button now runs original-PDF extraction in the bounded child
off the main actor, with cancellation and request/profile/selection-bound stale
result protection. Nine focused tests passed, including a completed-real-result
race. The app includes/signs the worker and requires a synthetic packaged-worker
equality smoke. Full local validation passed 67/166/172 debug/release, all
independent/inert checks, nested signatures and packaged-worker equality.
Hosted/review and all GUI evidence remain pending in
`M4-ISOLATED-EDITOR-PREVIEW-2026-09-16.md`. PDF opening/bootstrap remains
in-process; no scheduler or physical acceptance follows.


Setup document opening now moves bounded reading and original-PDF analysis off
the main actor, preserving failed/cancelled replacement drafts and rejecting
obsolete editor installation. The existing layout worker adds explicit capped
all-page analysis, and unchanged bootstrap builds unsaved profiles from checked
facts. Eighteen focused tests and the full local 67/166/178 debug/release gate
passed. Publication is deferred pending PR #50's genuine parent-death worker
supervision finding; its hosted CI is green but review is not clean. Evidence is in
`M4-ISOLATED-DOCUMENT-OPENING-2026-09-16.md`. Lifetime fix `6ff328a` is now
integrated locally at `26ee086`; the combined full gate passes 67/166/183 in
debug/release with independent checks, signatures and packaged-worker equality.
Publication remains held on PR #50's live second review/hosted CI. A finite
synthetic GUI checklist is prepared but unrun. GUI, security-scope policy and all
scheduler/privilege/device acceptance remain unverified.

PR #50's first independent review found that parent-only deadlines could leave
an orphaned native worker after app termination. The same-branch remediation
adds child-owned finite supervision and nonce/inode-bound scratch ownership with
shared writer locks and conservative bounded startup recovery. Five focused
native tests pass, including actual parent termination and independent timeout.
Full local validation passed 67/166/177 debug/release, independent oracle/ABI/inert
checks, ad-hoc signatures, and packaged-worker equality. Second review and hosted
exact-head CI remain pending; details and limitations
are in `M4-WORKER-LIFETIME-2026-09-16.md`. Hosted run `35076644936` passed the
earlier `77874a3` head but does not validate this remediation.

PR #50's second review completed at `6ff328a` with one genuine ancillary-recovery
failure issue. Recovery now returns a sanitized nonthrowing warning outside the
controller's setup initialization. Six focused native tests pass; full local
validation of this follow-up passed 67/166/178 debug/release with independent
checks, signatures and packaged-worker equality. The existing hosted run remains live;
it is not restarted or claimed terminal. No third review is requested.

Setup document opening now moves bounded reading and original-PDF analysis off
the main actor, preserving failed/cancelled replacement drafts and rejecting
obsolete editor installation. The existing layout worker adds explicit capped
all-page analysis, and unchanged bootstrap builds unsaved profiles from checked
facts. Eighteen focused tests and the full local 67/166/178 debug/release gate
passed. Publication is deferred pending PR #50's genuine parent-death worker
supervision finding; its hosted CI is green but review is not clean. Evidence is in
`M4-ISOLATED-DOCUMENT-OPENING-2026-09-16.md`. GUI, security-scope policy and all
scheduler/privilege/device acceptance remain unverified.

Document-opening local combined `bf9d21c` incorporates correction `5830f5b`.
The final full local gate passes 67/166/184 debug/release, all independent/ABI/
inert checks, ad-hoc signatures and packaged-worker equality. PR #50's two
findings are addressed and resolved. Its exact-head hosted run `35080048258`
remains live, so the opening slice remains unpublished. GUI inspection is
NOT RUN after the runtime startup failure; no installed acceptance follows.

At implementation `f9db898`, explicit manual PDF opening requests
bounded page geometry from the existing child, accounts for every page, and
creates full-page editable starting regions without guessed crops or structural
qualification. The default assisted path remains fail-closed. An edited-draft
regression exposed and corrected retained-decimal conversion in the shared
workflow codec, preserving exact identity instead of relaxing equality. Six
codec and 15 opening/bootstrap tests pass; full local validation passes
67/167/187 debug/release, all independent/ABI/inert checks, ad-hoc signatures
and packaged-worker equality. Hosted/review for this slice remain pending.
Details and unverified UI/source-selection gates are in
`M4-MANUAL-DOCUMENT-INTAKE-2026-09-16.md`.

Dependencies are verified: PR #50 run `35080048258` passed exact correction
`5830f5b` with 67/166/178 debug/release and signatures/equality confirmed in logs.
PR #51 first review completed cleanly at exact `ee36a34`; run `35080396474`
passed that head with 67/166/184 debug/release and all independent/signing checks.
No repeat review or merge follows. GUI and installed acceptance remain open.


The source-page-reference slice is connected locally to the editor. It reuses the
bounded original-PDF child and strict packed-output validator, labels display
pixels separately from exact print output, and overlays normalized bounds for
numerical/keyboard editing. Independent UUID/cancellation protects stale source
results and replacement opening. Four real-worker tests and combined `cdedc71`
full gate pass 67/167/192 debug/release, independent checks, signatures and
packaged-worker equality. Own hosted/review and parent's correction checks remain
pending. `M4-SOURCE-PAGE-REFERENCE-2026-09-16.md` records remaining GUI,
zoom and direct-selection gates. No installed or physical acceptance follows.

PR #52's first review identified fixed manual IDs preventing a second workflow
save. The same-branch correction assigns distinct IDs to new manual drafts and
preserves existing immutable records. Twelve focused bootstrap tests pass,
including two edited Letter/A4 workflows in one store and idempotent resave.
Full local validation passed 67/167/188 debug/release with all independent and
signing checks. Second review and new exact-head hosted validation remain
pending. Source-reference work is checkpointed locally
at `f1adeeb`; its full gate passed 67/167/191 debug/release with all independent
and signing checks, but publication waits for this dependency correction.

The source-page-reference slice is connected locally to the editor. It reuses the
bounded original-PDF child and strict packed-output validator, labels display
pixels separately from exact print output, and overlays normalized bounds for
numerical/keyboard editing. Independent UUID/cancellation protects stale source
results and replacement opening. Four real-worker tests pass; full validation
is pending. `M4-SOURCE-PAGE-REFERENCE-2026-09-16.md` records remaining GUI,
zoom and direct-selection gates. No installed or physical acceptance follows.

After each slice, record the actual commit SHA, acceptance IDs advanced, tests run,
results, remaining evidence gates and next safe action. Do not fabricate a repository
commit hash for this preparation archive or convert partial tests into full acceptance.

## PR2 merge preparation — finite extents

Source 2e56f2e3a38f80555cd6a81170adbfac97fe1f7a; [receipt](validation/M2-PR2-FINITE-EXTENTS-2026-09-17.md). Eight before-fix overflow acceptances reproduced; corner checks preserve negative origins across rotations/UserUnit.57Core both/native scaffold both/accelerator both/local-ad-hoc diagnostic and34Python/preflight passed. No scheduler/printer claim. Maintainer authorized merges through38; PR1 merged separately, native stack82 registered2–59. Next cascading rebase and exact-head hosted CI before further merges.

# Current implementation handoff — 2026-09-17

## Scope and authorization

The active goal is the full system in [EPIC.md](../EPIC.md), completing independent
implementation without inventing manual scheduler, GUI, administrator or physical
printer evidence. No merge or binary publication is authorized. Source changes stay
on the existing branch and PR. No printer I/O is the default. Preserve the frozen
Part B candidate; newer software artifacts are separate checkpoints.

Read the project [agent instructions](../AGENTS.md), [contracts](CONTRACTS.md),
[execution protocol](EXECUTION.md), and four active milestone files before work.
Historical checkpoints are preserved in [HANDOFF-HISTORY-2026-09-17.md](HANDOFF-HISTORY-2026-09-17.md).
Detailed per-slice evidence remains in [PROGRESS.json](PROGRESS.json) and validation files.

## Verified source and checks

- Branch: `codex/m2-ascii-graphic-compression`; open PR81, base
  `codex/m3-control-speed-boundary`. This is stacked unmerged work, not main.
- Published source/remote/PR equality verified at
  `37775b42007f3ca19ceb8e26970772ea30c896b8`. Latest published software
  implementation `f5a7483`: native-pitch/profile/device-domain geometry binding.
  Earlier explicit A assessments remain historical; new source needs reassessment.
- Latest completed finite900s `bash scripts/ci-swift.sh`, session88103, completed
  `FULL_GATE_EXIT 0`:104 Python/281 Core/334 native tests in debug/release,
  132 strict and180 ASCII oracle round trips per mode, finite benchmark and inert
  ABI/pipeline checks, ARM/minimum26 metadata, nested local ad-hoc signatures,
  unavailable Developer-ID negative, and packaged-worker PBM/ZPL equality.
  Local artifact: `artifacts/setup-app.B7XMVz`; no printer accessed.
- Restored focused tests passed after independent fault checks. Early lease release
  before status waits failed45assertions. Previous framing faults detected quantity2,
  ordinary cutter-mode substitution and omitted complete-profile binding; delivery
  accounting detected treating zero known accepted bytes as a retryable send attempt.
- Hosted run35236186182 completed success at exact604aef7 (archive store).
  Attempt-store run35238690886 passed at exact385a545. New coordinator/evidence
  run35240005700 passed at exactfc24c3d. CI-history/evidence run35241292200
  passed at exact8c24997. Queue run35244168027 passed at exact029ddd5. Geometry run35245718555 is
  in progress at exact37775b4; it does not cover local acceptance. Poll this exact handle.
- The two earlier cloud review passes apply to older base/head pairs. No third pass
  was requested, and these passes are not a verdict on subsequent changes.
- Local host evidence is macOS27 ARM; minimum-runtime26 and hosted checks are
  separate. No local compile or signature result proves retail installation policy.

## Implemented software boundaries

Original PDFs feed isolated Quartz rendering. Geometry, PDF boxes/rotation/UserUnit,
extraction/copy order and monochrome conversion are explicit. Packed previews and
canonical graphic encoding share actual bitmap inputs; the independent oracle stays
separate. Resource caps, finite worker budgets and cancellation are enforced.

Ordinary qualified controls cover motor speeds, darkness, tracking, geometry, signed
offsets and thermal method with immutable profile/queue/ticket snapshots and configured
defaults. Native utility drafts save/reopen exact bounded private-store revisions.
This private catalog does not manage installed product queues. Reference GC420d facts
remain constrained:USB, native8dots/mm, direct thermal, tear-off,2/3/4ips model choices;
unit sensing, current settings and identity remain unobserved.

Finishing schema8 storage binds independently qualified mode/accessory/stock and cut
intentions. Private-store plans, ordered raster hashes and original-source preparation
retain complete immutable context and shared validated normal-control bytes. Additional
output facts bind the exact full profile. Bounded framed candidates preserve quantity1
per expanded label, separate delayed-cut files and explicit completion/removal waits.
The delivery tracker preserves uncertainty after every attempted file. The inert
coordinator holds the kernel lease through all files and waits, then releases on scope
exit. Its bytes are discarded and all status is synthetic. Caller-provided simulator
coordination is not accepted device admission. Ordinary schema8 queue/ticket/encoder
admission remains gated.

Read the current finishing evidence in
[framing](validation/M3-FINISHING-OUTPUT-FRAMING-2026-09-17.md),
[delivery accounting](validation/M3-FINISHING-DELIVERY-ACCOUNTING-2026-09-17.md), and
[inert lease execution](validation/M3-INERT-FINISHING-LEASE-2026-09-17.md).

## Published exact-context artifact serialization

FinishingFramedArtifact now serializes exact immutable context plus separate ordered
files/status requirements. Reopen compares canonical bytes against independently supplied
context; it never parses attacker-controlled counts or manufactures replay authority.
Nine restored native focused cases passed; omitting original-source hash failed four
assertions with identical rasters/files. Full finite900s session1032 passed ownexit0 with the checks above;
log /tmp/zpl-finishing-artifact-full.log. Source/disclosure review passed with restored
hash unchanged. Implementation 9a14f80b7efa857f01a98e96a87e79e651501a50 is published;
hosted run35235059609 passed at its exact60257d1 checkpoint.
See [artifact serialization](validation/M3-FINISHING-FRAMED-ARTIFACT-2026-09-17.md).
The consolidated handoff/history and serialization checkpoints are now pushed.
The private finishing archive store below is also published and hosted-tested.

## Published immutable archive store

FinishingArtifactStore now publishes private bounded binary archives using the existing
immutable directory helper. Typed record-format capacity keeps four-record admission
and idempotent full-store readback consistent.38combined focused/restored native cases
passed; JSON-only capacity regression failed four assertions. Full finite900s session57062 passed ownexit0 with the current checks above;
log /tmp/zpl-finishing-store-full.log. Implementation 425e584c673d6316951be5a7e8c24b7791fd88ba is published;
hosted run35236186182 passed at exact604aef7;
see [store evidence](validation/M3-FINISHING-ARTIFACT-STORE-2026-09-17.md).
This does not supply durable delivery lifecycle or post-crash replay authorization.

## Locally validated M6 traceability tooling

The read-only report covers all 90 acceptance IDs / 21 requirements. It preserves exact
prescribed evidence levels, candidate/file bindings and current-failure veto. Explicit
per-ID ledger is empty; milestone prose/checkmarks cannot qualify rows. 14 focused/restored
and 103 Python cases passed with independent level/failure/source faults detected.
Finite full gate session24242 passed own exit0 with 103/272/324 tests and the
checks above; log /tmp/zpl-traceability-full.log. Implementation 947557476c5f4dd52dcd87d8600cd1089de5ada7 committed locally; exact hosted coverage pending; [tool guide](TRACEABILITY.md) and
[evidence](validation/M6-TRACEABILITY-REPORT-2026-09-17.md). No release qualified.

## Local conservative finishing attempt intent

FinishingAttemptStore adds bounded immutable intent tied to the independently revalidated
archive reference/context. Cold reopen preserves uncertainty without any byte callback;
absence is observation only, never retry authorization. All four modes exercise cold reopen,
idempotence, corrupt/context/cancel rejection and uncertain sync. Nine focused cases passed;
missing-intent fault failed exit1 and restored nine cases passed exit0; finite full gate session87410 passed FULL_GATE_EXIT 0 with 103/272/324 tests and
the checks above; log /tmp/zpl-finishing-intent-full.log. Implementation 3c96e68acdeeef4152aa5381f77be6e9dbd3d9c5 committed locally;
source push/remote/PR equality verified at385a545; hosted run35238690886 pending.
See [intent evidence](validation/M3-FINISHING-ATTEMPT-INTENT-2026-09-17.md).
Accepted lifecycle/device binding and sender integration remain open.

## Local inert persisted finishing integration

InertPersistedFinishingDelivery now composes exact archive/context intent with the
existing device lease before first discard, plus an artifact lease across simulator
aliases. Previous intent rejects restart. All four modes exercise no-attempt cancel/stop,
zero-byte attempt, synthetic waits, uncertain sync and lease release. Expanded nine tests
passed; publication/replay faults detected exit1, restored nine cases passed exit0.
Full finite gate session64896 passed FULL_GATE_EXIT 0 with 103/272/324 tests and
the checks above; log /tmp/zpl-persisted-finishing-full.log. Implementation 42a4caec2fb28ce8e752860cf494ddf9c37c6b69 committed locally; source push and hosted
coverage pending. See
[integration evidence](validation/M3-INERT-PERSISTED-FINISHING-2026-09-17.md).
No actual accepted sender/device status or replay authority is introduced.

## Local compatibility inventory refresh

[COMPATIBILITY.md](COMPATIBILITY.md) now records actual hosted26.6.2/25G83 arm64 and
local27.0/26A428 arm64 automation, separate from narrow reported GUI and absent installed/
physical qualification. Runtime, application, transport/accessory and distribution rows
retain exact pending gates; no qualified physical row or broad family/runtime claim.
Preflight/diffcheck passed. See [inventory evidence](validation/M6-COMPATIBILITY-INVENTORY-2026-09-17.md).
Documentation checkpoint 523fa6b committed locally; push pending.
Per-ID assessments and semantic review remain open.

## Explicit per-ID automated assessments

The ledger now records reviewed A-level assessments for M3-AC01 capability truthfulness
and M3-AC04 no implicit persistent mutation. Exact implementation/test/evidence bytes and
evaluated source bind these two declarations. Focused26Core tests passed exit0 and executable
inputs match the previous passing full gate. No integration/H/R criterion is promoted.
See [assessments](validation/M3-PER-ID-AUTOMATED-ASSESSMENTS-2026-09-17.md).
Global qualification remains incomplete and semantic review remains required.

## Local source-history inputs for CI qualification

Native CI and both compatibility candidates now fetch full history, matching the existing
preflight checkout. A real-Git regression enumerates all four settings, rejects a missing
ancestor, and recognizes evidence-only ancestry. Removing Intel candidate history failed
exit1; restored15focused/full104Python cases passed own exit0. Finite native full gate session76225 passed FULL_GATE_EXIT0 with104/272/324 tests and
the checks above; log /tmp/zpl-traceability-history-full.log;
see [history evidence](validation/M6-TRACEABILITY-CI-HISTORY-2026-09-17.md).
Implementation b4eb3bc8ef7bae8a63bd14f021c4502be0b097df committed locally, push/hosted validation pending.
After the passing full gate, M3-AC01/04 implementation/test hashes were checked unchanged
and fresh A records bind this source and new gate evidence. Earlier records remain
historical. Never exempt CI inputs from source binding; integration/H/R stay pending.

## Local offline finishing queue policy

FinishingQueueDefinition binds exact workflow/profile snapshots, stock and explicit whole
mode/schedule selection. Five focused/restored tests passed; snapshot/selection/stock
omissions independently failed exit1. No installed queue, actual reference-digest check or
accepted ticket is produced. Full gate session76703 passed exit0 with104Python/277Core/324Mac
in debug/release and oracle/inert/signature/packaged checks. Local implementation
8493efcbea4420ada22d70002a5d08e2010b5c37; publication pending. See
[queue evidence](validation/M3-FINISHING-QUEUE-DEFINITION-2026-09-17.md).
The canonical codec is now implemented locally; seven focused/restored cases passed and
canonical-byte omission failed two assertions. Full gate session28149 passed exit0 with
104Python/279Core/324Mac debug/release and oracle/inert/signature/packaged checks. Local implementation
a6d90b4a1d9ed8b7eb4e73e42513be2c39f56092; source publication pending. See
[codec evidence](validation/M3-FINISHING-QUEUE-CODEC-2026-09-17.md).
Private finishing queue storage is now locally implemented; five focused/restored cases
passed, including cold recovery of uncertain publication. Snapshot and both digest faults
independently failed exit1. Full gate session41257 passed exit0 with104Python/279Core/329Mac
debug/release and oracle/inert/signature/packaged checks. Local implementation
a6d90b4a1d9ed8b7eb4e73e42513be2c39f56092; source publication pending. See
[store evidence](validation/M3-FINISHING-QUEUE-STORE-2026-09-17.md).
Native-pitch/profile/domain geometry binding is locally implemented; eight focused/restored
cases passed and three independent guard omissions failed exit1. Full gate session56035
passed exit0 with104Python/279Core/332Mac debug/release and oracle/inert/signature/packaged checks; see
[geometry evidence](validation/M3-FINISHING-DEVICE-GEOMETRY-2026-09-17.md).
Original-PDF in-memory acceptance and retained-source preparation are now locally implemented.
Eight Core/ten native focused/restored cases passed; six selection/copy/control/source
omissions independently failed exit1. Full gate session88103 passed exit0 with104Python/281Core/334Mac
debug/release plus oracle/inert/signature/packaged checks. Local implementation
ccd7a9aab1175518fda1a8db783862ed865b1d81; source publication pending. See
[acceptance evidence](validation/M3-ORIGINAL-FINISHING-ACCEPTANCE-2026-09-17.md).
Next: durable canonical finishing ticket/source publication and identity-bound framing,
attempt intent, cancellation/lifecycle recovery. Actual identified unit correspondence remains open.

## Manual Part A and Part B

The maintainer reported issue80 Part A passed with the corrected local editor artifact
on the same macOS27 Mac. This is narrow reported GUI evidence; keyboard/VoiceOver,
minimum-runtime26 and the full GUI matrix remain open. See
[editor layout](validation/M5-EDITOR-LAYOUT-2026-09-17.md).

Part B has no result yet. The separately frozen local candidate is from source52ba93f;
the private pointer `/tmp/zpl-current-m1-candidate-path.txt` identifies its directory.
Do not replace those bytes with newer builds. The maintainer has been given the frozen
script's interactive `--apply` command. Await its output and stop on failure without
retry. The script prompts through OS authentication; agents never collect passwords
or invoke privileged installation.

The approved finite experiment is one discard queue transaction, one held synthetic
single-page PDF/one copy, one release, at most60seconds of observation and guarded
cleanup. Zero physical labels/device commands. No Zebra printer is required.
After successful apply, follow [single-job admission](validation/M1-SINGLE-JOB-ADMISSION.md):
strict final PPD and planned filter-chain checks; exact stopped/rejecting/unshared
`file:///dev/null` queue/default readback; held-job attributes; one resume; correlated
schema2 filter metadata and finite discard completion; then owned-job/queue cleanup.
Missing metadata is inconclusive, not a pass or reason to enable global verbose logging.
Use the fixed verified local scheduler endpoint and controlled client environment.
Recovery and readback details:
[transaction recovery](validation/M1-TRANSACTION-RECOVERY.md),
[IPP readback](validation/M1-READONLY-IPP-READBACK-2026-09-16.md).
Part B alone does not accept the production adapter or complete M1.

## Remaining implementation and evidence

Next independent software work: validate the local intent/coordinator integration,
then accepted-context framed-artifact binding and durable lifecycle/restart recovery; persistent exact-profile output qualifications; accepted finishing
queue/ticket/device and qualified-pitch binding; actual bounded file/status provider
integration retaining ownership throughout waits. These must reuse established
immutable stores and coordination invariants, not manufacture accepted-device authority
from the private utility catalog or flatten finishing files into raw TCP bytes.

Accepted-context gap inspection: VirtualQueueDefinition admits schemas1–6 and profile1–7,
with tear-off defaults; ResolvedJobTicket admits schemas2–7 and independently checks queue/
printer references in its initializer. Finishing profile8 cannot enter either path. The
next admission slice must extend typed queue/defaults and ticket serialization/validation,
then store/load and preparation binding together, with regressions for every reference,
mode/schedule/output-order/source/device/cancellation combination. Preserve ordinary role
rejection until the separate finishing path is complete; M1 privilege/backend identity
still requires its prescribed real scheduler evidence before production assumptions.


Manual M1 must establish actual scheduler fidelity/options, sandbox/helper identity,
backend lifetime and retry behavior before production adapter assumptions. Installed
queue management, privileged authorization/lifecycle, restart repair and system-dialog
visibility remain open. GUI/accessibility and compatibility/release matrices also remain
open. M6 traceability/evidence-integrity tooling is implemented; deliberate per-ID
evidence backfill and semantic review remain open. Empty/blocked evidence cannot
promote local compilation to installation or hardware qualification. M6 is not implemented/accepted simply because local builds pass.

Physical qualification requires separately authorized named hardware and finite label/
command budget. GC420d USB4×6pre-cut tear-off/no cutter is the primary target; retain
separate S2 accessory/model evidence. USB unplug/replug, output quality/count/order,
physical status/faults, actual cross-queue serialization and finishing remain unobserved.
Never promote compiled, inert, reported GUI or hosted checks into printed evidence.
Do not automatically calibrate/reset/save/upgrade firmware/erase or replay ambiguity.
