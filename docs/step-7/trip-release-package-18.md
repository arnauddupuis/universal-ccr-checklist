<!-- Saved by the main session on 2026-12-23 from the result of the second device-tester of the run wf_07d813ea-66f, whole. Package 4ee1902, versionCode 1142. anything missing, twice or on a wrong channel: False. -->

# Timer alerts of package 4ee1902 (versionCode 1142) on Android 16: the ten cases of the settings, the five of K18, the real sequence

Every value I typed into the application is INVENTED: the unit name "Invented-ADB-Unit", the three galvanic cells with no dates, and the Metric choice. I judged no diving content.

The cloud device has no vibrator and no sound I can hear. Every verdict below comes from Android's own records:
- `dumpsys alarm`: the pending alarms, their ids and the "Removal history";
- `dumpsys activity intents`: the PendingIntentRecord and its requestCode, which is the key;
- `dumpsys notification --noredact`: the channels, the records, `when`, and the sound and vibrate keys;
- `vibrator_manager` and `audio`: the vibration entries and the alarm sound focus.

I built nothing and changed no code or tracked file. I connected to no phone and did not call the advisor tool.

## Results to read first

1. **No alert was MISSING, none came TWICE, none was on a WRONG CHANNEL.** That holds for every run of the ten settings cases, the five K18 cases and the real sequence. In each case where an end rang, it rang once.
2. **All five K18 cases ran and are AS EXPECTED.** Building a stale alert took 21 force-stop attempts. Then case 5 worked at the first attempt, and case 4 at the first attempt with `am crash`. See "What could not be done", first point.
   - Case 1: the stale alert was set again at the start, cancelled at Accept, and nothing rang at the old end.
   - Case 4: the rung alert and its summary stayed in the shade.
   - Case 5: only the stale alert was cancelled, and the running one rang once on time.
3. **Two runs were LATE, on the kept channel. This is the known limit of D111, not a channel fault.** Case 4 of the settings (Vibration only, opened about 3 s before the end, Accept at once): +3.186 s after a swipe and +3.293 s after a force-stop. Both rang once, on `timer-end-vibration-only`.
   - The S3 prediction ("rings on timer-end") did NOT happen. As far as Android shows, the read of the choice had answered before the join, and the join cancelled the alarm and set it again (`alarm_cancelled` ×2) less than 5 s ahead.
4. **K18 case 3 is LATE, never missing.** Force-stopped, opened 5.9 s after the end: the alert came +10.546 s after the end, 4.6 s after the opening. Package 15 measured 10.120 s for the same case.
   - The join did not cancel it, nor did a return to the front before or after the post.
5. **New finding, for Arnaud: the vibration-only channel vibrates with usage NOTIFICATION, not ALARM.** Its vibration entry reads `usage: NOTIFICATION`. The channel has no audio attributes (`mAudioAttributes=null`, `mSound=null`). The two other channels vibrate with usage ALARM. What this means on his phone (silent mode, the strength of notification vibration) is NOT SOURCED. Only his phone can show it.
6. **New finding, for Arnaud: Android's channel screen can put a sound on "Vibration only".** On `timer-end-vibration-only` I touched "Silent" (importance 4→2), then "Default". After that:
   - the importance was 3, not 4, so the alert no longer pops on screen;
   - `mSound` became the default notification sound, so the "vibration only" channel now has a sound.

   The settings screen says nothing in that state: for that choice it reads only the vibration. "Silent" then "Default" on the sound-only channel also gives importance 3, not 4.
7. **The redo offer works at 1 h, at the default 6 h, and is gone with "Off".** The clock was moved without root and set back to automatic time.
8. **The update keeps `timer-end` unchanged (case 10).** The channel line before and after `adb install -r` is identical, apart from its update time, and it is still identical after the new package's first posts.

## Set-up and the channels

- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d.
  - `git rev-parse --short HEAD` gave 4ee1902, before and after.
  - `git status --short` was empty, before and after.
