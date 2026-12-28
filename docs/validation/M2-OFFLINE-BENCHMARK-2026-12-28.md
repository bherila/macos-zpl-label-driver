# M2-AC12 offline release benchmark — 2026-12-28

Level I, local Apple Silicon, clean merged source `7e9a32f2b7c9201aa0c16741751736fa6eeee05d`.
One synthetic 4×6 PDF page with the committed ticket. The harness measures the
release command and its isolated render path. No scheduler, transport or printer.
Run from the repository root and choose a fresh output directory outside the tree.

```sh
swift build --package-path Packages/LabelMac -c release
python3 scripts/benchmark_offline.py --output "$(mktemp -d)/benchmark.json"
```

Across 20 warm runs the median was 123.94 ms and p95 was
133.56 ms. The peak warm resident size was 13,320,192
bytes and throughput at p95 was 7,420,194 pixels/s.
The prepared graphic occupied 248,814 bytes.
These measurements describe one reference machine. They impose no CI threshold.

```json
{
  "cold": {
    "maximumResidentBytes": 13123584,
    "milliseconds": 135.92958397930488
  },
  "coldDefinition": "first timed invocation after an untimed release build; filesystem caches are not purged",
  "environment": {
    "architecture": "arm64",
    "macOSBuild": "26C91",
    "macOSVersion": "27.3.1",
    "referenceMachine": "Apple Silicon MacBookPro18,3",
    "swift": "Apple Swift version 6.4.4 (swiftlang-6.4.4.3.6 clang-2100.5.3.3)",
    "xcode": "Xcode 27.3 / Build version 27C47"
  },
  "gitDirty": false,
  "gitHead": "7e9a32f2b7c9201aa0c16741751736fa6eeee05d",
  "inputs": {
    "executable": "Packages/LabelMac/.build/arm64-apple-macosx/release/label-driver",
    "executableSHA256": "c0f72c0fb92b1637ac6a649468d311a735c7bebdfa2faf524c7b73e67643e5b1",
    "fixture": "Fixtures/generated/native-vector.pdf",
    "fixtureSHA256": "24af4c33cd98b4373048c3fdf88085a1da098e7cebc97b147d051fd99ecf5c61",
    "ticket": "Examples/offline-ticket-v1.json",
    "ticketSHA256": "d6a74471a2e062f1c048a82c3eaa691914afd3452a2fab1d5fcc6535204df9d3"
  },
  "limitations": [
    "No scheduler, USB transport, printer mechanics, first-label time, or sustained physical rate is measured.",
    "This local baseline is not a shared-runner performance threshold."
  ],
  "measurementTool": "Python monotonic wall clock around /usr/bin/time -l and label-driver validate; RSS is the command value reported by macOS",
  "prepared": {
    "formatScope": "offline-graphics-envelope-not-state-normalized",
    "heightDots": 1219,
    "pixels": 991047,
    "widthDots": 813,
    "zplBytes": 248814
  },
  "rawWarm": [
    {
      "maximumResidentBytes": 13090816,
      "milliseconds": 134.05900000361726
    },
    {
      "maximumResidentBytes": 13156352,
      "milliseconds": 123.82312497356907
    },
    {
      "maximumResidentBytes": 13090816,
      "milliseconds": 133.56079201912507
    },
    {
      "maximumResidentBytes": 13058048,
      "milliseconds": 124.86033397726715
    },
    {
      "maximumResidentBytes": 13172736,
      "milliseconds": 124.05970902182162
    },
    {
      "maximumResidentBytes": 13041664,
      "milliseconds": 120.85654097609222
    },
    {
      "maximumResidentBytes": 13123584,
      "milliseconds": 124.66987496009097
    },
    {
      "maximumResidentBytes": 13008896,
      "milliseconds": 124.58033399889246
    },
    {
      "maximumResidentBytes": 13320192,
      "milliseconds": 124.24274999648333
    },
    {
      "maximumResidentBytes": 13041664,
      "milliseconds": 123.816583014559
    },
    {
      "maximumResidentBytes": 13172736,
      "milliseconds": 125.5867499858141
    },
    {
      "maximumResidentBytes": 13025280,
      "milliseconds": 126.0126669658348
    },
    {
      "maximumResidentBytes": 13172736,
      "milliseconds": 124.32712502777576
    },
    {
      "maximumResidentBytes": 13156352,
      "milliseconds": 122.06758302636445
    },
    {
      "maximumResidentBytes": 13189120,
      "milliseconds": 120.7029580255039
    },
    {
      "maximumResidentBytes": 12926976,
      "milliseconds": 120.50024996278808
    },
    {
      "maximumResidentBytes": 12943360,
      "milliseconds": 120.20100001245737
    },
    {
      "maximumResidentBytes": 13303808,
      "milliseconds": 123.16158402245492
    },
    {
      "maximumResidentBytes": 13156352,
      "milliseconds": 123.54454200249165
    },
    {
      "maximumResidentBytes": 13025280,
      "milliseconds": 120.06687500979751
    }
  ],
  "schemaVersion": 1,
  "scope": "offline-release-render-and-encode-no-transport",
  "warm": {
    "maximumMilliseconds": 134.05900000361726,
    "maximumResidentBytes": 13320192,
    "medianMilliseconds": 123.94141699769534,
    "minimumMilliseconds": 120.06687500979751,
    "p95Milliseconds": 133.56079201912507,
    "pixelsPerSecondAtP95": 7420194.093024608,
    "preparedBytesPerSecondAtP95": 1862926.9581178539,
    "runs": 20
  },
  "warmDefinition": "subsequent separate CLI invocations using identical fixture and ticket bytes"
}
```
