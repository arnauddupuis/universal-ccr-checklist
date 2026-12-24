# Answers of 2026-12-23, the settings track continued a second time: report of the implementer

Saved by the main session on 2026-12-23 from the result of the run wf_94d2bea4-ee6, whole. Branch answers-t1-settings, 2c1f098..afe1828, check exit 0.

---

FIRST: WHAT THE CODE PROVED FALSE OR NEEDED CORRECTING
- I checked the review's M1 in the code at 2c1f098 and it is true. The held branch of scheduleEnd builds `same` with _choiceNow (soundAndVibration while the read has not answered). An adopted alert on timer-end-vibration-only therefore differs from it. _nearOnItsChannel is false when the alert is more than 10 s ahead, so the join ran "cancel k, scheduleExact k" on timer-end. Its comment ("left alone ... set by this process or again by its start") was false in that case.
- The review proposed "_nearOnItsChannel without the time test" as the correction. Built literally, it breaks an existing K15 test: timer_alerts_wiring_test.dart "the WHOLE content is compared, its channel too". In that test the same channel id named in another language must still be set again. So the exemption I built covers only a channel of ANOTHER CHOICE: a different channel id, in the timers' group, with the same key, title, body, opens and moment.
- One gap in the second part that the review did not name: when the read answered the choice already in force, the code returned at once (`if (read == _choiceNow) return;`). An alert left alone on another choice's channel would then have stayed there.
- Setup check: "git merge-base --is-ancestor main HEAD" exits 1. That is expected, since the brief says main has moved on. The other four checks gave the expected values (toplevel, answers-t1-settings, 2c1f098, clean tree).

TOOLS/CHECK.SH on afe1828, clean tree, run once on that commit
- "08:39 +8138 ~1: All tests passed!"
- "test report: 266 suites, 1 skipped test(s), 1 allowed"
- "coverage: 20084 of 20688 lines = 97.08% (minimum 85%), 198 files under lib/, 8 excluded"
- Linux integration tests: "02:05 +10: All tests passed!", then "PASS"
- exit 0
- An earlier run on 750adee exited 1. Two K18 tests in test/ui/run/run_join_alert_left_test.dart failed: "Expected: ['cancel 2000100031'] Actual: ['scheduleExact 2000100090', 'cancel 2000100031']". My new trigger had moved a timer-key alert of another run that sits on a fixture channel. I fixed the code in afe1828 and left the test unchanged.
- python3 -I tools/gate.py M6: "M6: 11 requirements, 0 not proven".

COMMITS (on answers-t1-settings; no amend, merge or push)
- 2090101: M1 and S3.
- 750adee: S1.
- afe1828: the answer of the read only sets again an alert on another of the three channels.

git status --short: empty.

GIT_OPTIONAL_LOCKS=0 git diff --stat 2c1f098 HEAD
 docs/step-7/cell-reminders.md                      |   3 +-
 docs/step-7/shell-settings.md                      |   2 +-
 lib/data/settings/settings_repository.dart         |  39 +-
 lib/data/settings/timer_end_choice.dart            |   7 +
 lib/startup/timer_alerts_wiring.dart               | 122 ++++-
 lib/ui/settings/phone_settings_view_model.dart     |  20 +-
 test/data/settings/phone_settings_test.dart        |  36 ++
 .../startup/timer_end_choice_new_process_test.dart | 596 +++++++++++++++++++++
 .../settings/phone_settings_view_model_test.dart   |  66 +++
 9 files changed, 845 insertions(+), 46 deletions(-)

(a) M1: DONE (2090101, afe1828), in lib/startup/timer_alerts_wiring.dart.
What I built:
- scheduleEnd captures `known = _choiceKnown` together with `choice = _choiceNow`.
- A held alert is left alone when `!known && _ofAnotherChoice(held.content, same)`, with no time test, still after the moment check and _stillHeld. _ofAnotherChoice is _onlyItsChannelDiffers (the old _nearOnItsChannel without its time test) plus a different channel id.
- When the read answers (any value) or fails, with no choice from the screen: the field is set, and _followTheChoiceKnown is queued. It runs _setAgainOnTheChoice (unchanged: more than 10 s ahead, set again with no cancel; nearer or rung, left as it is) only if a held alert is on the channel of another of the three choices. Otherwise nothing reaches the phone.
- Once the choice is known, scheduleEnd and the rule of a change are as in the second part. An alert that is not held is set at once on the field's channel, as before.

