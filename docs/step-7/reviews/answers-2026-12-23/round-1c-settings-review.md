# Answers of 2026-12-23, the settings track continued a second time: review of the whole track

Saved by the main session on 2026-12-23 from the result of the run wf_94d2bea4-ee6, whole. Verdict: merge.

---

WHAT THE CODE PROVED FALSE (FIRST)
The implementer wrote: "The review proposed '_nearOnItsChannel without the time test' as the correction. Built literally, it breaks an existing K15 test: timer_alerts_wiring_test.dart 'the WHOLE content is compared, its channel too'." That is false on afe1828.
- In my copy I planted exactly the review's correction: I removed the test `held.channel.id != wanted.channel.id` from _ofAnotherChoice (timer_alerts_wiring.dart:644) and kept the `!known` guard.
- test/startup, test/ui/settings, test/data/settings, test/ui/run and test/reminders all pass: "00:57 +1081: All tests passed!". The K15 test is among them.
- Why: in that test's new process the default reader answers in a microtask, so `known` is already true when scheduleEnd reads it.
- So the restriction to "another channel id" is harmless, but no test proves it (fault F4 below).
Every other claim I checked holds.

VERDICT: merge. M1 of the second review is corrected and true. S1 and S3 are done. No "must" of the two earlier reviews has come back. No test of K14 to K18 changed over the whole track. Across 154 probe cases, every alert rang exactly once, at its moment, and never at an old end. In every case it rang on the channel in force, or on the channel the brief's own rules leave it on (cases listed below).

CHECKOUT: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_94d2bea4-ee6-2, detached at afe1828. git rev-parse --show-toplevel gives that worktree.

