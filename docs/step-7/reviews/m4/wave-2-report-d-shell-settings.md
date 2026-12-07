## M4, wave 2, task D: the theme and language settings and how they are wired in

The theme, the language and the dismissed notice on translations are now stored, `MaterialApp` follows them, and the first frame waits for them under the disclaimer cover. `tools/check.sh` exits 0 on the last commit and the tree is clean. My tests name no requirement, as D43 (af) asks.

### tools/check.sh
Run on commit `95dcca7`, with no uncommitted changes. Exit code 0. Last lines:
```
test report: 89 suites, 1 skipped test(s), 1 allowed
coverage: 7695 of 7877 lines = 97.69% (minimum 85%), 82 files under lib/, 8 excluded
== integration tests on the Linux target
00:51 +4: All tests passed!
PASS
```
The script ran the integration tests on the Linux target itself. Full log: /tmp/claude-1000/s/255942815893/scratchpad/m4w2-d/check.log

### python3 -I tools/gate.py M4
`M4: 32 requirements, 13 not proven`. This is unchanged from before, as intended: my tests name no requirement. I searched my four test files for requirement numbers and found none.

### Worktree
- Path: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_44d224c3-b5c-1
- Branch: `worktree-wf_44d224c3-b5c-1`
- Started from `018d102`, ended on `95dcca7`. Two commits:
  - `35dc33f`: the code, the store, repository and settings tests, and the change to the disclaimer test.
  - `95dcca7`: the wiring tests, a fix to one test fixture, the comments in `start_up.dart`, and `docs/step-7/shell-settings.md`.
- `git status --short`: empty.

### What I built
1. **Storage keys** (`lib/data/settings/settings_store.dart`, commit 35dc33f):
   - `themeMode` and `language` keep their existing storage names and now have a meaning: a stored word, or no value meaning "the phone".
   - New key `translationNoticeDismissed` stored as `'notice.translationDismissed'` (a boolean), the name D43 (e) gives.
   - The comment of `SettingKey` says that the settings of later milestones come here, and reserves no key for them (D41 (e), D43 (f)).
   - Tests: the storage names never change; every stored word never changes.
2. **The choices** (`lib/data/settings/shell_choices.dart`, new):
   - `ThemeChoice {phone, light, dark}` with `storageName` (`null`, `'light'`, `'dark'`) and `themeMode`.
   - `LanguageChoice {phone, english, french, spanish, german, polish}` with `storageName` (`null`, `en`, `fr`, `es`, `de`, `pl`) and `locale` (null for `phone`).
   - Both have `fromStorageName`.
   - A test holds the five locales equal to `AppLocalizations.supportedLocales`.
3. **Six repository methods** (`lib/data/settings/settings_repository.dart`): `themeChoice`, `setThemeChoice`, `languageChoice`, `setLanguageChoice`, `translationNoticeDismissed`, `dismissTranslationNotice`.
   - No value: "the phone", or `false` for the notice, with nothing logged.
   - An unknown word, a wrong type, a failure or a timeout: "the phone" or `false`, with one warning.
   - Each warning is a fixed sentence plus a field naming the key (`LogField.kind('setting', key)`); the value is never logged.
   - "The phone" is kept by removing the key.
   - A failed write returns false, logs a warning and leaves the old value. No method throws.
   - Tests: 8 new ones in `settings_repository_test.dart`.
4. **`ShellSettings`** (`lib/data/settings/shell_settings.dart`, new), a `ChangeNotifier`:
   - `load()` can be called more than once; it reads the three values in parallel and notifies once.
   - A choice applies and notifies at once, then is written; writes are queued in the order the choices were made.
   - Each choice returns whether it was kept; one that could not be kept stays applied (D43 (i)).
   - A choice or a dismissal made before the load ends is not overwritten by the load.
   - Closing it during the load is safe.
   - Tests: 13 in `test/data/settings/shell_settings_test.dart`.
5. **Wiring** (`lib/app.dart`):
   - A `ChangeNotifierProvider<ShellSettings>` sits after `SettingsRepository`.
   - `MaterialApp` is built inside a `Builder` that rebuilds only on a change of theme or language: `themeMode` comes from the setting, and `locale` is the `locale` parameter if a test gives one, otherwise the chosen language.
   - The four themes are unchanged, so high contrast follows the phone in every mode.
   - Nothing is written at start.
