# M4, wave 3, part H: the settings screen and the editor of the levels (map)

Read-only map, written 2026-12-06. Paths are relative to `/home/arnaud/Code/universal-ccr-checklist`. "D-wt" is `.claude/worktrees/wf_44d224c3-b5c-1` (task D), "E-wt" is `.claude/worktrees/wf_44d224c3-b5c-2` (task E), "F-wt" is `.claude/worktrees/wf_44d224c3-b5c-3` (task F). "REQ Lnn" is a line of REQUIREMENTS.md. `python3 -I tools/gate.py M4` on `main` prints "32 requirements, 13 not proven". No file was written and the advisor tool was not called.

---

## 1. What exists

### 1.1 On `main`: what my screens build on or must keep true

- **Navigation.** `lib/navigation/app_navigation.dart` L8-11 has only `AppRoutes.home = '/'`, and L28-30 has `AppNavigation.screens = {AppRoutes.home: ...}`. Routes are names with no arguments; `onGenerateRoute` (L34-40) returns null for an unknown name. The test `test/navigation/app_navigation_test.dart` L12-14 asserts "the home screen is the only screen of the shell" (`expect(AppNavigation.screens.keys, [AppRoutes.home])`), so it changes with the first new route. L32-56 (every route sits under the one `DisclaimerGate`) and L58-64 (back on home leaves the app) must stay true.
- **The home screen.** `lib/ui/home/home_screen.dart` has no app bar action (L31). The entry point to the settings is G's. `_inLanguage` (L67-72) is private: it takes the text in the app's language, else the file's default language, else the first entry. My screens need the same rule for the names of cell types and models, so it should become a shared helper (section 7). `_DraftNotice` (L117-149) draws a notice with `WarningLevelColours.warning`: container, a 4 dp accent band and an icon.
- **Theme extensions.** `lib/theme/field_sizes.dart` L26-34 gives `minimumTouchTarget` 48 and `touchTargetSpacing` 8 (R1.1, R1.4, D3); `opposedActionSpacing` is 24 (R1.5). `lib/theme/warning_level_colours.dart` L5-22 says every level is an icon, a band and a word, never a tint alone (R2.4 to R2.6).
- **Numbers.**
  - `lib/core/numbers/typed_decimal_parser.dart` L111: `parseTypedDecimal(text, maxIntegerDigits:, maxDecimals:, allowNegative:)` accepts a comma or a point and trims nothing (D14). Its refusals are `empty`, `invalidCharacter`, `moreThanOneMark`, `digitMissing` (meaning "incomplete": no error is shown), `tooLarge`, `tooManyDecimals` and `negativeNotAllowed`.
  - `lib/core/numbers/decimal_formatter.dart`: `formatDecimal(value, decimalMark:, decimals:, display:)`. The caller gives the mark.
- **The date field.** `lib/widgets/date_field/date_field.dart` shows errors through `InputDecoration.errorText`, which is red today (question U6). The number field of the editor follows the same pattern.
- **Texts.**
  - The 15 keys of `lib/l10n/app_*.arb` are all marked "Draft, not validated by Arnaud".
  - In es, de and pl the description says "made by the implementing agent; to be reviewed by independent agents", and `test/l10n/translation_drafts_test.dart` holds this. It also holds the French colon (" :" with a non-breaking space) and the plain apostrophe.
  - `tools/check.sh` L139-141 fails when a key is missing in any of the five files.
  - I reuse these existing keys: `homeNameNotDecided` ("Name not decided yet") and `dataFailureText` ("The application could not open its data. Nothing was deleted.").
- **Screen tests.**
  - `test/ui/screens_test.dart` L37-40: `_screens` maps a name to `(screen: Type, accepted: bool)` and reaches a screen only by starting the app. The L67-96 loop runs four themes × the four guidelines plus `CustomMinimumContrastGuideline` 4.5.
  - L97-128: in each of the five locales, at 200% text on a 360×640 screen.
  - Both need a way to push a route before they can cover my screens (section 6).
- **Fixtures.** `test/support/app_fixtures.dart`: `FixedApplicationData` (L95-114) implements only `ApplicationData`, and `startApp` (L159-177) passes `locale`. A forced `locale` wins over the setting (D43 (c)), so the language tests of my screen must not pass it. `test/startup/draft_notice_test.dart` with `startOnData` (from `test/startup/start_up_data_test.dart`) starts the app on a real temporary database with the shipped files: I use it for the CELL-11c and CELL-07b screen test.
- **Existing language tests.** `test/l10n/localization_test.dart` L46, L143 and L157 name PLAT-13 and PLAT-36. The "same as the phone" option must keep them true.
- **The shipped cell types file** (`assets/checklists/cell-types.json`, generated from `docs/content/cell-types.md`, a draft):
  - The cell type names are English only: CT1 "Galvanic cell" and CT2 "Solid state sensor", both with origin PROPOSED. A file holds only the translations that may be shown (`docs/step-7/checklist-format.md` L51-56), so in fr, es, de and pl the name falls back to English.
  - The levels: LV1 CT1 age from installation "warning when at or above 12 months"; LV2 CT1 age from manufacture 18 months; LV3, LV4 and LV5 CT1 millivolts in air (info below 10, warning below 9.5, critical below 9 mV); LV6 CT1 millivolts in oxygen (critical below 35 mV); LV7 CT2 age from installation (warning at or above 5 years); LV8 CT2 age from manufacture `? (Q2)`, undecided; LV9 all, linearity, limit = part WP4 (critical below 75 %, question Q1/F14 (a)).
  - **No level has an undecided cell type in the shipped sheet**, so the "scope undecided" case is reachable only with a future draft.
  - **Levels and quantities have no name in the files.** A level has `quantity` (a wire word of `Quantity`, `lib/data/format/format_model.dart` L412-440), a limit and a unit (`months`, `years`, `mV`, `%`).
  - General rules have only `what`, documented as "plain words, never shown" (checklist-format.md, "The cell types file"). **No general rule has a text a diver can read.**
- **Months and years must be whole.** `lib/rules/calendar.dart` L22-29: `CalendarCount.of` gives null for a number of months or years that is not whole. `lib/rules/cell_age.dart` L309 and L789 then give `NotJudgedReason.notWholeCalendarCount` (`lib/rules/judgement.dart` L234-235). So an age level of "12.5 months" makes every cell of that type "cannot be judged".
- **The layer** (which a screen must not import), for reference:
  - `lib/data/db/local_database.dart`: `LevelScope` L618-632 (`type`, `all`, `undecided`); `BoundLevel` L643-676 (`level`, `side`, `numberRaisesLevel`, `value`, `unit`); `ToleranceLevel` L680; `PartLevel` L717 (only a `partKey`, no number); `UndecidedLevel` L730; `CellTypeLevel` L761-812; `WarningLevel` L89; `LimitSide` L73; `ShippedLevelRow` L1835-1863; `DataArea` L965-986 (with `levels`, `settings` and `units`).
  - `lib/data/db/drift_local_database.dart` L419-500: `editLevel` checks the form, `isFormatDecimal` (no sign, 40 characters, fits 64 bits), the place, undecided, the side, the edge and the unit. **It does not check that a number of months or years is whole.**
- **Notifications.** `lib/platform/notifications/notifications.dart` L343-380 offers `start`, `isPermitted`, `askPermission`, `schedule`, `show`, `cancel`, `cancelAll` and `pending`, and **no way to open the notification settings of Android**. The plugin has one: `~/.pub-cache/hosted/pub.dev/flutter_local_notifications-23.0.4/lib/src/platform_flutter_local_notifications.dart` L634, `openAppNotificationSettings()`, which opens `Settings.ACTION_APP_NOTIFICATION_SETTINGS` and falls back to the app details screen (`FlutterLocalNotificationsPlugin.java` L2540-2556). Nothing constructs a `Notifications` in `lib/` today; wave 4 wires it in.

### 1.2 The wave 2 API each screen calls

**Task D (D-wt).**
- `lib/data/settings/shell_choices.dart`:
  - `ThemeChoice` (L14-45): `phone`, `light`, `dark`, each with `.themeMode`.
  - `LanguageChoice` (L52-97): `phone`, `english`, `french`, `spanish`, `german`, `polish`, each with `.storageName`, which is the language code (`en` … `pl`), and `.locale`, which is null for `phone`.
