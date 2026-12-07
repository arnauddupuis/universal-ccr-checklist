# Milestone M4, first wave: reports, reviews and what was done with each finding

Kept by the main session on 2026-12-06. Three branches, each written by one `implementer` in its own worktree:

- **A, the data layer and schema version 2** (the diver's settings, a unit archived, one installed cell per position, the memory of the cell notifications, the methods the screens will call).
- **B, the rules that M4 calls** (`ageLimitDates`, rule R13 of [rules.md](../../rules.md), the test of the warning dates).
- **C, the notification plumbing** (`lib/platform/notifications`: our interface, the adapter on `flutter_local_notifications`, the fake).

The brief is `tools/workflows/m4-wave-1.js` (constants `A`, `B`, `C`), with [the map](map.md) and decision D40. A crash of VS Code stopped the wave after 31 minutes; it was continued in the same worktrees with `tools/workflows/m4-wave-1-resume.js`.

The labels below are those of each review.

## The wave and its first reviews

| File | What it is |
|---|---|
| [map.md](map.md) | The map of the milestone by a planning agent, before the tasks were cut |
| [report-a-data-layer.md](report-a-data-layer.md) | The implementer's report of A (commit `ae4e118`) |
| [report-b-rules.md](report-b-rules.md) | The implementer's report of B (commit `5f6fede`) |
| [report-c-notifications.md](report-c-notifications.md) | The implementer's report of C (commit `edcd05b`) |
| [review-a-migration-and-methods.md](review-a-migration-and-methods.md) | Reviewer: the migration from version 1, the triggers, the kept files, each new method attacked |
| [review-a-what-comes-next.md](review-a-what-comes-next.md) | Reviewer: what waves 2 to 4 and M5 to M11 need from version 2 before it closes |
| [review-b-rules.md](review-b-rules.md) | Reviewer: `ageLimitDates` against its decision table, faults, a walk of about 12 million days |
| [check-b-warning-dates.md](check-b-warning-dates.md) | `domain-checker`: every warning date against REQUIREMENTS.md and the cell types sheet (490 comparisons, no difference) |
| [review-c-notifications.md](review-c-notifications.md) | Reviewer: the interface, the adapter, the fake, the manifest, the packages |

The workflow is `tools/workflows/m4-wave-1-review.js`.

## Sent to the correction round

What the main session decided on the findings is **decision D41** of [decisions.md](../../decisions.md), letter by letter. The correction briefs are in `tools/workflows/m4-wave-1-corrections.js`.

- **A:** the migration no longer stops on a file of version 1 that already held a row pointing to nothing; a cell cannot be swapped under a checklist in progress; an edit of a level is compared with the shipped level and set aside when the sheet no longer matches it; two cells of one position never overlap in time; the notification numbers 1 to 1,999,999,999; a unit whose only checklist is in progress; typed refusals in place of raw constraint errors; the version written inside the transaction; the change signal carries the unit of a run; `database.md` and `seeding.md` brought up to date.
- **B:** a limit with an open edge is dated when every answer gives the same day (D37); the rule tests no longer name CHK-19; a solid state sensor without a manufacture date says "not decided" (Q2); the schedule says which parts are decided, so that the scheduler cannot read more than the sheet decides.
- **C:** the fake and the fixture show nothing without the permission; the touch of a notification is tested with what the plugin really sends; `show` says whether it could show; the time zone is read at each scheduling; a channel takes its importance explicitly; the two ranges of numbers; an adapter test at a minute that is not zero; the three packages stay behind the adapter; the corrected steps of the device probe.

| File | What it is |
|---|---|
| [correction-report-a-data-layer.md](correction-report-a-data-layer.md) | The implementer's report (commit `5bed87e`); the kept file of version 2 written for the last time |
| [correction-report-b-rules.md](correction-report-b-rules.md) | The implementer's report (commit `159ab16`) |
| [correction-report-c-notifications.md](correction-report-c-notifications.md) | The implementer's report (commit `9657cf3`); **it holds the steps of the two-phase device probe of the restart** |
| [correction-review-a-migration-and-schema.md](correction-review-a-migration-and-schema.md) | Reviewer, with the first probes run again: verdict "merge" |
| [correction-review-a-edits-and-overlap.md](correction-review-a-edits-and-overlap.md) | Reviewer, with the first probes run again: verdict "do not merge yet" (M1: five assertions) |
| [correction-review-b-rules.md](correction-review-b-rules.md) | Reviewer: verdict "merge" |
| [correction-review-c-notifications.md](correction-review-c-notifications.md) | Reviewer: verdict "merge" |

The workflow is `tools/workflows/m4-wave-1-correction-review.js`.

## The last small round on A

**Decision D42** is what the main session decided on the second reviews. One implementer went back into the worktree of A (`tools/workflows/m4-wave-1-last-round-a.js`):

- **EDITS M1:** the five assertions that fixed "the new cell on the day of a change" outside the R8 test now assert on the day before and the day after.
- **SCHEMA S2:** deleting a unit that has a checklist in progress is refused because a checklist is in progress, whatever its other checklists.
- **EDITS S3:** a cell without an installation date and the overlap rule: said in `database.md` and held by a test named "present behaviour, not decided (R2)".
- **EDITS S4, S2 and SCHEMA S1:** the tests that the reviewers' faults passed (four writes of a run and their unit; three faults of the edit of a level; a new orphan in a table that already held one).
- **SCHEMA remark 1:** the two texts that cited drift wrongly.

| File | What it is |
|---|---|
| [last-round-report-a-data-layer.md](last-round-report-a-data-layer.md) | The implementer's report |

All seven points done, one commit each, ending on `313698a`; `tools/check.sh` exit 0; schema version 2, its fingerprint and both kept files untouched. The implementer reports that each new test fails with the fault of the reviewer that it answers (its logs were in its scratch folder). **No reviewer read this round.** The main session read the diff under `lib/` (one line of behaviour, in `deleteUnit`; the rest is comments), the five assertions, and the two citations of drift 2.35.4 against the package in the pub cache, and merged. The first reviewer of wave 2 runs the faults of this round again on `main`: R8 (`cellsInstalledAt` gives the old cell on the day of a change: only the R8 test may fail), F7, O9, S2, S3, S4, S6, F10, F12, F5 and F6, as the two correction reviews of A describe them.

## On `main`

Merged one at a time, `tools/check.sh` exit 0 after each: C (`b4d5e61`), B (`7d2556c`), A (`0c00873`). After the three: 2547 tests, coverage 97.66%, `python3 -I tools/gate.py M4`: "32 requirements, 13 not proven". The kept files are unchanged (version 1: sha256 `881537e3…`; version 2: `1b2b41c6…`).

Then, by the main session: `tools/check.sh` pins the lines of the manifest of the release that C added (one permission, `RECEIVE_BOOT_COMPLETED`, and no other; the two receivers of the plugin and no other, neither exported; no service, no provider; one exported component, the activity of the launcher). Ten faults tried against the manifest, each stopped by the script, which passes on the manifest as it is (review-c-notifications.md asked for it).

## The device probe of the restart

One `device-tester` on `main` at `38af50e`, on an Android 16 Genymotion Cloud instance (API 36), stopped at the end (`tools/workflows/m4-wave-1-device-probe.js`). Its report is [device-probe-of-the-restart.md](device-probe-of-the-restart.md). It is a probe, not the device test of the gate. What the device showed:

- **After `adb reboot`, before any launch of the application, the alarm of the scheduled notification was there** (`RTC_WAKEUP`, the receiver of the plugin, the time the probe printed), set again by the boot receiver of the plugin; the package was not in the stopped state.
- **A force-stop removes the alarm** (the system cancels it); the storage of the plugin keeps the entry, and the next launch of the application set the alarm again, before any reboot. `flutter test` force-stops the application at its end.
- The alarm is scheduled and kept without the notification permission (`permitted false`).
- `dumpsys alarm` on Android 16 does not print the request code; the alarm is found by its package, its type, its receiver and its time, which is printed both as milliseconds and as a date.
- After `adb reboot` the cloud instance stays online but its adb connection is lost: `gmsaas instances adbconnect <uuid>` gives a new serial.
- Not settled: a reboot with the package still in the stopped state; whether and when the inexact alarm fires (its window is one hour); the phone was in GMT, so no conversion of a zone was seen.
- **For the device test of the gate (wave 4):** a detached checkout has no generated drift code and no `assets/checklists/`: generate them (the steps of `tools/check.sh`) before a build of the whole application.

## Kept for the next waves of M4

**The second wave was cut on 2026-12-06 into three tasks** (decision D43 (a); `tools/workflows/m4-wave-2.js`), each mapped first by a read-only planning agent (`tools/workflows/m4-wave-2-map.js`): D, the settings of the shell ([wave-2-map-d-shell-settings.md](wave-2-map-d-shell-settings.md)); E, the repositories that the screens read and write ([wave-2-map-e-units-and-cells-repository.md](wave-2-map-e-units-and-cells-repository.md)); F, the logic of the scheduler of the cell reminders ([wave-2-map-f-reminder-scheduler.md](wave-2-map-f-reminder-scheduler.md)), moved forward from wave 4. Decision D43 answers the open points of the three maps. The lists below were written before that cut: what they give to "wave 4, the scheduler" about its logic now belongs to task F, and wave 4 keeps the wiring, the device test and the release package.

**Wave 2 (the settings, the repository of units and cells):**

- A repository of units and cells for the screens: the type key and the name of each cell, where `runCellOf` lives, the names of the options of a retired model (review-a-what-comes-next.md, S2).
- The screens reach the edit of a level only through `LevelEditor` (D42 (d)); the test helper `shippedAsStored` is not used where the stored row is not the shipped one (correction-review-a-edits-and-overlap.md, S1).
- The settings of later milestones (the end of a timer, the delay of P27, the brightness of P14) live in `shared_preferences` (D41 (e)).
- The kept file of version 2 holds `imperial` only, never `metric`: a test of the setting covers both.
- The first reviewer of the wave runs the faults of the last small round on A again (above): no reviewer read that round.
- Three folders `/tmp/ccr_db_test_*` were left by test runs (correction-review-a-migration-and-schema.md, remark 6): find the test that leaves them and make it clean up.
- The import test of the three notification packages also sees an `export` (correction-review-c-notifications.md, S1; one line, when a wave touches `test/platform`).

**Wave 3 (the screens):**

- The home screen calls `judgeCellAge(runCellOf(cell), typeKey, file, today, hardwareOptions: unit.hardwareOptions)`; how it shows "not judged" and "not decided" is the main session's (D40 (k), D41 (o)).
- No screen offers a change of cell on an archived unit (D42 (e)).
- **Not decided yet, before the editor of the levels:** a level whose cell type the sheet left undecided still takes an edit, and the edit applies (`database.md`, decision 55); the reviewer sets this against D40 (i), which says that a level the sheet has not decided cannot be edited (correction-review-a-edits-and-overlap.md, remarks). The main session decides it, with the code and D40 (i) read side by side, when it writes the brief of the editor screen.
- The gate review asks for screen and scheduler tests, by name, for PLAT-11, CHK-01a to CHK-01c, CHK-19, CHK-44, CHK-46, CELL-24 and CELL-25, whatever `gate.py` prints (D41 (m)).
- CELL-05a is named today with an invented model: the O2ptima sheet does not exist yet.

**Wave 4 (the scheduler, the device test):**

- D41 (g) to (l): what the scheduler cancels and schedules at each start, a second notification when a corrected date moves the day, the default importance, the zone read at each scheduling, "shown" recorded only when the permission allowed it.
- One test for each open part of a schedule through the scheduler's own reading of `ageLimitDates`; `nearingFrom` given is never without a day; an unreadable GR5 schedules nothing; "shown at once" compares today with `limitDate` (D42 (f); correction-review-b-rules.md, S1, R1, R5).
- `ShowOutcome.shown` means "the switch of the application allowed it when asked": a channel turned off by the diver still gives `shown` (correction-review-c-notifications.md, R2). The fake has no zone (R3).
- The device probe: the steps of correction-report-c-notifications.md with the three corrections of correction-review-c-notifications.md, S2 and S3 (the installed package is the test build and shows a blank screen; whether `dumpsys alarm` prints the request code, and the time as a date or as milliseconds).
- The release package and its permissions are read on a built package.

## The second wave: what was done with each finding

**Merged on `main` on 2026-12-07:** D (`f97e749`), E (`dfa25b9`), F (`c86ce6d`). Three `implementer` agents wrote the wave (`tools/workflows/m4-wave-2.js`); five agents read it (`wave-2-review-*.md`, `wave-2-check-f-reminder-days.md`); decision D45 triaged every finding; four implementers corrected (`m4-wave-2-corrections.js`, reports `wave-2-correction-report-*.md`; E in two rounds); four reviewers ran the first probes again (`m4-wave-2-correction-review.js`, `wave-2-correction-review-*.md`); decision D48; a last small round on E and F (`m4-wave-2-last-round.js`, `wave-2-last-round-report-*.md`) read by one reviewer (`wave-2-last-round-review.md`); decision D49. Every agent ran on Opus 5.5 and none called the advisor (counted in the records of each run).

- **The faults of the last small round of wave 1,** which no reviewer had read, were run again by the first reviewer of E: each fails a test.
- **D, the settings of the shell:** the weakened assertion restored; what a write that never answers does, and what wave 4 gets, written in `docs/step-7/shell-settings.md`.
- **E, the repositories:** the editor of the levels is an interface that holds no layer; one refusal type for the screens (`DiverRefusal`, 18 values) and one typed exception for a row that is gone; `deleteCell`; the dates of the age limits on the home screen; D44 (l) applied (a level whose cell type the sheet left undecided is not edited, and an edit there is set aside); every repository keeps the layer private. **The API that wave 3 uses is at the end of `wave-2-correction-report-e1-units-and-cells.md`, of `wave-2-correction-report-e2-level-editor.md` and of `wave-2-last-round-report-e-repositories.md`.**
- **F, the scheduler:** a reminder whose moment has passed is shown at once, never left to the phone (D40 (l)); an error of the phone forgets the row after a cancel; a unit or a cell is deleted THROUGH the scheduler (`deleteUnit(unitId, delete)`, `deleteCell(cellId, delete)`). **The API that wave 4 wires is at the end of `wave-2-correction-report-f-reminder-scheduler.md`.**

**Kept, by wave** (each with its decision):

- **Task G of wave 3, first step, before any screen (D49 (a), D48 (e)):** the wall test made whole with the analyzer package, with every probe of the three reviews among its fixtures.
- **Wave 3:** the screens delete a unit or a cell through one seam of the frame, where wave 4 puts the scheduler (D45 (o)); the brief of the editor screen names the refusals as they are now, not those of map H (D48 (i)); `level_editor.dart` and `format_model.dart` both export a `WarningLevel` and a `LimitSide`: a screen file that imports both uses `show` or a prefix; the home screen test names CHK-19 and CELL-24 beside their sentences, and the review of the gate asks for the screen test AND the scheduler test (D45 (q)); a screen reads again on the change signal and keeps no number of a cell or a unit across a deletion (D48 (d)); a screen never waits on a choice of the shell settings to draw it (D45 (b)); rules.md 2.9 is rewritten with the home screen (D45 (l)).
- **Wave 4:** one scheduler for the process, run from a widget below `MaterialApp` that follows the language shown, once the shell settings are loaded (D45 (c), (s)); the deletions go through it; a wiring test with the real cell types as they apply now, and with the real `deleteCell`; the device test looks at whether the notifications in the shade settle the two sequences of D45 (p); a test of the order "cancel, then forget" (D49 (b)).
- **Accepted for M4, each held by a test or written in `docs/step-7/cell-reminders.md`:** the two sequences with the permission withdrawn and granted again (D45 (p)); the reminder of a moved day that is not sent after a failure of the phone (D48 (g)).
- **The next schema version:** numbers of cells and of units that are never given twice (D48 (d)); a light read of the runs of a unit comes with the history (D45 (l)).

## Kept for later milestones

- **M5 (paper import, checklists dated in the past):** the cells created on demand for a past checklist (D41 (a)); which cell holds the values on the day of a change (question R8, open); a cell without an installation date (question R2, D42 (b)); a unit brought back from four cells to three cannot get a past checklist with four cells without a schema version 3 (correction-report-a-data-layer.md).
- **The validation of the cell types sheet by Arnaud:** the reading of D35 ("the month before" counted from a shortened limit) sits in a test under CHK-46 (correction-review-b-rules.md, R3).
- **M10 and M11 (export, import, backup):** what an export carries of the notification memory and of the edits set aside is listed in `database.md`, "what M5 to M11 need".

## Questions for Arnaud

None was sent. **R8** (a checklist dated on the day a cell was changed) was added to [questions-for-arnaud.md](../../questions-for-arnaud.md); it blocks nothing before M5.
