# Task J, part 1: the cell reminders wired into the application

The wiring is built and committed, and `tools/check.sh` exits 0 on the last commit with a clean tree. The scheduler now runs: the start-up builds one scheduler for the whole process, the application's deletions go through it, the frame has an interface for it, a runner sits below `MaterialApp`, the five translation files have the reminder texts, and the notification interface has `active()` and `openSettings()`. I did not change `lib/reminders`.

## Checks
- **`tools/check.sh` on `b80cb45`, clean tree (`git status --short` prints nothing):** the integration tests on the Linux target end with `00:25 +4: All tests passed!`, then `PASS`, exit code **0**. Unit tests: `01:52 +4065 ~1: All tests passed!`, `test report: 147 suites, 1 skipped test(s), 1 allowed`. Coverage: `12206 of 12493 lines = 97.70% (minimum 85%)`. The script runs the Linux integration tests itself (`cell_notification_test`, `disclaimer_test`, `durable_saving_test`); all three passed.
- **Before any change**, `check.sh` on `0cc8de6` exited 0.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 2 not proven` (PLAT-30 and PLAT-31, as before; D44 (ae)). CHK-19 is now named by `test/reminders/cell_reminders_shipped_test.dart`, `test/startup/cell_reminders_wiring_test.dart` and `test/startup/home_cells_test.dart`.
- **Worktree checks:** `git rev-parse --show-toplevel` gives this worktree; the branch is `worktree-wf_3625871a-59a-1`; `git merge-base --is-ancestor 0cc8de6 HEAD` exits 0.
- **Commits** (started from `0cc8de6`):
  - `43483a6`: W8
  - `b5e2ab0`: W1, W2, W3, W5, W7, the fixture p4
  - `b80cb45`: `FakeCellReminders` and the `reminders` parameter of `startApp`

## What I built, item by item

**W8** (`43483a6`, decision D59 (h)).
- `Notifications.active()` returns `List<ShadeNotification>` (key, channelId, title, body). The plugin reads `getActiveNotifications` and leaves out an id that is null or not ours. It gives no payload, because the plugin returns one on iOS only (`ActiveNotification.payload`, platform interface 13.0.0).
- `Notifications.openSettings()`: the plugin calls `openAppNotificationSettings`; the fake counts the calls in `settingsOpened`.
- Tests in `test/platform/notifications/notifications_test.dart`:
  - the contract, run on both implementations: the shade lists shown notifications and not pending ones; an alarm that rang without the permission shows nothing; `openSettings` once per call; both methods throw before `start()`;
  - on the plugin: what it leaves out, and the method names it calls;
  - the value test of `ShadeNotification`.
- `test/reminders/support.dart`: `CountingNotifications` and `RecordingNotifications` implement the two new methods.

**W1 and W2** (`b5e2ab0`). New file `lib/startup/cell_reminders_wiring.dart`, class `StartedCellReminders implements CellReminders, DiverDeletions`.
- One `CellReminderScheduler`, built once over `data.open()` (`late final` future). Its texts are `CellReminderTextsOf(lookupAppLocalizations(<language last given to run>))`, falling back to English for an unknown language; no `BuildContext` is captured.
- `deleteUnit` and `deleteCell` are `runDeletion(through: (d) async => (await _scheduler).deleteX(id, d), delete: () async => (await _data.units()).deleteX(id), log, afterKept: <fixed sentence>)`.
- Logging: failures only, with fixed sentences and the error object, never a line per pass. A failure to open the data is not logged a second time (the data already logs it with its stage).
- For the code that is not a screen: `reports` (broadcast stream), `lastReport`, and `stop()`.
- `startApplication` gains `Notifications? notifications` (default `notificationsOfThisPlatform()`). It always builds the wiring, passes it to the application as `deletions:` and `reminders:`, and exposes it as `StartedApplication.reminders`.
- `UniversalCcrChecklistApp` gains the optional `deletions` and `reminders` parameters, with the widget-test fallbacks `RepositoryDeletions` (still built only in `app.dart`) and `const NoCellReminders()` (D59 (b)).

**W3** (`b5e2ab0`).
- `lib/ui/common/cell_reminders.dart`: `ReminderPermission`, `ReminderStatus`, the `CellReminders` interface and `NoCellReminders`.
- `lib/ui/common/cell_reminders_runner.dart`: `CellRemindersRunner`, now the `builder` of `MaterialApp` as `CellRemindersRunner(child: DisclaimerGate(child: navigator!))`, i.e. above the gate (D59 (c)).
  - It awaits `ShellSettings.load()`, then runs the first pass after the next frame in `Localizations.localeOf`.
  - It runs again in `didChangeDependencies` only when the locale differs from the last one.
  - It runs again on `resumed`, in the last locale, and only once the settings are loaded.
- The wiring subscribes to the database change signal (filtered by `concernsCellReminders`) after its first successful pass, and again after the next pass if the signal failed or closed. It listens once to `touches` before the first pass starts the phone, and gives `unitsTouched`. The runner does not act on touches yet: that is part 2.

**W7** (`b5e2ab0`). Eight `reminder*` keys after the anchor `@cellAgeReachedNoLimit`, in all five files, all drafts.
- The adapter is `lib/startup/cell_reminder_texts.dart` (`CellReminderTextsOf`).
- Title: `reminderTitle(unitName, position)`.
- Text: `warningLine(levelWord, sentence)`, or `warningAtLeastLine` when the level means "at least". The sentence names the kind of limit and the day the limit is reached when that day is given; otherwise it is the sentence without a date. An edited limit is wrapped in `reminderEditedLine`. Each sentence is one text with its placeholders.

**W5** (`b5e2ab0`). `test/startup/cell_reminders_wiring_test.dart`, 14 tests, on a real database seeded from the shipped `assets/checklists` and `FakeNotifications`. Every expected day comes from `ageLimitDates` on `currentCellTypes.asTheyApplyNow()`, called in the test; none is typed. It covers:
- CHK-19 "as a notification", end to end:
  - a galvanic cell installed today has its reminder pending under its row number, on `nearingFrom`, opening `unit/<id>`, with title and text built from the English texts;
  - a pass in French schedules it again under the same number in French;
  - nothing is logged.
- The change signal is followed only after the first pass.
- An edited level: the pass that the edit brings moves the day and gives a new number.
- An edit set aside: at the next start with a changed shipped file, the editor says `LevelEdit.setAside`, the day is the shipped file's, and the day of the edit leaves the phone.
- One scheduler: a deletion waits for a pass that is held.
- `deleteCell` and `deleteUnit` with the real repository take pending and shown notifications off the phone.
- A deletion refused because a checklist is in progress cancels nothing and rethrows `DiverRefusedException(runInProgress)`.
- An error of the phone after the deletion is kept is logged once per deletion, as a warning with its fixed sentence and a `StateError`, and the call returns normally.
- A deletion when the data cannot be opened throws `ApplicationDataException`, and a pass then logs nothing more.
- Permission: without it nothing is scheduled and `wantsPermission` holds; `askPermission` asks once, then the pass schedules what waited; status listeners are told.
- `openSystemSettings`; touches (the launch touch is given, a touch that opens no unit is not).
- `startApplication`: the screens get the start-up's `DiverDeletions` and `CellReminders` (`same(started.reminders)`), never `RepositoryDeletions`; a change of language reschedules in French; a deletion from the frame empties the pending list.

Other tests:
- `test/ui/common/cell_reminders_runner_test.dart` (12 tests, fake reminders):
  - no pass before the settings load, and the first pass comes in the kept language;
  - a pass at the time limit of the read;
  - a pass on a chosen language and on a change of the phone's language;
  - no pass on a theme change or a dismissal;
  - a pass on `resumed`, and none before the load;
  - the runner is above the gate;
  - `NoCellReminders`, `ReminderStatus`, and the `startApp` fixture.
- `test/startup/cell_reminder_texts_test.dart` (32 tests): every form in the five languages, built from the generated texts, plus a source test that the adapter holds no string literal, `$` or `+`.

**Fixture p4 of the wall** (W9 (2), done; **part 2: you need not do it**). It failed only because `app.dart` moved (its line went from 11 to 12). `screens_reach_the_repositories_fixtures.dart` now writes `'[RepositoryDeletions(] buildsDeletions …'`, and the test computes that line from the copy, relative to `appChangeStart`. The wall passes unchanged: `app.dart` imports only `lib/ui/common/cell_reminders*.dart`.

**Integration tests.** `durable_saving_test.dart` calls `await started?.reminders.stop()` before `data.close()`.

## Existing tests I changed, and why
- `integration_test/disclaimer_test.dart`, one line plus a comment: `await started.reminders.stop();` before `data.close()` in `_stop`. **This file is not in my list.** My change makes a pass possibly run while that test closes the data, and the test asserts that the log holds no ERROR. Without the line it was racy.
- `screens_reach_the_repositories_test.dart` and its fixtures: p4 as above. The same assertion, with the line computed.
- `test/reminders/support.dart`: the two new interface methods.

## Where I left the map
1. **I do not use `scheduler.followChanges`.** The wiring has its own `changes().where(concernsCellReminders)` subscription, because `stop()` must wait for the pass in progress and `followChanges` discards the future of its pass. The filter is the same.
2. **The first pass comes after the frame that follows `load()`, not right after it.** Right after `load()` the locale is still the phone's: the fault `phone-language-first` gave `['en','fr']`.
3. **New key `reminderEditedLine` ("{text} (edited)")**, in place of appending `cellEditedLevel` in code (D56 (h)).
4. **The phone is started only when the data has opened**, at the first pass. A touch when the data cannot open is not delivered (the unit screen could not show it anyway). `askPermission` still asks the phone without the data (E.2 (9)).
5. **The class is named `StartedCellReminders`**, not `StartedReminders`.

## The faults
Each was made in a scratch copy, which is now deleted. All were caught.

| Fault | What the tests printed |
|---|---|
| second scheduler for the deletions | the one-scheduler test: `Expected: not null / Actual: <null>` (the cell was deleted during the held pass) |
| fallback deletions in production (`deletions:` removed) | `Expected: same instance as <StartedCellReminders> / Actual: <RepositoryDeletions>` |
| a pass before the settings load | `Expected: empty / Actual: ['en']`; `Expected: ['es'] / Actual: ['en','es']`; 4 runner tests fail |
| no pass on a language change | `Expected: ['en','de'] / Actual: ['en']`; the phone-language test fails |
| a pass on a theme change (watch `ShellSettings`, no compare) | `Expected: ['en'] / Actual: ['en','en','en']` |
| cancel before the deletion is kept | the refused-deletion test: `Expected: not null / Actual: <null>`; the phone-error test fails too |
| text joined in the code | the source test: `Expected: not contains '\''` |
| runner placed under the gate | `Found 0 widgets with type "CellRemindersRunner" that are ancestors` |
| first pass in the phone's language | `Expected: ['fr'] / Actual: ['en','fr']` |
| the change signal never followed | the follow test and the edit test fail (time out), and so does the start-up test |
| status not updated | `Expected: ReminderStatus(permitted, waiting 0) / Actual: ReminderStatus(unknown, waiting 0)` |
| no pass on resumed | `Expected: ['es','es'] / Actual: ['es']` |
| an error after the deletion is kept is thrown | the phone-error test fails |
| p4 back to the literal 11 | `at location [5] is '12 buildsDeletions RepositoryDeletions' instead of '11 …'` |
| the fake's `active()` lists pending ones | `ShadeNotification(3, …) instead of ShadeNotification(2, …)` |
| subscribe at `run()`, before the first pass | caught only by the data-cannot-open test (an unhandled error). **The test "followed only after the first pass" does not catch this fault**, because its write happens before any `run()`. |

## The new texts (drafts)

| Key | en | fr | de | es | pl |
|---|---|---|---|---|---|
| reminderChannelName | Cell age reminders | Rappels de l'âge des cellules | Erinnerungen an das Zellalter | Recordatorios de la edad de las células | Przypomnienia o wieku ogniw |
| reminderChannelDescription | A notification when an O2 cell nears one of its age limits. | Une notification quand une cellule O2 approche de l'une de ses limites d'âge. | Eine Benachrichtigung, wenn sich eine O2-Zelle einer ihrer Altersgrenzen nähert. | Una notificación cuando una célula de O2 se acerca a uno de sus límites de edad. | Powiadomienie, gdy ogniwo O2 zbliża się do jednego ze swoich limitów wieku. |
| reminderTitle {unit}{position:int} | {unit}: cell {position} nears its end of life | {unit} : la cellule {position} approche de sa fin de vie | {unit}: Zelle {position} nähert sich dem Ende ihrer Lebensdauer | {unit}: la célula {position} se acerca al final de su vida útil | {unit}: ogniwo {position} zbliża się do końca żywotności |
| reminderNearingInstallation {date} | On {date} it reaches its age limit from its installation. | Le {date}, elle atteint sa limite d'âge depuis son installation. | Am {date} erreicht sie ihre Altersgrenze seit ihrem Einbau. | El {date} alcanza su límite de edad desde su instalación. | {date} osiągnie swój limit wieku od instalacji. |
| reminderNearingManufacture {date} | On {date} it reaches its age limit from its manufacture. | Le {date}, elle atteint sa limite d'âge depuis sa fabrication. | Am {date} erreicht sie ihre Altersgrenze seit ihrer Herstellung. | El {date} alcanza su límite de edad desde su fabricación. | {date} osiągnie swój limit wieku od produkcji. |
| reminderNearingInstallationNoDate | It nears its age limit from its installation. | Elle approche de sa limite d'âge depuis son installation. | Sie nähert sich ihrer Altersgrenze seit ihrem Einbau. | Se acerca a su límite de edad desde su instalación. | Zbliża się do swojego limitu wieku od instalacji. |
| reminderNearingManufactureNoDate | It nears its age limit from its manufacture. | Elle approche de sa limite d'âge depuis sa fabrication. | Sie nähert sich ihrer Altersgrenze seit ihrer Herstellung. | Se acerca a su límite de edad desde su fabricación. | Zbliża się do swojego limitu wieku od produkcji. |
| reminderEditedLine {text} | {text} (edited) | {text} (modifiée) | {text} (geändert) | {text} (modificado) | {text} (zmieniony) |

The French colon is preceded by a non-breaking space. The descriptions follow the existing pattern: en "Draft, not validated by Arnaud: new wording. Kind (a|b)…" with sources (L179, D59 (d), D41 (h), D56 (h)); de, es and pl carry "to be reviewed by independent agents".

## For part 2 and for task K

**The interface** (`lib/ui/common/cell_reminders.dart`, a screen file that imports nothing of `lib/reminders`):
- `ValueListenable<ReminderStatus> status`
  - `ReminderStatus{permission: unknown|permitted|notPermitted, waiting}`; `wantsPermission` is `notPermitted && waiting > 0`.
  - It stays `unknown` until the first pass ends.
  - It changes, and tells its listeners, only when a pass ends with a different status. Passes come from `run`, from `askPermission`, and from a data change about units, cells, levels or the catalogue. A failed pass leaves it unchanged.
- `Future<void> run(Locale shown)`: **for the runner only.**
- `Future<void> askPermission()`: starts the phone, shows the system dialog, then runs a pass. Call it only from the diver's touch on "Allow" (R6.12). It never throws.
- `Future<void> openSystemSettings()`: never throws.
- `Stream<int> unitsTouched`: **for the runner only.** Each listen gets a new stream; touches that arrive while nobody listens are kept for the next listener.
- No member throws. A screen draws from `status` and never waits on a call.

**Example for K:**
```dart
final reminders = context.read<CellReminders>();
ValueListenableBuilder<ReminderStatus>(
  valueListenable: reminders.status,
  builder: (context, status, _) => status.wantsPermission && !_notNow
      ? NoticeBox(text: texts.reminderPermissionExplanation,
          style: levelStyle(context, WarningLevel.info),
          action: TextButton(onPressed: () => unawaited(reminders.askPermission()),
                             child: Text(texts.reminderPermissionAllow)))
      : const SizedBox.shrink(),
)
```

**Where it comes from:** a `Provider<CellReminders>.value` in `lib/app.dart`. In production that is `StartedCellReminders`; otherwise `const NoCellReminders()`.

**Widget tests:** `startApp(tester, store, reminders: FakeCellReminders(initial: ReminderStatus(...)))` (`test/support/app_fixtures.dart`).
- The fake has `statusNotifier` (set it from the test), `calls` (`'run en'`, `'askPermission'`, `'openSystemSettings'`), `runs`, `onAskPermission` (for example, set the permitted status there) and `touch(unitId)`.
- Do not `await` the cancel of a `unitsTouched` subscription inside a widget test: it never ended in fake time.

**The touches for part 2.** The wiring listens once to `Notifications.touches`. It starts listening at the first pass that has a scheduler, which happens before that pass calls `start()`, so the launch touch is kept. It maps `opens` through `unitOpenedBy` and gives the unit ids on `unitsTouched`. The runner (`_CellRemindersRunnerState`) does not listen yet: add the listener there, along with `AppNavigator.openUnitFromNotification` (W6).

**What the start-up exposes for the gate integration test:**
- `startApplication(notifications: …)`;
- `StartedApplication.reminders` (a `StartedCellReminders`): `reports` (a broadcast stream of `CellReminderReport`), `lastReport`, `stop()`, its static sentences (`passFailed`, `unitDeletedNotCancelled`, `cellDeletedNotCancelled`, `changesFailed`, `permissionFailed`, `settingsFailed`), and `deleteUnit` and `deleteCell` as `DiverDeletions`;
- `Notifications.active()` and `openSettings()`;
- `StartedApplication.data.open()`, as before.

Call `stop()` before `data.close()`.

In a widget test that started the application, the passes run in the fake zone. `await tester.runAsync(reminders.stop)` or a deletion inside `runAsync` hangs; run them in the widget zone and let real time pass instead (the `_settled` helper in the wiring test).

Reusing one `FakeNotifications` across two wirings fails with "Stream has already been listened to", because `touches` takes one listener. The wiring test wraps the phone for the second start (`_NextStart`).

**The .arb anchors:** J's keys run from `reminderChannelName` to `@reminderEditedLine`, after `@cellAgeReachedNoLimit`. K writes after `@settingsRemindersText`, as the map says.

## Decisions taken
1. The touch subscription and the phone's `start()` wait until the data has opened (see "Where I left the map", point 4).
2. Each pass that the change signal brings goes through `scheduler.run()`, which merges passes asked while one runs; there is no debounce of my own.
3. The status is published only from successful passes. `askPermission` that fails is logged as an error and runs no pass.
4. An unsupported locale falls back to English for the reminder texts (U12).
5. `reminderEditedLine` exists so that "(edited)" is never joined in code.
6. `FakeCellReminders` is in `test/support`.
7. The fixture p4 computes its line by a `[text]` marker in `Checked.finds`, read only for copies (`from:`).
8. The texts do not give the number of the limit (D59 (d)). The solid-state limit uses the installation sentence, because it is counted from the installation (`Quantity.ageFromInstallation`).

## Changes needed in files that are not mine
- `integration_test/disclaimer_test.dart`: I made the one-line `stop()` change myself, because my change made that test racy. Please confirm it.
- Part 2 or the main session: `docs/step-7/cell-reminders.md` §5, `database.md` (L280, L291, L307) and `shell-settings.md` L79 should describe the wiring as built (W12). They should note the own change subscription, the post-frame first pass, the class name, and that `lib/app.dart` builds `RepositoryDeletions` only as a fallback.

## What I did not do
- W6 (the touch route and `openUnitFromNotification`), W9 (1) and (3) (fixture n7 and the dead branch m20), W10, W11 (`integration_test/cell_notification_test.dart` is untouched) and W12: these are part 2's.
- W4 (the permission UI, the settings keys): task K's.
- `lib/reminders`: no change was needed.
- No device and no Android build.

## Questions for Arnaud
None.
