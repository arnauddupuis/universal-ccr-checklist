# M4, wave 2, task D: the settings of the shell and their wiring (map)

Read-only map. No file was changed and no advisor was called. All paths are under `/home/arnaud/Code/universal-ccr-checklist`. `python3 -I tools/gate.py M4` prints "32 requirements, 13 not proven". Of the 13, PLAT-30, PLAT-31, CHK-01d and CHK-01f touch this task.

---

## 1. What exists

### `lib/data/settings/settings_store.dart`
- The header says: "Only the shell's own choices live here, never a checklist, a run or a value of the domain".
- `enum SettingKey` (L14) gives each key a hand-written `storageName` that must never change:
  - `legacyDisclaimerDoNotShowAgain('disclaimer.doNotShowAgain')`: never read.
  - `disclaimerDoNotShowForVersion('disclaimer.doNotShowForVersion')`: an int.
  - `themeMode('appearance.themeMode')` (L32): "Reserved for the settings of milestone M4 ... Nothing writes or reads it yet, and nothing gives a meaning to its absence."
  - `language('appearance.language')` (L37): the same comment.
- `abstract interface class SettingsStore` (L53) has `readBool`, `writeBool`, `readInt`, `writeInt`, `readString`, `writeString` and `remove`, all `Future`. A read throws when the storage fails or when the value is of another type.
- `InMemorySettingsStore` (L83) is for tests. `failing = true` makes every call throw `StateError`. `values` returns an unmodifiable copy. A value of the wrong type throws `TypeError`.

### `lib/data/settings/shared_preferences_settings_store.dart`
- `SharedPreferencesSettingsStore({keyPrefix = 'settings.', preferences})` sits on `SharedPreferencesAsync`. It is the only code that touches shared_preferences.

### `lib/data/settings/settings_repository.dart`
- `const Duration defaultSettingsReadTimeLimit = Duration(seconds: 5)` is an engineering default.
- `class SettingsRepository({required _store, required _log, readTimeLimit})` (L26) has two methods:
  - `Future<int?> disclaimerDoNotShowForVersion()` (L52): an absent value, a wrong type, a failure or a timeout all give null. Every case except the absent value logs a warning, and an answer that comes after the time limit is dropped.
  - `Future<bool> setDisclaimerDoNotShowForVersion(int? version)` (L80): a failure is logged and not thrown, and the value is never logged ("it is a choice of the diver (app_log.dart)").
- The doc says: "To add a setting: add its key to [SettingKey], then a pair of methods here that say what an absent value and a failure mean."

### `lib/app.dart`
- `UniversalCcrChecklistApp({settings, data, log, Locale? locale, settingsReadTimeLimit})` (L51 to L89). `locale` (L85) is "The language chosen by the user, or null to follow the device."
- `build` (L91) puts these in a `MultiProvider`:
  - `Provider<AppLog>`
  - `Provider<SettingsRepository>` (L95)
  - `ChangeNotifierProvider<DisclaimerViewModel>` (L102, `..load()`)
  - `Provider<ApplicationData>` (L107)
  - `Provider<CellRulesData>`, when `data case final CellRulesData rules` (L110 to L112)
  - `ChangeNotifierProvider<HomeViewModel>(lazy: false)` (L113)
- `MaterialApp` takes the four themes of `AppThemes`. Two lines are fixed today: `themeMode: ThemeMode.system` (L125) and `locale: locale` (L126). It uses `supportedLocales: AppLocalizations.supportedLocales` and `applicationLocalizationsDelegates`. Its `builder: (context, navigator) => DisclaimerGate(child: navigator!)` is at L132.

### `lib/main.dart`
- `startApplication(logDirectory: ..., settings: SharedPreferencesSettingsStore(), databaseLocation: ...)`.

### `lib/startup/start_up.dart`
- `startApplication({..., Locale? locale, Duration settingsReadTimeLimit})` (L98 to L109) calls `runApp` at once (L139 to L147). The doc says "it never waits for the directory of the log, so that a platform that does not answer cannot leave the screen blank."
- So nothing is read before the first frame today. The disclaimer's "loading" state is what covers the first frames.

