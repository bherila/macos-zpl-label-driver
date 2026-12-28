# Offline editor, signing and evidence refresh — 2026-12-28

The reviewed tree of [#187](https://github.com/bherila/macos-zpl-label-driver/pull/187)
matched merged source `7e9a32f2b7c9201aa0c16741751736fa6eeee05d`. All required checks passed in
[ARM CI](https://github.com/bherila/macos-zpl-label-driver/actions/runs/52241482438).
Local Apple Silicon validation used macOS 27.3.1, Xcode 27.3 and Swift 6.4.4.

## Existing records

All 102 SHA-256 citations across 65 paths matched both the Git objects at the merged
revision and the local bytes. Ten level A rows move from
`fa97b1b625bf6da65f8d9e97cf58da6d2bb0f4ff` to that revision. Seven replace the
[previous receipt](EVIDENCE-RESEAL-AFTER-LOCAL-APP-INSTALL-2026-12-27.md) in place.
M2-AC09, M4-AC02 and M4-AC13 only change their source binding. The old receipt
preserves the earlier chain. No previous test or validation report was removed.

## New automated records

Run `make check` on Apple Silicon. Both configurations passed the accelerator,
488 LabelCore and 477 LabelMac tests. The Python suite passed 302 tests.
The following observations are level A.

- **M2-AC02.** The supported extraction input is the original PDF. With identical
  page geometry and analysis anchors, move the ink from the selected half to the
  other half. Prepare the separate source preview first. The output worker produces
  ten packed rows of FF C0 and then ten rows of 00 00. Substituting the preview PBM
  for the PDF failed the test. No raster-input qualification is claimed.
- **M4-AC07.** Both border analysis and barcode location detection use the capped
  grayscale analysis raster. The layout worker returns page boxes and observed
  anchors. Its binding, bounds and fixture tests exercise both analysis paths.
  Replacing each detector’s grayscale input with blank pixels failed its border
  or barcode fixture test. All 14 focused tests passed after restoring the inputs.
  The extraction worker receives original bytes and a planned region. The editor
  test pins the PBM header and packed pixels and compares the complete ZPL graphic
  with independent literals including row padding. Clearing the PBM failed the test.
  A centered 288 × 432 point crop on Letter matched the native bitmap at 813 × 1219.
  Shifting the crop failed the comparison.
- **M4-AC08.** Codec and transfer tests rejected malformed, oversized, unknown-schema
  and unknown-field input, including path, command and document fields. Path-like and
  command-like identifier text remains opaque metadata. The real store wrote a
  digest-based filename, import assigned a new identifier and the exact graphic
  contained only the expected pixel data. Changing the filename failed the test.
- **M5-AC12.** The default build passed ad-hoc verification for the app and worker.
  An explicit Developer-ID request returned 2 with its dedicated refusal before
  platform checks or build. A malformed extra argument previously reached the
  platform check. The regression now requires usage refusal. No certificate,
  notarization or working Developer-ID build is claimed.

Mutation runs used disposable edits restored before the passing suites. No level A
record claims interactive GUI, queue installation or printer acceptance.
See the [separate release benchmark](M2-OFFLINE-BENCHMARK-2026-12-28.md) for M2-AC12.
