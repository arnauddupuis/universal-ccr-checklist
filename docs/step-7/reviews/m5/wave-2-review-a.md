## Review of task A, wave 2 of the trip build (the timer alerts)

### 1. What I reviewed
- **Commit:** d6089f2 (branch worktree-wf_e836e29a-cad-4), compared with 7ea7905.
- **Checkout:** a detached checkout of d6089f2 in my own worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_5b17e546-d2d-1`.
  - `git rev-parse --show-toplevel` gave that path; `git rev-parse HEAD` gave d6089f2ba383d38ddf2547643d144af87fc38d90.
  - The task told me to detach the checkout. My persona's rules forbid `checkout`, but this was the only git command that wrote, and only in my own new worktree.

### 2. Checks
- **`tools/check.sh`** (first run in the new checkout): exit 0.
  - Last lines: `TIMER ALERT GATE: ... outcome exact, pending timer alerts [2000100001 timer/]` … `01:10 +5: All tests passed!`, `PASS`.
  - `test report: 163 suites, 1 skipped test(s), 1 allowed`.
  - `coverage: 13455 of 13740 lines = 97.93%` (the implementer reported 13444, 97.85%; the difference is small and the check still passes).
  - Log: `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-a/check.log`.
- **`git status --short`:** empty before and after.
- **`python3 -I tools/gate.py`:**
  - M6: `11 requirements, 4 not proven`. FIELD-42 and FIELD-44 are now named; FIELD-43, LIN-06, LIN-08 and LIN-15 are not proven.
  - M5 and M7 are unchanged.
- **Five time zones:** `flutter test test/platform/notifications test/startup` passed under TZ=UTC, Europe/Paris, Pacific/Auckland, America/New_York and Pacific/Kiritimati (`All tests passed!`, 236 tests each).
- **The manifest pin** (lines 63–64 of check.sh, run on copies of the manifest):

| manifest | exit |
|---|---|
| unchanged | 0 |
| `USE_EXACT_ALARM` added | 1 |
| `SCHEDULE_EXACT_ALARM` removed | 1 |
| `SCHEDULE_EXACT_ALARM` replaced by `USE_EXACT_ALARM` | 1 |
| a third permission (`VIBRATE`) on the same line | 1 (the count line misses it; the list line catches it) |

- **Not run (needs a device):** the phases `background`, `schedule` and `observe` of `integration_test/timer_background_test.dart`, and real sound and vibration (FIELD-42, FIELD-44). They go to the device-tester.

### 3. The seam
- **What changed:** an ADDED interface `TimerAlertTouches` (`Stream<RunRoute> runsTouched`) and `NoTimerAlertTouches`, in `lib/ui/common/timer_alerts.dart`, which now imports `navigation/route_arguments.dart`. `TimerAlerts`, `TimerAlert`, `TimerAlertReach` and `TimerAlertScheduled` are unchanged.
- **Also changed:** `Notifications` (not a seam) gains `scheduleExact`, `canScheduleExact` and `openExactAlarmSettings`.
- **Breakage of the other tasks:** none found on the branches as they are.
  - `git grep 'implements (Notifications|TimerAlerts)'` on R (cad-1), S (cad-2) and P (cad-3) finds only files that are the same as on main, plus P's `parts_fixtures.dart`, which implements `TimerAlerts`, which is unchanged.
  - R also edits `test/support/app_fixtures.dart`, in other parts of the file. I did not try the merge.

### 4. My lens, point by point
1. **Exact or nothing.**
   - What holds:
     - The plugin is asked for `exactAllowWhileIdle` with `tz.TZDateTime.from(moment, tz.UTC)`; a refusal is checked before the call (no `zonedSchedule`) and caught after it (`exact_alarms_not_permitted`).
     - I read every mode in `FlutterLocalNotificationsPlugin.java` 23.0.4 (`setupAlarm`, `setupAllowWhileIdleAlarm`, `rescheduleNotifications`, `scheduleNextNotification`). An exact mode either calls `checkCanScheduleExactAlarms` and throws, or after a reboot drops the alarm from the cache. The plugin never falls back to an inexact alarm by itself.
     - An instant that has passed gives `momentPassed`.
     - Mode, channel (importance 4, `USAGE_ALARM`, vibration on, category alarm, priority high) and permission (`SCHEDULE_EXACT_ALARM`) match what the probe ran (p0-probe report, steps 1 and 2; p0-device report, section 6).
   - Difference from the probe: the probe created its channel explicitly. Here the plugin creates it from the details of the first notification, with the same values. This is equivalent on paper and is checked on the device.
2. **The cell reminders are untouched.**
   - `test/reminders` and `test/startup` changed no assertion. Only the forwarders of the three new members were added (`support.dart`, `cell_notification_test.dart`).
   - There is ONE `notificationsOfThisPlatform()` in lib (start_up.dart:170).
   - The sweep of the reminders cancels only `key.isRow` keys (cell_reminder_plan.dart:339); my fault R4 is caught by the M4 test of D41 (f).
   - Timer keys are 2,000,100,001 to 2,000,199,999. The wiring's `cancelAll` takes only `isTimerKey` keys, and no code of lib calls `Notifications.cancelAll`.
3. **The dispatcher.**
   - It listens from the start; each of its two streams has one listener and keeps what comes before it listens.
   - `unit/` goes to the reminders, `timer/` to the alerts, anything else is dropped.
   - A closed run, another run, or a lookup that fails gives nothing.
   - The launch touch is given once (test at timer_alerts_wiring_test.dart:893).
4. **The reach.** It is read at start (`followTheForeground` after `ensureInitialized`), on resume (`AppLifecycleListener`), on `refresh` and by each schedule. The two ways out, `askNotifications` and `openExactAlarmSettings`, read it again.
5. **The manifest and the check.** Exactly one permission is added. The check pins both permissions by name and in order (table above), and nothing else of the check changed.
6. **The gate test.**
   - On the fake, the default phase cannot pass with nothing scheduled (fault G1 caught).
   - On Linux it uses temporary folders and `InMemorySettingsStore`.
   - The device phases are weak: see Should 1.
7. **app.dart and the start-up.**
   - They follow the manner of the cell reminders: optional parameters and a provider with a fallback.
   - The wall test passed inside `check.sh`.
   - Small difference: `Provider<TimerAlerts>(create:)` is used where the reminders use `.value`.

### 5. Faults I planted (22 in the code, plus the manifest cases above): all caught
Script and logs: `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-a/tools/faults.py`, `faults.txt`, `faults.out`, `gate.out`.

| # | Fault | Caught by |
|---|---|---|
| R1 | plugin uses the alarmClock mode | `Expected 'exactAllowWhileIdle' Actual 'alarmClock'` |
| R2 | inexact fallback on the error of the race | `exactAlarmsRefused` vs `scheduled` |
| R3 | no check of the permission before the call | `not contains 'zonedSchedule'` |
| R4 | the reminders' sweep cancels timer keys | `cell_reminders_test`, `cancel 2000000001` |
| R5 | `isTimerKey` covers every key | the cell reminder is gone, `[1]` vs `[]` |
| R6 | unit touches on a broadcast stream | `Bad state: No element` |
| R7 | a touch opens a run that is not in progress | `[RunRoute(1), RunRoute(1)]` |
| R8 | the reach is not set on a refusal | `exactAlarmsRefused` vs `notAvailable` |
| R9 | `momentPassed` reported as exact | `notScheduled` vs `exact` |
| R10 | a second added to a whole second | `08:00:30` vs `08:00:31` |
| R11 | key off by one | `2000100001` vs `2000100000` |
| R12 | the reminders listen to the phone directly | `Bad state` |
| R13 | importance max | the channel compares unequal |
| R14 | the app drops the given touches | `same instance` fails |
| R15 | no `followTheForeground` | `notAvailable` |
| R16 | `showNow` under another key | `[2000150006]` |
| R17 | `opens` carries no run id | `'timer/17'` vs `'timer/'` |
| R18 | usage notification instead of alarm | the channel compares unequal |
| R19 | an unknown touch goes to the timers | the lists differ |
| R20 | the fake always permits exact alarms | `false` vs `true` |
| R21 | scheduled without the permission to post notifications | `notScheduled` vs `exact` |
| G1 | the wiring says exact and schedules nothing (gate test on Linux) | `contains NotificationKey(2000100001) Actual []` |

### Must be corrected before the merge
None.

### Should be corrected, can come later
1. **The device phases of the gate test can pass having proven nothing** (Thursday round, before the device run of Saturday).
   - Where: `integration_test/timer_background_test.dart` lines 309–328 and 335–341.
   - In `background` and `schedule`, `expectScheduledAsPermitted` passes when the reach is not `alertsWhenLocked`. The check of the shade sits under `if (outcome == exact)`.
   - So a phone with exact alarms refused (the default of a fresh install, D63 (f)), or a `flutter test` install that did not keep the grants, gives a GREEN FIELD-44 phase.
   - `observe` also passes when the alert is still pending.
   - Correction: `background` and `schedule` fail unless the reach is `alertsWhenLocked`. A separate phase or define covers the "refused" run. `observe` requires the alert in the shade once its moment has passed.
2. **A touch on a timer alert can be dropped at a cold launch** (Thursday round).
   - Where: timer_alerts_wiring.dart:394 and start_up.dart:712.
   - `_route` puts the engineering limit of 2 s on `data.open()` plus the query. A launch from the touch on a slow phone opens the home screen instead of the run (logged).
   - Correction: wait for the opening of the data without a limit, or put the limit on the query only.
3. **The channel's names follow the phone's language** (presentation; Thursday round).
   - The cell reminders' channel follows the language the app shows (`cell_reminders_wiring.dart` `_language()`), and the title and body of the alert come from the caller in the app's language.
   - Correction: one rule for both channels.
4. **Two sets of texts for the same notification** (wave 3, G).
   - A adds `timerAlertTitle` and `timerAlertBody`. P (cad-3, `timed_step_part.dart` line 226) builds its alert with its own `timerEndTitle` and `timerEndBody`.
   - G keeps one set; the unused keys go on Thursday.
5. **The Play policy text was not fetched** (after the trip; the build is sideloaded). D63 (f) asked for it.
6. **D63 (f) is now out of date on one point** (main session, in decisions.md).
   - D63 (f) says "an alert can come up to one second early". The code rounds UP, so the alert never comes before the instant.
   - This is the safer reading, and the time held is unaffected: the timer model records the duration exactly (timer_model.dart:30).

### Remarks
- The merged manifest of a release also carries `VIBRATE` and `POST_NOTIFICATIONS` from the plugin's manifest. The check pins the source manifest only, as its comment at line 52 says. The release gate was not run.
- `Provider(create:)` in app.dart will not follow a new instance on a rebuild. That is harmless, because the start-up gives one instance.

### FOR THE NEXT WAVE
- `runsTouched` makes a new stream at each call, and only the latest listener receives touches. G must listen ONCE, for the life of the app, outside a `build`.
- `TimerAlertScheduled.inexact` is never returned (P still tests for it; this is harmless).
- `opens` names the run in progress when the alert was SCHEDULED. If the lookup failed, the touch opens nothing.
- The reach is `notAvailable` until the first read finishes after start.
- `cancelAll` takes off pending AND shown timer alerts.
- In widget tests, do not await a stream's cancel and then pump (Flutter 3.50.1; seen by the implementer, and the tests work around it).

### Questions for Arnaud
None.

### What I did not review
- The five translations: not mine; they are drafts.
- `docs/step-7/cell-reminders.md`: read briefly only.
- The merge with R, S and P.
- Anything on a device.

Scratch: `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-a` (the copy of the project is deleted; the logs and scripts are kept).

Verdict: merge
