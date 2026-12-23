# Answers of 2026-12-23, round 1: review:settings

Saved by the main session on 2026-12-23 from the result of the run wf_56b4d465-14e, whole. verdict: do not merge yet.

---

WHAT THE CODE PROVED FALSE

1. Brief, (b): "a decimal or absent delay of the general rule behaves as today." That is false once the diver has set a delay. withDiversDelay (lib/rules/redo_offer.dart:170-186) puts the diver's delay in place of a GR3 that is undecided or has decimals, so an offer appears where today there is none. The test test/rules/redo_offer_diver_delay_test.dart:101-114 pins this behaviour. The implementer says so under "Decisions taken". No shipped file is affected: the shipped GR3 is 6 h.
2. Implementer: "An alert takes the channel of the choice in force when it is set. scheduleEnd and showNow read it each time". This holds, but reading the store each time adds a wait of up to 5 s (defaultSettingsReadTimeLimit, settings_repository.dart:18) before the alert is set. Probe P1 shows an end being lost because of it (see below). The implementer's claim "never loses an alert" (cell-reminders.md, the new section 7 text) is false on that path.

VERDICT: do not merge yet.

TOOLS/CHECK.SH
- Run in my own worktree /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_56b4d465-14e-8, detached at 6ca1c05 (`rev-parse --short HEAD` = 6ca1c05).
- The foreground limit is 600 s, so the run went in the background with timeout 3000.
- An incident: by my mistake, two check.sh ran in the same worktree for about 9 minutes. I stopped both and then ran ONE clean run.
- Its last lines:
  - "09:10 +8090 ~1: All tests passed!"
  - "test report: 264 suites, 1 skipped test(s), 1 allowed"
  - "coverage: 20043 of 20646 lines = 97.08% (minimum 85%)"
  - integration tests on Linux "01:54 +10: All tests passed!", then "PASS"
  - exit=0
- git status --short before and after: empty both times. The author ran the check: nothing was rewritten.
- `python3 -I tools/gate.py M6`: "11 requirements, 0 not proven". FIELD-43 is named in 4 test files.

MUST BE CORRECTED BEFORE THE MERGE

M1. lib/startup/timer_alerts_wiring.dart:631 and :697 (await _readTheChoice() inside scheduleEnd and showNow). The store is SharedPreferencesAsync, which has no cache (shared_preferences_settings_store.dart:8), so every alert waits on a platform read, and a slow read can wait up to 5 s.
- In scheduleEnd the read comes AFTER the check that the end has not passed (:627) and BEFORE cancel(key) (:661).
- So a slow read across the end can do two things on the path where the alert is not held:
  - cancel the pending alert and set nothing (momentPassed);
  - or cancel the alert that has just rung, which is the case D108 (c) forbids.
- Probe P1: end 1 s ahead, a read of 1.5 s. scheduleEnd returned notScheduled and nothing was pending. Before the round the alert would have been set.
- This is "anything that could make an end of a timer NOT alert".
- Correction: never read the store on the path of an alert.
  - Read the kept choice once, in _begin(), into a field.
  - followTimerEndChoice updates that field.
  - scheduleEnd and showNow use the field and do no I/O.
  - This also fixes M2.

M2. Same place, the fallback of _readTheChoice (:262-270). Kept choice vibrationOnly, alert set on timer-end-vibration-only, then the store read times out. On the next join request the far alert is cancelled and set again on timer-end, the sound-and-vibration channel. Probe P2 printed "first: timer-end-vibration-only / after the hang: timer-end". That is an alert on a channel other than the chosen one. The M1 correction (the field, read once) removes this path.

M3. lib/rules/redo_offer.dart:175-176 departs from the explicit sentence of the brief (point 1 above). The diver's delay is used even when GR3 is undecided, and an undecided GR3 is a rule that still waits for a question. Correction: in withDiversDelay, give the rows back unchanged unless readRedoOfferDelay(cellTypes) is RuleUsable. Then change the assertion at redo_offer_diver_delay_test.dart:111-112 to "no offer". The test at :116 already covers an absent GR3. This is a cheap change and brings the code back to the brief.

SHOULD BE CORRECTED (LATER)

S1. A choice that could not be kept: the settings screen opened again shows a choice that is not the one in force.
- Probe P3:
  1. The write fails while the diver picks vibrationOnly.
  2. The screen is closed and opened again.
  3. PhoneSettingsViewModel.load shows soundAndVibration (the kept value), but the alerts post on timer-end-vibration-only, because StartedTimerAlerts._chosen wins for the process.
- The screen shows one choice while another one is in force.
- Correction: the view model takes the choice in force from the TimerEndChoiceFollower (add a getter), or the alerts drop _chosen when the write failed.

S2. silenceIn (timer_alerts_wiring.dart:450-457), when the choice is vibrationOnly and the channel's importance has been lowered (low/min/none): the screen says nothing. What Android then does with the vibration is NOT SOURCED (the implementer says so). Recheck once the device run has said it.

S3. The header of tools/content/tests/app_texts_keys_without_block.txt contradicts D117 (d). This is the implementer's point 1. The main session should make the header match D117 (d).

S4. The comment on positiveChecks in lib/data/repositories/run_view.dart should say what it carries with a diver's setting and with "off". This is the implementer's point.

S5. Two files changed outside the implementer's list: lib/startup/start_up.dart and lib/startup/application_data.dart. Both are needed for the wiring, and both are reported.

