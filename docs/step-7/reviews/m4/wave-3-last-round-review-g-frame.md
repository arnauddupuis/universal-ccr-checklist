## Review of task G's last small round (M4, wave 3): the frame and the home screen

**Verdict: merge.** All six corrections are closed and nothing must be fixed before the merge. Five points can come later, three of them in the briefs of H and I.

### 1. What I reviewed
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-gc-frame. `rev-parse --show-toplevel` gives that folder and `HEAD` gives b0131193fbc4f7f8e9e81cf1ac22f7b8ba9e6095.
- **Diff read:** `git diff c2c9231 3eb0a72` (commits a1e2233, 31d67cb, 3eb0a72), the frame part only: lib/ui, lib/navigation, lib/app.dart, lib/l10n and their tests. I did not review the wall test, which is the other reviewer's.

### 2. Checks
- **`tools/check.sh`**, run once first in the checkout: exit 0.
  - `test report: 116 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 9264 of 9495 lines = 97.57% (minimum 85%)`
  - integration tests on Linux: `00:30 +4: All tests passed!`, then `PASS`
  - Log: /tmp/claude-1000/s/825097398976/scratchpad/rl-g-frame/check1.out
- **`git status --short`:** empty before the check, after it, and at the end.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 10 not proven`, unchanged.
- **Probes and faults:** run in one copy, /tmp/claude-1000/s/825097398976/scratchpad/rl-g-frame/copy. Its build and .dart_tool folders are deleted; the scratch folder holds 92 MB.
  - Fault script: /tmp/claude-1000/s/825097398976/scratchpad/rl-g-frame/tools/faults.py
  - Its output: /tmp/claude-1000/s/825097398976/scratchpad/rl-g-frame/faults.out
- **Not run:** anything that needs a device (the real Roboto font, TalkBack, Android's largest font). These are for the device pass.

### 3. The corrections
- **Must 1, a new day after an error on the change signal: closed.**
  - Probe P9 now prints: `after error: ScreenReadFailed; after the new day: Ready(v2 (new day)); a change after that started a read: true; subscribed 2 time(s); hasListener true`.
  - The test catches it: X11 (a new day only reads again, the old code) fails the P9 test. C4c (no `onError`) fails the P2 and P9 tests.
- **Must 2, one shared bar: closed.**
  - My probe ran at 200% on a phone 360x640, in the 5 languages and the 4 themes, on the disclaimer, the home screen and the three stubs: `cut=false` for every title.
  - Bar heights at 200%, measured with the test font (each letter is a square, so real text takes fewer lines):

    | Screen | Bar height | Left of the 640 dp screen |
    |---|---|---|
    | Disclaimer | 240 dp (4 lines) | 400 dp |
    | Home | 184 dp (3 lines) | 456 dp |
    | Stubs | 72 to 240 dp (French new unit is the tallest) | 568 to 400 dp |

  - At 100% the bar is 56 dp (`kToolbarHeight`) for a short title. With the test font, the home and disclaimer bars are 72 dp (2 lines), and so are de settings and de/es/fr/pl new unit.
  - Faults:
    - X3 (bar capped at 2x `kToolbarHeight`): 58 tests fail.
    - X9 (`maxLines: 2` with an ellipsis): 51 tests fail.
    - X7 (the disclaimer shows `homeTitle`): 22 tests fail.
    - A title made far too long in a copy (30 times "Settings") fails screens_test with `"Settings…" is cut in height`.
  - Where "Universal CCR Checklist" still appears: `applicationName` (lib/app.dart:21), `onGenerateTitle` (lib/app.dart:180), the disclaimer bar (lib/ui/disclaimer/disclaimer_screen.dart:39), and the generated l10n files. Nothing else lost it.
  - `homeTitle` is "CCR Checklist" in all five .arb files, each marked "Draft, not validated by Arnaud". AndroidManifest.xml:8 already has `android:label="CCR Checklist"`.
- **Should 1, the card label against what the card draws: closed.** N1 fails 5 tests, one per language.
- **Should 2, a base for one row: closed.**
  - A `RowReadingViewModel` subclass with no `isGone` does not compile. `dart analyze` gives `Missing concrete implementation of 'RowReadingViewModel.isGone' … non_abstract_class_inherits_abstract_member`.
  - P11b, after gone: a signal, `reload`, `start` and a new row under the same number give `ScreenGone`, reads 1.
  - X8 (the row base no longer asks `isGone`) fails 3 tests.
- **Should 3, a change stream that closes: closed.** P12 prints `ScreenReadFailed`. X1 (logged as an error) fails the P12 test.
- **Should 4, the unknown route: closed.**
  - The warning is fixed text plus the cleaned name, never the arguments. The home screen is shown.
  - N8 (the settings shown instead), X6 (logged at each build), X10 (name not cleaned) and C5d each fail a test.
- **The earlier faults on lines of this round all fail a test:** M1, M3, M4, O1, O3, O4, O7, O12, O14, C4a to C4e, C5d, C6, N1, N5, N6, N7, N8, N9.
  - M2 was not rerun: its pattern no longer exists.
- **Point 1, the closed signal.** No diver sees "could not be read" because of it today:
  - The signal closes only when the database is closed (lib/data/db/drift_local_database.dart:1877-1882).
  - `ApplicationData.close()` is called by nothing in lib/. Only integration_test/disclaimer_test.dart:146 and durable_saving_test.dart:341 call it.
  - Nothing closes the database when Android sends the app to the background or brings it back. On resume, lib/core/dates/app_day.dart:55 only checks the day.
  - So "warning" hides nothing today.
  - The integration test still asserts `isNot(contains(' ERROR '))` and was not touched. 3eb0a72 changed only the level, and the unit test now asserts `log.errors` is empty and `entries.single.level == warning` with `ChangeSignalClosed`. That is precise, not weaker.

### Must be corrected before the merge
None.

### Should be corrected, can come later
1. **The bar title's screen-reader roles are untested.** It should be a header that names the route, as `AppBar` made it. X4 (removing `header: true` and `namesRoute: true` in lib/ui/common/screen_bar.dart) passes every test. Add to test/ui/common/screen_bar_test.dart: `isSemantics(label: title, isHeader: true, namesRoute: true)`. Now or task H.
2. **H's map still prescribes `AppBar`** (docs/step-7/reviews/m4/wave-3-map-h-settings-and-level-editor.md:170 and :243). The briefs of H and I must say `ScreenBar`. A short title in an `AppBar` passes every test today. Cheap guard: in test/ui/screens_test.dart, expect `find.byType(AppBar)` to find nothing in every case.
3. **Nothing limits the bar's height.** A long title in H or I can take most of a 640 dp screen without failing any test: 6 to 8 words would. Either add a bound to screens_test at 200% (for example, the bar at most half the view), or tell the briefs to keep titles short. Tasks H and I.
4. **A row view model can still be written on `ReadingViewModel`, and it compiles.** The briefs must require `RowReadingViewModel`, and one test per row view model: "after gone, a signal and a new row with the same number show nothing new". Tasks H and I.
5. **For the other reviewer (the wall):** the fixture `row-gone-required` (screens_reach_the_repositories_fixtures.dart:1744) checks only that the analysis reports some problem, not `non_abstract_class_inherits_abstract_member`. A broken import in the fixture would also pass it.

### Remarks
- The `@homeTitle` description says it "holds on two lines at the largest text size on a small phone". The tests' font gives 3 lines, so this is a guess about Roboto. Check it in the device pass, together with whether "CCR Checklist" fits one line at 100%.
- `ScreenBar.preferredSize` is 4096, so `Scaffold.of(context).appBarMaxHeight` is 4096 plus the top padding. Nothing in material_ui reads it beyond the getter, but H and I must not use it.
- If a later milestone closes or replaces the database while screens are shown (an import, a restore), those screens go to "could not be read" with only a warning. That milestone must reopen the data or rebuild the screens.
- No `DiverDeletions` parameter exists on `UniversalCcrChecklistApp` yet. Wave 4 adds it.

### Questions for Arnaud
None.

### Lines for "For tasks H and I" (wave-3-report-g-frame-and-home.md), as the code stands
These replace the section's lines named, together with the correction round's lines and the last review's corrected lines. The bar exception line of the last review is dropped.

- **Replaces the "The base of a view model" code block, "Members: …" and the line on gone:**
  "**A screen of a list** extends `ReadingViewModel<T>` (lib/ui/common/reading_view_model.dart) and writes `readFailure` (a fixed sentence), `changes()`, `concerns(DataChange)` and `read(CalendarDate today)`. It has no `isGone`.
  **A screen of ONE row** (a unit, a cell, a level) extends `RowReadingViewModel<T>`, where `bool isGone(T data)` is abstract and must be written:
  ```dart
  class UnitViewModel extends RowReadingViewModel<UnitDetail?> {
    UnitViewModel({required this.diver, required this.unitId, required super.day, required super.log});
    final DiverData diver; final int unitId;
    @override String get readFailure => 'The unit could not be read';
    @override Future<Stream<DataChange>> changes() async => (await diver.units()).changes();
    @override bool concerns(DataChange c) => c.areas.any({DataArea.units, DataArea.cells, DataArea.levels}.contains);
    @override Future<UnitDetail?> read(CalendarDate today) async => (await diver.units()).unit(unitId, today);
    @override bool isGone(UnitDetail? d) => d == null;
  }
  ```
  - The cell: `isGone(CellDetail? d) => d == null`, with `goneText(texts, DiverRowKind.cell)`.
  - The editor of one level: `LevelEditor.level(id)` throws `DiverRowGoneException`. Catch it in `read` and return a value that `isGone` recognises; uncaught, it is a failed read with "Try again".
  - Never write a row view model on `ReadingViewModel`: it compiles, and no test refuses it.
  
  Create it in the route builder and call `unawaited(m.start())` there.
  Members: `state`, `reading`, `start()`, `reload()`, `retry()`.
  - It subscribes before its first read.
  - Changes that arrive while a read runs give one more read when it ends.
  - A new day starts a read at once and drops the read of the day before.
  - `ApplicationDataException` gives `ScreenOpenFailed`, not logged again.
  - An error on the change signal is a failed read, logged as an error with `readFailure`. A signal that closes is a failed read too, logged as a warning with `ChangeSignalClosed`: the database was closed, which today only tests do.
  - `retry()` or the next new day subscribes again before it reads.
  
  Once `isGone` says gone, the base shows `ScreenGone` and reads nothing more (signal, day, `retry`, `reload`, `start`), also when a new row takes the same number (D48 (d), D53 (h)). Give `ReadingBody(..., gone: goneText(texts, DiverRowKind.unit))`. Each row view model has a test: after gone, a signal and a new row with the same number show nothing new."
- **Added, the bar of a screen:**
  "Every screen gives `appBar: ScreenBar(title: ..., titleKey: const Key('...'), actions: [...])` (lib/ui/common/screen_bar.dart), never `AppBar`.
  - Its title wraps with no line limit, and the bar is as tall as its title, at least `kToolbarHeight`.
  - The back button comes by itself when the route can be left (a close button for a full-screen dialog). `back: false` only for a screen shown above every route.
  - Keep titles short: at 200% on a 360 dp phone each line is 56 dp, and nothing yet limits how much of the screen the bar takes.
  - Do not read `Scaffold.of(context).appBarMaxHeight` (4096 here), and do not use `extendBodyBehindAppBar`.
  - screens_test.dart checks the bar title like any text: a cut title fails at 200%.
  - `homeTitle` ("CCR Checklist") belongs to the home screen; do not reuse it."
- **Replaces "Wrong arguments give no route." and the line added after it:**
  "`onGenerateRoute` gives no route for an unknown name or wrong arguments. `MaterialApp` then asks `AppNavigation.onUnknownRoute`, which shows the home screen with no exception and logs ONE warning: `AppNavigation.unknownRouteWarning`, then the cleaned name of the route (`AppNavigation.loggedRouteName`), never its arguments. Check in your own tests that each helper opens YOUR screen and logs no warning."
- **Replaces "Wave 4 replaces `RepositoryDeletions` …":**
  "Only lib/app.dart builds `RepositoryDeletions`; the wall refuses its constructor anywhere else.
  - Wave 4 builds, in lib/startup (not a screen), a class that implements `DiverDeletions`. Each call is `runDeletion(through: (delete) => scheduler.deleteUnit(unitId, delete), delete: () async => (await data.units()).deleteUnit(unitId), log: log, afterKept: '<a fixed sentence>')`, and the same for `deleteCell`.
  - It hands that object to `UniversalCcrChecklistApp` through a `DiverDeletions` parameter that wave 4 adds.
  - lib/app.dart imports nothing of lib/reminders (docs/step-7/database.md, "How wave 4 wires the scheduler").
  - A screen deletes only through `context.read<DiverDeletions>()` inside `runWrite`. A call returns normally once the deletion is kept: show "could not be saved" only for `WriteFailed`."
- **Kept from the correction round:** the fakes line, and "Never call `UnitsRepository.deleteUnit` or `deleteCell` from a screen, nor tear them off …".
- **Replaces the screen cases line:**
  "**The screen cases:** H fills `settingsCases` (test/ui/screen_cases/settings_cases.dart) and I fills `unitsCases` (units_cases.dart), replacing the cases of the stubs.
  - Each case is a `ScreenCase(name, screen, data, store?, open?, settle?, clock?, phoneLanguage?)`; `clock` defaults to `screenCaseNow`.
  - screens_test.dart runs them all: in the four themes in a view tall enough for the whole screen, and at 200% on a 360x640 phone in the five languages, with no text cut, the bar title included.
  - A screen of a route file in no case fails. A new argument class goes into `_sampleArguments`."
- **Added, the wall (the author's line; the other reviewer checks it):** "lib/data/format, lib/data/settings and any new folder of lib/data are screens for the wall. No screen imports lib/data/seeding. Type every callback parameter (`(Object error, StackTrace stackTrace)`). `call` torn off a typed function is allowed."
