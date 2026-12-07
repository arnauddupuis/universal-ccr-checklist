# Wave 3 of M4, part G: the frame of the screens and the home screen

I changed no file. I ran `python3 -I tools/gate.py M4` on `main` (`018d102`), and it printed "32 requirements, 13 not proven". Task E's report says its branch brings this to 12 (CHK-01e). I read the wave-2 code in the three worktrees `wf_44d224c3-b5c-1` (D, `95dcca7`), `-2` (E, `d52f3a5`) and `-3` (F, `ce80116`).

---

## 1. What exists

### 1.1 The code on `main` that the screens build on

**Navigation.** `/home/arnaud/Code/universal-ccr-checklist/lib/navigation/app_navigation.dart`:
- L8-11: `AppRoutes.home = '/'` is the only route.
- L28-30: `AppNavigation.screens` maps a name to a `WidgetBuilder`.
- L34-40: `onGenerateRoute` returns null for an unknown name. It reads no arguments.
- L45-48: the application always starts on home alone.
- L23-25: back is handled by `PopScope`, never `WillPopScope` (R8.15).
- What must stay true: the disclaimer sits above the navigator, "so that no route, however it is pushed, is shown before the disclaimer is accepted" (L16-21; D9).

**Home view model.** `/home/arnaud/Code/universal-ccr-checklist/lib/ui/home/home_view_model.dart` L74-121:
- It has `HomeStatus {loading, ready, failed}`.
- `load()` reads `data.catalogue()` and then `shippedModels()` once.
- An `ApplicationDataException` gives `failed`; it was already logged where it happened. Any other error is logged with the fixed sentence 'The shipped checklists could not be read'.
- `_disposed` guards `notifyListeners`. It listens to nothing.

**Home screen.** `/home/arnaud/Code/universal-ccr-checklist/lib/ui/home/home_screen.dart`:
- L33-58: loading (spinner plus `homeLoading`), failure (`DataFailureView`), empty (`homeEmpty`), and the list of models.
- L67-72: `_inLanguage(context, LocalizedText, fallback)`. This must move to a shared file, because every new screen needs it.
- L117-149: `_DraftNotice`, keyed `Key('draftNotice')`. It uses the style `WarningLevelColours.warning` (D32: orange, "red being kept for critical warnings"), its icon, an accent band of 4 dp on the left, and `bodyLarge` text in `onContainer`.
- L163-177: list rows have `minHeight: sizes.minimumTouchTarget` (`FieldSizes`, R1.1) and are not tappable.

**Theme.**
- `/home/arnaud/Code/universal-ccr-checklist/lib/theme/warning_level_colours.dart` L24-55: `WarningLevelStyle {container, onContainer, accent, icon}` and `WarningLevelColours {info, warning, critical}`. The rules it states:
  - L8-11: "A level is never told by colour alone (rule R2.5) … the caller writes the name of the level next to it."
  - L18-22: "Every warning area draws the [icon], the band or outline in [accent], and the word of the level."
- `lib/theme/palette.dart` L11-13: the scheme is grey, and hue is kept for the warning levels "so that each colour has one meaning (rule R5.28)". A neutral "cannot be judged" must therefore use the grey scheme roles, never a level style.
- `lib/theme/field_sizes.dart`: `minimumTouchTarget` (R1.1) and `touchTargetSpacing` (R1.4, D3).

**Date field.** `/home/arnaud/Code/universal-ccr-checklist/lib/widgets/date_field/date_field.dart` L94-169: `CalendarDateField(value, onChanged, allowEmpty, label, hint, errorMessage, calendarButtonLabel, earliest, latest, …)`. L335 reads `DateTime.now()` directly for the first date the picker opens on. With the clock of section 4.2, part I should give `latest: day.today` (D43 (s)). The `DateTime.now()` at L335 only positions the picker, but a reviewer should know it is there.

**Translations.**
- `lib/l10n/app_{en,fr,es,de,pl}.arb`: 15 keys. Every `@description` starts "Draft, not validated by Arnaud".
- `tools/check.sh` L134-144 runs `gen-l10n`, requires `build/untranslated.json` to be empty, and checks that the five files have the same keys (PLAT-13).
- `test/l10n/translation_drafts_test.dart` checks two things:
  - French: no plain space before a colon, a non-breaking one instead, and the apostrophe `'`.
  - de, es and pl: every description that says "made by the implementing agent" also says "to be reviewed by independent agents".
- `l10n.yaml`: one arb file per language in `lib/l10n`. The generated `app_localizations*.dart` files are not committed.

**Tests.**
- `/home/arnaud/Code/universal-ccr-checklist/test/ui/screens_test.dart`:
  - L37-40: `_screens` has two entries.
  - L67-101: four themes, the four guidelines of R8.9, and `CustomMinimumContrastGuideline` at 4.5 (P14).
  - L103-128: 200% text at 360x640 in the five languages, for the disclaimer and home only.
- `/home/arnaud/Code/universal-ccr-checklist/test/navigation/app_navigation_test.dart`:
  - L12-14: "the home screen is the only screen of the shell". This changes.
  - L32-56: the whole navigator is behind one gate.
  - L58-64: back on home leaves the application.
- `/home/arnaud/Code/universal-ccr-checklist/test/support/app_fixtures.dart`:
  - L94-110: `FixedApplicationData` implements only `ApplicationData`.
  - L115-160: `inventedCatalogue()`.
  - L166-183: `startApp(tester, store, {log, locale, data})`.
- `test/startup/start_up_data_test.dart` L31-68: `startOnData` opens a real temporary database in `runAsync`, then pumps with real delays until the spinner is gone.
- Tests that depend on what home shows today:
  - `test/ui/home/home_screen_test.dart`
  - `test/startup/draft_notice_test.dart` (the notice per model on home, four themes and 200% on the shipped content, the English text equal to TX8)
  - `test/startup/start_up_data_test.dart:70` ("the home screen lists what the shipped files hold")
  - `test/data/seeding/shipped_assets_test.dart:37`
  - `integration_test/disclaimer_test.dart`, which finds `HomeScreen` by type
  - `test/startup/cell_rules_provider_test.dart`

### 1.2 What task D leaves (`wf_44d224c3-b5c-1`, branch `95dcca7`)

**`lib/app.dart` as D leaves it:**
- L102-132: the providers, in order: `AppLog`, `SettingsRepository`, `ChangeNotifierProvider<ShellSettings>` (`..load()`), `DisclaimerViewModel`, `ApplicationData`, then `if (data case final CellRulesData rules) Provider<CellRulesData>`, then `ChangeNotifierProvider<HomeViewModel>(lazy: false, create: (_) => HomeViewModel(data: data, log: log)..load())`.
- L134-156: `MaterialApp` sits in a `Builder` that rebuilds on `themeMode` and `locale` only. `locale` is the test's `locale`, else `ShellSettings.locale`. `builder: (context, navigator) => DisclaimerGate(child: navigator!)`.
- There is no `navigatorKey` and no clock.