- `lib/data/settings/shell_settings.dart`, class `ShellSettings` (L29 of the file):
  - Getters: `loaded`, `theme`, `themeMode`, `language`, `locale`, `translationNoticeDismissed`.
  - `chooseTheme(ThemeChoice)` (L100), `chooseLanguage(LanguageChoice)` (L111) and `dismissTranslationNotice()` (L123) each return `Future<bool>`. A choice applies at once; `false` means "applied but not kept" (D43 (i)). A choice equal to the present one is written again, so a failed choice can be tried again.
- `lib/app.dart` (D-wt) L112-116 provides `ChangeNotifierProvider<ShellSettings>`. `MaterialApp` follows it at L142-149.
- **For H:** `context.watch<ShellSettings>()` and `context.read<ShellSettings>().chooseX(...)`. `ShellSettings` does not tell the screen which language "the phone" resolves to: use `Localizations.localeOf(context)`.

**Task E (E-wt).**
- `lib/startup/application_data.dart` L80-92: `DiverData` has `units()`, `diverSettings()` and `levelEditor()`. Each throws `ApplicationDataException` when the database cannot be opened. **The provider `Provider<DiverData>` in `lib/app.dart` is not there yet**: E's report says wave 3 adds it (D43 (p)).
- `lib/data/repositories/diver_settings_repository.dart`:
  - `DiverSettingsView` (L22-61) has `name` (null means no name, never empty), `measurementSystem` (null means **not chosen**), `chosenDefaultUnitId`, `defaultUnit` (by the rule of D40 (c), null when no current unit) and `choosableUnits` (the units that are not archived, by identifier).
  - `DiverSettingsRepository` (L64-83) has `read()`, `setName(String?)` (a blank name is none; refuses `textNotStorable`), `setMeasurementSystem(MeasurementSystem)`, `chooseDefaultUnit(int?)` (refuses `archivedUnit`; a `StateError` for a missing unit) and `changes()`.
  - It exports `MeasurementSystem`, `DataArea`, `DataChange`, `UnitSummary`, `NamedOption`, `DiverRefusal` and `DiverRefusedException`.
- `lib/data/repositories/diver_refusal.dart`: `DiverRefusal` (file L13-71); `DiverRefusedException`. `levelNotDecided` and `notShipped` are rethrown as the layer's `RefusalException` (L102-114 of the file).
- `lib/data/repositories/units_repository.dart`:
  - `UnitSummary` L55-117: `id`, `name`, `modelId`, `modelKey`, `modelName` (a `Decided<LocalizedText>?`, null when no body can be read, D43 (t)), `cellCount`, `options`, `archivedOn`, `showsDraftNotice`.
  - `currentUnits()` L373, `archivedUnits()` L376, `cellTypesOffered()` L390 and L611-621.
  - `CellTypeChoice` L335-359: `id` (the database id), `typeKey`, `name` (`Decided<LocalizedText>`), `kind`.
  - `changes()` L498.
- `lib/data/repositories/level_editor.dart`:
  - Exports, L23-33: `BoundLevel`, `CellTypeLevel`, `LevelLimit`, `LevelScope`, `PartLevel`, `Refusal`, `RefusalException`, `ToleranceLevel`, `UndecidedLevel`.
  - `LevelEdit` L36-50: `notEdited`, `applies`, `setAside`.
  - `EditableLevel` L55-88: `stored` (a `CellTypeLevel`), `shipped` (a `ShippedLevelRow?`), `edit`, `diversNumber`, and `editable`, which is `shipped?.limit is BoundLevel`.
  - `LevelEditor` L92-211: `editNumber(levelId, ExactDecimal)` L116-143 throws `RefusalException(levelNotDecided | notShipped)`, `ArgumentError` (not a bound, or a number the format cannot write) and `StateError`. `backToShipped(levelId)` L151-154. `shippedOf` L159. `level` L164. `levels()` L170-194: the current levels, **by database identifier**.
- `test/data/repositories/screens_reach_the_repositories_test.dart`: no file under `lib/ui`, `lib/navigation` or `lib/widgets` may import or export `lib/data/db`, and no file outside `lib/data/db` but `level_editor.dart` may call `editLevel` or `resetLevel`. My screens must pass it.

**Task F (F-wt).** `lib/reminders/**`: the scheduler with `run()`, which reports `wantsPermission` (D43 (w)), and `askPermissionAndRun()`. It is not wired into the app (wave 4). The settings screen calls nothing of it in wave 3.

### 1.3 Where the wave 2 API lacks something my screens need (findings for the main session)

1. **`level_editor.dart` does not export `WarningLevel` or `LimitSide`.** A screen must switch on `BoundLevel.level` and `BoundLevel.side` to show the level word, the icon and the side, and it cannot name these enums without importing `lib/data/db`, which the source test forbids. It also does not export `ShippedLevelRow`, the type of `EditableLevel.shipped`, which a view model field cannot then name. **Fix in E:** add `WarningLevel`, `LimitSide` and `ShippedLevelRow` to the export at L23-33.
2. **Neither `LevelEditor.editNumber` nor `editLevel` refuses a number of months or years that is not whole.** If a diver types "12,5" for LV1, the edit applies and the rules then give `notWholeCalendarCount`: every galvanic cell shows "cannot be judged" on the home screen. The screen will refuse decimals for these units (section 4), but the editor should refuse too (an `ArgumentError`, or a new refusal value), so that the screen is not the only guard.
3. **The linearity level (LV9, `PartLevel`) carries no number.** The 75 % lives in the limits of part WP4 of `ShippedContent.cellTypes`, which `LevelEditor` does not hand out, so the editor cannot show "critical below 75 %". Option: add a pure read, for example `LevelEditor.partLimitOf(levelId)` returning the decided bound of the part, or null. Otherwise the screen shows the level without its number (section 8, O16).
4. **`EditableLevel.editable` is true for a level whose cell type the sheet left undecided** (`LevelScope.undecided`): database.md decision 55 says so on purpose. See section 8, O1.
5. **`LevelEditor` has no `changes()`.** The editor can listen to `units().changes()` (the same stream of the layer) and filter on `DataArea.levels`. This is minor; a `changes()` on the editor would make the view model simpler.
6. **`levels()` is ordered by database identifier, not by the order of the cell types file.** On a fresh database they are the same; after a later version adds a level they may not be. Minor: the screen groups the levels by cell type anyway.
7. **`Notifications` has no `openSettings()`** although the plugin has `openAppNotificationSettings()`. R6.14 wants a link to the notification settings of the system. This belongs to wave 4 (section 4.1, the reminders section).
8. **To group the levels, the screen should use `shipped.scope` and `shipped.cellTypeKey`**, matched to `CellTypeChoice.typeKey`, not `stored.cellTypeId`. An edit left at an old place keeps the old place in its row (`local_database.dart` L2124-2130). This is not a gap, but implementers must know it.

---

## 2. The requirements my screens prove

