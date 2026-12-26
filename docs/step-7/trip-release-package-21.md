<!-- Saved by the main session on 2026-12-25 from the report file of the device-tester (Agent tool), whole. Package: universal-ccr-checklist-trip-2f31212.apk, sha256 f73b3d01a89e0cd672a8d866f04806e840debdb355fbcf226c033b9cc4867c4e, versionCode 1350; anything wrong: False; the instance had a cap of 60 minutes: the cases under "What I could not do" were not run. -->

# Device run of the package 2f31212 (versionCode 1350): the upgrade, a past checklist typed by hand, the fields, the record of an aborted checklist

Package: /home/arnaud/.claude/jobs/1e84495a/tmp/r25-package/universal-ccr-checklist-trip-2f31212.apk. Its sha256 was checked before anything else: f73b3d01a89e0cd672a8d866f04806e840debdb355fbcf226c033b9cc4867c4e, as expected. The old package build/trip/universal-ccr-checklist-trip-0a799b3.apk has sha256 0e6c1315114b678cc7be87152f7918923a5580c6ad6eebab9d68eea12b49f670, the same as report 20. The packages in build/trip/ were not changed.

I judged no diving content and no wording. I connected to no phone. I changed no code and no tracked file, and I did not call the advisor tool. The cloud device has no vibrator and no sound I can hear, and it draws no on-screen keyboard. The device clock is UTC. The run took place on 2026-12-26, from about 02:03 to 02:59 UTC, so "today" on the device is 2026-12-26.

## Results to read first

**Anything wrong: NO.** Every case I could run behaved as the reports and decisions say. Several cases could NOT be run, because the instance had the default cap of 60 minutes (see "What I could not do").

Points to read, which are not faults:
1. **The final confirmation never shows the two closing lines, in any case I ran.** That holds for the past checklist (2a), for the date moved and brought back (2b) and for the time-only change (2c). In each case I read the whole final confirmation in 8 dumps and searched for "Always": 0 hits. The lines appear only on the "Checklist completed" screen: present for 2b and 2c, absent for 2a. I do not know if the final confirmation is meant to show them for an ordinary checklist. A "Critical warning" (the invented old cell) was present on every run.
2. **No reminder list was shown after any completion**, whether ordinary or typed. "Done" leads back to the unit screen. The Sidewinder run screen shows its reminders in place, as steps 35 and 36 ("Reminder: ..."), and "Checklists of the application" lists only "Predive Checklist". So I could not see "a reminder list that follows the checklist" in either case.
3. **After `install -r`, the disclaimer was shown once** (u10). Under 0a799b3 I had accepted it with "Do not show anymore" UNTICKED, so this is expected.
4. **An edit inside the decimals drops the last digit** (round D, S6). The cursor was put before the "3" of 10.23 and "5" was typed: the field became 10.25 and the 3 was lost.
5. **The paste was made with the application's own text toolbar**, not with Gboard or a notes application: there is no on-screen keyboard. "-13.00" was typed in the name field of the run, then "Select all" and "Copy". In the empty millivolt field, a long press showed "Paste".
6. **The instance cap.** My task gave no run duration, so I used the skill's default of 60 minutes (`--max-run-duration 60`) and did not raise it. The reports before used 150.

## The invented values

All INVENTED by me:
- **Unit:** "Invented-U21-Unit-A", a Sidewinder with 3 galvanic cells.
- **Installation dates of the cells:** cell 1 2025-10-01 (chosen old, to raise an age warning), cell 2 2026-11-02, cell 3 2026-11-03. No manufacture dates.
- **Locations:** "Invented-U21-Reef-A" to "Invented-U21-Reef-E". Planned depth "21" on run A.
- **Millivolts:** 10.5 and 10.6 (run A); 10.2399, " 10.2", "52 mV", "-13.00", "-" then "9", 10.4 (run B); 10.7 (run C).
- **Abort reasons:** "Invented-reason-U21-abort-timer-running" and "Invented-reason-U21-abort-after-stop".
- **The value 10 typed by my script into every empty required field** of runs A, B and E, so that they could be completed (percentages, pressures, hours, voltage, weight, CNS, surface interval 10 h 10 min, the "Actual" millivolts of step 30, and so on). It is not a reading. It raised warnings such as "Cell 3: Warning: Below 9.5 mV." I judge none of them.
- **The answer "passed"** was given to the steps that have no field, by touching their box.
- **Calendar dates:** 2026-12-24 (an earlier day) and 2026-12-26 (today). Time 02:48 changed to 02:40 on run E.

## The device

- **Before the start:** `gmsaas doctor` exited 0, "Authentication OK. Android SDK OK.". `gmsaas instances list` was empty. "demo-android-16" was never listed during the run, and I did not touch it.
- **The start:** `gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package-21 --max-run-duration 60` exited 0 and gave UUID df3603a7-9d12-40b9-a309-e0a29333d276. `instances get` showed it ONLINE. `adbconnect` gave localhost:38929, listed as `device`.
- **The adb used:** /home/arnaud/Android/Sdk/platform-tools/adb, the SDK path of gmsaas.
- **Set-up:** `wm dismiss-keyguard` and `svc power stayon true`. Notifications were allowed with `pm grant ... POST_NOTIFICATIONS`, and exact alarms with `appops set ... SCHEDULE_EXACT_ALARM allow`.
- **Screen:** 570x1230. 200% is font_scale 2.0; it was set back to 1.0.
- **Typing:** `adb shell input text` and key events, which arrive one key at a time.

