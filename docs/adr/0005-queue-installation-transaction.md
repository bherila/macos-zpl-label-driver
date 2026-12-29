# ADR 0005 — Queue installation transaction and privileged boundary

Status: **proposed**, amended 2026-11-09 with the maintainer's decisions D15–D24; decides no installation and authorizes none
Date: 2026-09-19
Decision owner: maintainer
Related requirements / acceptance IDs: M1-AC01, M1-AC06–AC08, M1-AC10, M1-AC11, M1-AC13,
M3-AC07–AC09, M4-AC12, M5-AC03, M5-AC05–AC08, M5-AC13. Issues [#129], [#123], [#89], [#80].

## Context and observed evidence

Observed on `main` at `a3f64c0`, 2026-09-19, by reading the tree:

- `ReferencePrinterSetupModel.canInstallQueue` (`ReferencePrinterSetup.swift:292`) requires three things:
  `stockLoadedConfirmed && tearOffConfirmed`, a workflow that validates, and an `.observed` stable
  identity on the profile's connection.
- Its **only** consumer anywhere in `Sources/` is a status icon (`ReferencePrinterSetup.swift:573`).
- There is no `installQueue`, `lpadmin`, `SMAppService`, `AuthorizationCreate`, `AuthorizationExecute`,
  `SMJobBless`, `cupsctl`, `NSXPCListener`, helper or installer anywhere in `Packages/LabelMac/Sources`.
  Each of those eight searches returns nothing.

So the gate guards a checkmark. [#123] makes the third conjunct satisfiable and thereby removes the last
unsatisfiable condition in front of **a path that has not been built**.

This corrects the framing carried in [#89] and in [#123]'s discussion, which said identity qualification
makes 23 criteria testable. It makes them *not structurally impossible*. The 17 installed-scheduler criteria
listed above still need an installation path to exist before any of them can be attempted.

What does exist is `scripts/m1-discard-file-sink.sh`, whose first comment line says it is
"deliberately not a product installer". It is a developer-only M1 experiment driven by `sudo -n` from an
interactive session, and it is valuable here for a different reason: it has already solved several of the
hard parts, and this ADR proposes to carry those over rather than rediscover them.

[ADR 0003](0003-m1-adapter-admission-gate.md) holds production adapter selection uncommitted pending Tahoe
admission evidence. **This ADR does not reopen that**, and nothing here selects an adapter.

## Options considered

**A. Promote the developer `sudo` script to the product path.** Rejected. `AGENTS.md` forbids collecting an
admin password and forbids `sudo` from a filter; a GUI app shelling out to `sudo -n` is neither supported nor
reviewable, and the script itself disclaims the role. It stays what it is: a developer-only baseline whose
reuse as a *conversion* baseline is explicitly different from production integration.

**B. Guided Installer package, no persistent privileged service.** One-shot, OS-mediated authorization
through a supported flow. No long-lived root process to authenticate clients to, which is the single hardest
problem without a Developer ID. Cost: a package is a coarse unit, uninstall needs its own mechanism, and
`LOCAL-SIGNING.md` is blunt that an unsigned outer `.pkg` around ad-hoc-signed payloads is **not** a
Developer-ID-signed installer and its admission flow must be tested, not assumed.

**C. Persistent privileged helper (`SMAppService` daemon plus XPC).** The most capable and the most
dangerous here. `LOCAL-SIGNING.md` forbids authorizing a root helper by bundle identifier, PID,
caller-supplied path, "signed code" or `anchor trusted`, because ad-hoc code can be re-signed by anyone, and
per-artifact hashes beside user-writable code are not provenance. Without a Team ID there is no evidenced
way today to authenticate a client to a root daemon. It also must not be adopted on API availability alone.

**D. One-shot privileged tool via Authorization Services.** Narrower than C, but the legacy
`AuthorizationExecuteWithPrivileges` route is not a supported design, and a bespoke one-shot tool still has
to answer the same "who may ask" question that defeats C.

**E. Unprivileged only — no system queue.** The app spools and delivers by itself. This abandons the
project's objective, which is the standard macOS Print dialog in every application, not a separate app.

## Decision (proposed)

**1. The app never holds privilege.** Privileged work is a separate, one-shot, OS-mediated operation. The
setup app plans and presents a transaction; it does not perform one. Document parsing and rendering stay
unprivileged, as `AGENTS.md` requires.

**2. Prefer B for the first product installation path; defer C.** A persistent helper is not adopted until
its account-free client authentication is *evidenced*, not asserted. If B proves unworkable on Tahoe, that
is a finding to record, not a reason to fall back to C by default. Never weaken privileged authentication to
compensate for the absence of a Developer ID.

**3. Installation is a transaction with a durable ownership record**, carrying over what the M1 sink proved:

- Capture preconditions, then stage under a protected root owned by `root:wheel`, then **validate after
  staging** — ownership, mode, absolute path, no symlink, content digest, and the local ad-hoc signature —
  because staging and validating are separate moments and the gap between them is a TOCTOU window.
- Write an ownership record naming every artifact the transaction created, so recovery is finite and
  manual recovery is possible from evidence rather than from guesswork.
- **Recover queue-first.** Remove the queue before the filter, so a partial failure never leaves a live queue
  pointing at an absent filter. The M1 sink already orders it this way and the product must too.
- **`lpadmin -p` is create-or-modify, not create-exclusive.** The transaction must detect a pre-existing
  queue of the same name and *refuse*, never silently adopt or modify one. Deleting or altering an existing
  queue is forbidden outright.
- Leave the default printer, unrelated queues and all global CUPS settings untouched.

**4. Unknown is never success.** Every state query is tri-state — present, confirmed absent, or *the query
failed* — and a failed query is never reinterpreted as absence. This is the M1 sink's existing discipline
(`queue_state` returns 0/1/2 and its comment forbids reading 2 as absence) and it is exactly `AGENTS.md`'s
rule that unknown capability or status is not false, zero, supported or completed.

**5. Uninstall is a first-class inverse, not a cleanup script.** Reversibility is a property of the design,
and it is the thing that makes an installation experiment safe to authorize at all.

**6. One physical-device coordination domain.** *(Superseded in part by amendment A2 below: the 2026-11-09 spike showed a lock held by the filter, or any lock released before the backend finishes, does not cover delivery, so delivery is serialized by one queue per printer instead.)* The lock is held by the delivery boundary — the
backend/coordinator that owns device lifetime — and not by the filter or the app. It is keyed to the
qualified stable identity from [#123], which is what makes "the same physical printer" nameable across two
queue names or connection aliases. Every product queue **and every maintenance action** joins that one
domain. A Swift actor is not a cross-process device lock, and a lock around conversion alone releases too
early, as `ARCHITECTURE.md` and the M1 spec both state.

**7. Explicitly forbidden, restated so a later slice cannot drift into them**: `sudo` from a filter; any
collected administrator password; a root shell service; changes to global CUPS security configuration;
writing to `/System`; disabling SIP or Gatekeeper; authorizing a helper by bundle identifier, PID,
caller-supplied path, "signed code" or `anchor trusted`; and a filter that depends on a user's home
directory or desktop interaction.

## Validation and migration

**Buildable now, inertly, with no privilege and no device.** A portable transaction state machine in
`LabelCore`, tested against the existing discard sink: tri-state query semantics and the refusal to read a
failed query as absence; refusal on a pre-existing queue name; rollback ordering under failure injected at
each step; the ownership record's round trip; and the assertion that an aborted transaction leaves no
artifact unrecorded. None of this touches CUPS, a device or a privileged operation.

**Blocked on the maintainer.** Any real installation is [#80] Part B — an interactive administrator session
with a frozen candidate, separately authorized. A green build never implies it. That gate is unchanged by
this ADR, and this ADR does not request it.

**Reconsideration triggers.** Tahoe refusing to admit a locally ad-hoc-signed filter; a package approval flow
that proves unusable without a Developer ID; a change in `SMAppService` acceptance rules that makes C
evidenceable; or the identity source of [#123] proving unstable on a second unit, which would return the
whole question to "which identity".

## What this ADR does not decide

It does not select an adapter — [ADR 0003](0003-m1-adapter-admission-gate.md) still holds. It does not decide
that a helper will ever be built. It qualifies no acceptance criterion, and it authorizes no installation,
no queue change, no privileged operation and no device access.

## Amendment 2026-11-09 — maintainer decisions and spike findings

The maintainer answered the questions below in conversation on 2026-11-09. They are recorded as D15–D24 in
[DECISIONS.md](../DECISIONS.md). The spike evidence is in
[M1-HOSTED-QUEUE-SPIKE-2026-11-09.md](../validation/M1-HOSTED-QUEUE-SPIKE-2026-11-09.md): three manual runs
on throwaway hosted `macos-26` VMs, no printer. None of this authorizes an installation, and the status
above is unchanged.

**A1. Option B is the first installation path (D16).** An unsigned `.pkg` run by Installer.app, which owns
the administrator prompt, so the app never handles credentials and no persistent privileged service exists.
Decision 2 above stands. Whether Tahoe admits it without a Developer ID is still to be proven in M1, and
Gatekeeper's first-open friction is documented, never bypassed.

**A2. Delivery is serialized by one CUPS queue per physical printer (D23, supersedes D17).** The spike's
backend kept writing about 4 s after the filter exited in 3 of 3 runs, so no lock held by the filter can
cover delivery. Instead:

- one queue per physical printer; workflows are presets or options on it, not separate queues;
- cupsd's own per-queue serialization covers device delivery, and maintenance actions enter as jobs on the
  same queue;
- the built-in `usb` backend is reused and the product ships only a filter (D17's choice of backend stands;
  its reliance on a filter-held lock does not).

`M3-AC07` and `M5-AC05` are worded for several virtual queues and need restating against this model. That is
a separate, reviewed change to their wording and is not made here.

**A3. One `flock(2)` lock guards installation, uninstall and queue changes (D18).** It is one root-owned lock
file in a protected directory, held across the whole interval by every install, uninstall and queue
modification. That answers the held-claim gap in [#162] for cooperating processes: the kernel releases it on
crash, and it can express "the queue stayed absent while payloads were removed", which no per-operation
condition can. It does not stop an uncooperative writer, which remains a recorded residual. `LabelMac`
already has an `flock`-based `PhysicalDeviceLease`; whether the install lock reuses it or a root-owned
sibling is a design question for the slice that builds it.

**A4. The device URI omits the printer serial number (D24).** The spike showed cupsd keeps the removed
queue's whole definition, `DeviceURI` included, in `printers.conf.O` after uninstall. A serial-less URI keeps
that backup free of the serial. The trade-off is that two identical printers on one Mac cannot be told apart
by URI. Whether the macOS `usb` backend matches a serial-less URI to the attached GC420d is **unverified**
and needs the test Mac. Qualified identity from [#123] is unaffected.

**A5. Clean uninstall is a requirement (D19).** In-app through the standard administrator prompt, driven by
the install receipt, removing only what the install recorded; it takes the A3 lock; refuses while a job is
held or printing; works with the app deleted; is idempotent and finishes an interrupted run. It is verified by
a before/after snapshot, not by its own exit status. `UninstallVerification` in `LabelCore` encodes that
judgement and tolerates exactly two scheduler-owned changes the spike showed any add-then-remove produces:
`NextPrinterId` advancing, and cupsd's `printers.conf.O` backup being rewritten with no serial in it.

**A6. What the hosted runner cannot show.** SIP is **disabled** on hosted runners, so `M1-AC01`
("without … an altered security policy") cannot pass there, and the runner cannot say whether SIP would
refuse a product file in a system CUPS path. Both need a Mac with SIP on. A hosted VM is a separately
declared surface in `docs/test-surfaces.json`, not a relabelled test Mac. `lpadmin -P` also warns that PPD
drivers are deprecated and "will stop working in a future version of CUPS", a long-term risk to the CUPS/PPD
approach (D09) that is recorded here and not decided.

## Amendment 2026-12-28 — proving that a queue was created

Decision 3 requires the transaction to refuse an existing queue, and the model never completes on an
`ambiguousCreateOrModify` result. `lpadmin -p` is create-or-modify and replies the same way for both, so
an installer that relied on its reply could never complete.

**B1. The queue's name is new each time.** The installer names its queue with a readable prefix and 32
random hex digits. Nobody else can already have a queue with that name, so a successful create request
created it. The rule is `FreshQueueName` in `LabelCore`. People see the queue's description, "Zebra GC420d"
for example, and the name only in tools such as `lpstat`. Preconditions still refuse a name that is
present, and completion still requires the installation token, destination and driver to read back.

**B2. An update keeps the queue.** A second installation would get another name, and macOS would treat it as
a different printer: the default-printer choice and the queue's saved presets would not follow. Replacing the
filter must therefore leave the queue in place. No update path exists yet.

**What was observed.** The first proposal was an IPP event subscription, because CUPS 2.4.7 on Linux reports
`printer-added` for a new queue and `printer-modified` for an existing one. **Apple's scheduler refused it**:
macOS 26.7.3 (25G342), CUPS 2.3.4, answered `Create-Printer-Subscriptions not supported` in a
[hosted run](https://github.com/bherila/macos-zpl-label-driver/actions/runs/52374570509) on 2026-12-28. In the
same run a default option set with `lpadmin -o name-default=value` read back, which gives the installation
token a home, and the installed PPD was byte-identical to the one supplied.
A [second run](https://github.com/bherila/macos-zpl-label-driver/actions/runs/52375312444) created, printed
through and removed a queue whose name ended in 32 random digits. Its listener was a local program, not a printer.

**What this does not change.** An administrator who reads the new name and changes the queue is still possible;
the token, destination and driver checks are what catch that. The A3 lock still covers cooperating processes
only, and removal is still not atomic against anyone else. Nothing is installed, and the status above is unchanged.

**B3. The sink (added 2026-12-28).** `MacQueueInstallationSink` in `LabelInstaller` performs a transaction, and
**can only create a queue that discards its jobs**: a USB destination is refused until D24's serial-less
address has been tried on the test Mac. No app, tool or package uses it, so nothing can be installed with it.

- *Queue.* `LabelScheduler` reads over the scheduler's local socket with IPP, so "no such queue" is the
  scheduler's own answer and any other failure is unknown. It writes with `lpadmin`, which sends the destination,
  driver and token in one request. A new queue is stopped and rejects jobs. To remove one it first stops new jobs,
  then compares token, destination, driver and filter again. If the queue has jobs or differs, it is kept and
  accepts jobs as before. The deletion is still a separate request, so an administrator could change the queue
  in between.
- *Files.* Each step works from an open folder and follows no symbolic link anywhere in a path. A removal compares
  the open file with the one at its name just before unlinking. Those are two system calls, so this relies on only
  root being able to write to the folder. A file with any extended access entry is refused.
- *An unsigned filter* is found only after it is written, and the automatic cleanup will not delete a
  file that fails its checks. That leaves the folder for a manual check, so a package must verify the signature first.

**B4. The package (added 2026-12-28).** `scripts/make-test-queue-pkg.sh` builds an unsigned Installer package for one queue
that discards its jobs. It is the first thing that can install anything, on this decision's option B. It is a test of
the installation path and not the product, and B3's refusal of a printer destination applies to it.

- *Who writes what.* Installer itself writes only the private folder of the A3 lock, with the installer tool in it. The
  package's script then has the tool run the transaction, which writes the filter, printer description, receipt and queue.
  The tool verifies the filter's signature before it writes anything. If that fails, it takes the package's own files
  and package receipt away again.
- *Uninstalling* is the same tool, which stays in that folder and needs neither the app nor the package (D19). The
  queue's name is random, so it has to come from the receipt. The tool therefore accepts only a receipt that otherwise equals what
  this installer writes: its paths, owners, permissions, discard destination and name pattern are fixed in the tool.
- *An existing installation* stops the package before Installer replaces anything. There is no update path yet (B2).
- *Not shown.* A hosted Mac has SIP off and installs from the command line, so neither Gatekeeper's handling of an unsigned
  package nor SIP is covered. Both need the test Mac.

[#162]: https://github.com/bherila/macos-zpl-label-driver/issues/162

[#80]: https://github.com/bherila/macos-zpl-label-driver/issues/80
[#89]: https://github.com/bherila/macos-zpl-label-driver/issues/89
[#123]: https://github.com/bherila/macos-zpl-label-driver/pull/123
[#129]: https://github.com/bherila/macos-zpl-label-driver/issues/129
