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

## The third wave: what was done with each finding

**Task G merged on `main` on 2026-12-07** (`fffa242`). Three read-only planning agents mapped the wave (`tools/workflows/m4-wave-3-map.js`: `wave-3-map-g-frame-and-home.md`, `wave-3-map-h-settings-and-level-editor.md`, `wave-3-map-i-units-and-cells.md`); decision D44 answered their open points and cut the wave (D44 (a)): first G, the frame of the screens with the home screen, which proves the frame; then, once G was merged, H (the settings and the editor of the levels) and I (the units and the cells) at the same time. **G:** two `implementer` agents one after the other in one worktree, the wall test, then the frame and the home screen (`m4-wave-3-g.js`; `wave-3-report-g-wall.md`, `wave-3-report-g-frame-and-home.md`); three reviewers and one `domain-checker` (`m4-wave-3-g-review.js`; `wave-3-review-g-*.md`); decision D51; two implementers one after the other (`m4-wave-3-g-corrections.js`; `wave-3-correction-report-g-*.md`); two reviewers that ran the first probes again (`m4-wave-3-g-correction-review.js`; `wave-3-correction-review-g-*.md`); decision D53; a last small round by one implementer (`m4-wave-3-g-last-round.js`; `wave-3-last-round-report-g.md`), read by two reviewers, "merge" twice (`wave-3-last-round-review-g-*.md`; no script under `tools/workflows` names them); decision D55. **H and I,** cut from `main` after the merge of G (D55), each in its own worktree: one implementer for H, two one after the other for I (`m4-wave-3-hi.js`; `wave-3-report-h.md`, `wave-3-report-i1.md`, `wave-3-report-i2.md`); four reviewers and one `domain-checker` (`m4-wave-3-hi-review.js`; `wave-3-review-h.md`, `-i-units.md`, `-i-cells.md`, `-hi-domain.md`, `-hi-a11y.md`); decision D56; a correction round, two implementers at the same time, with the branch of I merged into that of H first (D56 (f); `m4-wave-3-hi-corrections.js`, cut by a clear of the context and finished by `m4-wave-3-hi-corrections-2.js`; `wave-3-correction-report-h.md`, `-i.md`); three reviewers on the two branches merged together, commit `f92c035` (`m4-wave-3-hi-correction-review.js`; `wave-3-correction-review-h.md`, `-i.md`, `-hi-a11y.md`): the first whole check of the two together at exit 0, coverage 97.73%, `tools/gate.py M4` "32 requirements, 2 not proven", PLAT-30 and PLAT-31 (wave-3-correction-review-h.md); decision D58; a last small round, two implementers at the same time (`m4-wave-3-hi-last-round.js`; `wave-3-last-round-report-h.md`, H at `4aa4a01`, and `-i.md`, I at `6b79991`, each `tools/check.sh` exit 0).

The last round of H and I was read by one reviewer on the two branches merged together (`0a8ad33`): `wave-3-last-round-review-hi.md`, "merge"; every point of D58 closed, the whole check at exit 0 (4000 tests, coverage 97.73%), `tools/gate.py M4`: "32 requirements, 2 not proven" (PLAT-30 and PLAT-31, D44 (ae)); it checked in the engine sources of this machine that Android announces a live region only when its label changes, so the error of a date field is read in the label of its field. Three points are kept for the gate of M4 and for wave 4 (the reading order of two states of the age limits has no test; the shared date field can be built with no name; no test holds the shared look of a field message). Merged on 2026-12-07: I as `1cbc175`, H as `344a6c8`; the tree of `main` after the two merges is the tree that the reviewer checked. No agent of the wave called the advisor (counted in the records of each run).

**What it gave:**