### `lib/ui/disclaimer/disclaimer_gate.dart`
- It reads `context.select<DisclaimerViewModel, DisclaimerStatus>`.
- While the status is `loading` it shows an empty `Scaffold` over an `Offstage` navigator (L120 to L125 of the file as printed). This is the natural place to also wait for the theme and the language.

### `lib/ui/disclaimer/disclaimer_view_model.dart`
- The pattern to copy:
  - `load()` is idempotent (`_loading ??= _load()`).
  - A `_disposed` guard.
  - `accept()` applies at once, then persists, and returns whether the choice was kept.

### `lib/theme/app_theme.dart`
- `AppThemes.light`, `dark`, `lightHighContrast` and `darkHighContrast` (L45 to L70).
- `ThemeData pickTheme({required ThemeMode mode, required Brightness platformBrightness, required bool highContrast})` (L120): high contrast follows the phone in every mode.
- `pickTheme` is used only by `test/theme/theme_test.dart`. MaterialApp's own choice gives the same results.

### The tests that hold this today
- `test/data/settings/settings_store_test.dart`:
  - a contract test run on both stores;
  - "every key has its own storage name, which never changes" (L92 to L105), which pins the four names;
  - L84 to L86 write a `String` under `themeMode` for a type test.
- `test/data/settings/settings_repository_test.dart`: the disclaimer reads and writes, failures, timeout.
- `test/ui/disclaimer/disclaimer_test.dart`:
  - `_SlowStore` (L24) slows `readInt` only.
  - L530 and L531 expect `log.entries.single` with a slow store.
  - **L575 to L579 expect `log.entries.single` with `failing = true`.** Any new read at start breaks this test.
  - L207, L251, L261, L276, L296 and L340 expect `store.values` exactly, so nothing may be written at start.
- `test/startup/start_up_test.dart`: `_SilentStore` (L59) never answers `readInt`. L176 to L213 test the time limit.
- `test/app_test.dart`: runs `main()`. Under `flutter test` shared_preferences has no platform, so every read fails and the disclaimer shows (L52 to L55).
- `test/l10n/localization_test.dart`:
  - each of the five languages, by `locale:` (L131 to L141) and by device locale (PLAT-36, L143 to L154);
  - an unsupported device language gives English (PLAT-13, L157 to L166);
  - an unsupported chosen `locale` gives English (L168 to L173);
  - the delegates (L206 to L229).
- `test/ui/screens_test.dart`: the two screens × the four phone themes. It compares `Theme.of(context).colorScheme` with the expected theme and runs the four accessibility guidelines and 4.5:1 contrast. Each language at 200% text on a 360×640 phone uses `startApp(..., locale:)`.
- `test/theme/theme_test.dart`: the 10 cases of `pickTheme`.
- `test/support/app_fixtures.dart`: `startApp(tester, store, {log, locale, data})` (L166) and `FixedApplicationData implements ApplicationData` (L94).
- `integration_test/disclaimer_test.dart`: the real plugin on Linux. It expects no line `' ERROR '` in the log; warnings are fine.
- The other users of `locale:` are `test/ui/home/home_screen_test.dart` (L41 to L57, L194, L315, L325) and `test/widgets/date_field/date_field_test.dart` (its own MaterialApp).

---

## 2. The requirements

REQUIREMENTS.md L165 (CHK-01a to CHK-01f): "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."

