I recommend merging 8f15eed. I found nothing that makes a diver see or record something wrong, lose what he typed, or get a permission request he did not ask for. Nothing in the round opens Android's dialog unless the diver touches a button. Six points can wait for a later round. Three things first:
- **Letter (e) needed a link, and it is in place.** The implementer added `followOnePermission` (`lib/startup/start_up.dart` L264–294) and `StartedCellReminders.readThePermissionAgain()` (`lib/startup/cell_reminders_wiring.dart` L170). These are the only additions to a seam outside letter (d), and they change no existing signature. I checked them and planted two faults in them (see 1 and 5).
- **Letter (f): reminders do wait on the shipped content, so the notice will appear on Arnaud's phone.** I reran the implementer's test. A new Sidewinder unit with three galvanic cells (invented dates), the first with an invented month of manufacture, gives `ReminderStatus(notPermitted, waiting 4)`. After "Allow", 4 are scheduled: cell 1 at LV1 and LV2, cells 2 and 3 at LV1. Their texts are "age limit from its installation" three times and "age limit from its manufacture" once. In my own probe, three cells without a month of manufacture give `waiting 3`, then 3 scheduled.
- **No questions for Arnaud.** The word "Apps" (and its translations) in the path of the "could not be opened" line must be checked on a device.

## What I reviewed
- Commit 8f15eed (branch `worktree-wf_8e06e334-74b-1`), cut from main at 03861e5. The round is `git diff 03861e5 8f15eed`: 33 files, +1762 −39.
- My checkout is `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_8e06e334-74b-2`, made a detached checkout with `git checkout --detach 8f15eed`. `git rev-parse --show-toplevel` gives that path, and `git rev-parse HEAD` gives 8f15eed58e1327cbc2b8cfc6d4c4261ea2691a4f.
- My probes and faults ran in one scratch copy (`/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-k7/copy`), which I deleted afterwards. I also deleted `build/` and `.dart_tool` of my checkout.
- Kept in `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-k7`: `probes/` (my two probe files), `icon.svg` and `icon.png`, and `build.log`.

## The checks
- **`tools/check.sh`** in my checkout: **exit 0**.
  - Unit and widget tests: `04:53 +6502 ~1: All tests passed!`.
  - Integration tests on the Linux target: `02:48 +10: All tests passed!`, then `PASS`.
  - `git status --short` was empty before and empty after.
- **`flutter build apk --release`** in my checkout: **exit 0**, `✓ Built build/app/outputs/flutter-apk/app-release.apk (69.5MB)` (69,502,979 bytes; installed nowhere).
  - `aapt2 dump resources` (build-tools 36.0.0) shows `drawable/ic_notification () (file) res/vO.xml`, and `mipmap/ic_launcher` from mdpi to xxxhdpi plus `(anydpi) res/BW.xml`. The release build keeps both the notification drawable and the launcher icon.
  - `aapt2 dump xmltree` on `res/vO.xml` shows: 24 dp, viewport 54, translate −27, the two paths with only `strokeColor #ffffffff`, and no fill.
  - `git status --short` after the build: empty.
- **`python3 -I tools/gate.py M4`**: "M4: 32 requirements, 0 not proven". CHK-19 is named in 7 test files.
- **`git diff --stat 03861e5 8f15eed`** on these paths is empty: the manifest, `pubspec.yaml`, `pubspec.lock`, `input_data`, `docs/content`, `assets`, `lib/data`, `lib/rules`, `lib/ui/run`, `lib/reminders` and `lib/ui/common/timer_alerts.dart`.
- **Not run:** anything on a device (see "For the device-tester").

## My lens, point by point

### (1) Each letter of D78
- **(a) The notice on the screen of a unit.**
  - `ReminderPermissionNotice` is in `unit_screen.dart` L295–358. It is placed at L200 (`if (!unit.archived) const ReminderPermissionNotice()`), just before `UnitsHeader(unitCellsHeader)`.
  - It shows only when `wantsPermission && !noticeHidden`, in a NoticeBox with the info style.
  - "Allow notifications" calls `asks.ask(reminders)`. While the call runs, both buttons are disabled and the first one reads "Asking the phone…".
  - "Not now" calls `sayNotNow` and asks the phone nothing.
- **(b) What the diver said is kept in the frame.**
  - It is held by `lib/ui/common/reminder_permission_asks.dart`, a ChangeNotifier provided by `lib/app.dart` beside the CellReminders, high in the MultiProvider. A change of theme or language does not recreate it. Nothing is stored.
  - `ask()` is guarded by `_asking`. In its `finally`, it sets `askedNotPermitted` to "status is not permitted".
  - `noticeHidden` is `notNow || askedNotPermitted`.
