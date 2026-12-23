# Answers of 2026-12-23, the settings track continued: report of the implementer

Saved by the main session on 2026-12-23 from the result of the run wf_24089a79-74a, whole. Branch answers-t1-settings, 6ca1c05..2c1f098, check exit 0.

---

FIRST: WHAT THE CODE SHOWED AGAINST THE BRIEF OR THE REVIEW
1. One fix in the review would bring M1 back if taken literally. The review says "Read the kept choice once, in _begin(), into a field". scheduleEnd and showNow both await _begin(). So a read awaited inside _begin() would still put the store on the path of the first alert. I start the read in _begin() and do not await it.
2. The read cannot start in the constructor. lib/startup/start_up.dart builds StartedTimerAlerts (around line 189) before WidgetsFlutterBinding.ensureInitialized() (inside body:). The first call that reaches the phone starts the read: in production that is the refresh that followTheForeground() starts just after the binding is initialised.
3. Every other premise held when I checked it in the code:
   - the read inside scheduleEnd sat after the "moment passed" check and before cancel(key) (old lines 627, 631, 661);
   - in withDiversDelay (old redo_offer.dart:170-186) an undecided or decimal GR3 still got the diver's delay;
   - PhoneSettingsViewModel.load showed the kept value while _chosen won in the alerts (P3);
   - the sentence "a change of the choice never loses an alert" is in cell-reminders.md section 7.

TOOLS/CHECK.SH ON MY LAST COMMIT 2c1f098 (clean tree)
- Run with "timeout 3000" in the background, because the foreground limit of one call is 600 s. No other check.sh was running in this worktree, and I changed no file while it ran.
- Last lines:
  - "06:20 +8109 ~1: All tests passed!"
  - "test report: 265 suites, 1 skipped test(s), 1 allowed"
  - "coverage: 20060 of 20663 lines = 97.08% (minimum 85%), 198 files under lib/, 8 excluded"
  - Linux integration tests: "02:03 +10: All tests passed!", then "PASS"
  - exit=0
- An earlier run on ee5dec0 also exited 0.
- "python3 -I tools/gate.py M6" printed "M6: 11 requirements, 0 not proven".

WORKTREE, BRANCH, COMMITS
- Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_56b4d465-14e-1. Branch: answers-t1-settings. Started from 6ca1c05.
- The starting checks gave the toplevel, the branch, 6ca1c05 and an empty status, as the brief expects. "git merge-base --is-ancestor main HEAD" gives 1 because main has moved on, as the brief says.
- Commits:
  - 71e5ab2 M3 and S4
  - d940e56 M1, M2, S1 (code and docs)
  - ee5dec0 the tests of M1, M2 and S1
  - 2c1f098 the comment of the channel getter
- git status --short: empty.

GIT_OPTIONAL_LOCKS=0 git diff --stat 6ca1c05 HEAD:
 docs/step-7/cell-reminders.md | 6 +-
 docs/step-7/shell-settings.md | 6 +-
 .../repositories/database_runs_repository.dart | 10 +-
 lib/data/repositories/run_view.dart | 11 +
 lib/data/settings/timer_end_choice.dart | 6 +
 lib/rules/redo_offer.dart | 43 +-
 lib/startup/timer_alerts_wiring.dart | 351 ++++++-----
 lib/ui/settings/phone_settings_view_model.dart | 14 +-
 test/rules/redo_offer_diver_delay_test.dart | 10 +-
 test/startup/timer_end_choice_first_read_test.dart | 657 +++++++++++++++++++++
 .../settings/phone_settings_view_model_test.dart | 31 +
 test/ui/settings/settings_phone_sections_test.dart | 35 ++
 12 files changed, 998 insertions(+), 182 deletions(-)
Most of the 351 lines of timer_alerts_wiring.dart are dart format re-indenting scheduleEnd. Its logic changed in one line only: "final choice = _choiceNow;" replaces "await _readTheChoice();", and that choice is passed to _content.

(a) M1 AND M2: DONE (d940e56; tests ee5dec0)
- The choice in force is the field _choiceNow, and nothing on the path of an alert reads the store:
  - scheduleEnd and showNow take the field once and do no input or output for it;
  - _readTheChoice was removed;
  - _readTheChoiceOnce starts the one read at the first _begin() and never awaits it.
- When the read answers:
  - if the screen has given no choice and the answer differs from the field, the field takes it, and one job is queued that moves the held alerts by the rule of a change (_setAgainOnTheChoice);
  - an answer that equals the default queues nothing.
