# K14 research report: why the timer-end notification was silenced on Android 16

**Where the sources are.** The AOSP files were fetched from `https://android.googlesource.com/platform/frameworks/base/+/refs/heads/<branch>/<path>?format=TEXT` for the branches `android16-release`, `android16-qpr1-release`, `android16-qpr2-release` and `main`. Copies are in `/tmp/claude-1000/s/999080772659/scratchpad/k14-research/` (`<File>-<branch>.java`), and line numbers below refer to those copies.
- "GH" is `services/core/java/com/android/server/notification/GroupHelper.java`.
- "NMS" is `.../NotificationManagerService.java`.
- "NAH" is `.../NotificationAttentionHelper.java`.
- Line numbers are for `android16-release` unless another branch is named.
- The evidence files are in `docs/step-7/trip-device-run/k14-evidence-package-12/`.

## What the sources say, in ten lines
1. Android 16 groups an app's notifications that have no group of their own into `<user>|<pkg>|g:Aggregate_<Section>` (GH:87, GH:1935-1949). The section depends only on importance: "AlertingSection" means importance ≥ DEFAULT (GH:196-200). The alarm category, a full-screen intent and the channel give no exemption.
2. A notification is put into that group the moment it is posted if either of these holds: the app already has ≥ `config_autoGroupAtCount` such notifications in that section, or that section's automatic summary already exists (GH:628). The AOSP default for that count is **2** (`core/res/res/values/config.xml:5220`).
3. With `check_autogroup_before_post`, this happens **before** the sound and vibration are decided (NMS:9832-9885).
4. In `android16-release`, `addAutogroupKeyLocked` ORs `FLAG_SILENT` into **every** notification it groups automatically (NMS:7466).
5. `shouldMuteNotificationLocked` returns `MUTE_REASON_FLAG_SILENT` for any notification with that flag (NAH:675-680), so no sound and no vibration.
6. Our failing run matches exactly. The cell-age summary was created about 78 s earlier, so the timer was grouped while it was being posted, silenced, and never set the sound or vibrate key.
7. In `android16-qpr1-release` and `android16-qpr2-release` that line changed: `FLAG_SILENT` is added only when the notification is app-grouped (`isAppGroup()`) (qpr1 NMS:7640-7644; qpr2 NMS:7816-7821). Which build the cloud image runs is not known.
8. A notification that has its **own group key** never goes through the synchronous path. It is only looked at 3 s later (GH:256-259, NMS:541), and then only if it is a child without a summary, a summary without children, or one of ≥ 6 sparse groups (GH:827-860, NMS:641).
9. A second mechanism can also mute: the notification cooldown ("polite notifications"). Its default timers are 60 s and 10 s, and its alarm-category exemption applies only under `polite_notifications_attn_update`. It is not what silenced our run, because it gives `MUTE_REASON_COOLDOWN`, not the flag.
10. The plugin already exposes `groupKey`, `setAsGroupSummary` and `groupAlertBehavior`. It sets group alert behaviour only when a group key is given (FlutterLocalNotificationsPlugin.java:1015-1030).

## 1. What creates "Aggregate_AlertingSection", and when a notification is moved into it
- **The name.** GH:87 `protected static final String AGGREGATE_GROUP_KEY = "Aggregate_";` and GH:1937 `this(userId, pkg, AGGREGATE_GROUP_KEY + (sectioner != null ? sectioner.mName : ""));`. GH:1948 gives `userId + "|" + pkg + "|" + "g:" + groupName`, which matches the dump: `groupKey=0|io.github...|g:Aggregate_AlertingSection` (7-notif.log:10, 50).
- **The sections.** GH:196-200:
  - `new NotificationSectioner("AlertingSection", 0, (record) -> record.getImportance() >= NotificationManager.IMPORTANCE_DEFAULT)`
  - `new NotificationSectioner("SilentSection", 1, (record) -> record.getImportance() < NotificationManager.IMPORTANCE_DEFAULT)`

  People and classification sections come first, behind flags (GH:156-194). Our cell-age channel (importance 3) and timer-end channel (importance 4) therefore share AlertingSection.
- **The only exemptions** (GH:2010-2031, `isNotificationGroupable`):
  - a colorized foreground-service notification with importance above MIN;
  - a notification with `CallStyle` and importance above MIN;
  - a media notification;
  - a conversation, only when `notificationForceGroupConversations` is off.

  `getSection` returns null only for those (GH:1926-1933). Category, full-screen intent and alarm usage are not checked.
