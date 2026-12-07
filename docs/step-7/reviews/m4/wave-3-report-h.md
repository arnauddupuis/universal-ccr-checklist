# Task H (M4, wave 3): the settings screen and the editor of the levels of the cell types

Both screens are built and tested. `tools/check.sh` exits 0 on the last commit, d05c450, with a clean tree. All 26 faults I tried fail at least one test.

## The checks

**`tools/check.sh`** on d05c450, log in `/tmp/claude-1000/s/825097398976/scratchpad/m4w3-h/check2.log`:
```
== coverage, with nothing hidden from it inside a source file
coverage: 9977 of 10231 lines = 97.52% (minimum 85%), 115 files under lib/, 8 excluded
== integration tests on the Linux target
...
00:51 +4: All tests passed!
PASS
EXIT 0
```
The script runs the integration tests on the Linux target itself (disclaimer_test and durable_saving_test passed).

**`python3 -I tools/gate.py M4`** ends with `M4: 32 requirements, 6 not proven`.
- Four of the six belong to task I: CELL-05b, CELL-06, CHK-17 and CHK-18.
- The other two are PLAT-30 and PLAT-31. D44 (ae) says I name neither, so no test of mine names them (see "Decisions taken", 12).

**Git**
- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_783ee934-979-1`.
- Branch: `worktree-wf_783ee934-979-1`. Started from 2fa1fda.
- `git status --short` is empty.
- My commits, oldest first:
  - fa3a86a: the code and the draft texts.
  - eb88658: the tests of the editor of the levels.
  - 67960fc: the tests of the settings, the screen cases, the route of the editor and the two tests of the frame.
  - d05c450: the bar test uses `isSemantics` (`containsSemantics` is deprecated and the analyzer failed on it); the comment of the source test no longer names PLAT-30 and PLAT-31.

## What I built

### The settings screen (fa3a86a)
Files: `lib/ui/settings/settings_screen.dart` and `settings_view_model.dart`. The route is `SettingsRoutes.settings`, built by `settingsRoute()`.

- It uses the shared bar `ScreenBar` with the title "Settings".
- **Order of the sections (D44 (q)):** name, units, theme, Metric or Imperial, language (the order of REQUIREMENTS.md line 165), then the link to the levels, then the reminders.
- **Two stores (D40 (b)):**
  - `SettingsViewModel` is a list view model on `ReadingViewModel`. It reads `diverSettings().read()` and `units().archivedUnits()`, and reads again on changes of settings, units or catalogue.
  - The theme and the language are drawn from `ShellSettings` at once. They stay usable while the database is read, fails to open or fails to read (D45 (b)).
- **Name:** saved at each change (D44 (q)). The field is never overwritten while it has focus or while its save is running. Once left, it shows what is kept, so a name of spaces shows empty (D43 (q)).
- **Units:**
  - Each unit shows its name, its model and the word "Default unit" on the default one; each opens its screen through `AppNavigation.openUnit`.
  - "Add a unit" opens the creation through `openNewUnit`.
  - The archived units are listed under their own heading and open their unit screen (D44 (j)). See "Where I left the map".
- **Default unit:**
  - One unit: the sentence "{name} is your only unit, so it is the default one." and no choice.
  - Two or more: radio buttons, with the line "None chosen: …" when none is chosen (D40 (c)).
- **Theme and language:**
  - A choice that is not kept says "Applied now, but it could not be kept…" (D43 (i)).
  - "Same as the phone ({language})" names the phone's language with `basicLocaleListResolution`, and follows the phone while the app runs.
  - The line on translations (TX9) stands under Spanish, German and Polish, always, each in the language of its option, as an info box with no level word. It also stands under the phone option when the phone is in one of them (D44 (p)).
- **Metric or Imperial:** neither is selected while not chosen, with "Not chosen yet.". The sentence of REQUIREMENTS.md line 37 is always under it (D44 (ae)).
- **Reminders:** one sentence only (D44 (r)). No permission is asked and nothing is written when the screen opens.
- Every refusal is shown in a neutral box through the shared texts (`refusalText`, `goneText`, `commonWriteFailed`; D44 (ad)).

### The editor of the levels (fa3a86a)
Files: `lib/ui/levels/levels_screen.dart`, `levels_view_model.dart`, `level_dialog.dart` and `level_texts.dart`. The route is `SettingsRoutes.levels = '/settings/levels'`, which takes the frame's `LevelsRoute({levelId})`; the helper is `SettingsRoutes.openLevels`, and a given `levelId` is scrolled into view.

- **`LevelsViewModel`** is a list view model.
  - It reads `levelEditor().levels()` (already in file order), `cellTypesOffered()` for the names, and `partLimitsOf` for the limit of a part.
  - It groups the levels by their SHIPPED place.
  - It reads again on the editor's own `changes()`.
- **Each row:**
  - What the level judges.
  - The limit that applies now, in a `NoticeBox` with the level's style and word ("Warning: at or above 12 months"). Numbers and units come from the data, shown with the decimal mark of the phone's region (P4, D44 (o)).
  - When the edit applies: "Changed by you" and "Shipped value: …".
  - When the edit is set aside: a neutral box "Your number, …, is set aside…" (D41 (d)), and the shipped value applies.
  - An undecided level shows "Not decided yet: this level cannot be changed." (D44 (l)).
  - The linearity shows its limits from the file with "Set by the linearity worksheet…", and offers no change (D44 (s)).
  - "Change the number" appears only when `editable`. "Back to the shipped value" sits on its own row, at least 24 dp lower, and asks no confirmation (D44 (n)).
- **The dialog of one level:**
  - `LevelViewModel` extends `RowReadingViewModel`. `DiverRowGoneException` of that level becomes `LevelGone`, and `isGone` says so (D48 (d), D53 (h)).
  - Save and Cancel. Months and years get the keyboard of whole numbers; mV and % get the decimal keyboard. The unit is a suffix outside the field.
  - Parse: a comma or a point; at most `maxDecimalCharacters` integer digits (what the format stores, D44 (m)); 2 decimals (D21); no sign.
  - A number equal to the shipped value is sent as `backToShipped` (D44 (n)).
  - The refusals `levelNotDecided`, `levelNotShipped`, `notWholeCount` and `numberNotStorable`, a level gone, and a failure are each said in place.
  - Back, or a touch outside, with a typed number asks first (D44 (z)).

### Tests (eb88658, 67960fc, d05c450)
- `test/ui/levels/`:
  - `level_fixtures.dart`: invented levels in every state.
  - `levels_screen_test.dart`: 18 tests.
  - `levels_view_model_test.dart`: 6 tests, including the "gone, then a signal and a new row with the same number" test.
  - `levels_shipped_test.dart`: 4 tests on the shipped files, through `startOnData`.
  - `level_dialog_layout_test.dart`: the dialog in the four themes with the guidelines, and at 200% in the five languages.
- `test/ui/settings/`:
  - `settings_screen_test.dart`: 25 tests.
  - `settings_view_model_test.dart`: 4 tests.
  - `settings_on_data_test.dart`: 3 tests on a real database across new starts.
  - `measurement_setting_readers_test.dart`: the source test.
- `test/ui/screen_cases/settings_cases.dart`: 10 cases (7 of the settings, 3 of the editor) replacing the stub.
- **Two tests of the frame:**
  - In `test/ui/common/screen_bar_test.dart`: the bar's title is a header that names the route. The review's fault X4 fails it.
  - In `test/ui/screens_test.dart`: `expect(find.byType(AppBar), findsNothing)` in every case of every theme. Fault F19 fails it.

## Requirements my tests now prove (each named beside its sentence, word for word)
| Requirement | Tests |
|---|---|
| CHK-01a "the user's name" | `settings_screen_test` (3), `settings_on_data_test` (kept after a new start; spaces are no name) |
| CHK-01b "its owned CCR units" | `settings_screen_test` (3), `settings_on_data_test` |
| CHK-01c, settings part | `settings_screen_test` (one unit, two units with none chosen, refusals), `settings_on_data_test` (the choice kept) |
| CHK-01d | `settings_screen_test`: three choices with the phone light and dark, kept after a new start, plus the not-kept line |
| CHK-01e and PLAT-11 | `settings_screen_test`, and `settings_on_data_test` (Metric, Imperial, Metric, each after a new start). Quoted: REQUIREMENTS.md L165 and L37 "Units: a setting, Metric or Imperial." |
| CHK-01f | `settings_screen_test`: applies at once, kept, the phone option follows the phone |
| CELL-07b | `levels_shipped_test`, quoting L139: every shipped level listed; one changed through the screen applies and goes back |
| CELL-11c | `levels_shipped_test`, quoting L146: LV1 shown as 12 months from the file; changed to an invented 10, the cell's `AgeDated.limitDate` becomes installation + 10 months, with `editedByUser` set |

Tests named "present behaviour, not decided":
- R11: the screen refuses only what cannot be stored; the editor refuses `notWholeCount` (fakes and shipped files).
- Q2 and F14 (a): LV8 is not decided and LV9 offers no change, on the shipped files.

## Faults: 26, each in the copy in the scratch folder, each failed at least one test
Results are in `/tmp/claude-1000/s/825097398976/scratchpad/m4w3-h/faults.md`.
- **F1** "the phone" applied as light → CHK-01d (two tests).
- **F2** `chooseLanguage` not called → three CHK-01f tests and the "data cannot be opened" test.
- **F3** the TX9 line in the app's language → TX9 test.
- **F3b** the TX9 line always under the phone option → TX9 test and the "phone in fr" test.
- **F4** not-kept flag ignored → CHK-01d not-kept test.
- **F5** a failed database hides the theme → both D45 (b) tests.
- **F6** a measurement not chosen drawn as Metric → CHK-01e/PLAT-11.
- **F7** one unit given radios → CHK-01c.
- **F7b** none chosen without its line → CHK-01c.
- **F8** a reload overwrites typing → CHK-01a.
- **F9** a comma refused → four levels tests.
- **F9b** "-1" accepted → parse test.
- **F10** equal-to-shipped stored as the diver's number → screen test and view model test.
- **F10b** back-to-shipped written as `editNumber` → screen test and CELL-07b.
- **F11** set aside shown as applying → the "every row" test.
- **F12** undecided levels or the linearity offered for change → actions test and the Q2/F14 (a) shipped test.
- **F13** grouping by the stored cell type → view model test and the "every row" test.
- **F14** no read again on a change → the read-again tests.
- **F15** a screen imports `local_database.dart` → the wall test.
- **F16** `isGone` always false → the gone test.
- **F17** back with a typed number leaves without asking → the D44 (z) test.
- **F18** the decimal mark from the app's language → the decimal mark test.
- **F19** `AppBar` on the settings → the screens_test cases (44 failed).
- **X4** header and namesRoute removed from the bar → the new bar test.
- **F20** `MeasurementSystem` named in home_screen.dart → the source test.
- **F21** the units area dropped from `concerns` → the view model test.

The copy is deleted. The scratch folder keeps only logs and scripts.

## Where I left the map (the code and later decisions win)
1. `ScreenBar`, not `AppBar`. The editor's title is the short "Cell levels" (D55).
2. Refusals follow D48 (i): `DiverRefusedException` and `DiverRowGoneException`, shown with the shared texts. The map's `settingsNameNotStorable`, `settingsNotSaved`, "A whole number only.", "Too many digits." and "No minus sign." are replaced by `refusalText` / `commonWriteFailed` from the frame.
3. The editor uses its own `changes()` and `levels()` in file order. The linearity is shown with its number through `partLimitsOf`, which gives a list (D45 (g)).
4. The level "badge" is the frame's `NoticeBox` + `levelStyle` + `warningLine`. Months and years reuse G's `ageMonths` / `ageYears`. My quantity names and units use the `levels*` prefix.
5. **Archived units:** the map wanted a row "Archived units (n)" opening task I's list screen. The frame has no helper for that route, and I must not name task I's routes. So the settings list each archived unit under a heading, and each opens its unit screen through `openUnit`. This still meets D44 (j).
6. **The dialog of one level** has its own row view model (`LevelViewModel`), as the brief requires. Its themes and its 200% layout are tested in my own file (see "Changes I need", 3).
7. **PLAT-35** is not named: it is an M12 requirement, and the home screen already holds TX9.
8. **PLAT-30 and PLAT-31** are not named, by D44 (ae). Map O8 had wanted them named.
9. **`ReadingBody` cannot sit inside a `ListView`**: it builds Center + SingleChildScrollView, which needs a bounded height. The settings draw their own loading and failure rows.

## The new texts
There are 77 keys in the five files, after `@settingsTitle`. All are drafts marked "Draft, not validated by Arnaud".
- The four translations are drafts of mine; es, de and pl say "to be reviewed by independent agents".
- French uses a non-breaking space before ":", ";" and "?".
- The `settingsLanguage*` names are the same in all five files.

| Key | English | Kind | Source |
|---|---|---|---|
| settingsLoading | Opening your settings… | a | — |
| settingsReadFailed | Your settings could not be read. | a | — |
| settingsNameHeader | Your name | a | L165 |
| settingsNameLabel | Name | a | R3.5, D44 (q) |
| settingsNameOptional | Optional | a | R3.7, D43 (q) |
| settingsUnitsHeader | Your units | a | L165 |
| settingsNoUnit | No unit yet. | a | — |
| settingsAddUnit | Add a unit | a | — |
| settingsArchivedHeader | Archived units | a | D44 (j) |
| settingsDefaultHeader | Default unit | a | L165 |
| settingsDefaultOnly | {name} is your only unit, so it is the default one. | b | L165 "(if only one unit is owned it is the default one)" |
| settingsDefaultNoneChosen | None chosen: the unit created first is the default one. | a | D40 (c) |
| settingsThemeHeader | Theme | a | L165 |
| settingsThemePhone | Same as the phone | a | D40 (m) |
| settingsThemeLight | Light | a | — |
| settingsThemeDark | Dark | a | — |
| settingsNotKept | Applied now, but it could not be kept: it will be lost when the application closes. | a | D43 (i) |
| settingsMeasurementHeader | Metric or Imperial | a | L37 |
| settingsMetric | Metric | a | L37 |
| settingsImperial | Imperial | a | L37 |
| settingsMeasurementNotChosen | Not chosen yet. | a | database.md decision 51 |
| settingsMeasurementNote | In this version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet. PO2 is always in bar. | b | L37, quoted in the description; D44 (ae) |
| settingsLanguageHeader | Language | a | L165 |
| settingsLanguagePhone | Same as the phone ({language}) | a | D40 (m), L38 |
| settingsLanguageEnglish / French / Spanish / German / Polish | English / Français / Español / Deutsch / Polski | a | D44 (t) |
| settingsLevelsLink | Levels of the cell types | a | L139 |
| settingsRemindersHeader | Cell age reminders | a | D44 (r) |
| settingsRemindersText | The application sends a notification when a cell nears one of its age limits. Notifications are turned on or off in the settings of Android; without them, the warnings stay on the home screen. | b | L179; D43 (ad); D40 (l) |
| levelsTitle | Cell levels | a | D55 |
| levelsLoading | Opening the levels… | a | — |
| levelsReadFailed | The levels could not be read. | a | — |
| levelsNone | No level is shipped. | a | guard |
| levelsIntro | Only the number of a level can be changed: its warning level and its side stay as shipped. A change applies from the next checklist; a checklist in progress keeps the levels it started with. | b | D40 (i), D40 (h) |
| levelsGroupAll | Every cell type | a | — |
| levelsGroupTypeNotDecided | Cell type not decided yet | a | D44 (l) |
| levelsGroupNotShipped | No longer shipped | a | guard |
| levelsQuantityAgeFromInstallation | Age from installation | a | L146 |
| levelsQuantityAgeFromManufacture | Age from manufacture | a | L147 |
| levelsQuantityMillivoltsInAir | Millivolts in air | a | L148 |
| levelsQuantityMillivoltsInOxygen | Millivolts in oxygen | a | L149 |
| levelsQuantityLinearity | Linearity | a | L150 |
| levelsQuantityUnknown | Unknown reading | a | guard |
| levelsAtOrAbove / levelsAbove / levelsAtOrBelow / levelsBelow | at or above {value} / above {value} / at or below {value} / below {value} | a | the grammar of the sheet; the numbers come from the files |
| levelsFartherThan / levelsAtOrFartherThan | more than {distance} from {centre} / {distance} or more from {centre} | a | guard (no shipped tolerance) |
| levelsValueMillivolts / levelsValuePercent / levelsValueOther | {value} mV / {value}% / {value} {unit} | a | P4 |
| levelsNotDecided | Not decided yet: this level cannot be changed. | b | D40 (i), D44 (l) |
| levelsPartLimitNotDecided | Not decided yet (question {question}). | b | the question of the file |
| levelsPartLimitNotShown | This limit cannot be shown here. | a | guard |
| levelsPartNotEditable | Set by the linearity worksheet: it cannot be changed for now. | b | D40 (i), F14 (a) |
| levelsChanged | Changed by you | a | D40 (i) |
| levelsShippedValue | Shipped value: {value} | a | — |
| levelsSetAside | Your number, {value}, is set aside: this level changed in the application since you set it. The shipped value applies. | b | D41 (d) |
| levelsChange | Change the number | a | D44 (n) |
| levelsBackToShipped | Back to the shipped value | a | D44 (n) |
| levelsNumberLabel | Number | a | R3.16 |
| levelsSuffixMonths / Years / Millivolts / Percent | months / years / mV / % | a | — |
| levelsNumberEmpty | Type a number. | a | — |
| levelsNumberInvalid | Only digits, with one comma or one point. | a | P4, D14 |
| levelsNumberTooManyDecimals | At most {count} decimals. | a | D21 |
| levelsSave / levelsCancel | Save / Cancel | a | D44 (n) |
| levelsLeaveQuestion | Leave without saving the number you typed? | a | D44 (z) |
| levelsLeave / levelsStay | Leave / Stay | a | D44 (z) |

## Decisions taken (engineering and presentation)
1. The archived units are listed in the settings and open the unit screen, because the frame has no route helper for task I's list.
2. The editor's title is "Cell levels"; the row in the settings says "Levels of the cell types".
3. The phone's decimal mark is the first phone locale's `DECIMAL_SEP` (intl). A mark that is neither a comma nor a point is shown as a point.
4. Decimals of the level field: 2 (D21). Integer digits: `maxDecimalCharacters` of the format (D44 (m)). Months and years get the whole-number keyboard, but the editor's own `notWholeCount` refusal decides.
5. Parse errors are shown in a neutral box, not as a red `errorText` (D44 (ad)).
6. Explicit "Cancel" discards without asking. Back or a touch outside with a typed number asks.
7. The line on translations is drawn in its option's language through `lookupAppLocalizations`, with no locale override.
8. "Back to the shipped value" sits 24 dp under "Change the number" (`opposedActionSpacing`). The dialog's buttons use the same spacing.
9. Only the last write of a kind sets the message under its field.
10. A tap on the unit that is already the default by the rule records nothing: a radio does not fire on the selected value.
11. The settings screen reads again on the catalogue area too, because model names come from it.
12. PLAT-30 and PLAT-31 are not named (D44 (ae)), and neither is PLAT-35 (an M12 requirement).

## Changes I need in files that are not mine
1. **Move `phoneDecimalMark`** from `lib/ui/levels/level_texts.dart` to `lib/ui/common`, so it becomes the one shared helper of D44 (o). M5 needs it.
2. **If the main session wants the map's "Archived units (n)" row** that opens task I's list: an `openArchivedUnits` helper (task I's route file, or `AppNavigation`), then a small edit of my units section after the merge.
3. **`test/ui/screens_test.dart` cannot hold a dialog case.** Its `CustomMinimumContrastGuideline` over every `Text` sees the screen dimmed under the dialog barrier, and fails on purpose-dimmed text. I tested the dialog in `level_dialog_layout_test.dart`, restricted to the top dialog. The main session may prefer screens_test to check only the top route. I did not change what it checks.
4. **Merge with task I:**
   - `test/navigation/app_navigation_test.dart`: I added `SettingsRoutes.levels: LevelsRoute` to `_takes`, `SettingsRoutes.levels` to the initial-routes list, and a test of `openLevels`. Task I adds its own routes to the same lists.
   - `test/ui/screens_test.dart`: one assertion (no `AppBar`).
5. **`docs/content/app-texts.md`**: a content-drafter puts the 77 keys on the sheet.

Existing tests I changed, all of them:
- `settings_cases.dart`: the stub case replaced.
- `app_navigation_test.dart`: two list entries and one new test.
- `screens_test.dart` and `screen_bar_test.dart`: the two tests assigned to me.

No assertion was weakened.

## What wave 4 finds and must do
- **The reminders section** (`settingsRemindersText`, `Key('remindersText')` in `SettingsScreen`):
  - Add the "Open the notification settings of Android" button under it, through a new `Notifications.openSettings()`.
  - Add the permission request through a frame interface (D55 (a)).
  - My sentence says "The application sends a notification": that is true only once wave 4 wires the scheduler.
- **The scheduler must run again on `DataArea.levels`.** An edit of LV1 or LV7 moves the reminder dates, and `levels_shipped_test` shows `limitDate` follow the edit.
- No screen of mine reads the scheduler or asks a permission.

## What I did not do
- No list screen of archived units (task I's).
- No "record the rule's default as chosen" on tapping it.
- No locale on the semantics of the line on translations.
- No draft notice on the editor (D44 (s), F8).
- No general rules shown (D44 (s)).
- No Android build or device run.

## Questions for Arnaud
None. R11 (which numbers a diver may type for a level) is already filed; the editor's behaviour on it is tested as "present behaviour, not decided".