| ID | Exact sentence | Named by a test today | What D proves |
|---|---|---|---|
| CHK-01d | L165, "the possibility to select dark/light/system mode" | No | The three values of the setting drive the theme, change it at once and survive a new start. Selecting on a screen is wave 3. |
| CHK-01f | L165, "and the language" | No | "The language of the phone" (the default) and each of the five languages drive the locale, apply at once and survive a new start. |
| PLAT-36 (not in M4's list; already named in `localization_test.dart` L143) | L38: "The application follows the language of the phone." | Yes, at start only | Add: with the setting on "the phone", a change of the phone's language while the application runs changes it at once (D40 (m)). |
| PLAT-13 | L38: "English by default, with translations for French, Spanish, German and Polish." | Yes | The language choices are exactly the five of `AppLocalizations.supportedLocales`. A phone in a language the application does not have still gets English. |
| PLAT-35 (M12 in the coverage table; TX9 is shown in M4) | L38: "the other languages are reviewed by independent agents, and the application says in those languages that the translation was not checked by a human diver." | No | D only stores the dismissal of the notice. The toast and the line under the choice are wave 3: a screen proves this one. |
| CHK-01a, CHK-01b, CHK-01c, CHK-01e, PLAT-11 | L165; L37 "**Units:** a setting, Metric or Imperial." | Yes, by `test/data/db/units_cells_settings_test.dart` | Not D: they are in the database (D40 (b)). Task E and the screens of wave 3 handle them. D41 (m) asks a screen test for PLAT-11 and CHK-01a to CHK-01c. |
| PLAT-30, PLAT-31 | L37: "In the first version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet." | No | Not D. Metric or Imperial is in the database (task E). No screen of M4 shows a pressure or a depth (D40 (n), map E15). See open point O7. |

---

## 3. What the decisions already fix

- **D40 (b):** "The diver's name, the default unit and Metric or Imperial are in the database, so that they travel with an export. The theme, the language and the choices of the shell (the disclaimer, a dismissed toast) stay in `shared_preferences`: the application needs them for its first frame, before the database is open, and they belong to the phone."
  - D stores the theme, the language and the dismissed translation notice through `SettingsStore`.
  - D does not touch `MeasurementSystem`, `DiverSettings` or `diverName` (`lib/data/db/local_database.dart` L570 to L613 and L2078 to L2096): those are task E.
- **D40 (m):** "The language setting offers "the language of the phone", which is the default, and the five languages; a change applies at once, also when the phone changes its language while the application runs. A dismissed notice on translations does not come back, also after a change of language. The theme setting has three values (the phone, light, dark); high contrast follows the phone."
  - An absent or unreadable value means "the phone".
  - "The phone" maps to `MaterialApp.locale = null`. WidgetsApp then follows `didChangeLocales` by itself.
  - A choice updates the state in memory and notifies before it is persisted.
  - The dismissal is one boolean, not one per language.
  - The theme maps to `ThemeMode.system`, `light` or `dark`. The four themes stay as they are, so high contrast keeps following the phone.
  - This decision also settles the two unlabelled questions of `docs/step-7/questions-for-arnaud.md` L277 and L278 (see open point O8).
- **D40 (n):** "Metric or Imperial is stored and shown as a setting; it changes nothing else until a checklist has a depth." That is task E plus wave 3; D does nothing for it.
- **D40 (o):** "Every new text of M4 is a draft in the translation files". D adds no text: no `.arb` change and no label.
- **D41 (e):** "The settings of later milestones that the plan names (what the end of a timer does, M6; the delay of the offer to redo the positive check, default P27; forcing full brightness, default P14) belong to the phone, like the theme: `shared_preferences`. The table of the diver's settings keeps one column per setting."
  - D prepares nothing in code. It adds no key, no storage name and no default.
  - P27's "6 hours" and P14's "off at first" are proposed defaults of later milestones, and a reserved storage name is pinned forever.
  - D may add one sentence to the doc of `SettingKey` saying that these settings will come here (see open point O5).
- **D6 and D30:** the shell settings sit behind our interface (`SettingsStore`), and no other code touches shared_preferences.
- **D9:** "no screen, dialog or sheet can show before "Accept"". The theme and language wait must keep the navigator off stage, exactly as the gate does now.
- **D13 and U12:** a language the application does not have falls back to English. This must stay true when the setting is "the phone".
- **D20:** D decides the engineering. The presentation (order of the choices, names of the languages, the toast) is wave 3.
- **"Kept for the next waves of M4", wave 2:** only "The settings of later milestones ... live in `shared_preferences` (D41 (e))" concerns D. The other bullets belong to E, to F or to the review:
  - E: the repository of units and cells; `LevelEditor` and D42 (d); `imperial` and `metric` in the kept file; the `/tmp/ccr_db_test_*` folders.
  - F: the import test with an `export` (`test/platform`).
  - The first reviewer: the faults of the last small round on A.

**Do D40, D41 and D42 conflict for this task?** None of their letters contradict each other. One tension of engineering: "the application needs them for its first frame" (D40 (b)) against `startApplication`, which never waits before `runApp`. The first frame is the empty cover page of the gate. The choices are read while that page shows, within the existing time limit, so nothing of the application is seen in the wrong theme or language (open point O1).

---

## 4. What to build

### Files to change
1. `lib/data/settings/settings_store.dart`
   - Give `themeMode` and `language` their meaning: a `String`, absent meaning "the phone". Keep both storage names.
   - Add `translationNoticeDismissed('notice.translationDismissed')`, a bool. Its name is open point O4.
2. `lib/data/settings/settings_repository.dart`: six methods, in the style of the existing pair.
   - `Future<ThemeChoice> themeChoice()`: an absent value gives `ThemeChoice.phone`. An unknown string, a wrong type, a failure or a timeout gives `phone` and a warning log. The value is never logged; use `LogField.kind` only for our own enums.
   - `Future<bool> setThemeChoice(ThemeChoice choice)`: `phone` removes the key, the others write their storage name. Returns whether it was kept; a failure is logged.
   - `Future<LanguageChoice> languageChoice()` and `Future<bool> setLanguageChoice(LanguageChoice choice)`: the same rules.
   - `Future<bool> translationNoticeDismissed()`: absent, failure or timeout gives `false`, so the notice shows again. That is the side that says more.
   - `Future<bool> dismissTranslationNotice()`: writes `true`. There is no undo, because D40 (m) says it never comes back.
3. `lib/app.dart`
   - Add `ChangeNotifierProvider<ShellSettings>(create: (c) => ShellSettings(settings: c.read<SettingsRepository>())..load())`, placed after `SettingsRepository`.
   - Wrap `MaterialApp` in a `Consumer<ShellSettings>` (or a `Builder` with `context.watch`) that gives:
     - `themeMode: shell.themeMode`;
     - `locale: locale ?? shell.locale`, or `shell.locale` alone if the parameter is dropped (open point O2).
   - Update the class doc: "the theme follows the phone ... until the settings of milestone M4".
   - Leave every other provider as it is.
4. `lib/ui/disclaimer/disclaimer_gate.dart`: keep the empty cover while `status == loading` **or** `!context.select<ShellSettings, bool>((s) => s.loaded)`. This is about two lines; the choice is open point O1. Nothing else in `lib/ui` changes.
5. `lib/startup/start_up.dart`: only its doc, and the `locale` parameter if O2 removes it.

### Files to create
6. `lib/data/settings/shell_choices.dart`
   - `enum ThemeChoice { phone('phone'), light('light'), dark('dark') }`, with `final String storageName` and `ThemeMode get themeMode`.
   - `enum LanguageChoice { phone('phone'), english('en'), french('fr'), spanish('es'), german('de'), polish('pl') }`, with `storageName`, `Locale? get locale` (null for `phone`) and `static LanguageChoice? fromStorageName(String)`. `ThemeChoice` gets the same.
   - No text a diver reads. The order shown on screen is wave 3's.
7. `lib/data/settings/shell_settings.dart`: `class ShellSettings extends ChangeNotifier`.
   - `ShellSettings({required SettingsRepository settings})`
   - `bool get loaded`
   - `ThemeChoice get theme` and `ThemeMode get themeMode`
   - `LanguageChoice get language` and `Locale? get locale`
   - `bool get translationNoticeDismissed`
   - `Future<void> load()`: idempotent (`_loading ??=`). It reads the three values in parallel; each is bounded by `readTimeLimit`, so the whole load is too. It notifies once and has a `_disposed` guard.
   - `Future<bool> chooseTheme(ThemeChoice)` and `Future<bool> chooseLanguage(LanguageChoice)`:
     - apply in memory and notify at once;
     - then persist through a serialized write chain, so two fast taps are stored in order;
     - return whether the choice was kept; on `false` the choice stays applied for this run;
     - a choice equal to the present one does nothing and returns `true`.
   - `Future<bool> dismissTranslationNotice()`: the same pattern.
   - A choice made before `load()` ends wins: the late answer of the load does not overwrite it.

### Refusals and failures
- No method throws. A read failure is a warning in the log and gives the default.
- A failed write returns `false`.
- Wave 3 decides whether a screen says "could not be kept" (a text, so wave 3's).

### Left private
- The parsing of storage names, the write chain, the timeout handling.

### Order of work
1. Settle O1 to O5 (the main session).
2. `shell_choices.dart` and the store key, with the pin test.
3. The repository methods and their tests.
4. `ShellSettings` and its unit tests.
5. The wiring in `app.dart` and the gate.
6. The widget tests of the wiring, then the fixes to the existing tests (section 6).
7. `tools/check.sh`.

### What is left out, and why
- Any settings screen, view model of the settings screen, text or toast: wave 3 does them.
- The resolution of the effective language for the notifications. In wave 4 the scheduler takes `lookupAppLocalizations(Localizations.localeOf(context))` from inside the tree, so D adds no duplicate of Flutter's resolution of the locale.
- Which languages need TX9 (PLAT-35): see O6.
- Keys for M6, P14 and P27 (D41 (e)).
- Metric or Imperial, the name, the default unit: task E.

---

## 5. The tests

### A. `test/data/settings/settings_store_test.dart`
1. Extend the pin test (L92 to L105) with `translationNoticeDismissed`, and pin every `storageName` of `ThemeChoice` and `LanguageChoice` (`'phone','light','dark'`; `'phone','en','fr','es','de','pl'`).
   - Fault to try: rename `'phone'` to `'system'`; the test fails.

### B. `test/data/settings/settings_repository_test.dart`, new groups
2. An absent theme or language reads `phone` with nothing logged, and the dismissal reads `false`.
3. Each value written is read back. `phone` removes the key (`store.values` holds no entry).
4. An unknown string, an int under the key, a failing store or a slow store (timeout) each read `phone` or `false` with exactly one warning. The log never contains the stored string.
   - Faults to try: return `light` on failure; log the value; return `true` for the dismissal on failure.
5. A failed write returns `false`, logs, and leaves the old value in place.

### C. `test/data/settings/shell_settings_test.dart` (new)
6. `load` sets `loaded`, notifies once, and reads each key once (a counting store).
7. `chooseTheme` and `chooseLanguage` notify before the write completes; use a store whose write is held by a completer.
   - Fault to try: notify after the write.
8. A choice made while `load` is pending is not overwritten by the late load.
9. Two quick choices are stored in the order they were made, with writes delayed in reverse.
10. Dispose during load: no error.
11. The set of the `locale` of `LanguageChoice` (without `phone`) equals `AppLocalizations.supportedLocales`. Name PLAT-13 beside its sentence.
    - Fault to try: drop Polish.

### D. Widget tests of the wiring (new file, e.g. `test/app/shell_settings_wiring_test.dart`)
12. CHK-01d "the possibility to select dark/light/system mode" (quote L165 whole or that part, as `units_cells_settings_test.dart` L44 and L92 do).
    - For each of the 3 stored choices × phone brightness light/dark × high contrast on/off, `Theme.of(context).colorScheme` under the home screen equals `pickTheme(...)`. This is R8.5 of uiux.md.
    - Faults to try: hard-code `ThemeMode.system`; map `dark` to `light`; drop `highContrastDarkTheme`.
13. CHK-01d: `chooseTheme(dark)` on the running application changes the theme at the next frame, without a new start. A new `startApp` on the same store keeps it.
    - Fault to try: skip the write; the new start fails.
14. CHK-01f "and the language":
    - With the phone in German and the stored choice `french`, the home and disclaimer texts are French.
    - `chooseLanguage(spanish)` changes them at once.
    - `chooseLanguage(phone)` gives German again.
    - The choice survives a new start.
    - Fault to try: `locale: null` hard-coded.
15. PLAT-36 "The application follows the language of the phone.": with the choice `phone`, changing `tester.platformDispatcher.localesTestValue` from fr to de while the application runs changes the texts. With the choice `french`, the same change does not.
    - Present behaviour of D40 (m), a decision and not a requirement: say so in the name.
16. PLAT-13: with the choice `phone` and the phone in Japanese, the application is in English. With an unknown stored language string, it follows the phone; that is an engineering choice of O3, not a requirement, so the test quotes no sentence for it.
17. The dismissal survives a change of language (fr to es by setting, then by phone) and a new start. Quote D40 (m) as a decision, not as a requirement.
    - Fault to try: key the flag per language.
18. While the theme or the language is being read, nothing of the application is shown and no `Text` is found. Use a store that holds `readString`; once it answers, the disclaimer shows in the stored language.
    - A store that never answers `readString` shows the disclaimer at the time limit, in the phone's language and theme.
    - Fault to try: the gate ignores `loaded`.
19. Nothing is written at start: `store.values` is unchanged after `startApp` on an empty store.

### E. Existing tests to adjust
20. `test/ui/disclaimer/disclaimer_test.dart` L579 (`failing = true`): with three more failed reads, assert the disclaimer warning by message (`where((e) => e.message.contains('disclaimer'))`) and that every entry is a warning. Do not delete the assertion.
21. `test/ui/screens_test.dart` and `localization_test.dart` stay valid if O2 keeps `locale`. If O2 drops it, they seed `SettingKey.language` instead.
22. Optionally, add a 200% text pass with a stored `dark` choice to `screens_test.dart`. Not needed by D.

### Tests that rest on an open question
- None rests on a diving question.
- Tests 16 (unknown value means the phone) and 17 (one flag) are decisions of the main session (O3, D40 (m)). Name them "decision D40 (m)" or "engineering choice", never as a requirement.

---

## 6. Shared files and the other two tasks

### Files that are not D's own and that D changes
- `test/ui/disclaimer/disclaimer_test.dart` (L579 only) and `lib/ui/disclaimer/disclaimer_gate.dart` (O1). Wave 3 does not plan to touch the disclaimer, but the main session should say D owns both in wave 2.
- `lib/startup/start_up.dart`: only if O2 drops `locale`. E owns `lib/startup/application_data.dart` only.
- **D must not edit `test/support/app_fixtures.dart`.** If E adds a method to `ApplicationData`, E must edit `FixedApplicationData` there. D puts its own helpers (a slow `readString` store, a store with a stored theme) in its own test files.
- No change for D in `pubspec.*`, `tools/check.sh`, `.arb` files, `lib/navigation`, `docs/step-7/gates.md` or `tools/coverage-exclusions.txt`. `shared_preferences` is already a dependency.

### What D needs from E and F
- Nothing.

### What D leaves to E
- Everything in the database: the name, the default unit, Metric or Imperial (`DiverSettings`, `MeasurementSystem`), and their repository for the screens.
- E must not touch `lib/app.dart`.
- The provider of E's repository for the screens:
  - **Recommended:** E exposes it the way `CellRulesData` is exposed (an interface that `DatabaseApplicationData` implements), and wave 3, or the main session at the merge, adds the one line `if (data case final X x) Provider<X>.value(value: x)` to `app.dart`.
  - If the main session wants it in wave 2, E names the interface in its brief and D adds that line after E is merged.
- D keeps `Provider<ApplicationData>` and `Provider<CellRulesData>` unchanged. Whether screens may still reach `DiverData.database()` through `ApplicationData` (D42 (d)) is E's import test, not D's.

### What D leaves to F
- Everything about notifications.
- F takes its texts from outside, and D gives F nothing.
- For wave 4, "in the language of that moment" (D40 (l)) is `Localizations.localeOf` below `MaterialApp`, which D's wiring makes reflect the setting. D40 (l) asks for no new scheduling on a change of language, so D offers no "language changed" event.

### What wave 3 gets from D
- `context.watch<ShellSettings>()`, with `theme`, `language`, `translationNoticeDismissed`, `chooseTheme`, `chooseLanguage` and `dismissTranslationNotice`.
- `ThemeChoice.values` and `LanguageChoice.values`.
- The labels, the order of the choices, the TX9 toast, the TX9 line and any "could not be kept" message are wave 3's.

---

## 7. Open points for the main session

- **O1. How the first frame waits for the theme and the language.**
  - (a) The `DisclaimerGate` also waits for `ShellSettings.loaded`: about two lines in `lib/ui/disclaimer`.
  - (b) A second wrapper in `app.dart` that copies the off-stage logic of the gate.
  - (c) Build with the phone's defaults and switch: the disclaimer may flash in the wrong language.
  - (d) `deferFirstFrame` until the settings are read: untested territory with `flutter test`.
  - **Recommend (a):** one cover and one rule (D9). It is bounded by the same 5 s limit. The empty page may still be drawn for a few ms in the phone's brightness, which is acceptable.
- **O2. The `locale` parameter of `UniversalCcrChecklistApp` and `startApplication`.**
  - (a) Keep it, documented as "a language forced by a test, winning over the setting; `main.dart` never gives it".
  - (b) Remove it, and seed `SettingKey.language` in the fixtures.
  - **Recommend (a) for wave 2:** about 12 call sites in 5 test files, plus `app_fixtures.dart`, which E may be editing. The new tests exercise the stored setting directly. Revisit when the fixtures are free.
- **O3. An unknown stored value** (a later version's sixth language, a downgrade, corruption).
  - (a) Read it as "the phone" with a warning.
  - (b) Read it as English.
  - **Recommend (a):** "the phone" is the default of D40 (m), and the phone's language already falls back to English.
- **O4. Storage forms.** Recommend:
  - strings (`'phone'`, `'light'`, `'dark'`; language codes), not ints;
  - "the phone" as an absent key;
  - the new key `notice.translationDismissed` (bool).
  - Strings also keep `_SlowStore` and `_SilentStore` (which slow `readInt` only) and `log.entries.single` at L530 valid.
- **O5. D41 (e) in wave 2.**
  - (a) Nothing.
  - (b) One doc sentence on `SettingKey` saying that the settings of M6, P14 and P27 come here.
  - (c) Reserve keys now.
  - **Recommend (b):** a reserved name is pinned forever and no milestone has designed those values yet.
- **O6. Which languages show TX9** (Spanish, German and Polish, from REQUIREMENTS.md L38 / PLAT-35).
  - (a) Wave 3 holds it beside the toast.
  - (b) D adds a property to `LanguageChoice`.
  - **Recommend (a):** it is a presentation rule tied to a text, and wave 3 owns texts. If (b), the property must quote L38.
- **O7. PLAT-30 and PLAT-31 in the gate of M4.** No screen of M4 shows a pressure or a depth (D40 (n)), so no honest test proves them now.
  - (a) A settings-screen test in wave 3 that only shows the setting.
  - (b) A line in `tools/gate-exceptions.txt` until M5 (pressures) and the sheets (depths).
  - (c) Move them in the coverage table.
  - **Recommend (b) for PLAT-31** (no depth exists in the file format), with its reason. For PLAT-30, prove it in M5 on the run screen, also through (b) until then. This is not D's to write; the main session edits these files.
- **O8.** `docs/step-7/questions-for-arnaud.md` L277 and L278 still list two unlabelled questions "At the milestone of the settings (M4)": the toast after the phone's language changes, and changing language at once. D40 (m) decides both. The main session may mark them as decided by D40 (m), which Arnaud can overrule. D does not edit that file.
- **O9. Where `ShellSettings` lives.**
  - (a) `lib/data/settings/` (D's folder; a listenable at the repository layer that `MaterialApp` reads).
  - (b) `lib/ui/settings/`, a view model, which is wave 3's folder.
  - **Recommend (a).** The settings screen of wave 3 may add its own view model over it and E's repository.
- **O10. A failed write of a theme or language choice.**
  - (a) Keep it applied for this run and return `false`, as `accept()` does.
  - (b) Revert it.
  - **Recommend (a):** the diver sees what they chose, and wave 3 may say that it was not kept.

---

## 8. Questions for Arnaud

None. Task D touches no diving content.

---

## 9. What I did not read or could not settle

- I did not run any test. That WidgetsApp follows a runtime change of `localesTestValue`, and that `TestPlatformDispatcher` notifies on it, is from my knowledge of the Flutter SDK, not checked in the 3.50.1 sources on this machine. The implementer should confirm it with test 15 first.
- I did not read `test/ui/home/home_screen_test.dart` beyond its `locale:` uses, `test/theme/large_text_test.dart`, or `integration_test/durable_saving_test.dart` and `cell_notification_test.dart`. They build through `startApp` or `startApplication`, so they should only gain the extra reads; the implementer should run them.
- I did not read the briefs of tasks E and F, which are mapped at the same time. Section 6 states D's side only.
- I did not check whether `tools/coverage.py` needs anything for the new files. Both are reached by the tests listed.

### Critical files for implementation
- /home/arnaud/Code/universal-ccr-checklist/lib/data/settings/settings_store.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/data/settings/settings_repository.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/app.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/ui/disclaimer/disclaimer_gate.dart
- /home/arnaud/Code/universal-ccr-checklist/test/ui/disclaimer/disclaimer_test.dart