- A read that fails, or that the repository gives up on after its limit, leaves soundAndVibration (REQUIREMENTS.md line 92). It is logged once: by the repository (_readOrNull), or by choiceReadFailed when the reader itself throws.
- followTimerEndChoice sets _chosen and _choiceNow at once, then queues _setAgainOnTheChoice. That function is shared with the read and:
  - sets again only an alert more than setAgainAtStartMargin (10 s) ahead, with no cancel;
  - leaves an alert nearer, or one whose moment has passed (it has rung), as it is.
- New getter TimerEndChoiceFollower.timerEndInForce: null until the choice is known.

What reaches the phone, call by call (RecordingNotifications on the fake; the method channel on the simulated plugin side):
- Default choice (nothing kept): the same calls as before the round. First alert: start, setAgainAtStart, cancel k, isPermitted, scheduleExact k. When the read answers there is no further call (test "the default kept: nothing more reaches the phone").
- P1, end 1 s ahead, read of 1.5 s:
  - at once: cancel k, scheduleExact k on timer-end;
  - it rings at its moment;
  - when the read answers (default or vibrationOnly): no cancel, no schedule, and it stays in the shade.
  - On the plugin side the same: zonedSchedule at once on timer-end; after the answer, no zonedSchedule, cancel or show.
- An alert asked before the read answers:
  - far ahead: cancel k, scheduleExact k on timer-end; then, when the read answers vibrationOnly, one more scheduleExact k on timer-end-vibration-only at the same moment, with no cancel of the child or of the summary;
  - inside the margin: nothing after the first two calls.
- P2, vibrationOnly read, then a store that hangs: the join asks again and nothing reaches the phone (left alone); new alerts go on vibration-only; the store is read once.
- A store that fails at the start: cancel k, scheduleExact k on timer-end; one warning.
- A store that hangs at the start (limit of 60 ms in the test): the same two calls at once; after the limit, nothing more and one warning.
- A choice changed with an alert far ahead: scheduleExact k on the new channel, no cancel. Inside the margin: nothing.
- An alert that has rung: nothing from a change, from the late answer of the read, or from the join after the end (notScheduled). It stays in the shade, and no summary is cancelled.
- The tests of K14 to K18 and of the first round passed unchanged.

Tests: test/startup/timer_end_choice_first_read_test.dart, 16 tests, all through the real StartedTimerAlerts and SettingsRepository:
- 13 on FakeNotifications behind RecordingNotifications: P1 (two answers), P2, a store that fails, a store that hangs, one read in the whole life of the alerts, far ahead and inside the margin before the answer, the screen's choice beats a late answer, the default sends nothing more, a change far ahead, a change inside the margin, an alert that has rung;
- 3 on PluginNotifications over a simulated Android method channel (a test fixture modelled on FlutterLocalNotificationsPlugin.java 23.0.4, as test/reminders/cell_reminders_old_package_test.dart is): P1, far ahead, inside the margin.
- The tests name FIELD-44 and FIELD-43 beside REQUIREMENTS.md line 92.

(b) M3: DONE (71e5ab2)
- withDiversDelay uses the diver's delay only when readRedoOfferDelay(cellTypes) is RuleUsable. Otherwise it gives the rows back unchanged, so there is no offer.
- The test redo_offer_diver_delay_test.dart (the undecided and 2.5 h case) now expects the same rows and no offer at 2 h or at 400 days. Its title says why: an undecided rule still waits for a question to Arnaud.
- The comment of _positiveChecks in database_runs_repository.dart and the sentence of shell-settings.md were updated to match.

(c) S1: DONE (d940e56; tests ee5dec0)
- The two corrections the review offers:
  - the view model takes the choice in force from the follower: I built this one;
  - the alerts drop _chosen when the write failed: not built.
- Why: the choice stays applied for the process, as settingsNotKept says ("Applied now, but it could not be kept: it will be lost when the application closes."). The screen then shows what the alerts really use.
- load() shows timerEndInForce when it is known, else the kept value. It sets timerEndNotKept when the two differ.
- Tests:
  - P3 in settings_phone_sections_test: a write fails on vibrationOnly, the screen is closed and opened again; it shows vibrationOnly with the settingsNotKept line, and the alert posts on timer-end-vibration-only;
  - two view model tests: the choice in force differs from the kept one; it is equal, or not known yet.
- Known edge: if the read of the alerts failed and the read of the screen succeeded, the screen shows the default in force with the not-kept line.

(d) S4: DONE (71e5ab2). The comment on RunView.positiveChecks now says what the rows carry:
- with a diver's delay: that delay, only with a usable GR3;
- with "off": an empty list;
- with nothing set: GR3;
- for a closed run: GR3 (redoOfferAt asks for a run in progress).