6. **The cover** (`lib/ui/disclaimer/disclaimer_gate.dart`): it shows the empty page while the disclaimer or `ShellSettings.loaded` is pending, and opens the application only when both are done (D43 (b)).
7. **`lib/startup/start_up.dart`**: comments only. They say that the theme and language are read at start, and that `locale` is a language forced by a test, which `main.dart` never gives (D43 (c)).
8. **Wiring tests** (`test/app_shell_settings_test.dart`, 30 tests, commit 95dcca7):
   - Theme:
     - The three choices, with phone brightness light or dark and high contrast on or off, give the `colorScheme` that `pickTheme` picks.
     - A theme chosen while the app runs applies at once and survives a new start.
     - With "the phone", a change of the phone's brightness applies; with a theme chosen, it does not.
   - Language:
     - Each stored language beats the phone's, on the disclaimer and on the home screen.
     - A language chosen while the app runs applies at once; choosing "the phone" gives the phone's language again; the choice survives a new start.
     - A language chosen on the disclaimer applies to it at once.
     - With "the phone", a change of the phone's language while the app runs applies at once; with a language chosen, it does not (D40 (m)).
     - A phone in Japanese gets English.
     - An unknown stored language follows the phone.
     - The `locale` given by a test wins over the setting.
   - The notice dismissal survives changes of language (by the settings and by the phone) and a new start.
   - First frame:
     - While the reads are held, no `Text` is shown and the home screen stays hidden; then the disclaimer shows in the stored language and theme.
     - When the reads never answer, the disclaimer shows at the time limit in the phone's language and theme.
   - Nothing is written at start.
9. **`docs/step-7/shell-settings.md`** (D43 (v)): what is stored and under which names, what each failure case means, how the first frame waits, and what wave 3 and wave 4 get.

### Existing tests I changed
- `test/ui/disclaimer/disclaimer_test.dart`, the test "a setting that cannot be read shows the disclaimer" (was L579). With a failing store, the start now logs three more warnings (theme, language, notice), so `log.entries.single` failed. It now checks:
  - that the only entry mentioning the disclaimer contains `'Could not read'`;
  - that every entry is a warning.

  The tests the map lists at L530 and L531 still pass unchanged, because `_SlowStore` slows only `readInt`.
- `test/data/settings/settings_store_test.dart` (mine): the storage-name test gains the new key.
- No other existing test needed a change.

### Where I left the map
- **"The phone" has no storage name.** The map proposed the word `'phone'`. D43 (e) says "the phone" is an absent key, so a stored word for it would never be written. A stored `'phone'` is therefore an unknown word: it reads as "the phone" with a warning.
- **A choice equal to the present one is still written.** The map said it "does nothing and returns true". It does not notify, but it does write. Without the write, a choice made before the load ends could be lost to the load, and a choice that failed could not be tried again. The test "a choice equal to the present one does not notify, and is kept again" holds this.
- **Log messages are fixed sentences** with a `setting=<key>` field, instead of a message built per setting. `app_log.dart` asks for a constant sentence.
- **No requirement is named.** The map listed CHK-01d, CHK-01f, PLAT-13 and PLAT-36 for my tests; D43 (af) and the brief say D's tests name none. Tests quote sentences of REQUIREMENTS.md ("English by default…", "The application follows the language of the phone.") without numbers.
- **Writes have no time limit.** A timeout could let two writes of one key land out of order. This is stated in the documentation.

### Faults tried
I applied each fault to a copy of the project in my scratch folder and ran the tests named. Every fault made at least one test fail. Logs: /tmp/claude-1000/s/255942815893/scratchpad/m4w2-d/faults/ and faults-summary.txt.

