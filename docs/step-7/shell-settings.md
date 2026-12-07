# Step 7: the settings of the shell

Milestone M4, task D of its second wave, written by its implementer on 2026-12-06 (decision D43 (v) of [decisions.md](decisions.md)). The settings that belong to the phone and that the first frame needs: the theme, the language, and whether the notice on translations was dismissed. They are kept in `shared_preferences`, behind our own interface; the diver's name, the default unit and Metric or Imperial are in the database ([database.md](database.md); decision D40 (b)). Nothing here is a value of the domain and nothing here is a text a diver reads.

## Where things are

| Path | What |
|---|---|
| `lib/data/settings/settings_store.dart` | `SettingKey`, the keys and their storage names; `SettingsStore`, the interface; `InMemorySettingsStore`, for tests. |
| `lib/data/settings/shared_preferences_settings_store.dart` | The store of the application. The only code that touches `shared_preferences` (decisions D6, D30). |
| `lib/data/settings/settings_repository.dart` | `SettingsRepository`: each setting as a typed value, what an absent value and a failure mean, the time limit of a read, the log. |
| `lib/data/settings/shell_choices.dart` | `ThemeChoice` and `LanguageChoice`, the values of the two settings and the words they are kept as. |
| `lib/data/settings/shell_settings.dart` | `ShellSettings`, the listenable that `MaterialApp` follows (decision D43 (h)). |
| `lib/app.dart` | The wiring: `ShellSettings` is provided above `MaterialApp`, which takes its `themeMode` and its `locale`. |
| `lib/ui/disclaimer/disclaimer_gate.dart` | The cover of the first frame, which waits for the disclaimer and for `ShellSettings.loaded` (decision D43 (b)). |

## What is stored, and under which names

Every name is written under the prefix `settings.` of `SharedPreferencesSettingsStore`. The names are written out by hand and never change: a renamed value in the code keeps its name, and a change of a name would need a migration (`test/data/settings/settings_store_test.dart` pins them).

| Key (`SettingKey`) | Stored name | Type | Values |
|---|---|---|---|
| `themeMode` | `appearance.themeMode` | text | `light`, `dark`. Absent: the theme of the phone. |
| `language` | `appearance.language` | text | `en`, `fr`, `es`, `de`, `pl`. Absent: the language of the phone. |
| `translationNoticeDismissed` | `notice.translationDismissed` | boolean | `true` once dismissed. Absent: not dismissed. |

"The phone" is never written as a word: choosing it removes the key (decision D43 (e)). The dismissal is one value for every language, so that a dismissed notice does not come back after a change of language (decision D40 (m)). There is no way back for it. The two keys of the disclaimer (`disclaimer.doNotShowAgain`, never read, and `disclaimer.doNotShowForVersion`) are unchanged.

The five languages are those of `AppLocalizations.supportedLocales`; a test holds the two lists equal. Which languages show the notice on translations is not here: it is held beside its text by the settings screen (decision D43 (g)).

The settings of later milestones that belong to the phone (what the end of a timer does, the delay of the offer to redo the positive check, forcing full brightness) will come here as keys of their own when their milestone designs them (decisions D41 (e), D43 (f)). No name is reserved for them before.

## An absent value, an unknown word, a wrong type, a failure, a timeout

| What the store gives | Theme | Language | Dismissed notice | Log |
|---|---|---|---|---|
| Nothing (absent) | the phone | the phone | false | nothing |
| A word this version does not know (a later version, a downgrade, a damaged file) | the phone | the phone | (not a word) | one warning; the word is not logged, and it is left in the store |
| A value of another type | the phone | the phone | false | one warning, with the type of the error |
| An error of the store | the phone | the phone | false | one warning, with the type of the error |
| No answer within the time limit | the phone | the phone | false | one warning; a later answer is dropped |

The time limit is `defaultSettingsReadTimeLimit` (5 seconds, an engineering default that no one validated), the one of the disclaimer, given by the `settingsReadTimeLimit` parameter of `startApplication` and of `UniversalCcrChecklistApp`. A failed dismissal reads as false, so that the notice is shown once more: showing it again says more than hiding it. Each warning names the key (`setting=themeMode`, `setting=language`, `setting=translationNoticeDismissed`) and never the value: every value is a choice of the diver (`lib/core/log/app_log.dart`). No method of the repository throws.

A write that fails returns false, logs one warning (with the key, never the value) and leaves what was kept before. A write has no time limit, so that two writes cannot reach the store out of order: `ShellSettings` sends every write, of any key, through one queue.

## How the first frame waits

`startApplication` still calls `runApp` at once. The first frame is the empty page of the `DisclaimerGate`, with no text, over the navigator kept off stage. `ShellSettings.load` reads the three values at the same time, each within the time limit, while the disclaimer reads its own; the gate shows the disclaimer, or opens the application, only once both are done. So nothing of the application is ever seen in a theme or a language that is not the chosen one, and the wait is bounded by the same limit as before (decision D43 (b)). The empty page itself is drawn in the theme of the phone. When the limit is reached, the disclaimer shows in the language and the theme of the phone.

Nothing is written at start: a value that cannot be read, or a word that this version does not know, is left as it is.

## A choice

`chooseTheme`, `chooseLanguage` and `dismissTranslationNotice` of `ShellSettings`:

