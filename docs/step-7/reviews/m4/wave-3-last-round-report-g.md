## Task G, last small round (decision D53): report

All ten corrections are done. `tools/check.sh` exits 0 on the last commit, and the tree is clean.

### Where
- **Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_725792d9-b37-1
- **Branch:** worktree-wf_725792d9-b37-1. Before any change, `git rev-parse --show-toplevel` gave the worktree, `git branch --show-current` gave the branch, and `git merge-base --is-ancestor main HEAD` gave 0.
- **Started from:** c2c9231
- **Commits** (new commits only: no amend, no merge, no push):
  - a1e2233: the wall, corrections 1 to 5; the reading base, corrections 6 and 7.
  - 31d67cb: the shared bar and the home title (9), the unknown route (8), the card label checked against what the card draws (10).
  - 3eb0a72: a change signal that closes is logged as a warning, not an error (a follow-up to 6, explained below).
- **End commit:** 3eb0a726aec3bb53a438d638bab6848376947b91
- **`git status --short`:** empty.

### tools/check.sh on 3eb0a72
- `test report: 116 suites, 1 skipped test(s), 1 allowed`
- `coverage: 9263 of 9495 lines = 97.56% (minimum 85%), 110 files under lib/, 8 excluded`
- The integration tests ran on the Linux target: `00:28 +4: ... durable_saving_test.dart: (tearDownAll)`, then `All tests passed!`, then `PASS`.
- `real 2m7,829s`, exit 0.
- Log: /tmp/claude-1000/s/825097398976/scratchpad/m4w3-g-3/check.log

**The first run failed, on 31d67cb.** Two tests of `integration_test/disclaimer_test.dart` failed on `Expected: not contains ' ERROR '`. The log held `ERROR The home screen could not be read error=ChangeSignalClosed`. The test closes the database (`started.data.close()`) while the home screen is still shown. That closes the change signal, which correction 6 now treats as a failure. I did not touch the integration test. Commit 3eb0a72 logs a closed signal as a WARNING instead. The screen still goes to "read failed", as D53 (f) asks.

**`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 10 not proven`, the same as before the round.

### The corrections
How the faults were run: each fault was made in a copy, /tmp/claude-1000/s/825097398976/scratchpad/m4w3-g-3/copy, and the copy's file was restored from memory afterwards.
- Wall faults: script `tools/faults.py`, output `faults-wall.out`.
- Frame faults: script `tools/frame_faults.py`, output `faults-frame.out`.
- Both are in that scratch folder.

**1. A type parameter bounded by itself (WALL M1): done, a1e2233.**
- `Wall._contains` now remembers the type parameters it has already visited.
- The fixture `form-allowed` now holds the reviewer's `T pick<T extends Comparable<T>>(...)` and an `abstract class N<T extends N<T>>`. Both pass with no finding.
- Fault k1 (the memory of visited parameters removed): `failed 2: ['form-allowed', 'no screen imports ...'] STACK OVERFLOW`.
- The reviewer's probe `fbound.dart`, put in the copy's lib/ui: no stack overflow and no finding.

**2. The rest of lib/data is read as screens (WALL S1): done, a1e2233.**
- Every folder of lib/data is now a screen, except `lib/data/db`, `lib/data/repositories` and `lib/data/seeding`.
- A new finding, `importsSeeding`, refuses a screen that imports lib/data/seeding.
- The real files of lib/data/format and lib/data/settings pass as screens, so lib/ needed no change.
- Fixtures: `form-seeding`, and `form-data-folder` (a helper in a new folder of lib/data, refused with 6 findings).
- The test listing which files are screens now holds format_model.dart and settings_repository.dart, and says that lib/data/seeding is not a screen.
- Faults:
  - k2a (lib/data a free folder again): `failed 3: ['every file of lib/ is a screen ...', 'form-data-folder', 'no screen imports ...']`.
  - k2b (the seeding import allowed): `failed 1: ['form-seeding']`.
- The reviewer's q1 probe, rerun: its helpers in lib/data/settings/zq_helper.dart and lib/data/zznew/helper.dart are now refused (14 findings). Output: `probes-q.out`.

**3. Only lib/app.dart builds `RepositoryDeletions` (WALL S2): done, a1e2233.**
- A new finding, `buildsDeletions`, refuses a constructor of `RepositoryDeletions` called or torn off in any screen other than lib/app.dart.
- It catches the call, `RepositoryDeletions.new`, and `.new(data)`.
- Fixture `form-builds-deletions`. The P4 copy of app.dart, which is not lib/app.dart, now also expects `11 buildsDeletions RepositoryDeletions`.
- Faults:
  - k3a (the check off): `failed 2: ['form-builds-deletions', 'p4']`.
  - k3b (only the form with a constructor name seen): `failed 1: ['form-builds-deletions']`.
  - k3c (lib/app.dart not exempt): the lib test fails.