Tests: test/startup/timer_end_choice_new_process_test.dart, 23 tests.
- Real wiring, real SettingsRepository, FakeNotifications restarted() and forceStopped(), the store read held back.
- Kept vibrationOnly and soundOnly, each after a swipe and after a force-stop:
  - far ahead;
  - 12 s ahead with the read answering 3 s later, then a second join;
  - another MOMENT (a timer started again);
  - other WORDS.
- The default kept, swipe and force-stop: the exact list of calls.
- On PluginNotifications over a simulated Android side, whose entries outlive the process: vibrationOnly and soundOnly, far and 12 s+3 s.
- The getter timerEndGivenHere.

What reaches the phone, call by call:
- Fake, kept vibrationOnly or soundOnly (swipe or force-stop), far ahead:
  - refresh: start (sets the summary and the child again on the kept channel), setAgainAtStart, isPermitted, canScheduleExact;
  - join: start, isPermitted, canScheduleExact, pending; no cancel, no scheduleExact;
  - read answers: nothing (refresh: start, isPermitted, canScheduleExact);
  - it rings once on the kept channel, never before its moment; no summary cancel.
- Same, 12 s ahead, read 3 s later: the same calls; the second join reads only; it stays on the kept channel and rings once.
- Another moment while the choice is not known:
  - join: "cancel k, scheduleExact k" on timer-end at the new end;
  - read: "scheduleExact k" on the kept channel, no cancel;
  - the old end never rings; it rings once at the new end on the kept channel.
- Other words: "cancel k, scheduleExact k" on timer-end; after the read it ends on the kept channel and rings once. The exact calls after the read are not asserted in this test, only the ring channel.
- Default kept, exactly: start, setAgainAtStart, isPermitted, canScheduleExact | start, isPermitted, canScheduleExact, pending | start, isPermitted, canScheduleExact (the refresh after the answer). It rings once on timer-end.
- Plugin side:
  - at the start of the new process: "zonedSchedule <summary> <kept>", then "zonedSchedule <child> <kept>";
  - the join and the answer add no cancel and no zonedSchedule;
  - it rings on the kept channel and nothing stays stored.

Fault 1, the held alert cancelled again at the join while the choice is not known (the exemption disabled): 12 failed in test/startup, test/ui/settings and test/data/settings. They are the 8 fake tests "an alert far ahead ... NO cancel and NO schedule reach the phone at the join" and "an alert 12 s ahead, the read answering 3 s later ..." (both choices, swipe and force-stop), and the 4 plugin tests "... the join sends NO cancel and NO zonedSchedule ...".

Fault 2, an alert with another MOMENT left alone while the choice is not known: 4 failed, "a timer started again (another MOMENT) while the choice is not known: cancelled and set at its new end ..." (vibrationOnly and soundOnly, swipe and force-stop).

The faults were measured on 750adee. afe1828 touches other lines.

(b) S1: DONE (750adee).
- TimerEndChoiceFollower.timerEndGivenHere: StartedTimerAlerts returns _chosen.
- SettingsRepository.keptTimerEndChoice(): null when the read fails, times out, finds another type or an unknown word, logged as before. timerEndChoice() is now keptTimerEndChoice() ?? soundAndVibration, with the same behaviour and logs.
- PhoneSettingsViewModel.load:
  - shown = inForce ?? kept ?? soundAndVibration;
  - notKept = given != null && kept != null && given != kept.