(e) DONE (d940e56). cell-reminders.md section 7:
- "Which channel an alert takes" now describes the field, the one read and what happens to an alert asked before it;
- the false sentence is replaced by: a change, and the answer of the read, never cancel an alert; they only set again, with no cancel, one more than 10 s ahead; an alert that has rung is never taken out of the shade (D108 (c));
- the screen shows the choice in force.
shell-settings.md was updated to match.

PLANTED FAULTS (one scratch copy, now deleted). The 7 test files of the round were run after each fault, 244 tests:
1. The store read again inside scheduleEnd: 11 failed. Among them:
   - P1, both variants: "Expected: ['cancel 2000100001', 'scheduleExact 2000100001'] Actual: []";
   - P2;
   - the failing store: "has length of <2>";
   - the hanging store;
   - the read-once test: "Expected: <1> Actual: <4>";
   - far ahead before the answer; inside the margin; the change far ahead;
   - the two plugin tests: "Expected: not null Actual: <null>", and "does not contain 'zonedSchedule 2000100001 timer-end-vibration-only'".
2. The field not updated by followTimerEndChoice: 9 failed:
   - 5 in timer_end_choice_wiring_test ("Expected: 'timer-end-vibration-only' Actual: 'timer-end'");
   - 2 in the new file;
   - 2 screen tests, P3 among them ("Actual: TimerEndChoice.soundAndVibration").
3. An alert inside the margin set again on a change: 8 failed:
   - P1 vibrationOnly: "Actual: ['cancel 2000100001', 'scheduleExact 2000100001', 'scheduleExact 2000100001']";
   - 2 in timer_end_choice_wiring_test;
   - inside the margin before the answer; the change inside the margin; the alert that has rung;
   - plugin P1; plugin inside the margin.
4. The diver's delay used with an undecided GR3 (the old generalRuleById test put back): 1 failed, redo_offer_diver_delay_test "...NONE with the diver's delay either", "Expected: same instance as [...]".
5. An extra fault: S1 reverted in load(). 2 failed: the view model test "shows THE CHOICE IN FORCE" and the screen P3.

EXISTING TESTS CORRECTED (wrong lines only, no assertion weakened)
1. test/rules/redo_offer_diver_delay_test.dart: the undecided and decimal case. It expected an offer at 2 h; it now expects the same rows and no offer (M3, as the brief and the review ask).
2. test/ui/settings/phone_settings_view_model_test.dart: the fixture _Alerts gains the field "TimerEndChoice? timerEndInForce" (null by default), because the interface gained the getter. No assertion changed.
Everything else is additions.

NOT SOURCED
- The items already listed in round 1 still hold: what Android does with an alarm-category channel with no sound or no vibration; the vibration below the default importance; importance "none"; grouping across three channels under one key; Android 16's channel screen.
- That a SharedPreferencesAsync call made before WidgetsFlutterBinding.ensureInitialized would fail is NOT SOURCED. I did not rely on it either way: the read starts only after a phone call.

FOR THE DEVICE TESTER (before a package carries R17 and R18)
1. Each of the three choices, then a timer run to its end with the phone locked and the app in the background:
   - Sound and vibration: as today, on timer-end;
   - Sound only: it sounds and does not vibrate;
   - Vibration only: it vibrates and does not sound (only on Arnaud's phone).
   Record the channel id in the dumps.
2. A change of choice with an alert 1 min ahead: it rings once, on time, on the new channel. A change less than 10 s before an end: it rings on time, on the old channel.
3. A cold start with "vibration only" kept and a timer started at once: the alert is on vibration-only (or set at once on timer-end and moved when more than 10 s ahead). It rings once.
4. The silenced state on the settings screen: turn off the sound or the vibration of the channel in force in Android's settings, come back, and the line appears; turn it back on, and the line goes.
5. The offer to redo the positive check at a chosen delay (1 h), with nothing set (6 h), and with "Off".
6. An update over e231f67: timer-end is unchanged.

DECISIONS TAKEN
- The one read starts at the first call that reaches the phone (the first _begin) and is never awaited.
- An alert asked before the read answers is set at once on the default channel. When the read answers another choice, it is set again only when more than the margin ahead (the rule of K17 and K18); otherwise it stays where it is.
- A choice the screen gave beats a late answer of the read.
- The view model shows the choice in force through the new getter timerEndInForce (S1, the first correction of the review).

WHAT I DID NOT DO
- S2, S3 (the header of app_texts_keys_without_block.txt), REQUIREMENTS.md, the cells screens, judge_run.dart, the closing of a run.
- No ARB key added.
- No device, no Android build.
- No advisor call.

QUESTIONS FOR ARNAUD: none.
