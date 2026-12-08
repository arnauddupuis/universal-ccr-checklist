## Review of task J (M4, wave 4). My lens: the gate test, the notification interface, the wall test and the three documents

**Verdict: merge.** Nothing in my lens makes a diver see something wrong, miss a promised reminder or lose what he typed, and nothing in it misleads tomorrow's tasks.

**What I reviewed:** commit `44a1086` (`git diff b1869aa 44a1086`, 33 files), in the detached checkout `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-j-gate`. I checked `git rev-parse --show-toplevel` and `git rev-parse HEAD` there; HEAD is 44a1086e585f.

### Checks
- **`tools/check.sh`** (first full run of task J together with main b1869aa): **exit 0**.
  - Unit tests: `04:39 +4091 ~1: All tests passed!`, `test report: 149 suites, 1 skipped test(s), 1 allowed`.
  - Coverage: `12233 of 12516 lines = 97.74%`.
  - Linux integration tests: `02:18 +4: All tests passed!`, then `PASS`. The gate test printed its 5 `CELL REMINDER GATE:` lines, among them `phase start, key 1, row state scheduled, day 2027-11-07 09:00 … report CellReminderReport(permitted: true, scheduled: 1 …)` and `phase after-restart, unit deleted, key 1 pending false`.
  - Log: `/tmp/claude-1000/s/999080772659/scratchpad/rv-j-gate/check.log`.