## Part 1: the upgrade from 0a799b3

1. **Install of 0a799b3:** `adb install` gave "Performing Streamed Install / Success", versionCode 1239. Its disclaimer has four sentences (u00); I accepted it with the box unticked.
2. **Set-up under 0a799b3:**
   - The unit and its 3 cells (u01). Cell 1 shows "Warning: Age limit reached: 12 months from its installation.".
   - The settings: "Vibration only" for the end of a timer, and the delay "3 h", chosen from the list "Default (6 h)", 1 h ... (u02). Metric.
   - A checklist started at 02:07, dated 2026-12-26. Location, depth 21, steps 1 and 2 passed, step 4 cell 1 = 10.5 and cell 2 = 10.6 (u03; "/ .21: 50.00 mV" and "50.47 mV").
   - The home screen: "Checklist in progress: Predive Checklist, Invented-U21-Unit-A, 2026-12-26" (u04).
3. **The new package over it:** `adb install -r` of 2f31212 gave "Performing Streamed Install / **Success**", and `dumpsys package` read versionCode=1350.
   - When opened, the disclaimer (u10). Ticked and accepted.
   - **The run was kept** (u11): "2 of 34 steps answered", cell 1 10.5, cell 2 10.6.
   - The home screen shows the same "Checklist in progress" line, the unit and the 3 cells with the same warning and info (u12).
   - **The settings:** "Vibration only" is still chosen and the delay reads "**Delay / 3 h**" (u13).
   - **The list of the delay at 100%:** "Default (6 h)", 1 h to 24 h, then "Off: the offer never appears", with 3 h highlighted (u14-01, u14-02).
   - **At 200%:** "Delay / 3 h" (u15), and the same list with 3 h highlighted, down to "24 h" and "Off..." (u16-01, u16-02).
   - **As expected.**
4. **The list at the moment the settings open:** I tried to catch it by touching Settings, flinging to the end and touching the list, all in one `adb shell` call. The flings did not reach the end before the touch, so the list was not opened then. Each time I saw the settings, they had already loaded, with "3 h" shown. **The early state (only the default and off) was NOT seen.**
5. **The upgrade from e231f67** was NOT done (no time left).

## Part 2: a past checklist typed by hand

- **(a) Run A** (the one carried over the upgrade, started 2026-12-26 02:07).
  - The calendar opened with "Today" on Dec 26 (p2a-01). I picked Dec 24 and pressed OK, and the date field read 2026-12-24 (p2a-02).
  - My script then answered the rest: steps passed, 10 in each empty required field. Optional steps 7, 8, 9, 14, 15 and 34 stayed skipped; the step 34 timer was not run.
  - **The final confirmation:** "Critical warning: This checklist has a critical warning.", warnings to be recorded, skipped steps, "Aborted / Do not dive" and "Are you certain..." (p2a-03-01, -end). **No "Always perform a bubble check." and no "Always know your PO2!"** (0 hits in 8 dumps).
  - **The completed screen:** "Checklist completed" with "Done" only (p2a-04-01). **As expected.**
  - **Reminder list:** none shown after "Done", which goes to the unit screen (p2a-05). See point 2.
  - **History:** "2026-12-24 02:07 / Predive Checklist / Completed / Critical warning: recorded on this checklist." (p2a-06). **The run is at its date: as expected.**
- **(b) Run B**, started 02:27.
  - In the calendar I picked Dec 24 and pressed OK: 2026-12-24 (p2b-01, p2b-02). Then I picked Dec 26 (today) and pressed OK: 2026-12-26 (p2b-03, p2b-04).
  - Completed as in (a). The final confirmation had no closing lines (p2b-05-01, -end; see point 1).
  - **The completed screen: "Always perform a bubble check." and "Always know your PO2!", then "Done"** (p2b-06). **As expected.**
- **(c) Run E**, started 02:48, with its date never touched.
  - Only its TIME was changed: the last digit was deleted and "0" typed, giving 02:40 (p2c-01).
  - Completed: **the completed screen shows the two lines** (p2c-02). **As expected.**
  - Run D (started 02:46) and run C (02:40) were aborted, not completed, so no checklist was completed with nothing touched at all. The time-only case covers (c) in part.
- **(d) A date typed digit by digit:** NOT done (no time left).
- **(e) Time zone or clock moved:** NOT done (no time left). The clock and the time zone of the device were never changed.

## Part 3: the fields (run B, step 4, millivolts in air)

- **(a)** In cell 1 I typed "1","0",".","2","3","9","9" key by key.
  - The field shows **10.23** with "/ .21: 48.71 mV" (p3a-01). After leaving the field: 10.23, with **no line** under it (p3a-02).
  - After the edit of (d) the field held 10.25. When the checklist was opened again from the unit screen, it showed **10.25**, stored ("/ .21: 48.80 mV") (p3a-04). **As expected.**
