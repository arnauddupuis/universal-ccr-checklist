Review of M4 wave 1, task A (the data layer and schema version 2), read for what the next waves and M5 to M11 will need from it

## 1. What I reviewed
- **Commit:** ae4e118 (branch worktree-wf_e397a7dc-305-1), diffed against main 3927c7d… correction: against main 3926c7d. Six commits, 1eb2bc7 to ae4e118.
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w1-a-next (detached).
- **Files read:** schema.drift, local_database.dart and drift_local_database.dart (the diff and the interface), app_database.dart, the repositories, application_data.dart, the diffs of database.md and seeding.md, the tests of the units, the level editor and the change signal. I also read D40, the plan sections the task names, the "Kept for later" sections of HANDOFF, and the open points of map.md.
- **Probes:** /tmp/claude-1000/s/255942815893/scratchpad/rv-m4w1-a-next/probe/layer_probe_test.dart and api_probe_test.dart. Their logs are probe.log and api.log in the same folder. Both were run with `flutter test <file>` in the checkout and both exit 0.

## 2. Checks
- **`tools/check.sh`, first run:** exit 1, log check1.log. This was not the code. The /tmp quota was full: "FileSystemException: Cannot copy file ... (OS Error: Disk quota exceeded, errno = 122)" while loading test/app_test.dart. The test runner then hung for 14 minutes, so I stopped its two processes, which were mine.
- **`tools/check.sh`, second run:** exit 0, log check.log. It ends with "+2362 ~1: All tests passed!", "coverage: 7111 of 7287 lines = 97.58%", "00:28 +3: All tests passed!", "PASS", "exit=0".
- **`git status --short`:** empty before the first run, between the two runs and after the second.
- **`python3 -I tools/gate.py M4`:** "M4: 32 requirements, 20 not proven". The 12 that are proven are all named in test/data/db/units_cells_settings_test.dart, and their quotes match REQUIREMENTS.md L37, L135, L136 and L165.
- **Not run:**
  - Faults made in a copy of the code. I made writes fail through the API instead (P3).
  - Anything that needs a device. This branch has no device part.

## 3. Findings

### Must be corrected before the merge

**M1. Which cell is installed at a position can still change while a run is in progress, and database.md says this is decided.**
- **Proved by running (P2):** with a run in progress on the unit, `setCellRemovalDate(cell1)` and then `addCell(position 1)` are both accepted. `saveValue` then stores two values of one run at position 1, for two different cells: `[(CellSubject(1), 1), (CellSubject(2), 1)]`.
- **Where:**
  - database.md L112: "Was open ... decided by D40 (f) in version 2".
  - Decision 54 of database.md.
  - drift_local_database.dart: `addCell` at L482 and `setCellRemovalDate` at L498 have no check for a run in progress.
- **Also:** the same paragraph says the rule is decided, while D40 (f) leaves the cells created for a past checklist to M5.
- **Correction:**
  - `addCell` (at a position of the unit) and `setCellRemovalDate` refuse with `Refusal.runInProgress`, as `changeCell` does.
  - Add a test for each.
  - Change the text of database.md to "decided for corrections and changes; the copies of cells created on demand are left to M5".

**M2. `editLevel` and `LevelEditor` compare an edit with the stored row, not with the shipped level.**
- **Proved by running (P10):** an edited level whose shipped limit later becomes undecided accepts a NEW edit ("a new edit of the now-undecided level: accepted").
- **Proved by running (P9):** an edit keeps the old warning level and side after the shipped ones change, and a new edit must keep them too.
- **Why it is wrong:** this departs from D40 (i), "A level that the sheet has not decided cannot be edited", and from the brief of A, "the level word, the side and the edge stay those of the shipped level".
- **Where:**
  - drift_local_database.dart: `if (row.form == 'undecided')` and `_sameButTheNumbers(_levelLimit(row), limit)` (diff L180 and L187).
  - level_editor.dart: `editNumber` builds the edit from `level.limit`, the stored row.
- **Correction:** `LevelEditor` already holds `content`. Read the shipped row (`shippedRowsOf(content)`), refuse when the shipped limit is undecided, and build the edit from the shipped level word, side, edge and unit. Add a test that reseeds and then edits.

**M3. Settings that later milestones are known to need: where they live is not decided, and the table cannot take a new one without version 3.**
- **The sources:**
  - REQUIREMENTS.md L92: "End of a timer: the application shows it, vibrates and plays a sound; this behaviour can be modified in the settings" (M6; the plan, row "Timer alerts": "each of them a setting").
  - Plan P27: "The delay before the offer to redo the positive check (6 hours) is a setting" (M7).
  - Plan P14: "forcing full brightness is a setting, off at first".