- Tests in phone_settings_view_model_test.dart, one per state:
  - the alerts' read failed (the default in force, vibrationOnly kept): no line;
  - the screen's read failed, the alerts read vibrationOnly: no line;
  - the screen's read failed while the alerts hold a choice given here: no line;
  - the screen's read failed and the alerts have not read yet: default, no line;
  - given and kept: no line.
- One test in phone_settings_test.dart for keptTimerEndChoice.
- Fault 3, the not-kept line shown when the alerts' read failed: 1 failed, "the read of the ALERTS failed (the default in force, no choice given), "vibrationOnly" kept: the choice in force shown, no line".

(c) S3: DONE (2090101, afe1828).
- docs/step-7/cell-reminders.md section 7 has a new item, "A new process before the read answers". The S1 sentence is added to the item "What the settings screen says".
- The class comment of StartedTimerAlerts and the scheduleEnd comment now say what a new process does before the read answers. The "already pending ... left alone" item now notes the channel exception.
- docs/step-7/shell-settings.md has the S1 rule.

EXISTING TESTS CORRECTED
- phone_settings_view_model_test.dart, fixture _Alerts: gains `timerEndGivenHere`, which the interface now requires.
- phone_settings_view_model_test.dart, the test "the screen opened again shows THE CHOICE IN FORCE ... with the line that it is not kept when it differs": one setup line added (`alerts.timerEndGivenHere = vibrationOnly`), because the line now needs a choice given here (S1). No assertion changed.
- The tests of K14 to K18 are unchanged. No ARB key was added.

NOT SOURCED
- Whether, on a phone, the join comes before the one read answers, so how often M1 happened.
- The items of round 1 still stand:
  - what Android does with an alarm-category channel with no sound or with no vibration;
  - the vibration of a channel below the default importance;
  - the importance "none";
  - three channels grouped under one key;
  - Android 16's channel screen.

FOR THE DEVICE TESTER (before a package carries R17 and R18)
1. For each of the three choices, a timer run to its end with the phone locked and the app in the background. Dump the channel id. Vibration only can be tested on Arnaud's phone only.
2. A change of choice 1 min before an end: it rings once, on time, on the new channel. A change less than 10 s before an end: it rings on time, on the old channel.
3. The M1 path. Vibration only kept (and again with sound only), a timer started, the app swiped from the recents, started again and the run screen opened at once. The same after a force-stop.
   - Dump the pending alarm's channel after the restart, after the run screen opens, and after a few seconds.
   - It must stay timer-end-vibration-only and ring once, on time.
   - Repeat with the restart about 12 s before the end.
4. A cold start with vibration only kept and a timer started at once: it rings once on vibration-only.
5. "Run again" of a timer right after a restart with vibration only kept: it rings once at the new end, never at the old one, on vibration-only.
6. The silenced line: turn off the channel's sound or vibration in Android's settings and return to the app; the line appears. Turn it back on; the line goes.
7. The not-kept line:
   - it must not appear after a restart with vibration only kept;
   - it appears only after a choice whose write failed (not producible on a device without a fault).
8. The redo offer at 1 h, with nothing set (6 h), and with "Off".
9. An update over e231f67: timer-end is unchanged.

DECISIONS TAKEN
- The exemption covers only a channel of ANOTHER CHOICE (a different id). A same-id channel named in another language is handled as in K15, which keeps that K15 test true.
- The answer of the read applies the rule of a change whenever a held alert is on another of the three channels, also when it answers the choice already in force. A failed read does the same toward the default. Reason: the alert ends on the channel in force, set again with no cancel. Before this, a later join would have cancelled it and set it again.
- An alert under a timer key on a channel that is none of the three does not trigger that rule (afe1828).
- When the rule runs, _setAgainOnTheChoice is unchanged: it also sets again any other held alert whose content differs, as in the second part.
- keptTimerEndChoice reads an unknown word as "not known" (null), not as the default, so the not-kept line is not shown on it.

WHAT I DID NOT DO
- Nothing outside the three letters.
- No ARB change, no Android build, no device run, no change in lib/platform/notifications.
- I did not merge main.
- My scratch folder is deleted.

Questions for Arnaud: none.