- **(c) The settings section.** `_RemindersSection` (`settings_screen.dart` L729–815) shows, in order: heading, paragraph, line of state (none while unknown), button (when not permitted, whatever "Not now" was), refused line, row, failed line.
- **(d) `openSystemSettings`** now returns `Future<bool>`.
  - It returns true after the call, and false in the `catch` after it logs `settingsFailed`. `NoCellReminders` returns false.
  - The only implementers in `lib/` are `StartedCellReminders` and `NoCellReminders`. In `test/` it is `FakeCellReminders` (`settingsOpen`); a test subclass of it is fine.
- **(e) The link between the two ways to the permission.** See (5).
- **(f)** See the top of this report.
- **(g) The small icon.** See (6).
- **Faults:** see (10). Each letter has at least one planted fault that a shipped test catches, except the two gaps named there.

### (2) Nothing asks by itself
- Every caller of `askPermission` and `askNotifications` in `lib/`:
  - `reminder_permission_asks.dart` L64, called only from the button at `unit_screen.dart` L340 and the button at `settings_screen.dart` L722;
  - `timed_step_part.dart` L755, the button of a timed step;
  - the two wirings, `cell_reminders_wiring.dart` L177 and `timer_alerts_wiring.dart` L399, reached only through those buttons;
  - `CellReminderScheduler.askPermissionAndRun`, which nothing in `lib/` calls.
- `followOnePermission` calls only `readThePermissionAgain` (a pass, which reads `isPermitted`) and `refresh` (`_read`, which reads `isPermitted` and `canScheduleExact`). Neither asks for anything.
- My probe through a started application (FakeNotifications, a new installation with empty settings):
  - "Accept", then the home screen: `timesAsked` 0.
  - The settings with the button shown: 0.
  - The screen of the unit with the notice: 0.
  - "Not now": 0, and the notice is gone.
  - Back to the settings, then "Allow notifications": 1. The status becomes permitted, 3 reminders are scheduled, and the reach is `alertsWhenLocked`.
- I did not open the screen of a run on a timed step in a started application.

