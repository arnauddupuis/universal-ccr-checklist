# K14: when Android silences the notification of the end of a timer (device probe, package be2ad37)

Every value typed in the application is INVENTED: unit names, cells, dates. This device has no vibrator and no sound I can hear. Every verdict comes from Android's own records: dumpsys notification, vibrator_manager, audio and logcat, plus the shade.

## Results to read first

1. **A diver's real sequence is hit, at its 2nd and 3rd ends, in every state.**
   - The three timed steps run one after the other: 26 (60 s), then 31 (3 min), then 34 (5 min).
   - Each "End of a timer" notification is left in the shade, as the brief's real sequence says.
   - **Step 26 ALERTS** in all three states: in front (A1), in the background (A2) and asleep (A3).
   - **Step 31 is SILENCED** in all three states:
     - A1: 243 s after step 26's alert;
     - A2: 236 s after;
     - A3: 247 s after.
   - **Step 34 is SILENCED** in front (A1) and in the background (A2), 580 s and 576 s after the last alert. A3 ran only steps 26 and 31, as the brief asked.
   - At every silenced end, Android did the same things:
     - It put the timer notification into an automatic group of the app: `groupKey=…|g:Aggregate_AlertingSection`, with a summary flagged `GROUP_SUMMARY|AUTOGROUP_SUMMARY`.
     - It added `SILENT` to the notification: `flags=AUTO_CANCEL|SILENT`, `originalFlags=AUTO_CANCEL`.
     - The sound and vibrate keys did not name the timer.
     - Nothing was logged: no ALARM vibration, no USAGE_ALARM player, no RingtonePlayer `playAsync`.
     - The shade shows no bell.
2. **The cause is what is in the shade, not how recently the app alerted.**
   - **What fails.** The end of a timer is silenced whenever at least ONE other notification of the app is still in the shade, whatever its kind and age. Android then groups the two or more notifications and flags them SILENT. Every such case failed (14 ends):
     - one earlier timer notification: 74 s, 228 to 247 s, and 604 s (10 min 4 s) after the last alert;
     - two earlier timer notifications: about 577 s;
     - three cell reminders: 63 s (three times: front, background, and with cooldown off) and 607 s (10 min 7 s);
     - one cell reminder alone: 62 s and 738 s (12 min 18 s).
   - **What does not fail.** With nothing of the app in the shade, the end of a timer always alerted, also when it came soon after the previous alert:
     - 69.1 s after the previous alert (B1b);
     - 29.1 s after (B2-26).
     - Every end with nothing of the app in the shade ALERTED: 12 ends in all (see the table).
   - **The smallest case that fails** is C-31, also seen as D1-31: ONE old timer notification of the app in the shade (seen, 10 min old in C), then the next timer end. It is SILENCED.
   - **The nearest case that does not fail** is the same end after "Clear all": it is ALERTED, even only 29 s after the previous alert (B2).
   - Even a single cell reminder that was alone and not grouped is enough (D4a): the timer joins it in a new autogroup and both get SILENT.
   - In this probe, a notification of another package (the shell) in the shade did not silence the timer: X and X2 both ALERTED.
3. **No Android setting I could reach changes this.**
   - **"Notification cooldown"** (Settings > Notifications > General) is ON by default.
     - Turning it OFF writes `notification_cooldown_enabled=0` in the system settings.
     - It changed nothing: with it OFF, the morning case (E-D2) and the first failing case (EA-31) were both still SILENCED.
     - I put it back ON (it now reads 1; the key was absent at the start).
   - **The grouping flag.** The device_config flag whose name speaks of forced grouping, `systemui/android.service.notification.notification_force_grouping`, reads true. I did not prove that it drives what I saw.
     - It cannot be changed from the shell: `device_config put` was refused with a SecurityException, and the value read back is still true.
     - I found no switch for it in the Settings UI.
   - The device_config list also shows `notification_force_group_singletons=true` and `check_autogroup_before_post=true`. I did not try to change them.
   - **Front against background.** In the failing case, the result does not change. The morning case was SILENCED in front (D2) and in the background (D2rr). The first failing case was SILENCED in front (A1-31) and in the background (A2-31).

