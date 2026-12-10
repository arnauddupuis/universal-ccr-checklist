## Task E of wave 2 (D90): the reminder lists. Report of the implementer

All five parts are built and committed. `tools/check.sh` exits 0 on the last commit, d5791af, with a clean tree. `python3 -I tools/gate.py M7` now shows 1 requirement not proven, down from 6; the one left is CHK-47, as expected.

### Checks first

- I did not touch any seam: runs_repository.dart, run_view.dart, run_row_parts.dart, timer_alerts.dart, CompleteButton and RunClosingMenu are unchanged.
- `route_arguments.dart` got one new class, `ReminderListRoute(definitionId, unitId)`. Nothing else in it changed.
- `ClosingLines` and `RunCompletedScreen` each got one new optional parameter, `now`, defaulting to `systemNow`. The existing parameters are unchanged.
- The task asked for ONE line in `app_navigation.dart`. It needed two: the import of the route file and the line in the table.
- I needed no schema change and no change to the file format.

**Premises of the map, checked in the code:**
- The format has a list kind `reminder`: `lib/data/format/format_model.dart` L99–104. `shownAfter` ("For a reminder list: the lists it follows") is at L780–781.
- A reminder list has no tick, value, limit or duration: `docs/content/FORMAT.md` L372 and check 24 at L949.
- The seeding stores the kind: `lib/data/seeding/seeding.dart` L38 (`format.ListKind.reminder => db.DefinitionKind.reminder`).
- A run is never of a reminder list:
  - `startableLists` keeps checklists only: `database_runs_repository.dart` L163 and L174.
  - The database refuses it with the trigger `runs_start_on_a_checklist_of_its_model` (`lib/data/db/schema.drift` L500).
  - What I observed: if a start is asked on a reminder list anyway, `start()` throws a `ConstraintViolationException`; it does not return a refusal. No screen asks for it.
- The home screen shows the word for the kind (`home_screen.dart` L429) and the row opens its About screen (L432). The map's sentence "opens nothing until M5" (L409–431) is out of date since wave 1.
- **One premise of the task is partly false (it did not block the work).** The task asked for a reminder list "that follows nothing". The format does not allow it:
  - `shownAfter` is required on a reminder list, with at least one list, or undecided: `docs/step-7/checklist-format.md` L324, and `model_decoder.dart` L484 (`minimum: 1`).
  - So in the invented content, "follows nothing" is a list whose `shownAfter` is undecided (`rem.L3`).
  - I added a third reminder list, `rem.L5`, that follows the other checklist.
- gates.md L53 says "a milestone may split or rename them, and then corrects this table in the same commit". I followed it, but in commit 48edc5e, separate from the commit that created the folder (7674adb), not in the same one.

### Commits on the branch (from db205c8)
dfd869a, 7674adb, ccbe461, 0f14518, 48edc5e, f54e3e6, 3107f91, d5791af. `git status --short` is empty.

### `tools/check.sh`
- **Before any change:** I started it, but my first edits (the catalogue, the fakes, the new files of `lib/ui/reminder_lists`) landed while it was still running. That run is therefore not a clean reading of db205c8. Its result:
  - "All tests passed!" (7301 tests)
  - "test report: 240 suites, 1 skipped test(s), 1 allowed"
  - then `FAIL: python3 -I tools/coverage.py 85 coverage/lcov.info`, because my new files were not yet loaded by any test; `exit=1`.
- **Intermediate run on ccbe461:** one existing test failed, `test/navigation/app_navigation_test.dart` "the union of the seven route files". It is corrected in 3107f91 (listed below).
- **Last commit d5791af:** `06:16 +7493 ~1: All tests passed!`, `test report: 244 suites, 1 skipped test(s), 1 allowed`, `coverage: 18868 of 19427 lines = 97.12% (minimum 85%)`. The integration tests on the Linux target ran inside it: `02:50 +10: All tests passed!`, then `PASS`, `exit=0`.

### Each part
1. **The data.** The reminder lists are read in `CatalogueRepository` (`lib/data/repositories/catalogue_repository.dart`). That is the honest place: it already decodes the shipped definitions for the home screen and the About tab. `application_data.dart` is unchanged. Three new methods:
   - `reminderListsOfUnit(unitId)`
   - `reminderListOfUnit(definitionId, unitId)`
   - `remindersAfterCompletion(runId)`

   Each list carries its title, its sections (title known, none or undecided), and its rows in file order: kind, text per printed cell as `Decided`, parent, the application texts shown with it, number, and whether its hardware is undecided. It also carries `shownAfter` as `Decided`. The rows apply to the hardware of the unit; after a completion, to the hardware the run froze. Nothing is written.
   - Tests: `test/reminder_lists/reminder_lists_catalogue_test.dart`, 8 tests on a real database seeded from INVENTED files.
   - "Nothing written" is proven two ways: a dump of every row of every table (`dumpOf`) is equal before and after the reads, and `LocalDatabase.changes()` stays silent. A control test shows that signal does see a write.