**`lib/data/settings/shell_settings.dart`:**
- L53-68: `loaded`, `theme`, `themeMode`, `language`, `locale` (null means the phone), `translationNoticeDismissed`.
- L123-129: `dismissTranslationNotice()` returns `Future<bool>`: false means not kept, but still applied for this run.
- `shell_choices.dart` holds `LanguageChoice.phone` and `.english/.french/.spanish/.german/.polish`.
- D's report: "`ShellSettings` does not notify when the phone changes its own language while the setting is 'the phone'". MaterialApp follows the phone anyway, so the home screen reads `Localizations.localeOf(context)` on each build.
- `docs/step-7/shell-settings.md` L29: "Which languages show the notice on translations is … held beside its text by the settings screen (decision D43 (g))". The home banner needs the same list, so it must live in one shared file (section 7), not in the settings screen.

### 1.3 What task E gives (`wf_44d224c3-b5c-2`, branch `d52f3a5`)

**`lib/startup/application_data.dart` L80-92:** `DiverData { Future<UnitsRepository> units(); Future<DiverSettingsRepository> diverSettings(); Future<LevelEditor> levelEditor(); }`. Each throws `ApplicationDataException` when the database cannot be opened. E's report says what wave 3 adds to `app.dart`: `if (data case final DiverData diver) Provider<DiverData>.value(value: diver)`.

**`lib/data/repositories/units_repository.dart`:**
- L235-249: `HomeUnits(units: List<UnitToday>, defaultUnitId: int?)`. The units are those not archived, by identifier.
- L218-231: `UnitToday(unit: UnitSummary, positions: List<PositionToday>)`. Positions run from 1 to `cellCount`, or further when a cell is installed beyond it.
- L200-214: `PositionToday(position, cells: List<CellToday>)`. It has 0 cells when none is entered (R10). It can have 2 or more only in a file of schema version 1.
- `CellToday(cell: CellView, age: CellAgeToday)`.
- L55-102: `UnitSummary {id, name, modelId, modelKey, modelName: Decided<LocalizedText>?, cellCount, options, archivedOn, showsDraftNotice}`. `modelName` is null when no body can be read, and `showsDraftNotice` is then true (D43 (t)).
- L119-167: `CellView {id, unitId, position, cellTypeId, typeKey, typeName: Decided<LocalizedText>?, kind, manufactureDate, installationDate, removalDate}`.
- Reads:
  - L370: `unitsToday(CalendarDate today)`
  - L373: `currentUnits()`
  - L376: `archivedUnits()`
  - L380: `unit(id, today)`, which returns `UnitDetail?`
  - L384: `cell(id, today)`, which returns `CellDetail?` with `dates: CellDatesToday?`
- L498: `Stream<DataChange> changes()`. It is a broadcast stream (`drift_local_database.dart` L129-130).
- Exports, L30-35: `CalendarDate`, `DataArea`, `DataChange`, `NewCell`, `UnitCorrection`, `ManufactureDate`, everything of `cell_age_today.dart`, `DiverRefusal`, `DiverRefusedException`.

**`lib/data/repositories/cell_age_today.dart`:**
- L45-60: `ShownWarning(warning: JudgedWarning, mayBeHigher: List<Why>)`, with `atLeast` = `mayBeHigher` is not empty.
- L72-98: `CellAgeJudged {warnings, notDecided (WaitsFor), cannotJudge (Because)}`.
- L107-113: `CellAgeNotJudged`. The file cannot be built; this is never "no warning" (D43 (n)).
- L151-183: `classifyCellAge`. It keeps the order of the rules and drops nothing.

**`lib/rules/judgement.dart`:**
- `JudgedWarning {level: WarningLevel, cause: WarningCause, place, limit: AppliedLimitSpec}`.
- `AppliedLimitSpec {key, form, side, number, numberRaises, distance, unit: FormatUnit?, source, editedByUser}`.
- The causes a cell's age gives: `cellAge`, `cellAgeNearing`, `cellInstallationDateMissing` and `cellManufactureDateMissing`.
- The `Because` reasons a cell's age can give: `cellTypeUnknown`, `manufactureDateNotADate`, `ageNotABound`, `notWholeCalendarCount`, `generalRuleMissing` and `generalRuleForm` (`lib/rules/cell_age.dart` L50, 85, 291, 309, 367).

**`lib/data/db/local_database.dart` L965-1010** (exported): `DataArea {catalogue, units, cells, levels, settings, runs, cellNotifications}` and `DataChange(areas, unitId)`.

**Errors.**
- A write refuses with `DiverRefusedException(DiverRefusal)`, which has 14 values (`diver_refusal.dart`).
- A row that is gone raises a `StateError`.
- A database failure is a `LocalDatabaseException`. The screens cannot import it (D43 (ag)), so they treat it as "any other error".

**Findings for the main session on E's API.** E is still in review and can be corrected.

- **G1, needed by the home screen.** A warning shown on the home screen cannot say which of the three age limits raised it.
  - `AppliedLimitSpec` has no quantity, so "from installation" and "from manufacture" cannot be told apart. REQ L179 names three limits: "It applies to the three age limits (installation, manufacture, solid state)."
  - The quantity and the day the limit is reached are in `AgeLimitDates {levelKey, quantity, schedule}`. Only `CellDetail.dates` (the screen of a cell) carries them.
  - **Proposal:** E adds `final CellDatesToday? dates` to `CellToday`, from the same `ageLimitDates` call that `cell()` already makes. The shared widget then pairs `warning.limit.key == limits[i].levelKey` to get the quantity and the reached day.
  - Without it, the home text cannot name the limit, and CHK-45 cannot be shown honestly on the home screen.