## The device

- **Recipe:** dba512d7-021a-4f18-8fe5-38d4548dbcfb (Android 16). The instance was c12fa332-9120-4f17-8a50-bc0c7bf9ef26, named k14-notif-probe, started with `--max-run-duration 180`.
  - `gmsaas doctor` exited 0: "Authentication OK. Android SDK OK."
  - `instances start` exited 0, and `instances get` showed it ONLINE.
  - `adbconnect` exited 0 and gave localhost:38877; `adb devices` listed it as "device".
- **Android:** 16 (SDK 36), 570x1230 px at 220 dpi, clock in GMT.
- **Fingerprint** (`getprop ro.build.fingerprint`): `google/cloud_arm/cloud_arm:16/BP2A.250605.031.A3/3812:user/release-keys,p1`
- **Device preparation:** I ran `wm dismiss-keyguard` and `svc power stayon true`.

## The package

- **File:** /home/arnaud/Code/universal-ccr-checklist/build/trip/universal-ccr-checklist-trip-be2ad37.apk
- **sha256:** d8abc75a565f2f480f817ee8286260ff90f781dfef268163a6184e8839244a7b, as expected.
- **Install:** `adb install -r` gave "Performing Streamed Install / Success".

## The setup

- **Settings lists:** `settings list system`, `secure` and `global` are saved whole in 3-settings-*.log. The grep `cooldown|polite|notif|group` gave:
  - **system:** `notification_light_pulse=1`, `notification_sound=content://media/internal/audio/media/71?title=On%20The%20Hunt&canonical=1`, `notification_sound_set=1`, `volume_notification=5`. There is no cooldown key.
  - **secure:** `lock_screen_allow_private_notifications=1`, `lock_screen_show_notifications=1`, `lock_screen_show_only_unseen_notifications=0`, `mount_ums_notify_enabled=1`, `notification_badging=1`, `notification_bubbles=1`, `notification_history_enabled=null`, `swipe_bottom_to_notification_enabled=0`, and `bluetooth_name=k14-notif-probe`.
  - **global:** `heads_up_notifications_enabled=1`, `notification_snooze_options=null`, `smart_replies_in_notifications_flags=enabled=true,max_squeeze_remeasure_attempts=3,requires_targeting_p=true`, `wifi_networks_available_notification_on=1`, `emergency_gesture_power_button_cooldown_period_ms=3000`, `bluetooth_sanitized_exposure_notification_supported=1`, and the long `Phenotype_flags=` list. Nothing about notification grouping or politeness.
- **`dumpsys notification | grep -i -E 'cooldown|polite|autogroup|force.?group|aggregate'`:** only `AggregatedStats{` (4 times), `0|android|g:Aggregate_AlertingSection` and `0|com.android.vending|g:Aggregate_SilentSection`.
- **`device_config list`**, grep `polite|cooldown|autogroup|force_group|aggregate` (I added this command; full list in 3-device-config-full.log):
  ```
  systemui/android.app.check_autogroup_before_post=true
  systemui/android.service.notification.notification_force_grouping=true
  systemui/com.android.server.notification.autogroup_summary_icon_update=true
  systemui/com.android.server.notification.cross_app_polite_notifications=true
  systemui/com.android.server.notification.notification_force_group_singletons=true
  systemui/com.android.server.notification.polite_notifications=true
  systemui/com.android.server.notification.polite_notifications_attn_update=true
  ```
  The rest of what the grep returned is unrelated (adservices "aggregate" reporting, aicore and device_personalization cooldowns).
