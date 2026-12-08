P0 alarm probe on one Android 16 device on Genymotion Cloud: device-tester report

The probe ran as an application (installed, then started with `am start`), so the fallback through `flutter run` was not needed. Every phase printed its `TIMER ALARM PROBE:` line within about 2 s of launch. Nothing was built, nothing was fixed, and no tracked file changed.

## Checkout
- Checkout: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7a297838-bd1-5`, branch `worktree-wf_7a297838-bd1-5`.
- `git rev-parse HEAD` gave `0272089a6a7c054e073bd0e20e0460a04ef0009b` before and after the run.
- `git status --short` was empty before and after.
- The run created no untracked path in the checkout. It used the prebuilt APKs in `build/timer-alarm-probe/`, which git ignores.

## Commands
- **Prerequisites:** `gmsaas doctor` exited 0 ("Authentication OK. Android SDK OK."). The SDK path is `/home/arnaud/Android/Sdk`, so the adb used was `/home/arnaud/Android/Sdk/platform-tools/adb`.
- **Existing instance:** `demo-android-16` (d2e32707-...) was already ONLINE and is not mine. I did not touch it.
- **Start:** `gmsaas --format compactjson instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb p0-alarm-20261207T232130-9bf1f8 --max-run-duration 60` exited 0 with state ONLINE.
  - Instance `b355b76c-ef31-492d-8c77-da14280b63cf`, created 2026-12-07T23:21:32Z.
  - Image: Android 16.0, API 36, arm64.
- **Connect:** `gmsaas instances get` showed ONLINE. `adbconnect` exited 0 and gave `localhost:36483`, and `adb devices` showed it as `device`.
- **Stop:** `gmsaas instances stop b355b76c-...` exited 0. The final `gmsaas instances list` was:
  ```
  UUID                                  NAME             ADB SERIAL    STATE
  d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       ONLINE
  ```
  None of mine is left.
- **Run id and devices file:** the run id is `p0-alarm-20261207T232130-9bf1f8`. The task named no file for the devices started, so I wrote it in the scratch folder: `/tmp/claude-1000/s/999080772659/scratchpad/trip-p0-device/devices.txt`.
- **Device settings I changed:**
  - `dumpsys deviceidle enabled` printed `0`: Doze was disabled on this image. I ran `dumpsys deviceidle enable` after the first locked run, then `disable` again at the end.
  - Before every later scenario I ran `deviceidle unforce` and `battery reset`.
- **Device facts:**
  - Time zone GMT.
  - `zen_mode` 0.
  - STREAM_ALARM: muted false, volume 6 of 7, device speaker.
  - `cmd vibrator_manager list` printed "No vibrator found".

All logs are in `/tmp/claude-1000/s/999080772659/scratchpad/trip-p0-device/`: `<label>.logcat.txt` (unfiltered logcat), `<label>.alarm.txt`, `<label>.notif-after.txt`, `*.vibrator*.txt` and `*.audio.txt`. The helper scripts `setup.sh` and `poll.sh` are there too.

## A finding that holds for every run: the scheduled time is cut to the whole second
- In every dump, `origWhen` ends in `000`. For example, asked epoch ms 1796685892283 gave `origWhen 1796685892000`.
- So an alarm fires up to 1 s **before** the asked millisecond. This is why some delays below are negative.
- "posted" is the best of these marks:
  - the logcat line `RingtonePlayer: playAsync` / `play uri=` in SystemUI, or `Heads up view appearing <key>`;
  - the poll's "seen at" time, which is the device time read before the `dumpsys` that matched, so it is ±1 s.

## (1) Exact allowed, screen on, application in the background
**exact-idle**
- Line: `asked epoch ms 1796685892283 (2026-12-07T23:24:52.283Z) ... exact alarms permitted true ... outcome scheduled, pending [2000909001 "Probe exact-idle"]`.
- Alarm dump: `RTC_WAKEUP ... origWhen=2026-12-07 23:24:52.000 window=0 exactAllowReason=permission ... flags=0x5`.
- Posting:
  - `RingtonePlayer playAsync` at 1796685892.219;
  - `Heads up view appearing 0|...|2000909001|null|10120` at 892.334;
  - poll seen at device ms 1796685892434.
- Delay about +0.05 s (heads-up minus asked). **Yes, within 2 s.**

**alarm-clock**
- Line: asked 1796686006923 (23:26:46.923Z), permitted true, outcome scheduled.
- Alarm dump: `origWhen=23:26:46.000 window=0 exactAllowReason=permission flags=0x3`, with an "Alarm clock:" entry.
- `Next alarm clock information: user:0 pendingSend:false time:1796686006000 = 2026-12-07 23:26:46.000`.
- It is also listed as "Next wake from idle".
- Posting: heads-up at 006.293; poll seen at 1796686006533.
- Delay about -0.6 s. **Yes, within 2 s.**

## (2) Screen locked, device idle
**Run 2a: exact-idle, Doze disabled on the image**
- `force-idle` printed "Unable to go deep idle; not enabled" and `get deep` printed ACTIVE.
- Power: `mWakefulness=Dozing`; window: `isKeyguardShowing=true`.
- Asked 1796686117041; `playAsync` at 117.216; seen 116.894. Delay about +0.2 s.
- This was not a real idle test, so I ran it again as 2b.

**Run 2b: exact-idle, after `deviceidle enable`**
- `force-idle` printed "Now forced in to deep idle mode".
- `get deep` printed IDLE and light printed OVERRIDE. Power: `mWakefulness=Asleep`.
- Alarm dump: `window=0 exactAllowReason=permission flags=0x5 ... device_idle=-617ms`.
- Asked 1796686231634 (23:30:31.634Z); `playAsync` at 231.218; seen 230.934.
- Delay about -0.4 s. **Yes, within 2 s.**
- `get deep` after the posting printed IDLE: polling did not end idle.

**Run 2c: alarm-clock**
- `force-idle` printed "Unable to go deep idle; stopped at INACTIVE" and `get deep` printed ACTIVE. Power: Asleep.
- Asked 1796686349876; `play uri` at 349.239; seen 349.149. Delay about -0.6 s.

**Run 2d: alarm-clock, run again**
- `force-idle` printed the same refusal twice.
- `dumpsys deviceidle` showed `mState=INACTIVE mLightState=INACTIVE`.
- Asked 1796687542316; `play uri` at 542.236; seen 542.530. Delay about -0.1 s.

**What I saw:** while an alarm-clock alarm 90 s ahead was pending, `force-idle` could not bring the device into deep idle in two attempts. With exact-idle it could.

## (3) After `am kill` from the background
**Run 3a: screen on**
- `pidof` printed 10528 before the kill and nothing after.
- `stopped=false` (from `dumpsys package`).
- The alarm was still in the dump: `origWhen=23:34:23.000 window=0 flags=0x5`.
- logcat:
  - `Killing 10528:... (adj 700): kill background` at 379.176;
  - `Start proc 11093:... for broadcast {.../com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver}` at 1796686463.013.
- Asked 1796686463254; seen 463.289. Delay about 0 s. **Yes, within 2 s.**

**Run 3b: also locked and in deep IDLE**
- `pidof` printed nothing; `stopped=false`.
- "Now forced in to deep idle mode", deep IDLE, Dozing.
- `Start proc 11909 for broadcast ...ScheduledNotificationReceiver` at 570.013; `play uri` at 570.423.
- Asked 1796686570127; seen 570.228. Delay about +0.1 to +0.3 s.
- After the posting, deep was still IDLE.

## (4) Exact refused
**exact-idle, appops deny**
- `appops get` printed `SCHEDULE_EXACT_ALARM: deny`.
- Line: `exact alarms permitted false ... outcome PlatformException code exact_alarms_not_permitted message "Exact alarms are not permitted" (nothing caught by the probe after it), pending in the plugin storage []`.
- `dumpsys alarm` showed 0 alarms of the package.
- Polled until 1796686859530, which is asked (680036) + 179.5 s: "not posted". The alarm count was still 0.

**alarm-clock, appops deny**
- The line was the same: permitted false, PlatformException `exact_alarms_not_permitted`, pending [].
- 0 alarms in the dump.
- I did not poll past its asked time. The package was uninstalled for the next scenario about 67 s before that time.

**exact-idle, appops left unset (fresh install)**
- `appops get` printed "No operations. Default mode: default".
- The line said `exact alarms permitted false`, PlatformException `exact_alarms_not_permitted`, pending [].
- 0 alarms in the dump.
- Polled until asked (998867) + about 30 s: not posted.

**Answer:** on Android 16, the default state after install refuses exact alarms. When refused, the plugin throws and registers nothing, and no notification came.

## (5) Inexact control (appops deny)
**Run 5a: screen on, in the background**
- Line: permitted false, outcome scheduled.
- Alarm dump: `origWhen=23:45:56.000 window=+1m6s735ms flags=0x20`, `maxWhenElapsed=+2m34s926ms`.
- Asked 1796687156984; seen 1796687223173. Delay **+66.2 s**.

**Run 5b: locked, forced deep IDLE**
- Asked 1796687352433; `window=+1m7s148ms`.
- Seen 1796687419829. Delay **+67.4 s**.
- Deep was still IDLE after the posting.

## (6) Sound and vibration of the channel
**The channel**
`NotificationChannel{mId='probe-timer-end', mImportance=4, mSound=content://settings/system/notification_sound, mVibrationPattern=null, mVibrationEnabled=true, mBypassDnd=false, mLockscreenVisibility=-1000, mAudioAttributes=AudioAttributes: usage=USAGE_ALARM ... flags=0x800}`

**The record**
`importance=4 ... Notification(channel=probe-timer-end vibrate=null sound=null defaults=0 flags=AUTO_CANCEL category=alarm vis=PRIVATE)`
Its "Notification attention state" shows `mSoundNotificationKey` and `mVibrateNotificationKey` set to this key, so the notification alerted.

**Sound, every posting including locked and deep idle (2b)**
- SystemUI `RingtonePlayer: play uri=content://settings/system/notification_sound`.
- `requestAudioFocus() ... AA=USAGE_ALARM`.
- "notification will be delayed by 700ms".
- `dumpsys audio`:
  - `23:30:31:223 player piid:119 new AudioAttributes: usage=USAGE_ALARM`;
  - `23:30:31:934 event:started`, on device id 2 (speaker);
  - `23:30:33:909 event:stopped`.
  So it played once for about 2 s and did not loop.

**Vibration**
- A vibration was requested at every posting, about 0.9 s after it:
  `effect | ignored_unsupported | usage: ALARM | audioUsage=USAGE_ALARM | reason: Notification (io.github.arnauddupuis.universalccrchecklist ...) (Delayed) | played: [0ms(0), 350ms(1.0), 250ms(0), 350ms(1.0)]`.
- This includes 23:30:31.920 in deep idle and 23:36:11.123 after the kill and idle.
- It was not performed: the image has no vibrator.

## Table

| Mode | State of the phone | Exact alarms | Delay (s), posted minus asked | Sound | Vibration |
|---|---|---|---|---|---|
| exactAllowWhileIdle | screen on, background | allowed | +0.05 | notification_sound, USAGE_ALARM, played | requested, no vibrator |
| alarmClock | screen on, background | allowed | -0.6 | played | requested, no vibrator |
| exactAllowWhileIdle | locked, Doze disabled on the image (deep ACTIVE) | allowed | +0.2 | played | requested, no vibrator |
| exactAllowWhileIdle | locked, Asleep, deep IDLE forced | allowed | -0.4 | USAGE_ALARM player started, about 2 s | requested, no vibrator |
| alarmClock | locked, Asleep, deep idle refused (INACTIVE), 2 runs | allowed | -0.6 / -0.1 | played | requested, no vibrator |
| exactAllowWhileIdle | after `am kill`, screen on | allowed | about 0 | played (not dumped separately) | not dumped |
| exactAllowWhileIdle | after `am kill`, locked, deep IDLE | allowed | +0.1 to +0.3 | played | requested, no vibrator |
| exactAllowWhileIdle | background | denied | never: exception, nothing scheduled, nothing by +179.5 s | none | none |
| alarmClock | background | denied | never: exception, nothing scheduled (not polled past the asked time) | none | none |
| exactAllowWhileIdle | background, fresh install, appops unset | refused by default | never: exception, nothing by +30 s | none | none |
| inexactAllowWhileIdle | screen on, background | denied (not needed) | +66.2 (window 66.7 s) | not checked | not checked |
| inexactAllowWhileIdle | locked, Asleep, deep IDLE forced | denied (not needed) | +67.4 (window 67.1 s) | not checked | not checked |

## Status phase
Run after scenario 2d, with `install -r status.apk`:
`TIMER ALARM PROBE: phase status, now epoch ms 1796687571422, exact alarms permitted true, notifications permitted true, pending in the plugin storage [], in the shade []`

The alarm-clock notification posted at 542 was no longer in the shade after the package replace. I did not check the shade just before the replace.

## What I could not observe
- **Real vibration:** the image has no vibrator ("No vibrator found"). Only the request is visible, with the status `ignored_unsupported`.
- **Real sound:** this is a cloud device, so I heard nothing. The evidence is the USAGE_ALARM player starting and stopping in `dumpsys audio`, on the speaker device.
- **Natural Doze:** all idle states were forced with `force-idle` after `battery unplug`, and Doze is disabled by default on this image. I did not test long natural idle, maintenance windows or a real-hardware OEM.
- **Deep idle with alarm-clock:** I could not get it. `force-idle` refused twice ("stopped at INACTIVE") while the alarm clock was pending.
- **A swipe from recents and a reboot:** not tested. Only `am kill` was, as the report asks.
- **The alarm-clock deny case:** not polled past its asked time.
- **The inexact case:** each state was run only once.
- **Precision:** the timings are ±1 s, from the poll interval.

## Questions for Arnaud
None.