| ID | REQUIREMENTS.md, word for word | Screen test that proves it (named beside the quoted sentence) |
|---|---|---|
| CHK-01a | REQ L165: "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language." (reading: "Settings hold the user's name.") | `test/ui/settings/settings_screen_test.dart`: the diver types a name in the name field and the repository reads it back; after a new start the field shows it; a name of spaces reads "no name" and the field is empty (D43 (q)). |
| CHK-01b | same sentence ("Settings hold the CCR units the user owns.") | The settings list the units that are not archived, by name and model; "Add a unit" opens I's screen; an archived unit is not listed and the "Archived units (n)" row leads to I's list. |
| CHK-01c | same sentence ("Settings hold the default unit; if only one unit is owned it is the default one.") | With one unit: the sentence "… is your only unit, so it is the default one" and no choice. With two: choosing the second stores it (`chosenDefaultUnitId`) and the radio follows. With none chosen: the unit created first is selected and the "none chosen" line is shown. |
| CHK-01d | same sentence ("Settings offer dark, light or system mode.") | For each of the three choices, with `platformBrightnessTestValue` light and then dark, the theme of the `MaterialApp` has the expected brightness (R8.5). The choice is kept after a new start. D43 (af) gives this proof to the settings screen. |
| CHK-01e | same sentence ("Settings hold the units (Metric / Imperial).") | A new file shows "Not chosen yet" and neither option selected; choosing Metric, then Imperial, then Metric again, each is shown again after a new start (D43 (af) asks for a screen test by name). |
| CHK-01f | same sentence ("Settings hold the language.") | Choosing "Français" makes the screen French at once, with no restart; "Same as the phone" follows the phone (`platformDispatcher.localeTestValue`); the choice is kept after a new start. |
| PLAT-11 | REQ L37: "**Units:** a setting, Metric or Imperial." | The same test as CHK-01e, named PLAT-11 beside this sentence (D41 (m)). |
| PLAT-30, PLAT-31 | REQ L37: "In the first version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet." | D43 (j) leaves this to the settings screen. My proposal (O8): a screen test (with Imperial chosen, the note under the setting says that pressures stay in bar) and a test of the source, under `test/ui/`, that no file of `lib/` other than the settings screen, its view model and the repositories reads `MeasurementSystem`, so that Imperial changes nothing else. Its real proof comes with the first screen that shows a pressure or a depth (M5). |
| PLAT-35 (milestone M12, first proof) | REQ L38: "I validate the English and the French; the other languages are reviewed by independent agents, and the application says in those languages that the translation was not checked by a human diver." | Under "Español", "Deutsch" and "Polski" the TX9 line is shown, each in the language of its option, and it is never shown under English or French. It may name PLAT-35; the main session says whether a test of M4 names an M12 requirement. |
| PLAT-36 (M0, kept) | REQ L38: "The application follows the language of the phone." | The "Same as the phone" option, followed when the phone changes language while the app runs. The existing tests of `test/l10n/localization_test.dart` stay green. |
| CELL-07b | REQ L139: "The rules live in the **cell type**. They are a configuration option that the user can edit, with 3 limiting factors:" | `test/ui/levels/levels_screen_test.dart` on real shipped files (`startOnData`): the editor lists LV1 to LV9 by cell type; changing LV4 from 9.5 to 9.2 mV makes `LevelEditor.level(LV4).edit == applies` and the row shows "Changed by you" and "Shipped value: 9.5 mV"; "Back to the shipped value" brings back 9.5 and the mark goes away. |
| CELL-11c | REQ L146: "The limit is 12 months from the date of installation by default, and it is a configurable setting." | The same file: LV1 shows "at or above 12 months" as shipped; the diver changes it to 10; it is stored, and `CurrentCellTypes.asTheyApplyNow()` (or the units repository's judgement of a cell installed 11 months before the test's today) now judges with 10. |

Not mine: CHK-19, CHK-44, CHK-46, CELL-24 and CELL-25 (G and wave 4); CELL-05b, CELL-06, CHK-17, CHK-18 and PLAT-21 (I).

---

## 3. What the decisions already fix (binding on my screens)

**D40** (`docs/step-7/decisions.md` L48):
- (b) "The diver's name, the default unit and Metric or Imperial are in the database … The theme, the language and the choices of the shell … stay in `shared_preferences`." **One screen holds both stores**: ShellSettings and DiverSettingsRepository.
- (c) "With one unit, it is the default. With several, it is the one the diver chose; when none is chosen, or the chosen one is archived or deleted, the unit created first."
- (h) "A run keeps the levels it started with … the edit applies from the next run. The home screen judges with the levels as they are now."
- (i) "The cell-type editor changes the NUMBER of a level and nothing else (not its warning level, not its side). A level that the sheet has not decided cannot be edited: the user does not decide what Arnaud has not. The linearity limit (75%) is not editable while question F14 (a) is open. An edited level shows that it was edited and can go back to the shipped value. General rules are not editable in M4."
- (l) (for the reminders section) "The permission is asked when the first notification would be scheduled, after one sentence of explanation, and the application is whole without it."
- (m) "The language setting offers "the language of the phone", which is the default, and the five languages; a change applies at once, also when the phone changes its language while the application runs. A dismissed notice on translations does not come back, also after a change of language. The theme setting has three values (the phone, light, dark); high contrast follows the phone."
- (n) "Metric or Imperial is stored and shown as a setting; it changes nothing else until a checklist has a depth."
- (o) "Every new text of M4 is a draft in the translation files, marked as the others are; a `content-drafter` puts them on the sheet of the application's texts beside the code, and they are not sent to Arnaud before he asks."
- (p) "What is built on an open question (R2, R4, F14, Q2, Q4, U5, U6, U8) is what the code does today, and its tests are named "present behaviour, not decided"".

**D41** (L49):
- (d) "An edit of a level … applies only while the shipped level at its place is decided, with the level word, the side, the edge and the unit that it had when the diver edited its number. When the sheet later changes one of these, or leaves the level undecided, the shipped level applies and is what a run freezes; the edit is kept, set aside, never applied, and the editor says so."
- (e) The settings of later milestones go to `shared_preferences`.
- (m) "the review of the gate of M4 asks for a test of a screen or of the scheduler by name for PLAT-11, CHK-01a to CHK-01c, CHK-19, CHK-44, CHK-46, CELL-24 and CELL-25".

**D42** (L50): (d) "The screens reach the edit of a level only through `LevelEditor`".

**D43** (L51):
- (g) "Which languages show the notice on translations is held by wave 3, beside its text."
- (i) "A choice that could not be kept stays applied until the application closes, and the call says that it was not kept."
- (j) "Which test proves PLAT-30 and PLAT-31 while no screen shows a pressure or a depth is decided when the settings screen is written."
- (p) "the provider in `lib/app.dart` is added by wave 3."
- (q) "the name of the diver that is empty once its spaces are cut is "no name"."
- (ad) "No switch "reminders on or off" in the settings of M4: the switch of Android serves."
- (af) "the possibility to select dark/light/system mode" and the language of the settings are proven by the settings screen of wave 3 … The review of the gate asks for a screen test by name for CHK-01d, CHK-01e and CHK-01f too".
- (ag) "a test of the source holds that no file under `lib/ui`, `lib/navigation` or `lib/widgets` imports `lib/data/db`".

**Earlier rows:**
- D2 (L10): "A number shown back in an entry field has no thousands separator."
- D3 (L11): 8 dp between targets.
- D5 (L13): the largest number of digits before the mark is given per field.
- D14 (L22): a space or a unit typed with a number is refused.
- D21 (L29): up to two decimals "unless its value in the checklist file gives another largest number of decimals".
- D23 (L31): a run takes the frozen levels when it starts.
- D32 (L40): the draft notice uses warning colours.
- D34 (L42): one durable transaction for each change of a field.

**The interface research** (`docs/step-5/research/uiux.md`):
- R1.1 (L188): 48×48 dp. R1.4 (L194): 8 dp. R1.5 (L196): opposed actions 24 dp apart or on separate rows. R1.6 (L198): no gesture-only action. R1.7 (L201): every touch answers at once. R1.8 (L203): a wrong tap can be corrected.
- R2.1 (L363): 4.5:1. R2.4 (L370): no pale tint alone. R2.5 (L372): three shapes and three words. R2.6 (L374): the message in the text colour, the hue on the icon and band. R2.9 (L380): 200 %. R2.10 (L382): both themes first-class.
- R3.5 (L488): visible labels. R3.7 (L490): optional marked. R3.11 (L494): keyboard by kind. R3.12 (L495): comma or point. R3.13 (L496): the shown mark follows the language. R3.16 (L499): the unit outside the field. R3.18 (L501): checked on focus loss. R3.19 (L502): messages in place, never a toast. R3.24 (L507): saved at once.
- F4.1 (L515): no routine confirmation. R4.4 (L550): buttons named by outcome.
- R6.12 (L1028): the permission asked late, after one sentence. R6.13 (L1029): fully usable without it. R6.14 (L1030): "Settings has a notification section (at least: cell end-of-life reminders on/off), and a link to the system notification settings of the app"; **D43 (ad) removes the on/off switch, and the link stays.** R6.15 (L1031): the channel is wave 4. R6.17 (L1033).
- R8.5 (L1346): a test of each theme value. R8.9 (L1353): the four guidelines. R8.12 (L1356): no shrinkWrap. R8.13 (L1360): 360×640 at 2.0. R8.14 (L1364): Scaffold and SafeArea. R8.15 (L1365): PopScope. R8.16 (L1369): a test per language. R8.17 (L1370): own parser; the field shows the stored number. R8.18 (L1371): decimal keyboard. R8.20 (L1379): no text under 12.