- **A notification without an app group.**
  - GH:251-260: `if (!sbn.isAppGroup()) { sbnToBeAutogrouped = maybeGroupWithSections(record, autogroupSummaryExists); } else { maybeUngroupOnAppGrouped(record); }`
  - GH:628: `if (ungrouped.size() >= mAutoGroupAtCount || autogroupSummaryExists) {`, and then GH:650-653: `if (keyToGroup.equals(record.getKey())) { // Autogrouping for the posted notification is to be done synchronously. sbnToBeAutogrouped = true;`
  - The count comes from `R.integer.config_autoGroupAtCount` (NMS:3136-3137). AOSP sets it in config.xml:5219-5220: `<!-- Default number of notifications from the same app before they are automatically grouped by the OS --> <integer ... name="config_autoGroupAtCount">2</integer>`.
  - "Summary exists" is checked per section: `hasAutoGroupSummaryLocked` uses `GroupHelper.getFullAggregateGroupKey(record)` (NMS:7595-7605, GH:1530-1533).
- **Timing matters, but only through state.** Once the section's automatic summary exists, any new ungrouped notification of that section joins it immediately, whatever its age. The `else` branch is the only timed part: `mHandler.postDelayed(... onNotificationPostedWithDelay ..., key, DELAY_FORCE_REGROUP_TIME)` (NMS:9858-9870), with `DELAY_FORCE_REGROUP_TIME = 3000` (NMS:541).
- **A notification with its own app group** (GH:789-862, run 3 s after posting) is forced into the aggregate group only in these cases:
  - **Scenario 1: a child without a summary.** `isGroupChildWithoutSummary` (GH:1606-1624).
  - **Scenario 2: a summary without children.** `isGroupSummaryWithoutChildren` (GH:1593-1604).
  - **Scenario 3: sparse groups.** This needs `notificationForceGroupSingletons` and `sparseGroupSummaries.size() >= mAutogroupSparseGroupsAtCount` (GH:1682), with `AUTOGROUP_SPARSE_GROUPS_AT_COUNT = 6` (NMS:641) and groups of fewer than `MIN_CHILD_COUNT_TO_AVOID_FORCE_GROUPING = 3` children (GH:89-91).

  A group with its own summary and one child is not forced, unless the app has ≥ 6 such groups.
- **The automatic summary.**
  - Its flags are `FLAG_AUTOGROUP_SUMMARY | FLAG_GROUP_SUMMARY | FLAG_LOCAL_ONLY` (GH:80-81).
  - NMS:1079-1080 adds `summary.getNotification().flags |= Notification.FLAG_SILENT;`.
  - The dump shows the summary with `groupAlertBehavior=2` (`GROUP_ALERT_CHILDREN`) (7-notif.log:16).
- **The dump confirms the mechanism.**
  - "Autogrouped notifications" lists ids 1, 4, 5 and 2000100026 (7-notif.log:257-262).
  - The summary was posted at `posttimeElapsedMs=1108816` (7-notif.log:32), about 200 ms after the reminders (1108591 / 1108613 / 1108635) and 78 s before the timer (1186804, 7-notif.log:79).
  - In the control run the lone timer sits in "Ungrouped notifications" under `g:Aggregate_AlertingSection` with its own groupKey (7-control-notif.log:1-10 and the GroupHelper section).

## 2. What adds FLAG_SILENT, and what it does
- **Where it is added in `android16-release`.** NMS:7455-7467:
  ```
  if (r.getSbn().getOverrideGroupKey() == null) {
      if (notificationForceGrouping()) {
          if (r.getSbn().isAppGroup()) { r.setOverrideGroupKey(groupName); }
          r.getNotification().flags |= Notification.FLAG_SILENT;
      }
  ```
  This applies to every notification grouped automatically, with or without an app group.
