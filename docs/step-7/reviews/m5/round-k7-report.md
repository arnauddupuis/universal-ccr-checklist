The seventh round of the trip build is done: all seven letters of D78, (a) to (g), are built and committed, and `tools/check.sh` exits 0 on the last commit with a clean tree.

Before you read the rest, three things:
- **(e) needed a correction.** Without it, a permission given in one place stayed stale in the other until the next return to the foreground.
- **(f): reminders do wait on a new Sidewinder unit, so the notice will appear on Arnaud's phone.** With three galvanic cells and notifications off, 4 reminders wait, the notice shows, and after "Allow" 4 are scheduled.
- **No questions for Arnaud.** One word of the Android path in a text is not confirmed on a picture: the device-tester must check it (see below).

## The seams changed
1. **Letter (d), the one change D78 allows.**
   - `CellReminders.openSystemSettings()` now returns `Future<bool>` (`lib/ui/common/cell_reminders.dart` L123): true when the phone was asked without a failure.
   - `NoCellReminders` returns false (L154).
   - `StartedCellReminders.openSystemSettings` (`lib/startup/cell_reminders_wiring.dart` L191) returns true, or false after it logs `settingsFailed`.
   - The fake `FakeCellReminders` (`test/support/app_fixtures.dart`) gets `settingsOpen` (default true).
   - No other member of the interface, of `lib/startup` or of `lib/reminders` changed in signature or meaning.
2. **Letter (e), the correction (two additions, no existing signature changed).**
   - **Why it was stale.** The status of the reminders changes only at a pass (`_pass`, cell_reminders_wiring.dart). A pass comes from `run`, `askPermission`, a change of the data, or the runner on `AppLifecycleState.resumed` (`cell_reminders_runner.dart` L139). The timer alerts read the phone only through `refresh`, at a schedule, at `askNotifications` (`timer_alerts_wiring.dart` L395, then `_read` L268), and on resume (`followTheForeground` L228). So "Allow" from a timed step left the reminders' status stale until the next resume, and "Allow" from a unit left `TimerAlerts.reach` saying "refused" until the next resume or schedule. Whether Android's permission dialog itself fires that resume is not in any file.
   - **What I added.** A public method `StartedCellReminders.readThePermissionAgain()` (L170): a pass in the last language, and nothing before the first `run`.
   - In `lib/startup/start_up.dart`, a function `followOnePermission(reminders, timerAlerts)` (L264), called once in `startApplication` (L192). When `reach` and `status` disagree on "permitted", the reminders run a pass. When `status` and `reach` disagree, the alerts `refresh()`. A value that is not known moves nothing, and two reads that agree end it.
   - `start_up.dart` was not in my file list. The brief asked for the smallest place, and this is where both objects are built.
3. **Test infrastructure, not a seam.** `test/ui/screen_cases/screen_case.dart` gains an optional `reminders` field, and `all_cases.dart` passes it to `startApp`. Neither file was in my list, but the screen cases could not give a status without them. No check is loosened.

## tools/check.sh
- **Before any change, at 03861e5:** exit 0 (last lines: integration tests "All tests passed!", `PASS`).
- **On 8f15eed:** exit 0. "unit and widget tests ... 04:42 +6502 ~1: All tests passed!", coverage, then "integration tests on the Linux target ... 02:03 +10: All tests passed!", `PASS`.
- A run on 5a4934e failed only at `format`, on 4 files of mine; 8f15eed is `dart format` on them.
- `git status --short` on 8f15eed: empty.

## Worktree, branch, commits
`/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_8e06e334-74b-1`, branch `worktree-wf_8e06e334-74b-1`, started from 03861e5. Commits:
- ba82780: letter (d)
- 0ea3786: letters (a) to (c) and the texts
- 1c33754: letter (e) and the tests through a started application, (a), (e), (f)
- 035d24b: widget tests
- 81606c7: screen cases
- 87e8928: letter (g)
- 94f02da: cell-reminders.md
- 18160d0: icon framing and German wording
- 5a4934e: pictures
- 8f15eed: format