**The plan** (`docs/step-5/plan.md`): P4 (L227): "a comma and a point are both accepted … Numbers are shown with the mark of the phone's region"; P14 (L237); P26 (L249). Row "Saving" (L60): "A typed value is saved while it is typed".

**The sheet of the application's texts** (`docs/content/app-texts.md`):
- TX9 (L79-85): "only in Spanish, German and Polish (plan, A29 c) … when the diver selects the language: a line of text under the choice, in the colour of the info level (Q8, Q17) … when the language of the phone is used: a toast … on the main screen (Q8)".
- Q17 (L284): "b) a line of text under the choice. c) colored as information level."

**Do D40 to D43 hold together?** One point cannot be settled from the decisions alone: database.md decision 55, which allows editing the number of a level whose cell type is undecided, against D40 (i), "A level that the sheet has not decided cannot be edited" (section 8, O1). A second point is new and arises between D21 and the rules: D21's "up to two decimals" for a typed number cannot apply to an age level, because the rules judge only whole months or years (O2). The rest is compatible. R6.14's switch is overruled by D43 (ad), which is a decision against a research rule, not a contradiction between two decisions.

---

## 4. The screens

### 4.1 The settings screen: `AppRoutes.settings = '/settings'`

Opened from the home screen's app bar (an icon button with a tooltip "Settings", built by G). It is a `Scaffold` with `SafeArea` (R8.14) and an `AppBar` "Settings", and one scrolling `ListView` of sections. Each section header has `Semantics(header: true)` and a `titleMedium` style. The order follows the sentence of REQ L165, then the two additions (O13):

1. Your name
2. Your units (the units, the default unit, add a unit, the archived units)
3. Theme
4. Metric or Imperial
5. Language
6. Levels of the cell types (a link)
7. Cell age reminders

**Two stores, one screen.** Sections 3 and 5 read `ShellSettings` (`context.watch`). They are always shown and always work, even when the database fails, because they never wait for the database. Sections 1, 2, 4 and 6 read the `SettingsViewModel` over `DiverData`. Its states:

- **Loading:** in place of sections 1, 2 and 4, a `CircularProgressIndicator` with "Opening your settings…". Section 6 stays as a link: the editor has its own loading state.
- **Failed:** the database cannot be opened (`ApplicationDataException`) or the read failed (logged). In place of sections 1, 2 and 4, the existing text `dataFailureText` ("The application could not open its data. Nothing was deleted."). Theme and language still work.
- **Ready:** as below. The view model listens to `diverSettings.changes()` filtered on `{settings, units}` and reads again. On `dispose` it cancels the subscription.

**1. Your name**
- A `TextField` with the visible label "Your name" (R3.5) and the helper "Optional" (R3.7). Single line, `TextCapitalization.words`, no length limit (none is sourced).
- It shows `view.name ?? ''`.
- It is saved at each change through `setName(text)` (plan row "Saving", D34, R3.24). The view model never writes the field's text from the database while the field has focus, so typing is never overwritten by the reload that its own save triggers (O11).
- A name of spaces only is stored as "no name" (D43 (q)), and the field keeps what was typed until it loses focus, then shows the stored value (empty).
- On `DiverRefusedException(textNotStorable)`: in place under the field, "This name cannot be saved: one of its characters cannot be stored." Nothing is saved.
- Any other failure: "Not saved: the data could not be written." The next change tries again.

