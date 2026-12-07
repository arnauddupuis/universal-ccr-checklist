# The frame of the screens, for tasks H and I (M4, wave 3)

Put together by the main session on 2026-12-07 from four texts, in the order they were written. **A later part replaces the lines of an earlier one that it names; part 4 is the last word, written by a reviewer against the code as it stands on `main` after the merge of task G. The code wins over all of it:** where they differ, say so in your report.

- Part 1: the section "For tasks H and I" of the report of the author of the frame ([wave-3-report-g-frame-and-home.md](wave-3-report-g-frame-and-home.md)).
- Part 2: what the correction round changed in it ([wave-3-correction-report-g-frame-and-home.md](wave-3-correction-report-g-frame-and-home.md); decision D51).
- Part 3: what the last small round changed in it ([wave-3-last-round-report-g.md](wave-3-last-round-report-g.md); decision D53).
- Part 4: the lines as the code stands, by the reviewer of the last round ([wave-3-last-round-review-g-frame.md](wave-3-last-round-review-g-frame.md)).

Four points of that last review are rules for H and I (they are in the briefs too): a screen gives `ScreenBar`, never `AppBar`; titles stay short (nothing limits the height of the bar yet); a view model of ONE row extends `RowReadingViewModel`, never `ReadingViewModel`; each row view model has the test "after gone, a signal and a new row with the same number show nothing new".

---

## Part 1. The author of the frame

**Routes** (`lib/navigation`):
- `HomeRoutes.home = '/'`, no arguments.
- `SettingsRoutes.settings = '/settings'`, no arguments. H owns `routes/settings_routes.dart`.
- `UnitsRoutes.newUnit = '/units/new'`, no arguments, and `UnitsRoutes.unit = '/unit'`, which takes a `UnitRoute`. I owns `routes/units_routes.dart`.
- To add a route:
  ```dart
  static const String cell = '/cell';
  // in screens:
  cell: AppScreen<CellRoute>((context, route) => CellScreen(cellId: route.cellId)),
  ```
  A route that takes no arguments is written `AppScreen<Null>((context, _) => …)`.
- Argument classes in `route_arguments.dart`: `UnitRoute(unitId)`, `CellRoute(cellId)`, `PositionRoute(unitId, position)` (a new cell or a change of cell), `LevelsRoute({levelId})`.
- Wrong arguments give no route. A name given by two files throws when the table is first used.
- Helpers in `AppNavigation`: `openSettings(context)`, `openNewUnit(context)`, `openUnit(context, unitId)`. Add your own helpers in your route file, and never write a route name in a screen.
- After creating a unit, I can use `Navigator.of(context).pushReplacementNamed(UnitsRoutes.unit, arguments: UnitRoute(id))`.

**Providers** (`context.read`): `AppLog`, `SettingsRepository`, `ShellSettings` (watch it), `DisclaimerViewModel`, `ApplicationData`, `DiverData` (units, diverSettings, levelEditor), `AppDay` (`today`, a ChangeNotifier), `AppNavigator`, `DiverDeletions`, `HomeViewModel`. There is no `CellRulesData`.

**The base of a view model:**
```dart
class UnitViewModel extends ReadingViewModel<UnitDetail?> {
  UnitViewModel({required this.diver, required this.unitId, required super.day, required super.log});
  final DiverData diver; final int unitId;
  @override String get readFailure => 'The unit could not be read';
  @override Future<Stream<DataChange>> changes() async => (await diver.units()).changes();
  @override bool concerns(DataChange c) => c.areas.any({DataArea.units, DataArea.cells, DataArea.levels}.contains);
  @override Future<UnitDetail?> read(CalendarDate today) async => (await diver.units()).unit(unitId, today);
}
```
- Create it in the route builder: `ChangeNotifierProvider(create: (c) { final m = UnitViewModel(…, day: c.read<AppDay>(), log: c.read<AppLog>()); unawaited(m.start()); return m; }, child: …)`.
- Members: `state`, `reading`, `reload()`, `retry()`.
- Draw the body with:
  ```dart
  ReadingBody<UnitDetail?>(state: m.state, loading: …, readFailed: …, onRetry: () => unawaited(m.retry()), ready: (c, data) => …)
  ```
