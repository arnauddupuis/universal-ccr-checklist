## Task A of wave 2 (trip build): the timer alerts. Report

The phone can now alert at the end of a timer: an exact alarm, or none at all. The work is committed and `tools/check.sh` exits 0 on the last commit with a clean tree.

### Seam change: one class added
- **`lib/ui/common/timer_alerts.dart`** gains a new interface, `TimerAlertTouches`, and its fallback `NoTimerAlertTouches`.
  - The interface has one member: `Stream<RunRoute> get runsTouched`.
  - No member, signature or meaning of `TimerAlerts`, `TimerAlert`, `TimerAlertReach` or `TimerAlertScheduled` changed.
  - The file now imports `navigation/route_arguments.dart`, for `RunRoute`.
  - **Why:**
    - A touch on a timer alert has to reach the frame (decision D62 (e), point 3 of the brief).
    - Adding a member to `TimerAlerts` itself would break every class that implements it, because an interface member cannot have a default.
    - `startApplication` passes the same object as both interfaces.
- **`TimerAlertScheduled.inexact` is never returned** by the implementation (exact or nothing, D63 (f)). The value is left in the seam.
- **Our `Notifications` interface** is not one of the eight seams, but it is shared with the cell reminders. It gains three members, listed under item 1.

### tools/check.sh
- Before any change: `PASS`, exit 0 (`/tmp/claude-1000/s/999080772659/scratchpad/trip-a/check0.log`).
- On the last commit `d6089f2` (`check2.log` in the same folder):
  - `test report: 163 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 13444 of 13740 lines = 97.85% (minimum 85%)`
  - Linux integration tests: `00:36 +5: All tests passed!`, then `PASS`, exit 0.
- `git status --short`: empty.

### Gate lines
- `python3 -I tools/gate.py M5`: `M5: 27 requirements, 26 not proven` (unchanged).
- `python3 -I tools/gate.py M6`: `M6: 11 requirements, 4 not proven`. It was 6 before:
  - `FIELD-42: 1 test file(s): test/platform/notifications/notifications_test.dart`
  - `FIELD-44: 2 test file(s): integration_test/timer_background_test.dart, test/startup/timer_alerts_wiring_test.dart`
  - Still not proven: FIELD-43 (later), LIN-06, LIN-08, LIN-15 (task P).
- `python3 -I tools/gate.py M7`: `M7: 35 requirements, 29 not proven` (unchanged).

