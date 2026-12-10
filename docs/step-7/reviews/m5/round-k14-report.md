# Round K14: report of the implementer

## First: sentences of the brief that the code or the sources prove false

1. **"schedule and scheduleExact schedule the summary of the group for the same moment as the child."** This cannot hold for every child of a group.
   - A summary has one key, and the plugin keeps one schedule per key. `notifications.dart`, `NotificationKey`: "A second notification scheduled under a key that is pending replaces the first". `cancelNotification` / `removeNotificationFromCache` work by id: `FlutterLocalNotificationsPlugin.java` 23.0.4, lines 2013-2025.
   - So children of one group that are pending at different moments (the cell reminders, which are months apart; or two timers running at once) cannot each have a pending summary.
   - **Built instead:** the summary is pending at the **earliest** moment among the group's pending children, in exact mode when a child at that moment is exact.
   - For a single timer this is exactly "the same moment as the child".
   - Once the summary is shown, it stays while any child is in the shade. When the earliest child is cancelled, the summary moves to the next child's moment.
2. **"cancel of a child also removes the summary of its group, pending and shown, WHEN NO OTHER CHILD of that group is pending or shown."** Built finer than that:
   - The shown summary leaves the shade when **no child is in the shade**.
   - The pending summary follows the pending children (moved, or removed when none is left).
   - Why: the cell reminders are almost always pending months ahead. The literal rule would leave a summary alone in the shade for months, and the source moves a summary without children into Android's automatic group (k14-research.md, section 1, "Scenario 2").
   - On Android, a cancel by key removes both the pending and the shown summary, because they share one key (lines 2013-2025). So when only one of them has to go, the adapter cancels both and posts or schedules again the one that stays.
3. **Not a false sentence, but something the brief did not foresee:** the plugin returns only `id`, `title`, `body` and `payload` for a pending notification.
   - Sources: `PendingNotificationRequest`, flutter_local_notifications_platform_interface 13.0.0, `types.dart` lines 17-37; Java `pendingNotificationRequests`, lines 1775-1789.
   - So the layer could not know the group or the moment of a pending child.
   - The payload now carries them, behind a mark: the opens, the channel, whether it is a summary, and the moment (`NotificationPayload`).
   - `pending().opens` and touches give back the opens unchanged. A payload written before this round is read as plain opens.

The brief's other statements check out in the code:
- There are only two channels: the only `NotificationChannel(` calls in lib outside the platform layer are in `timer_alerts_wiring.dart:197` and `cell_reminder_facts.dart:195`.
- `_details` was a private static.
- `applyGrouping` is at lines 1015-1030.

## tools/check.sh
- **Before any change**, at a315f81: `PASS`, `EXIT 0`.
- **On the last commit 81b12d7**, clean tree: `06:27 +7835 ~1: All tests passed!` … `02:03 +10: All tests passed!` (Linux integration), `PASS`, `EXIT 0`.

## Worktree, branch, commits
- Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_f362a5c8-b3a-1
- Branch: worktree-wf_f362a5c8-b3a-1. Started at a315f81.
- Commits:
  - c0a84aa: the details door and a pin test of today's fields.
  - 7a78cfc: (a), (b), (c).
  - 81b12d7: (d).
- `git status --short`: empty.
- `GIT_OPTIONAL_LOCKS=0 git diff --stat a315f81 HEAD`:
```
 docs/step-7/cell-reminders.md                      |  11 +
 docs/step-7/gates.md                               |   2 +-
 integration_test/timer_background_test.dart        |  49 ++
 lib/platform/notifications/fake_notifications.dart | 282 +++++++++-
 .../notifications/notification_groups.dart         | 376 +++++++++++++
 lib/platform/notifications/notifications.dart      |  18 +-
 .../notifications/plugin_notifications.dart        | 455 +++++++++++++---
 .../notifications/notification_groups_test.dart    | 535 +++++++++++++++++++
 .../platform/notifications/notifications_test.dart | 589 ++++++++++++++++++++-
 9 files changed, 2214 insertions(+), 103 deletions(-)
```
- The scratch folder `trip-k14` is deleted. No copy of the project was made.

## (a) and (b): done (7a78cfc)

The core is the new pure-Dart file `lib/platform/notifications/notification_groups.dart`:
- `NotificationGroup`: the group of a channel and the key of its summary.
- `planSummary`: what each group's summary needs.
- `NotificationPayload`: what the payload carries.

Both the plugin adapter and the fake use these.

**The two group keys** are `ccr-group:timer-end` and `ccr-group:cell-age`. `NotificationGroup.fromKey` returns null for Android's `…|g:Aggregate_…` group.

