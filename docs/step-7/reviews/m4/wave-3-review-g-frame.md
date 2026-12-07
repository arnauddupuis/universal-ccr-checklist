## Review of M4 wave 3, task G: the frame and the data flow

**What I reviewed.** Commit b7166cc (branch worktree-wf_725792d9-b37-1, with main at caf0730 merged in). I read the diff `caf0730...b7166cc` in a detached checkout: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-g-frame. `rev-parse --show-toplevel` and `HEAD` were checked.

**Verdict in short:** nothing in my lens blocks the merge. Every fault the map lists for the frame fails a test. Three faults of mine survive, and the fixes I recommend are small and can go with H, I or wave 4.

### Checks
- **`tools/check.sh` in the checkout:** exit 0. Its last lines are `01:05 +4: All tests passed!`, `PASS`. The test report says "107 suites, 1 skipped test(s), 1 allowed", and coverage is 9045 of 9274 lines (97.53%). Log: /tmp/claude-1000/s/825097398976/scratchpad/rv-g-frame/check.log
- **`git status --short`:** empty before and empty after.
- **`python3 -I tools/gate.py M4`:** "32 requirements, 10 not proven". The 10 not proven include CELL-11c, CHK-01d, CHK-01f, CHK-17 and CHK-18, which belong to H and I.
- **How I ran faults and probes:** in one copy at /tmp/claude-1000/s/825097398976/scratchpad/rv-g-frame/copy, deleted afterwards. Each fault ran these tests: test/ui/common, test/core/dates, test/ui/home, test/navigation, test/app_frame_test.dart and test/startup/home_cells_test.dart. Without any fault all of them pass (+171). The script is scripts/faults.py and the results are in faults.out, both in /tmp/claude-1000/s/825097398976/scratchpad/rv-g-frame.
- **Not run:** no device and no Android build were needed for this lens.

### The lens, point by point
1. **The view models (`reading_view_model.dart`, `home_view_model.dart`).**
   - The states loading → ready, open failed, and read failed (also after data was shown, D44 (e)) all work.
   - A late answer is dropped by its read number (M3 fails 2 tests).
   - A change during a read asks a new read (M1 and M2 fail).
   - The home screen reads again on the units, cells, levels, settings and catalogue areas. The scheduler's own area, cellNotifications, does not make it read: the scheduler writes only that area (drift_local_database.dart L2593 and L2655), and fault O2 fails the test.
   - Disposal while a read is pending: the late read tells nobody (M4 fails).
   - "Today" is read once per read (`read(day.today)`, L143). No screen file reads `DateTime.now()`; the only one left is date_field.dart L335, which only places the picker.
   - A burst is not merged into one read: 10 signals give 10 extra reads (probe P1: 11 reads). If signals keep arriving before each read ends, the screen stays on Loading (P1b). See Remarks.
   - D48 (d): the home screen holds no number beyond its last read. On the real database a deleted unit's number is given again: unit 2 was deleted and the next unit created got number 2 (probe P8).
2. **AppDay.**
   - It notifies at midnight and sets the timer again (M6 fails), checks again on resume (M7 fails), cancels its timer on dispose (M8 fails 60 tests), and counts an earlier day as a change (O5 fails).
   - The home screen reads on the new day with no restart (O6 and O11 fail; on real data the CHK and CELL tests fail).
   - A change of time zone while the application stays in the foreground is only seen at the next timer or resume. See Remarks.
3. **Routes.**
   - Wrong arguments give no route (M9 fails 4 tests). A notification open makes the stack [home, unit], also before "Accept" (M10 fails 2).
   - Back from each screen goes home (tested).
   - The stubs `SettingsScreen`, `NewUnitScreen` and `UnitScreen(unitId)` are only titles.
   - The deep-link test tries only an unknown name: fault O15 survives.
4. **The seam of the deletions.**
   - The signature fits: `scheduler.deleteUnit(unitId, () async => (await diver.units()).deleteUnit(unitId))` matches `CellReminderScheduler.deleteUnit(int, Future<void> Function())` (lib/reminders/cell_reminders.dart L164).
   - A refusal and a row that is gone pass through unchanged, giving WriteRefused and WriteGone. The scheduler reads `cellsOf` first, which gives an empty list for a gone unit, and then the gone exception comes from `delete`.
   - One gap: see S1.
5. **Writes.**
   - `refusalText` is an exhaustive switch with no default. Adding a 19th `DiverRefusal` gives the analyzer error `non_exhaustive_switch_expression` at refusal_texts.dart:17.
   - A gone row, a failure to open, and logging the text of the error are each guarded by a test (O8, O9 and O16 fail).
   - The log writes the error's `runtimeType` only (file_log.dart L239), as D7 asks.
6. **The fakes.**
   - The order of the units on the real database matches what the view model does (P8: [1, 2], then [2, 1] after `chooseDefaultUnit(2)`).
   - Two differences from the real repositories: S3 and R5.
7. **"For tasks H and I", checked line by line.**
   - Correct: the routes, the providers (they match app.dart), the base of a view model, `runWrite` and `goneText`, the signatures of `NoticeBox`, `levelStyle`, `levelWord`, `DraftNotice`, `inLanguage` and `saysTranslationNotChecked`, the fakes and their fields, `startApp(...clock, settle)`, and `ScreenCase`.
   - The .arb anchors are in the same order in all five files: G's keys after `dataFailureText`, then `settingsTitle`, then two keys of G, then `unitTitle`, then `commonWriteFailed` last.
   - Two errors in the hand-off: S2 and R3.

### Faults and what each printed
**Faults of the map (section 6) that concern the frame. Each makes tests fail:**