## The letters
**(a) The notice on the screen of a unit** (0ea3786; `ReminderPermissionNotice` in `unit_screen.dart`, placed above the heading of the cells, only when the unit is not archived)
- It shows only while `wantsPermission` and not `noticeHidden`, in the info style (NoticeBox), with one sentence and two buttons.
- "Allow notifications" calls `ReminderPermissionAsks.ask` once. Both buttons are disabled and the first reads "Asking the phone…" until the call ends.
- "Not now" calls `sayNotNow` and asks the phone nothing.
- Tests: `test/ui/units/reminder_permission_notice_test.dart`, 12 tests.
  - Each of the 4 statuses (CHK-19, quoting line 179).
  - Above the heading of the cells; goes by itself once permitted; not on an archived unit; back after a new start.
  - "Not now": no ask, hidden on this unit, on another unit, and after leaving and reopening.
  - Two touches ask once, buttons disabled meanwhile; after an ask that left it not permitted, hidden everywhere and the settings show the line of (c).
  - Screen reader, by `find.bySemanticsLabel` under `ensureSemantics` and the tree order: sentence, "Allow", "Not now", then the cells heading.
- Faults:
  - "Notice shown while unknown": `Expected: no matching candidates / Actual: Found 1 widget with key 'reminderPermissionNotice'`.
  - "Archived": the same.
  - "Not now calls askPermission": `Expected: empty / Actual: ['askPermission']`.
  - "Not now forgotten" (the object kept per screen): `Found 1 widget ...` in two tests.

**(b) The object of the frame** (0ea3786; `lib/ui/common/reminder_permission_asks.dart`, a ChangeNotifier provided by `lib/app.dart` beside `CellReminders`, memory only)
- It holds `notNow`, `askedNotPermitted` (status not permitted after the call) and `asking`. `noticeHidden` is `notNow || askedNotPermitted`.
- Tests: `test/ui/common/reminder_permission_asks_test.dart`, 4 tests.
- Faults:
  - "Two touches ask twice": `Expected: ['askPermission'] / Actual: ['askPermission', 'askPermission']`, and `Expected: null / Actual: Closure`.
  - "Still shown after an ask left not permitted": `Expected: true / Actual: false` and `Found 1 widget`.

**(c) The section of the settings** (0ea3786; `_RemindersSection`)
- Each line is a node of its own, in this order: heading, paragraph, state line (allowed / not allowed / nothing while unknown), the button while not permitted (whatever "Not now" was), the refused line after an ask that left it not permitted, the row "Notification settings of Android", and the failed line.
- I re-read `settingsRemindersText` and changed no word. It says notifications "are turned on or off in the settings of Android; without them, the warnings stay on the home screen". Every word is true. It does not mention the checklist (line 179 does); that is incomplete, not wrong.
- Tests: `test/ui/settings/settings_reminders_test.dart`, 10 tests.
  - The 4 statuses; the line follows the status.
  - Two touches ask once, the button disabled with "Asking the phone…".
  - The refused line under the button, gone once permitted.
  - The row opens the settings; the failed line appears when the call returns false and goes on a later success.
  - Screen-reader order after the heading.
- Faults:
  - "Button hidden after Not now": `Found 0 widgets with key 'remindersAllow'`.
  - "'Allowed' while not permitted": `Expected: 'Notifications are not allowed.' / Actual: 'Notifications are allowed.'`.

**(d)** See "The seams changed". The tests are in `test/startup/cell_reminders_wiring_test.dart`: true and `settingsOpened == 1`; false plus one error entry `settingsFailed` (through a `_SettingsFail` phone).
- Faults:
  - "Returns true after a failure": `Expected: false / Actual: true`.
  - "'Could not be opened' never shown": `Found 0 widgets with key 'remindersSettingsFailed'`.