- **The Settings UI:** Notifications > General > "Notification cooldown", switch "Use notification cooldown" ON. Its text: "When you receive many notifications within a short time, your device will lower its volume and minimize alerts for up to 1 minute. Calls, alarms, and priority conversations are not affected. | Notifications received during the cooldown can be found by pulling down from the top of the screen."
- **Unit X "Invented Quiet Unit"** (Sidewinder): three galvanic cells with no date. Its checklist was started in Metric at 17:53. This unit never posted a reminder.
- **Notifications:** allowed at about 17:55 with ALLOW from step 26. After that, `SCHEDULE_EXACT_ALARM: allow` and `POST_NOTIFICATIONS: granted=true`. The app had 0 notifications, and had never alerted before A1.
- **Unit Y "Invented Reminder Unit":** created only for D2, with notifications revoked so that no reminder could post while I entered it (`pm revoke` + `pm clear-permission-flags … user-set user-fixed`).
  - The cells are the invented ones of the brief:
    - cell 1: galvanic, made 2025-12, installed 2025-12-24;
    - cell 2: galvanic, made 2025-06-24, installed 2026-11-10;
    - cell 3: solid state sensor, installed 2021-12-24.
  - "Age limits" on each cell's screen:
    - **cell 1:** installation "Info from 2026-11-24 / Warning from 2026-12-24"; manufacture "Info from 2027-05-28 / Warning from 2027-06-28";
    - **cell 2:** installation "Info from 2027-10-10 / Warning from 2027-11-10"; manufacture "Info from 2026-11-24 / Warning from 2026-12-24";
    - **cell 3:** installation "Info from 2026-11-24 / Warning from 2026-12-24"; manufacture "Not decided yet (question cell-types.Q2).".
  - Today, 2026-12-10, falls inside the month before one limit of each cell. I state no limit myself.
- **Unit Y's reminders are posted only once.** When notifications were allowed a second time, they were not re-posted; the app then had only future reminder alarms (2027-05-28 and 2027-10-10, 09:00). So the D2 repeat and E-D2 used new units with the same invented cells: "Invented Reminder Unit Two" and "… Three". D4a used "Invented One Reminder Unit": cell 1 as cell 1 above, cells 2 and 3 galvanic with no date.
- **"Run again" removes the step's own earlier notification.** Checked at 19:06:33: right after the touch, only the reminder and the summary were left. So each step can have at most one notification in the shade, and the shade of D3 held only the three reminders.

## One table, one row per end of a timer

**Definitions:**
- "s since alert" runs from the previous alert of the app (its ALARM or NOTIFICATION vibration record in vibrator_manager) to the `when` of this post.
- **S1** gives `flags` / `originalFlags` / `groupKey`, where "own" means `…|<id>|null|10120` and "Aggr" means `…|g:Aggregate_AlertingSection`.
- **S2** is the autogroup summary and the number of records of the package in the shade.
- **S3** is what `mSoundNotificationKey` / `mVibrateNotificationKey` name.
- **S4** is a new ALARM entry in vibrator_manager.
- **S5** is a new USAGE_ALARM player "event:started" in dumpsys audio.
- **S6** is a RingtonePlayer `playAsync` in logcat within −1 to +3 s of the post.
- **S7** is the bell ("Alerted" icon) in the shade.