- **G2.** `CellRulesData` is still provided in `app.dart` (L126-127 in D's branch) and documented in rules.md 2.9 L353 as what the home screen reads. After D43 (k), no screen may judge by itself. Recommendation: remove the provider and `test/startup/cell_rules_provider_test.dart` in G's task (section 8, point O7).
- **G3, for part H.** `LevelEditor` (`level_editor.dart` L92) has no `changes()`. An editor screen listens through `UnitsRepository.changes()`, area `levels`, or E adds the stream.
- **G4, a nit.** "Row gone" is a `StateError`, which is an `Error`: screens would have to catch an `Error`. A typed `DiverRowGoneException` would be cleaner. Not blocking.

### 1.4 What task F gives that touches G
`lib/reminders/cell_reminder_facts.dart`:
- `opensUnit(unitId)` and `unitOpenedBy(payload)` read and write `unit/<id>` (D43 (ae)).
- `CellReminderTexts` takes the notification words from outside; wave 4 builds them from the arb files.
- `CellReminderScheduler(now: DateTime Function())` has an injectable clock.
- Nothing of F is wired. Wave 4 runs it again on foreground (D43 (ac)), and can share the lifecycle observer of section 4.2.

---

## 2. The requirements that a screen of part G proves

Each test quotes the sentence of REQUIREMENTS.md beside the number. The real-data tests run on the shipped `assets/checklists/` with the clock of section 4.2: LV1 12 months, LV2 18 months, LV7 5 years, GR4 1 month, GR5 info, GR7 info, GR12 info (`docs/content/cell-types.md` L29-46, L79-89, L180-238).

| ID | Sentence (REQUIREMENTS.md, line) | Screen test |
|---|---|---|
| CHK-19 | L179 "We need to display a warning when the galvanic cells are nearing their end of life. The warning is shown on the home screen, during the checklist and as a notification." | Home, real data: a galvanic cell installed on D. On D + 11 months + 1 day the home screen shows its info. The test names the home-screen part only; the checklist is M5 and the notification is wave 4. |
| CHK-43 | L179 "It starts 1 month before the limit, which seems sufficient to order new cells:" | Home: nothing on the day before the time before starts, the info on its first day. The days come from `ageLimitDates`, never from arithmetic in the test. |
| CHK-44 | L179 "an info (blue) during that month, then a warning (orange) at the limit." | Home: the info tile has the icon and accent of `WarningLevelColours.info` and the word "Info". On the day of the limit the tile has the warning style and the word "Warning". Tested in the four themes. |
| CHK-45 | L179 "It applies to the three age limits (installation, manufacture, solid state)." | Home: LV1 (galvanic, installation), LV2 (galvanic, manufacture) and LV7 (solid state, installation). Each tile names its limit. This needs G1. |
| CELL-24 | L135 "When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user that the cell is missing its manufacture date," | Home: a cell without a manufacture date shows the info of GR7, and no tile from LV2. |
| CELL-25 | L135 "and it stays as long as the date is empty." | Home, real data: the info stays across a change of day. The manufacture date is then entered through `UnitsRepository.correctCell` in `runAsync`, and the change signal makes the info go without a restart. |
| CELL-26 | L135 "It is an info (blue)." | The same tile has the info style and word. |
| CELL-33 (M3) | L135 "A cell without an installation date gets a warning that says so. It is an info (blue): if the cell is too old, the linearity check will show it." | Home: the info of GR12. May be named. |
| PLAT-21 | L32 "On a unit that I have not validated yet, the application shows a visible notice, for example "Draft, not validated: do not use it for a dive"." | Home: the card of a unit whose model is a draft shows TX8, and a sealed one does not. Part I names it on the screen of the unit. |
| PLAT-35 (M12) | L38 "I validate the English and the French; the other languages are reviewed by independent agents, and the application says in those languages that the translation was not checked by a human diver." | Home banner, section 4.4: shown in es, de and pl with the setting at "the phone"; not shown in en or fr; gone for ever once dismissed. |
| CHK-01c (optional) | L165 "… its owned CCR units and default one (if only one unit is owned it is the default one) …" | Home: with one unit, its card says "Default unit". Part H owns the proof on the settings screen. |

- **Not named by G:** CHK-46 (notification: F and wave 4); CHK-01a, CHK-01b, CHK-01d, CHK-01e, CHK-01f and PLAT-11 (part H); the rest (part I).
- **PLAT-30 and PLAT-31** (D43 (j)). The sentences:
  - PLAT-30: "In the first version every pressure is typed and shown in bar, also in Imperial"
  - PLAT-31: "the Imperial setting only changes depths to feet" (L37)
- No screen of M4 shows or takes a pressure, and the format has no depth unit (map, E15). A test that switches to Imperial and finds no pressure in feet would prove nothing.
- Recommendation: no test names them in M4.
  - The main session moves PLAT-30 to M5, where the first pressure field exists.
  - PLAT-31 goes to the milestone where a depth first exists (FORMAT.md, none planned), or into `tools/gate-exceptions.txt` with that reason until then.
  - Part H may keep an unnamed test, named "present behaviour" after D40 (n), showing that Imperial changes nothing on the M4 screens.

---

## 3. What the decisions already fix

**From D40 to D43:**
- **D40 (c):** "With one unit, it is the default. With several, it is the one the diver chose; when none is chosen, or the chosen one is archived or deleted, the unit created first." Given as `HomeUnits.defaultUnitId`.
- **D40 (d):** "A unit with recorded checklists can only be archived: it leaves the home screen, its history stays."
- **D40 (h):** "The home screen judges with the levels as they are now." So the home screen re-reads on `DataArea.levels`.
- **D40 (k):** "The home screen shows, for each unit that is not archived, the warnings of its installed cells with the colour of their level, and listens to the database. A warning that means "at least" its level is shown as such. A plain "not judged" (a level that a draft sheet left open) is not shown on the home screen: it is on the screen of the cell, as "not decided yet"."
- **D40 (l):** "A touch on a notification opens the unit of the cell."
- **D40 (m):** "A dismissed notice on translations does not come back, also after a change of language."
- **D40 (o):** "Every new text of M4 is a draft in the translation files, marked as the others are; a `content-drafter` puts them on the sheet of the application's texts beside the code, and they are not sent to Arnaud before he asks."
- **D40 (p):** what is built on an open question is present behaviour, and its tests are named "present behaviour, not decided".
- **D41 (m):** "the review of the gate of M4 asks for a test of a screen or of the scheduler by name for PLAT-11, CHK-01a to CHK-01c, CHK-19, CHK-44, CHK-46, CELL-24 and CELL-25".
- **D42 (e):** "Changing a cell of an archived unit is not offered by any screen of M4."
- **D43:**
  - (g): "Which languages show the notice on translations is held by wave 3, beside its text".
  - (k): "the date of today is given by the caller".
  - (l): "installed" means a cell with no removal date.
  - (n): "A cell types file that cannot be built is never "no warning": the age of each cell is then "could not be judged"".
  - (o): "the home screen of wave 3 shows it as a neutral "cannot be judged", with no colour of a level: the home screen must not look clean when the age of a cell is not judged at all … Section 2.9 of rules.md … is corrected with the home screen".
  - (p): "the provider in `lib/app.dart` is added by wave 3".
  - (aa): "the home screen shows no warning on those days either".
  - (ae): "a touch carries `unit/<id>`".
  - (af): CHK-01d to CHK-01f by a screen test.
  - (ag): "no file under `lib/ui`, `lib/navigation` or `lib/widgets` imports `lib/data/db`".

**Earlier decisions:**
- **D9:** "The disclaimer sits above everything else of the application".
- **D3:** "The gap between two touch targets side by side is 8 dp."
- **D32:** the draft notice in "the colours of a warning (orange), red being kept for critical warnings".
- **D20:** the main session decides presentation.

**Texts and defaults:**
- **TX8, Shown:** "the main session chooses its position on each screen until Arnaud tries the application (Q7)".
- **TX9, Shown:** "only in Spanish, German and Polish (plan, A29 c); … when the diver selects the language: a line of text under the choice, in the colour of the info level (Q8, Q17); when the language of the phone is used: a toast that the diver can dismiss, on the main screen (Q8); the toast is blue (Q21); once dismissed, it never comes back (Q21)".
- **Plan:** P14 ("contrast of at least 4.5:1 everywhere … text follows the phone's size up to 200%") and P22 ("The lists of a unit are shown in the order of their source documents").

**Interface research rules (`docs/step-5/research/uiux.md`):**
- R1.1: every target at least 48 × 48 dp.
- R1.4: 8 dp apart.
- R1.6: "Nothing but scrolling needs a gesture." So there is no swipe to dismiss the banner, only a button.
- R1.7: every touch answers at once.
- R2.1: 4.5:1 for all text.
- R2.3: icons and bands at 3:1.
- R2.4: "No state shown by a pale tint alone".
- R2.5: "three shapes and three words, plus three colours".
- R2.6: "Warning text is in the normal text colour; the icon and the band carry the hue".
- R2.9 and R8.13: usable at 200%, tested at 360x640.
- R3.20: "A warning text says what was measured against what limit … and starts with the name of its level in words".
- R3.21: "the semantics label of a warning contains the level word".
- R5.28: "each colour has one meaning across the application". So the neutral tile is grey.
- R6.13: "the cell warning still shows on the home screen" with notifications refused.
- R6.16: "Tapping the cell end-of-life notification opens the screen of that unit's cells".
- R6.17: "no notification is the only place where a piece of information lives".
- R8.5, R8.9 and R8.10: the four guidelines in every theme.
- R8.12: no `shrinkWrap`, no `VisualDensity.compact`.
- R8.14: `Scaffold` and `SafeArea`.
- R8.15: `PopScope`.
- R8.16: one widget test per language.
- R8.17: numbers shown with the separator of the application's language.
- R8.20: no text under 12; warnings in `bodyLarge`.

**Where two of them meet:**
- **rules.md 2.9 L376 and D43 (o) disagree.** rules.md is corrected; see section 4.6.
- **uiux R3.19** ("never shown only in a tooltip, a toast or a snackbar") **against TX9's "toast".** R3.19 is about warnings of a run; TX9 is Arnaud's answer. A "dismissible" toast that "never comes back" cannot be an Android toast or a snackbar, which go away by themselves. It is built as an in-screen banner with a dismiss button.
- **D32 (draft notice in orange) against R5.28.** On a unit card the orange of TX8 sits next to the orange of a cell warning. This was decided before and is only reported; the word and the text tell them apart.
- **D43 (aa) and D43 (o) together.** On a day when GR5 cannot be read, the home screen shows no warning, but it does show the neutral "cannot be judged", because the reason is `generalRuleMissing` or `generalRuleForm`, which are `Because`. rules.md L369 "so the home screen shows nothing either" must change.

---

## 4. The screens

### 4.1 Routes

The table lives in `lib/navigation/app_navigation.dart`. Each area owns one route file that the table merges:
- `lib/navigation/routes/home_routes.dart` (G)
- `settings_routes.dart` (H)
- `units_routes.dart` (I)

Each route file exports `Map<String, Widget Function(BuildContext, Object? arguments)>` and the names of its routes. `onGenerateRoute` returns null for an unknown name or for arguments of the wrong type, as L34-40 do for names today. Arguments are small immutable classes in `lib/navigation/route_arguments.dart` (G). Callers use helpers such as `AppNavigation.openUnit(context, id)`, never string names.

| Route | Screen (part) | Arguments | Back |
|---|---|---|---|
| `/` | Home (G) | none | Leaves the application (existing test L58-64). |
| `/settings` | Settings (H) | none | Home |
| `/settings/levels` | Editor of the levels (H) | `LevelsRoute({int? levelId})` | Settings |
| `/units/new` | Create a unit (I) | none | Home. After creation I recommends `pushReplacementNamed('/unit', UnitRoute(newId))`, so that back goes home. |
| `/units/archived` | Archived units (I) | none | Home |
| `/unit` | A unit (I) | `UnitRoute(int unitId)` | The previous screen. After a delete: `popUntil(home)`. |
| `/unit/correct` | Correct a unit (I) | `UnitRoute` | The unit |
| `/cell/new` | A new cell (I) | `NewCellRoute(int unitId, int position)` | The unit |
| `/cell` | A cell (I) | `CellRoute(int cellId)` | The unit |
| `/cell/correct` | Correct a cell (I) | `CellRoute` | The cell |
| `/cell/change` | Change a cell (I) | `ChangeCellRoute(int unitId, int position)` | The unit |

Part I may rename or merge its own routes within `units_routes.dart`.

**A touch on a notification (wave 4).**
- G adds a `GlobalKey<NavigatorState>` to `MaterialApp` and the function `AppNavigation.openUnitFromNotification(NavigatorState nav, int unitId)`. It makes the stack [home, unit]: `pushNamedAndRemoveUntil('/unit', (r) => r.settings.name == '/', arguments: UnitRoute(unitId))`.
- Wave 4 parses the payload with F's `unitOpenedBy`. It calls the function on a touch while running, or after the first frame for a launch from the notification. `onGenerateInitialRoutes` stays home alone.
- The pushed unit sits under the `DisclaimerGate`, so D9 holds.
- A unit deleted in the meantime: the screen of the unit shows "This unit no longer exists" (part I).

### 4.2 The clock: `AppDay`

New file `lib/core/dates/app_day.dart`, owned by G. It owns "today" for every screen (D43 (k)).

```dart
class AppDay extends ChangeNotifier with WidgetsBindingObserver {
  AppDay({DateTime Function() now = DateTime.now});
  CalendarDate get today;   // CalendarDate.fromDateTime(now()), local
  void start();             // addObserver + a Timer to the next local midnight + 1 s
  // didChangeAppLifecycleState(resumed) and the Timer both call _check():
  // a new day (earlier or later: a change of zone) -> today = it, notifyListeners; then reschedule.
  // dispose(): removeObserver, cancel the Timer.
}
```

- The next midnight is computed with `DateTime(y, m, d + 1)` in local time, so daylight saving needs no special case.
- The timer is computed again after each firing.
- On resume the day is always checked again, because a Dart timer can be late while the phone sleeps.
- `app.dart` provides it as `ChangeNotifierProvider<AppDay>(create: (_) => AppDay(now: clock)..start())`. `UniversalCcrChecklistApp` gains `final DateTime Function()? clock`. `main.dart` gives none, and `startApp` and `startOnData` gain `clock:`.
- Wave 4 can add its "run the scheduler on resume" to the same observer.

### 4.3 The view-model pattern

New files under `lib/ui/common/`:

**`reading_view_model.dart`:**
```dart
sealed class ScreenState<T> {}   // Loading | Ready(T) | OpenFailed | ReadFailed
abstract class ReadingViewModel<T> extends ChangeNotifier {
  ReadingViewModel({required this.day, required this.log});
  Future<Stream<DataChange>> changes();          // e.g. (await diver.units()).changes()
  bool concerns(DataChange c);                   // areas (and unitId) this screen shows
  Future<T> read(CalendarDate today);
  Future<void> start();   // 1) await changes() and SUBSCRIBE first, 2) listen to day, 3) reload()
  Future<void> reload();  // generation counter: a result older than the last asked is dropped
  void retry();           // from ReadFailed / OpenFailed
  // dispose: cancel the subscription, removeListener(day), _disposed = true; no notify after it
}
```
- `ApplicationDataException` gives `OpenFailed`; it was logged where it happened.
- Any other error gives `ReadFailed` and is logged with a fixed sentence and the error (D7).
- A failed re-read replaces the data shown. Stale warnings are never kept on screen in silence (O4).

**`write_outcome.dart`:** `sealed WriteOutcome = Done | Refused(DiverRefusal) | Gone | Failed`, plus `Future<WriteOutcome> runWrite(Future<void> Function() write, AppLog log)`.
- It catches `DiverRefusedException`, then `StateError` for `Gone`, then anything else for `Failed`, which is logged.
- A write never sets data by itself: the change signal brings the re-read.

**`refusal_texts.dart`:** `String refusalText(AppLocalizations t, DiverRefusal r)`, an exhaustive switch over the 14 values, so that parts H and I share one wording.

**`localized_text.dart`:** `_inLanguage`, moved from `home_screen.dart` L67-72.

**`translation_notice.dart`:** `const translationNoticeLanguages = {'es', 'de', 'pl'}`, with its source (TX9; REQ L38). Part H uses it under the choice of language (D43 (g)).

A screen VM is created in its route builder (`ChangeNotifierProvider(create: …..start())`) and is disposed when the route is popped. Only `HomeViewModel` lives above `MaterialApp`, with `lazy: false`, so that the data opens while the disclaimer is shown, as today.

### 4.4 The home screen (G)

**`HomeViewModel extends ReadingViewModel<HomeView>`:**
- It reads `HomeView(units: HomeUnits, archivedCount: int, models: List<CatalogueModel>)`:
  - `(await diver.units()).unitsToday(day.today)`
  - `archivedUnits().length`
  - `(await data.catalogue()).shippedModels()`
- `concerns`: the areas `units`, `cells`, `levels`, `settings` and `catalogue`.
- Constructor: `HomeViewModel({required DiverData diver, required ApplicationData data, required AppDay day, required AppLog log})`.

**Layout.** `Scaffold` and `SafeArea`; `AppBar(title: applicationName, actions: [IconButton(Icons.settings, tooltip: homeOpenSettings)])`, which opens `/settings`. The body is a `ListView`.

1. **The notice on translations** (TX9, `Key('translationNotice')`).
   - Shown when all three hold:
     - `ShellSettings.language == LanguageChoice.phone`;
     - `Localizations.localeOf(context).languageCode` is in `translationNoticeLanguages`;
     - `!ShellSettings.translationNoticeDismissed`.
   - Drawn in the info style: container, a 4 dp accent band, the info icon, the TX9 text in `bodyLarge onContainer`, and below it a `TextButton` "Hide this notice" of at least 48 dp. The button calls `dismissTranslationNotice()`, which hides it at once.
   - When the call returns false: nothing more is said. The notice stays hidden for this run and comes back at the next start (D43 (i); shell-settings.md: "showing it again says more than hiding it").
   - It is placed first, so it is seen without scrolling.
2. **The header "Your units"** (`titleLarge`, `Semantics(header: true)`).
3. **No unit:** the sentence `homeNoUnit` and a full-width `FilledButton` `homeAddUnit`, which opens `/units/new`.
4. **Units**, the default unit first, then the others by identifier. Each is an outlined card, and the whole card is one tap target that opens `/unit` (a trailing chevron, semantics "Open <name>"). The card shows:
   - the name (`titleMedium`);
   - the model name in the language of the application, or `homeNameNotDecided`, or `homeModelNotReadable` when `modelName` is null (D43 (t));
   - `homeDefaultUnit` as a word when `id == defaultUnitId`;
   - TX8 in the compact form of `_DraftNotice` when `showsDraftNotice` (O3);
   - then, by position:
     - each installed cell that has something to show: the line "Cell {n} · {type name}" and `CellAgeWarnings(age, dates, mode: CellAgeMode.home)`;
     - a position with no cell: the neutral line "Cell {n}: not entered" (O5; R10);
     - a cell with nothing to show: nothing (O6: no "all clear" sentence).
5. **`OutlinedButton` "Add a unit"** (full width), then `TextButton` "Archived units ({n})" when `archivedCount > 0`, which opens `/units/archived`.
6. **The header "Checklists of the application"**, then the model sections of today, unchanged (`_ModelSection`, `_DraftNotice`, `_ListRow`, not tappable) until M5 replaces them (O1). This keeps `start_up_data_test.dart:70`, `shipped_assets_test.dart:37` and the per-model `draft_notice_test.dart` true.

**States:**
- Loading: as today (L34-43).
- `OpenFailed`: `DataFailureView`.
- `ReadFailed`: the text `homeReadFailed` and a "Try again" button that calls `retry()`.
- Midnight, or a return to the foreground on another day: `AppDay` notifies and the view model re-reads with the new date, with no restart.

**What it never does:**
- It never offers to start a checklist (M5) and never shows a disabled "start" button.
- It never shows an archived unit, a removed cell, or a `notDecided` entry.
- It never judges by itself.
- It never reads `DateTime.now()`.
- It never imports `lib/data/db`.

### 4.5 The shared widget of the warnings of a cell (G; used by I)

File `lib/widgets/cell_age/cell_age_warnings.dart`:
```dart
enum CellAgeMode { home, cell }
class CellAgeWarnings extends StatelessWidget {
  const CellAgeWarnings({required CellAgeToday age, CellDatesToday? dates, required CellAgeMode mode});
}
```

It draws, in this order:
- **`CellAgeNotJudged`:** one neutral tile, `cellAgeCannotBeJudgedAll`.
- **Each `ShownWarning`,** in the order of the rules:
  - The style is `WarningLevelColours.{info|warning|critical}` from `warning.level`: container, a 4 dp accent band, the icon of the level.
  - The text is `"{level word}: {sentence}"` (R3.20). When `atLeast`, it is `"{level word}, or higher: not decided yet. {sentence}"`.
  - The text is in `bodyLarge` `onContainer`, and the semantics label is the whole text (R3.21).
  - The sentence depends on `warning.cause`:
    - `cellAgeNearing` or `cellAge`: by the quantity of the limit (needs G1), with `limit.number` and `limit.unit` (months or years, plural), and with the reached day where `dates` give it (`AgeDayGiven`). When `limit.editedByUser`, "(edited)" is added.
    - `cellManufactureDateMissing` and `cellInstallationDateMissing`: their sentences.
    - Any other cause: the generic sentence. It is never dropped.
- **Each `cannotJudge` entry:** a neutral tile (`surfaceContainerHigh` with an `outline` border, icon `Icons.help_outline`, a shape that differs from the three level icons), "Cannot be judged: {reason}". The reason text is one per `NotJudgedReason`, with a generic sentence for the others.
- **`mode == cell` only:** each `notDecided` entry as a neutral tile, "Not decided yet (question {id})".

### 4.6 rules.md 2.9: the sentences to correct (G's task)

File `/home/arnaud/Code/universal-ccr-checklist/docs/step-7/rules.md`:
- **L353, "The file."** `context.read<CellRulesData>()` … "It is read again after every change that the screen listens to". Rewrite: the repository of the units (`DatabaseUnitsRepository`, `lib/data/repositories/units_repository.dart`) reads `asTheyApplyNow()` again at each read; no screen reads it (D43 (k)); a file that cannot be built gives `CellAgeNotJudged` (D43 (n)).
- **L355, "for each installed cell of a unit".** Add: installed means no removal date (D43 (l)). The caller of `runCellOf` is the repository.
- **L361, table row "The home screen and the screen of a cell".** The caller is `UnitsRepository.unitsToday`, `unit` and `cell(…, today)`, which call `judgeCellAge` and sort with `classifyCellAge` (`cell_age_today.dart`). The screen gives `today`.
- **L369,** "`judgeCellAge` gives no warning on those days, only "not judged", so the home screen shows nothing either". Change to: no warning, and the neutral "cannot be judged" (D43 (o)), with the reason `generalRuleMissing` or `generalRuleForm`.
- **L376,** the bullet "**not** a plain entry not judged (`wouldRaise` false), nor one with `what` null (`cellTypeUnknown`, `manufactureDateNotADate`): such an entry is shown on the screen of the cell, as "not decided yet", with its question or its reason." Split it:
  - an entry that waits for a question (`WaitsFor`) and is not paired with a warning is not on the home screen; it is on the screen of the cell as "not decided yet" (D40 (k));
  - an entry not judged for a reason (`Because`: `cellTypeUnknown`, `manufactureDateNotADate`, `ageNotABound`, `notWholeCalendarCount`, `generalRuleMissing`, `generalRuleForm`), whatever its `what`, is on the home screen as a neutral "cannot be judged" with no colour of a level (D43 (o));
  - `CellAgeNotJudged` is "cannot be judged" for every cell (D43 (n)).
  - The LV8/Q2 sentence that follows stays.

---

## 5. The texts

Every key gets an `@description` starting "Draft, not validated by Arnaud". The de, es and pl descriptions say "made by the implementing agent … to be reviewed by independent agents". Existing texts the home screen uses:
- TX8 (`homeDraftNotice`)
- TX9 (new key `translationNotice`, whose English is the TX9 text)
- `homeLoading`, `homeNameNotDecided`, `homeTitleNotDecided`, the three `homeKind*` keys
- `DataFailureView`'s two keys

Kind (a) is a label that states no diving fact; the main session decides its words. Kind (b) states something about cells, limits or warnings, and carries its source.

| Key | English draft | Where | Kind and source |
|---|---|---|---|
| homeOpenSettings | Settings | Tooltip of the app bar icon | (a) |
| homeUnitsHeader | Your units | Home header | (a) |
| homeNoUnit | No unit yet. | Empty state | (a) |
| homeAddUnit | Add a unit | Buttons | (a) |
| homeDefaultUnit | Default unit | Unit card | (a); REQ L165 "default one" |
| homeModelNotReadable | Model cannot be read | Unit card | (a); D43 (t) |
| homeCellLine | Cell {position} · {type} | Unit card | (a) |
| homeCellNotEntered | Cell {position}: not entered | Unit card | (a); see O5 and R10 |
| homeArchivedUnits | Archived units ({count}) | Home | (a) |
| homeChecklistsHeader | Checklists of the application | Home | (a) |
| homeReadFailed | Your units could not be read. | Read failure | (a) |
| commonTryAgain | Try again | Read failure | (a) |
| translationNotice | This translation was not checked by a human diver. | Home banner (and part H) | (b) TX9; REQ L38 |
| translationNoticeHide | Hide this notice | Banner button | (a) |
| warningLevelInfo / warningLevelWarning / warningLevelCritical | Info / Warning / Critical warning | Every warning tile | (b) REQ L89 "info … warning … critical warning" |
| warningAtLeast | {level}, or higher: not decided yet | Tile of an "at least" warning | (b) D37 (c), D40 (k): the sheet left the level open (no domain fact) |
| ageMonths / ageYears | {count, plural, …} months / years | Inside the age sentences | (a); the number comes from the cell types file at run time, never from the text |
| cellAgeNearingInstallation | Nearing its end of life: it reaches {limit} from its installation on {date}. | Tile | (b) REQ L179 "nearing their end of life", "It starts 1 month before the limit"; LV1 and LV7 for the number |
| cellAgeNearingManufacture | Nearing its end of life: it reaches {limit} from its manufacture on {date}. | Tile | (b) REQ L179; LV2 |
| cellAgeNearingInstallationNoDate / cellAgeNearingManufactureNoDate | the same without "on {date}" | When the reached day is not given | (b) the same |
| cellAgeReachedInstallation | Age limit reached: {limit} from its installation. | Tile | (b) REQ L146 "A cell past its age limit is a warning"; L179 "a warning (orange) at the limit" |
| cellAgeReachedManufacture | Age limit reached: {limit} from its manufacture. | Tile | (b) REQ L147, L179 |
| cellManufactureDateMissing | Its manufacture date is missing: the warning from the manufacture date cannot be shown. | Tile | (b) REQ L135 (CELL-24, almost word for word) |
| cellInstallationDateMissing | Its installation date is missing. | Tile | (b) REQ L135 (CELL-33). Arnaud's "if the cell is too old, the linearity check will show it" is left out (O8). |
| cellWarningOther | A warning about this cell. | Fallback tile | (b) states only that the rules gave one |
| cellEditedLevel | (edited) | After a limit | (b) D40 (i): "An edited level shows that it was edited" |
| cellAgeCannotBeJudgedAll | The cell types cannot be read: the age of this cell cannot be judged. | Neutral tile | (b) D43 (n); an application state |
| cellAgeCannotBeJudged | Cannot be judged: {reason} | Neutral tile | (b) D43 (o) |
| cannotJudgeCellTypeUnknown | its cell type is not one this version of the application knows. | Reason | (b) `NotJudgedReason.cellTypeUnknown` |
| cannotJudgeManufactureDateNotADate | its manufacture date is not a date of the calendar. | Reason | (b) `manufactureDateNotADate` |
| cannotJudgeAgeLimit | an age limit of its cell type cannot be read. | Reason (`ageNotABound`, `notWholeCalendarCount`) | (b) |
| cannotJudgeGeneralRule | a general rule of the cell types is missing or cannot be read. | Reason (`generalRuleMissing`, `generalRuleForm`) | (b) |
| cannotJudgeOther | the application cannot name the reason. | Reason, fallback | (b) |
| cellNotDecidedYet | Not decided yet (question {question}). | Cell mode only (part I's screen) | (b) D40 (k) "as "not decided yet"" |
| refusalRunInProgress | A checklist is in progress on this unit: complete or cancel it first. | Shared (H, I) | (a) D40 (f) |
| refusalValuesPointToCell | Recorded values point to this cell: its type and position cannot be corrected. Change the cell instead. | Shared | (a) D40 (f) |
| refusalRecordedRuns | Checklists are recorded on this unit: it can be archived, not deleted. | Shared | (a) D40 (d) |
| refusalArchivedUnit | An archived unit cannot be the default unit. | Shared | (a) D40 (c) |
| refusalSecondInstalledCell | Another cell is installed at this position. | Shared | (a) D40 (a) |
| refusalCellBeyondCount | This position is beyond the number of cells of the unit. | Shared | (a) |
| refusalRemovalBeforeInstallation | The removal date is before the installation date. | Shared | (a) |
| refusalCellsOverlap | Two cells of this position would be installed on the same days. | Shared | (a) D41 (b) |
| refusalEmptyName | Give the unit a name. | Shared | (a) D43 (q) |
| refusalTextNotStorable | This text has a character that cannot be stored. | Shared | (a) |
| refusalCellCountNotAllowed | This model does not allow this number of cells. | Shared | (a) |
| refusalOptionNotOfModel | This option is not one of this model. | Shared | (a) |
| refusalModelRetired | This model is no longer shipped by the application. | Shared | (a) |
| refusalCellTypeNotOffered | This cell type is no longer offered. | Shared | (a) |
| writeFailed / writeGone | The change could not be saved. / It no longer exists. | Shared | (a) |

- No text above holds a number, a limit, a duration or a piece of advice. Numbers and dates are placeholders filled from the cell types file and from `ageLimitDates`.
- The notification texts (title, body, channel) are wave 4's (`CellReminderTexts`). Wave 4 should reuse the cause and quantity sentences above.

---

## 6. View models and tests

**Unit tests with no device** (`test/ui/common/`, `test/ui/home/`, `test/core/dates/`). They use an in-memory `FakeUnitsRepository` with a `StreamController.broadcast` of `DataChange`, `Completer`-held reads and a mutable clock. They show:
- Loading, then Ready.
- A change of a concerned area re-reads; `runs` and `cellNotifications` do not.
- A change that arrives during the first read is not lost: the view model subscribes first.
- Two reads that end out of order: the older result is dropped.
- `ApplicationDataException` gives `OpenFailed`, and nothing more is logged.
- Another error gives `ReadFailed` plus one log entry; `retry` brings Ready.
- After dispose: `hasListener` is false, and `AppDay` has no listener left.
- `AppDay`:
  - a timer at 23:59:30, with the clock moved to the next day, notifies once and the view model reads with the new date;
  - a second midnight also notifies (the timer is set again);
  - resumed on another day notifies; resumed on the same day does not;
  - after dispose no timer is pending.
- `runWrite` maps each of the 14 refusals, plus `StateError` to `Gone` and anything else to `Failed` (logged).
- `refusalText` is exhaustive in five languages.

**Widget tests** (`test/ui/home/home_screen_test.dart`, rewritten; fakes):
- Each state.
- Default unit first, with its word.
- Archived units absent, with their link and count.
- An "at least" tile carries its words.
- `notDecided` is absent on home and present in cell mode.
- `cannotJudge` and `CellAgeNotJudged` are neutral: no level style, and the help icon.
- The fallback cause is shown.
- Tapping a card opens `/unit` with the right `UnitRoute`.
- The settings icon opens `/settings`.
- TX9 (PLAT-35):
  - shown in es, de and pl with "the phone";
  - absent in en and fr;
  - absent when a language is chosen;
  - gone after "Hide this notice" and after a change of language;
  - a failed keep hides it now and shows it again at the next start.

**Widget tests on real data** (`test/startup/home_cells_test.dart`, new; `startOnData` with `clock:`). The units and cells are created through `UnitsRepository` in `runAsync`:
- CHK-19, CHK-43, CHK-44 and CHK-45 at the days given by `ageLimitDates`;
- CELL-24, CELL-25 and CELL-26, with the date corrected live;
- CELL-33;
- PLAT-21 on the unit card;
- a solid state sensor with a manufacture date has no LV8 tile on home: "present behaviour, not decided (Q2)";
- the info of the missing manufacture date on a solid state sensor: "present behaviour, not decided (Q2, Q4)";
- three positions with no cell entered: no warning, and "not entered" lines: "present behaviour, not decided (R10)".

A helper `settleOnData(tester)` (real delays plus pump) is needed after each write.

**`test/ui/screens_test.dart`.** Restructure it into case files: `test/ui/screen_cases/{shell,home,settings,units}_cases.dart`, each exporting `List<ScreenCase>`, where `ScreenCase({name, Type screen, ApplicationData Function() data, Future<void> Function(WidgetTester) open})`. The loops of L67-101 and L103-128 run over all the cases:
- the four themes and the guidelines, for every screen;
- 200% at 360x640 in each of the five languages, for every screen.

The home case uses a fixture of 2 units, 5 positions and every kind of tile, including an "at least" one and a neutral one, so that overflow and contrast are tried on the longest content.

**`test/navigation/app_navigation_test.dart`:**
- The names equal the union of the three route files.
- Each route with missing or wrong arguments gives null.
- Back from each screen returns to its parent.
- `openUnitFromNotification` gives [home, unit] under the one gate, and still waits behind the disclaimer before "Accept".

**`test/support/app_fixtures.dart`:** `FixedApplicationData implements ApplicationData, DiverData`, with `FakeUnitsRepository`, `FakeDiverSettingsRepository` and a fake `LevelEditor` (implementing the class); and `startApp(…, clock:)`.

**Faults a reviewer should try:**
- no subscription;
- subscribing after the first read;
- a stale read wins;
- no cancel on dispose;
- `DateTime.now()` inside the view model;
- the timer not set again after it fires;
- resume ignored;
- the timer not cancelled;
- `atLeast` dropped;
- `cannotJudge` dropped, or `CellAgeNotJudged` shown as nothing;
- `notDecided` shown on home;
- info and warning styles swapped;
- the level word removed (colour only);
- archived units or removed cells shown;
- TX9 shown in fr, or after dismissal, or when a language is chosen;
- the draft notice missing on a draft unit;
- the quantity swapped (installation and manufacture);
- a wrong argument type throws instead of giving null;
- a notification open that skips home.

---

## 7. Shared files and the cut of the wave

**Recommended cut.**
- **Phase 1, one implementer, G whole**, so that the frame is proven by its first user, the home screen. It owns:
  - `lib/navigation/**`, with the three route files; H's and I's start as stubs;
  - `lib/app.dart`: the `DiverData` provider, `AppDay`, `clock`, `navigatorKey`, the new `HomeViewModel` arguments, and the removal of `CellRulesData` if O7 is taken;
  - `lib/core/dates/app_day.dart`;
  - `lib/ui/common/**`;
  - `lib/widgets/cell_age/**`;
  - `lib/ui/home/**`;
  - stub screens `lib/ui/settings/settings_screen.dart` and `lib/ui/units/unit_screen.dart`: a `Scaffold` with a title key each;
  - `test/support/**`;
  - `test/ui/screens_test.dart` and the `screen_cases` files, with H's and I's empty;
  - `test/navigation/**`;
  - the home tests and the startup tests listed in 1.1;
  - rules.md 2.9;
  - the shared keys of section 5.
- **Phase 2, after phase 1 is merged: H and I in parallel.** Each owns:
  - its route file;
  - its folder (`lib/ui/settings/**` and `lib/ui/levels/**` for H; `lib/ui/units/**` and `lib/ui/cells/**` for I);
  - its `screen_cases` file and its tests.
- Phase 2 needs nothing more from G. If the main session wants three tasks at once instead, it must first commit the frame contract itself: routes, arguments, providers, fakes, the view-model base, the widget's signature. Then G-home, H and I run in parallel. The risk is a frame that no screen has exercised yet.

**The five .arb files.**
- `gen-l10n` reads one file per language in `lib/l10n`, and `tools/check.sh` L137-144 checks that the five have the same keys. A side file per task is therefore not read, and a task could not compile without its keys.
- So each task adds its keys to the five files itself:
  - with its own prefix: G `home*`, `warning*`, `cell*` (age texts), `cannotJudge*`, `refusal*`, `common*`, `translationNotice*`; H `settings*`, `levels*`; I `unit*`, `newCell*`, `cellScreen*`;
  - inserted directly after its own anchor key (G after `dataFailureText`'s description; H after `settingsTitle`; I after `unitTitle`). Phase 1 places these anchors at least one key apart and never at the end of a file, so that git merges the insertions without conflict.
- Phase 1 should add a check that refuses a key written twice in one `.arb` file: a duplicate JSON key silently keeps the last one. `tools/check.sh` belongs to the main session, so phase 1 adds this as a test instead.

**The sheet of the application's texts.**
- One `content-drafter`, after phase 2 is merged, is the one owner of `docs/content/app-texts.md`.
- It works from the merged arb diffs and from each implementer's text table (section 5 is G's), and adds TX20 onward: Text, Origin (REQ quotes or PROPOSED), Shown, and an empty `- Arnaud:` line.
- It never touches Arnaud's lines (HANDOFF: he edits `docs/content` himself), and runs the sheet checks.
- A later small step writes each arb `@description`'s TX number and adds one generic test: the English of every key naming TXn equals TXn of the shipped application texts file. Today that test exists for TX8 only (`draft_notice_test.dart` L230).

**Not touched by G:** `pubspec.*`, `android/**`, `lib/data/**`, `tools/check.sh`, `tools/gate-exceptions.txt`, `docs/step-5/requirements-coverage.md` (main session).

**What G needs from the others:**
- E: G1 (`CellToday.dates`), or the home tiles go without the limit's name and day; and E merged first.
- D merged first.
- F: nothing, apart from `unitOpenedBy` for wave 4.
- H and I: the names and arguments in section 4.1, accepted or changed only within their own route files.

**What G leaves to the others:**
- H: the settings and level-editor screens; TX9 under the choice of language, using `translationNoticeLanguages` and the key `translationNotice`; PLAT-11, CHK-01a, CHK-01b, CHK-01c and CHK-01d to CHK-01f.
- I: all the unit and cell screens; PLAT-21 on the unit screen; the date field's `latest: day.today`.
- Wave 4: the notification texts, the call of `openUnitFromNotification`, and the scheduler on resume.

**Reviewers of the wave**, two lenses per branch:
1. G's frame and data flow: view models, the signal, stale reads, disposal, the clock and midnight, routes and the notification entry. It runs the faults of section 6.
2. A `domain-checker` on every kind (b) text and on the home warnings against REQUIREMENTS.md and the cell types sheet, on real shipped content with the clock, and on the rules.md 2.9 rewrite.
3. Accessibility and presentation across all screens of the wave: four themes, 200%, five languages, semantics with the level words, no colour alone, R5.28, the typography of the translations.
4. H: settings and the editor (D40 (i), D41 (d)).
5. I: writes and refusals (D40 (e) to (g), D41 (a) and (b), D42 (e)).

---

## 8. Open points for the main session (presentation and engineering)

- **O1. The catalogue on home before M5.**
  - (a) Keep today's model sections below the units, titled "Checklists of the application".
  - (b) Remove them and show the models only in the creation of a unit.
  - Recommendation: (a). The diver sees what is shipped, nothing is promised (the rows are not tappable), and four existing proofs stay valid. M5 replaces the section with the lists of the default unit.
- **O2. Where "Add a unit" sits.**
  - (a) A full-width button under the list.
  - (b) A floating button.
  - Recommendation: (a). At 200% a floating button covers the last card (R3.10, R6.21).
- **O3. TX8 on the unit card on home.**
  - (a) Yes, compact.
  - (b) Only on the screen of the unit.
  - Recommendation: (a). The warnings sit there, and TX8 lets the main session choose the place.
- **O4. A failed re-read after data was shown.**
  - (a) Replace the data with the failure and "Try again".
  - (b) Keep the data and show a banner.
  - Recommendation: (a). Stale warnings must never look current.
- **O5. A position with no cell.**
  - (a) A neutral line "Cell n: not entered".
  - (b) Nothing.
  - Recommendation: (a). It is a fact with no level colour, so it decides nothing of R10.
- **O6. A unit with nothing to show.**
  - (a) No sentence.
  - (b) "No cell age warning today."
  - Recommendation: (a). (b) would look clean while LV8 or Q2 is open, against the spirit of D43 (o).
- **O7. The `CellRulesData` provider.**
  - (a) Remove it, with its test.
  - (b) Keep it.
  - Recommendation: (a). D43 (k) and (ag) want the screens on the repositories only. Wave 4 reads `OpenedData`.
- **O8. The installation-date info.**
  - (a) Short: "Its installation date is missing."
  - (b) Add Arnaud's "if the cell is too old, the linearity check will show it" (REQ L135).
  - Recommendation: (a) for the tile, with (b) offered to Arnaud on the sheet.
- **O9. Showing "(edited)" next to a limit on home.**
  - Recommendation: yes. It is cheap, and it says which number judged.
- **O10. The order of the units.**
  - (a) The default unit first, then by creation.
  - (b) Strictly by creation.
  - Recommendation: (a).
- **O11. Archived units.**
  - (a) A link at the bottom of home when any exist.
  - (b) From the settings.
  - Recommendation: (a).
- **O12. TX9 on home when the diver chose es, de or pl explicitly.**
  - (a) Not shown: TX9 read literally, the line under the choice serves.
  - (b) Shown too.
  - Recommendation: (a).
- **O13. The cut.**
  - (a) Two phases: G, then H and I in parallel.
  - (b) A frame commit by the main session, then three in parallel.
  - Recommendation: (a). See section 7.
- **O14. PLAT-30 and PLAT-31.** Move them as in section 2 rather than name them with a test that cannot fail.

---

## 9. Questions for Arnaud

None new.

Where the screens of G meet the questions already filed, and what they show meanwhile (present behaviour, not decided):
- **R10:** positions with no cell get no warning; home shows the neutral "Cell n: not entered".
- **Q2, F14 (b):** a solid state sensor's LV8 is not on home; it is on the cell screen as "not decided yet".
- **Q4:** the info of a missing manufacture date is shown for a solid state sensor too.
- **R9:** not on home; it belongs to the creation of a cell (part I).
- **R2, R4, R8:** not reached by home (they concern past checklists, M5).
- **F14 (a):** not reached by home (the editor, part H).
- **W1** (already filed): the home warning covers the three limits (REQ L179 sentence 6), not only "galvanic".
- **U5 and U6** (the palette): the colours of `palette.dart` stand until Arnaud answers.

---

## 10. What I did not read or could not settle

**Not read:**
- The bodies of E's writes (`units_repository.dart` L678-865) and E's tests.
- F's code beyond the APIs named above.
- `integration_test/*` beyond their names.
- The whole of `home_screen_test.dart` (337 lines; I read its first 80).
- Sections 5 and 7 of uiux.md in full (I read their rules).
- `requirements-findings.md`.

**Not settled:**
- Whether a midnight `Timer` in `testWidgets` meets the pending-timer check at the end of a test once the provider disposes it. This is to be proven by the first test.
- Whether `flutter_lints` flags catching a `StateError` (G4).
- How Polish plurals and ExactDecimal numbers fit ICU `plural` (an integer is needed; non-whole months are already "not judged").
- The exact wording of every text, which the main session decides for kind (a) and the content-drafter puts on the sheet.
- Whether the merge of the arb insertions is conflict-free in practice. It depends on the anchors being kept apart.

### Critical Files for Implementation
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_44d224c3-b5c-1/lib/app.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/navigation/app_navigation.dart
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_44d224c3-b5c-2/lib/data/repositories/units_repository.dart
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_44d224c3-b5c-2/lib/data/repositories/cell_age_today.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/ui/home/home_screen.dart
- /home/arnaud/Code/universal-ccr-checklist/test/ui/screens_test.dart
- /home/arnaud/Code/universal-ccr-checklist/docs/step-7/rules.md (section 2.9, L349-378)