- **(b)** In cell 2: a space key, then "10.2". The raw text in the UI dump is `" 10.2"`.
  - After leaving the field: "Required" and "**Not a number yet: kept as typed, and counted as missing.**", with "/ .21:" empty (p3b-01).
  - In cell 3: "52", space, "mV". The field kept "52 mV" with the same line (p3b-02). **As expected.**
- **(c) The paste:** "-13.00" was put in the clipboard as in point 5, then pasted with the toolbar's "Paste" into the empty cell 2.
  - The field shows "**-13.00**" (p3c-01). After leaving it: "Required" and "Not a number yet: kept as typed, and counted as missing.", with "/ .21:" empty, so nothing is stored (p3c-02).
  - Opened again: still "-13.00", "/ .21: empty" (p3a-03). **As expected.**
  - **The minus typed key by key** in the empty cell 3, both with KEYCODE_MINUS and with `input text "-"`: nothing appears (p3c-03). Then "9": the field shows **9** and stores it ("/ .21: 42.85 mV" when opened again) (p3c-04, p3a-03). **As expected.**
  - Not done: Gboard's clipboard suggestion, and the minus over a selection (no on-screen keyboard).
- **(d)** In cell 1 holding 10.23, I put the cursor before the "3" and typed "5": the field shows **10.25** (p3d-01). So the 3 was dropped and the field never showed more than 2 decimals. Then at the end I typed "7": still 10.25. The cursor stayed usable. **As round D says (S6).**

## Part 4: the record of an aborted checklist

- **(a) and (b) together, run C** (started 02:40).
  - Only cell 2 got a reading (10.7). Cells 1 and 3 have none, and cell 1 is the invented old cell.
  - The step 26 timer (60 s) was started at 02:41:02.2 (p4b-01). I opened the menu, chose "Abort / Do not dive", typed the reason and confirmed at 02:41:28.7, while the timer ran.
  - **History:** "2026-12-26 02:40 / Predive Checklist / Aborted / Do not dive / 2 warnings recorded" (p4-01).
  - **The record:**
    - "Aborted / Do not dive" and "Reason given for the abort: Invented-reason-U21-abort-timer-running" (p4ab-02-01).
    - Step 3 reads "Cell 1: 14 months, installed on 2025-10-01", then "**Warning: Age limit reached.**", then cells 2 and 3 with no line (p4ab-02-02).
    - In step 4, cell 1 has nothing entered, and cell 2 reads "MV: 10.7 mV", "/ .21: 50.95 mV" with its info line once.
    - **Step 26: "Held 0:26 of 60 s." and NO "The test was stopped before its duration."** (p4ab-02-03, p4b-03). The 26 s match the 26.5 s between the touch and the confirm.
  - **As expected.**
- **(c) Run D** (started 02:46).
  - The step 26 timer was started at 02:47:03 and stopped with its Stop button at 02:47:19. The run screen showed "Held 0:16 of 60 s." and "Critical warning: The test was stopped before its duration." (p4c-01).
  - Then I aborted with the invented reason.
  - **History:** "2026-12-26 02:46 / Predive Checklist / Aborted / Do not dive / Critical warning: recorded on this checklist." (p4c-02).
  - **The record, step 26:** "Held 0:16 of 60 s." and "**Critical warning: The test was stopped before its duration.**" (p4c-03). **As expected.**
- Not done: the R46 timer, the race of U1 (Stop then abort at once), and the abort from the final confirmation.

## Part 5: what must not have moved

- **The complete button with a timer running** (run E, step 26 started at 02:48:50.05). The dialog reads "A timer is running", "Step 26: Perform negative check on air (should hold .18/.19)", "A test stopped before its duration is recorded as stopped.", "Stop the timer and continue" and "Back to the checklist" (p5-01). I chose "Back to the checklist". **As before.**
- **A timer that ends with the application in the background and the screen locked:**
  - Home, then KEYCODE_SLEEP at 02:49:06.4. `dumpsys alarm` showed two RTC_WAKEUP alarms of the package with origWhen 2026-12-26 02:49:50.000.
  - At 02:50:03, `dumpsys power` read `mWakefulness=Asleep`, and `dumpsys notification --noredact` showed (logs/p5-notification.txt):
    - the child id 2000100026, `when=1798253390006`, that is **02:49:50.006 (+0.006 s)**, channel `timer-end-vibration-only`, category alarm, title "End of a timer", text "Step 26: 60 s reached.";
    - the summary id 2147483647, `when=1798253390013` (+0.013 s), the same channel, GROUP_SUMMARY.
  - **POSTED, ON TIME, on the vibration-only channel, which matches the setting "Vibration only" carried over from 0a799b3.** No vibration can be felt on this device.
- **The home screen:** "Checklist in progress: ...", and the unit card with "Draft, not validated: do not use it for a dive" (p5-02, u12). **As before.**
- **About:** "Universal CCR Checklist", "Application version 1.0.0", "Copyright 2026 Arnaud Dupuis", "Licensed under the Apache License, Version 2.0" and the four sentences of the disclaimer (p5-03). **As before.**
- **200%:** only the settings and the list of the delay were seen at 200% (u15, u16).