| Fault | Tests that failed |
|---|---|
| F1: storage name `dark` changed to `night` | storage-word pin; "kept under their own keys" |
| F2: `themeMode` hard-coded to system | 7 theme wiring tests |
| F3: `locale` ignores the setting | 10 language wiring tests |
| F4: the home screen opens before the theme and language are read | "with the disclaimer skipped, the home screen does not show before they are read" |
| F4b: the cover shows the disclaimer before they are read | all 3 first-frame tests |
| F5: notify after the write | "applies and notifies before it is kept"; "two quick choices… in order" |
| F6: no write queue | "two quick choices are kept in the order they were made" |
| F7: the load overwrites a choice made meanwhile | "a choice made while the load is pending…" (first passed undetected; see below) |
| F8: unknown word read as light | "a word this version does not know reads as the phone…" |
| F9: the word is logged | the same test |
| F10: a failed dismissal read gives true | 6 repository and settings tests |
| F11: the load forgets a dismissal made meanwhile | "a dismissal made while the load is pending stays…" (first passed undetected; see below) |
| F12: dark mapped to `ThemeMode.light` | the mode test; two wiring tests |
| F13: Polish removed | the store test fails to compile |
| F13b: Polish given code `pt` | the word pin; "exactly the five languages" |
| F14: the theme is not written | 3 repository tests; "kept for the next start" |
| F15: no high-contrast dark theme | 3 theme wiring tests |
| F16: a choice equal to the present one is not written | "…is kept again" |
| F17: the three reads made one after the other | "the three values are read at the same time" |
| F18: the load writes what it read | 7 tests, including "nothing is written at start" |
| F19: a failed write reverts the choice | "a choice that cannot be kept stays applied…" (my first version of this fault was wrongly written and changed nothing) |
| F20: "the phone" written as a word | 5 tests |
| F21: the phone's language read once at start | 4 tests, including the runtime change of the phone's language |

F7 and F11 first passed undetected. The held test store read its value after it was released, so it saw the write made meanwhile. I changed the fixture so that a held read answers with the value at the moment it was asked, and both faults then failed.

### Decisions taken
- `ShellSettings`, `ThemeChoice` and `LanguageChoice` live in `lib/data/settings` (D43 (h)).
- "The phone" has a null storage name.
- Log messages are fixed sentences with a field naming the key, never the value.
- A choice equal to the present one does not notify but is written.
- Writes are queued in order and have no time limit.
- `MaterialApp` sits in a `Builder` that rebuilds only on a change of theme or language.
- A dismissal is never undone by the load.
- A notice read that fails gives `false`, so the notice shows again.
- An unknown or wrongly typed value is left in the store, not rewritten.

### API for the next waves
- **The settings screen (wave 3):**
  - Read: `context.watch<ShellSettings>()` gives `theme`, `language`, `translationNoticeDismissed`, `loaded`, `themeMode` and `locale`.
  - Choices: `ThemeChoice.values` and `LanguageChoice.values`.
  - Examples:
    - `final kept = await context.read<ShellSettings>().chooseTheme(ThemeChoice.dark);`
    - `await context.read<ShellSettings>().chooseLanguage(LanguageChoice.french);`
    - `await context.read<ShellSettings>().dismissTranslationNotice();`
  - Each returns `Future<bool>`: false means not kept, but still applied for this run.
  - Wave 3 owns the labels, their order, the TX9 notice and which languages show it, and any "could not be kept" message.
- **The scheduler (wave 4):**
  - The current language is `Localizations.localeOf(context)` below `MaterialApp`, e.g. `lookupAppLocalizations(Localizations.localeOf(context))`.
  - To re-run on a change of the language chosen (D43 (ac)): `context.read<ShellSettings>().addListener(...)` and compare `language`.
  - `ShellSettings` does not notify when the phone changes its own language while the setting is "the phone". Wave 4 needs `WidgetsBindingObserver.didChangeLocales` for that case.

### Changes needed in files that are not mine
None.

### What I did not do
- No settings screen or view model, no texts, no TX9 notice.
- Nothing for the diver's name, the default unit or Metric/Imperial (task E), and nothing about notifications.
- No provider for E's repositories (wave 3).
- No test names CHK-01d, CHK-01f, PLAT-30 or PLAT-31 (D43 (af), (j)).
- I did not add a stored-dark pass at 200% text to `screens_test.dart` (the map calls it optional).
- No device was started.

### Questions for Arnaud
None.