- Probe q1: `lib/ui/zq/q1.dart:15: buildsDeletions: RepositoryDeletions`.

**4. Fixtures for r1, r9 and r12, and `call` on a typed function (WALL S4, S5): done, a1e2233.**
- `form-dynamic` gains `d == 1;`, `d != 1;` and `fn.call;` on a parameter of type `Function`, which stays refused.
- `form-gives` gains `class _Base { LocalDatabase? get inherited => null; } class Child extends _Base {}`, which gives `0 givesLayer Child.inherited: LocalDatabase`.
- The lib test now asserts that the screens it reads include lib/app.dart, lib/core, lib/rules, lib/data/format, lib/data/settings, lib/navigation and lib/ui.
- `call` torn off a value of a function type is now allowed (`_isCallOfFunction`). `form-allowed` holds `g.call` and `[g].first.call`.
- Faults:
  - r1: `failed 1: ['form-dynamic']`.
  - r9: `failed 1: ['form-gives']`.
  - r12: `failed 1: ['no screen imports ...']`.
  - k4 (`call` refused again): `failed 2: ['form-allowed', ...]`.
  - k4b (`call` allowed on `Function` too): `failed 1: ['form-dynamic']`.

**5. database.md, the paragraph of the wall (WALL S2, S3): done, a1e2233.**
- **What the test holds now:**
  - which files are screens;
  - the import of the seeding refused;
  - `==` on `dynamic` refused, and `call` on a typed function allowed;
  - write typed `onError` parameters;
  - a self-bounded type parameter is read once;
  - only lib/app.dart builds `RepositoryDeletions`;
  - the new fixtures, and the r12 assertion.
- **The gaps that stay, as named there:**
  - a helper or an extension in lib/data/repositories or lib/startup/application_data.dart that deletes;
  - a closure over the layer or over a deletion, built by code that is not a screen and handed to a screen;
  - a `DiverDeletions` built by the start-up.
- **"How wave 4 wires the scheduler, with no exception in the wall":**
  - The start-up builds a class of lib/startup that implements `DiverDeletions` and hands it to `UniversalCcrChecklistApp`.
  - Each call is `runDeletion(through: (delete) => scheduler.deleteUnit(unitId, delete), delete: () async => (await data.units()).deleteUnit(unitId), log: ..., afterKept: ...)`, and the same with `deleteCell`.
  - lib/app.dart imports nothing of lib/reminders. The old sentence about a named exception is removed.
- **The probe, in the copy:**
  - A `SchedulerDeletions` in lib/startup, built on `CellReminderScheduler`, `runDeletion` and `DatabaseApplicationData`.
  - A `DiverDeletions? deletions` parameter added to the app; start_up.dart passes the object.
  - `flutter analyze lib`: no issues. The lib test of the wall passes. Only the line count of the P4 copy moved, because the probe changed app.dart.
  - Files: `probe-wave4/` in the scratch folder.
- **What the start-up must hand over:** that one `DiverDeletions` object.
- The comment of lib/ui/common/diver_deletions.dart and the provider list in lib/app.dart now say the same.

**6. Reading after a failed or closed change signal (FRAME must 1, should 3): done, a1e2233 and 3eb0a72.**
- After the change signal fails or closes, the next new day calls `start()`: it subscribes again before it reads.
- `onDone` is now handled like `onError`, with the exception `ChangeSignalClosed`, logged as a warning (3eb0a72, above).
- Tests in test/ui/common/reading_view_model_test.dart:
  - an error, then a new day, then a change gives a read (P9);
  - a closing signal gives a failed read and one warning, and "Try again" subscribes again (P12).
- Faults:
  - f6a (a new day only reads again): `failed 1`, the P9 test.
  - f6b (no `onDone`): `failed 1`, the P12 test.
- The reviewer's probes, adapted, now give:
  - `P9 ... after the new day: Ready(v2 (new day)); a change after that started a read: true; subscribed 2 time(s); hasListener true`;
  - `P12 after the stream closed: ScreenReadFailed<Never>`.
  - Output: `probe-vm.out`.

