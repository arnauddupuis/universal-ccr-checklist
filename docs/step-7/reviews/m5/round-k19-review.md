# Round K19: review

Saved by the main session on 2026-12-23 from the result of the run wf_ffb42d0c-e62, whole. Commit read: 48f6fb0 (branch trip-k19). Verdict: do not merge yet.

---

FIRST: CLAIMS THE CODE OR THE PLUGIN SOURCE PROVED FALSE
1. The implementer's claim (a), "each time a new sentence appears it brings the box into view", fails for a refusal that comes twice. Second attempt in a row, same refusal, write finishing inside one frame: the box stays below the screen, at 360x640 and 412x915, at 100% and 200%. Evidence:
- My probe failed in all four cases: after the second confirm the box is offstage.
- `SeenOutcomeNotice` scrolls only when the text differs from the text of the previous build (`lib/ui/cells/cell_parts.dart`, didUpdateWidget, `widget.text != oldWidget.text`).
- `CellViewModel._write` sets `_outcome = null`, then the new outcome. When the write ends before the next frame, no build ever sees the null, so the text never "changes".
- The same probe with the write held over 500 ms passes. So the result depends on how long the write takes. Whether a device write ever finishes inside one frame is NOT SOURCED.
- The other screens of the cells use the same pattern (`remove_cell_view_model.dart:100-108`, `change_cell_view_model.dart:214-228`, `cell_form_view_model.dart:321-352`). I did not probe them.
2. The brief's assumption in (d), "the failure is logged once, as today" (that the alerts saw a failure), was false before this round, as the implementer says. I checked it: at 1969b0f, `lib/startup/start_up.dart:200` passed `phoneSettings.timerEndChoice`, which turns a failure into soundAndVibration (`settings_repository.dart:209-210`). The round fixes it (`keptTimerEndChoice`).
3. Everything else the implementer says about the plugin is true, checked in FlutterLocalNotificationsPlugin.java 23.0.4:
- `setupNotificationChannel` (1382-1437): `if (playSound)` builds AudioAttributes with audioAttributesUsage (default USAGE_NOTIFICATION) and calls `setSound(uri, audioAttributes)` (1394-1404). Otherwise it calls `setSound(null, null)` (1405-1406).
- The uri comes from `retrieveSoundResourceUri` (1439-1454). Nothing else builds AudioAttributes (grep: only 1399-1400).
- The notification side has only `builder.setSound(uri)` or `setSound(null)` (1054-1066).
- Both ways of creating a channel go through `setupNotificationChannel`: `createNotification` (281) and `createNotificationChannel` (2286).
- Read-back: importance 2439; playSound false when there is no sound uri, 2440-2445; `shouldVibrate()` 2474; a null audioAttributes reported as USAGE_NOTIFICATION, 2478-2483.
So a channel with no sound and USAGE_ALARM cannot be created through this plugin. Building nothing for (b) was right. `lib/platform/notifications/plugin_notifications.dart` changed in comments only, so all three channels, "timer-end" included, are created exactly as before. A phone that holds "timer-end" keeps it unchanged.

VERDICT: do not merge yet. The only blocker is (a)'s refusal that comes twice. The brief makes "a refusal still outside the screen at 100% or at the largest text size" a reason not to merge. (b), (c) and (d) are sound, and I found nothing on the path of an alert that blocks.

TOOLS/CHECK.SH (run once, in my worktree /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_ffb42d0c-e62-2)
- Checkout: detached at 48f6fb0 with the brief's "git checkout --detach", inside my own worktree. The harness refused a clone into my scratch folder. `git rev-parse --show-toplevel` gives that worktree.
- TMPDIR pointed at my scratch folder.
- `git status --short` before: empty.
- Last lines:
  - "06:44 +8472 ~1: All tests passed!"
  - "test report: 275 suites, 1 skipped test(s), 1 allowed"
  - "coverage: 20318 of 20921 lines = 97.12% (minimum 85%)"
  - content tests "Ran 477 tests ... OK"
  - integration "02:50 +10: All tests passed!"
  - "PASS"
  - "exit 0"
- `git status --short` after: empty.
- `python3 -I tools/gate.py M6`: "M6: 11 requirements, 0 not proven".