### Git
- **Worktree:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e836e29a-cad-4`
- **Branch:** `worktree-wf_e836e29a-cad-4`. It started from `7ea7905`, which is an ancestor of HEAD (checked).
- **Commits:**
  - `0845de7`: the platform, the wiring, the dispatcher, the seam class and the texts
  - `3cc9d9d`: the manifest and the lines of check.sh that pin it
  - `1b62452`: the contract tests of the platform
  - `12d8323`: the tests of the wiring, of the dispatcher and of the start-up
  - `89a6a90`: the gate test of M6
  - `fd4c20e`: `docs/step-7/cell-reminders.md`
  - `d6089f2`: a stronger test of the return to the front (fault F14 had survived)

### What I built

**1. The platform** (`lib/platform/notifications/`; commits `0845de7`, `1b62452`)
- `Notifications` gains three members:
  - `scheduleExact(content, instant)`, which returns `ExactScheduleOutcome` (`scheduled`, `exactAlarmsRefused` or `momentPassed`);
  - `canScheduleExact()`;
  - `openExactAlarmSettings()`, which calls `requestExactAlarmsPermission`. That call opens `ACTION_REQUEST_SCHEDULE_EXACT_ALARM` only while the permission is refused.
- **The plugin adapter** schedules in `exactAllowWhileIdle`, with `tz.TZDateTime.from(moment, tz.UTC)`, never in the zone of the phone.
  - It asks `canScheduleExactNotifications` first; when refused, nothing reaches the plugin.
  - It also catches `PlatformException` with the code `exact_alarms_not_permitted`.
  - A moment that has already passed gives `momentPassed`.
- **The time.** `exactMomentOf` rounds the instant UP to the whole second (see "Where I left the brief").
  - The comment of `scheduleExact` says that the plugin and Android keep whole seconds only, that the alert comes up to about one second after the instant, never before, and that the time held is never taken from an alert.
- **The channel.** `NotificationChannel.usage` is new (`notification` by default, or `alarm`).
  - With `alarm`, the plugin is given `AudioAttributesUsage.alarm`, `category: alarm`, `playSound` and `enableVibration` true, and `Priority.high`. This is the channel of the device probe (wave-1-report-p0-device.md, section 6).
  - The details of the cell reminders' channel are unchanged; a test checks this.
- **The fake** keeps exact alerts with their moment (`scheduledExact`, `ExactNotification`). It has `exactPermitted` (false by default, as on a fresh install), `grantsExactInSettings` and `exactSettingsOpened`, and `fire()` rings both kinds.
- **Contract tests**, run on both the fake and the simulated Android side:
  - exact or nothing, with a pending key left unchanged when refused;
  - never before the instant, and within one second after it;
  - an instant that has passed is refused;
  - no permission to post notifications is needed to schedule;
  - a key replaces what was pending under it, of either kind;
  - the settings of the exact alarms.
- **Tests of what the plugin is asked:** the exact mode, `UTC`, run with the phone in four zones; refused means no `zonedSchedule` call; the race; the channel.

**2. The frame interface and its wiring** (`lib/startup/timer_alerts_wiring.dart`, `StartedTimerAlerts`; commit `0845de7`)
- It implements `TimerAlerts` and `TimerAlertTouches` over the ONE `Notifications` instance of the process.
- **Key:** `othersMinimum + 100000 + slot`, for slots 1 to 99,999. A slot outside that range gets no alert.
- **`reach`:**
  - It is `notAvailable` until the first read.
  - It is read at start (`followTheForeground()`, called by `startApplication` after the binding is initialised), at each return to the front (an `AppLifecycleListener`), at each `refresh`, and at each schedule.
- **`scheduleEnd`:**
  1. It cancels the key of the slot first (the replacement holds even when the new call schedules nothing).
  2. Without permission to post notifications it schedules nothing.
  3. Otherwise it calls `scheduleExact`. A refusal gives `notScheduled`, and `reach` becomes `exactAlarmsRefused`.
- **`opens`** is `timer/<run in progress>`, read from `database.runInProgress()` within an engineering limit of 2 s. When the lookup fails, the alert is still scheduled, with `timer/`, and a warning is logged.
- **`showNow`** shows the alert under the same key, so it replaces the pending alarm and the diver never gets two alerts for one end.
- **`cancel(slot)`** cancels one key.
- **`cancelAll`** cancels the timer-range keys that the phone lists as pending or shown, plus those this process used. It never calls `Notifications.cancelAll` and never touches a cell reminder.
- **`askNotifications` and `openExactAlarmSettings`** each ask the phone, then read `reach` again.
- Every call is queued behind the one before it. No call throws: a failure is logged once, by its type, with a fixed sentence.
- **Providers:** `lib/app.dart` provides `TimerAlerts` (fallback `NoTimerAlerts()`) and `TimerAlertTouches` (fallback `const NoTimerAlertTouches()`). `startApp` in `test/support/app_fixtures.dart` gains both parameters.
- `StartedApplication` gains `timerAlerts` and `touches`.

**3. One dispatcher of the touches** (`NotificationTouchRoutes`, in `lib/startup/start_up.dart`)
- `startApplication` now builds ONE `phone = notifications ?? notificationsOfThisPlatform()`.
- The dispatcher listens to `phone.touches` from the start of the application. It routes:
  - `unitOpenedBy(opens) != null` to `unitTouches`;
  - `timer/...` to `timerTouches`;
  - anything else is dropped.
- Each stream takes one listener and keeps for it the touches that come before it listens, so the touch that launched the application is given once.
- `cell_reminders_wiring.dart`: the only change is the optional `unitTouches` constructor parameter. When it is given, the reminders listen to it instead of `notifications.touches`. The reminders' tests are unchanged and pass.
- On the timer side, a touch gives `RunRoute(run)` on `runsTouched` only while that run is still the run in progress. A run that is closed, another run, or `timer/` with no run gives nothing.

**4. The gate test of M6** (`integration_test/timer_background_test.dart`, commit `89a6a90`)
- The phase is chosen with `TIMER_ALERT_PHASE`.
- **The default phase** (Linux, fake phone) runs `startApplication`:
  - an alert 2 s ahead is exact and pending under key `2000100001`, never in the shade before its moment, then in the shade;
  - with exact alarms refused, and then with notifications refused, it is `notScheduled`, nothing is pending, and the test prints "the phone will NOT alert".
- **Device phases:** `background`, `schedule` and `observe`. Each prints `TIMER ALERT GATE:` lines with the key, the instant asked and the moment scheduled in epoch milliseconds, both permissions, `reach`, the outcome, and the pending timer alerts.
- Line printed on Linux:
  `TIMER ALERT GATE: phase fake, key 2000100001, asked epoch ms 1796696756586 (...), scheduled epoch ms 1796696757000, ... exact alarms permitted true, notifications permitted true, reach alertsWhenLocked, outcome exact, pending timer alerts [2000100001 timer/]`

**5. The texts.** There are four keys, added after the anchor `timerAlertChannelName`, which sits after `@reminderEditedLine` in all five files. All are drafts, and the de/es/pl descriptions carry "to be reviewed by independent agents".

| key | en | kind, source |
|---|---|---|
| timerAlertChannelName (anchor) | Timer alerts | (a) |
| timerAlertChannelDescription | An alert at the end of the timer of a checklist step, also when the phone is locked or the application is in the background. | (b), a behaviour of the application with no diving fact; REQUIREMENTS.md line 92 |
| timerAlertTitle | {checklist}: a timer has ended | (a); {checklist} is the title from the frozen run |
| timerAlertBody | The timer of step {step} has ended. | (a); {step} is `RunRowView.number` |

| key | fr | es | de | pl |
|---|---|---|---|---|
| ChannelName | Alertes des minuteurs | Alertas de los temporizadores | Timer-Alarme | Alerty minutników |
| ChannelDescription | Une alerte à la fin du minuteur d'une étape d'une liste de contrôle, aussi quand le téléphone est verrouillé ou que l'application est en arrière-plan. | Una alerta al final del temporizador de un paso de una lista de comprobación, también cuando el teléfono está bloqueado o la aplicación está en segundo plano. | Ein Alarm am Ende des Timers eines Schritts einer Checkliste, auch wenn das Telefon gesperrt ist oder die Anwendung im Hintergrund läuft. | Alert po zakończeniu minutnika kroku listy kontrolnej, także gdy telefon jest zablokowany lub aplikacja działa w tle. |
| Title | {checklist} : un minuteur est terminé (a non-breaking space before the colon) | {checklist}: ha terminado un temporizador | {checklist}: Ein Timer ist abgelaufen | {checklist}: minutnik się zakończył |
| Body | Le minuteur de l'étape {step} est terminé. | El temporizador del paso {step} ha terminado. | Der Timer von Schritt {step} ist abgelaufen. | Minutnik kroku {step} się zakończył. |

**The manifest and check.sh** (commit `3cc9d9d`)
- The manifest adds `<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>`, with a comment. The comment of the reminders now reads "No exact alarm for them".
- In `tools/check.sh` I changed only the comment block and these two lines:
  - `[ "$(grep -c 'uses-permission' "$MANIFEST")" = 1 ]` became `= 2`.
  - The exact list became `'<uses-permissionandroid:name="android.permission.RECEIVE_BOOT_COMPLETED"/> <uses-permissionandroid:name="android.permission.SCHEDULE_EXACT_ALARM"/> '`. This pins both permissions, by name and in order, through `tr '\n' ' '`.
- Checked with variants of the manifest: `USE_EXACT_ALARM` in place of `SCHEDULE_EXACT_ALARM` fails the list line; both permissions together fail both lines; without `SCHEDULE_EXACT_ALARM` both lines fail.
- **Sources for the permission**, as `docs/step-5/research/uiux.md` quotes them:
  - F6.12, from the Android reference entry for `USE_EXACT_ALARM`: "This is only intended for use by apps that rely on exact alarms for their core functionality. You should continue using SCHEDULE_EXACT_ALARM if your app needs exact alarms for a secondary feature that users may or may not use within your app." and "Keep in mind that this is a powerful permission and app stores may enforce policies to audit and review the use of this permission."
  - F6.10: "Your app should use exact alarms, and declare either SCHEDULE_EXACT_ALARM or USE_EXACT_ALARM permission, only if a user-facing function in your app requires precisely-timed actions."
  - F6.11: "Starting in Android 14, the SCHEDULE_EXACT_ALARM permission is no longer being pre-granted to most newly installed apps targeting Android 13 and higher—the permission is denied by default."
  - The plugin README (23.0.4, line 391) says `USE_EXACT_ALARM` "could be subject to approval and auditing by the app store(s)".
  - **The Google Play policy text was not quoted:** the research says it was not fetched (uiux.md line 1438), and I did not fetch it.

`docs/step-7/cell-reminders.md` now says what is true of the touches, and has a new section 7 on the second user of the notifications.

### Where I left the brief, the plan or the map
1. **Rounded up, not cut.** The brief asks the comment to say "an alert can come up to a second early". The code shows that the cut comes from the plugin's Dart side: `TZDateTimeMapper.toMap` drops the milliseconds, which matches the probe's `origWhen`.
   - I round the moment UP to the whole second, so the alert is never early. An early alert on a minimum, such as R37 or R46, could lead the diver to stop at 2:59, which records a test stopped short.
   - The comment says "up to about one second after it" and "the time held is never taken from an alert".
2. **The phone's language for the channel.** Its name and description follow the language of the phone, not the language chosen in the app. Android's settings, where the diver reads them, are in the phone's language, and the wiring has no access to the language shown (I may touch `cell_reminders_wiring.dart` for the dispatcher only).
3. **The run id is found by the wiring at schedule time** (`database.runInProgress()`), not passed in `TimerAlert`. This avoids a seam change.
4. **`momentPassed` is judged on the instant asked**, not on the rounded moment.
5. **The plan's "find the notification through `active()`"** is done by the `background` phase, which polls `active()` itself.

### Requirements my tests now prove
- **FIELD-44**, REQUIREMENTS.md line 92: "The phone also alerts when the application is in the background or the phone is locked."
  - `test/startup/timer_alerts_wiring_test.dart`: "FIELD-44 ... the end of the timer of a row is scheduled at its instant in an exact mode..." and "FIELD-44 ... ONE notifications for the process..."
  - `integration_test/timer_background_test.dart`: the fake sequence and the device phases. The device run is still to do.
- **FIELD-42, the part "vibrates and plays a sound"**, as the alert asks it of the phone (heard and felt on a device only). REQUIREMENTS.md line 92: "the application shows it, vibrates and plays a sound". The test is in `test/platform/notifications/notifications_test.dart`. The part "shows it" belongs to task P.

### Faults
I planted 23 faults in a copy in my scratch folder (now deleted); the script is `/tmp/claude-1000/s/999080772659/scratchpad/trip-a/tools/faults.py`, with the logs `faults.out` and `faults2.out`. Twenty-one were caught and two survived (F2 under `TZ=UTC`, and F20).

| # | Fault | Result and what the tests printed |
|---|---|---|
| F1 | an inexact mode | caught: `Expected: 'exactAllowWhileIdle' Actual: 'inexactAllowWhileIdle'` |
| F2 | local time read as UTC, run under `TZ=UTC` | **survived** under UTC, as expected: this is why the test runs under several TZ values |
| F2b | the same, under `TZ=Europe/Paris` | caught: `Expected: a value less than 0:00:01 Actual: 1:00:00.962033` |
| F2c | scheduled in the zone of the phone | caught: `Expected: 'Etc/UTC' Actual: 'Europe/Paris'` |
| F3 | a cancel that misses the key | caught: `Expected: [2000100004] Actual: [2000100003, 2000100004]` |
| F4 | the wiring falls back to an inexact alarm | caught: `Expected: ...notScheduled Actual: ...inexact` |
| F4b | the platform falls back to an inexact alarm | caught: `Expected: ...exactAlarmsRefused Actual: ...scheduled` |
| F5 | `cancelAll` of the phone | caught: `Expected: [1] Actual: []` (the cell reminder was gone) |
| F6 | a timer alert cancels a cell reminder | caught: `Expected: [1] Actual: []` |
| F7 | a second listener of the touches | caught: `Expected: non-empty Actual: []`, `Bad state: No element` (cell_reminders_wiring_test included) |
| F8 | a second instance of the notifications | caught: `Expected: alertsWhenLocked Actual: notAvailable` |
| F9 | the touch of a timer alert handed to the cell reminders | caught: `Expected: [RunRoute(1, null)] Actual: []` |
| F10 | the touch of a closed run opens it | caught: `Actual: [RunRoute(1, null), RunRoute(1, null)]` |
| F11 | a refused second schedule leaves the first | caught: `Expected: empty Actual: [2000100003]` |
| F12 | the moment cut down, so up to 1 s early | caught in both files: `Expected: ...08:00:31.000Z Actual: ...08:00:30.000Z` |
| F13 | the channel without the alarm usage | caught (the channel compared unequal) |
| F14 | the reach not read on the return to the front | it **survived** the first version of the test, which called `refresh` itself; the test was strengthened (`d6089f2`), then caught: `Expected: alertsWhenLocked Actual: notificationsRefused` |
| F15 | the dispatcher loses the launch touch (broadcast) | caught: `Actual: []` |
| F16 | the alarm channel without vibration | caught: `Expected: true Actual: <false>` |
| F17 | a slot beyond the range gets a key | caught: `Expected: null Actual: NotificationKey(2000200000)` |
| F18 | the fake ignores the refusal of exact alarms | caught: `Expected: exactAlarmsRefused Actual: scheduled` |
| F19 | no check of the permission to post notifications | caught: `Expected: notScheduled Actual: exact` |
| F20 | `stop()` does not stop following the foreground | **survived**: an equivalent fault, because `_read` already returns once stopped, so the behaviour holds |
| F21 | following the foreground twice | caught: `Actual: ['isPermitted', 'isPermitted']` |

The platform and wiring tests also pass under `TZ=UTC`, `Europe/Paris`, `Pacific/Auckland`, `America/New_York` and `Pacific/Kiritimati` (platform only): `All tests passed!` for each.

### Existing tests I corrected (only lines my change made wrong; no assertion weakened)
- `test/reminders/support.dart`: `CountingNotifications` and `RecordingNotifications` forward the three new members of the interface.
- `integration_test/cell_notification_test.dart`: `_NextProcess` forwards the same three.
- `test/platform/notifications/notifications_test.dart`: `Phone` gains the exact-alarm setters, and the list of calls that "throw before start()" gains the three new ones.
- `test/support/app_fixtures.dart`: the two new parameters of `startApp`.

### For the next tasks
- **P (the parts):**
  - Build the alert as `TimerAlert(slot: part.row.number!, endsAt: start + duration, title: t.timerAlertTitle(<checklist title>), body: t.timerAlertBody(number))`.
  - Show the line of the reach from `alerts.reach`:
    - `notAvailable` or `notificationsRefused`: offer `askNotifications()`;
    - `exactAlarmsRefused`: offer `openExactAlarmSettings()`.
  - Call `showNow` when a timer ends on screen and `scheduleEnd` did not return `exact`.
  - Never expect `inexact`.
- **G (the join):**
  - Get the alerts with `context.read<TimerAlerts>()`, and re-schedule the running timers on open and on resume. `reach` is read again by itself on resume.
  - **Open the run of a touch:** listen ONCE, for the life of the app, to `context.read<TimerAlertTouches>().runsTouched`. A touch that comes before anything listens is kept for the first listener.
  - Push the run screen with the `RunRoute` on top, unless it is already on top. The same pattern as `AppNavigator.openUnitFromNotification` plus a runner like `CellRemindersRunner`, after the first frame.
  - This lives in `lib/navigation`, which is not mine.
  - In widget tests, do not `await` a stream cancel and then pump: with Flutter 3.50.1, the next frame never ends (seen here).
- **C (the closing):** after a complete, an abort or a cancel, call `context.read<TimerAlerts>().cancelAll()`. It cancels timer alerts only.
- **E, H:** nothing to call. A touch on a reminder still opens the unit on top.
- **Permission flow:** `askNotifications()` from a run reaches the status of the cell reminders at their next pass, which is the next return to the front.

### For the device tester (package `io.github.arnauddupuis.universalccrchecklist`)
- **Do not use `flutter test`** for `schedule` or `observe`: its force-stop at the end removes the alarms. Use the probe's method instead:
  1. `flutter build apk --debug -t integration_test/timer_background_test.dart --dart-define=TIMER_ALERT_PHASE=<phase>`
  2. `adb install`
  3. `adb shell pm grant $P android.permission.POST_NOTIFICATIONS`
  4. `adb shell appops set $P SCHEDULE_EXACT_ALARM allow` (or `deny`, or unset)
  5. `adb shell am start -n $P/.MainActivity`
  6. `adb logcat -v epoch -s flutter`, and look for `TIMER ALERT GATE:`.
- **background:** within 45 s, press HOME and lock the phone (`input keyevent KEYCODE_HOME`, then `KEYCODE_SLEEP`). The phase polls the shade itself and asserts that key `2000100001` is posted, never before the instant asked. Cross-check with `dumpsys notification --noredact | grep "|2000100001|"`.
- **The refused run:** with `deny`, the line says `outcome notScheduled` and "the phone will NOT alert: exactAlarmsRefused".
- **After a kill:** run `schedule` (90 s ahead), then `am kill`, then poll `dumpsys`, then `install -r` the `observe` APK and start it.

### Decisions taken
1. `SCHEDULE_EXACT_ALARM`, never `USE_EXACT_ALARM` (sources quoted above).
2. `exactAllowWhileIdle`: the probe saw it deliver within one second, locked, in forced deep idle and after `am kill`.
3. Keys are `othersMinimum + 100000 + slot`, for slots 1 to 99,999. This is map O4, with an upper bound added so that the range is closed.
4. The channel id is `timer-end`, and its names are in the phone's language.
5. The moment is rounded up; the past is judged on the instant asked.
6. Without permission to post notifications, nothing is scheduled.
7. The run id is looked up at schedule time, with a 2 s limit; a failed lookup still schedules the alert.
8. Calls are queued; `reach` is pessimistic until the first read; the plugin is started at application start.
9. `runsTouched` has one listener at a time, and touches that come before it listens are kept for it.
10. The dispatcher lives in `start_up.dart`.

### What I did not do
- I did not write the code that opens the run screen from a touch. It belongs to G, which owns `lib/navigation`.
- I ran nothing on a device.
- I did not fetch the Play policy text.
- I did not do the Thursday items of D62 (g).
- I did not run the gate on the release package.
- I need no change in any file that is not mine.

### Questions for Arnaud
None.