- **On the posting path**, for the notification being posted: NMS:9846-9855 `boolean willBeAutogrouped = mGroupHelper.onNotificationPosted(r, hasAutoGroupSummaryLocked(r)); if (willBeAutogrouped) { addAutogroupKeyLocked(key, autogroupName, false); }`. The sound and vibration are decided later, at NMS:9885 `buzzBeepBlinkLoggingCode = mAttentionHelper.buzzBeepBlinkLocked(r, ...)`. So the flag is in place before the decision. The other members get it through `mCallback.addAutoGroup` (GH:655, NMS:3141-3147). That explains `originalFlags=AUTO_CANCEL` / `flags=AUTO_CANCEL|SILENT` on every child (7-notif.log:45-46, 85-86, 125-126, 165-166).
- **In the later Android 16 branches it is different.**
  - qpr1 NMS:7638-7644 and qpr2 NMS:7815-7821 move the flag inside `if (r.getSbn().isAppGroup()) { r.setOverrideGroupKey(groupName); r.getNotification().flags |= Notification.FLAG_SILENT; }`.
  - Under `notificationClassification`, qpr2 NMS:10385-10388 also silences a summary whose children are all bundled.
  - The `main` branch on googlesource (NMS:7093-7104) does not set FLAG_SILENT there at all.
  - The flag is declared `notification_silent_flag` ("Guards the new FLAG_SILENT Notification flag", `core/java/android/service/notification/flags.aconfig:56-59`). Forced grouping is `notification_force_grouping` (same file:49-52). `check_autogroup_before_post` is in `core/java/android/app/notification.aconfig:121-124`. Whether each flag is on in a given build is not in these files.
- **What the flag does.**
  - Notification.java:770-777 says it "should be set by the system if this notification is silent ... applications cannot set this flag directly. @hide".
  - `isSilent()` (Notification.java:4486-4490) returns `(flags & Notification.FLAG_SILENT) != 0` when `notificationSilentFlag()` is on.
  - In NAH `shouldMuteNotificationLocked`, the checks come in this order:
    1. not audible (no sound and no vibration);
    2. `FLAG_ONLY_ALERT_ONCE` update;
    3. `shouldPostSilently`;
    4. listener hint;
    5. Do Not Disturb (`isIntercepted`);
    6. group alert behaviour, NAH:669-672: `if (record.getSbn().isGroup()) { if (notification.suppressAlertingDueToGrouping()) return MUTE_REASON_GROUP_ALERT;`;
    7. FLAG_SILENT, NAH:675-679: `if (notification.isSilent()) return MUTE_REASON_FLAG_SILENT;`;
    8. rate limit, NAH:683-687;
    9. insistent sound;
    10. bubble;
    11. cooldown, NAH:704-713.
  - In `buzzBeepBlinkLocked` (NAH:426-530), `playSound` and `playVibration` run only `if (shouldMuteReason == MUTE_REASON_NOT_MUTED)` (NAH:486). Only then are `mSoundNotificationKey` and `mVibrateNotificationKey` set (NAH:505, 519).
  - **So a notification with FLAG_SILENT neither sounds nor vibrates.** That matches the dump: the keys still name reminder id 1 (7-notif.log:201-202), and only one NOTIFICATION-usage vibration appears, at 17:33:32 (7-vibrator.log). The control run has keys equal to the timer and an ALARM-usage vibration at 17:37:21 (7-control-vibrator.log).
  - A second sign: politeness writes `setLastNotificationUpdateTimeMs` only `if (buzz || beep)` (NAH:595-599). After the failure the timer-end channel still shows `mLastNotificationUpdateTimeMs=0`; after the control it shows 1796924241209 (7-notif.log:218 against 7-control-notif.log).
