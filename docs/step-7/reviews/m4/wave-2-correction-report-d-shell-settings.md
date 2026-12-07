# M4 wave 2, task D: correction round (D45 (a) to (c), and the reviewer's remark on fault R7)

All five corrections are done. `tools/check.sh` exits 0 on the last commit, 466633c, with a clean tree. Each of the reviewer's 18 faults still fails at least one test on that commit.

## Checks
- **`tools/check.sh`**, run in the worktree on 466633c: **exit 0**.
  - Last lines: `test report: 89 suites, 1 skipped test(s), 1 allowed`; `coverage: 7695 of 7877 lines = 97.69% (minimum 85%), 82 files under lib/, 8 excluded`.
  - The integration tests ran on Linux inside it and ended with `00:29 +4: All tests passed!`, then `PASS`.
  - Log: /tmp/claude-1000/s/255942815893/scratchpad/m4w2-d/check-correction.log
- **`python3 -I tools/gate.py M4`**: `M4: 32 requirements, 13 not proven`. This is unchanged; no new test names a requirement.
- **Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_44d224c3-b5c-1, branch worktree-wf_44d224c3-b5c-1.
  - Started from 3abcabe and ended on 466633c, with four new commits: 223583c, 7ffa82a, a199398, 466633c. Nothing was amended, merged or pushed.
  - `git status --short` is empty.
- **Files changed:** docs/step-7/shell-settings.md, lib/data/settings/shell_settings.dart (comments only), test/app_shell_settings_test.dart, test/data/settings/shell_settings_test.dart, test/ui/disclaimer/disclaimer_test.dart.
- **Scratch:** one copy of the project, at /tmp/claude-1000/s/255942815893/scratchpad/m4w2-d/copy. Its build and .dart_tool folders are deleted.
  - The reviewer's script is copied to /tmp/claude-1000/s/255942815893/scratchpad/m4w2-d/rv/run_faults.py. The only change is that it writes its logs beside itself.
  - Its results are in /tmp/claude-1000/s/255942815893/scratchpad/m4w2-d/rv/summary.txt and rv/R*.log.
  - /tmp/claude-1000/s/255942815893/scratchpad/m4w2-d/rv/one_fault.py runs one fault against chosen tests.

## The corrections

### 1. D45 (a), REVIEW M1: done, commit 223583c
- **Test:** test/ui/disclaimer/disclaimer_test.dart, "a setting that cannot be read shows the disclaimer".
- **What it asserts now:**
  - `expect(log.entries, hasLength(4))`, and every entry is a warning.
  - The single entry about the disclaimer still says "Could not read".
  - The three other entries say "Could not read a setting". Their fields, compared without order (the three reads run at the same time), are `setting=themeMode`, `setting=language` and `setting=translationNoticeDismissed`.
- **Reviewer's fault R28** (a duplicate warning at start): this test now fails with `Expected: an object with length of <4> ... Which: has length of <5>`.
  - In the full run it is one of 3 failing tests; before, only the 2 repository tests failed.
- **My own fault:** the read logs `setting=themeMode` for every key. The test fails with `Expected: equals ['setting=themeMode', 'setting=language', 'setting=translationNoticeDismissed'] ... Which: has no match for 'setting=language'`.

### 2. D45 (b), REVIEW S1: done, commit 7ffa82a
- **No change of behaviour.**
- **Comments:** the comments of `chooseTheme`, `chooseLanguage` and `dismissTranslationNotice` now say what happens when a write never answers:
  - a write has no time limit;
  - the choice is applied but not kept, and its future never completes;
  - a later choice of any key is applied too, but its write waits behind the stuck one, and its call never ends either;
  - so a screen draws a choice from this listenable and never waits on the call to draw it.