**(e)** The fix is described in "The seams changed". Tests in `test/startup/reminder_permission_test.dart` (a started application on `FakeNotifications(grantsWhenAsked: true, exactPermitted: true)`):
- Allowed through `TimerAlerts.askNotifications`, with no lifecycle event: the status becomes permitted, reminders are scheduled, and the unit screen shows no notice.
- Allowed through the unit notice: `TimerAlerts.reach` becomes `alertsWhenLocked`.
- I prove "the timed step no longer says refused" by `reach`, which `_ReachLine` draws. I did not open a run screen on a timed step.
- Fault "link removed": `Expected: ReminderPermission.permitted / Actual: notPermitted` and `Expected: TimerAlertReach.alertsWhenLocked / Actual: notificationsRefused`.

**(f) On the shipped content** (the same test file; the first test names CHK-19)
- Setup: a new installation (empty settings, "Accept"), the shipped `sidewinder` model, three galvanic cells installed today (INVENTED dates), the first made this month (INVENTED).
- Before the permission: `ReminderStatus(notPermitted, waiting 4)`. The pass reported permitted false, waiting 4, scheduled 0, shown at once 0. `timesAsked` stays 0 on the home screen and on the unit screen, and the notice shows.
- After "Allow": `timesAsked` 1, and 4 scheduled, 0 shown. The rows (cell, level) are `[1 cell-types.LV1, 1 cell-types.LV2, 2 cell-types.LV1, 3 cell-types.LV1]`, that is three "age limit from its installation" and one "age limit from its manufacture".
- The dates printed in that run (2027-12-09, 2028-06-28) depend on the day the test runs.

**(g) The small icon** (87e8928, 18160d0)
- `android/app/src/main/res/drawable/ic_notification.xml`: 24 dp, the two paths of `ic_launcher_monochrome.xml` unchanged, white strokes on a transparent ground. A group translated by -27 centres them in a 54×54 viewport, which leaves 2 dp around the box.
- `PluginNotifications.icon = '@drawable/ic_notification'`, with its comment.
- `keep.xml` keeps only `@drawable/ic_notification`. The `@mipmap/ic_launcher` keep is dropped because the manifest names it (`android:icon`, line 20), which keeps it. The release package confirms it is still there.
- How I looked at the vector: I rendered the same paths as an SVG with `magick` onto a dark background and read the PNG. It shows a rounded box with a tick, one colour, nothing filled.
- Release build after 5a4934e (same code as 8f15eed but formatting): `flutter build apk --release`, exit 0, 69,502,979 bytes. `aapt2 dump resources` shows `resource 0x7f070067 drawable/ic_notification () (file) res/vO.xml type=XML` and `mipmap/ic_launcher` with mdpi to xxxhdpi PNGs plus `(anydpi) res/BW.xml`. `aapt2 dump xmltree` on res/vO.xml shows 24dp, viewport 54, translate -27.
- Manifest, pubspec.yaml and pubspec.lock are unchanged (`git diff --stat 03861e5 HEAD` on them is empty).
- Fault "launcher icon again": `Expected: {'defaultIcon': '@drawable/ic_notification'} / Actual: {'defaultIcon': '@mipmap/ic_launcher'}`.

All 12 faults (the 10 of the brief plus (d) and (e)) were planted in a scratch copy, each made at least one test fail, and the copy is deleted.

## Screen cases
- "a unit with the notice of the permission of the notifications" (units_cases).
- "settings, notifications not allowed, after an ask that changed nothing, and the settings of Android that could not be opened" (settings_cases).
- They run in the five languages at 200% (screens_test) and in screens_room_test: 38 runs pass.