## logcat

The whole logcat is in logs/logcat-all.txt (44288 lines, 02:04 to 02:58:46); the lines of the application's processes (pids 5832 under 0a799b3, 8004 under 2f31212) are in logs/logcat-app.txt.
- No FATAL EXCEPTION, no "E flutter", no ANR, no unhandled exception.
- The only E lines of the application are those of the system at each start (ashmem, HWUI wide gamut, jdwp, vulkan.vbox86.so).
- **No error or crash of the application.**

## The pictures

**Folder:** /home/arnaud/.claude/jobs/1e84495a/tmp/dt-package-21/pictures/, 53 PNG files. The text is English at 100% unless marked 200%.

| File | What it shows |
|---|---|
| u00-old-disclaimer | 0a799b3: its disclaimer (four sentences) |
| u01-old-unit-cells | 0a799b3: the unit with its 3 cells, cell 1 age warning |
| u02-old-settings-3h-vibration | 0a799b3: settings, "Vibration only", "Delay / 3 h" |
| u03-old-run-in-progress | 0a799b3: run A, step 4, cells 10.5 and 10.6 |
| u04-old-home-in-progress | 0a799b3: home, "Checklist in progress" |
| u10-new-disclaimer-after-upgrade | 2f31212 after install -r: the disclaimer |
| u11-new-after-upgrade | 2f31212: run A kept, 2 of 34, 10.5 |
| u12-new-home-kept | 2f31212: home, run in progress, unit and cells kept |
| u13-new-settings-end-100 | 2f31212: "Vibration only", "Delay / 3 h" |
| u14-new-delay-list-100-01, -02 | the list of the delay: default, 1 h to 24 h, off; 3 h highlighted |
| u15-new-settings-delay-200 | 200%: "Delay / 3 h" |
| u16-new-delay-list-200-01, -02 | 200%: the list, 3 h highlighted, to 24 h and off |
| p2a-01-calendar | calendar, today Dec 26 |
| p2a-02-date-earlier | run A dated 2026-12-24 |
| p2a-03-final-confirmation-01, -end | the final confirmation of the past checklist: no closing lines |
| p2a-04-completed-01 | "Checklist completed", "Done" only |
| p2a-05-after-done | the unit screen after Done (no reminder list) |
| p2a-06-history | history: 2026-12-24 02:07, Completed |
| p2b-01-calendar-earlier, p2b-02-date-earlier | run B moved to 2026-12-24 |
| p2b-03-calendar-today, p2b-04-date-back-today | brought back to 2026-12-26 |
| p2b-05-final-confirmation-01, -end | the final confirmation of run B |
| p2b-06-completed | the two closing lines and Done |
| p2c-01-time-only-changed | run E, time 02:40, date untouched |
| p2c-02-completed | the two closing lines and Done |
| p3a-01-typing-10.2399 | 10.2399 typed: the field shows 10.23 |
| p3a-02-after-leaving | 10.23 kept, no line |
| p3a-03-reopened-cells | reopened: cell 2 "-13.00" not stored, cell 3 "9" stored |
| p3a-04-reopened-cell1-cell2 | reopened: cell 1 10.25 (after the edit of d), cell 2 -13.00 |
| p3b-01-space-10.2-refused | " 10.2" with "Not a number yet..." |
| p3b-02-52-mV-refused | "52 mV" with "Not a number yet..." |
| p3c-01-pasted-minus-13.00-focused | "-13.00" pasted, field focused |
| p3c-02-pasted-minus-left | "-13.00" kept, its line, nothing stored |
| p3c-03-minus-typed-empty | minus typed: nothing shows |
| p3c-04-minus-then-9 | then 9: "9" |
| p3d-01-edit-inside-decimals | "5" typed before the 3 of 10.23: 10.25 |
| p4-01-history-after-abort-1 | history: run C aborted, "2 warnings recorded" |
| p4ab-02-record-01 | record of run C: aborted, the reason |
| p4ab-02-record-02 | record: step 3, cell 1 "Warning: Age limit reached."; step 4 cell 2 10.7 mV |
| p4ab-02-record-03 | record: steps 22 to 26 |
| p4b-01-timer-running | run C: step 26 timer running |
| p4b-03-record-step26 | record: "Held 0:26 of 60 s.", no warning |
| p4c-01-timer-stopped | run D: timer stopped by its button, held 0:16 and the warning |
| p4c-02-history | history: run D "Critical warning: recorded on this checklist." |
| p4c-03-record-step26 | record of run D: held 0:16 and the critical warning |
| p5-01-complete-with-timer-running | the dialog "A timer is running" |
| p5-02-home | home after the lock, run E in progress |
| p5-03-about | About |

## What I could not do, and why

All of these were cut by the 60-minute cap of the instance, which is the skill's default and which I did not raise:
- The upgrade from e231f67.
- 2(d), a date typed digit by digit, with what the field shows on the way.
- 2(e), the time zone or clock moved.
- The round J cases at midnight and from a unit after midnight.
- Part 4: the R46 timer, the race of U1 (Stop, then abort at once) and the abort from the final confirmation.
- Part 5: the screens at 200% beyond the settings.