- **`git status --short`:** empty before and empty after.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 2 not proven` (PLAT-30 and PLAT-31, left to the review of the gate by D44 (ae)); exit 1. CHK-19 is named by 3 files, among them `test/startup/cell_reminders_wiring_test.dart`.
- **Task J does not change** `lib/reminders`, `android/`, `tools/`, `pubspec.yaml` or `pubspec.lock` (git diff --stat of each is empty).
- **Not run:** every device phase and the release package. These are for the device-tester.

### Point by point
1. **The gate test (`integration_test/cell_notification_test.dart`).**
   - **The Linux phase (no dart-define)** starts the application three times on one `FakeNotifications`, in temporary folders: `_Folders`, `_Logs`, `InMemorySettingsStore`. On Linux nothing reaches the real folders; `_Place.device()` is built only in a device phase.
   - **What each part asserts:**
     - without the permission: the report is not permitted, `waitingForPermission ≥ 1`, `wantsPermission`, no row key pending, no row `scheduled`;
     - with the permission: exactly one pending notification under the row id, `nearingStart` equal to `nearingFrom` of `ageLimitDates`, `opens unit/<id>`, the title and body from the .arb files;
     - "soon": a reminder pending for tomorrow;
     - "after-restart": the id is in the pending list before the start, the report has `scheduled ≥ 1`, `markedShown 0` and `shownAtOnce 0`, the id is the same, and the unit deletion takes it off the phone.
     - The "observe" phase only prints.
   - **No domain number is typed:** the only numbers are positions, counts, timings and a ±4-day search window (I grepped every number in the file).
   - **It cannot pass with nothing pending:** with my fault `sched-nothing` (the scheduler remembers and counts but never calls `schedule`) it fails with `Expected: an object with length of <1> Actual: []`.
   - **The device commands are right for this repository:**
     - package `io.github.arnauddupuis.universalccrchecklist` (from `android/app/build.gradle.kts`);
     - `CELL_REMINDER_PHASE` with the phase names of the code;
     - `flutter test --help` lists `--[no-]uninstall`.
     - flutter_tools installs with `adb install -t -r` and no `-g`, so the phase `without-permission` really starts without the permission.
2. **The notification interface.**
   - `active()` matches the plugin 23.0.4:
     - Java `getActiveNotifications` returns `NotificationManager.getActiveNotifications`, with id, channelId, title and body, and no payload on Android;
     - ours keeps only ids between 1 and 0x7FFFFFFF, so an id that is null or not ours is dropped.
   - `openSettings()` calls `openAppNotificationSettings`.
   - The contract tests run on both the fake and the simulated Android side.
   - The key ranges: rows are 1 to 1,999,999,999; 2,000,000,000 and above stay free for the timers.
   - Nothing in `lib/` outside `lib/platform` calls `cancelAll`. The sweep cancels only `key.isRow` keys (`cell_reminder_plan.dart` L339), and the deletions cancel only their own row ids.
3. **The wall.**
   - Every changed line is accounted for:
     - n7 adds `callOf<F extends void Function()>` to "form-allowed";
     - p4 now reads its line from the copy (`[RepositoryDeletions(]`), with a check that the text occurs once;
     - branch m20 is removed;
     - a fixture now imports `cell_reminders_wiring.dart`.
   - No rule is loosened and no exception is added.
   - `lib/app.dart` is still read as a screen; it imports only `startup/application_data.dart` and the two frame files.
4. **"Cancel, then forget".** The swap fails the test (`Expected: [['c1 LV21 2024-11-01 scheduled']] Actual: [[]]`). `lib/reminders` has no changed line.
5. **The documents** match the code, except S4 and S5 below.
6. **The manifest and `tools/check.sh`** are unchanged. The release package of map D.4 is therefore still what the lines of check.sh pin (they moved by about one line since the map was written).

### Faults (all mine, each in a copy, run against the repository's tests)

| Fault | Result |
|---|---|
| `sched-nothing`: the scheduler never sends a new reminder to the phone | gate test fails: `length of <1> Actual: []` |
| `delete-bypass`: the wiring deletes a unit without the scheduler | gate test fails: `not contains <1> Actual: [1, 2]` |
| `perm-ignored`: the scheduler takes the permission as always given | gate test fails: `Expected: false Actual: <true>` |
| `no-reports`: the wiring never publishes its reports | gate test fails after 60 s, then hangs until the 900 s timeout (S2) |
| `again-nothing`: ScheduleAgain is never sent to the phone | **the gate test PASSES** (S3); the unit tests fail (`Expected: [1] Actual: []`) |
| `fake-active-pending`: the fake's `active()` lists the pending notifications | contract test fails |
| `plugin-active-unfiltered`: the plugin's `active()` keeps every id | plugin test fails |
| `plugin-settings-wrong`: `openSettings()` asks for the permission instead | fails: `'openAppNotificationSettings'` expected, `'requestNotificationsPermission'` found |
| `fake-settings-nocount`: the fake does not count the openings | fails: `<2>` expected, `<0>` found |
| `plugin-active-unstarted`: the plugin's `active()` runs before `start()` | fails: `throws StateError` expected |
| `forget-then-cancel` | fails (see point 4) |
| `wall-n7` | fails: `['28 dynamicCall f.call']` |
| `wall-wiring-free`: the wall lets `cell_reminders_wiring.dart` through | fixture fails on `5 importsStartUp …wiring` |
| `wall-builds-off`: the wall never finds `RepositoryDeletions` built | p4 and three other fixtures fail |
| `app-moves`: two lines added above the class of app.dart | passes, as intended: p4 no longer moves |
| `app-imports-wiring`: app.dart imports the wiring | the lib test and p4 fail |
| `frame-imports-reminders`: `lib/ui/common/cell_reminders.dart` imports `lib/reminders` | lib test fails |
| `repo-var`: a top-level `LocalDatabase?` variable in `units_repository.dart` | fails: `givesLayer zzLeaked`, so removing m20 lost nothing |

Logs and the script: `/tmp/claude-1000/s/999080772659/scratchpad/rv-j-gate/` (the copy is deleted).

### Must be corrected before the merge
None.

### Should be corrected, can come later
- **S1 (brief of the device run, gate of M4): the only proof that the alarm survives the restart is a manual reading.**
  - `pending()` reads the plugin's own storage (`pendingNotificationRequests`, which calls `loadScheduledNotifications`), not AlarmManager.
  - Each `flutter test` reinstalls with `-r`, which sends MY_PACKAGE_REPLACED to our boot receiver.
  - So the line "before the start: pending [K]" of the `after-restart` phase does not prove that the boot receiver set the alarm again. Only the `dumpsys alarm` taken after `adb reboot` and **before** the `flutter test` of `after-restart` proves it.
  - The test header (L37-41) and report step 7 do not say this. Write it in the device-tester's brief.
  - Also tell the tester:
    - keep `--no-uninstall` on every phase but the last of the whole run (report step 8 drops it on `observe`, which would break sequence 2 of D.3);
    - take `dumpsys notification` before each `observe` command, because the install and launch of `flutter test` may change the shade. Whether they do is not checked.
- **S2 (Thursday): a failed launch hangs the run.** When `_Run.launch` fails (L193-194), the started application is never stopped: no `reminders.stop()`, no `data.close()`, no `restore()` of the handlers. The test then hangs on a FlutterError.onError assertion until check.sh's 900 s timeout (fault `no-reports`: exit 124, `(tearDownAll) - did not complete`). The failure is still reported, but late and under the wrong reason. Stop the started application in a `catch` inside `launch`.
- **S3 (Thursday or the gate of M4): the gate test cannot see a lost alarm.** On the fake, the "restart" keeps the alarms, so a scheduler that never sets them again passes the gate test (fault `again-nothing`); only `test/reminders` and `test/startup` hold this.
  - The Linux phase also checks the day on the row, not the day the phone holds; `FakeNotifications.scheduled` gives that day.
  - Either clear the fake's alarms between the second and third start (a new `FakeNotifications` that keeps only what the plugin's storage would keep), or say in the test header that the Linux phase does not prove ScheduleAgain.
- **S4 (Thursday, docs):** `cell-reminders.md` §5 says "a signal that fails or closes is logged once". A closed signal is not logged (`cell_reminders_wiring.dart` L299: `onDone` only resets the subscription).
  - The section also does not say that when a pass throws (for example the cell types file cannot be built), the change signal is not followed until a pass succeeds (`_follow()` is reached only after `scheduler.run()` returns, L240-249). Until then, edits of cells run no pass before the next return to the foreground or change of language.
- **S5 (Thursday):** "the probe of the integration test" is still named as a user of the key range of 2,000,000,000 and above, though the gate test replaced the probe:
  - `lib/platform/notifications/notifications.dart` L31-33;
  - `docs/step-7/database.md` L398;
  - `lib/reminders/cell_reminder_facts.dart` L70 (not J's file);
  - D41 (f).
- **S6 (task K):** `PluginNotifications.openSettings()` discards the plugin's bool. Java `openAppNotificationSettings` returns `false` when no settings screen resolves or `startActivity` throws, and `CellReminders.openSystemSettings()` cannot tell a screen that nothing opened. Return a bool, or log the `false`.

### Remarks
- `disclaimer_test.dart` and `durable_saving_test.dart` start the application with `notificationsOfThisPlatform()`. On a device they would schedule real notifications, so the device run should run only the gate test file.
- `_installedForTomorrow` (L451-455) calls `ageLimitDates` without the unit's `hardwareOptions`, while `limitOf` passes them. This is harmless for the gate unit, which has none.

### FOR TASK K AND FOR TOMORROW'S TASKS
- The timer alerts of M5/M6 must use keys ≥ `NotificationKey.othersMinimum` (2,000,000,000). The cell scheduler never touches that range; it never calls `cancelAll`, and nobody else may.
- `Notifications.touches` takes one listener per process, and the wiring already holds it. A timer alert that must react to a touch goes through `StartedCellReminders`' subscription (it drops a payload that is not `unit/<id>`) or needs a change there. Do not add a second listener.
- `Notifications.active()` gives no payload on Android.
- `openSettings()` reports no failure (S6).
- `StartedApplication.reminders.stop()` must be called before `data.close()` in any new test that starts the application.

### Requirements without a test, and gaps of the trace
- PLAT-30 and PLAT-31 are not proven (D44 (ae); not this task's work).
- The phrase "as a notification" of CHK-19 (REQUIREMENTS.md L179: "The warning is shown on the home screen, during the checklist and as a notification") is proven end to end on the fake by `test/startup/cell_reminders_wiring_test.dart` L272. On a device it is still unproven until the device run.

### What I did not review
- The wiring, the deletions, the touch route and the runner (another reviewer).
- The texts and the days (the domain-checker).
- `docs/step-5/requirements-coverage.md` and section 4 of the requirements trace: I did not read them, beyond the gate.py line.
- Every device phase and the release manifest (not run).

### Questions for Arnaud
None.

**Verdict: merge.**
