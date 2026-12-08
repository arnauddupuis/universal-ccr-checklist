## Review of task H (the history), trip build wave 3. Lens: a record shows what was recorded, and nothing can change it

### What I reviewed
- **Commit:** `1dc015b` (branch `worktree-wf_95838e07-72c-3`, cut from `07d0e69`). I read the whole of `git diff 07d0e69 1dc015b`: 23 files, +4203/−2.
- **Checkout:** my own worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_95838e07-72c-4`, set to a detached HEAD with `git checkout --detach 1dc015b`, as the task asked. `rev-parse --show-toplevel` gave that path and `rev-parse HEAD` gave `1dc015b…`.
- **Probes and faults** ran in a copy: `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-h-record/copy`. Its build and `.dart_tool` folders are deleted. The logs are beside it.

### tools/check.sh
I ran it in my checkout. It exited 0. Last lines:
```
03:37 +4764 ~1: All tests passed!
test report: 181 suites, 1 skipped test(s), 1 allowed
coverage: 16043 of 16600 lines = 96.64% (minimum 85%), 172 files under lib/, 8 excluded
01:31 +6: All tests passed!
PASS
exit=0
```
- `git status --short` was empty before and after.
- `gate.py`:
  - M5: 3 of 27 not proven.
  - M6: 1 of 11 not proven.
  - M7: 19 of 35 not proven. FIELD-20, CHK-14, CHK-16 and CHK-36 are each named by `test/history/*`.
  - CHK-37 is not in the M7 section of `requirements-coverage.md` (it is its line 79). This matches the implementer's report.

### Seams and shared files
- **No seam changed.** `runs_repository.dart`, `run_view.dart`, `run_row_parts.dart`, `timer_alerts.dart` and `RunRoute` are untouched.
- **Under `lib/ui/run`, one condition changed:** `worksheet_part.dart:304-305`. Nothing else under `lib/ui/run` was edited.
- **`route_arguments.dart`:** only `RunRecordRoute` was added.
- **`app_navigation.dart`:** two added lines (the import and `HistoryRoutes.screens`).
- **The five `.arb` files:** one block of pure additions each, before `runTitle`.
- **Lines that go beyond one registration line:**
  - `test/ui/screens_test.dart` has 3 lines: the import, `...historyCases`, and `RunRecordRoute(41)` in `_sampleArguments`. The last is needed because the route test refuses a route with no sample.
  - `test/navigation/app_navigation_test.dart` renames the test from "four route files" to "five". Any other task that adds a route file will conflict on that line.

### Point by point
1. **Warnings drawn are exactly the recorded ones.** Probes on the real repository over a file database seeded from the shipped files hold:
   - **Completed run:** the layer has 3 warning rows and the view 3 distinct warnings. That makes 6 placements, because the worksheet is shown at R11 and R42 (D65 (i)). The record draws 6 boxes in level colours, and their texts are exactly `judgementBox` of those 6. No `CellAgeWarnings` is drawn and there are no controls.
   - **Aborted run with a reason:** the reason is shown as typed, and the boxes equal the view's.
   - **Abort where the rules throw:** `notJudgedAtClosing` is drawn at the top, inside `recordUnplaced`, above the first row, as "Warning: This checklist could not be judged when it was aborted."
   - **Abort after `definition_json` was corrupted:** the repository gives `RecordUnreadable`. The screen shows the unreadable sentence, TX7, the reason, and the recorded `notJudgedAtClosing`.
   - **"At least":** no shipped file has a limit left partly open, so I used the invented trial files with level Q25 open. The real record draws "Info, or higher: not decided yet (question trial.Q25). Below 6.35 V." and never the decided form.
   - **A warning the rules would raise today:** it is not shown. The screen only reads `record.view`, and the implementer's `after` record, read once the cells had been changed, draws the same set.
2. **A cell changed after the closing.** The implementer's real test compares `_placed` (R10 left out, per D65 (h)) and the FIELD-19 screen test, both on the record read after the change. Both pass. `judged` is null and no `CellAgeWarnings` is drawn.
3. **Read only.**
   - The gate test covers widgets and semantics. Planting `readOnly:false` failed 11 tests.
   - A holder shared between records fails the D64 (c) test.
   - A write planted in `lib/ui/history` under a name outside the word list (`runs().then((r) => r.saveRunText)`) was caught by the analyzer half of the source test.
   - The word list covers every write member of `RunsRepository`.
4. **The fingerprint.**
   - I changed the notes with a raw connection, so the hash `differs`: the notice is shown and rows R11 to R47 are still shown.
   - I set `content_hash_form=99`, so the repository gives `cannotBeChecked`: the neutral line is shown and never the "differs" notice.
5. **The list.**
   - It keeps the repository's order, newest first.
   - The run in progress opens `RunScreen` through `RunRoutes.openRun`.
   - A level is shown only for critical, as O7 asks.
   - It reads again on `DataArea.runs` only. Saves of a field emit `{runContent}` only (`drift_local_database.dart:165`), and `saveRunDateTime` emits both, which is right.
6. **The states.** Loading, read failed with "Try again", gone, empty, `RecordInProgress` (opens the run once), `RecordUnreadable` and `RunGone` are each tested. The screen cases cover two lists and three records.
7. **Accessibility.**
   - I printed the semantics tree. A list row is one button node, read in the order date, title, outcome, warnings. The critical box is merged into the row: the label I read includes "Critical warning: recorded on this checklist."
   - The record head reads one node per line, in order: outcome, reason, date, unit, diver, location, buddy.
   - With the screen cases at `minimumRatio: 7`, the history cases pass in all themes (45 tests). The project's harness itself checks 4.5:1; P14 asks 7:1 for the run screen only.
   - 200% text in five languages and 64 dp targets: covered by `screens_test` through check.sh.
8. **The routes.** `/unit/history` takes a `UnitRoute` and `/run/record` takes a `RunRecordRoute`, as E's brief fixes.
9. **D65 (h), the worksheet condition.**
   - The FIELD-19 test on the real repository finds every typed millivolt at R11 and at R42, at its cell, and the linearity, read after the cell change.
   - I planted "a slot with no target takes input while the run is in progress". `worksheet_part_record_test` "a run that takes input: no field…" failed.

### Faults I planted (19; 17 caught)
| # | Fault | Failed |
|---|---|---|
| M1 | `readOnly:false` in `_rowsOf` | 11 tests (no_change, real CHK-14/37, FIELD-19 …) |
| M2 | one static `RunKeepGoing` shared | record_test D64 (c) |
| M3 | `cannotBeChecked` drawn as matches | record_test fingerprint, my probe P4 |
| M4 | list also reads on `runContent` | history_list "reads again…" |
| M5 | list reversed | 6 tests |
| M6 | critical box for any warning | 3 list tests |
| M7 | the in-progress row opens a record | list test, real CHK-16 |
| M8 | `view.unplaced` dropped | record_test, my probe P3 |
| M9 | an "at least" `notJudgedAtClosing` drawn as decided (`history_texts.dart` `_notJudgedText`) | **not caught** |
| M10 | a slot with no target takes input in progress | worksheet_part_record_test |
| M11 | the abort reason never shown | 6 tests |
| M12 | `RecordUnreadable` drops its recorded warnings | record_test, my probe P4 |
| M13 | aborted said as "Completed" | 10 tests |
| M14 | `RecordInProgress` opens the run at every read | record_test "opened once" |
| M15 | the run in progress left out of the list | 9 tests |
| M16 | `showsDraftNotice ?? true` changed to `?? false` (unit unreadable) | **not caught** |
| M17 | the notes dropped | record_test notes |
| M18 | the time dropped from the date | 3 tests |
| M19 | `saveRunText` named in `lib/ui/history` | the source test |

### Must be corrected before the merge
None.

### Should be corrected, can come later (Thursday's correction round)
1. **A read-only step box says it can be touched.** On every record (and every closed run) the step box tells a screen reader "Step 1, Failed: touch to mark it passed", and TalkBack users will hear it. I saw it in the semantics tree. The code is G's, `lib/ui/run/run_rows.dart`, `_StepRowState`. The implementer's "Changes needed" 1 gives the wording.
2. **A double colon on the header rows.** With the real Sidewinder labels the record shows "Diver:: Invented Diver" (also Date, Dive Location, Dive Buddy). This is the line Arnaud will compare with his paper sheet. The code is G's, `run_rows.dart`, `_HeaderRow` / `RunDateTime`.
3. **M16 has no test.** The comment says "a draft is never hidden for want of a read", but nothing checks it (`history_view_model.dart:70`). Add a list test with the unit unreadable in the units fake.
4. **The record head repeats the header rows.** Diver, date, location and buddy are shown twice. Drop them from `RecordHead` when the record is readable, or say why both are kept.
5. **The history list fails whole when the units repository fails.** A failing `units().unit` turns the whole list into "could not be read" (`history_view_model.dart:65`), although the runs could be read. Catch it and keep the notice shown, as D7 asks.

### Remarks
- M9 is a defensive branch. The closer records `notJudgedAtClosing` at a fixed level (`run_closer.dart:204`), so the "at least" form cannot arise today. A test or the removal of the branch would do.
- To merge with E, C and G:
  - the app_navigation_test line "five route files" will conflict with any other task that adds a route file;
  - C may add its own TX7 key: point it at `historyOutcomeAborted`;
  - `test/history/history_fixtures.dart` imports G's `run_fixtures.dart`.

### For wave 4
- **Domain-checker:**
  - In a record, R10 shows the age of the cells of TODAY, not of the run (D65 (h), wave-2-review-r-data S2). After a cell change it shows the new cell. Do not take it as recorded until the repository is corrected; then add R10 back to `_placed` in `history_real_test.dart`.
  - Each worksheet warning is drawn twice (R11 and R42). The list counts it once (the repository's count).
  - The P worksheet's "shows" notes are info-coloured `NoticeBox`es inside records. They are not recorded warnings.
- **Device tester:** TalkBack on a list row (one button), on the record head, and on step boxes (the wrong hint above). The record at 200% with the real Sidewinder.
- **X (outcomes on a device):** a cancelled run is not listed. A `RecordInProgress` screen left under a run that is then cancelled reads `RunGone` and stops reading, so the reused identifier never shows there.

### What I did not review
Anything that needs a device. I did not check the wording of the 28 drafted texts or the translations (that is for the content-drafter). `history_fixtures.dart` I read only through its use.

### Questions for Arnaud
none

**Verdict: merge**
