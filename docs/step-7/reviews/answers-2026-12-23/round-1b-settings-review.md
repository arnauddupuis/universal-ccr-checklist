# Answers of 2026-12-23, the settings track continued: review

Saved by the main session on 2026-12-23 from the result of the run wf_24089a79-74a, whole. Verdict: do not merge yet.

---

WHAT THE CODE PROVED FALSE

1. The comment in scheduleEnd, lib/startup/timer_alerts_wiring.dart:668-674, says that the same alert, already pending for the same moment and "set by this process or again by its start (decision D107 (b); D108 (c))", is "left alone, nothing cancelled nor set again". This is false in a new process when the kept choice is not the default and the join asks before the one read has answered.
- Probes R1 and R2 (below), after a swipe and after a force-stop:
  - the start sets the alarm again on timer-end-vibration-only;
  - the join then sends "cancel k, scheduleExact k" and moves the alert to timer-end, the channel of sound and vibration.
- R2: the alert was 12 s ahead at the restart and the read answered 3 s later, inside the margin. The alert stays on timer-end and rings on a channel other than the one in force (vibration only).
- No test covers a new process with a kept choice that is not the default.
2. The implementer wrote "the tests of K14 to K18 and of the first round passed unchanged". That is true, and I checked it (lens 4). The new path above is outside every one of them.

VERDICT: do not merge yet. The reason is M1 below: an alert can end on a channel other than the one in force, and a pending alarm is cancelled and set again on the restart path. Everything else asked of this round is done and true.

TOOLS/CHECK.SH (run once in my worktree /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_24089a79-74a-2, detached at 2c1f098; no other check.sh of mine was running)
- git status --short before: empty.
- Last lines:
  - "06:48 +8109 ~1: All tests passed!"
  - "test report: 265 suites, 1 skipped test(s), 1 allowed"
  - "coverage: 20060 of 20663 lines = 97.08% (minimum 85%), 198 files under lib/, 8 excluded"
  - Linux integration tests "02:49 +10: All tests passed!", then "PASS"
  - exit=0
- git status --short after: empty. The author ran the check; nothing was rewritten.
- python3 -I tools/gate.py M6: "M6: 11 requirements, 0 not proven". FIELD-43 is named in 5 files, among them test/startup/timer_end_choice_first_read_test.dart.

MUST BE CORRECTED BEFORE THE MERGE

M1. lib/startup/timer_alerts_wiring.dart:676-695, the held branch of scheduleEnd while the choice is not known yet (_choiceKnown false).
- What happens:
  1. In a new process, _begin adopts the alerts that the start set again, with their stored channel (timer-end-vibration-only when that is the kept choice).
  2. A join that comes before the read has answered builds `same` with _choiceNow = soundAndVibration.
  3. held.content != same, and _nearOnItsChannel is false when the alert is more than 10 s ahead.
  4. So the code runs cancel(key) and then scheduleExact on timer-end.
- When the read later answers vibrationOnly, _setAgainOnTheChoice moves the alert back only if it is still more than 10 s ahead. Otherwise it rings on timer-end, which plays a sound the diver turned off (R2).
- Even in the far case (R1) this round adds a cancel and two schedules where K17 left an adopted alert alone. Round 1, which awaited the read, did not do this.
- The brief lists "an alert on a channel other than the one in force" as a reason not to merge.
- How likely the join is to come before the read on a phone is NOT SOURCED:
  - the read starts at the first _begin of refresh;
  - the join is queued behind start, setAgainAtStart, isPermitted and canScheduleExact;
  - the settings allow up to 5 s.
- Correction (engineering):
  - In scheduleEnd, while !_choiceKnown, treat a held alert that differs from `same` only by a channel of the same group (title, body, opens and moment equal; NotificationGroup.of equal) as the same alert, with no margin condition. That is _nearOnItsChannel without the time test.
  - So the join leaves it alone (after _stillHeld). The answer of the read then moves it, or not, by the rule of a change.
  - Tests through the real wiring, with FakeNotifications.restarted() and forceStopped(), a kept vibrationOnly and a gated read:
    - far ahead: no cancel, it ends on vibration-only and rings once;
    - 12 s ahead, read answering 3 s later: it stays on vibration-only and rings once;
    - the same on the simulated plugin side.
  - Then state in cell-reminders.md section 7 what a new process does before the read answers.