TOOLS/CHECK.SH (run once; no other check.sh of mine was running; another agent's ran in wf_255bd5cb-f34-1)
- git status --short before: empty.
- Last lines:
  - "07:23 +8138 ~1: All tests passed!"
  - "test report: 266 suites, 1 skipped test(s), 1 allowed"
  - "coverage: 20085 of 20688 lines = 97.09% (minimum 85%), 198 files under lib/, 8 excluded"
  - Linux integration tests: "02:52 +10: All tests passed!", then "PASS"
  - "exit 0"
- git status --short after: empty. The author ran the check.
- python3 -I tools/gate.py M6: "M6: 11 requirements, 0 not proven".

MUST BE CORRECTED BEFORE THE MERGE
None.

SHOULD BE CORRECTED (LATER)
S1. A read that fails or times out in a new process now moves the alerts it adopted onto the default channel.
- Where: _readTheChoiceOnce, then _followTheChoiceKnown (timer_alerts_wiring.dart:298-322, 929-945).
- SettingsRepository.timerEndChoice turns a failure or a timeout into the VALUE soundAndVibration. _followTheChoiceKnown then sets every adopted alert more than 10 s ahead again on timer-end.
- Probe (vibrationOnly or soundOnly kept, swipe or force-stop, 180 s and 12 s ahead, read failing or timing out): one scheduleExact on timer-end, with no cancel. It rings once on timer-end. The field and the settings screen both say soundAndVibration.
- So the alert is on the channel in force, which the brief's rule ("a read that fails leaves the default") allows. It is not a reason to block.
- But a diver who kept "vibration only" gets a sound because the store answered late. This is the effect of M2 of round 1, by another path. At 2c1f098 the next join reached the same end state, with a cancel as well.
- Recommendation: on a failed read, leave adopted alerts on the channel they were kept on, and keep them exempt at the join, or retry the read once. Tell the device tester.

S2. The `!known` guard of the exemption (timer_alerts_wiring.dart:733) is proven by no test (fault F1). The id restriction is proven by no test either (F4).
- Recommendation: a test where, once the choice is known, a held alert on another choice's channel far ahead is set again at the join.
- A test where, while the choice is not known, the same channel id named in another language is set again.

S3. An alert 3 s ahead at the restart is not adopted, because the start does not set it again inside the 10 s margin (D111 (a)). With a kept choice other than the default and the read answering after the join:
- the join sends "cancel k, scheduleExact k" on timer-end;
- the read answers inside the margin, so the alert stays there and rings on timer-end (the case marked 3s afterJoin in the probes below).
- The brief accepts this: "an alert that is NOT held ... set at once on the channel of the field, as today", and "nearer ... left as it is". After a swipe, though, the original alarm on the kept channel was still pending and would have rung on time.
- Recommendation for later: while the choice is not known, leave alone a pending entry that differs only by a channel of another choice, even when it was not adopted.

S4. The class comment (timer_alerts_wiring.dart:108-126) and cell-reminders.md section 7 say that the read's answer sets again "every alert ... on the channel of another choice". When one such alert exists, _setAgainOnTheChoice also sets again any other held alert whose content differs, for example the same id named in another language. It is harmless (no cancel), but the sentence is incomplete.

S5. S2 of the second review still stands (after a failed read, the default stays for the whole process). So do the S2, S3 and S5 of round 1.

S6. main has moved on (the implementer's merge-base check exits 1). The merge may conflict in docs/step-7.

LENS 1, MY PROBES
Set-up:
- A scratch copy, now deleted.
- The real StartedTimerAlerts and the real SettingsRepository.
- FakeNotifications behind RecordingNotifications, either restarted() (a swipe) or forceStopped().
- A store whose read I hold back, and a controlled clock.
- The process before set the alert 5 min ahead on the channel of the kept choice.

The cases:
- 3 kept choices × swipe or force-stop × 3 distances (180 s, 12 s, 3 s ahead at the restart) × 7 times the read answers:
  - before the join;
  - 1 s after the join;
  - inside the margin (at end − 5 s);
  - after the end;
  - failing;
  - timing out (a limit of 20 ms);
  - never.
- Each case also asks a second join, then rings the alert.

Results:
- R1 (vibrationOnly or soundOnly kept, 180 s, read after the join), swipe and force-stop:
  - the join sends nothing (join:[]);
  - the read sends nothing;
  - it stays pending on the kept channel;
  - it rings once at its moment on the kept channel; "exact".
  - M1 is gone.
- R2 (12 s ahead, read answering 1 s later, or at end − 5 s): the same; it stays on the kept channel and rings once there.
- Read before the join: nothing is sent; the kept channel. It rings once.
- Read after the end: no call after the ring, so no cancel takes it out of the shade. It rings once on the kept channel.
- Read never answering: nothing is sent; the kept channel. It rings once.
- Read failing or timing out (180 s or 12 s): one scheduleExact on timer-end, with no cancel. It rings once on timer-end (S1 above).
- Default kept: every case at 180 s and 12 s sends nothing. At 3 s: "cancel k, scheduleExact k" on timer-end, as in K17b (D111). It rings once.
- 3 s ahead with a kept choice other than the default:
  - read before the join: "cancel k, scheduleExact k" on the kept channel;
  - read after the join, or never: "cancel k, scheduleExact k" on timer-end; it stays there and rings once on timer-end (S3 above).
- A timer started again (a new end 2 min later) while the choice is not known, vibrationOnly or soundOnly, swipe or force-stop:
  - the join sends "cancel k, scheduleExact k" on timer-end at the NEW end;
  - the old end never rings;
  - read 1 s later: scheduleExact on the kept channel; it rings once there at the new end;
  - read at the new end − 5 s, never, or failing: it stays on timer-end and rings once at the new end.
- Two running timers plus one stale alert (slot 3 of run 17, not kept), join before the read, swipe and force-stop, both choices:
  - the only call is "cancel 2000100003", so K18 holds;
  - slots 1 and 2 stay on the kept channel, nothing more after the read, and each rings once there.
- Stale alert with a failed read before the join: the read sets slots 1, 2 and 3 again on timer-end, then cancelStale cancels slot 3. Two stay pending.
- I did not write probes of my own on the simulated plugin side. The implementer's 4 plugin tests (far, and 12 s + 3 s, for each choice) passed in check.sh.

LENS 2, EVERY "MUST" OF BOTH REVIEWS
- Round 1, M1 and M2 (the store read on the path of an alert): scheduleEnd and showNow still use only the field. The continuation adds `final known = _choiceKnown;` and no await. The effect of M2 comes back only through a failed read in a new process (S1).
- Round 1, M3: lib/rules is untouched since 2c1f098.
- Second review, M1: corrected at timer_alerts_wiring.dart:732-736. The exemption comes after the moment check and _stillHeld, with no time test.

LENS 3
(b) S1: done and true.
- load() shows inForce ?? kept ?? default.
- The line is shown only when given != null && kept != null && given != kept.
- keptTimerEndChoice gives null on a failure, a timeout, another type or an unknown word, with one warning.
- There is one test per state the review names.
(c) S3: done.
- cell-reminders.md section 7 has the new item "A new process before the read answers".
- The class comment and the scheduleEnd comment describe the adopted alert.
- The comment the review called false is now true (S4 is a small gap).
- I checked that the payload keeps the group (notification_groups.dart:355-410, 'group').

LENS 4, TESTS
- git diff 2c1f098 afe1828 -- test has no removed line.
- phone_settings_view_model_test gains the getter in its fixture. One setup line (timerEndGivenHere) is added to an existing test; its assertions are unchanged, and S1 requires it.
- New tests are in phone_settings_test, the view model test and timer_end_choice_new_process_test (23).
- git diff 98d5492 afe1828 touches no file of K14 to K18: timer_alerts_wiring_test, run_join*, reminders and integration_test are untouched. The single removed line over the track is an import that was widened.

LENS 5, MY FAULTS (one at a time; I ran test/startup, ui/settings, data/settings, ui/run and reminders)
- F1, the exemption also once the choice is known (`!known` removed): CAUGHT BY NONE (S2).
- F2, the read's answer never sets anything again (_followTheChoiceKnown returns at once): 10 failed. They are in timer_end_choice_first_read_test, and in new_process "another MOMENT" and "other WORDS".
- F3, every held alert exempt while the choice is not known (`(!known)` alone): caught by none. It is masked: _stillHeld compares title, body and opens, so only a channel difference could pass.
- F4, the review's literal correction (no id test): caught by none. This is the false sentence above.
- F5, the not-kept line without `kept != null`: 1 failed, "the read of the SCREEN failed while the alerts hold a choice the screen gave".
- F6, _anyHeldOffTheChoice counting any channel id: 2 failed in run_join_alert_left_test (K18).

NOT SOURCED
- How often, on a phone, the join comes before the one read answers.
- From round 1:
  - what Android does with an alarm-category channel that has no sound, or no vibration;
  - the vibration of a channel below the default importance;
  - the importance "none";
  - three channels grouped under one key;
  - Android 16's screen of a channel.
- The fake knows no minimum delay of Android: "at its moment" proves only what reaches the phone.

FOR THE DEVICE TESTER (before a package carries R17 and R18)
1. For each of the three choices: a timer run to its end with the phone locked and the app in the background. Dump the channel id. Vibration only can be tested on Arnaud's phone only.
2. A change of choice 1 min before an end: it rings once, on time, on the new channel. Less than 10 s before an end: it rings on time, on the old channel.
3. The M1 path. Vibration only kept (again with sound only), a timer started, the app swiped from the recents, opened again and the run screen opened at once. The same after a force-stop.
   - Dump the pending alarm's channel after the restart, after the run screen opens, and a few seconds later.
   - It must stay timer-end-vibration-only and ring once, on time.
   - Repeat with the restart about 12 s before the end.
4. The same, restarted about 3 s before the end. Record the channel and the delay (S3).
5. A cold start with vibration only kept and a timer started at once: it rings once, on vibration-only.
6. "Run again" right after a restart: it rings once at the new end, never at the old one, on the kept channel.
7. The silenced line: it appears when the channel's sound or vibration is turned off in Android's settings, and goes when it is turned back on.
8. The not-kept line never appears after a restart.
9. The redo offer at 1 h, with nothing set (6 h), and with "Off".
10. An update over e231f67 leaves timer-end unchanged.

WHAT I DID NOT REVIEW: the translations; screens on a phone-width device; any Android build.

Questions for Arnaud: none.