- Read again on the change signal and keep no number across a deletion (D48 (d)). A null from `unit()` means the unit is gone: say `goneText(texts, DiverRowKind.unit)`.

**Writes:**
```dart
final o = await runWrite(() async => (await diver.units()).addUnit(…), log: log, failure: 'A unit could not be created');
switch (o) { WriteDone(:final value) => …, WriteRefused(:final refusal) => refusalText(texts, refusal), WriteGone(:final kind) => goneText(texts, kind), WriteFailed() => texts.commonWriteFailed }
```

**Shared widgets and functions:**
- `CellAgeWarnings(age: detail.age!, dates: detail.dates, mode: CellAgeMode.cell)` for the screen of a cell. On the screen of a unit, use `mode: CellAgeMode.home` (D44 (x)). `CellAgeWarnings.showsAnything(age, mode)` says whether a cell has anything to show.
- `NoticeBox(text: …, style: levelStyle(context, level))`: a box in the colours of a level. Without `style` it is neutral, which is the style for a refusal (D44 (ad)). Pass `action: TextButton(…)` for a button under the text.
- `levelWord(texts, level)` gives the word of a level.
- `const DraftNotice(key: Key('unitDraftNotice'))` is TX8, for the screens of a unit and of a cell (PLAT-21 for I).
- `inLanguage(context, localizedText, defaultLanguageOrNull)`.
- `translationNoticeLanguages` and `saysTranslationNotChecked(code)` serve H's line under each language. The text key is `translationNotice`.
- `ReadFailedView(text:, onRetry:)`.
- `DataFailureView` stays in `lib/ui/home`.
- Texts H and I can reuse: `commonTryAgain`, `commonWriteFailed`, `commonGone*`, `refusal*`, `warningLevel*`, `homeDefaultUnit`, `homeCellLine`, `homeCellNotEntered`, `homeCellTypeNotShipped`, `homeNameNotDecided`, `homeModelNotReadable`.

**The seam of the deletions:** `DiverDeletions` in `lib/ui/common/diver_deletions.dart`.
- Task I deletes only through it:
  ```dart
  await runWrite(() => context.read<DiverDeletions>().deleteUnit(unitId), log: …, failure: …)
  ```
  and the same with `deleteCell(cellId)`. With `deleteCell`, call `refusalText(…, deletingACell: true)`.
- Never call `UnitsRepository.deleteUnit` or `deleteCell` from a screen.
- Wave 4 replaces `RepositoryDeletions` in `lib/app.dart` with one that calls `scheduler.deleteUnit(unitId, () async => (await diver.units()).deleteUnit(unitId))`.

**The fakes in `test/support`:**
- In `fake_repositories.dart`, exported by `app_fixtures.dart`: `FakeUnitsRepository`, `FakeDiverSettingsRepository` and `FakeLevelEditor`.
  - Shared members: `calls`, `readFailure`, `writeFailure`, `holdReads`, `reads`, `emit(DataChange)`, `hasListener`.
  - Data fields: `home`, `archived`, `units`, `cells`, `cellTypes`, `daysAsked`, `nextId`, `view`, `all`, `shipped`, `partLimits`.
- `FixedApplicationData(catalogue:, units:, diverSettings:, levelEditor:, failure:)` exposes `units_`, `diverSettings_` and `levelEditor_`.
- `startApp(tester, store, {log, locale, data, clock, settle})`.
- `home_fixtures.dart` builds invented units, cells, warnings and dates: `fixtureUnit`, `fixtureCell`, `fixtureWarning`, `fixtureDates`, `fixtureBothDates`, `fixtureUnitToday`, `fixtureHomeUnits`.
- On real data: `startOnData(tester, location, files, clock:)` and `settleOnData(tester, until:)` in `test/startup/start_up_data_test.dart`. `home_cells_test.dart` shows the pattern of waiting until `!viewModel.reading`.

**The .arb anchors:** H inserts directly after `@settingsTitle`, I directly after `@unitTitle`, with the prefixes of D44 (a). `test/l10n/arb_keys_test.dart` refuses a key written twice.

**The screen cases:** H fills `settingsCases` in `test/ui/screen_cases/settings_cases.dart`, and I fills `unitsCases` in `units_cases.dart`. Each case is a `ScreenCase(name, screen, data, store?, open?, settle?)`; `screens_test.dart` runs them all.