- **The gap:** D40 (b) does not place any of them. `diver_settings` is one row with one column per setting (`CHECK (id = 1)`), so each setting that belongs to the diver's data is an `ALTER TABLE ADD COLUMN`, which means version 3 with a migration, a kept file and a fingerprint.
- **Correction:** the main session extends D40 (b) now.
  - If all of them belong to the phone, nothing changes here.
  - If any belongs to the diver's data, add nullable columns now (NULL meaning "the shipped default", with no number in the schema: gate 2), or make the table a key and value table.

**M4. Cells at one position can overlap in time.**
- **Proved by running (P1):** after `changeCell(..., 2026-03-04)`, `correctCell(newCell, installationDate: 2026-02-01)` is accepted. `cellsInstalledAt(unit, 2026-02-15)` then returns two cells at position 1: `[(1, 1), (2, 1)]`.
- **Why it matters:** the run screen of M5 maps each position "to the cell installed at the date of the run" (plan, "Data model"). The triggers of version 2 hold one INSTALLED cell per position, but not one cell per position at a date.
- **Correction:** decide it now, while it can still be a trigger of version 2. Refuse an installation date or a removal date that makes two cells of one position overlap, with a typed `Refusal`, on insert and on update. At least do it in `correctCell`, `changeCell` and `addCell`.
- **Note:** D40 (g) allows corrections only as far as past records are concerned. Nothing allows two cells at one position.

**M5. The day of a cell change (point C7 of the map, which nobody has decided) is presented as decided.**
- **What the code does:** `cellsInstalledAt` gives the NEW cell on the day of the change (removal date `> day`).
- **Where:**
  - local_database.dart L2203-2204: "On the day of a change, the new cell is the one installed."
  - The test at test/data/db/units_cells_settings_test.dart L641: "...on the day of a change, the new cell".
- **Correction:** rename the test "present behaviour, not decided", reword the comment, and add C7 to questions-for-arnaud.md.

**M6. Stale or contradicting documents.**
- database.md L15 still says, of `schema_upgrade.dart`: "Nothing calls it while version 1 is the last." `app_database.dart` now calls it.
- seeding.md L72 still says "An edited level whose shipped value became undecided keeps the user's number", which contradicts D40 (i).
- The list in database.md L349 of what M5 to M11 need leaves out M3 and the notification number space (S5).

### Should be corrected, can come later

**S1. The seeding (lib/data/seeding/frozen_copies.dart, `editApplies`) does not follow D40 (i). Before the editor screen of wave 3 is merged, because it changes what a run freezes.**
- **Case 1, proved by running (P9):** the sheet changes LV1 from info/low to warning/high. The cell types file as it applies now, which is also what a new run freezes, still holds the user's `info / low / 6.25`. The diver is judged with a level word and a side that the sheet no longer has: an info on the low side where the sheet now warns on the high side.
- **Case 2, proved by running (P10):** the sheet makes LV1 undecided. The file still applies the user's 6.25: "BoundLimit[...info, low, false, 6.25, ..., SourceKind.user]". The diver gets a decided judgement where Arnaud has decided nothing.
- **Correction:** set such an edit aside, as a moved place already is. Keep it in its row, take the shipped level into the run, and let the editor show it as "set aside" or "not decided". This needs a task that owns the seeding, which A's brief did not give it.

**S2. The API of the screens (wave 3). Everything is reachable, but the screens would compute what belongs in the layer.**
- I wrote each call (api_probe_test.dart):
  - creating a unit: `modelId`, `cellsAllowed`, `cellsByDefault`, named options;
  - the home screen: `units()` filtered on `!archived`, `cellsInstalledAt(today)`, `judgeCellAge(runCellOf(c), typeKeyOf[c.cellTypeId], asTheyApplyNow(), today, hardwareOptions: u.hardwareOptions)`;
  - the editor;
  - the settings.
- **Gaps, each with its correction:**
  1. `DiverData` hands screens the whole `LocalDatabase`, including `writeShippedContent`, `resetLevel(any shipped row)` and `startRun`. The plan asks for "views, view models, repositories", and `DiverData` is not provided in lib/app.dart. Correction: one repository for units and cells, and provide it in wave 2 or 3.
  2. No read gives a cell its type key or its type name: the screen maps `cellTypeId` to the key through `cellTypes()`, and to the name through the cell types file.
  3. The editor's "shipped value beside the edited one" is reachable only through `shippedRowsOf` of lib/data/seeding. Add `LevelEditor.shippedOf(levelId)` or a view of the level, its shipped value and the edited mark.
  4. The home screen would import run_closer.dart for `runCellOf`.
  5. `CatalogueModel.modelId` is nullable. `shippedModels()` leaves out retired models, so the screen that corrects a unit of a retired model has no names for its options.

**S3. `deleteUnit` on a unit whose only run is in progress throws `Refusal.recordedRuns`, and `archiveUnit` then throws `runInProgress` (proved, P5). Wave 3.**
- D40 (d) is "A unit with no checklist recorded can be deleted": a run in progress is not recorded.
- Correction: throw `runInProgress` there, so that the screen says "complete or cancel first".