## The pictures, and what I saw
A test in my scratch folder, copied into the worktree only to run and then removed, pumped 412×915 with the SDK's Roboto, at 100% and 200%, in all five languages. Committed in `docs/step-7/trip-device-run/`:
- `k7-unit-notice-en-100.png`: the info box between "Past checklists" and "Cells". The sentence is on 4 lines, and the two buttons are on one row, whole and apart.
- `k7-unit-notice-de-200.png`: German at 200%. Nothing is cut; "Benachrichtigungen erlauben" wraps on two lines in whole words and "Nicht jetzt" sits on its own row.
- `k7-settings-not-allowed-en-100.png`: heading, paragraph, "Notifications are not allowed.", the button, and the row with its icon.
- `k7-settings-after-ask-en-100.png`: the same, plus the refused line under the button and the grey "could not be opened" box under the row.

The first German 200% picture showed "Benachrichtigungseinstellungen" broken mid-word. I reworded the German row and refused line to "Einstellungen der Benachrichtigungen von Android" (18160d0), and the new picture breaks only between words.

## Existing tests corrected
- `test/ui/settings/settings_screen_test.dart`, `_readFromTheTheme`: one entry added, `_en.settingsRemindersOpenSettings`. The row is now always read after the paragraph. Four reading-order tests failed on the missing line until then.
- `test/ui/common/cell_reminders_runner_test.dart`: `await reminders.openSystemSettings();` became `expect(await reminders.openSystemSettings(), isFalse);`, which is (d).
- `test/startup/cell_reminders_wiring_test.dart`: the openSystemSettings test now also expects true, and its name follows.
- `test/platform/notifications/notifications_test.dart`: the pinned value and the test name ("small icon of the notifications"). `dart format` then reflowed that one test.

## New texts (drafts in the five files; de, es and pl carry the note "to be reviewed by independent agents")
Each description quotes its source.
- **`reminderPermissionText`**: "The application can notify you when a cell nears one of its age limits, if the phone allows its notifications; without them, the warnings stay on the home screen and in the checklist."
  - Source: line 179, "The warning is shown on the home screen, during the checklist and as a notification."; D40 (l). It names no duration and no limit.
  - fr: "L'application peut vous avertir par une notification quand une cellule approche d'une de ses limites d'âge, si le téléphone autorise ses notifications ; sans elles, les avertissements restent sur l'écran d'accueil et dans la check-list."
  - de: "Die Anwendung kann Sie mit einer Benachrichtigung warnen, wenn sich eine Zelle einer ihrer Altersgrenzen nähert, sofern das Telefon ihre Benachrichtigungen erlaubt; ohne sie bleiben die Warnungen auf dem Startbildschirm und in der Checkliste."
  - es: "La aplicación puede avisarle con una notificación cuando una célula se acerca a uno de sus límites de edad, si el teléfono permite sus notificaciones; sin ellas, los avisos siguen en la pantalla de inicio y en la lista de comprobación."
  - pl: "Aplikacja może powiadomić Cię, gdy ogniwo zbliża się do jednego ze swoich limitów wieku, jeśli telefon zezwala na jej powiadomienia; bez nich ostrzeżenia pozostają na ekranie głównym i na liście kontrolnej."
- **`reminderPermissionAllow`** "Allow notifications" (D59 (f)): Autoriser les notifications / Benachrichtigungen erlauben / Permitir notificaciones / Zezwól na powiadomienia.
- **`reminderPermissionNotNow`** "Not now" (D59 (f)): Pas maintenant / Nicht jetzt / Ahora no / Nie teraz.
- **`reminderPermissionAsking`** and **`settingsRemindersAsking`** "Asking the phone…" (D62 (d)): Demande au téléphone… / Telefon wird gefragt… / Preguntando al teléfono… / Trwa pytanie telefonu….
- **`settingsRemindersAllowed`** "Notifications are allowed." and **`settingsRemindersNotAllowed`** "Notifications are not allowed." (D59 (f), D78 (c)), in four languages:
  - fr: Les notifications sont autorisées. / … ne sont pas autorisées.
  - de: Benachrichtigungen sind erlaubt. / … sind nicht erlaubt.
  - es: Las notificaciones están permitidas. / … no están permitidas.
  - pl: Powiadomienia są dozwolone. / … nie są dozwolone.