MY PROBES (scratch copy, deleted)
- P1, above: notScheduled, 0 pending.
- P2, above: the channel goes from timer-end-vibration-only to timer-end.
- P3, above: the screen shows soundAndVibration, the alert is on timer-end-vibration-only.
- Read in the code and confirmed:
  - The setting is read only for runs in progress (database_runs_repository.dart:214-225): a record never goes through it. No closed run, record or hash changes.
  - positiveChecks has one consumer only, the offer (run_screen.dart:322).
  - The channels: timer-end has the same fields as before, and its payload is written as it was (the payload test checks it).
  - The summary keeps GroupAlertBehavior.children (plugin_notifications.dart:345).
  - The plugin creates a channel with no sound through setSound(null, null) and gives its vibration to enableVibration(...). I checked both in FlutterLocalNotificationsPlugin.java 23.0.4, lines 1382-1436, and getNotificationChannels at lines 2412-2480.
- Schema version 2 is untouched. Two shared_preferences keys were added (timer.end, run.redoOfferDelay) and no version was opened.

LENS (2), THE NARROW READING
- R17. The question asked which parts can be turned off ("the sound, the vibration, both, also what the screen shows"). His answer: "either the sound or the vibrations, both cannot be OFF at the same time (but they can be ON at the same time)."
  - The code gives three choices, and there is no fourth (const assert, timer_end_choice.dart:36).
  - There is no switch for what the screen shows.
  - The second part of the question (Android's settings, or switches inside the application) is not answered by him. The code keeps the existing row to Android's notification settings and adds nothing presented as his.
  - The line "Android has silenced" is a neutral NoticeBox with no level, which is correct: he named no level.
  - Nothing is wider than his words, except M2 on a failure path.
- R18. He gave the largest delay (24 h) and "off".
  - 24 is one constant, and its comment cites questions-for-arnaud.md line 41.
  - The smallest delay (1 h) and the whole hours are commented as a choice of the main session (D117 (b)), in redo_offer_setting.dart:26-31 and in shell-settings.md.
  - The default comes from GR3 (L169) when nothing is set.
  - Wider than the brief: M3, an undecided or decimal GR3 combined with a diver's delay.
- FU1 to FU9 (R2, R4, R10, R11 (a), R12, F14, R16, the question after Q15, U3): no code of the cells, levels, records or abort is touched. Everything there stays as before the round.

LENS (3), THE TEXTS
- 19 keys, in 5 ARB files and in the list file. Each has its draft mark, and de/es/pl carry the review note.
- The English words match their sources: L92, R17, R18 (b), P29, uiux line 1031 ("LOW makes no sound"), k14-research.md line 119.
- No text states a diving fact.
- "Off: the offer never appears" is R18 (b).
- "The sound and the vibration cannot both be turned off" is R17.

LENS (4), THE TEST DIFF
- Existing tests: only additions.
  - settings_store_test: 2 pinned names.
  - settings_screen_test: 9 lines of reading order.
  - settings_reminders_test: the order after the reminders, still read to the end.
  - screen_case.dart and all_cases.dart: an optional timerAlerts field.
- No assertion was weakened and no test removed. No test file was deleted, and integration_test/ is unchanged.
- Every hunk belongs to R17, to R18 or to their wiring.

MY FAULTS, AND WHAT CAUGHT EACH
- G1: followTimerEndChoice also sets again the alerts near their end. Caught by 2 tests in timer_end_choice_wiring_test: "an alert whose end is near ... keeps the channel" and "two alerts, one far and one near".
- G2: the join sets again an alert that is near its end on the new channel (the _nearOnItsChannel test made false). Caught by 1 test, "an alert whose end is near ...".
- G3: an importance below the default is not read as a silenced sound. Caught by 2 tests: the wiring test "once posted, the channel is as created ..." and settings_phone_sections_test "the settings of Android turned off the sound (an importance below ...)".
- G4: the sound-only channel loses its groupId, so it gets a group of its own. Caught by 3 wiring tests.
- G5: "nothing set" gives no rows, so no offer. Caught by runs_repository_redo_setting_test (CHK-29, nothing set) and many tests in redo_offer_test and redo_offer_go_roboto_test.
- G6: the view model does not hand the choice to the alerts. Caught by 2 view model tests and 1 screen test.
- G7: the screen's list offers 25 h. Caught by 2 tests in phone_settings_test and 1 in settings_phone_sections_test ("nothing above 24").
- No fault went uncaught. No current test covers M1 or M2: add one with a slow reader and a failing reader.

NOT SOURCED
- What Android does with an alarm-category channel that has no sound (does it still vibrate) or no vibration (does it still sound).
- What a channel below the default importance does with its vibration.
- Whether a channel of importance "none" alerts at all.
- That Android groups notifications from three channels under one group key. This is only inferred from the form of the key (k14-research.md).
- What Android 16's channel screen lets the diver switch.

FOR THE DEVICE TESTER, before a package carries this round
1. For each of the three choices, a timer run to its end with the phone locked and the app in the background:
   - "Sound and vibration": as today, on timer-end;
   - "Sound only": it sounds and does not vibrate;
   - "Vibration only": it vibrates and does not sound, and only Arnaud's phone has a vibrator.
   Record the channel id in the dumps.
2. Ends on two channels: one group ccr-group:timer-end, one silent summary, no automatic group.
3. A choice changed with an alert 1 min ahead: it rings once, on time, on the new channel.
4. A choice changed less than 10 s before an end: it rings on time, on the old channel.
5. An update over e231f67: timer-end is unchanged.
6. The channel's sound or vibration turned off in Android's settings: the settings line appears on return to the app, and goes away once it is turned back on.
7. The offer at 1 h, with nothing set (6 h), and with "Off".

WHAT I DID NOT REVIEW
- The German, Spanish, French and Polish translations themselves.
- Pictures of the screens on a phone-width device.
- Any Android build.

Questions for Arnaud: none.
