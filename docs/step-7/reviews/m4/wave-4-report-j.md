# Task J (M4 wave 4): the cell reminders wired into the application. Full report, part 2 in detail

`tools/check.sh` exits 0 on my last commit, `35dac16`, and the tree is clean. The touch on a notification now opens its unit on top of what is shown. The wall test has its last fixtures, and the order "cancel, then forget" has a test. The integration test of the gate runs in phases, and the three documents describe what is built. I changed no line of `lib/reminders`, and I started no device and no Android build.

## Checks
- **Before any change:** the worktree was `wf_3625871a-59a-1` on branch `worktree-wf_3625871a-59a-1`, HEAD `b80cb45`, tree clean, `merge-base --is-ancestor main HEAD` = 0.
  - The first `tools/check.sh` exited 0, last lines `00:29 +4: All tests passed!` / `PASS`.
  - **Caveat:** my first edit (`lib/navigation/app_navigation.dart`) was written while that run was in its unit tests. So that run is not a pure baseline of `b80cb45`. Part 1 reported 0 on `b80cb45` too.
- **Final `tools/check.sh` on `35dac16`** (clean tree): exit **0**.
  - Unit tests: `03:10 +4080 ~1: All tests passed!`, `test report: 148 suites, 1 skipped test(s), 1 allowed`.
  - Coverage: `12232 of 12516 lines = 97.73% (minimum 85%)`.
  - Linux integration tests (run by the script): `01:16 +4: All tests passed!`, `PASS`. They include the new gate test, which printed its 5 `CELL REMINDER GATE:` lines.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 2 not proven`, namely `PLAT-30: NOT PROVEN` and `PLAT-31: NOT PROVEN`, as before (D44 (ae)).
- **`git status --short`:** empty.

## Commits (cut from main `0cc8de6`)

Part 1 (summary at the end):
- `43483a6` W8
- `b5e2ab0` W1, W2, W3, W5, W7, fixture p4
- `b80cb45` `FakeCellReminders` and `startApp(reminders:)`

Mine:
- `7f200cc` W6, the route of a touch
- `e269b49` W10, cancel then forget
- `8a49df3` W9, the wall fixtures, plus database.md
- `fde8fd7` W11, the gate integration test
- `62b40c6` W12, the documents
- `35dac16` tests and a wall fixture added after the faults showed them missing

## What I built, item by item

**W6** (`7f200cc`, finished in `35dac16`), decision D59 (e)
- `AppNavigator.openUnitFromNotification` (`lib/navigation/app_navigation.dart`):
  - it reads the route on top (`popUntil` with a predicate that holds at once, so nothing is popped);
  - it does nothing when the top route is `/unit` with an equal `UnitRoute`;
  - otherwise it pushes the unit on top with `pushNamed`; it no longer removes routes;
  - it returns false only when there is no navigator.
- `CellRemindersRunner` (`lib/ui/common/cell_reminders_runner.dart`):
  - it listens to `CellReminders.unitsTouched` in `initState`;
  - it keeps the touches until its first frame, then opens them in order;
  - when there is no navigator, it tries again after the next frame;
  - the subscription is cancelled on dispose, not awaited.
- Tests in `test/ui/common/cell_reminders_touch_test.dart` (12 tests):
  - on top of home;
  - on top of settings and a unit, with back screen by screen;
  - the unit already on top: nothing; another unit, then the first again;
  - a unit correction form with typed text: no leave question, and the text is kept after back;
  - the creation form with a name: the same;
  - **the dialog of a level whose save is held and then fails after the touch: after back, the dialog says `commonWriteFailed` and still holds "5" (D58 (d))**;
  - a unit that is gone shows `commonGoneUnit`;
  - a touch while the disclaimer is shown is seen after "Accept";
  - the launch touch is opened after the first frame, though the navigator is built before it (the test simulates `runApp`'s first attach with `attachRootWidget` + `buildScope`);
  - a touch given synchronously while the runner subscribes is not lost;
  - a touch while there is no navigator is opened at the first frame that has one;
  - `openUnitFromNotification` with no navigator returns false.
- `test/navigation/app_navigation_test.dart`: the group's first test now asserts "on top, back screen by screen", and a new test covers "already on top". The disclaimer test is unchanged.
- End to end in `test/startup/cell_reminders_wiring_test.dart`:
  - `startApplication` with `FakeNotifications(launchedBy: unit/<id>)` on a database written by an earlier start: the unit is on top of home;
  - a reminder shown and touched while the application runs opens its unit on top.

**W10** (`e269b49`), decision D49 (b)
- New test "the order: the number is cancelled on the phone FIRST…" in `test/reminders/cell_reminders_test.dart`, for ScheduleNew and ScheduleAgain. At the moment of `cancel` it reads `b.remembered()` and expects the row still `scheduled`; afterwards the rows are empty.
- One paragraph in `cell-reminders.md` §3. It says that the test holds the order. It also says what two failures do (the cancel succeeds, the forget fails): a pass before the moment repairs it; a pass after the moment loses the reminder.

**W9** (`8a49df3`, plus `35dac16`), decision D55 (d). No rule was loosened.
- **n7:** `callOf<F extends void Function()>(F f) { final c = f.call; c(); }` is in the fixture "form-allowed".
- **m20:** the `TopLevelVariableElement` branch of `wall.dart` is removed, with a comment: the export namespace lists the getter and setter, never the variable.
- **p4:** done by part 1.
- **Added:** the fixture "form-main-and-reminders" now also imports `lib/startup/cell_reminders_wiring.dart`, expected `5 importsStartUp ...`. The fault "exempt the wiring file" passed every test before this.
- database.md now says:
  - `lib/app.dart` builds `RepositoryDeletions` only as the fallback, and imports the two frame files;
  - the new fixtures;
  - the wiring as built.

**W11** (`fde8fd7`), decision D59 (h)
- `integration_test/cell_notification_test.dart` replaces the probe. The phase is chosen by `--dart-define=CELL_REMINDER_PHASE`.
- **No phase (Linux, `tools/check.sh`):** temporary folders, one `FakeNotifications` reached through a per-process wrapper (`_NextProcess`), three starts:
  1. **Without permission:** report `permitted false`, `waitingForPermission ≥ 1`, `wantsPermission`, no pending row key, no `scheduled` row.
  2. **Permission granted:** the reminder is pending under its row id, `nearingStart` equals `nearingFrom` of `ageLimitDates`, opening `unit/<id>`, with title and body built from the translation files of the language shown. Then the search of phase "soon" gives a second reminder pending for tomorrow.
  3. **The pending list read before the third start holds the id:** the report has `scheduled ≥ 1`, `markedShown 0`, `shownAtOnce 0`, and the same id is pending. Then `deleteUnit` takes it off the phone.
- **Device phases:** `without-permission`, `start`, `after-restart`, `soon`, `observe`. They use the plugin, the folders of the installed application and the real settings store.
- No domain number is typed. The days come from the rows and `ageLimitDates`. The "soon" installation date is searched with the rules (a guess from today's offset, then ±4 days, an engineering fixture).

**W12** (`62b40c6`)
- `cell-reminders.md`:
  - §1 lists the wave-4 files;
  - §5 is rewritten as "How wave 4 calls it, as built": no screen calls the scheduler; one scheduler; the passes and the runner; the own change subscription; the deletions through `runDeletion`; the permission through `CellReminders`; the route of a touch; no log line per pass.
- `database.md`: "How wave 4 wires the scheduler" as built; the deletion seam.
- `shell-settings.md`: a new bullet, "As built in wave 4", for the runner.

## What I corrected of part 1
- `FakeCellReminders` (`test/support/app_fixtures.dart`) dropped touches that came while no one listened. The interface it fakes says they are "kept for the next listener". It now keeps them, as the wiring does. The launch-touch test fails without this (fault `fake-loses-unheard`).
- I found no defect in part 1's `lib/` code. I read `StartedCellReminders` (passes, `stop`, `_follow`, touches, deletions), the runner, `app.dart`, `start_up.dart` and the adapter of the texts.
- Part 1 changed `integration_test/disclaimer_test.dart`, which is not in J's list. It adds a `stop()` before `close()`, needed because a pass can now run while that test closes the data. I kept it; the main session should confirm.

## Where I left the map
- The runner keeps touches until its first frame, and also retries after the next frame when there is no navigator. The map only had the retry. Each behaviour has its own test and its own fault.
- In the device phase `after-restart`, the test reads the pending list through the same `notificationsOfThisPlatform()` object that it then gives to `startApplication`. That avoids two plugin objects in one process.
- The Linux sequence also runs the search and the pending check of phase "soon".
- An extra wall fixture: a screen that imports `cell_reminders_wiring.dart`.

## Requirements the tests of task J prove
- **CHK-19**, the part "as a notification", end to end: `test/startup/cell_reminders_wiring_test.dart` (part 1).
- My tests are engineering of the frame and name no requirement.
- The gate test names none either: it cannot import the quote helpers of `test/`.

## Faults
Each was made in the copy in my scratch folder; the copy is now deleted. Every fault was caught.

| Fault | What the tests printed |
|---|---|
| touch removes the routes again (`pushNamedAndRemoveUntil`) | `Expected: <2> Actual: <1>`; `Found 0 widgets with type "UnitEditScreen"` / `"SettingsScreen"` / `"NewUnitScreen"`; 7 tests fail, the D58 (d) dialog test among them |
| same unit pushed twice (no top check) | `Expected: <1> Actual: <3>`; `Found 2 widgets with type "UnitScreen"` |
| top compared by name only | `Expected: <5> Actual: <6>`; `Expected: <7> Actual: <1>` |
| touch delivered before the first frame (no `_framed` guard) | `Expected: false Actual: <true>` in the launch-touch test |
| no retry when there is no navigator | `Found 0 widgets with text "/unit UnitRoute(5)"` |
| the runner does not listen to touches | 11 touch tests fail (`Bad state: No element`), and so does the wiring end-to-end touch test |
| `pushReplacementNamed` (the form or dialog is replaced) | the form, dialog and D58 (d) tests fail (`Found 0 widgets with type "UnitEditScreen"`) |
| forget, then cancel (in a copy of `lib/reminders`) | `Expected: [['c1 LV21 2024-11-01 scheduled']] Actual: [[]]` |
| the gate test with nothing pending (the fake's `schedule` stores nothing) | `Expected: an object with length of <1> Actual: [] … the number 1 is pending` |
| a deletion that bypasses the scheduler (the gate test) | `Expected: not contains <1> Actual: [1, 2]` |
| wall n7 (type-parameter branch false) | `form-allowed`: `Actual: ['28 dynamicCall f.call']` |
| wall: an import of `lib/reminders` not refused | the `form-main-and-reminders` fixture fails |
| wall: the wiring file exempted | it passed before `35dac16`; now `form-main-and-reminders` fails |
| `FakeCellReminders` loses unheard touches | the launch-touch test fails (`Bad state: No element`) |

## The new texts
I checked part 1's table against the five `.arb` files key by key (`reminderChannelName` to `reminderEditedLine`, in en, fr, de, es and pl). Every value is as part 1's table gives it.

## For task K: the interface as it stands
`lib/ui/common/cell_reminders.dart`, a screen file that imports nothing of `lib/reminders`.

**The members:**
- `ValueListenable<ReminderStatus> status`.
  - `ReminderStatus{permission: unknown|permitted|notPermitted, waiting}`; `wantsPermission` is `notPermitted && waiting > 0`.
  - It is `unknown` until the first pass ends, and changes only when a pass ends with a different status.
- `Future<void> askPermission()`: call it only from the diver's touch on "Allow". It opens the phone's dialog, then runs a pass. It never throws.
- `Future<void> openSystemSettings()`: never throws.
- `run(Locale)` and `unitsTouched`: for the runner only.

**The provider:** `Provider<CellReminders>.value` in `lib/app.dart`. In production it is `StartedCellReminders`; in widget tests it is `NoCellReminders`.

**Example for a screen:**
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

**The fake:** `startApp(tester, store, reminders: FakeCellReminders(initial: ReminderStatus(...)))`.
- It has `statusNotifier`, `calls` (`run en`, `askPermission`, `openSystemSettings`), `runs`, `onAskPermission` and `touch(id)`.
- A touch with no listener is kept for the next one.
- **Warning:** since W6, the runner opens the unit of every `touch()`.
- Do not await the cancel of a `unitsTouched` subscription inside a widget test.

## For the device tester
- Package `P=io.github.arnauddupuis.universalccrchecklist`; Flutter is `/home/arnaud/Local_Installs/flutter/bin/flutter`.
- **Prerequisite:** generate the drift code and `assets/checklists/` with the steps of `tools/check.sh`.
- **Every phase** first prints `CELL REMINDER GATE: phase <p>, before the start: pending [<row keys>], active [<shade>]`, then its own line, of the form `CELL REMINDER GATE: phase <p>, key K, row state S, day D 09:00 in zone Z, epoch ms E, permitted B, report CellReminderReport(...), active [...]`.

The sequence (map D.2, D.3):
1. Start with no `$P` on the device.
2. `flutter test integration_test/cell_notification_test.dart -d <serial> --no-uninstall --dart-define=CELL_REMINDER_PHASE=without-permission`
   - It prints `key null … permitted false, report …waitingForPermission: ≥1`.
3. `adb -s <serial> shell pm grant $P android.permission.POST_NOTIFICATIONS`
4. `… --no-uninstall --dart-define=CELL_REMINDER_PHASE=start`
   - It prints `key K, row state scheduled, day D 09:00 in zone Z, epoch ms E, permitted true`.
5. `monkey -p $P -c android.intent.category.LAUNCHER 1`, wait 5 s, `input keyevent KEYCODE_HOME`. Then `dumpsys alarm` and `run-as $P cat shared_prefs/scheduled_notifications.xml`.
6. `adb reboot`, `gmsaas instances adbconnect`, `sys.boot_completed`, wait 60 s. Then `dumpsys alarm` before any launch.
7. `… --no-uninstall --dart-define=CELL_REMINDER_PHASE=after-restart`
   - It prints `before the start: pending [K, …]`, then the line with the same K, then `phase after-restart, unit deleted, key K pending false`.
8. D.3:
   - `… --no-uninstall --dart-define=CELL_REMINDER_PHASE=soon` prints a line with `day <tomorrow> 09:00`. It re-adds the gate unit if after-restart deleted it.
   - `… --dart-define=CELL_REMINDER_PHASE=observe` asserts nothing. Its "before the start" line gives `active()` before the pass; its phase line gives the report and `active()` after.

None of this was run on a device.

## Decisions taken
1. The runner gates touches on its own first frame, and retries while there is no navigator.
2. A touch of the unit already on top returns true and pushes nothing.
3. A dialog on top is not "the unit on top": the unit is pushed above the dialog.
4. The gate test does not call `askPermission`. On a device the permission is granted by adb (R6.12: never asked by the application by itself).
5. The search window of "soon" is ±4 days around the guess (an engineering fixture).
6. The Linux run of the gate test also runs "soon".

## Changes needed in files that are not mine
- Confirm part 1's one-line change in `integration_test/disclaimer_test.dart`.
- `docs/step-7/gates.md` M4 row: "with notifications allowed" (D59 (i)). This belongs to the main session.

## What I did not do
- W4 and the permission or settings keys (task K).
- No device, no Android build, no release-manifest check (map D.4).
- No change to `lib/reminders`, `lib/ui/units|cells|settings|levels`, `lib/rules`, `lib/data`, or the content sheets.

## Part 1, in one paragraph
Part 1 (`43483a6`, `b5e2ab0`, `b80cb45`) did the following:
- added `active()` and `openSettings()` to the notification interface (W8);
- built `StartedCellReminders`, the one scheduler of the process behind `CellReminders` and `DiverDeletions`, with deletions through `runDeletion`, failures logged by type, `reports`, `lastReport` and `stop()` (W1, W2);
- built the frame interface, and the runner above the gate that runs passes after the settings load, on a change of language and on resume (W3);
- wrote the wiring test on the shipped files, which names CHK-19 (W5);
- added eight `reminder*` draft keys in five languages and the adapter `CellReminderTextsOf` (W7);
- made fixture p4 compute its line from the copy of `lib/app.dart`.

## Questions for Arnaud
None.