- **shell-settings.md, "A choice":** a new bullet says the same, followed by "**The rule for a screen:**". The example for wave 3 is reworded so that it does not contradict the rule: the result of the call is used only for a "could not be kept" message.
- **Test adopted from the reviewer's probe:** test/data/settings/shell_settings_test.dart, "a write that never answers leaves every later choice, of any key, applied and not kept, and none of their calls ends until it answers (a write has no time limit)".
  - It is a `testWidgets`, used only for its fake clock: one day passes in no time.
  - The calls are a theme, a language, a dismissal and a second theme. All are applied, with 4 notifications. No write and no stored value appears, and no call has ended.
  - Once the stuck write answers, the four calls end in order and the writes reach the store in order.
- **Faults:**
  - The queue removed (`final kept = write();`): this test and "two quick choices…" fail (`Expected: empty, Actual: [...]`).
  - A 5-second time limit on the returned result (the reviewer's optional alternative): this test fails with `Expected: empty, Actual: ['theme', 'language', 'notice', 'theme again']`.
- **Reviewer's probe** (hung_write_probe_test.dart), run on the copy of 466633c: `00:02 +1: All tests passed!`. The behaviour it shows is unchanged, as D45 (b) asks.

### 3. D45 (c), REVIEW S2: done, commit a199398
- **shell-settings.md, "The scheduler (wave 4)"**, rewritten. It now says:
  - `ShellSettings` does not notify when the phone changes its own language while the setting is "the phone".
  - It also notifies on a change of theme, on a dismissal, and once at the end of `load`.
  - Until `loaded` is true, the language is "the phone" whatever is kept, so nothing may be scheduled "in the language of that moment" before that.
  - `ShellSettings` is created inside the widget tree, by a provider of `UniversalCcrChecklistApp`, so code wired into `startApplication` cannot reach it.
  - The recommendation for wave 4: run the scheduler from a widget below `MaterialApp` (for instance in its `builder`, beside the `DisclaimerGate`) that reacts in `didChangeDependencies` when `Localizations.localeOf(context)` changes, after `ShellSettings.load()` has ended. `load()` is safe to call more than once.
- **That `load()` is safe to call more than once** was already held by "the load reads each kept value once, notifies once, and writes nothing" (it calls `load` three times). I added "a load asked again after a choice reads nothing, notifies no one, and leaves the choice", which is how wave 4 will call it.
- **Fault** `load() => _loading = _load()` (no memo): both tests fail (`Expected: same instance as <Instance of 'Future<void>'>`; `Expected: <0> Actual: <1>`).

### 4. REVIEW, remark on fault R7: done, commit 466633c
- **Test:** test/app_shell_settings_test.dart, two new cases: "with the theme and the language kept as those of the phone (the defaults) and read after the disclaimer, the disclaimer shows once they are read" and the same with "the home screen".
  - The store holds no theme and no language, and only the reads of text are held.
  - The test asserts that the disclaimer model already has its answer (`mustAccept` / `accepted`) while `ShellSettings.loaded` is false and no `Text` is drawn.
  - Once the reads answer, the disclaimer or the home screen shows in English (the phone of the test).
- **Fault R7** (`read` instead of `select`): both new tests fail with `Found 0 widgets with type "DisclaimerScreen"` / `"HomeScreen"`, as well as the time-limit test as before.

### 5. The 18 faults of the reviewer, on 466633c: done
Every fault exits 1 with at least one failing test.

| Fault | Failing tests |
|---|---|
| R1 | 2 |
| R2 | 5 |
| R3 | 1 |
| R4 | 1 |
| R5 | 1 |
| R6 | 1 |
| R7 | 3 (the 2 new tests and the time-limit test) |
| R8 | 6 |
| R9 | 2 |
| R10 | 2 |
| R12 | 1 |
| R13 | 2 |
| R17 | 8 |
| R24 | 2 |
| R25 | 3 |
| R26 | 19 |
| R27 | 2 |
| R28 | 3 (the disclaimer test among them now) |

## Decisions taken
- The test of the stuck write is a `testWidgets`, only for its fake clock. A day passes, so a time limit on the result of any length under a day fails it; the probe's real 2-second wait would not catch the 5-second time limit.
- The text about a stuck write is written out in each of the three method comments rather than shared through a dartdoc macro, so that each comment says it in the source.
- The four log entries are compared without order, because the disclaimer read and the three shell reads run at the same time.

## The API that the next waves use (unchanged in this round; exact signatures)
lib/data/settings/shell_choices.dart:
```dart
enum ThemeChoice { phone(null, ThemeMode.system), light('light', ThemeMode.light), dark('dark', ThemeMode.dark);
  final String? storageName; final ThemeMode themeMode;
  static ThemeChoice? fromStorageName(String storageName) }
enum LanguageChoice { phone(null), english('en'), french('fr'), spanish('es'), german('de'), polish('pl');
  final String? storageName; Locale? get locale;
  static LanguageChoice? fromStorageName(String storageName) }
```
lib/data/settings/shell_settings.dart:
```dart
class ShellSettings extends ChangeNotifier {
  ShellSettings({required this._settings});   // SettingsRepository
  bool get loaded;
  ThemeChoice get theme;
  ThemeMode get themeMode;
  LanguageChoice get language;
  Locale? get locale;
  bool get translationNoticeDismissed;
  Future<void> load();                         // memoised: later calls return the first reading
  Future<bool> chooseTheme(ThemeChoice choice);
  Future<bool> chooseLanguage(LanguageChoice choice);
  Future<bool> dismissTranslationNotice();
  void dispose();
}
```
lib/data/settings/settings_repository.dart:
```dart
const Duration defaultSettingsReadTimeLimit = Duration(seconds: 5);
class SettingsRepository {
  SettingsRepository({required this._store, required this._log, this.readTimeLimit = defaultSettingsReadTimeLimit});
  final Duration readTimeLimit;
  Future<int?> disclaimerDoNotShowForVersion();
  Future<bool> setDisclaimerDoNotShowForVersion(int? version);
  Future<ThemeChoice> themeChoice();
  Future<bool> setThemeChoice(ThemeChoice choice);
  Future<LanguageChoice> languageChoice();
  Future<bool> setLanguageChoice(LanguageChoice choice);
  Future<bool> translationNoticeDismissed();
  Future<bool> dismissTranslationNotice();
}
```
lib/data/settings/settings_store.dart:
```dart
enum SettingKey { legacyDisclaimerDoNotShowAgain('disclaimer.doNotShowAgain'), disclaimerDoNotShowForVersion('disclaimer.doNotShowForVersion'),
  themeMode('appearance.themeMode'), language('appearance.language'), translationNoticeDismissed('notice.translationDismissed');
  final String storageName; }
abstract interface class SettingsStore { Future<bool?> readBool(SettingKey key); Future<void> writeBool(SettingKey key, bool value);
  Future<int?> readInt(SettingKey key); Future<void> writeInt(SettingKey key, int value); Future<String?> readString(SettingKey key);
  Future<void> writeString(SettingKey key, String value); Future<void> remove(SettingKey key); }
class InMemorySettingsStore implements SettingsStore { InMemorySettingsStore([Map<SettingKey, Object> initial = const {}]);
  bool failing; Map<SettingKey, Object> get values; }
```
lib/data/settings/shared_preferences_settings_store.dart:
```dart
SharedPreferencesSettingsStore({this.keyPrefix = defaultKeyPrefix, SharedPreferencesAsync Function()? preferences}); static const String defaultKeyPrefix = 'settings.'; String nameOf(SettingKey key);
```
- **Wiring:** `UniversalCcrChecklistApp` provides `ShellSettings` above `MaterialApp`.
- **Wave 3:** draws from `context.watch<ShellSettings>()` and calls `context.read<ShellSettings>().chooseLanguage(LanguageChoice.french)`. It never waits on the call to draw the choice.
- **Wave 4:** a widget below `MaterialApp` follows `Localizations.localeOf(context)` and waits for `ShellSettings.load()` first.

## Changes needed in files that are not mine
None.

## What I did not do
- I did not change the behaviour of a stuck write: D45 (b) keeps it, so there is no time limit on the result.
- I started no device and ran no Android build.
- I did not touch lib/l10n, lib/navigation, lib/data/db, lib/data/repositories, lib/reminders or any .arb file.
- No test names a requirement.

## Questions for Arnaud
None.