Also not done:
- **The list of the delay before the settings have loaded:** not caught (Part 1, item 4).
- **Gboard paste, the minus over a selection, a comma keyboard:** the device draws no on-screen keyboard. The paste was made with the application's toolbar.
- **A run completed with nothing at all touched:** not done; the time-only change was done.
- **What only a phone can show:** vibration felt and sound heard.

## The runs left on the device

Run A and run B are completed, run C and run D aborted, and run E completed. Nothing was left in progress. The device was then stopped.

## The instance

- `gmsaas instances stop df3603a7-9d12-40b9-a309-e0a29333d276`: exit 0, at about 02:59 UTC.
- `gmsaas instances list` after the stop:
```
UUID    NAME    ADB SERIAL    STATE
------  ------  ------------  -------
```
- trip-dt-package-21 is no longer listed. "demo-android-16" was never listed and was not touched.

## Files

- **Scratch:** /home/arnaud/.claude/jobs/1e84495a/tmp/dt-package-21/:
  - report.md and pictures/;
  - logs/: start, install logs, stop, list-after, the p5 notification dump, logcat-all.txt and logcat-app.txt, the drive logs;
  - bin/: my helper scripts (small);
  - instance.txt and serial.txt.
- The UI dumps were deleted.

## Questions for Arnaud

none

---

<!-- THE SECOND PASS, saved by the main session on 2026-12-25 from the report file of the same device-tester, whole: the cases the first pass could not run in its 60 minutes. Instance trip-dt-package-21b, limit 150 minutes; anything wrong: False. -->

# Second pass: Second device pass on package 2f31212 (versionCode 1350): upgrade from e231f67, dates typed digit by digit, clock and time zone, timed steps, delay list, 200%

Package: /home/arnaud/.claude/jobs/1e84495a/tmp/r25-package/universal-ccr-checklist-trip-2f31212.apk, sha256 f73b3d01a89e0cd672a8d866f04806e840debdb355fbcf226c033b9cc4867c4e (checked again). Old package build/trip/universal-ccr-checklist-trip-e231f67.apk: sha256 3a9510fe75af70b172af22f2e8663d2f7df28cfd12b06896d7ffab290d36541f, the same as report 20. The packages in build/trip/ were not changed.

I judged no diving content and no wording. I connected to no phone, changed no code and no tracked file, and did not call the advisor tool. The cloud device has no vibrator, no sound I can hear and no on-screen keyboard; text was typed with `adb shell input text` and key events, one key at a time. The device ran in UTC (GMT) except where case 3 says otherwise. The pass ran on 2026-12-26, from about 03:03 to 04:11 UTC (host clock), so "today" on the device was 2026-12-26. Every case asked for was run, so none was cut.

## Results to read first

**Anything wrong: NO.** No fault of the application was found against the decisions and the round reports.

One result differs from the expectation in the brief:
- **The abort from the final confirmation with a timer running records the warning.** Expected by the brief: the time held, and NO warning. Seen: "Held 0:17 of 60 s." AND "Critical warning: The test was stopped before its duration." (b4c-03).
  - The final confirmation cannot be reached while a timer runs. Its button first shows "A timer is running", offering only "Stop the timer and continue" or "Back to the checklist" (b4c-01). So the timer is always stopped by the diver before the abort.
  - The round E report, "FOR THE DEVICE TESTER", point 4, describes this exact path and expects the critical warning ("unchanged on purpose: his answer named the abort only"). By the round report this is as built; by the brief it is not.

Points to read, not faults:
1. **After a time zone move to the WEST, the run shows "This date is after today."** under its date (b3b-01). The run was dated 2026-12-26 and the local day became 2026-12-25. It was still completed, and showed the two lines.
2. **After the clock was set back** (from 2026-12-27 00:00 to the real 2026-12-26), the run started after midnight shows the same kind of line under 2026-12-27 (b3c-03). I cancelled that run.
3. **No jump-back** of the date text was seen while typing digit by digit (case 2a): every dump showed the text just typed.

## The invented values

All INVENTED by me:
- **Unit:** "Invented-U21b-Unit-Old" (Sidewinder, 3 galvanic cells). Its installation dates are 2026-11-01, 2026-11-02 and 2026-11-03, with no manufacture dates.
- **Locations:** "Invented-U21b-Old-Reef", "Invented-U21b-Reef-2b", "-2c", "-2d", "-3b-west", "-3a-east", "-4a", "-4c".
- **Millivolts:** 10.8 for cell 2 under e231f67.
- **The value 10 typed by my script into every empty required field** of the completed runs. It is not a reading. It raised warnings, for example "Critical warning: Below 35 mV."; I judge none of them.
- **"Passed"** was given to the steps without a field.
- **Abort reasons:** "Invented-reason-U21b-stop-then-abort" and "Invented-reason-U21b-abort-from-final".
- **Dates and times typed:** 2026-12-01, 2026-12-24, 2026-12-25 and the refused "2026-12-2". Times 03:40 and 20:35.
- **Device clocks set by me:** 2026-12-26 20:30:00 UTC and 2026-12-26 23:59:20 UTC.

## The device