- **The group alert behaviour** (Notification.java:4411-4421). `suppressAlertingDueToGrouping()` is true for a summary with `GROUP_ALERT_CHILDREN`, or a child with `GROUP_ALERT_SUMMARY`. The default is `GROUP_ALERT_ALL = 0` (Notification.java:1812), and the timer had `groupAlertBehavior=0` (7-notif.log:56). The automatic grouping silences through the flag, not through this setting.
- **Rate limit.** NAH:683-687 `if (mUsageStats.isAlertRateLimited(pkg)) ... return MUTE_REASON_RATE_LIMIT;`. `AlertRateLimiter.ALLOWED_ALERT_INTERVAL = 1000` (android16-release AlertRateLimiter.java:24) applies per package. The developer doc agrees: "apps can't make a notification sound more than once per second ... only the first notification per second makes a sound" (https://developer.android.com/develop/ui/views/notifications/build-notification).
- **Notification cooldown ("polite notifications").**
  - It is behind the aconfig flag `polite_notifications`, with `cross_app_polite_notifications` and `polite_notifications_attn_update` beside it (`services/core/java/com/android/server/notification/flags.aconfig:12-15, 26-29, 78-81`).
  - The user settings are `Settings.System.NOTIFICATION_COOLDOWN_ENABLED`, `NOTIFICATION_COOLDOWN_ALL` and `NOTIFICATION_COOLDOWN_VIBRATE_UNLOCKED` (NAH:385-412). Their defaults are 1 / 1 / 0, from `DEFAULT_NOTIFICATION_COOLDOWN_ENABLED = 1` and the lines after it (NAH:105-108).
  - The delays come from `SystemUiSystemPropertiesFlags.java:70-86`:
    - `notif_cooldown_t1` = 60000 ms
    - `notif_cooldown_t2` = 10000 ms
    - `notif_volume1` = 30 %
    - `notif_volume2` = 0 %
    - `notif_cooldown_counter_reset` = 10
    - `notif_avalanche_timeout` = 120000 ms
  - The state machine (NAH:1344-1375) is:
    - DEFAULT goes to POLITE if the last alert of the same key was less than T1 ago;
    - POLITE goes to MUTED if less than T2 ago, and back to DEFAULT if more than T1 ago;
    - MUTED goes to POLITE if more than T2 ago.
  - The key is the channel, or the package when applied per app (NAH:1269-1281). Volume is scaled for POLITE and is 0 for MUTED (NAH:1285-1300). MUTED returns `MUTE_REASON_COOLDOWN` (NAH:711-712).
  - **The exemption.** The ExemptionProvider covers `CATEGORY_ALARM`, `CATEGORY_CAR_EMERGENCY`, `CATEGORY_CAR_WARNING`, and the `RECEIVE_EMERGENCY_BROADCAST` permission (NAH:273-283, 299-309). In `StrategyPerApp` it is used only `if (Flags.politeNotificationsAttnUpdate())` (NAH:1421-1424, 1443-1447).
  - Whether the cooldown is active on the device: the reminder channel carries `mLastNotificationUpdateTimeMs=1796924012002` (7-notif.log:217). That is written only under `Flags.politeNotifications()` (NAH:595-599), so the flag appears to be on.
  - No official developer.android.com page on the cooldown was found. Only press articles came up (for example https://www.androidauthority.com/android-15-notification-cooldown-3415784), so they are not used as sources.

## 3. What an app can set so that the alert always sounds and vibrates
- **An app group of its own for the timer (`setGroup`).**
  - **Source.** Such a notification takes the `else` branch at GH:256-259, so it is never grouped while being posted, and FLAG_SILENT cannot be present when `buzzBeepBlinkLocked` runs (NMS:9832-9885). The 3-second pass can still force it into the aggregate group if it is a child without a summary or a lone summary (GH:827-834). In `android16-release` that sets FLAG_SILENT afterwards (NMS:7466), so it has no effect on an alert already made, but it would apply to later re-posts of the same record. Avoid both cases by posting a summary together with the child, or by not leaving the summary alone.
  - **Group alert behaviour.** With the default `GROUP_ALERT_ALL` the child is not muted by grouping (Notification.java:4411-4421). A summary set to `GROUP_ALERT_CHILDREN` is muted at NAH:669-672, before the rate-limit check (NAH:683-687), so it does not use up the 1-second per-package window.
  - **Cost.** One more notification in the shade (the summary) and nothing else. No permission and no store policy.
  - **Official wording.** Automatic grouping happens "if your app sends notifications and doesn't specify a group key or group summary ... if you know notifications must be grouped, specify a group key and group summary to make sure they're grouped" (https://developer.android.com/develop/ui/views/notifications/group). The same page still says "four or more notifications". The AOSP default is 2 (see Contradictions).
- **Its own group (with a summary) for the cell-age reminders.** That would keep them out of the AlertingSection aggregate, so no automatic summary would exist when the timer posts. The timer alone (1 < 2) would stay ungrouped, as the control shows (7-control-notif.log, GroupHelper section). This is weaker than the option above: any second ungrouped notification in the AlertingSection reaches the count of 2 (config.xml:5220, GH:628).
- **Importance below DEFAULT for the reminders.** They would go to SilentSection (GH:199-200), a different aggregate key (NMS:7595-7605). The cost is that the reminders no longer sound (NAH:442-445). The user can also change channel importance ("the user can always customize the channel's importance level", build-notification page).
- **`setGroupAlertBehavior` alone.** The plugin ignores it without a group key (see point 4). It does not reach FLAG_SILENT either, which is checked separately (NAH:675-679).
- **Category alarm.** It is already set (7-notif.log:41 `category=alarm`). It gives no exemption from grouping (GH:2010-2031). Against cooldown it helps only under `polite_notifications_attn_update` (NAH:1421-1447).
- **Full-screen intent.**
  - It gives no exemption from grouping or FLAG_SILENT: GH and NMS do not check it on these paths.
  - **Cost.** The `USE_FULL_SCREEN_INTENT` permission. For apps targeting 14+ it is "limited to those that provide calling and alarms only. The Google Play Store revokes default USE_FULL_SCREEN_INTENT permissions for any apps that don't fit this profile ... Users can turn this permission on and off" (https://developer.android.com/about/versions/14/behavior-changes-14).
  - **What it does.** "If the user's device is locked, a full-screen activity appears, covering the lockscreen. If the user's device is unlocked, the notification appears in an expanded form" (build-notification page).
- **Foreground service, colorized.** A colorized FGS notification is exempt from grouping (GH:2018-2024). The cost is an FGS: a type, a permission and background-start limits (point 5).
- **CallStyle.** It is exempt (GH:2021-2024). The sources do not say an app may use CallStyle for a timer, so this is a store-policy risk and an open question.
- **Channel settings** (sound, vibration, `USAGE_ALARM`, bypass DND). None of them enter `getSection` or `addAutogroupKeyLocked`. Bypassing DND only affects `isIntercepted` (NAH:663-666).
- **What Android recommends for a timer or alarm.** "Full-screen intent notifications are designed for extremely high-priority notifications ... such as an incoming phone call or alarm clock" (behavior-changes-14). "Your app might need to display an urgent, time-sensitive message, such as ... a ringing alarm. In these situations, you can associate a full-screen intent" (build-notification). No developer.android.com page on forced grouping or cooldown in Android 15/16 was found: behavior-changes-all for 15 and 16 were fetched and do not mention either.

## 4. What flutter_local_notifications 23.0.4 lets the app set
The Android side is `~/.pub-cache/hosted/pub.dev/flutter_local_notifications-23.0.4/android/src/main/java/com/dexterous/flutterlocalnotifications/FlutterLocalNotificationsPlugin.java`.
- **Dart parameters** (`lib/src/platform_specifics/android/notification_details.dart:116-161`):
  - `importance`, `channelBypassDnd`, `priority`, `playSound`, `sound`, `enableVibration`, `vibrationPattern`
  - `groupKey`, `setAsGroupSummary = false`, `groupAlertBehavior = GroupAlertBehavior.all`
  - `autoCancel`, `ongoing`, `silent = false`, `onlyAlertOnce = false`, `timeoutAfter`
  - `category`, `fullScreenIntent = false`, `additionalFlags` (Int32List)
  - `colorized`, `audioAttributesUsage = AudioAttributesUsage.notification`
  - The enum `GroupAlertBehavior { all, summary, children }` is in enums.dart:201-211.
- **Android side:**
  - Builder settings at :304-323: `.setPriority`, `.setOngoing`, `.setSilent(...silent)` and `.setOnlyAlertOnce(...)`.
  - `setColorized` :453-455; `setFullScreenIntent(pendingIntent, true)` :475-477 (it reuses the content intent).
  - Then, in order, `applyGrouping`, `setSound`, `setVibrationPattern`, `setLights`, `setStyle`, `setProgress`, `setCategory`, `setTimeoutAfter` (:492-499).
  - `additionalFlags` are ORed into `notification.flags` after `build()` (:500-506). The Dart doc gives 4 = `FLAG_INSISTENT` as its example (notification_details.dart:393-397).
  - `applyGrouping` (:1015-1030): `if (!isNullOrEmpty(groupKey)) { builder.setGroup(groupKey); isGrouped = true; } if (isGrouped) { if (setAsGroupSummary) builder.setGroupSummary(true); builder.setGroupAlertBehavior(groupAlertBehavior); }`. **The group alert behaviour is applied only with a group key.**
  - `setSound` :1054-1066; `setCategory` :1068-1074.
- **Channel:** `notificationChannel.setGroup(groupId)` (channel groups, :1393), and the audio attributes usage via `new AudioAttributes.Builder().setUsage(audioAttributesUsage)` and `setSound(uri, audioAttributes)` (:1395-1406). `setBypassDnd(true)` (:1413).
- **Scheduling** (:815-855): exact uses `setExact` or `setExactAndAllowWhileIdle`; alarm clock uses `AlarmManagerCompat.setAlarmClock`; otherwise `set` or `setAndAllowWhileIdle`. It throws `ExactAlarmPermissionException` if `!canScheduleExactAlarms()` (:857-861).
- **Foreground service:** Dart `startForegroundService({id, title, body, notificationDetails, payload, startType, foregroundServiceTypes})` (platform_flutter_local_notifications.dart:324-371). The app must declare `com.dexterous.flutterlocalnotifications.ForegroundService` itself (README:409-415). Its service only calls `startForeground` with a notification (ForegroundService.java:32-37) and plays nothing itself.
- **Other APIs:** `requestFullScreenIntentPermission` (:193), `requestExactAlarmsPermission` (:179), `createNotificationChannelGroup` (:483).
- **The plugin's own manifest** declares only `VIBRATE` and `POST_NOTIFICATIONS`.
- **Our app today:** `_details` for `NotificationUsage.alarm` sets `priority high`, `playSound`, `enableVibration`, `category alarm` and `audioAttributesUsage alarm`, with **no groupKey** (`lib/platform/notifications/plugin_notifications.dart:164-188`).

## 5. Other ways to make a sound and vibration at a future moment (documentation only)
- **AlarmManager exact alarms** (https://developer.android.com/develop/background-work/services/alarms):
  - `setAlarmClock()`: "Because these alarms are highly visible to users, the system never adjusts their delivery time. The system identifies these alarms as the most critical ones and leaves low-power modes if necessary".
  - `setExactAndAllowWhileIdle()`: "even if battery-saving measures are in effect".
  - **Permission.** `SCHEDULE_EXACT_ALARM` is "Granted by the user", is "not pre-granted to fresh installs of apps targeting Android 13", and "Both the user and the system can revoke" it. `USE_EXACT_ALARM` is "Granted automatically", "Cannot be revoked", and "Subject to an upcoming Google Play policy" with "Limited use cases". Our manifest declares `SCHEDULE_EXACT_ALARM` (`android/app/src/main/AndroidManifest.xml:15`).
  - The alarm only fires an Intent. The sound has to come from somewhere: a notification, an activity, or a service.
- **A foreground service started by the alarm.**
  - "Android considers exact alarms to be critical, time-sensitive interruptions. For this reason, exact alarms aren't affected by foreground service launch restrictions" (alarms page).
  - "Your app invokes an exact alarm to complete an action that the user requests" is listed as an exemption (https://developer.android.com/develop/background-work/services/fgs/restrictions-bg-start).
  - **Types** (https://developer.android.com/develop/background-work/services/fgs/service-types):
    - `mediaPlayback`: permission `FOREGROUND_SERVICE_MEDIA_PLAYBACK`, no runtime prerequisite, "Continue audio or video playback from the background".
    - `shortService`: no type permission, "about 3 minutes".
    - `specialUse`: its use cases are "reviewed when you submit your app in the Google Play Console".
    - `systemExempted`: allowed for "Apps holding SCHEDULE_EXACT_ALARM or USE_EXACT_ALARM permission".
  - Play requires declaring FGS types in the Console for target 14+ (same page).
  - Such a service still posts its own notification, which is itself subject to point 1 unless it is colorized (GH:2018-2024).
- **A full-screen intent:** see point 3 for its permission and policy. The activity it opens is app code. Whether it may play sound itself is not covered by the pages read.
- **Inside the app's lifetime only:** "For timing operations that are guaranteed to occur during the lifetime of your application, consider using the Handler class" (alarms page).

## What an experiment on a device should confirm
1. **Which build.** Run `adb shell getprop ro.build.fingerprint` and `adb shell aflags list | grep -E "force_grouping|silent_flag|check_autogroup|polite"`. Read whether `notification_force_grouping`, `notification_silent_flag`, `check_autogroup_before_post`, `polite_notifications` and `polite_notifications_attn_update` are enabled, and whether the image's code is `android16-release` (FLAG_SILENT on ungrouped children) or QPR1+.
2. **The count.** With an empty shade, post 2, then 3, cell-age reminders. Read `dumpsys notification` "Autogrouped notifications" to get the image's real `config_autoGroupAtCount`.
3. **Own group with a summary.** Post 3 reminders and wait 80 s. Then post the timer with a `groupKey` of its own, a summary posted with it (summary `groupAlertBehavior` = children), and the child left at `all`. In the dump, read: the timer's `flags` without SILENT, `groupKey` without "Aggregate", `mSoundNotificationKey` and `mVibrateNotificationKey` equal to the timer, an ALARM-usage line in `dumpsys vibrator_manager`, and timer-end `mLastNotificationUpdateTimeMs` ≠ 0. Then wait more than 3 s and dump again: the record must not have moved into the Aggregate group.
4. **Own group without a summary.** Same as test 3 without the summary. Confirm it alerts at post, and that after 3 s it is moved into the Aggregate group with SILENT.
5. **Two timers close together.** Two timer ends of different slots within 1 s: the second should get `MUTE_REASON_RATE_LIMIT` (no vibration). The same holds if a reminder alerts less than 1 s before a timer.
6. **Cooldown.** Two timer ends on the same channel less than 10 s apart, and again less than 60 s apart, with Settings > Notifications > cooldown on. Read the vibration intensity and whether the second is muted. This settles whether the alarm-category exemption is active.
7. **Locked phone.** Repeat test 3 with the screen locked and the phone in deep idle.

## Not sourced
- That the Genymotion image runs `android16-release` code rather than QPR1/QPR2. This is inferred only from FLAG_SILENT on ungrouped children (7-notif.log:85-86), which matches `android16-release` NMS:7466 and not qpr1/qpr2.
- That a re-post (update) of a timer notification already overridden into the aggregate group would carry FLAG_SILENT again. Not traced.
- The image's actual `config_autoGroupAtCount`: a device overlay may differ from AOSP's 2. Not sourced.
- Whether a BroadcastReceiver or a full-screen activity may play an alarm sound or vibrate directly while the app is in the background, and for how long. Not sourced.
- The commit history of the FLAG_SILENT change: the googlesource log pages returned "403 Please sign in".

## Contradictions between sources
- **The count.** The developer guide says "If your app sends four or more notifications and doesn't specify a group, the system automatically groups them" (https://developer.android.com/develop/ui/views/notifications/group). AOSP `android16-release` config.xml:5220 has `config_autoGroupAtCount` = 2. In Android 16 the threshold is also per section, and an existing automatic summary pulls in any later notification at once (GH:628).
- **FLAG_SILENT on automatically grouped notifications.** `android16-release` sets it on every one (NMS:7466). `android16-qpr1-release` and `android16-qpr2-release` set it only on app-grouped ones (qpr1 NMS:7640-7644, qpr2 NMS:7816-7821). `main` on googlesource does not set it there at all (NMS:7099-7104). The behaviour can therefore change with a system update.

## Options from point 3, by strength of their sources
1. **The timer in its own app group, with its own summary posted with it** (summary `GROUP_ALERT_CHILDREN`, child `GROUP_ALERT_ALL`). Code paths: GH:256-259, GH:827-860, NMS:7455-7467, NMS:9832-9885, NAH:669-687. Plugin: `groupKey` / `setAsGroupSummary` / `groupAlertBehavior` (:1015-1030). No permission.
2. **The timer in its own app group without a summary.** Same code paths, but it is re-grouped and flagged 3 s later (GH:827-834).
3. **The cell-age reminders in their own app group, or below DEFAULT importance**, so that no AlertingSection summary exists (GH:196-200, GH:628, NMS:7595-7605). This depends on the count of 2 and on what else is in the shade.
4. **A colorized foreground-service notification** (GH:2018-2024). FGS type, permission and Play declaration needed.
5. **A full-screen intent:** no grouping exemption in the source. The permission is limited to calling and alarm apps on Play (behavior-changes-14).
6. **Category alarm, channel settings and `setGroupAlertBehavior` without a group key:** no effect on grouping or FLAG_SILENT in the source.

Scratch notes and the downloaded AOSP copies are in `/tmp/claude-1000/s/999080772659/scratchpad/k14-research/`. Delete them after use.