**S4. The notification memory against D40 (l), and the scheduler of wave 4.**
- **What it holds:**
  - scheduled or shown;
  - a moved day as a new row, since the day is part of the key;
  - the same three refused twice (`shownAlready`);
  - a changed cell as a new identifier.
- **What it cannot tell alone:** a scheduled notification that fired while the application was closed. C's `pending()` can tell it, and the scheduler must use it.
- **What the layer does not do:**
  - `changeCell` keeps the scheduled rows of the old cell (proved, P8), so "loses its pending notifications" is left to the scheduler and is not atomic.
  - `deleteUnit` deletes rows whose Android notifications may still be pending, and their numbers are never given again. The scheduler must cancel pending numbers that have no row at each start.
  - D40 (l) does not say whether the cells of an archived unit are notified, and the code allows it. This is for the main session.

**S5. The number space of Android notifications (M6).**
- **The conflict:** the plan's "Timer alerts" use alarms and notifications too, while `cell_notifications.id` covers all of 1 to 2147483647, and task C's `NotificationKey` says the numbers come "from a row".
- **Correction:** record now that numbers above an agreed bound are kept for other notifications (AUTOINCREMENT never gets there in practice), or narrow the `CHECK` before the merge.

**S6. M11 and P5 (Android backup).** The plan says the export is "a copy of the database made by SQLite itself", so `cell_notifications` travels.
- On another phone, "scheduled" means nothing there, while "shown" rightly suppresses a repeat.
- Correction: write in database.md that the scheduler treats "scheduled" as "to schedule on this phone". An import must cancel the pending cell notifications of the replaced file first.

**S7. M5 (A13: cells created on demand for a past run).**
- The schema allows a cell inserted with a removal date (the insert trigger only checks installed cells). `NewCell` has no removal date: that is code, and R2 stays open.
- **New with version 2:** a unit brought back from 4 cells to 3 cannot get a past run with 4 cells. `runs_start_with_the_copies...` requires `unit_cell_count` to equal the current `units.cell_count`, and `cells_position_on_insert` requires a position no higher than the count now.
- This is to be decided in M5. Relaxing it there is a trigger change, so version 3.

**S8. The change signal, for M5 and M7.** The run writes announce `DataChange(runs)` with no `unitId` (`saveRunText`, `completeRun`, `abortRun`, `cancelRun`), so a history listening to one unit must reload everything. Add the unit.

### Remarks
- **Change signal (proved, P3 and P4):**
  - Failed writes announce nothing.
  - Two writes at once give two events, in order.
  - A listener that reads in the event sees the committed row.
  - Close ends the stream, also for a listener added after close.
  - No-op writes announce anyway: `clearCellRemovalDate` on an installed cell, and archiving twice.
  - The signal test does not assert that a listener can read the row, so the author's fault F7 was caught only because the unit was null. It also does not cover `correctCell`, `editLevel`, `resetLevel`, the closing of runs or the seeding.
  - The seeding announces at start, before anyone can listen. That is harmless.
- **The diver's name:** a name cleared to `''` is stored as NULL, consistent with the brief. `'   '` is stored as typed (proved, P7).
- **Metric or Imperial** is NULL until chosen, and no default is written (REQUIREMENTS.md L37 gives none). This is correct. Wave 3 must show "not chosen".
- **Archiving the chosen default unit** keeps the choice, and unarchiving it brings the choice back. D40 (c) does not say whether it should, and no test fixes it.
- **A version 1 file with two installed cells at one position:** both cells are shown, nothing is chosen, and `changeCell` replaces both. This is acceptable. The home screen should say that it is an anomaly.
- **Requirements proven only at the layer:** PLAT-11 and CHK-01a/b/c now count as proven in gate.py although no screen sets them yet.

## 4. Requirements without a test, and gaps of the trace
- **Not proven:** 20 of the 32 requirements of M4, as gate.py lists them: PLAT-31, CELL-05b, 06, 07b, 11c, 24, 25, 26, CHK-01d/e/f, 17, 18, 19, 43, 44, 45, 46. They belong to the screens, the rules and the scheduler of later waves.
- **Section 4 of requirements-trace.md:** not re-read for this lens. The open questions that touch this layer are R2 (S7), R4 and F14 (a): the 75% stays non-editable, refused by the `CHECK` and by `editLevel`, which is correct while F14 is open.

## 5. Not reviewed
- The migration, the triggers and the transactions of each method (the other reviewer).
- Branches B and C, apart from C's notification interface, which I read only.
- Every test of the kept files.
- Device behaviour.
- I made no faults in the code itself.

## Questions for Arnaud
- **C7:** when the O2 cell at one position of a unit was changed on a given day, which cell does a checklist dated that same day belong to: the cell taken out, or the cell put in?
