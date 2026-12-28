# Test fixtures

[generated/manifest.json](generated/manifest.json) indexes concrete original PDFs and HTML.
See [generator and validation instructions](../tools/fixtures/README.md).

The broader [catalog](catalog.json) retains 24 planned families. Nineteen PDFs now
provide concrete but **partial** coverage; the remaining families stay planned.
Presence of a fixture is not evidence that the driver handles it. Keep damaged,
status/IPC and genuine application-path coverage in the backlog.

[labelmerge/manifest.json](labelmerge/manifest.json) indexes PDFs produced by the real
[LabelMerge](https://github.com/bherila/labelmerge) PDF code: thermal 4x6 labels, the same labels as
a Letter proof with cut marks, an Avery 5164 sheet with one-label-per-page references, and a picture
of printer dots. It records the LabelMerge commit, the call, byte hashes and each label's position.
All names and addresses are fictional.

Never commit real addresses, customer labels, serials or proprietary driver artifacts.
Generated inputs use explicit synthetic payloads, not actual courier labels.