| Run | Shade of the app before the end | s since alert | State | S1 | S2 | S3 | S4 | S5 | S6 | S7 | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A1-26 | 0 | never alerted before | front | AUTO_CANCEL / AUTO_CANCEL / own | none, 1 | timer | 17:55:58.911 | 17:55:58.929 | yes | bell | ALERTED |
| A1-31 | 1 timer (26) | 243.1 | front | AUTO_CANCEL\|SILENT / AUTO_CANCEL / Aggr | summary, 3 | null/null | none | none | none | no bell, group 2 | SILENCED |
| A1-34 | 2 timers (26, 31) | 580.1 | front | SILENT / AUTO_CANCEL / Aggr | summary, 4 | null/null | none | none | none | no bell, group 3 | SILENCED |
| A2-26 | 0 (cleared 18:06:07) | 904.1 | background | own, no SILENT | none, 1 | timer | 18:11:03.910 | 18:11:03.929 | yes | bell | ALERTED |
| A2-31 | 1 timer | 236.1 | background | SILENT / AUTO_CANCEL / Aggr | summary, 3 | null/null | none | none | none | no bell, group 2 | SILENCED |
| A2-34 | 2 timers | 576.1 | background | SILENT / AUTO_CANCEL / Aggr | summary, 4 | null/null | none | none | none | no bell, group 3 | SILENCED |
| A3-26 | 0 (cleared 18:21:08) | 701.1 | asleep | own, no SILENT | none, 1 | timer | 18:22:45.910 | 18:22:45.926 | yes | bell (after waking) | ALERTED |
| A3-31 | 1 timer | 247.1 | asleep | SILENT / AUTO_CANCEL / Aggr | summary, 3 | null/null | none | none | none | no bell, group 2 (after waking) | SILENCED |
| B1a | 0 | 377.1 | front | own | none, 1 | timer | 18:29:03.909 | 18:29:03.924 | (no logcat taken) | not taken | ALERTED |
| B1b | 0 (B1a dismissed 8 s after its post) | 69.1 | front | own | none, 1 | timer | 18:30:13.910 | 18:30:13.927 | yes | bell | ALERTED |
| B2-31 | 0 | 249.1 | front | own | none, 1 | timer | 18:34:23.908 | 18:34:23.923 | (quick capture) | not taken | ALERTED |
| B2-26 | 0 (B2-31 dismissed 8.6 s after its post) | 29.1 | front | own | none, 1 | timer | 18:34:53.908 | 18:34:53.924 | yes | bell | ALERTED |
| C-31 | 1 old timer (B2-26, posted 10 min before, seen) | 604.1 | front | SILENT / AUTO_CANCEL / Aggr | summary, 3 | null/null | none | none | none | no bell, group 2 | SILENCED |
| D1-26 | 0 | 747.1 | front | own | none, 1 | timer | 18:47:21.909 | 18:47:21.927 | yes | bell | ALERTED |
| D1-31 | 1 timer (D1-26) | 74.1 | front | SILENT / AUTO_CANCEL / Aggr | summary, 3 | null/null | none | none | none | no bell, group 2 | SILENCED |
| D2-26 | 3 reminders of unit Y (posted 63 s before; id 1 alerted) | 63.1 | front | SILENT / AUTO_CANCEL / Aggr | summary (cell-age), 5 | reminder id 1 | none | none | none | no bell, group 4 | SILENCED |
| D3-26 | the same 3 reminders | 607.1 | front | SILENT / AUTO_CANCEL / Aggr | summary, 5 | null/null | none | none | none | no bell, group 4 | SILENCED |
| D4b-26 | 1 reminder (2 swiped away; still in the autogroup) | 738.1 | front | SILENT / AUTO_CANCEL / Aggr | summary, 3 | null/null | none | none | none | no bell, group 2 | SILENCED |
| D2r-26 | 0 (reminders not re-posted: a control) | 923.1 | background | own | none, 1 | timer | 19:09:17.910 | 19:09:17.931 | yes | bell | ALERTED |
| D2rr-26 (repeat of D2) | 3 reminders of unit Two (posted 63 s before; id 10 alerted) | 63.1 | background | SILENT / AUTO_CANCEL / Aggr | summary, 5 | reminder id 10 | none | none | none | no bell, group 4 | SILENCED |
| D4a-26 | 1 reminder alone, not grouped (posted 62 s before, alerted) | 62.3 | front | SILENT / AUTO_CANCEL / Aggr (new group) | summary (timer-end), 3 | reminder id 19 | none | none | none | no bell, group 2 | SILENCED |
| E-D2-26 (cooldown OFF) | 3 reminders of unit Three (posted 62 s before) | 62.1 | front | SILENT / AUTO_CANCEL / Aggr | summary, 5 | reminder id 26 | none | none | none | no bell, group 4 | SILENCED |
| EA-26 (cooldown OFF) | 0 | 152.1 | front | own | none, 1 | timer | 19:32:09.908 | 19:32:09.925 | yes | bell | ALERTED |
| EA-31 (cooldown OFF) | 1 timer (EA-26) | 228.1 | front | SILENT / AUTO_CANCEL / Aggr | summary, 3 | null/null | none | none | none | no bell, group 2 | SILENCED |
| X-26 | 0 of the app; 1 shell notification (posted 6.5 min before) | 683.1 | front | own | none, 1 | timer | 19:43:33.908 | 19:43:33.924 | yes | bell | ALERTED |
| X2-26 | 0 of the app; 2 shell notifications (the 2nd posted 62.6 s before, did not alert) | 87.1 | front | own | none, 1 | timer | 19:45:01.908 | 19:45:01.924 | yes | bell | ALERTED |