- **Before the start:** `gmsaas doctor` exited 0, "Authentication OK. Android SDK OK.". `gmsaas instances list` was empty.
- **The start:** `gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package-21b --max-run-duration 150` exited 0, UUID ea65e8c6-db49-4361-b75c-071bd8938dce.
- **Verified:** `instances get` showed it ONLINE. `adbconnect` gave localhost:43801, listed as `device`.
- **Set-up:** `wm dismiss-keyguard`, `svc power stayon true`, `pm grant ... POST_NOTIFICATIONS` and `appops set ... SCHEDULE_EXACT_ALARM allow`.
- **adb:** /home/arnaud/Android/Sdk/platform-tools/adb.
- "demo-android-16" was never listed and not touched.

## Case 1: the upgrade from e231f67

1. **Install of e231f67:** `adb install` gave "Performing Streamed Install / Success", versionCode 1041.
2. **Set-up under e231f67:**
   - The disclaimer has its one sentence (b1-00). Ticked and accepted.
   - The unit and its 3 cells (b1-01).
   - A checklist, with Metric chosen in its first-time dialog, started at 03:05 and dated 2026-12-26. Location typed; steps 1, 2 and 3 passed; cell 2 = 10.8 (b1-02).
   - The unit screen: "A checklist is in progress on this unit: Predive Checklist, 2026-12-26." (b1-03).
3. **2f31212 over it:** `adb install -r` gave "Performing Streamed Install / **Success**", versionCode=1350.
   - When opened: the four-sentence disclaimer (b1-10). Ticked and accepted.
   - **The run was kept:** "3 of 34 steps answered", cell 2 10.8 (b1-11). Date 2026-12-26, time 03:05, the location (b1-12). Steps 1 to 3 "Passed" (b1-13).
   - **Home:** "Checklist in progress: Predive Checklist, Invented-U21b-Unit-Old, 2026-12-26", with the unit and its 3 cells (b1-14).
   - **Settings:** "Delay / **Default (6 h)**" (b1-15).
   - **As expected.**
   - The kept run still shows the e231f67 wording of step 4 ("fill in column 1 and 2"), from its frozen copy. New runs read "column 1". I judge nothing.

## Case 2: a date typed digit by digit (run started 2026-12-26)

**(a) Through an earlier day, ending on today** (the run carried over the upgrade). The sequence and what the field read at each step, from a dump after each key:

| Key | The date field read |
|---|---|
| (start) | "2026-12-26" |
| DEL | "2026-12-2" |
| DEL | "2026-12-" |
| 0 | "2026-12-0" |
| 1 | **"2026-12-01"**, an earlier valid date (b2a-01) |
| DEL | "2026-12-0" |
| DEL | "2026-12-" |
| 2 | "2026-12-2" |
| 6 | "2026-12-26" |
| field left (touch on the location) | "2026-12-26" (b2a-02) |

- No jump-back was seen.
- Completed: **"Always perform a bubble check." and "Always know your PO2!" are shown** (b2a-03). History: "2026-12-26 03:05 ... Completed".
- **As expected.**

**(b) An earlier day typed and left** (new run, 03:16):
- DEL then "5" gave "2026-12-25"; the field was left (b2b-01).
- Completed: **"Done" only, no closing lines** (b2b-02). History: "2026-12-25 03:16". **As expected.**

**(c) An earlier day typed, then the calendar of the same field** (new run):
- DEL then "4" gave "2026-12-24". The calendar button opened "Select date / Thu, Dec 24" (b2c-01).
- I picked Dec 26 (today) and pressed OK: the field read "2026-12-26" (b2c-02).
- Completed: **the two lines are shown** (b2c-03). **As expected.**

**(d) A refused text left in the field** (new run, 03:36):
- DEL gave "2026-12-2", "4" gave "2026-12-24", then DEL again gave **"2026-12-2"**, which is refused. The field was left.
- The field keeps "2026-12-2" with "Write the date as YYYY-MM-DD." under it (b2d-01).
- **Opened again** (Back, unit screen, "Continue the checklist"): the unit screen reads "A checklist is in progress on this unit: Predive Checklist, 2026-12-24." and the run's date field shows **2026-12-24**, the last valid date typed (b2d-02).
- Completed: **"Done" only, no closing lines** (b2d-03). History: "2026-12-24 03:36" (b2-04).
- **As round B3 says (its point 5): no lines, and the reopened run shows the earlier day.**

## Case 3: the clock and the time zone

Commands that worked, with no root (each exited 0):
- `adb shell cmd alarm set-timezone <Olson id>` (persist.sys.timezone read back);
- `adb shell settings put global auto_time 0`;
- `adb shell cmd alarm set-time <epoch ms>`.

I did not try `setprop` or root.

**Put back at the end:**
- `cmd alarm set-timezone GMT` and `settings put global auto_time 1`. 5 s later the device clock read 03:58:55 GMT, the same as the host's UTC.
- At the end, `auto_time` read 1, `auto_time_zone` 1, persist.sys.timezone GMT, and font_scale 1.0.