- **The wall** (`test/data/repositories/wall.dart`, run by `screens_reach_the_repositories_test.dart`): it reads the sources with the analyzer package, a direct dev dependency at 14.7.0 (wave-3-report-g-wall.md, 1). Every file of `lib/` is read as a screen, except the layer, the repositories and the seeding under `lib/data`, `lib/startup`, `lib/reminders` and `lib/main.dart` (D51 (a), D53 (b)); a member access that the analyzer cannot resolve is refused (D51 (b)); a screen deletes only through the seam of the frame, and only `lib/app.dart` builds the frame's deletions (D51 (d), D53 (c)); wave 4 wires the scheduler with no exception (D53 (d)); `database.md` says what the test holds (D51 (e)).
- **The frame** (wave-3-report-g-frame-and-home.md, "What I built"): the routes (`lib/navigation`, one route file per task); the clock of the day (`lib/core/dates/app_day.dart`); the base of a view model, `ReadingViewModel`, and the base of a view model of one row, `RowReadingViewModel`, where saying that the row is gone is required (D53 (h)); `runWrite` and the texts of the refusals (`lib/ui/common`); the seam of the deletions, `DiverDeletions` (`lib/ui/common/diver_deletions.dart`), whose call returns normally once the deletion is kept (D51 (k)); one shared bar, `ScreenBar` (`lib/ui/common/screen_bar.dart`), whose title wraps (D53 (g)); the shared widget of the warnings of a cell (`lib/widgets/cell_age`); an unknown route shows the home screen and logs one warning (D53 (i)); the screen cases (`test/ui/screen_cases/`), run in four themes and at 200% in five languages, and a screen of a route file in no case fails a test (D51 (g)).
- **The home screen** (`lib/ui/home`): the units, the default one first, with the age warnings of their cells, the draft notice and the notice on translations; a screen reader reads a card in the order drawn, compared in the five languages (D51 (f), D53 (j)); the bar says "CCR Checklist" (D53 (g)). rules.md 2.9 rewritten (wave-3-report-g-frame-and-home.md, 12).
- **H:** the settings, `/settings` (`lib/ui/settings`), in the order of D44 (q), with one row "Archived units (n)" that opens the list of task I (D56 (f)); the editor of the levels, `/settings/levels` (`lib/ui/levels`), with the dialog of one level (wave-3-report-h.md, "What I built").
- **I:** create a unit `/units/new`, a unit `/unit`, correct it `/unit/edit`, the archived units `/units/archived` (`lib/ui/units`); a cell `/cell`, one form for a new and a corrected cell `/cell/new` and `/cell/edit`, change `/cell/change`, remove `/cell/remove` (`lib/ui/cells`) (wave-3-report-i1.md, wave-3-report-i2.md, "What I built").
- **The two date fields:** the shared `CalendarDateField` (`lib/widgets/date_field/date_field.dart`, a file of G changed by I) and the new `ManufactureDateField` (`lib/widgets/manufacture_date_field/`), which takes `YYYY-MM` or `YYYY-MM-DD` (wave-3-report-i2.md). Both say which part of a date is wrong, in a neutral style, never red, on as many lines as needed (D56 (b), (c); wave-3-correction-report-i.md, 2 and 3).
- **The texts, all drafts** ("Draft, not validated by Arnaud"; the four translations are the implementers' drafts): G, 67 new English keys (counted by wave-3-review-g-domain.md, 1), then `homeTitle` (wave-3-last-round-report-g.md); H, 77 keys (wave-3-report-h.md), 20 new or changed in its correction round, `levelsSaving` in its last; I, 53 and 68 keys (wave-3-report-i1.md, -i2.md; wave-3-review-hi-domain.md counts 120 in all), 10 new and one changed in its correction round.
- **What a later screen reuses:** the frame as [wave-3-for-h-and-i.md](wave-3-for-h-and-i.md) gives it (its part 4 is the last word; the code wins over all of it). Changed since it was written: the one helper of the decimal mark, `lib/ui/common/decimal_mark.dart` (D56 (j); the millivolt entries of M5 must use it, wave-3-correction-review-h.md, 9); the one line of a field message, `FieldMessageLine` in `lib/widgets/date_field/field_message_line.dart`, under the messages of the forms and of the date fields (wave-3-last-round-report-i.md, 3); a date field read by its name, with an optional `semanticsLabel` and a label and hint that wrap (wave-3-correction-report-i.md, decision 7), and its error read in its label after its name, as a live region (wave-3-last-round-report-i.md, decision 1); while a write runs, its button says "Saving…" or "Deleting…", the other buttons that write or open another screen are disabled, and the way back waits (wave-3-correction-report-i.md, 4; wave-3-last-round-report-i.md, 2; for the dialog of a level, wave-3-correction-report-h.md, 3, and wave-3-last-round-report-h.md, 2). The parts of the forms are in `lib/ui/units/units_parts.dart` and `lib/ui/cells/cell_parts.dart`.

**What was done with every finding.** Every "must" and every "should"; a remark is listed only where a decision names it (the others stay in their review). "Round 1" is the correction round, "last round" the last small round.

Task G:

| Review | Finding | What was done |
|---|---|---|
| wall, M1 | dynamic calls in the screen folders not all refused | round 1 (D51 (b)) |
| wall, M2 | only three folders read as screens | round 1 (D51 (a)); the rest of `lib/data` in the last round (D53 (b)) |
| wall, M3 | database.md claims more than the test holds | round 1 (D51 (e)) |
| wall, S1, S2 | 20 of 21 faults pass the fixtures; nothing holds the seam of the deletions | round 1 (D51 (c), (d)) |
| a11y, must 1 | the card of a unit read out of order | round 1 (D51 (f)) |
| a11y, must 2, 3 | the contrast test does not see the whole screen; a screen can be in no case | round 1 (D51 (g)) |
| a11y, shoulds | the 200% case; tests of the draft notice, the band, the full-width button, the model rows; CHK-44 in four themes | round 1 (D51 (g), (j)) |
| a11y, remark | the edge of a card at 1.62:1 | device pass (D51 "Kept") |
| frame, S1 | a kept deletion said "could not be saved" | round 1, the comment of the seam (D51 (k)); wave 4 logs the error |
| frame, S2, S3, S4 | a number kept across a deletion; the fake of a gone level; three tests | round 1 (D51 (h)); the base of one row in the last round (D53 (h)) |
| frame, S5 | a touch on a notification drops a form with typed input | wave 4 (D51 "Kept"; D59 (e)) |
| frame, R1, R2, R4, R5 | signals not merged; no `onError`; wrong route arguments; the fakes | round 1 (D51 (h)) |
| frame, R6 | a change of time zone in the foreground | accepted (D51) |
| domain, S1 | "from its installation on {date}" read as the installation date | round 1, the date first (D51 (i)) |
| domain, S2, R1, R2, R6 | PLAT-35 style; CHK-01c name; "nothing the day before"; "(edited)" beside the number | round 1 (D51 (i), (j)) |
| domain, R5 | warnings before a future installation date | task I (D51 "Kept"): the date field takes no day after today |
| domain, R7 | Q4 beside the sentence of a sensor with no manufacture date | content-drafter (D51 "Kept") |
| correction wall, M1 | the test recurses for ever on `T extends Comparable<T>` | last round (D53 (a)) |
| correction wall, S1 to S5 | `lib/data` free; the gaps of database.md; how wave 4 wires; three fixtures; `call` | last round (D53 (b) to (e)) |
| correction frame, must 1 | old data for ever after an error on the change signal | last round (D53 (f)) |
| correction frame, must 2 | the title of the bar cut at 200% | last round, the shared bar (D53 (g)) |
| correction frame, shoulds 1 to 4 | card label against drawing; opt-in "gone"; a closed stream; an unknown route not logged | last round (D53 (j), (h), (f), (i)) |
| correction frame, should 5 | the order of the positions in a second language | task I (D53 "Kept") |
| last round wall, S1 to S3 | the permission path; one scheduler; three fixtures | wave 4 (D55 (a), (b), (d)) |
| last round wall, remark | the fallback `deletions ??` | wave 4 (D55 (c); D59 (b)) |
| last round frame, S1, S2 | the roles of the bar title untested; map H says `AppBar` | task H added both tests (D55; wave-3-report-h.md, "Tests") |
| last round frame, S3, S4 | nothing limits the bar; a row view model on the list base | rules for H and I (D55); the bar at 200% to the device pass |
| last round frame, S5 | the fixture `row-gone-required` checks only that some problem is found | not named by D55 |
| last round frame, remark | the database closed under the screens | M11 (D55) |

Tasks H and I:

| Review | Finding | What was done |
|---|---|---|
| a11y, H1, I1, I3 | the settings, the date fields and the heads of a unit and a cell read out of order | round 1 (D56 (a)) |
| a11y, H2 | the two buttons of the dialog stacked with 0 dp | round 1 (D56 (d)) |
| a11y, I2 | the errors of the date fields cut at 200% | round 1 (D56 (b)) |
| a11y, shoulds "before the gate" | red date errors; labels without their context; errors not tied to their field; untested properties; the done key | round 1 (D56 (c), (g), (e)) |
| a11y, should "at the merge" | the list of the archived units has no way in | round 1 (D56 (f)) |
| a11y, should "wave 4" | show that a save runs | round 1 (D56 (e)) |
| a11y, "for the device pass" | the bar, the keyboard of dates, TalkBack on the forms | device pass (D56 "Kept") |
| H, S1 | a number saved after Cancel or back; the done key saves twice | round 1 (D56 (e)) |
| H, S2; I units, 1 | the archived units listed twice, the list of I never shown | round 1 (D56 (f)) |
| H, S3 | the test of CELL-07b does not say which part it proves | round 1 (D56 (i)) |
| H, S4 | the old name shown after a slow save | round 1 (D56 (j)) |
| H, R7 | the sentence on the reminders is true only with wave 4 | wave 4 (D56 "Kept") |
| I units, 2, 3 | no refusal on a real database; two branches untested | round 1 (D56 (i)) |
| I cells, S1 | the date errors cut at 200% | round 1 (D56 (b)) |
| I cells, S2 | a wrong message for a manufacture date | round 1 (D56 (c)) |
| I cells, S3, S4 | a date moved earlier; a removed cell told by "installed" | round 1 (D56 (i)) |
| I cells, R2 | a month alone is never "after" a day of its month | not changed: D44 (aa) as built (D56) |
| I cells, R5 | two texts joined in the code | round 1 (D56 (h)) |
| domain, S1, R2, R3, R4 | "from the next checklist"; "at or above" in de, pl, es; plurals; "its side" | round 1 (D56 (h)) |
| domain, S2 | the sentence on the reminders | wave 4 (D56 "Kept") |
| domain, S3 | the screen of a cell on the shipped files; Q2 and Q4 | round 1 (D56 (i)) |
| domain, R1, R5 | "cell-types.Q2" shown; the Polish of "solid state sensor" | content-drafter (D56 "Kept") |
| domain, R7 | `settingsMeasurementNote` and W9 (a) | when Arnaud answers W9 (D56 "Kept") |
| correction a11y, must 1, 2 | with one unit, a row read before "Your units"; the age limits read before their heading | last round (D58 (a)) |
| correction a11y, shoulds 2 to 4 | the date error read twice, not announced, in another look; three tests | last round (D58 (c)) |
| correction a11y, shoulds 1, 5 | headings read twice; what TalkBack hears during a save | device pass (D58 (d)) |
| correction H, S1 | a save that never ends holds the dialog | "Saving…" on Save in the last round (D58 (c)); the time limit to wave 4 (D58 (d)) |
| correction H, S2 | a touch on a notification during a save loses its failure | wave 4 (D58 (d); D59 (e)) |
| correction H, S3, R1 | three tests missing (one archived unit, the number kept, the done key) | last round (D58 (c)) |
| correction H, R2, R3 | "Back to the shipped value" twice; the general "at or above" in de, es, pl | not changed: the reset is idempotent; content-drafter (D58 (e)) |
| correction I, S1 | a deletion that ends closes the wrong screen | last round (D58 (b)) |
| correction I, S2 | a save that never ends locks the form | wave 4 (D58 (d)) |
| correction I, S3 | the edited manufacture limit; a month alone in French | last round (D58 (c)) |
| correction I, R1 | "(edited)" joined in the shared widget | not changed: as D51 (i) built it (D58 (e)) |

**Kept for wave 4** (D59 cuts it: task J, the wiring; then task K; then the device test and the release package; wave-4-map.md):

- The permission reaches a screen through an interface of the frame, implemented by the start-up; `cell-reminders.md` corrected then (D55 (a); D59 (f)).
- The deletions use the one scheduler of the application (D55 (b)); `deletions` and `reminders` stay optional parameters, and a test of `startApplication` holds the production path (D55 (c); D59 (b)).
- Three fixtures of the wall test (D55 (d)).
- The sentence of the settings on the reminders is made true, or changed, before any build (D56 "Kept").
- A time limit on a write, after which the screen says that the outcome is not known and lets the diver leave (D58 (d); task K, D59 (a)).
- A touch on a notification puts the unit on top and keeps a form or a dialog under it (D51 "Kept"; D58 (d); D59 (e)).
- **The device pass:** the edge of a card against 3:1 (D51 "Kept"); one long label of a card with TalkBack (D53 "Kept"); the bar at 200% with the real font, and "CCR Checklist" on one line at 100% (D55); the bar on the longest French titles, the keyboard of dates, TalkBack on the forms (D56 "Kept"); a heading read twice, and what TalkBack hears when a save starts and ends (D58 (d)); the seven points of wave-3-correction-review-hi-a11y.md, "Not reviewed" (TalkBack on the settings, on a refused date, on a slow save, on the dialog of a level; the largest font size of Android with the real font; the `datetime` keyboard and "-"; the colour-blind check of R2.5); whether TalkBack announces the date error once when the diver leaves the field (wave-3-last-round-report-i.md, "What I did not do").

**Kept for later milestones:**

- **M5:** the millivolt entries use the shared helper of the decimal mark (wave-3-correction-review-h.md, 9; D56 (j)); the models stay on the home screen, opening nothing, until M5 gives them a use (D44 (b)); which cells a past checklist uses waits on R2 and R8 (wave-3-review-i-cells.md, 4).
- **M6 and M7:** no document of this wave keeps anything for them.
- **M11:** closing the database while screens are shown sends them to "could not be read"; that milestone reopens the data or rebuilds the screens (D55).
- **A later milestone, not named:** the "About" shows the whole name, "Universal CCR Checklist" (D53 (g)).
- **The content-drafter and the sheet of the application's texts:** every new text of the wave goes on `docs/content/app-texts.md` (D44 (a)); Q4 beside the sentence of a sensor with no manufacture date (D51 "Kept"); "cell-types.Q2" shown on screen and the Polish of "solid state sensor" (D56 "Kept"); the general "at or above" in de, es and pl (D58 (e)); the description of `dataFailureText` (wave-3-report-g-frame-and-home.md, "Changes needed in files that are not mine").
- **The gate of M4:** PLAT-30 and PLAT-31 (D44 (ae)); CHK-01b is proven by H and I together (wave-3-review-i-units.md, remarks); CELL-06 beyond its first sentence (wave-3-review-i-cells.md, R4); row CELL-23 of requirements-coverage.md says "the manufacture date" where REQUIREMENTS.md line 135 says "the date" (wave-3-correction-review-i.md, R5).

**What was learned on running agents in this wave:**

- A clear of the context does not stop the agents of a workflow: a second implementer was launched into each worktree while the first still ran; no work was lost (D58 (f)).
- A commit that changes a content sheet carries its reading copy: `4c0b1b0` did not, and `tools/check.sh` failed on that file on `main` and on both branches until `de70a39` (D58 (f)).
- In H's worktree the first agent was not fully stopped: it committed `a843973` and deleted the copy of the project in the scratch folder while the second worked; the second kept that test (wave-3-correction-report-h.md, summary and "Decisions taken"). In I's scratch folder someone else wrote files between 08:27 and 08:51, a probe output was deleted, and test runs may have overlapped (wave-3-correction-report-i.md, "Interference noticed in my scratch folder").
- One implementer overwrote a file of the domain reviewer's scratch folder by running its probe as written (wave-3-correction-report-h.md, "What I did not do").

## Kept for later milestones

- **M5 (paper import, checklists dated in the past):** the cells created on demand for a past checklist (D41 (a)); which cell holds the values on the day of a change (question R8, open); a cell without an installation date (question R2, D42 (b)); a unit brought back from four cells to three cannot get a past checklist with four cells without a schema version 3 (correction-report-a-data-layer.md).
- **The validation of the cell types sheet by Arnaud:** the reading of D35 ("the month before" counted from a shortened limit) sits in a test under CHK-46 (correction-review-b-rules.md, R3).
- **M10 and M11 (export, import, backup):** what an export carries of the notification memory and of the edits set aside is listed in `database.md`, "what M5 to M11 need".

## Questions for Arnaud

None was sent. **R8** (a checklist dated on the day a cell was changed) was added to [questions-for-arnaud.md](../../questions-for-arnaud.md); it blocks nothing before M5.