- **The signs agree in every row.** At 19:09:23, the ALARM list of vibrator_manager held exactly 9 entries: the 9 ends ALERTED until then. Each later ALERTED end (EA-26, X-26, X2-26) added one, and no SILENCED end added any.
- **Each silenced run was repeated.** "One earlier notification" was met in A1-31, A2-31, A3-31, C-31, D1-31, D4a, D4b and EA-31. "Three reminders" was met in D2, D2rr, D3 and E-D2. Every one gave the same result.
- **Dismissed, then checked.** Every "dismissed" was a "Clear all" (or swipes in D4b), followed by a dumpsys check: 0 records of the package (or the 1 intended reminder in D4b).
- **The shade picture is taken last.** S7 opens the shade, so it is the last capture of the script. It opened the shade in A2 too, although the brief says to go back to the app without touching the shade (nothing was dismissed). Opening the shade sets `seen=true` on the app's notifications. A diver may not open it, but the silencing does not depend on it: the reminders in D2, D2rr and E-D2 were unseen.

## Quoted outputs of the failing runs

**A1-31: the record of the timer, whole.** It is from runs/A1-31-notif-full.log; 14 empty or default `android.*` lines inside `extras` are left out here.
```
    NotificationRecord(0x08409c46: pkg=io.github.arnauddupuis.universalccrchecklist user=UserHandle{0} id=2000100031 tag=null importance=4 key=0|io.github.arnauddupuis.universalccrchecklist|2000100031|null|10120: Notification(channel=timer-end shortcut=null contentView=null vibrate=null sound=null defaults=0 flags=AUTO_CANCEL|SILENT color=0x00000000 category=alarm vis=PRIVATE))
      uid=10120 userId=0
      opPkg=io.github.arnauddupuis.universalccrchecklist
      icon=Icon(typ=RESOURCE pkg=io.github.arnauddupuis.universalccrchecklist id=0x7f070067)
      flags=AUTO_CANCEL|SILENT
      originalFlags=AUTO_CANCEL
      pri=1
      key=0|io.github.arnauddupuis.universalccrchecklist|2000100031|null|10120
      seen=false
      groupKey=0|io.github.arnauddupuis.universalccrchecklist|g:Aggregate_AlertingSection
      notification=
            fullscreenIntent=null
            contentIntent=PendingIntent{7440e07: PendingIntentRecord{55c049c io.github.arnauddupuis.universalccrchecklist startActivity (allowlist: 464c1aa:+30s0ms/0/NOTIFICATION_SERVICE/NotificationManagerService)}}
            deleteIntent=null
            number=0
            groupAlertBehavior=0
            when=1796925602005/1796925602005
            tickerText=null
            vis=0
            contentView=null
            bigContentView=null
            headsUpContentView=null
            color=0x00000000
            timeout=PT72H
            extras={
                android.title=String (End of a timer)
                android.text=String (Step 31: 3 min reached.)
                android.showWhen=Boolean (true)
            }
      publicNotification=
            None
      stats=SingleNotificationStats{posttimeElapsedMs=721425, posttimeToFirstClickMs=-1, posttimeToDismissMs=-1, airtimeCount=0, airtimeMs=0, currentAirtimeStartElapsedMs=-1, airtimeExpandedMs=0, posttimeToFirstVisibleExpansionMs=-1, currentAirtimeExpandedStartElapsedMs=-1, requestedImportance=4, naturalImportance=4, isNoisy=true}
      mContactAffinity=0.0
      mRecentlyIntrusive=true
      mPackagePriority=0
      mPackageVisibility=-1000
      mSystemImportance=UNSPECIFIED
      mAsstImportance=UNSPECIFIED
      mImportance=HIGH
      mImportanceExplanation=app
      mProposedImportance=UNSPECIFIED
      mIsAppImportanceLocked=true
      mSensitiveContent=false
      mCanceledAfterLifetimeExtension=false
      mIntercept=false
      mHidden==false
      mGlobalSortKey=crtcl=0x0002:intrsv=2:grnk=0x0001:gsmry=1:nsk:rnk=0x0001
      mRankingTimeMs=1796925602006
      mCreationTimeMs=1796925602006
      mVisibleSinceMs=0
      mUpdateTimeMs=1796925602006
      mInterruptionTimeMs=1796925602207
      mSuppressedVisualEffects= 0
      mSound= content://settings/system/notification_sound
      mVibration= Composed{segments=[Step{amplitude=0.0, frequencyHz=0.0, duration=0}, Step{amplitude=-1.0, frequencyHz=0.0, duration=350}, Step{amplitude=0.0, frequencyHz=0.0, duration=250}, Step{amplitude=-1.0, frequencyHz=0.0, duration=350}], repeat=-1}
      mAttributes= AudioAttributes: usage=USAGE_ALARM content=CONTENT_TYPE_UNKNOWN flags=0x800 tags= bundle=null
      mLight= null
      mShowBadge=true
      mColorized=false
      mAllowBubble=false
      isBubble=false
      mIsInterruptive=true
      effectiveNotificationChannel=NotificationChannel{mId='timer-end', mName=Timer alerts, mDescription=hasDescription , mImportance=4, mBypassDnd=false, mLockscreenVisibility=-1000, mSound=content://settings/system/notification_sound, mLights=false, mLightColor=0, mVibrationPattern=null, mVibrationEffect=null, mUserLockedFields=0, mUserVisibleTaskShown=false, mVibrationEnabled=true, mShowBadge=true, mDeleted=false, mDeletedTimeMs=-1, mGroup='null', mAudioAttributes=AudioAttributes: usage=USAGE_ALARM content=CONTENT_TYPE_UNKNOWN flags=0x800 tags= bundle=null, mBlockableSystem=false, mAllowBubbles=-1, mImportanceLockedDefaultApp=false, mOriginalImp=4, mParent=null, mConversationId=null, mDemoted=false, mImportantConvo=false, mLastNotificationUpdateTimeMs=1796925358212}
      mAdjustments=[]
      shortcut=null found valid? false
      mUserVisOverride=-1000
      hasSummarization=false
  Notification attention state:
      mSoundNotificationKey=null
      mVibrateNotificationKey=null
      mDisableNotificationEffects=false
```
**A1-31: the summary record, GroupHelper and vibrator_manager.**
```
REC id=0 channel=timer-end importance=4 when=18:00:02.208 flags=AUTO_CANCEL|LOCAL_ONLY|GROUP_SUMMARY|AUTOGROUP_SUMMARY originalFlags=AUTO_CANCEL|LOCAL_ONLY|GROUP_SUMMARY|AUTOGROUP_SUMMARY groupKey=…|g:Aggregate_AlertingSection
GroupHelper: Autogrouped notifications:
    0|io.github.arnauddupuis.universalccrchecklist|g:Aggregate_AlertingSection
        0|io.github.arnauddupuis.universalccrchecklist|2000100031|null|10120
        0|io.github.arnauddupuis.universalccrchecklist|2000100026|null|10120
vibrator_manager Recent vibrations, ALARM (only the one of A1-26):
      12-10 17:55:58.911 |   effect |  ignored_unsupported | duration:     2ms | start: 17:55:58.913 | end: 17:55:58.913 | scale:     NONE (adaptive=1.00) | flags:    0 | usage: ALARM | audioUsage=USAGE_ALARM | android (uid=1000, deviceId=0) | reason: Notification (io.github.arnauddupuis.universalccrchecklist 10120) (Delayed)
audio (last lines; nothing after A1-26's player):
12-10 17:55:58:929 player piid:79 event:started
12-10 17:56:00:909 player piid:79 event:stopped
12-10 17:56:00:909 abandonAudioFocus() from uid/pid 10073/2774 clientId=android.media.AudioManager@de02549 callingPack=com.android.systemui
logcat: no RingtonePlayer line near 18:00:02 (an alerted end shows "D/RingtonePlayer( 2774): playAsync(uri=content://settings/system/notification_sound, ...)" 0.2 s after its post). This user build prints no NotificationService, GroupHelper, polite or cooldown line at all.
```
**D2-26 (this morning's case): the timer record.** It is the same as A1-31, except for:
```
    NotificationRecord(0x056964f9: pkg=io.github.arnauddupuis.universalccrchecklist user=UserHandle{0} id=2000100026 tag=null importance=4 key=0|io.github.arnauddupuis.universalccrchecklist|2000100026|null|10120: Notification(channel=timer-end ... flags=AUTO_CANCEL|SILENT color=0x00000000 category=alarm vis=PRIVATE))
      flags=AUTO_CANCEL|SILENT
      originalFlags=AUTO_CANCEL
      seen=false
      groupKey=0|io.github.arnauddupuis.universalccrchecklist|g:Aggregate_AlertingSection
            when=1796928897004/1796928897004
                android.title=String (End of a timer)
                android.text=String (Step 26: 60 s reached.)
      stats=SingleNotificationStats{... requestedImportance=4, naturalImportance=4, isNoisy=true}
      mRecentlyIntrusive=true
      mInterruptionTimeMs=1796928897208
      mAttributes= AudioAttributes: usage=USAGE_ALARM content=CONTENT_TYPE_UNKNOWN flags=0x800 tags= bundle=null
      mIsInterruptive=true
  Notification attention state:
      mSoundNotificationKey=0|io.github.arnauddupuis.universalccrchecklist|1|null|10120
      mVibrateNotificationKey=0|io.github.arnauddupuis.universalccrchecklist|1|null|10120
```
**D2: the reminders at their post.** Id 1 alerted; ids 4 and 5 were flagged SILENT at once, and the group was formed at once.
```
REC id=0 channel=cell-age importance=3 when=18:53:53.452 flags=AUTO_CANCEL|LOCAL_ONLY|GROUP_SUMMARY|AUTOGROUP_SUMMARY ...
REC id=5 channel=cell-age importance=3 when=18:53:53.271 flags=AUTO_CANCEL|SILENT originalFlags=AUTO_CANCEL groupKey=…|g:Aggregate_AlertingSection
REC id=4 channel=cell-age importance=3 when=18:53:53.249 flags=AUTO_CANCEL|SILENT originalFlags=AUTO_CANCEL groupKey=…|g:Aggregate_AlertingSection
REC id=1 channel=cell-age importance=3 when=18:53:53.204 flags=AUTO_CANCEL|SILENT originalFlags=AUTO_CANCEL groupKey=…|g:Aggregate_AlertingSection
mSoundNotificationKey=0|io.github.arnauddupuis.universalccrchecklist|1|null|10120
NOTIFICATION: 12-10 18:53:53.913 | effect | ignored_unsupported | ... | usage: NOTIFICATION | audioUsage=USAGE_NOTIFICATION | ... reason: Notification (io.github.arnauddupuis.universalccrchecklist 10120) (Delayed)
12-10 18:53:53.412 D/RingtonePlayer( 2774): playAsync(uri=content://settings/system/notification_sound, user=UserHandle{0})
12-10 18:53:53:928 player piid:143 event:started   (USAGE_NOTIFICATION)
```
The D2-26 vibrator_manager has no entry after 18:53:53.913. Its audio has no player after piid:143. Its logcat has no playAsync near 18:54:57; the only lines then are `W/NotificationHistory … Attempted to add notif …` and `W/NotifRow( 2774): cancelAppearDrawing childKey: 0|io.github.arnauddupuis.universalccrchecklist|2000100026|null|10120 wasDrawing:false`.

**The other failing runs.** These are A1-34, A2-31, A2-34, A3-31, C-31, D1-31, D3-26, D4b-26, D2rr-26, D4a-26, E-D2-26 and EA-31. Each shows the same lines as in the table:
- `flags=AUTO_CANCEL|SILENT`, `originalFlags=AUTO_CANCEL`, `groupKey=0|io.github.arnauddupuis.universalccrchecklist|g:Aggregate_AlertingSection`;
- an AUTOGROUP_SUMMARY record;
- keys null or naming a reminder;
- no new ALARM vibration, no player, no playAsync.

Whole records are in runs/<run>-notif-full.log, with -vib-full.log, -audio-full.log, -logcat-full.log and -shade.png next to them.

## What I could not do, and why

- **The sound itself.** I cannot hear the device, and it has no vibrator: vibrations are logged as `ignored_unsupported`. Every judgement comes from Android's records and the bell icon.
- **A2's ten minutes without an alert.** The last alert was 14 min before A2-26, but the shade had been cleared only 4 min before (18:06:07 → 18:10:02) and the last post was 4.4 min before. I chose not to wait longer. A3's wait was 11.7 min since the last alert and 36 s since "Clear all".
- **The D2 repeat with unit Y.** Unit Y's reminders are posted once only: allowing notifications again did not re-post them. So that run became a control (D2r, empty shade, ALERTED). The real repeat used a new unit (D2rr).
- **D1 and A1's second end.** Their delays do not match: A1-31 came 243 s after the alert. D1 was run separately at 74 s.
- **D4.** D4a used a new unit with one dated cell, so that only ONE reminder is posted. Swiping one reminder out of three right after the alert would not have fit in the time.
- **The grouping flag cannot be changed.** `device_config put systemui android.service.notification.notification_force_grouping false` was refused (SecurityException), and the value read back is true. I did not try a reboot.
- **A recent ALERT of another package.** Not tested: the second shell notification did not alert (X2).
- **The logcat of this user build** has no NotificationService, GroupHelper, polite or cooldown lines. S6 rests on RingtonePlayer and FlashNotifController lines.
- **I made no ruling on the cause in the code.** I state only what Android recorded.

## The instance

- **Stop:** `gmsaas instances stop c12fa332-9120-4f17-8a50-bc0c7bf9ef26` exited 0, at 2026-12-10T19:45:39Z.
- **`gmsaas instances list` after the stop:**
  ```
  UUID                                  NAME             ADB SERIAL    STATE
  ------------------------------------  ---------------  ------------  --------
  d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       RECYCLED
  ```
- k14-notif-probe is no longer listed. demo-android-16 is not ours, and I did not touch it.
- Before the stop, the cooldown switch was back ON.

## The checkout

- **I read only the package**; I changed nothing in any checkout.
- **Before:** HEAD a1ac3ebb634a0323f51ef56a8829903e9f4e94a3, `git status --short` empty.
- **After:** HEAD ed4ffa4b1571dd61f836393ce05f7534375f82af (the main session committed during my run; I committed nothing), `git status --short` empty.
- **Untracked paths created in the checkout:** none.

## Files

- **Folder:** /tmp/claude-1000/s/999080772659/scratchpad/k14-notif-probe (18 MB).
- **results.md:** this report, plus the notes I wrote after every run.
- **runs/:** per run, -touch.txt, -post.txt, -state.log, -notif(-full).log, -vib(-full).log, -audio(-full).log, -logcat(-full|-400).log, and -shade.png/.txt/.xml.
- **Pictures** of the setup: 00-* (settings), 01-13 (unit X), 20-25 (unit Y and its age limits), 30-35 and 40-42 (units Two, One Reminder, Three), E-cooldown-off.png, E-cooldown-back-on.png.
- **Logs:** 0-*, 1-*, 2-*, 3-* (settings and device_config), 4-permissions.log, 9-stop.log, 9-list-after.log; instance.txt.
- **My scripts:** signs.sh (S1 to S7, the same for every run), rec.py, waitpost.sh, touch.sh, quick.sh, clearall.sh, shade.sh, cell.sh, plus the UI helpers adapted from dt-trip-package-12.

## Questions for Arnaud

none