- **Packages:** both sha256 values matched.
  - New package: /home/arnaud/.claude/jobs/1e84495a/tmp/answers-device-package/universal-ccr-checklist-trip-4ee1902.apk, `fd99f1a3…c7e0`.
  - Package before: e231f67, `3a9510fe…541f`.
- **Prerequisite:** `gmsaas doctor` exited 0 ("Authentication OK. Android SDK OK."). `instances list` before the start was empty.
- **Instance:** 30e5778b-ed10-43ff-aed1-fa7b30c1c2e9, named answers-device-b, recipe dba512d7-021a-4f18-8fe5-38d4548dbcfb, `--max-run-duration 180`.
  - `instances start` exited 0, and `instances get` showed ONLINE.
  - `adbconnect` gave localhost:36457.
  - `wm dismiss-keyguard` and `svc power stayon true` both exited 0.
- **Device:** Android 16 `google/cloud_arm/cloud_arm:16/BP2A.250605.031.A3/3812:user/release-keys`, 570x1230, 220 dpi, `min_futurity=+5s0ms`, uid 10120 (u0a120).
  - Not rooted: `adb root` answered "adbd cannot run as root because the device is not rooted", and there is no `su`.
  - The release package is not debuggable (`run-as` was refused). So **the channel of a PENDING alarm cannot be read.** `dumpsys alarm` shows only the PendingIntent. I read the channel on the posted record. A move of a pending alarm shows as a new alarm id under the same PendingIntentRecord.
- **e231f67 installed:** "Success", versionCode 1041.
  - Disclaimer accepted; the unit "Invented-ADB-Unit" (Sidewinder), 3 galvanic cells, no dates; checklist started in Metric.
  - "Allow notifications" from step 26, then ALLOW: POST_NOTIFICATIONS `granted=true`, USER_SET.
  - `appops set … SCHEDULE_EXACT_ALARM allow` exited 0.
  - Step 26 run once on the old package, to create its channel: moment 02:15:40.000, posted 02:15:40.006.
- **`adb install -r` of 4ee1902:** "Performing Streamed Install / Success", versionCode 1142. Both permissions were kept. Android removed the old records from the shade at the update.
- **Channels at the end of the run (`dumpsys notification`):**

| Channel id | Importance | Sound | Vibration | Usage | Created |
|---|---|---|---|---|---|
| `timer-end` | 4 | content://settings/system/notification_sound | true | USAGE_ALARM | by e231f67; unchanged by the update (case 10) |
| `timer-end-sound-only` | 4 | content://settings/system/notification_sound | false | USAGE_ALARM | at its first post (S1b) |
| `timer-end-vibration-only` | 4 | null | true | none (`mAudioAttributes=null`) | at its first post (S1c) |

  The two new channels later had their importance and sound changed on Android's channel screen in case 7.

## The ten cases of the settings (round 1c review, "FOR THE DEVICE TESTER")

- Offsets are from the moment of the end, in seconds; the device clock is in UTC.
- In every row, "ids" means child/summary alarm ids, and the PendingIntentRecord is unchanged unless the row says otherwise.
- "Removal" is the Removal history of u0a120 during the run.