**The two summary keys** are 2147483647 for the timers and 2147483646 for the cell reminders (`NotificationGroup.shippedSummaryKeys`).
- Keys from 2,100,000,000 (`summariesMinimum`) up to the maximum are reserved for summaries.
- Timer keys are 2,000,100,001 to 2,000,199,999 (keyBase + slot), and rows are at most 1,999,999,999. So a summary key can never meet either.
- Tests use `othersMinimum`, +1 and +4242 as "other" keys, so the bottom of that range was avoided.
- The dump shows Android's automatic summary at id 0 (`7-notif.log:1`, `id=0 tag=…Aggregate_AlertingSection`), which `active()` already leaves out.
- A test channel that is not in the table gets a key in [2,100,000,000, maximum−2] from an FNV-1a hash of its id.
- `show`, `schedule` and `scheduleExact` refuse a caller's key in the summary range with an `ArgumentError`. No caller uses one.

**The details** (`PluginNotifications.detailsOf` and `summaryDetailsOf`):
- **Child:** every field as before the round (pinned), plus `groupKey` = the group of its channel, `setAsGroupSummary` false, `groupAlertBehavior` all.
  - Timer channel: channel `timer-end`, importance high, priority high, playSound, enableVibration, category alarm, audioAttributesUsage alarm, autoCancel true.
  - Reminder channel: `cell-age`, default importance, defaults otherwise.
- **Summary:** exactly the same fields as the child, so the channel is created the same way whichever of the two is posted first. The only differences are `setAsGroupSummary` true and `groupAlertBehavior` children. Its title is the channel name, its body is null, autoCancel is true. No new text was added.