| Fault | Tests that failed |
|---|---|
| M1 no subscription | 13 |
| M2 subscribing after the first read | 2 |
| M3 a stale read wins | 2 |
| M4 no cancel on dispose | 1 |
| M5 `DateTime.now()` in the home view model | 4 |
| M6 the timer not set again | 1 |
| M7 resume ignored | 4 |
| M8 the timer not cancelled | 60 |
| M9 wrong arguments throw | 4 |
| M10 a notification open that skips home | 2 |

**My own faults that make tests fail:**

| Fault | Tests that failed |
|---|---|
| O2 the notifications area makes home read | 1 |
| O4 a failed re-read keeps the old data | 2 |
| O5 a clock that goes back is ignored | 2 |
| O6 `today` not updated | 7 |
| O7 every change reads (`concerns` ignored) | 2 |
| O8 a gone row read as a failure | 1 |
| O9 a failure to open logged again by a write | 1 |
| O10 `deleteCell` deletes the unit | 1 |
| O11 AppDay not started in app.dart | 4 |
| O12 a failure to open logged by a read | 3 |
| O13 the default unit not put first | 6 |
| O14 retry does not show loading | 1 |
| O16 the text of a write error logged | 1 |
| O17 a 19th refusal | the analyzer error above |

**Faults that SURVIVE (every test passes):**
- **O1:** I removed the `number != _asked` guard in the failure path of `reload()` (reading_view_model.dart L147). An older read that fails after a newer read showed data then replaces that data with "could not be read".
- **O3:** I removed `day.removeListener(_onDay)` from `dispose()` (L184). The test "once disposed: … the day is no longer listened to" (reading_view_model_test.dart L225) still passes: it only sees that no read happens, which the `_disposed` guard gives anyway.
- **O15:** I made `onGenerateInitialRoutes` honour a known initial route. The test (app_navigation_test.dart L85) tries only '/fixture/deep/link'.

**Probes:**
- **P2:** an error on the change stream is uncaught, because the subscription has no `onError` (L123). The test failed with "StateError thrown running a test".
- **P3:** `FakeLevelEditor().level(99)` throws `StateError`. The real editor throws `DiverRowGoneException(level)` (level_editor.dart L422-424).
- **P4:** `pushNamed('/unit', arguments: 'x')` throws a FlutterError at the caller.

### Must be corrected before the merge
None in my lens.

### Should be corrected, can come later
- **S1. The seam of the deletions** (wave 4, plus the doc comment of `DiverDeletions` now).
  - The scheduler rethrows an error of the phone that comes after the deletion was kept (cell_reminders.dart L160-163: "An error of the phone while it cancels goes on too, the deletion kept").
  - Through `runWrite` that becomes `WriteFailed`, and the diver reads "The change could not be saved." for a deletion that was saved.
  - Fix: `DiverDeletions` should say that a call returns normally once the deletion is kept. The wave-4 implementation then logs the cancel error by its type and does not throw it.
- **S2. "Keeps no number across a deletion" is not true of the base view model** (task I).
  - Its doc (reading_view_model.dart L61-64) says a screen keeps no number, but the base cannot enforce it.
  - The `UnitViewModel` example of the hand-off keeps `unitId` and reads `unit(unitId)` on every signal. Since numbers are given again (P8), it can come to show a new unit under the old number.
  - Fix for task I: the view model of a unit or a cell stops reading for good once a read gives null (gone). Either make the base doc say this is the subclass's job, or add a "gone" latch to the base.
- **S3. Fake `level()` of a missing level throws `StateError`, not `DiverRowGoneException`** (fake_repositories.dart L257-260; probe P3). This is before H.
  - H's tests of a gone level would see a failed read instead of "gone".
  - Fix: throw `DiverRowGoneException(DiverRowKind.level, id)`.
- **S4. Tests the frame needs** (now or with H and I; one line each):
  - O1: a test where an older read fails after a newer one succeeded.
  - O3: assert that AppDay has no listener left after dispose, for example through a test subclass that counts `addListener` and `removeListener`. The map's section 6 asked for it.
  - O15: add a known route ('/settings') to the deep-link test.
- **S5. A notification open discards a form that holds unsaved input** (wave 4 and task I). `pushNamedAndRemoveUntil` removes the routes without any `PopScope` asking, against D44 (z): "Leaving a form with input that is not saved asks first". Wave 4 must decide how a notification open meets such a form.

### Remarks
- **R1. Signals are not merged.**
  - A burst of N signals runs N full reads (`unitsToday` judges every cell each time). Signals that keep arriving before each read ends keep the screen on Loading (P1b).
  - No source of such a stream is known today, so I only recommend: while a read runs, mark the view model "dirty" and run one read when it ends.
- **R2. The change subscription has no `onError` (P2).** The real stream only ever adds events today. Add `onError` that sets the failure, or ignore the error, so that an error on the stream cannot become an uncaught one.
- **R3. Hand-off example for task I.** `CellAgeWarnings(age: detail.age!, …)` throws on a removed cell, whose `CellDetail.age` is null (units_repository.dart L338-341). Guard it with `detail.cell.installed`.
- **R4. A route with wrong arguments throws at the caller (P4).** The doc says "so that the `Navigator` reports it". An `onUnknownRoute` would make it harmless in release. `ScreenCase` has no `clock`, so H and I cases that show dates run on the real day; add one.
- **R5. Other fake differences.**
  - `FakeLevelEditor.changes()` is not filtered to the levels area, while the real one is (level_editor.dart L388-389).
  - `recordedChecklistsBefore` is a read but is counted in `calls` as a write.
- **R6. AppDay and a change of time zone in the foreground.** A change of zone or clock while the application stays in the foreground is not seen until the next timer or resume. On Android, changing the zone by hand leaves the application. Travel with automatic time zone does not, so the day can be off by up to one timer period.

### Questions for Arnaud
None.

**Verdict: merge.**