MUST BE CORRECTED BEFORE THE MERGE
M1. The second refusal is not brought into view (finding 1 above). Where: `lib/ui/cells/cell_parts.dart`, `_SeenOutcomeNoticeState.didUpdateWidget`.
- Correction: bring the box into view at the end of every write, not when the text differs. For example, pass the outcome object (a new `WriteOutcome` each write) or a sequence number from the view model, and compare by identity.
- Add a widget test to `test/ui/cells/refusal_in_view_test.dart`:
  1. refusal;
  2. button scrolled back to the bottom (box hidden);
  3. delete and confirm again with the fake answering at once;
  4. box inside the visible list, at both sizes and both scales.
  Do the same for the removal, the change and the form.
- Whether the live region re-announces an identical text is NOT SOURCED: a device with TalkBack says it.

SHOULD BE CORRECTED (LATER)
S1. The `_chosen == null` part of `_keptChannelsStay` (timer_alerts_wiring.dart:320-321) is held by no test (my fault F4: caught by none). It matters only after a failed read, then a screen choice, then an alert still held on another choice's channel far ahead (for example, its move failed on the phone). Add a test like the S2 "once KNOWN" test, after a failed read followed by `followTimerEndChoice`.
S2. After a failed read, three things clear `_held`: `askNotifications`, `openExactAlarmSettings`, and a read that finds a permission refused. The next join then cancels the adopted alert and sets it again on timer-end. Probe P5 (kept vibrationOnly): "cancel, scheduleExact" on timer-end, so the vibration-only alert now sounds. The mechanism is older than this round. Recommendation: keep the adopted channel through those clears, or note it for the device tester.
S3. An alert 3 s ahead at the restart is not adopted (D111 (a)). After a failed read the join sets it again at once on timer-end, less than 5 s ahead (probe P1, 3 s, every kept choice and both ways of ending the process). The old pending alarm on the kept channel is cancelled. This is the earlier review's S3, unchanged.
S4. After a failed read the settings screen shows "Sound and vibration" and reads the timer-end channel, while an adopted alert rings on its kept channel. The implementer says so; there is no line for it.
S5. `importanceLowered` is true for an importance read as "unspecified" (the `_levelOf` fallback in plugin_notifications.dart). Whether Android ever reports that for an existing channel is NOT SOURCED.
S6. Small citation slips. plugin_notifications.dart cites "lines 1382 to 1436"; the method ends at 1437.
S7. The source test of start_up.dart matches a regular expression on the file. It works, but a wiring test through `startApplication` would hold the behaviour, not the spelling.

MY PROBES (real StartedTimerAlerts, real SettingsRepository.keptTimerEndChoice, FakeNotifications behind RecordingNotifications, restarted() or forceStopped(), controlled clock; alert set 5 min ahead in the process before)
- P1: the join asks for the same alert.
  - Cases (108): every kept choice; swipe and force-stop; read failing, timing out, or answering; 180 s, 12 s and 3 s ahead at the restart. Every case rang once, at its moment, never before.
  - 180 s and 12 s, read failing or timing out: only "setAgainAtStart" reaches the phone, no cancel and no schedule. It is pending on the kept channel and rings there, with one warning. That holds for vibrationOnly, soundOnly and soundAndVibration.
  - Read answering: the same, with no warning.
  - 3 s: "cancel, scheduleExact" at the join. On a failure that puts it on timer-end (S3); when the read answered first, it stays on the kept channel.
- P2: the timer was started again (new end +2 min) before the join, in all 54 combinations. Each time: cancel then scheduleExact. After a failure it goes on timer-end; after an answer, on the kept channel. Nothing rings at the old end, and it rings once at the new end.
- P3: a stale alert of a stopped timer after a failed read: `cancelStale` cancels it and nothing stays pending (K18 holds).
- P5: S2 above.
- P6 (force-stop, timeout): a new alert in slot 2 goes on timer-end. The screen then gives vibrationOnly, and slot 2 moves with no cancel. The adopted one stays on vibration-only, and nothing more happens at the joins.
- P7: an unknown kept word counts as a failure: the adopted alert is left alone, one warning, and the choice in force reads soundAndVibration.
- (c) unit and widget tests checked by reading and by faults:
  - each state alone and two together, at 100% and 200%;
  - when the channel does not exist, `channelState` is null and the screen says nothing;
  - the screen reads `channelIdOf(timerEndInForce)`.