**What each call does:**
- **show:** asks the permission first (unchanged), then cancels the key (unchanged), then posts the summary if it is not already in the shade, then the child.
- **schedule / scheduleExact:** schedules the summary first (inexact or exact, like the child, at the earliest pending child's moment), then the child.
  - The returned outcome is the child's.
  - If the child fails (refused, moment passed, error), the summaries are brought back in line and the outcome or error goes on as before.
  - When exact alarms are refused, nothing is scheduled, as before.
- **cancel:** cancels the key, then brings the summaries in line (see point 2 above).
- **cancelAll:** `cancelAll` of the plugin, which removes the summaries too.
- **pending / active:** never list a summary key. Both read the payload to give back the opens.
- **start:** after initialising, brings every group in line. A summary left without children (child swiped away, or rang and dismissed) is removed.
- **touches:** a touch on a summary is forwarded to no one.
- **Every operation:**
  - Operations that touch groups run one at a time.
  - Each call accounts for its own change itself instead of relying on Android's lists.
  - An error of the plugin on a summary is let go, because the child is what alerts. A test covers this.

**Two notifications for the same instant** are two separate alarms. In which order Android delivers them is not in the sources. Reading k14-research.md:
- **Child first:** the child has its own group key, so it takes the asynchronous path (GH:251-260): it is not grouped at post and not flagged silent, and it sounds with behaviour "all". The summary arrives and is muted by "children" before the rate-limit check (NAH:669-672 before 683-687).
- **Summary first:** it is muted, does not use up the one-alert-per-second window, and the child then alerts.
- **Either way:** Android's 3-second pass (GH:827-860) finds a child with its summary and forces nothing.
- **More than 3 s apart** (possible for the inexact reminder alarms): a lone child is moved into the automatic group and flagged silent after its alert has been made (section 3); a lone summary is moved too (section 1, scenario 2).
- **With at most two groups** we are below the 6 sparse groups that trigger the other case (NMS:641).

## (c): done (c0a84aa, 7a78cfc)

The door: public statics `PluginNotifications.detailsOf` and `summaryDetailsOf`.

Tests:
- `test/platform/notifications/notification_groups_test.dart`:
  - Every field of a child of each shipped channel, pinned before the change, still matches after it except for the group key.
  - The summary details.
  - The keys, checked against every timer slot and the row range.
  - `planSummary`, the payload round trip and old payloads, and the fake's doors.
- `test/platform/notifications/notifications_test.dart`: a new contract group run on both the fake and the simulated plugin:
  - show posts the summary, then the child; schedule and scheduleExact give both the same moment.
  - Cancel of the last child removes the summary; cancel of one child of two keeps it.
  - The earliest-moment rule; two channels, two groups.
  - cancelAll; pending and active never list a summary, also after the alarms rang.
  - start removes an orphan summary; a summary key is refused to a caller.
- Plugin-only tests: what the plugin is asked for, scheduling modes, old payloads, a touch on a summary, summary errors let go.

The fake records every posting in `postings` (key, group, summary or not, moment), shows summaries through `summariesShown` and `summariesPending`, and adds `swipe()` and `restarted()`.

The existing reminder, timer-alert and startup tests and the Linux integration tests pass **unchanged**.

**Existing lines changed in notifications_test.dart, with the reason:**
1. `Phone.shownKeys` doc: now means children only; summaries are read through the new `shownSummaryKeys`.
2. `_AndroidSide.shownKeys` leaves out summary keys, for the same reason.
3. The `getActiveNotifications` fixture now returns `groupKey`, as the Java side does at line 1811.
4. and 5. `expect(args['payload'], 'unit/21')` and `'unit/51'` now decode the payload first, because the payload carries the group, channel and moment after a mark.

In my own pin test, the single intended line `groupKey` changed from null to `ccr-group:<id>`. Everything else was added, never loosened.

**Faults, each run against the tests and then edited back:**
- **Child posted with no group key:** `Expected: 'ccr-group:timer-end' Actual: <null>`. The contract tests "show() posts the summary…" and "schedule() schedules…" fail too.
- **Child with behaviour "summary":** `Expected: GroupAlertBehavior:<GroupAlertBehavior.all> Actual: GroupAlertBehavior:<GroupAlertBehavior.summary>`; and on the plugin side `Expected: <0> Actual: <1>`.
- **Summary with behaviour "all":** `Expected: GroupAlertBehavior:<GroupAlertBehavior.children> Actual: GroupAlertBehavior:<GroupAlertBehavior.all>`; and `Expected: <2> Actual: <0>`.
- **Summary listed by pending()**, on the plugin and on the fake: `Expected: [2, 5, 9] Actual: [2, 5, 9, 2106495320]`, and `Expected: [PendingNotification:PendingNotification(7, Title, unit/7)]` failing.
- **Summary left after the cancel of its last child**, on the fake: `Expected: empty Actual: {2106495320: DateTime:2027-01-09 17:00:00.000Z}`; on the plugin: `Actual: {2106495320: TZDateTime:2027-01-09 08:00:00.000Z}`.

## (d): done (81b12d7)
- **The header of `integration_test/timer_background_test.dart`** has the procedure "the end of a timer with another notification of the application in the shade":
  - State A: an earlier timer notification left in the shade.
  - State B: three cell reminders, once posted by this package and once left by the package before, installed over it.
  - The action, then the signs: SILENT absent, `groupKey …|g:ccr-group:timer-end` and not Aggregate, the summary 2147483647, `mSound…` and `mVibrateNotificationKey` naming the timer, an ALARM entry in vibrator_manager. The same five seconds later, after the swipe, and after a new start.
- **docs/step-7/gates.md, row M6:** one sentence added.
- **docs/step-7/cell-reminders.md:** a new section 8 describing the groups. Nothing in sections 1-7 had become false.

## NOT SOURCED (the device must check)
- The order and spacing in which Android delivers the summary's alarm and the child's alarm for the same instant (exact and inexact).
- What Android does with a summary when its last child leaves the shade by a touch or a swipe. The next start of the application removes it.
- Whether `getActiveNotifications` reflects a post or a cancel at once. Each call accounts for its own change.
- What a touch on a summary does in the System UI.
- Whether the dump shows the summary's flags as `GROUP_SUMMARY`.
- Which build his Pixel runs (already open in k14-research.md).
- What happens to reminders still stored from the previous package. They are posted with their old details and no group of ours, so they can be grouped and silenced as before. By the source this does not affect the timer, which has its own group (GH:251-260); the device should confirm it with state B.

## FOR THE DEVICE TESTER
Follow the header of `integration_test/timer_background_test.dart` (above) for states A and B, including the install over the previous package. For each state, copy `posttimeElapsedMs` of the summary and of the child, and run `getprop ro.build.fingerprint`.

## Decisions taken
- The summary is pending at the earliest moment among the pending children, and the shown summary follows the shown children (points 1 and 2 above).
- The group, channel and moment are carried in the payload; old payloads are read as plain opens.
- The summary keys are 2147483647 and 2147483646, with keys from 2,100,000,000 reserved; test channels get a hashed key.
- Summary errors are let go; summary touches are forwarded to no one.
- The summary uses the child's details, apart from the group fields.
- A caller's key in the summary range is refused.
- `FakeNotifications.restarted()` and `swipe()` were added for the tests.

## What I did not do
- Started no device and no Android build.
- Nothing outside `lib/platform/notifications`; no text, manifest, permission or channel setting.
- Did not run `tools/gate.py`.

## Questions for Arnaud
None.