**Also for I:** the date field should get `latest: context.read<AppDay>().today` (D43 (s)).

---

## Part 2. What the correction round changed

Each line below replaces or adds the line named.

- **Replaces "Members: `state`, `reading`, `reload()`, `retry()`.":** "Members: `state`, `reading`, `reload()`, `retry()`, and `isGone(T data)` (false by default). The changes that arrive while a read runs give one more read when it ends; a new day starts a read at once and drops the read of the day before; an error on the change signal is a failed read and `retry()` subscribes again."
- **Replaces "Read again on the change signal and keep no number across a deletion (D48 (d)). A null from `unit()` means the unit is gone: say `goneText(texts, DiverRowKind.unit)`.":** "A view model of one row overrides `isGone`, for example `@override bool isGone(UnitDetail? d) => d == null;` (for the level editor, catch `DiverRowGoneException` in `read` and return a value that `isGone` recognises). Once a read says gone, the base shows `ScreenGone` and reads nothing more, also when a new row takes the same number (D48 (d), D51 (h)). Give `ReadingBody(..., gone: goneText(texts, DiverRowKind.unit))`; it draws `GoneView`, with no button."
- **Replaces the `CellAgeWarnings(age: detail.age!, …)` line:** "`CellAgeWarnings(age: age, dates: detail.dates, mode: CellAgeMode.cell)` for the screen of a cell, only when `detail.age` is not null (a removed cell has none). On the screen of a unit, draw the positions with `UnitPositions(positions: detail.today.positions)`, the part the home card uses (D44 (x)); `UnitPositions.lines(context, positions)` and `CellAgeWarnings(...).lines(texts)` give what a screen reader reads, in order, if a screen needs one label."
- **Replaces "Never call `UnitsRepository.deleteUnit` or `deleteCell` from a screen.":** "Never call `UnitsRepository.deleteUnit` or `deleteCell` from a screen, nor tear them off, nor write `#deleteUnit` or `#deleteCell`: the wall test refuses it in every screen but `lib/ui/common/diver_deletions.dart`. A call of the seam returns normally once the deletion is kept: show "could not be saved" only for `WriteFailed`."
- **Replaces "Wave 4 replaces `RepositoryDeletions` …":** "Wave 4 replaces `RepositoryDeletions` in `lib/app.dart` with one whose `deleteUnit` is `runDeletion(through: (delete) => scheduler.deleteUnit(unitId, delete), delete: () async => (await diver.units()).deleteUnit(unitId), log: log, afterKept: '<a fixed sentence>')`, and the same for `deleteCell`: an error of the phone after the deletion is logged by its type and never thrown (D51 (k))."
- **Added after "Wrong arguments give no route.":** "`MaterialApp.onUnknownRoute` (`AppNavigation.onUnknownRoute`) shows the home screen for an unknown name or wrong arguments: no exception at the caller."
- **Replaces "Shared members: `calls`, `readFailure`, …":** "Shared members: `calls` (writes only), `readFailure`, `writeFailure`, `holdReads`, `reads`, `emit(DataChange)`, `hasListener`. `FakeLevelEditor.level` of a missing level throws `DiverRowGoneException(DiverRowKind.level, id)`, and its `changes()` gives the changes of the levels only, as the editor does. `FakeUnitsRepository.recordedChecklistsBefore` is a read that gives `recordedBefore`."
- **Replaces "**The screen cases:** …":** "**The screen cases:** H fills `settingsCases` in `test/ui/screen_cases/settings_cases.dart`, and I fills `unitsCases` in `units_cases.dart`, replacing the cases of the stubs. Each case is a `ScreenCase(name, screen, data, store?, open?, settle?, clock?, phoneLanguage?)`; `clock` defaults to the fixture day `screenCaseNow`. `screens_test.dart` runs them all: in the four themes in a view tall enough for the whole screen, and at 200% with no text cut. A test fails when a screen of a route file is in no case; a new argument class must be added to `_sampleArguments` there."
- **Added to "Texts H and I can reuse":** `homeOpenUnit`.

---

## Part 3. What the last small round changed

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

---

## Part 4. The lines as the code stands (the last word)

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