- (a): the refusal test passes, and my repeat probe failed (M1).

MY FAULTS (planted in my scratch copy, now deleted)
- F1: the scroll removed from didUpdateWidget: 25 of the 28 cases of refusal_in_view_test fail.
- F2: soundGiven without the importance condition: one unit case of settings_android_changes_test fails.
- F3: importanceLowered measured against the default importance instead of high: 7 cases of settings_android_changes_test fail, plus 1 of timer_end_choice_wiring_test.
- F4: `_chosen == null` dropped from `_keptChannelsStay`: CAUGHT BY NONE (1036 tests in test/startup, test/ui/run and test/ui/settings passed). See S1.
- F5: the sound-given sentence hidden when the importance is lowered: 2 widget cases fail (the device state at 100% and 200%).
- F6: `enableVibration: true` for the alarm channels, which would give the sound-only channel a vibration: no test of test/platform fails. timer_end_choice_wiring_test "the simulated Android side" fails.
- F7: the old move restored on a null read: 32 of the 35 tests of timer_end_choice_failed_read_test fail.

TESTS OF EARLIER ROUNDS, HUNK BY HUNK
`git diff 1969b0f 48f6fb0 -- test integration_test`: integration_test is untouched.
- timer_end_choice_wiring_test: 4 expectations gain `importanceLowered: true`, a stronger assertion that (c) requires.
- settings_phone_sections_test: one expected text gains the lowered sentence, which also strengthens it.
- The rest are new files.
No assertion is weakened, and every hunk of the whole diff belongs to a letter:
- (a): the four screens of the cells and cell_parts.dart;
- (b): comments and cell-reminders.md;
- (c): timer_end_choice.dart, silenceIn, settings_screen.dart, the five ARB files, the keys file, shell-settings.md;
- (d): the wiring, start_up.dart, the docs.

TEXTS
- The two new keys are in all five ARB files, each with a "Draft, not validated by Arnaud" mark, and both are listed in tools/content/tests/app_texts_keys_without_block.txt. The content tests pass.
- The wording says only what was read and where it is changed. "below the level at which Android shows them over the screen" rests on uiux.md:925, HIGH: "Makes a sound and appears on screen". No sentence claims that an alert will sound or vibrate.
- The translations are not reviewed: the translation reviewers of gate 1 are needed.

NOT SOURCED
- What USAGE_NOTIFICATION means for the vibration of timer-end-vibration-only on his phone.
- Whether a write of the cells ever ends inside one frame on a device (M1).
- Whether TalkBack announces a live region whose text is the same as before.
- Whether Android reports "unspecified" for an existing channel.
- The vibration of a channel below the default importance.

FOR THE DEVICE TESTER
1. A cell that recorded checklists point to: "Delete the cell", confirm. The refusal must be in view with no scroll, at 100% and at the largest font. Then scroll so that the box is hidden and the button sits at the bottom, delete and confirm again: the refusal must come into view again, and TalkBack must announce it again. Do the same for a refused removal, change and save.
2. Fresh install, one alert on each choice, then `dumpsys notification`: the three channels as in package 18. timer-end importance 4, sound, vibration, USAGE_ALARM. vibration-only `mAudioAttributes=null`.
3. The settings screen with each choice in force:
   - "Silent" then "Default" on vibration-only: the sound-given line plus the lowered line;
   - the same on sound-only: the lowered line only;
   - "Silent" alone: the sound or vibration line plus the lowered line;
   - set back: no line.
4. Only his phone can show: the vibration lines (the cloud device has no vibrator), what the NOTIFICATION usage changes for vibration only, and his own channel screen's result.
5. A failed read cannot be forced on a device without root.

Option (b) stays with the main session. It must be decided before the first package with "timer-end-vibration-only" is given to him: from then on, any change needs a new channel id.

Questions for Arnaud: none.