- **`settingsRemindersAllow`** "Allow notifications": the same words as above.
- **`settingsRemindersRefused`** "Android did not allow the notifications; they are turned on in the notification settings of Android." (D62 (d)).
  - de: "Android hat die Benachrichtigungen nicht erlaubt; sie werden in den Einstellungen der Benachrichtigungen von Android eingeschaltet."
  - fr, es, pl follow the same sentence.
- **`settingsRemindersOpenSettings`** "Notification settings of Android" (R6.14): Réglages des notifications d'Android / Einstellungen der Benachrichtigungen von Android / Ajustes de notificaciones de Android / Ustawienia powiadomień Androida.
- **`settingsRemindersSettingsFailed`** "The settings of Android could not be opened; they are found in the settings of the phone, under Apps, then CCR Checklist, then Notifications." (D62 (d), D78 (d)).
  - "CCR Checklist" and "Notifications" are seen on `pictures-d16346a/03-app-info.png` (and "CCR Checklist" on `01-app-list.png`).
  - **"Apps" is not on any picture: the device-tester must confirm it.** Android's own words in the other languages (Applications, Apps, Aplicaciones, Aplikacje) also need checking on a phone in that language.

## FOR THE DEVICE TESTER
1. Install the package with notifications off.
   - Home, then a unit with galvanic cells: photograph the notice above "Cells", at 100% and 200%.
   - Before any touch, `adb shell dumpsys notification` should show no permission dialog was shown.
2. "Not now": the notice goes. Open another unit: no notice. Leave and come back: still none.
   - Open Settings, "Cell age reminders": photograph "Notifications are not allowed.", the button and the row.
3. Kill and restart the app, open the unit: the notice is back.
   - Tap "Allow notifications": Android's dialog. Deny: the notice goes. In Settings, photograph the refused line.
4. Tap "Allow notifications" in Settings again. Photograph whether Android shows its dialog again or nothing; the state should not change.
5. Tap "Notification settings of Android": Android's page of this app opens. Photograph it, then note the path by hand: confirm the word "Apps".
6. Allow there, come back: the state says "allowed", the button and the refused line go, and the unit shows no notice. `dumpsys alarm` should show the reminders.
7. Fresh install again. Allow from a timed step of a checklist, without leaving the app, then open the unit: no notice, and the state in Settings is "allowed" (the link of (e)).
8. Also with a fresh install: allow from the unit notice, then open a run's timed step. It should say "The phone will alert…", not "notifications are not allowed".
9. A notification of a timer, and a cell reminder if one can be made due: photograph the status bar and the shade. The small icon should be a box with a tick, not a plain disc.

## Decisions taken
- The notice uses the info style. The buttons are TextButtons in a Wrap (8 dp apart), "Allow" before "Not now", both disabled while the ask runs.
- `askedNotPermitted` is set whenever the status after the call is not "permitted" (also "unknown"). The settings show the refused line only when the status is "not permitted".
- The settings button is an OutlinedButton, like "Add a unit". The row has the open_in_new icon. The failed line is a neutral NoticeBox (D44 (ad)).
- The settings paragraph is unchanged (see (c)).
- The icon is framed with 2 dp around its box.
- The German row and refused line avoid the long compound word.
- `keep.xml` no longer keeps the launcher mipmap.

## What I did not do
- No run screen was opened on a timed step for (e); `reach` is the proof.
- No device, and nothing installed.
- The timeout of a write (D58 (d)) and the points of D77 (d) were left out, as the brief says.
- The worktree's `build/` (the release package) is left in place; it is ignored by git. The scratch copy is deleted. Kept in `/tmp/claude-1000/s/999080772659/scratchpad/trip-k7`: the picture test, the pictures, `faults.py` and `faults.log`, the build logs and the tails of the check.

## Changes needed in shared files
None beyond those above: `start_up.dart` (letter (e)), and `screen_case.dart` / `all_cases.dart` (the `reminders` field).

## Questions for Arnaud
None.