2. **The screen of a list** (FIELD-51): `lib/ui/reminder_lists/reminder_list_screen.dart` and `reminder_list_content.dart`.
   - It shows the title, the draft notice, the section headings and every row as text; a sub-row is set in under its row. Nothing is folded, and it uses a single scroll view.
   - It uses the bar and the way back of the M4 screens.
   - Rows of the run screen are not reused: `RunRow` needs a `RunRowsContext` holding a `RunView` (a run with its answers and judgement), and a reminder list is never run.
3. **From the unit** (FIELD-53): `UnitReminderLists` is placed in `unit_screen.dart` under `UnitChecklists`. It shows a heading and one button per list, by title, and works also on an archived unit and while a checklist is in progress. Nothing at all is shown when the model has none.
4. **After a completion** (FIELD-52): `RemindersAfterCompletion` sits inside `ClosingLines`, between the two lines and "Done". Each list that follows the completed list is shown in place, with one timer under all of them. Nothing is shown after an abort, for a run in progress, for a cancelled run, or in the record of a past checklist.
5. **The timer** (FIELD-54), `lib/ui/reminder_lists/free_timer.dart`:
   - It counts up: Start, then "m:ss elapsed" with Stop, then Reset.
   - The time shown is the clock minus the instant of Start, so it is correct when the application comes back to the front.
   - No ticker runs while the application is in the background or covered by another screen. A clock set back shows 0:00.
   - It lives in memory: it is gone when the screen is left. It writes nothing and has no alert.
   - Its buttons are at least `runScreenTouchTarget`. The time is not a live region, so a screen reader hears it only when it reaches it.
6. **Tests.** `reminder_lists_catalogue_test.dart`, `reminder_list_screens_test.dart` (8, real database), `free_timer_test.dart` (4, controlled clock), `reminder_list_places_test.dart` (3), and `test/ui/screen_cases/reminder_list_cases.dart` (7 cases, run by `screens_test` and `screens_room_test` in five languages at 100% and 200%).
   - The Sidewinder unit screen is compared: no heading, the part takes height 0, and the next text after "Past checklists" is "Cells".
   - The Sidewinder completed screen is compared: exactly [bubble check, PO2, Done], 48 apart as before, and the reminder part takes height 0.

**Faults, each run in my scratch copy, all seen to fail:**

| Fault | Tests that fail | What they printed |
|---|---|---|
| F1 tick on a row | 3 in `reminder_list_screens_test` | "at location [0] is '1. Invented first reminder: SemanticsAction.tap' instead of 'Start…'" |
| F2 a reminder list offered to start (both filters of `startableLists` removed) | the FIELD-21 test | "Expected: [1, 4] Actual: [1, 2, 3, 4, 5]" |
| F3 a list shown after an abort | the FIELD-52 abort test | "Expected: empty Actual: [" |
| F4 the list that follows nothing shown after a completion | 2 | "Expected: ['rem.L2'] Actual: ['rem.L2', 'rem.L3']" |
| F5 the row of a unit opens another list | 2 | "Expected: 'Title not decided yet' Actual: 'Invented reminders after the checklist'" |
| F6 the timer counts ticks instead of the clock | 3 | "Expected: '1:00 elapsed' Actual: '0:00 elapsed'" |
| F7 something written when a list is opened | 3 | the row dumps differ; the change signal is not empty |

F2 first passed when only one of the two filters was removed: the second filter alone still hides reminder lists. With both removed it fails as shown.

### gate.py, M7
- Before: `M7: 35 requirements, 6 not proven` (FIELD-21, 51, 52, 53, 54, CHK-47).
- After: `M7: 35 requirements, 1 not proven` (CHK-47).

### Pictures
Made on 412×915 in Roboto, at 100% and 200%, in English and in German. I compared the five languages: German has the longest of the new texts (561 characters against 448 in English). I looked at all 24 pictures. No text is cut or squeezed, and the touch targets are whole and apart.

Committed in `docs/step-7/trip-device-run/`:
- `wave2-e-reminder-list-100.png`
- `wave2-e-reminder-list-200.png` (German)
- `wave2-e-completed-with-reminder.png`
- `wave2-e-unit-rows.png`

Looking at the pictures led to one fix (3107f91): the lists after a completion were set in twice (32 dp from the edge). They now use the full width of the closing lines.