**7. A base for the view model of one row (FRAME should 2): done, a1e2233.**
- `RowReadingViewModel<T> extends ReadingViewModel<T>`, in lib/ui/common/reading_view_model.dart, declares `bool isGone(T data);` as abstract.
- `ReadingViewModel`, the base for lists, no longer has `isGone`: the base uses a library-private `_goneIn`.
- The tests' `_RowProbe` now extends the new base. The existing tests of gone still pass: after "gone", a change, a new day, "Try again", `reload` and `start` read nothing, also when a new row takes the same number.
- Fixture `row-gone-required`, in the wall fixtures: a row view model with no `isGone` must be refused by the analyzer.
- Fault f7 (a default `isGone => false`): `failed 1: row-gone-required`.
- Probe P11, adapted: the row view model gives `ScreenGone<Never>, reads 1, hasListener false`. A view model of a list cannot say gone, by design.

**8. A log line for an unknown route (FRAME should 4): done, 31d67cb.**
- `AppNavigation.onUnknownRoute` shows the home screen through a small widget. When first built, it logs ONE warning: the fixed `AppNavigation.unknownRouteWarning`, then `loggedRouteName(name)`.
- `loggedRouteName` keeps a name of the route files as it is. Any other character becomes `_`, and a name longer than 80 characters is cut. The arguments are never logged.
- Tests in test/navigation/app_navigation_test.dart:
  - one warning for each of four wrong routes, with no fields and no error;
  - no second line when the route is built again;
  - the clean-up of a name.
- Faults:
  - f8a (no log): `failed 1`.
  - f8b (the arguments logged): `failed 1`.

**9. One shared bar for every screen (FRAME must 2): done, 31d67cb.**
- `ScreenBar`, in lib/ui/common/screen_bar.dart:
  - the title wraps with no line limit;
  - the bar is as tall as its laid-out title, at least `kToolbarHeight`, so its height follows `MediaQuery.textScalerOf`;
  - the back button follows the route, the title is a header that names the route, and it takes the colours of the surface.
- The `Scaffold` holds an app bar within its preferred size, so `preferredSize` asks for 4096 and the bar takes only what its title needs.
- It is used by the home screen, the three stubs, and the disclaimer, which keeps the full name.
- The home title is now `homeTitle` = "CCR Checklist" in all five .arb files, a draft.
- test/ui/screens_test.dart no longer leaves the bar out of the cut-text check. The check also refuses a text laid out in less height than its lines need.
- New test/ui/common/screen_bar_test.dart:
  - PLAT-25 beside the quote: REQUIREMENTS.md, "Name": "The name under the icon is "CCR Checklist"." (PLAT-24 for the full name);
  - in the five languages at 200% on a 360 dp phone, the titles of the disclaimer, the home screen and the creation of a unit are whole and inside their bar, above the body;
  - the bar is exactly `kToolbarHeight` at 100% and taller at 200%;
  - a long fixture title wraps on 4 lines or more.
- Faults:
  - f9a (`maxLines: 1` with an ellipsis, "a title cut"): `failed 58`, screens_test and screen_bar_test.
  - f9b (the bar capped at `kToolbarHeight`): `failed 62`.
  - f9c (the home screen back on `AppBar`): `failed 35`, the 200% cases of screens_test.
  - f9d (the home title back to the full name): `failed 5`.
- The reviewer's bar probe, adapted to `ScreenBar`: `cut=false` for all five titles, each with its height equal to what it needs:
  - "Universal CCR Checklist": 5 lines;
  - "CCR Checklist": 3 lines;
  - "Add a unit": 2 lines;
  - "Ajouter un recycleur": 4 lines;
  - "Rebreather hinzufügen": 4 lines.
  - The fonts of the tests draw every letter as a square, hence more lines than on a phone. Output: `probe-bar.out`.
- **Where "Universal CCR Checklist" still appears** (unchanged):
  - `applicationName` in lib/app.dart:21;
  - `onGenerateTitle`, the title for the system, in lib/app.dart:180;
  - the disclaimer bar, lib/ui/disclaimer/disclaimer_screen.dart:39;
  - the key `applicationName` of the five .arb files and the generated lib/l10n files.

**10. The card label against what the card draws (FRAME should 1): done, 31d67cb.**
- New tests in test/ui/home/home_screen_test.dart, in en, fr, es, de and pl, on `fixtureLongHomeUnits()`.
- For each card, the label of its `InkWell` must equal its Text widgets joined with `\n`, in the order drawn: by top, then by start.
- The reviewer's fault N1, rebuilt: `failed 5`, one per language.
- The reviewer's card probe, rerun: `same=true` 20 times, `same=false` 0 times.