- apply at once: the value changes and the listeners are told before anything is written, so `MaterialApp` changes at its next frame;
- then keep the choice through the repository, one write after the other in the order the choices were made;
- return whether it was kept. A choice that could not be kept stays applied until the application closes (decision D43 (i)); the screen may say so.
- A choice equal to the present one tells no listener, but it is written again: a choice made before the load ends must reach the store, and a choice that could not be kept can be tried again.
- A choice made before the load ends is not overwritten by what the load reads; a dismissal made then stays.
- A write that never answers changes nothing of the above (decision D45 (b)). A write has no time limit, the rule of the repository, so that two writes cannot reach the store out of order. When the store never answers a write, the choice is applied but not kept, and its call never ends. A later choice of any key (the theme, the language or the dismissed notice) is applied too, but its write waits behind the one that does not answer, so it is not kept and its call never ends either. When the store answers at last, the writes that waited follow, in their order. `test/data/settings/shell_settings_test.dart` holds this ("a write that never answers leaves every later choice, of any key, applied and not kept…").

**The rule for a screen:** it draws a choice from the listenable (`context.watch<ShellSettings>()`), never from the end of the call, and it never waits on the call to draw it. A spinner or a "could not be kept" line that waits on the call may never end; the choice itself is already drawn.

## The wiring

- `themeMode` is the one of the choice: `ThemeMode.system`, `light` or `dark`. The four themes of `lib/theme` stay as they are, so the high contrast versions follow the phone in every mode (decision D40 (m)).
- `locale` is the `locale` parameter of the application when a test gives one (it wins: decision D43 (c); `lib/main.dart` never gives it), else the language chosen, else null. Null lets `MaterialApp` follow the phone, also when the phone changes its language while the application runs, and a language the application does not have gives English (Arnaud's answer to U12).

## What the next waves get

- **The settings screen (wave 3).** `context.watch<ShellSettings>()` gives `theme`, `language` and `translationNoticeDismissed`; `context.read<ShellSettings>()` gives `chooseTheme`, `chooseLanguage` and `dismissTranslationNotice`, each a `Future<bool>`, true when kept. `ThemeChoice.values` and `LanguageChoice.values` are the choices. The labels, their order, the notice on translations (TX9), which languages show it, and any "could not be kept" message are the screen's. It names CHK-01d and CHK-01f (decision D43 (af)). The screen draws the choice from `watch`, never from the end of the call ("A choice", above): the call may never end. For example: `final kept = await context.read<ShellSettings>().chooseLanguage(LanguageChoice.french);` in the handler of a tap, the result used only for a "could not be kept" message, while the list is already drawn with French chosen.
- **The scheduler (wave 4).** The language of a notification is the one of the moment (decision D40 (l)), and decision D43 (ac) asks the scheduler to run again when the language changes. What `ShellSettings` gives for that, and what it does not (decision D45 (c)):
  - It does **not** notify when the phone changes its own language while the setting is "the phone": its values do not change then. Only `MaterialApp`, given a null `locale`, follows the phone.
  - It notifies on a change of the language chosen, but **also** on a change of theme, on a dismissal of the notice on translations, and once at the end of `load`. A notification of `ShellSettings` is not a sign that the language changed.
  - At start, until `loaded` is true, its language is the default, "the phone", whatever is kept, unless a choice was made in this run (a choice made before the load ends is kept as chosen); the language kept is known only once `load` has ended (or failed, or reached its time limit). Nothing may be scheduled "in the language of that moment" before that: it could be the wrong one.
  - `ShellSettings` is created inside the widget tree, by a provider of `UniversalCcrChecklistApp` (`lib/app.dart`). Code wired into `startApplication`, outside the tree, cannot reach it.
  - **Recommended for wave 4, and built so** (below): run the scheduler from a widget placed below `MaterialApp` (for instance in its `builder`, beside the `DisclaimerGate`) that reacts when `Localizations.localeOf(context)` changes (`didChangeDependencies`), and only after `ShellSettings.load()` has ended. That one signal covers both cases of decision D43 (ac): a change of the setting and a change of the phone's language while the setting is "the phone"; it also follows the `locale` that a test forces. `ShellSettings.load()` is safe to call more than once: every call after the first returns the first reading, the values are read once and the listeners are told once (`test/data/settings/shell_settings_test.dart`, "the load reads each kept value once, notifies once, and writes nothing" and "a load asked again after a choice reads nothing, notifies no one, and leaves the choice"). So the widget can `await context.read<ShellSettings>().load()`, or wait for `loaded`, before its first pass.
  - **As built in wave 4** (decisions D45 (c), D59 (c)): `CellRemindersRunner` (`lib/ui/common/cell_reminders_runner.dart`) is the `builder` of `MaterialApp`, ABOVE the `DisclaimerGate` (the passes run before "Accept"; a reminder is not a screen). It calls `CellReminders.run(locale)`, the interface of the frame that the start-up implements over the one scheduler (`lib/startup/cell_reminders_wiring.dart`): the first time once `ShellSettings.load()` has ended (or reached its time limit), after the next frame, so that the language kept has reached `MaterialApp` (right after `load()` the locale is still the phone's); again in `didChangeDependencies` only when `Localizations.localeOf(context)` differs from the language of the last pass (a change of the setting, or of the phone's language while the setting is "the phone"; a change of theme or a dismissal of the notice runs nothing); again on each return to the foreground, in the last language, once the settings are loaded. The wiring keeps that language for the passes that the changes of the data bring. `test/ui/common/cell_reminders_runner_test.dart` holds each case, and `test/startup/cell_reminders_wiring_test.dart` that a change of the language chosen schedules the reminders again in that language.