| Run | Choice in force | What was done | Alarm ids before → after each opening or change | Removal | Posted, channel | Delay | Signs | Word |
|---|---|---|---|---|---|---|---|---|
| S1a | Sound and vibration | step 26; HOME and KEYCODE_SLEEP (Asleep) | d78c1e6/570d328, unchanged | none | 02:23:16.014 `timer-end` | +0.014 | sound and vibrate keys 26; vib ALARM; sound focus | AS EXPECTED |
| S1b | Sound only | the same | 2d94a90/3879d42, unchanged | none | 02:27:52.006 `timer-end-sound-only` | +0.006 | sound key 26; vibrate key null; no vibration; sound focus | AS EXPECTED |
| S1c | Vibration only | the same | b3fb83/1e10d39, unchanged | none | 02:30:01.005 `timer-end-vibration-only` | +0.005 | vibrate key 26; sound key null; vib usage NOTIFICATION; no sound focus | AS EXPECTED (vibration felt: his phone) |
| S2a | Vibration only → Sound only at −43.4 s | step 31 in front | child ba5781f → 4720e8f (same record 69b0135); summary b727679 unchanged | none | 02:33:44.014 `timer-end-sound-only` (summary stayed on vibration-only) | +0.014 | sound key 31; sound focus; no vibration | AS EXPECTED |
| S2b | Sound only → Vibration only at −7.7 s | step 26 | bf1f088/ad98e46, SAME | none | 02:35:34.004 `timer-end-sound-only` (the old channel) | +0.004 | sound key 26; sound focus | AS EXPECTED |
| S3a | Vibration only | swipe; opened −38.8; Accept −36.0 | c2d0fca/fab1458 → at the opening 438526b/e404261 → after Accept and +4 s: SAME | none | 02:37:26.004 vibration-only | +0.004 | vibrate key; vib NOTIFICATION | AS EXPECTED |
| S3b | Vibration only | force-stop; opened −38.9; Accept −36.0 | ea1f6f9/e6e2c9f → `pi_cancelled` ×2 at the force-stop → at the opening NEW pair c3c712a/c87adff (new records) → after Accept and +3.4 s: SAME | `pi_cancelled` ×2 only | 02:39:07.003 vibration-only | +0.003 | vibrate key; vib NOTIFICATION | AS EXPECTED |
| S3c | Vibration only | swipe; opened −11.4; Accept −8.4 | 7af527b/ab41a75 → e5671e5/c5e6d4f → SAME | none | 02:40:59.004 vibration-only | +0.004 | the same | AS EXPECTED |
| S3d | Vibration only | force-stop; opened −11.3; Accept −8.3 | bb43c43/f4facfd → `pi_cancelled` → 6aaaad2/bcf3207 (new records) → SAME | `pi_cancelled` ×2 only | 02:42:36.012 vibration-only | +0.012 | the same | AS EXPECTED |
| S3e | Sound only | swipe; opened −39.4 | b8064/b17e782 → 45bacbd/cf9a203 → SAME | none | 02:44:43.004 sound-only | +0.004 | sound key; sound focus; no vibration | AS EXPECTED |
| S3f | Sound only | force-stop; opened −38.9 | 33aae90/5496142 → `pi_cancelled` → 831f7f7/d0036b8 → SAME | `pi_cancelled` ×2 only | 02:46:19.004 sound-only | +0.004 | the same | AS EXPECTED |
| S3g | Sound only | swipe; opened −11.2; Accept −8.2 | 817135e/9aeb9e0 → f8495b6/f7f6e78 → SAME | none | 02:47:55.004 sound-only | +0.004 | the same | AS EXPECTED |
| S3h | Sound only | force-stop; opened −11.1; Accept −8.0 | 9220fcc/752b91e → `pi_cancelled` → 3a4bb4e/91fde05 → SAME | `pi_cancelled` ×2 only | 02:49:34.004 sound-only | +0.004 | the same | AS EXPECTED |
| S4a | Vibration only | swipe; opened −2.3; Accept +0.8 (a slow tap, after the post) | c4ff374/9997a86 SAME at the opening | none | 02:51:42.013 vibration-only | +0.013 | vibrate key; vib NOTIFICATION | AS EXPECTED; NOT the S3 path (the join came after the end) |
| S4a' | Vibration only | swipe; opened −2.86; Accept −1.83 (direct tap) | 5cce8e9/e75c80f SAME at the opening → at Accept `alarm_cancelled` ×2, new b489f38/d0c27aa (same records), delivery 02:53:27.18 | `alarm_cancelled` ×2 | 02:53:27.186 vibration-only | **+3.186** | vibrate key; vib NOTIFICATION | LATE (3.19 s; D111 limit); right channel |
| S4b | Vibration only | force-stop; opened −2.82; Accept −1.80 | `pi_cancelled` → at the opening a pair with new records, delivery +1.83 s late (the launch's receiver) → at Accept `alarm_cancelled` ×2, new 1ba4ddc/b3ea4ae, delivery 02:55:07.28 | `pi_cancelled` ×2; `alarm_cancelled` ×2 | 02:55:07.293 vibration-only | **+3.293** | the same | LATE (3.29 s; D111 limit); right channel |
| S5 | Vibration only | cold start: force-stop, opened 02:55:21.554, Accept, step 26 started 24 s later (the scroll) | d8c69f8/7353437 | none | 02:56:46.003 vibration-only | +0.003 | vibrate key; vib NOTIFICATION | AS EXPECTED (started 24 s after the opening, not "at once") |
| S6 | Vibration only | step 26; swipe; opened (start set it again: 83be7ac/16015fe); Stop at −16.5; Run again 02:57:54.290 | old pair `alarm_cancelled` ×2 at the Stop; new 83128e8/c8c4dda at 02:58:55 | `alarm_cancelled` ×2 at the Stop | nothing at the old end 02:58:05; 02:58:55.005 vibration-only | +0.005 | vibrate key; vib NOTIFICATION | AS EXPECTED (Run again 34 s after the opening) |
| S7 | Vibration only, then Sound only | Android's channel screen | — | — | — | — | see the list below | sound half AS EXPECTED; vibration half NOT POSSIBLE here |
| S8 | Sound only kept | swipe, then force-stop; Settings each time | — | — | — | — | Sound only checked; no "Applied now, but it could not be kept" line, both times | AS EXPECTED |
| S9 | Default (6 h), 1 h, Off | clock moved (see below) | — | — | — | — | the offer at 1 h; none at 65 min with 6 h; the offer at 6 h 06 min; none with Off | AS EXPECTED |
| S10 | — | update over e231f67 | — | — | — | — | the `timer-end` line is identical before and after, and after the first new posts | AS EXPECTED |

**S7, the silenced line:**
- Android 16 on this device shows NO "Vibration" switch on a channel screen (there is no vibrator). The vibration half of case 7 needs his phone.
- Vibration only in force, `timer-end-vibration-only` set to Silent (importance 2): the application showed no line. That is what the spec says.
- Then "Default" on that channel: importance 3 and a sound appeared (Results to read first, 6).
- Sound only in force, `timer-end-sound-only` set to Silent (importance 2): the line "The settings of Android have turned off the sound of these alerts. It is changed in the notification settings of Android." APPEARED. I looked at the picture: a grey box with a question-mark icon, full width, readable (runs/s7-silenced/snd-silent-settings.png).
- "Default" on that channel: importance 3, and the line was GONE.
- One slip of mine: a first tap of "Silent" landed on the vibration-only screen again, still in the Settings task. That channel was left at importance 2 with a sound. No later case used it.

**S9, the clock:**
- `adb shell settings put global auto_time 0` exited 0. Then `adb shell cmd alarm set-time <ms>` exited 0: +65 min, then +5 h more. No root was needed.
- The last change: step 31 ticked at 03:04:38.
- The offer read "This checklist was last changed 1 h ago or more. The earlier ticks stay as they are. The positive check can be done again." / "Go to the positive check" / "Not now". With 6 h it read "6 h ago or more".
- Set back: `settings put global auto_time 1` exited 0 and read back 1. 5 s later the device clock read 03:06:59 GMT, the same as the host's UTC. No alarm of the package was pending while the clock was moved.
- Pictures: redo-1h.png, redo-6h.png, redo-off.png. I looked at none of them; the screen texts above come from UI dumps.

After case 9 I set the settings back to "Sound and vibration" and "Default (6 h)".

## The five cases of K18 (default choice)

| Run | What was done | Alarm ids and removals | At the old or real end | Shade | Word |
|---|---|---|---|---|---|
| K1 (case 1) | 20 attempts failed (below). Attempt 21 (k1-L1-0.008): Stop of 31 tapped, `am force-stop` 8 ms later on the host | `alarm_cancelled` 03:44:15.875 (one alarm), then `pi_cancelled` 03:44:15.898. Opened: the start set again BOTH, child a06acbb and summary afd16ec, 2 min 55 s ahead: the stored entry had survived, so the alert was STALE. Accept: `alarm_cancelled` ×2 at 03:44:17.976/.978; nothing pending after | Screen "Held 0:04 of 3 min.". At 03:47:18 (old end 03:47:12): no record, no vibration, no sound | (force-stop clears the shade) | AS EXPECTED |
| K2 (case 2) | k1-L7: step 31 running; force-stop 03:22:26.887 (the kill came before the Stop's save); opened at −89.6 s | the start set 6966808/fa99587 at the exact moment; after Accept and 30 s later: SAME ids; no `alarm_cancelled` | 03:23:58.004, +0.004, `timer-end`, keys 31, vib ALARM, sound focus | — | AS EXPECTED |
| K3 (case 3) | step 26; force-stop 03:32:49; opened +5.9 s; Accept +6.8; HOME +7.7; front +8.0 | the launch set a pair with origWhen in the past, delivery 03:33:57.53; SAME ids after Accept and after the front; no `alarm_cancelled` | 03:33:57.546: **+10.546 s after the end**, once, `timer-end`, keys 26, vib ALARM, sound focus | HOME then front at 03:34:15: record still there | LATE (known limit of a force-stop), NOT MISSING, NOT CANCELLED |
| K4 (case 4) | 26 rang 03:54:55.016 (+0.016) and was left in the shade with its summary and 34's record. Then Stop of 31 and `am crash` 8 ms later: pid empty, `stopped=false`, 31's alarm still pending, shade unchanged | opened −38.6 s: 31 set again (c66c371) with the summary b1639d7; Accept: `alarm_cancelled` 03:55:49.259 (31 only); the summary left pending | Screen "Held 2:06 of 3 min.". At 03:56:27: no alert for 31; the summary alone posted again (03:56:27.004) with no vibration and no sound focus | 26, 34 and the summary still in the shade after Accept and after the old end | AS EXPECTED |
| K5 (case 5) | 34 running (end 03:52:50); Stop of 31 and force-stop 8 ms later (k5-L1, first attempt) | `alarm_cancelled` (one) and `pi_cancelled` ×2. Opened: 31, the summary and 34 set again. Accept: ONE `alarm_cancelled` (31); 34 kept SAME id 449fb0e; the summary moved under the same record | Screen 31 "Held 0:04 of 3 min.". Nothing at 31's old end 03:51:13. 34 posted 03:52:50.012, +0.012, once, keys 34, vib ALARM, sound focus | — | AS EXPECTED |

Runs k1-L2, L4, L5 and L6 also followed the K2 path. Each showed the same ids after Accept and no `alarm_cancelled`. The next force-stop removed their alarms, so only L7 was rung.

## Point 4: the real sequence in front, default choice, each left in the shade

The shade was cleared with "Clear all" (0 records). MainActivity stayed the topResumedActivity at each end.

- **R-26:** started 03:35:13.766, moment 03:36:14.000, posted 03:36:14.004 (+0.004).
  - `timer-end`, summary in `g:ccr-group:timer-end`; sound and vibrate keys 26.
  - Vib ALARM 03:36:14.908; alarm sound focus 03:36:14.222.
  - **ALERTED, on time.**
- **R-34 and R-31:** 34 started 03:38:26.938 (moment 03:43:27.000), 31 started 03:38:41.935 (moment 03:41:42.000). My scrolling reached 34 first, so both ran at once. The summary moved to the earliest moment.
- **R-31:** posted 03:41:42.010 (+0.010), with 26 still in the shade.
  - Keys 31; vib ALARM 03:41:42.914; sound focus 03:41:42.226.
  - **ALERTED, on time.**
- **R-34:** posted 03:43:27.003 (+0.003), with 31 and 26 still in the shade.
  - Keys 34; vib ALARM 03:43:27.909; sound focus 03:43:27.224; no SILENT, no Aggregate.
  - **ALERTED, on time.**
  - The picture of the shade, which I looked at (runs/p4-sequence/shade.png): "End of a timer / Step 34: 5 min reached." with the alerted bell, then 31 and 26 grouped below.
- After the sequence: no removal, and nothing of the package pending.

## NOT SOURCED, and what only his phone can show

- **The vibration felt** for "Sound and vibration" and "Vibration only". Every vibration entry here reads `ignored_unsupported`.
- **The sound heard.** Here only the USAGE_ALARM sound focus taken by systemui is recorded.
- **Usage NOTIFICATION:** what it means for the vibration of the vibration-only channel (silent mode, Do Not Disturb, the strength of notification vibration).
- **The vibration half of case 7.** There is no Vibration switch on this device's channel screen.
- **His phone's channel screen:** whether "Default" after "Silent" also gives importance 3 and a sound to "Vibration only" there.
- **The `min_futurity` of his phone.** It decides the lateness of S4a', S4b and K3.
- **When the one read of the kept choice answered** in each new process (S3 to S6). Android does not show it.
- **What a crash dialog would look like on his phone** after `am crash`. None was seen here.

## What could not be done, or was done differently

- **K18 case 1, the stale alert.** The Stop handler saves first, then cancels (lib/ui/run/parts/timed_step_part.dart:473-479), and the window between the two is a few milliseconds. My first 20 force-stop attempts each fell on one side:
  - either the app's cancel came first (`alarm_cancelled`), so nothing was stale;
  - or the kill came before the save, so the timer still ran (those runs are the K2 path).

  Attempt 21 hit the window, and so did the first K5 attempt. For K4, a force-stop cannot be used, because it also clears the package's shade. `am crash <package>` kills the process but keeps the alarms and the shade, like a swipe, and it hit the window at the first try.
- **Case 4 of the settings:** my first run (S4a) touched "Accept" after the end, because my tap went through a slow UI dump. I redid it with a direct tap (S4a', S4b).
- **Cases 5 and 6 of the settings:** "at once" and "right after" were 24 s and 34 s after the opening. That is the time to scroll the run to step 26. So these runs cannot show the window before the read answers.
- **The swipe variant of K18 case 1** was not tried: the app cannot be touched while it is shown in the recents.
- **Pictures:** I looked at the settings screen with the silenced line and at the shade of point 4. I did not look at the three redo-offer pictures. Other screens I read from UI dumps.
- **Evidence:** everything is in /home/arnaud/.claude/jobs/1e84495a/tmp/answers-device-b/ (25 MB):
  - results.md, the notes updated after every step;
  - runs/ with every dump: alarm, intents, notification, vibrator, audio;
  - bin/ with my helper scripts;
  - the logs 0-doctor.log, 0-list-before.log, 1-start.log, 1-adbconnect.log, 2-install-old.log, 2-install-new.log, 9-clock-*.log, 9-stop.log and 9-list-after.log;
  - instance.txt.

## The instance

Before the stop, no alarm of the package was pending. `gmsaas instances stop 30e5778b-ed10-43ff-aed1-fa7b30c1c2e9` exited 0 at 03:56:55Z. `gmsaas instances list` after the stop:
```
UUID    NAME    ADB SERIAL    STATE
------  ------  ------------  -------
```
answers-device-b is no longer listed. "demo-android-16" was not listed during this run, and I did not touch it.

## Questions for Arnaud
1. "Vibration only" vibrates with usage NOTIFICATION, while the two other choices vibrate with usage ALARM. Is a notification-class vibration acceptable for the end of a timer on your phone, for example in silent mode?
2. On Android's channel screen, "Silent" then "Default" gives "Vibration only" a sound and drops the importance to 3. Should the application warn about a sound on the "Vibration only" channel? Today it reads only the vibration for that choice.