SHOULD BE CORRECTED (LATER)

S1. lib/ui/settings/phone_settings_view_model.dart:109-112: the line timerEndNotKept is set whenever inForce != timerEnd. That also covers states where nothing failed to be kept:
- the read of the alerts failed, so the default is in force, while the screen's read gives the kept vibrationOnly;
- the screen's read failed or timed out, so it gives the default, while the alerts read vibrationOnly.
Both show settingsNotKept ("Applied now, but it could not be kept: it will be lost when the application closes."), which is false in each. In the first case the kept vibrationOnly WILL apply at the next start. The choice shown is the one in force, so S1 itself holds.
Correction: set the not-kept line only when the alerts hold a choice the screen gave in this process (_chosen != null) that differs from the kept value. Expose that, not only timerEndInForce. Add a test for each state.

S2. In the first case of S1 (the alerts' read failed), the alerts stay on the default for the whole process, although the kept value can be read again later. That is acceptable under the brief ("leaves the default ... logged once"). Note it for the device tester.

S3. cell-reminders.md section 7 and the class comment at timer_alerts_wiring.dart:103-118 describe "an alert asked before" the read. They say nothing of an alert adopted at the start of a new process. Complete them with M1.

The S2, S3 and S5 of round 1 stay as before (out of this round).

MY PROBES (FakeNotifications behind RecordingNotifications, real StartedTimerAlerts and SettingsRepository, controlled clock; scratch copy, now deleted)
- P1 (end 1 s ahead, read of 1.5 s): the implementer's test reproduces it and passes in check.sh. The calls are "cancel k, scheduleExact k" on timer-end at once; it rings once; the late answer (default or vibrationOnly) sends nothing more. The same holds on the simulated plugin side. My fault F4 (the read awaited in _begin) makes both P1 tests fail. OK.
- P2 (vibrationOnly, then a store that hangs): the join sends nothing, the alert stays on vibration-only, and the store is read once. OK.
- P3 (write fails on vibrationOnly, screen reopened): the screen shows vibrationOnly with settingsNotKept, and the alert posts on vibration-only. OK.
- First read slower than the first alert, far ahead (vibrationOnly answer): "cancel k, scheduleExact k(timer-end)", then on the answer "scheduleExact k(vibration-only)" with no cancel. It rings once on vibration-only. OK.
- First read failing: set at once on timer-end, one warning, the default stays. OK.
- Read answering vibrationOnly with an alert inside the margin: nothing more, it rings once on timer-end. This is what the brief's rule asks.
- Read answering with an alert already rung: no call, it stays in the shade, no summary cancelled. OK.
- A change of choice with the alert far ahead: scheduleExact on the new channel, no cancel. Inside the margin: nothing. Already rung: nothing. OK.
- C1, a change to soundOnly while the read is pending and the alert is 6 s ahead, then the read answers vibrationOnly: calls "cancel k, scheduleExact k" only; it stays on timer-end; in force: soundOnly (the screen wins). This is the brief's rule for inside the margin.
- T2, two timers before the read answers (far 5 min and near 6 s), answer vibrationOnly:
  - calls: "cancel k1, scheduleExact k1, cancel k2, scheduleExact k2, scheduleExact k1";
  - k1 ends on vibration-only and k2 stays on timer-end;
  - each rings once and nothing stays pending. OK by the rule.
- R1, a new process after a swipe AND after a force-stop, kept vibrationOnly, alert 5 min ahead, join before the read:
  - start: "start | setAgainAtStart | isPermitted | canScheduleExact", alarm on vibration-only;
  - the join: "cancel k | scheduleExact k" on timer-end;
  - the read: "scheduleExact k" on vibration-only;
  - it rings once on vibration-only.
  - The cancel and extra schedules are FINDING M1.
- R2, the same with the alert 12 s ahead at the restart and the read answering 3 s later: the join moves it to timer-end, the read sets nothing (9 s ahead), and a second join sends nothing. It stays pending on timer-end while vibrationOnly is in force. FINDING M1.
- R3, a new process where the read answers before the join (swipe and force-stop): the join sends nothing and it stays on vibration-only. OK.
- Lens 2: between the "moment passed" check and scheduleExact there is no await that K17b (98d5492) did not have. The awaits are _opens, _stillHeld, cancel, isPermitted, _opens and scheduleExact, as before. The one change is "final choice = _choiceNow;". OK.
- Lens 3:
  - (b) withDiversDelay (lib/rules/redo_offer.dart:171-185) uses the diver's delay only on RuleUsable, and the test expects same(rows) and no offer at 2 h and at 400 days. Done.
  - (c) done; see S1 for the line.
  - (d) the comment in run_view.dart:275-285 says what the rows carry with a diver's delay, with "off" and with nothing set. Done.
  - (e) the new sentence in cell-reminders.md:195 ("a change of the choice, and the answer of the one read ... never cancel an alert") is true for those two paths. The join path of M1 does cancel, and the doc says nothing of it (S3).
- Lens 4, git diff 6ca1c05 2c1f098 -- test:
  - redo_offer_diver_delay_test.dart: the one assertion that changes is the one of M3, which the brief asks. It is now stronger: same(rows), and isNull at 2 h and at 400 days.
  - phone_settings_view_model_test.dart: the fixture gains the getter, plus 2 tests.
  - settings_phone_sections_test.dart: P3 added.
  - The new file has 16 tests.
  - Over the whole round (98d5492..2c1f098) no file of K14 to K18 changed: timer_alerts_wiring_test, reminders and integration_test are untouched. No assertion was weakened.

MY FAULTS (planted one at a time in my copy; I ran test/startup, test/ui/settings and redo_offer_diver_delay_test)
- F1, scheduleEnd uses `_chosen ?? soundAndVibration` instead of the field, so the read's answer is ignored: 11 failed (P2, read-once, the soundOnly channel test, the names of channels, and others).
- F2, a late read overrides the screen's choice (the `_chosen != null` guard removed): 3 failed ("a choice the screen gave before the read answered wins", and 2 in timer_end_choice_wiring_test).
- F3, a cancel(key) added before scheduleExact in _setAgainOnTheChoice: 5 failed (the change far ahead, the read answering far ahead, the plugin far-ahead test, and 2 wiring tests).
- F4, the store awaited in _begin (M1 of round 1 back): 10 failed in the new file, P1 (both), P2, the failing store, the hanging store, read-once and the plugin P1 among them.
- F5, timerEndNotKept always false in load(): 2 failed (the view model "shows THE CHOICE IN FORCE" and the screen P3).
- Every fault was caught. No current test catches M1: my probes R1 and R2 show it, and no test of the round fails on it.

NOT SOURCED
- Whether, on a phone, the read of SharedPreferencesAsync started at the first refresh answers before a join's scheduleEnd queued behind that refresh. That decides how often M1 happens.
- The items of round 1 still stand:
  - what Android does with an alarm-category channel with no sound or no vibration;
  - the vibration below the default importance;
  - importance "none";
  - grouping three channels under one key;
  - Android 16's channel screen.

FOR THE DEVICE TESTER (before a package carries R17 and R18)
1. For each of the three choices, a timer run to its end with the phone locked and the app in the background. Record the channel id in the dumps. Vibration only can be tested on Arnaud's phone only.
2. A change of choice with an alert 1 min ahead: it rings once, on time, on the new channel. A change less than 10 s before an end: it rings on time, on the old channel.
3. "Vibration only" kept, a timer started, the app swiped from the recents, then started again and the run screen opened at once. Do the same after a force-stop. The alert must ring once, on time, on timer-end-vibration-only. Dump the pending alarm channel after the restart, and once more after the run screen opens. This is the M1 path.
4. A cold start with vibration only kept and a timer started at once: it rings once on vibration-only.
5. The silenced line in the settings: turn off the channel's sound or vibration in Android's settings, return to the app, and the line appears; turn it back on, and the line goes.
6. The redo offer at 1 h, with nothing set (6 h), and with "Off".
7. An update over e231f67: timer-end is unchanged.

WHAT I DID NOT REVIEW: the translations; screens on a phone-width device; any Android build.

Questions for Arnaud: none.