**(b) West, done first, on the real clock:**
- A run started at 03:43 GMT, dated 2026-12-26.
- `cmd alarm set-timezone America/Los_Angeles`: the device read "Fri Dec 25 19:43:40 PST 2026". The run still shows 2026-12-26 03:43, with "This date is after today." (b3b-01).
- Only its time was changed, from 03:43 to 03:40 (b3b-02).
- Completed: **the two lines are shown** (b3b-03). **As expected.**

**(a) East:**
- Time zone back to GMT, then the clock set to 2026-12-26 20:30:00 UTC.
- A run started at 20:30, dated 2026-12-26 (b3a-01).
- `cmd alarm set-timezone Asia/Tokyo`: the device read "Sun Dec 27 05:30:22 JST 2026", so the local day changed. The run still shows 2026-12-26 20:30, with no line under it (b3a-02).
- Only the time was changed, from 20:30 to 20:35 (b3a-03).
- Completed: **the two lines are shown** (b3a-04). **As expected.**

**(c) Midnight:**
- Time zone GMT. The application on its home screen (b3c-01). The clock set to 2026-12-26 23:59:20 UTC.
- I waited with the home screen in front until the device read "Sun Dec 27 00:00:00", then touched "Start Predive Checklist" at 00:00:03.
- **The run shows 2026-12-27, 00:00** (b3c-02): the day of the device clock at the start. **As expected.**
- The clock was then put back to automatic. The run showed "2026-12-27" with a line under it (b3c-03), and I cancelled it ("The checklist is cancelled and is not recorded.").

## Case 4: the timed steps

**The second timed step, step 31** ("Perform positive check. Check that cells maintain above 1.00", "Duration: 3 min, minimum."):
- **Left to run to its end in the background:**
  - Started at 03:59:57.57 (b4a-01), then Home. `dumpsys alarm` showed two alarms with origWhen 1798257778000 (04:02:58.000).
  - `dumpsys notification --noredact` at 04:03:10 (logs-b/b4a-notification.txt):
    - the child id 2000100031, `when=1798257778011` (**+0.011 s**), channel `timer-end` (the default "Sound and vibration", carried over from e231f67), text "Step 31: 3 min reached.";
    - the summary id 2147483647 (+0.021 s).
  - **POSTED, ON TIME.**
  - Back in the run, step 31 reads "Time reached: 3:00." with "Keep going with the timer of step 31" and "Run the timer of step 31 again" (b4b-00).
- **Stopped with its button, then the checklist ABORTED at once:**
  - "Run again", then after about 12 s "Stop the timer of step 31" was touched, at 04:03:46.07. The menu and "Abort / Do not dive" were touched in the same `adb shell` call, the dialog open at 04:03:47.26. I typed the reason and confirmed at 04:03:58.
  - History: "2026-12-26 03:59 / Predive Checklist / Aborted / Do not dive / Critical warning: recorded on this checklist." (b4-00).
  - The record, step 31: "Held 0:12 of 3 min." and "**Critical warning: The test was stopped before its duration.**" (b4b-01). **As expected.**
- **Abort from the final confirmation with a timer running** (step 26, 60 s):
  - Started at 04:07:49. The completion button opened "A timer is running", with "Step 26: Perform negative check on air (should hold .18/.19)", "A test stopped before its duration is recorded as stopped.", "Stop the timer and continue" and "Back to the checklist" (b4c-01).
  - I chose "Stop the timer and continue" at 04:08:06.79. On the final confirmation I touched "Aborted / Do not dive" (b4c-02). The dialog "Abort this checklist?" opened; I typed the invented reason and confirmed.
  - The record, step 26: "Held 0:17 of 60 s." and "**Critical warning: The test was stopped before its duration.**" (b4c-03).
  - **NOT as the brief expects (no warning), but as the round E report, point 4, expects.** See "Results to read first".

## Case 5: the delay list at the moment the settings open; three screens at 200%

- **The delay list, as early as I could:** one `adb shell` call did the touch on Settings, a screencap, eight fast flings, the touch on the delay and another screencap.
  - The first screencap, right after the touch, catches the transition: home screen and settings blended (b5-01).
  - The list was open about 1 to 2 s after the touch. It already held "Default (6 h)" highlighted, 1 h ... 16 h and on (b5-02); the dump lists the same.
  - **The early state (only the default and off) was not seen**; the settings had loaded before the list could be opened.
- **200% (font_scale 2.0):**
  - **The completed screen with the two lines** (b5-03): "Checklist completed", "Always perform a bubble check.", "Always know your PO2!", "Done"; all in view.
  - **The record of an aborted checklist** (b5-04-top: its head; b5-04-step26): "26. Perform negative check on air (should hold .18/.19)", "Held 0:17 of 60 s." and the critical warning, all whole.
  - **The run screen with a refused text** (b5-05): the date "2026-12-2" with "Write the date as YYYY-MM-DD." on two lines; the time, location and depth below it. Nothing is cut.
  - The run of b5-05 was then cancelled, and font_scale was set back to 1.0.

## logcat

- The whole logcat is in logs-b/logcat-all.txt (61071 lines); the lines of the application's processes are in logs-b/logcat-app.txt.
- No FATAL EXCEPTION, no "E flutter", no ANR, no unhandled exception.
- The application's E lines are those of the system at each start (ashmem, HWUI, jdwp, vulkan.vbox86.so), plus two "ImeBackDispatcher" lines.
- **No error or crash of the application.**