### Decisions taken
- The disclaimer uses the shared bar with the full name. D53 says "the bar of every screen"; the brief's "change nothing there" is read as the name, which is kept.
- `ScreenBar` is drawn without `AppBar`, and asks the `Scaffold` for a large `preferredSize`. `AppBar` has a fixed toolbar height and holds its title on one line.
- `RowReadingViewModel` is a subclass, and the list base loses its public `isGone`. A row view model that wrongly extends the list base still cannot be refused by the analyzer; its brief must say to use the row base.
- A closed change signal is logged as a warning, because closing the database is not a failure.
- The fixture that requires `isGone` sits among the wall fixtures, the only test that runs the analyzer with overlays.
- The unknown route logs the name after cleaning it, since a name can come from outside the application.
- The new finding kinds are `importsSeeding` and `buildsDeletions`.

### Changes for "For tasks H and I" (wave-3-report-g-frame-and-home.md), whole lines
- **Replaces the `class UnitViewModel extends ReadingViewModel<UnitDetail?> {` block:**
  "A view model of ONE row (a unit, a cell, a level) extends `RowReadingViewModel<T>` (lib/ui/common/reading_view_model.dart), where `bool isGone(T data)` is abstract and must be written. A view model of a list extends `ReadingViewModel<T>`, which has no `isGone`:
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
  The cell: `isGone(CellDetail? d) => d == null`. The editor of one level: catch `DiverRowGoneException` in `read` and return a value that `isGone` recognises. Never write a row view model on `ReadingViewModel`: no test can refuse it."
- **Replaces the "Members: ..." line:**
  "Members: `state`, `reading`, `reload()`, `retry()`. The changes that arrive while a read runs give one more read when it ends. A new day starts a read at once and drops the read of the day before. An error on the change signal is a failed read (an error in the log), and so is a signal that closes (a warning). `retry()` or the next new day subscribes again before it reads."
- **Replaces the line on gone:**
  "Once `isGone` says gone, the base shows `ScreenGone` and reads nothing more, also when a new row takes the same number (D48 (d)). Give `ReadingBody(..., gone: goneText(texts, DiverRowKind.unit))`. Each row view model has a test: after gone, a signal and a new row with the same number show nothing new."
- **Replaces "Wrong arguments give no route." and the line added after it:**
  "`onGenerateRoute` gives no route for an unknown name or wrong arguments. `MaterialApp` then asks `AppNavigation.onUnknownRoute`, which shows the home screen with no exception and logs ONE warning: `AppNavigation.unknownRouteWarning` and the name of the route, never its arguments. Check in your own tests that each helper opens YOUR screen and logs no warning."
- **Added, the bar of a screen:**
  "Every screen gives `appBar: ScreenBar(title: ..., titleKey: const Key('...'), actions: [...])` (lib/ui/common/screen_bar.dart), never `AppBar`. Its title wraps and the bar grows with the text. The back button comes by itself when the route can be left. screens_test.dart checks the bar's title like any text: a cut title fails at 200%."
- **Replaces "Wave 4 replaces `RepositoryDeletions` ...":**
  "Only lib/app.dart builds `RepositoryDeletions`: the wall refuses its constructor in any other screen. Wave 4 builds the deletions through the scheduler in the start-up (lib/startup, not a screen), each call `runDeletion(through: (delete) => scheduler.deleteUnit(unitId, delete), delete: () async => (await data.units()).deleteUnit(unitId), log: log, afterKept: '<a fixed sentence>')`, and the same for `deleteCell`. It hands that object to `UniversalCcrChecklistApp` as a `DiverDeletions`. lib/app.dart imports nothing of lib/reminders (docs/step-7/database.md, "How wave 4 wires the scheduler")."
- **Added, the wall:**
  "lib/data/format, lib/data/settings and any new folder of lib/data are screens for the wall. Type every callback parameter (`(Object error, StackTrace stackTrace)`). `call` torn off a typed function is allowed."
- **Added to "Texts H and I can reuse":** `homeTitle` is the home screen's only; do not reuse it.

### What I did not do
- No change to lib/data, lib/rules, lib/reminders, lib/startup, integration_test, tools/ or pubspec.
- The real wave-4 wiring is not done: the probe stays in the scratch folder.
- The report file wave-3-report-g-frame-and-home.md is not edited: the lines are above.
- The four translations of `homeTitle` are the name, unchanged. Like every other text, they are drafts.
- No device and no Android build was started.
- **Scratch:** /tmp/claude-1000/s/825097398976/scratchpad/m4w3-g-3 holds 58 MB: the copy (its build and .dart_tool folders deleted), the two fault scripts with their outputs, the probes, and the check log. Nothing else under /tmp was written.
- **Changes needed in shared files:** none.

### Questions for Arnaud
None.