### (3) The states (my widget probes, all passing)
- **P1:** unknown gives no notice. Moving to waiting brings it in place; not permitted with nothing waiting removes it; waiting brings it back; permitted removes it. Waiting again after permitted (revoked in Android) brings it back. No ask in any of these.
- **P2:** I left the unit while the ask ran, then let it complete as a refusal. There was no exception and no setState on a disposed state. The notice of another unit is hidden. In the settings, the refused line shows and the button still asks (`askPermission` count 2).
- **P3:** I left the settings while `openSystemSettings` ran, then it completed with false. There was no exception (the `mounted` guard at L743).
- **P4:** an ask started on a unit shows as running in the settings (button disabled). Once permitted, the button goes and the line reads "Notifications are allowed.". One ask in all.
- "Not now" on one unit hides the notice on another, and the settings keep their button after "Not now" (the implementer's tests, which pass).

### (4) The seam of letter (d)
- Nothing else changed in the interface, in `lib/startup` or in `lib/reminders`: the `lib/reminders` diff is empty. The diff of `cell_reminders_wiring.dart` is only `readThePermissionAgain` (new) and the bool.
- Changed lines of existing tests, each with its reason:
  - `cell_reminders_runner_test.dart`: `await` became `expect(..., isFalse)`. Stricter.
  - `cell_reminders_wiring_test.dart`: now expects true, and a new test expects false plus one `settingsFailed` error. Stricter.
  - `settings_screen_test.dart` `_readFromTheTheme`: one entry added, because the row is now always read. Still exact.
  - `notifications_test.dart`: the pinned icon name follows the new resource. Same strength.
- No assertion is weakened.

### (5) Letter (e), the two ways to the permission
- **Without the link, each side would stay stale until the next return to the foreground.** The reminders read the phone only at a pass, and the timer alerts only in `refresh()` and `_read()` (`timer_alerts_wiring.dart` L266–278, on resume at L230 and at a schedule or an ask).
- **What the link does** (`start_up.dart` L264–294): it listens to `timerAlerts.reach` and to `reminders.status`. When both are known and disagree on "permitted", it runs a reminders pass or `refresh()` on the alerts.
  - Both sides read `Notifications.isPermitted()`, so two reads that agree end it.
  - Both are ValueNotifiers, which fire only on a change, so it cannot loop.
  - A pass that fails leaves the status as it was, so nothing fires.
  - After `stop()`, both sides return early.
- **On a real phone, from the code:**
  - `requestNotificationsPermission()` (`plugin_notifications.dart` L131) completes once the diver answers. `askPermission` of the reminders then runs `_pass()`, the status becomes permitted, and the listener calls `refresh()`. The other way works the same.
  - Separately, `CellRemindersRunner` runs a pass on `AppLifecycleState.resumed` (`cell_reminders_runner.dart` L141), and the timer alerts refresh on resume (L230).
  - Whether Android's dialog pauses and resumes the activity is not in any file: only the device can show it. Either way, the reads after the call settle the state.
- **Tests:** `test/startup/reminder_permission_test.dart` proves both ways through a started application, and my probe adds the way through the settings.
  - The other way is proven by `TimerAlerts.reach`, which `_ReachLine` draws, not by opening a run screen.

### (6) Nothing else changed; the icon
- Every hunk of the diff belongs to a letter, or to the test infrastructure (`screen_case.dart`, `all_cases.dart`) or `docs/step-7/cell-reminders.md`.
- **The drawable** is the two `pathData` of `ic_launcher_monochrome.xml`, unchanged (my `diff` of the `pathData` lines: identical), white strokes, no fill.
  - I rendered it with magick (`icon.png`): a rounded box with a tick, white outlines on the dark ground, nothing filled.
- **The names agree:** `PluginNotifications.icon` is `'@drawable/ic_notification'`, `keep.xml` keeps `@drawable/ic_notification`, and the pinned test expects the same name.
- **The launcher icon is still kept** by the manifest (`android:icon="@mipmap/ic_launcher"`, L20), and the release package holds it. Nothing else names `@mipmap/ic_launcher` by its string.

### (7) What a screen reader hears (P5 and P6, `readLabels`)
- **Unit with the notice:** "… Past checklists, [notice sentence], Allow notifications, Not now, Cells, Cell 1: not entered …". Each label is read once, the buttons have their names, and the notice comes before the heading of the cells.
- **While asking:** the first button is read as "Asking the phone…". Its node is `isButton, hasEnabledState`, not enabled. D78 (a) asks for this change of name ("says that it runs").
- **Settings, read after the heading:**
  - unknown: [header, paragraph, Notification settings of Android];
  - permitted: [header, paragraph, Notifications are allowed., row];
  - not permitted, waiting or not: [header, paragraph, Notifications are not allowed., Allow notifications, row];
  - after a refusal and a failed open: [header, paragraph, not allowed, Allow, refused line, row, failed line].
- Nothing is read before its heading, and each line is read once.

### (8) The texts
- **`reminderPermissionText`:** "The application can notify you when a cell nears one of its age limits, if the phone allows its notifications; without them, the warnings stay on the home screen and in the checklist."
  - It matches REQUIREMENTS.md L179, "The warning is shown on the home screen, during the checklist and as a notification.", and D40 (l), "the application is whole without it".
  - It names no duration and no limit, and "can" makes no promise.
  - fr, de, es and pl say the same, with their marks (fr has the space before ";"). In de, es and pl the description is marked "to be reviewed by independent agents"; the fr description is "made by the implementing agent", as for the existing fr keys.
- **The other new texts** (the refused line, the row, the failed line) say no more than D62 (d) and D78 (c), (d).
- **"CCR Checklist"** is the fixed `android:label` of the manifest, the same in every language. "Notifications" is seen on `pictures-d16346a/03-app-info.png`. "Apps" is on no picture.
- **The settings paragraph** is unchanged, and no word of it is false. But it says "The application **sends** a notification…" where the notice says "can notify", and it leaves out "in the checklist". See "Should be corrected", 3.

### (9) Room at 200%
- `screens_room_test` runs every screen case at 100% and 200% in the five languages, including the two new cases. The whole check passed.
- **`k7-unit-notice-en-100.png`:** the blue info box sits between "Past checklists" and "Cells". The sentence is on 4 lines, and "Allow notifications" and "Not now" are on one row, apart. The unit in that picture has no cells entered, because the notice depends on the global status, as D78 (a) says.
- **`k7-unit-notice-de-200.png`:** German at 200%. The sentence wraps in whole words. "Benachrichtigungen erlauben" is on two lines, left-aligned, and "Nicht jetzt" is on its own row to the right. Nothing is cut.
- **`k7-settings-not-allowed-en-100.png`:** heading, paragraph, "Notifications are not allowed.", the outlined button "Allow notifications", and the row with the open_in_new icon.
- **`k7-settings-after-ask-en-100.png`:** the same, plus the refused line under the button, and a grey NoticeBox under the row with the path "Apps, then CCR Checklist, then Notifications".
- **The device picture `pictures-d16346a/25-e-notif-statusbar.png`:** the small icon in the status bar is a plain white disc, and the heads-up shows a ring. This confirms what D77 (c) describes.
- **`03-app-info.png`:** "App info", "CCR Checklist", "Notifications: Off".

### (10) My faults, each planted in the scratch copy and then restored

| # | Fault | Test that fails |
|---|---|---|
| F1 | The notice also on an archived unit (`if (!unit.archived)` removed) | `reminder_permission_notice_test` "not on an archived unit": `Found 1 widget with key 'reminderPermissionNotice'` |
| F2 | No guard `if (_asking) return;` in `ask()` | `reminder_permission_asks_test`: `Expected ['askPermission'] Actual ['askPermission','askPermission']`. The widget tests miss it, because the button is disabled. |
| F3 | The settings button hidden after "Not now" | notice test "the settings keep their button": `Found 0 widgets with key 'remindersAllow'` |
| F4 | The way from the reminders to the alerts removed (`timerAlerts.refresh()`) | `reminder_permission_test` "D78 (e), the other way": `Expected alertsWhenLocked Actual notificationsRefused` |
| F5 | `readThePermissionAgain` does nothing | `reminder_permission_test`: two tests fail (`Expected <3> Actual <4>`; `Expected permitted Actual notPermitted`) |
| F6 | `if (mounted)` removed in `_openSettings` | **No shipped test.** Only my probe P3 caught it: "setState() called after dispose()". |
| F7 | `keep.xml` back to `@mipmap/ic_launcher`, or the drawable renamed or deleted | **No test.** A grep finds no test or tool that reads `keep.xml` or `res/drawable`; only a release build or a device would show it. |
| F8 | The notice shown on "not permitted" with nothing waiting | notice test "not permitted, no reminder waiting": `Found 1 widget` |
| F9 | The refused line shown without an ask | `settings_reminders_test`, two state tests: `Found 1 widget with key 'remindersRefused'` |

## Must be corrected before the merge
None.

## Should be corrected (later)
1. **Add a widget test for leaving the settings while `openSystemSettings` runs** (fault F6): tap the row with a fake whose future is held, `pageBack`, complete it, then expect `takeException()` to be null. The code is right today, but nothing guards it.
2. **Add a test that ties the small icon together** (fault F7). Read `android/app/src/main/res/raw/keep.xml` and check that `tools:keep` names `PluginNotifications.icon`. Check that `android/app/src/main/res/drawable/ic_notification.xml` exists, and that it has no `fillColor` and one stroke colour. Today, renaming or dropping the drawable passes the whole check and breaks only the release package.
3. **Align `settingsRemindersText` in the five languages with the notice.**
   - Write "can notify … if the phone allows its notifications" in place of "sends a notification".
   - Write "without them, the warnings stay on the home screen and in the checklist", which is REQUIREMENTS.md L179.
   - Today the two texts of the same application say different things, and "sends" sounds like a promise for a cell whose limit schedules nothing.
4. **Do not show the refused line after a failed call.** `ReminderPermissionAsks.ask` sets `askedNotPermitted` also when `askPermission` failed (the wiring logged `permissionFailed`, and no pass ran). The settings then say "Android did not allow the notifications" when the request itself failed. Set it only when a pass after the call reported "not permitted" (for instance, compare `reminders.status` before and after, or have the wiring say that the request failed), or show the failed-call case with a neutral line.
5. **Prove the other way of (e) on the run screen itself:** open a run on a timed step in a started application, and check that the `timerReach` box no longer shows `timerReachNotificationsRefused`, rather than proving it through `reach` alone.
6. **Small:** the (f) test asserts `waiting >= 1` and prints the 4. That is fine, but a note in `cell-reminders.md` of what waits on a new Sidewinder unit would help the device-tester.

## For the device-tester (not run: they need a device)
1. Install with notifications off. Open a unit with galvanic cells: the notice is above "Cells", at 100% and 200%. No Android dialog appears before a touch.
2. Touch "Not now": the notice goes, also on another unit and after leaving and coming back. The settings show "Notifications are not allowed." and the button.
3. Restart the application: the notice is back. Touch "Allow notifications": Android's dialog appears, and the button reads "Asking the phone…" while the dialog is up. Deny: the notice goes, and the settings show the refused line.
4. Touch "Allow notifications" in the settings again. Note whether Android shows its dialog again or nothing.
5. Touch "Notification settings of Android": the page of this application opens. **Confirm the word "Apps" of the path**, and the words in fr, de, es and pl on phones in those languages (Applications, Apps, Aplicaciones, Aplikacje).
6. Allow there and come back: the settings read "allowed", the button and the refused line go, there is no notice on the unit, and `dumpsys alarm` shows the reminders.
7. On a new installation, allow from a timed step without leaving the application. Then the unit shows no notice and the settings read "allowed". The other way: allow from the notice, then a timed step says the phone will alert.
8. Whether Android's permission dialog causes a pause and resume (the lifecycle): watch the log or the behaviour. The code does not depend on it.
9. **The small icon** of a timer notification and, if one can be made due, of a cell reminder: the status bar and the shade show a box with a tick, not a plain disc. Also check the themed or monochrome rendering.

## What I did not review
- I opened no run screen on a timed step through a started application (5 and 2).
- I did not check the wording of the de, es and pl texts beyond their meaning and marks; they are marked for independent review.
- Device behaviour of every kind (above).

## Questions for Arnaud
None.