## The pictures

**Folder:** /home/arnaud/.claude/jobs/1e84495a/tmp/dt-package-21/pictures-b/, 45 PNG files. English, 100% unless marked 200.

| File | What it shows |
|---|---|
| b1-00-e231f67-disclaimer | e231f67: one-sentence disclaimer |
| b1-01-e231f67-cells | e231f67: the 3 cells |
| b1-02-e231f67-run | e231f67: run, cells, 3 answered |
| b1-03-e231f67-unit | e231f67: unit screen, checklist in progress |
| b1-10-new-disclaimer-after-upgrade | 2f31212 after install -r: four-sentence disclaimer |
| b1-11-new-run-kept | run kept, 3 of 34, cell 2 10.8 |
| b1-12-new-run-top | run header kept: 2026-12-26 03:05, location |
| b1-13-new-steps-kept | steps 1 to 3 Passed |
| b1-14-new-home | home: checklist in progress, unit, cells |
| b1-15-new-settings-delay-default | "Delay / Default (6 h)" |
| b2a-01-field-reads-2026-12-01 | the field on the way: 2026-12-01 |
| b2a-02-field-left-2026-12-26 | ended on 2026-12-26, field left |
| b2a-03-completed | two lines and Done |
| b2b-01-earlier-typed-left | 2026-12-25 typed and left |
| b2b-02-completed | Done only |
| b2c-01-calendar-after-typed-24 | calendar opened on Dec 24 after typing |
| b2c-02-today-picked | 2026-12-26 picked |
| b2c-03-completed | two lines and Done |
| b2d-01-refused-left | "2026-12-2" refused, "Write the date as YYYY-MM-DD." |
| b2d-02-reopened | reopened: 2026-12-24 |
| b2d-03-completed | Done only |
| b2-04-history | history of the runs of case 2 at their dates |
| b3a-01-started-2030-utc | run started at 20:30 UTC |
| b3a-02-after-east-move | after the move to Asia/Tokyo: 2026-12-26 20:30 kept |
| b3a-03-time-only-changed | time 20:35 |
| b3a-04-completed | two lines and Done |
| b3b-01-after-west-move | after America/Los_Angeles: "This date is after today." |
| b3b-02-time-only-changed | time 03:40 |
| b3b-03-completed | two lines and Done |
| b3c-01-home-before-midnight | home screen at 23:59:20 |
| b3c-02-started-after-midnight | run started at 00:00:03: 2026-12-27 00:00 |
| b3c-03-after-clock-restored | the same run after the clock was put back |
| b4-00-history | history with the aborted run of step 31 |
| b4a-01-step31-running | step 31 timer running |
| b4b-00-step31-reached | "Time reached: 3:00." |
| b4b-01-record-step31 | record: "Held 0:12 of 3 min." and the critical warning |
| b4c-01-dialog-timer-running | "A timer is running" dialog |
| b4c-02-final-confirmation | final confirmation, end, "Aborted / Do not dive" |
| b4c-03-record-step26 | record: "Held 0:17 of 60 s." and the critical warning |
| b5-01-settings-right-after-tap | the frame right after the touch on Settings (transition) |
| b5-02-delay-list-early | the list about 1 to 2 s after the touch: full list |
| b5-03-completed-lines-200 | 200%: two lines and Done |
| b5-04-record-aborted-200-top | 200%: head of the aborted record |
| b5-04-record-aborted-200-step26 | 200%: step 26 held and the warning |
| b5-05-run-refused-date-200 | 200%: refused date with its line |

## What I could not do, and why

- **The list of the delay before the settings load:** not caught. The settings loaded before the list could be opened (b5-01, b5-02).
- **The abort from the final confirmation "while a timer runs":** it cannot be done literally. The final confirmation is reached only after "Stop the timer and continue" (b4c-01).
- **What only a phone can show:** sound and vibration felt; Gboard and real keyboard behaviour.

## The runs left on the device

Eight runs were recorded:
- six completed: 03:05 (2a), 2026-12-25 03:16 (2b), 03:28 (2c), 2026-12-24 03:36 (2d), 03:40 (3b) and 20:35 (3a);
- two aborted: 03:59 and 04:07.

Two runs were cancelled: the midnight run and the 200% run. The device was then stopped.

## The instance

- `gmsaas instances stop ea65e8c6-db49-4361-b75c-071bd8938dce`: exit 0, at 04:11:34 UTC.
- `gmsaas instances list` after the stop:
```
UUID    NAME    ADB SERIAL    STATE
------  ------  ------------  -------
```
- trip-dt-package-21b is no longer listed. "demo-android-16" was never listed and was not touched.

## Files

- **Scratch:** /home/arnaud/.claude/jobs/1e84495a/tmp/dt-package-21/:
  - report-b.md and pictures-b/;
  - logs-b/: start, installs, the drive logs, the b4a notification dump, logcat-all.txt, logcat-app.txt, stop, list-after.
- The first report and its pictures were kept. The UI dumps were deleted.
- `git status --short` of the repository was empty at the end.

## Questions for Arnaud

none