**2. Your units**
- **The list.** One row per unit of `view.choosableUnits` (the units that are not archived, by identifier). The row shows the unit name, and on a second line the model name: `modelName` in the app's language with the fallback of `_inLanguage`; `Undecided` shows `homeNameNotDecided`; null (the body cannot be read, D43 (t)) shows "Model not readable by this version". A row whose unit is the default carries the word "Default", not a colour alone (R2.4). Tapping a row opens I's unit screen (I's route, with the unit id).
- **Empty** (no unit that is not archived): "No unit yet."
- **"Add a unit":** a full-width `OutlinedButton` at least 48 dp high, which opens I's screen for creating a unit.
- **"Archived units ({count})":** a row shown only when `archivedUnits()` gives at least one unit (O15). It opens the list of archived units (I's screen).
- **Default unit:** a sub-header "Default unit" below the list.
  - 0 units: nothing more.
  - 1 unit: the sentence "{name} is your only unit, so it is the default one." and no control (REQ L165).
  - 2 or more: one `RadioListTile` per choosable unit (name, and model as subtitle). The selected unit is `view.defaultUnit.id`. When `chosenDefaultUnitId` is null or not among the choosable units, the unit created first is still shown selected, with the line "None chosen: the unit created first is the default one." (D40 (c)). A tap calls `chooseDefaultUnit(id)`; tapping the unit that is already the default by the rule records it as chosen and the line goes away. There is no "none" option (O12).
  - On `DiverRefusedException(archivedUnit)` (archived meanwhile): in place, "This unit was archived: choose another one.", then reload. A `StateError` (deleted meanwhile): reload, with no message.

**3. Theme**
- Three `RadioListTile<ThemeChoice>`: "Same as the phone", "Light", "Dark", in that order (D40 (m)). `groupValue` is `shellSettings.theme`.
- A tap calls `await chooseTheme(c)`. If it returns false, a line in place under the group: "Applied now, but it could not be saved: it will be lost when the application closes." (D43 (i)). The line goes away at the next successful choice.
- No mention of high contrast: it follows the phone (D40 (m)).

**4. Metric or Imperial**
- Two `RadioListTile<MeasurementSystem>`: "Metric" and "Imperial". `groupValue` is `view.measurementSystem`, which may be null, so neither is selected.
- When null, the line "Not chosen yet." (decision 51 of database.md; REQUIREMENTS gives no default).
- Always, the note "Pressures stay in bar, PO2 included. Imperial changes depths to feet; no screen shows a depth yet." (REQ L37 and D40 (n), see section 5).
- A tap calls `setMeasurementSystem`. On failure: "Not saved: the data could not be written."

**5. Language**
- Six `RadioListTile<LanguageChoice>`, in the order of the enum:
  - "Same as the phone ({language})", where {language} is the endonym of `Localizations.localeOf(context)`, which is English for a phone language the app does not have (U12);
  - "English", "Français", "Español", "Deutsch", "Polski" (endonyms, the same in every language file, O20).
- `groupValue` is `shellSettings.language`. A tap calls `await chooseLanguage(c)`; the screen rebuilds in the new language at once. False gives the same "not kept" line as for the theme.
- **The TX9 line.** Under "Español", "Deutsch" and "Polski", always, a line in the language of its option, taken from `lookupAppLocalizations(Locale(code)).translationNotice`. The same line is under "Same as the phone" when the phone's language resolves to es, de or pl.
  - The set {es, de, pl} is one constant beside the text, shared with G's toast (D43 (g)). Its source is TX9 "only in Spanish, German and Polish" and REQ L38.
  - Style: the info `WarningLevelStyle` (Q17 (c)), with an info icon and the accent band, in the text colour of the theme (R2.6) (O10).
  - It is never dismissed here: the dismissal is the home toast's (D40 (m)); `dismissTranslationNotice` is not called by this screen.

**6. Levels of the cell types**
- One `ListTile` "Levels of the cell types", with a chevron, that pushes `AppRoutes.cellTypeLevels`.

**7. Cell age reminders** (O14)
- The header and one paragraph: "The application sends a notification when a cell nears one of its age limits. Notifications are turned on or off in the settings of Android; without them, the warnings stay on the home screen." No switch (D43 (ad)).
- **Wave 4 adds:**
  - the button "Open the notification settings of Android" (R6.14), through a new `Notifications.openSettings()` over the plugin's `openAppNotificationSettings()`;
  - when the scheduler says `wantsPermission` (D43 (w)), a line that says how many reminders wait for the permission, and the "Allow notifications" button, shown after the one sentence of explanation (D40 (l), R6.12);
  - if the explanation is dismissed, no system dialog (R6.12).
- Wave 3 builds the section so that wave 4 adds one widget under the paragraph, for example a `Widget? remindersExtra` taken from a provider that wave 3 leaves absent.

**What this screen never does:** it asks no permission (wave 4); it writes nothing at open; it does not import `lib/data/db`; it opens no dialog for a choice (R3.24, F4.1); it offers no archived unit as the default; it does not dismiss the translation toast.

**Back:** the plain `Navigator` pop. Nothing to confirm: every change is already saved (R3.24).

### 4.2 The editor of the levels: `AppRoutes.cellTypeLevels = '/settings/levels'`

A `Scaffold` with `SafeArea` and an `AppBar` "Levels of the cell types". The `LevelsViewModel` reads `DiverData.levelEditor().levels()` and `DiverData.units().cellTypesOffered()`, the latter for the names of the cell types. It listens to `units.changes()` filtered on `DataArea.levels` (and `catalogue` for a new seeding) and reads again.

**States:**
- **Loading:** a spinner and "Opening the levels…".
- **Failed:** `dataFailureText`.
- **Empty:** no level is shipped. This cannot happen with the shipped files; show "No level is shipped." as a guard.
- **Ready:**
  - At the top, an intro paragraph (D40 (h), D40 (i)): "Only the number of a level can be changed: its warning level and its side stay as shipped. A change applies from the next checklist; a checklist in progress keeps the levels it started with." It is always shown, with no check of a run in progress (no API gives "any run in progress"; the sentence is true in both cases).
  - **The groups:** one section per cell type, in the order of `cellTypesOffered()`, which is the order of the file. The group name is `CellTypeChoice.name` in the app's language with the fallback; `Undecided` shows `homeNameNotDecided`.
  - Then a section "Every cell type" for `LevelScope.all` (LV9), then "Cell type not decided yet" for `LevelScope.undecided`.
  - Grouping and quantity use `shipped.scope`, `shipped.cellTypeKey` and `shipped.quantity`, and fall back to `stored` only when `shipped` is null (finding 8).
  - Within a group, the order of `levels()`; O17 asks E for the order of the file.

**One level row** (every word and number comes from the data, never typed in the code; gate 2's lint must stay green):
- **Line 1:** the quantity, from its wire word through a switch on `Quantity` from `lib/data/format/format_model.dart` (allowed import): "Age from installation", "Age from manufacture", "Millivolts in air", "Millivolts in oxygen" or "Linearity". An unknown word shows "Unknown reading" (a guard).
- **Line 2:** the limit as it applies now. For `applies`, that is the diver's number (`stored.limit`); for `notEdited` and `setAside`, the shipped limit (`shipped.limit`).
  - **`BoundLevel`:** the level badge, which is the icon, the word and the accent of `WarningLevelColours` (R2.5; the level words are shared with G), then the condition. The condition comes from `side` and `numberRaisesLevel`: high with raises gives "at or above {value}", high without gives "above {value}", low with raises gives "at or below {value}", low without gives "below {value}". These mirror the grammar of the sheet ("warning when at or above 12 months").
  - **The value with its unit:** `months` gives "{n} month(s)" (ICU plural), `years` gives "{n} year(s)", `mV` gives "{v} mV", `%` gives "{v} %". The number is `formatDecimal(value, decimalMark: <O7>, decimals: value.scale, display: exact)`, with no grouping (D2).
  - **`ToleranceLevel`** (none is shipped): the badge and "{centre} ± {distance} {unit}", read-only.
  - **`UndecidedLevel`:** "Not decided yet: this level cannot be changed." (D40 (i)). No badge, since the level word may be what is open.
  - **`PartLevel`** (LV9): the badge and "below 75 %" only if finding 3 is fixed; otherwise no number. In both cases, "Set by the linearity worksheet. It cannot be changed for now." (D40 (i), F14 (a)).
- **Line 3, by `edit`:**
  - `notEdited` and editable: nothing more.
  - `applies`: the word "Changed by you" (a word, R2.4) and "Shipped value: {shipped value with unit}".
  - `setAside`: "Your number, {diversNumber with unit}, is set aside: this level changed in the application since you set it. The shipped value applies." (D41 (d)).
- **Actions:**
  - When `editable`, a `TextButton` "Change the number", at least 48 dp.
  - When `edit` is not `notEdited`, a separate full-width row with the button "Back to the shipped value". It is on its own row, 24 dp or more from "Change the number" (R1.5: it discards the diver's number). It calls `backToShipped(levelId)` with no confirmation (O6).
  - A level that is not editable shows no "Change" button. A `setAside` level whose shipped limit is undecided can still go back to shipped, which drops the edit.

**The change dialog** (O5): an `AlertDialog` with a scrolling content, so that it fits at 200 % text.
- **Title:** the quantity and the badge.
- **Content:** "Shipped value: {…}", and a `TextField` with the label "Number" and the unit as a `suffixText` outside the editable text (R3.16). It starts with the number that applies now. The keyboard is `TextInputType.number` for months and years and `numberWithOptions(decimal: true)` for mV and % (R3.11, R8.18).
- **Parse:** `parseTypedDecimal(text, maxIntegerDigits: <O3>, maxDecimals: <0 for months/years (O2); 2 for mV (D21)>, allowNegative: false)`. A comma or a point is accepted (R3.12), and spaces are refused (D14).
- **Messages,** shown in place under the field on focus loss or on "Save" (R3.18, R3.19). `digitMissing` shows nothing and leaves "Save" disabled. The others: "Type a number.", "Only digits, with one comma or one point.", "A whole number only." (months and years), "At most {count} decimals.", "Too many digits.", "No minus sign.".
- **Buttons:** "Cancel" (a `TextButton`) and "Save" (a `FilledButton`), at least 24 dp apart.
- **On "Save" with a valid number:**
  - If the number equals the shipped number as a value (`12` and `12.0` count as equal), the screen calls `backToShipped`, so no "changed" mark is left (O4).
  - Otherwise it calls `editNumber(levelId, value)`.
  - The dialog closes on success; the list reloads from the change signal.
  - `RefusalException(levelNotDecided)` gives "This level is no longer decided: it was not changed."; `RefusalException(notShipped)` gives "This level is no longer shipped: it was not changed."; `ArgumentError` gives "Too many digits." (a guard: O3 makes it unreachable); `StateError` closes the dialog and reloads; any other failure gives "Not saved: the data could not be written.".
  - Every message is shown in the dialog, in place.
- **Back** (system) is the same as "Cancel".

**Never:** it edits a general rule (D40 (i); the files give no name to show); it edits the level word, side, edge or unit; it calls `editLevel` or `resetLevel`; it shows a level as decided when it is not; it types any number of a level in the code.

---

## 5. The texts

Kind (a): a label, the words for the main session to choose. Kind (b): a statement about cells, limits or warnings, given with its source. Every key is new unless marked "existing". All are drafts, marked in the five `.arb` files as the others are (D40 (o)), and a `content-drafter` puts them on `docs/content/app-texts.md`. Of TX1 to TX19 my screens use **TX9 only**, as `translationNotice`, shared with G's toast. TX8 is not shown on my screens.

| Key | English draft | Where | Kind and source |
|---|---|---|---|
| `settingsTitle` | Settings | App bar; tooltip of G's home icon | a |
| `settingsLoading` | Opening your settings… | Diver part, loading | a |
| `dataFailureText` (existing) | The application could not open its data. Nothing was deleted. | Diver part, failure; editor failure | existing draft |
| `settingsNameLabel` | Your name | Field label | a |
| `settingsOptional` | Optional | Helper of the name | a (R3.7) |
| `settingsNameNotStorable` | This name cannot be saved: one of its characters cannot be stored. | Under the name | a |
| `settingsNotSaved` | Not saved: the data could not be written. | Under a field or group; editor dialog | a |
| `settingsUnitsHeader` | Your units | Section | a |
| `settingsUnitsEmpty` | No unit yet. | Empty list | a |
| `settingsAddUnit` | Add a unit | Button | a (may be I's key) |
| `settingsArchivedUnits` | Archived units ({count}) | Row | a |
| `settingsDefaultMarker` | Default | On the default unit's row | a |
| `settingsModelUnreadable` | Model not readable by this version | Unit row, `modelName == null` | a (D43 (t)); shared with I |
| `homeNameNotDecided` (existing) | Name not decided yet | An undecided model or cell type name | existing draft |
| `settingsDefaultUnitHeader` | Default unit | Sub-header | a |
| `settingsDefaultUnitOnly` | {name} is your only unit, so it is the default one. | One unit | b: REQ L165 "(if only one unit is owned it is the default one)" |
| `settingsDefaultUnitNoneChosen` | None chosen: the unit created first is the default one. | Two or more units, none chosen | a: behaviour of D40 (c) |
| `settingsDefaultUnitArchived` | This unit was archived: choose another one. | Refusal `archivedUnit` | a |
| `settingsThemeHeader`, `settingsThemePhone`, `settingsThemeLight`, `settingsThemeDark` | Theme; Same as the phone; Light; Dark | Section 3 | a (D40 (m)) |
| `settingsChoiceNotKept` | Applied now, but it could not be saved: it will be lost when the application closes. | Under theme or language, when the choice returns false | a (D43 (i)) |
| `settingsMeasurementHeader`, `settingsMetric`, `settingsImperial` | Metric or Imperial; Metric; Imperial | Section 4 | a (REQ L37 words) |
| `settingsMeasurementNotChosen` | Not chosen yet. | Measurement null | a (database.md decision 51) |
| `settingsMeasurementNote` | Pressures stay in bar, PO2 included. Imperial changes depths to feet; no screen shows a depth yet. | Under Metric or Imperial | b: REQ L37 "In the first version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet. PO2 is always in bar, even for people using imperial units."; the last clause is D40 (n) |
| `settingsLanguageHeader` | Language | Section 5 | a |
| `settingsLanguagePhone` | Same as the phone ({language}) | Option | a (D40 (m)) |
| `languageEnglish`, `languageFrench`, `languageSpanish`, `languageGerman`, `languagePolish` | English; Français; Español; Deutsch; Polski (the same in all five files) | Options, and {language} above | a (O20) |
| `translationNotice` = **TX9** | This translation was not checked by a human diver. | Under es, de and pl (and the phone option when it resolves to them), in that language; G's toast | b: REQ L38; TX9, `app-texts.md` L79-85; Q17 and Q21 |
| `settingsLevelsLink` | Levels of the cell types | Section 6 row; editor title | a |
| `settingsRemindersHeader` | Cell age reminders | Section 7 | a |
| `settingsRemindersText` | The application sends a notification when a cell nears one of its age limits. Notifications are turned on or off in the settings of Android; without them, the warnings stay on the home screen. | Section 7 | b: REQ L179 "We need to display a warning when the galvanic cells are nearing their end of life. The warning is shown on the home screen, during the checklist and as a notification."; D43 (ad); D40 (l) "the application is whole without it"; R6.13. It deliberately names no duration: GR4 is in the file, and the text must not copy it. |
| (wave 4) `settingsOpenAndroidNotifications` | Open the notification settings of Android | Section 7 button | a (R6.14) |
| `levelsLoading` | Opening the levels… | Editor loading | a |
| `levelsNone` | No level is shipped. | Editor empty (guard) | a |
| `levelsIntro` | Only the number of a level can be changed: its warning level and its side stay as shipped. A change applies from the next checklist; a checklist in progress keeps the levels it started with. | Top of the editor | b: D40 (i), D40 (h), D23, plan P26 (app behaviour, no diving fact) |
| `levelsAllCellTypes` | Every cell type | Group | a |
| `levelsCellTypeNotDecided` | Cell type not decided yet | Group of scope `undecided` | a |
| `quantityAgeFromInstallation`, `quantityAgeFromManufacture`, `quantityMillivoltsInAir`, `quantityMillivoltsInOxygen`, `quantityLinearity` | Age from installation; Age from manufacture; Millivolts in air; Millivolts in oxygen; Linearity | Row line 1 | a (words of REQ L139-151: "age", "Age from the date of manufacture", "mV in air", "mV in O2", "Linearity"); likely shared with G's warnings |
| `levelUnknownQuantity` | Unknown reading | Guard | a |
| `levelInfo`, `levelWarning`, `levelCritical` | Info; Warning; Critical warning | Badge | a: REQ L89 names "info", "warning" and "critical warning"; shared with G (G owns) |
| `levelsAtOrAbove`, `levelsAbove`, `levelsAtOrBelow`, `levelsBelow` | at or above {value}; above {value}; at or below {value}; below {value} | Row line 2 | a: templates; the facts come from the file |
| `unitMonths`, `unitYears` | {count, plural, one{{count} month} other{{count} months}}; same for years | Values | a |
| `unitMillivolts`, `unitPercent` | {value} mV; {value} % | Values | a |
| `levelsToleranceValue` | {centre} ± {distance} | Tolerance (guard) | a |
| `levelsNotDecided` | Not decided yet: this level cannot be changed. | `UndecidedLevel` | b: D40 (i) "A level that the sheet has not decided cannot be edited"; meets Q2/F14 (b) for LV8 |
| `levelsPartNotEditable` | Set by the linearity worksheet. It cannot be changed for now. | LV9 | b: D40 (i) "The linearity limit (75%) is not editable while question F14 (a) is open" |
| `levelsChanged` | Changed by you | `applies` | a (D40 (i)) |
| `levelsShippedValue` | Shipped value: {value} | `applies`; dialog | a |
| `levelsSetAside` | Your number, {value}, is set aside: this level changed in the application since you set it. The shipped value applies. | `setAside` | b: D41 (d) (app behaviour) |
| `levelsChangeNumber` | Change the number | Button | a |
| `levelsBackToShipped` | Back to the shipped value | Button | a |
| `levelsNumberLabel` | Number | Dialog field | a |
| `levelsSave`, `levelsCancel` | Save; Cancel | Dialog | a |
| `numberEmpty`, `numberInvalid`, `numberWholeOnly`, `numberTooManyDecimals`, `numberTooLarge`, `numberNegative` | Type a number.; Only digits, with one comma or one point.; A whole number only.; At most {count} decimals.; Too many digits.; No minus sign. | Dialog, in place | a. `numberWholeOnly` rests on `lib/rules/calendar.dart` L22-29 and `numberTooManyDecimals` on D21. Probably shared with M5's number field: put them in a common prefix. |
| `levelsRefusedNotDecided`, `levelsRefusedNotShipped` | This level is no longer decided: it was not changed.; This level is no longer shipped: it was not changed. | Dialog | a |

**Names that come from the files:** cell type names (`CellTypeChoice.name`, English only today, so it falls back to English in every language) and model names (`UnitSummary.modelName`). Levels, quantities, warning levels and general rules have **no name in the files**: the words above are app texts. When a name is `Undecided`, the screen shows `homeNameNotDecided`; when it is absent (an unreadable body), `settingsModelUnreadable`; when a cell type is not among the offered ones (a guard), `levelsCellTypeNotDecided`.

No value, limit, duration or advice is invented. Every number on the editor is read from the data.

---

## 6. The view models and the tests

### View models (pure `ChangeNotifier`s, no `BuildContext`)

**`lib/ui/settings/settings_view_model.dart`, `SettingsViewModel(data: DiverData, log: AppLog)`**
- State: `status` (`loading` / `ready` / `failed`); `view` (a `DiverSettingsView?`); `archivedCount`; `nameMessage`, `measurementMessage`, `defaultUnitMessage` (an enum of the messages above, or null).
- Methods: `load()`; `setName(String)`; `chooseMeasurement(MeasurementSystem)`; `chooseDefaultUnit(int)`. Each catches `DiverRefusedException` and other errors into the message enum and never throws.
- It subscribes to `changes()` for `{settings, units}`.
- The theme and language "not kept" flags live in the screen's `State`, or in a small `ShellChoiceOutcome` in the view model fed by the screen with the `bool` of `ShellSettings`.
- Tested with a `FakeDiverSettingsRepository` (it implements the interface), a `FakeUnitsRepository` (`archivedUnits`) and a `StreamController<DataChange>`: the load, a failure, a reload on a change, each refusal mapped, a name of spaces, the default by D40 (c) given by the fake, cancellation on dispose.

**`lib/ui/levels/levels_view_model.dart`, `LevelsViewModel(data: DiverData, log: AppLog)`**
- State: `status`; `groups` (a list of `LevelGroup(kind: type | all | undecided, cellType: CellTypeChoice?, levels: List<EditableLevel>)`).
- Methods: `change(levelId, ExactDecimal) → LevelWriteOutcome` (`saved`, `notDecided`, `notShipped`, `gone`, `notWritable`, `failed`); `backToShipped(levelId) → LevelWriteOutcome`.
- The pure function `readLevelNumber(String text, String unit) → TypedDecimalResult` sets the decimals (0 for `months` and `years`, 2 otherwise) and the digits (O3).
- Tested with a `FakeLevelEditor implements LevelEditor` that builds `EditableLevel` and `CellTypeLevel` values (public constructors) for every case: notEdited and editable; applies; setAside with a bound shipped; setAside with an undecided shipped; `UndecidedLevel`; `PartLevel`; `ToleranceLevel`; scope `all`; scope `undecided`; an edit left at an old place (stored `cellTypeId` differs from the shipped place).
- Also tested: equal-to-shipped calls `backToShipped`; each exception maps to its outcome; a change signal on `levels` reloads, and on `runs` does not; `readLevelNumber` is table-tested ("12", "12,5" refused for months, "9,2" and "9.2" accepted for mV, "9.123", "-1", " 9", "", "9,").
- Needs finding 1 (exports) to name `WarningLevel` and `LimitSide` in the screen.

### Widget tests

**`test/ui/settings/settings_screen_test.dart`**, with a `FixedApplicationData` that also implements `DiverData`:
- CHK-01a (name: typed, kept, blank means no name, typing not overwritten by the reload).
- CHK-01b (list, add, archived row present only when needed, archived unit not listed).
- CHK-01c (0, 1 and 2 units; none chosen; archived refusal).
- CHK-01d (three values × two phone brightnesses; kept after a new start on the same `InMemorySettingsStore`).
- CHK-01e and PLAT-11 (not chosen; Metric, Imperial, Metric).
- CHK-01f (Français applies at once; same as the phone with `localeTestValue` de then fr while running; kept).
- PLAT-35, as the main session decides (the TX9 line under es, de and pl, each in its own language; absent under en and fr; under the phone option when the phone is es).
- D43 (i) (a store whose write fails shows the "not kept" line and the theme still applies).
- The database failing (theme and language still work).
- PLAT-30 and PLAT-31 (note text; source test, O8).

**`test/ui/levels/levels_screen_test.dart`:**
- On fakes, every row state above, with the exact words.
- The dialog: keyboard type by unit; messages shown on focus loss; "Save" disabled while incomplete; equal-to-shipped; each refusal.
- **On real shipped files through `startOnData`:** CELL-07b and CELL-11c (section 2). LV8 shows "Not decided yet" and no button ("present behaviour, not decided (Q2, F14 (b))"). LV9 is not editable ("present behaviour, not decided (F14 (a))").

**`test/ui/screens_test.dart`** (shared; G shapes the structure):
- `_screens` must say how to reach a screen: a `reach` callback that pushes a route after start (or `startApp` grows an `initialRoute` for tests).
- Add `settings` (with data: two units, one archived, none chosen, measurement null, an unstorable-name message off) and `levels` (with every row state from the fake), in the four themes with the four guidelines and the 4.5:1 check.
- Add the change dialog open, in light and dark.
- In the five languages at 200 % on 360×640: settings scrolled to its last section, the editor scrolled to its last row, the dialog open with an error shown. No overflow; every button reachable.

**`test/navigation/app_navigation_test.dart`:** replace L12-14 with the list of routes. Add: settings is reached from home and back returns home; the editor is reached from settings; both are under the one gate.

**The source test (O8):** no file of `lib/` reads `MeasurementSystem` except `lib/ui/settings/**` and `lib/data/**`.

### Faults a reviewer should try

1. Theme "phone" mapped to `ThemeMode.light`, or the high contrast lost.
2. `chooseLanguage` not called, so the text changes only after a restart.
3. The TX9 line shown under English or French, missing under Polish, written in the app's language rather than the option's, or placed under the phone option whatever its language.
4. "Not kept" never shown (the `bool` ignored).
5. A database failure hides theme and language.
6. Measurement null drawn as Metric selected.
7. One unit given a radio list; an archived unit offered as default; "none chosen" shown without the line.
8. A name reload overwrites typing; a blank name stored as spaces.
9. "12,5" months accepted; "-1" accepted; "9,2" refused in English; "9.2" refused in French.
10. "Back to the shipped value" implemented as `editNumber(shipped)`, so the "changed" mark stays; equal-to-shipped stored as edited.
11. `setAside` shown as `applies`, or showing the diver's number as the one that applies.
12. An undecided level or LV9 offered for change.
13. Grouping by `stored.cellTypeId`, so an edit left at an old place lands in the wrong group.
14. A level number, level word or side typed in the code (the gate 2 lint).
15. A screen importing `local_database.dart`, or calling `editLevel` (the source test).
16. No reload after an edit (the change signal ignored).
17. A permission dialog opened from the settings in wave 3.

---

## 7. Shared files and the cut of the wave

**Files of H alone:** `lib/ui/settings/**` (screen, view model), `lib/ui/levels/**` (screen, view model, the number reader), `test/ui/settings/**`, `test/ui/levels/**`.

**Shared files H changes, and what it needs:**
- **The five `lib/l10n/app_*.arb`:** about 70 keys with the prefixes `settings*`, `levels*`, `language*`, `unit*`, `number*` and `quantity*`, plus `translationNotice` and `level*`, which G also needs. One owner, or the main session merges. G should own `translationNotice`, `levelInfo/Warning/Critical` and `quantity*`, which its warnings also need, and H hands G its list. The es, de and pl translations carry the "to be reviewed by independent agents" note; French keeps " :" and the plain apostrophe.
- **`lib/navigation/app_navigation.dart`:** `AppRoutes.settings` and `AppRoutes.cellTypeLevels`, and their builders. G owns the convention for route arguments, which I needs for the unit screen.
- **`lib/app.dart`:** H needs `Provider<DiverData>` (D43 (p); E's report, "Changes needed": `if (data case final DiverData diver) Provider<DiverData>.value(value: diver)`). G adds it. H adds nothing else: `ShellSettings` is already provided by D.
- **`test/ui/screens_test.dart`, `test/navigation/app_navigation_test.dart`:** entries for my two screens. G gives the "reach a route" mechanism.
- **`test/support/app_fixtures.dart`:** `FixedApplicationData` also implements `DiverData` (and `CellRulesData` for G), with configurable fakes: `FakeUnitsRepository`, `FakeDiverSettingsRepository`, `FakeLevelEditor`. One owner (G); H adds the level fixtures.
- **`docs/content/app-texts.md`:** by the `content-drafter`, not by H.
- **`tools/check.sh`:** nothing. **`tools/gate-exceptions.txt`:** only if the main session picks O8 (b), and that file is the main session's.

**What H needs from G:**
- the home app bar icon to `/settings`;
- the provider of `DiverData`;
- the shared helpers in a common place (for example `lib/ui/common/`): `inLanguage(context, LocalizedText, defaultLanguage)`, which is `_inLanguage` of `home_screen.dart` L67-72 made public; the level badge widget (icon, word, accent); the decimal mark of O7; the TX9 language set;
- the screen-test mechanism.

**What H needs from I:** the routes for the unit screen (by id), creating a unit, and the list of archived units, with the convention for their arguments.

**What H leaves:** to G, the home screen and the toast with its dismissal; to I, every unit and cell screen; to wave 4, the reminders link, the permission and the scheduler; to E (corrections), findings 1 to 3 and the O1 and O2 refusals if chosen.

**Cut suggestion:** H is one implementer, with its own folders. It depends on G only for the shared helpers and the `.arb` merge, so G's helpers should land first, or the main session writes them into the brief.

---

## 8. Open points for the main session (presentation and engineering)

- **O1. A level whose cell type the sheet left undecided** (database.md decision 55 against D40 (i)). Today `EditableLevel.editable` and `editLevel` accept it (`level_editor.dart` L87, L116-143). This cannot be reached with the shipped sheet.
  - (A) Keep it: only the limit counts as "the level".
  - (B) Refuse it: `editable` is false and `editNumber` throws `levelNotDecided` when `shipped.scope == LevelScope.undecided`; database.md 55 is rewritten. An existing edit there then shows as "set aside"? No, not as written: it still applies through `editApplies`. That case needs the same rule in `editApplies` (`frozen_copies.dart` L133-141).
  - (C) Allow it with a warning line.
  - **Recommended: (B).** The place of a level is part of what the sheet decides ("the user does not decide what Arnaud has not"). It is a small correction of E plus `editApplies`, best made before wave 3.
- **O2. Decimals of an age level.** D21's "up to two decimals" against the rules, which judge only whole months or years (`calendar.dart` L22-29). **Recommended:** whole numbers for `months` and `years` in the field, and the editor refuses the rest (finding 2). D21 stays for millivolts. Record it as a letter of a decision.
- **O3. The largest number of digits (D5) of a level field.**
  - (A) Taken from what the format can store: `isFormatDecimal` fits 64 bits, so 16 integer digits at 2 decimals for mV and 18 for whole counts.
  - (B) A small number such as 4, which would act as a domain bound with no source.
  - **Recommended: (A)**, with the domain range asked of Arnaud (QH1). The reviewer should try 18 nines of months, so that the rules and the home screen do not fail.
- **O4. A typed number equal to the shipped one.** **Recommended:** it is treated as "back to shipped", with no "changed" mark.
- **O5. How a number is changed:**
  - (A) a dialog with explicit "Save" and "Cancel";
  - (B) an inline field saved at each change;
  - (C) a route of its own.
  - **Recommended: (A).** A level changes rarely and judges every later checklist, so a stray keystroke must not change it. R3.24 (saved at once) is written for the run screen.
- **O6. A confirmation before "Back to the shipped value".** **Recommended: none** (F4.1). It is rare and reversible by typing the number again. The diver's number is visible on the row before the tap.
- **O7. The decimal mark of the numbers shown.** P4, "the mark of the phone's region", accepted by Arnaud, against R3.13 and R8.17, the app's language. **Recommended: P4**, through one shared helper (G), since M5 meets the same point. The parser accepts both marks in any case.
- **O8. PLAT-30 and PLAT-31 (D43 (j)).**
  - (a) A settings screen test (the note with Imperial) and a source test that `MeasurementSystem` is read by nothing but the settings and the repositories, both naming the two.
  - (b) A line in `tools/gate-exceptions.txt` until M5.
  - (c) Both.
  - **Recommended: (a).** It proves "changes nothing else" mechanically, and M5 adds the real proof.
- **O9. Where the TX9 line sits.** Under each of es, de and pl always, in that option's language, and under "Same as the phone" when it resolves to one of them; or only under the selected option. **Recommended:** always, so that the diver reads it before choosing. Q17 (b) says "a line of text under the choice".
- **O10. The style of the TX9 line.** The info icon and band with no level word, or with the word "Info". **Recommended:** icon and band, no word. It is a notice, not the level of a reading; Q17 (c) asks only for the colour. R2.5 is written for warnings.
- **O11. When the name is saved.** At each change (plan "Saving", D34), with the field never overwritten while focused; or on focus loss and "done". **Recommended:** at each change.
- **O12. The default unit.** Radios only with two units or more; no "none" option; the rule's unit shown selected, with the line. **Recommended** as written.
- **O13. The order of the sections.** **Recommended:** the order of REQ L165, then the levels link, then reminders.
- **O14. The reminders section.** (A) Wave 3 writes the text only, and wave 4 adds the link and the permission. (B) Wave 3 adds `Notifications.openSettings()` and a provider now. **Recommended: (A).** `Notifications` is constructed and provided only in wave 4. Wave 4 adds `openSettings()` to `lib/platform/notifications` (interface, adapter, fake).
- **O15. Who writes the list of archived units.** **Recommended:** I, with the screen of an archived unit and "bring it back". H links to it.
- **O16. Showing 75 % on LV9.** **Recommended:** E adds a pure read of the part's decided bound (finding 3), so that the diver sees the limit that applies. Otherwise M4 shows the row without the number.
- **O17. The order of the levels.** **Recommended:** E returns `levels()` in the order of the shipped file, or the view model sorts by the shipped order once E exposes it. Grouping by type keeps the screen readable either way.
- **O18. Showing the general rules** (GR4 to GR13) read-only. **Recommended: not in M4.** The files give them no name a diver reads (`what` is "never shown"), and D40 (i) makes them not editable.
- **O19. A draft notice on the editor** while the cell types sheet is a draft (F8). **Recommended:** present behaviour, nothing shown, tied to F8.
- **O20. Endonyms.** **Recommended:** in the `.arb` files, the same in all five, so that every text a diver reads is in the translation files and on the sheet.
- **O21. Where shared texts live** (`translationNotice`, level words, quantity names): G owns them; H lists its needs.

---

## 9. Questions for Arnaud (diving content)

- **QH1. Which numbers may a diver type in the editor of the levels?** The application lets you change the number of a level, for example the critical level of a galvanic cell in air (shipped "below 9 mV"), the warning at 12 months from installation, or the 5 years of a solid state sensor.
  - (a) Should the application refuse some numbers, or warn when they are typed? For example 0 mV, 0 months, 1000 months, or 100 years.
  - (b) May a diver set the levels of one reading out of order, for example a warning below 8 mV while the critical level is below 9 mV?
  - (c) The age limits are counted in whole months or whole years, as in the sheet ("12 months", "18 months", "5 years"); 4½ years cannot be typed. Is that enough?
  - Today the application refuses only what it cannot store or count: a minus sign, more digits than it can keep, and decimals for months or years.

**Questions already filed that my screens meet** (not asked again), with what the screens show meanwhile ("present behaviour, not decided"):
- **F14 (a) / Q1:** LV9 is shown as not editable.
- **Q2 / F14 (b):** LV8 shows "Not decided yet: this level cannot be changed."
- **Q4:** nothing on my screens.
- **F8:** the editor shows no draft notice (O19).
- **U5:** the colours of the level badges and of the TX9 line are today's palette.
- **U6:** the field errors are in today's error colour (red), as the date field's.
- **U8:** no word "rebreather" on my screens.
- **R2, R4, R8, R9 and R10** are not met by my screens.

---

## 10. What I did not read or could not settle

- The maps of G and I, written at the same time: the route conventions, the shared helpers and the fixture shape are assumed, and must be reconciled.
- E's `units_repository.dart` beyond the types and signatures (its reads were not traced line by line); `cell_age_today.dart`; F's `lib/reminders/**` and `docs/step-7/cell-reminders.md` (only F's report section "API for the next wave"); D's tests.
- uiux.md: I read the rule lists of sections 1 to 4, 6 and 8 and the findings F6.24 to F6.28; I did not read the findings of sections 3 to 5 and 7, nor sections 5 and 7.
- `requirements-reading.md` beyond the rows of my requirements.
- The parts of HANDOFF.md other than "Milestone M4: where it stands".
- Part 1 of `questions-for-arnaud.md`.
- Not verified:
  - that `ageLimitDates` stays well-behaved with a count of months of 18 digits (O3: a fault for the reviewer);
  - whether `RadioGroup` or `RadioListTile.groupValue` is the right API in the `material_ui` 1.12 of this project, with no deprecation warning;
  - that `startOnData` can be driven to push a route in a widget test;
  - whether naming PLAT-35, a requirement of M12, in an M4 test is wanted.