### Existing tests I corrected (wrong lines only; no assertion weakened)
- `test/support/app_fixtures.dart` (FixedCatalogue), `test/support/units_fixtures.dart` (FailingCatalogue), `test/ui/home/home_screen_test.dart` (_FailingCatalogue): they implement the 3 new methods of the interface. FixedCatalogue also gets two optional maps.
- `test/ui/screens_test.dart`: `ReminderListRoute(2, 2)` added to `_sampleArguments`; that test requires sample arguments for every route.
- `test/navigation/app_navigation_test.dart`: the eighth route file, its arguments and its `_takes` entry. The name "seven route files" became "eight".
- `test/ui/screen_cases/all_cases.dart`: one import and one line.

### New texts (five files; drafts; prefix `reminderList`, appended at the end of each file)
In English:
- reminderListScreenTitle "Reminder list"
- reminderListLoading "Opening the reminder list…"
- reminderListReadFailed "This reminder list could not be read."
- reminderListGone "This reminder list can no longer be shown: the application no longer has it, or its unit was deleted."
- reminderListSectionNotDecided "Section title not decided yet"
- reminderListTextNotDecided "Text not decided yet"
- reminderListNumbered "{number}. {text}"
- reminderListAppliesNotDecided "Whether this line applies to this unit is not decided yet."
- reminderListsHeader "Reminder lists"
- reminderListsReadFailed "The reminder lists could not be read."
- reminderListTimerHeader "Timer"
- reminderListTimerNote "This timer is not tied to a step, and nothing of it is recorded."
- reminderListTimerStart "Start", reminderListTimerStop "Stop", reminderListTimerReset "Reset"
- reminderListTimerElapsed "{time} elapsed"

Where they come from:
- The timer, the heading of the rows and the numbered row quote REQUIREMENTS.md line 100 and D90 (a) in their descriptions. reminderListTimerNote says only what line 100 says.
- reminderListAppliesNotDecided follows the rule `rowApplies` of `lib/rules/completion.dart` ("a row whose hardware is not decided is shown").
- reminderListGone follows D48 (d).
- The others are screen states.
- French, German, Spanish and Polish are translations by me, marked as drafts; de, es and pl carry the note "to be reviewed by independent agents".

### FOR THE DEVICE TESTER
No shipped list is a reminder list, so the package shows nothing new. Check only that nothing changed on the Sidewinder:
1. Open the Sidewinder unit. After "Past checklists" the heading "Cells" comes next, with no "Reminder lists" heading.
2. Complete a Sidewinder checklist. The completed screen shows the two lines, then "Done", as before.
3. Abort a checklist. It behaves as before.

The new screens can only be seen in the four committed pictures.

### Decisions taken (D20)
1. The reminder lists are read in `CatalogueRepository`. No new repository.
2. Which rows apply follows the run screen's rule `rowApplies`: a row that does not apply to the unit is hidden; a row whose hardware is undecided is shown with a line that says so. After a completion, the rule uses the hardware the run froze.
3. Reminder rows are numbered as on the run screen, every row counted. A hidden row therefore leaves a gap ("1.", "3.").
4. A list whose `shownAfter` is undecided follows no completion. It is reachable from the unit only.
5. Only a list whose kind is known to be reminder counts as a reminder list.
6. After a completion, the lists come from the catalogue shipped now for the model of the run's list, not from the run's frozen copy.
7. Where things are placed:
   - On the unit screen: a heading and full-width buttons, under "Past checklists".
   - On the screen of a list: the timer after the rows.
   - After a completion: the lists between the closing lines and "Done", one timer under all of them. They also show in the rare case where the confirmation screen shows the closing lines in place.
8. An undecided text is shown without its question identifier, following the direction of D73 (e).
9. The timer:
   - Start and Stop are filled buttons; Reset is outlined.
   - Time is shown as m:ss, or h:mm:ss from one hour.
   - It has its own small time-formatting function: `test/ui/run/parts_sources_test.dart` refuses an import of the M6 parts from anywhere but the run route.
10. A read failure shows a notice with "Try again". While loading, nothing is shown.

### What I did not do
- No content for the four lists that line 100 names: they belong to milestone MC.
- No change to `run_openings.dart` (the double route of D70 (e) proposed by the map). It is not in this task's file list.
- Nothing in `timer_alerts.dart` or the notifications.
- The home screen row of a reminder list still opens its About tab.
- I did not delete the scratch copy itself, only its `build` and `.dart_tool`, as the task says. It is about 121 MB, the pictures and logs included: /tmp/claude-1000/s/999080772659/scratchpad/wave2-e. Earlier, I tried to clear old pictures before regenerating them; the command was refused by the safety check and never ran. The regeneration overwrote those pictures anyway, so nothing is left behind from it.

### Questions for Arnaud
none
