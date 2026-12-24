# Texts wave, the corrections: review

Saved by the main session on 2026-12-24 from the result of the run wf_1eb3e0db-e51, whole. Commit read: 532eaf1. Verdict: do not merge yet.

---

FIRST: WHAT THE CODE PROVED FALSE
1. The implementer's report for letter (a) says that with no timer running nothing is touched before the abort is written and TX607 is true, and that TX686 is "vacuously true, never false". My probe A shows a case where TX607 ("Could not be saved. Nothing changed.") is shown although a timer was stopped. In that case the alert of the stopped timer is also left pending.
   - The cause is in lib/ui/run_closing/abort_dialog.dart, _abort. The dialog decides `stops` with `_timersRun()` (a read of the run) BEFORE `before()` runs. `before()` is RunTimersJoin.beforeClosing (lib/ui/run/run_join.dart), which first awaits `queue.drained` and only then reads the run and stops the timers.
   - So a timer start that is still in the screen's write queue when the abort is confirmed is not seen by `_timersRun()`. `beforeClosing` then sees the timer and stops it, `stops` stays false, no alert is taken off, and when the abort fails the dialog says TX607.
   - Probe A, real database, start save of R35 held in the repository and abort failing, printed: `said607= 1, said686= 0, RunState.inProgress, TimerRecord(held: 0:00:02.631), heldSaves=[(R35, 0:00:02.631)], alerts=[scheduleEnd(26, …)]`. That is: "Nothing changed" is said, the timer is stopped with 2.6 s held, and its alert is still scheduled with no cancel. The phone will alert at the end of a timer that is shown as stopped.
   - Before this round the alerts were always taken off after `before()`, so this alert left pending is a regression.
2. Letter (g) of the brief asks for "Its Shown line on the sheet says so", but letter (f) forbids touching TX1 to TX19. The key reused is translationNotice (TX9), so the brief contradicts itself. The implementer reported this correctly and left TX9 alone. The main session must decide.
3. The implementer's report says the abort test proves that TX686 is "kept at every later failure of the same dialog". No test proves it. With fault F3 injected (`_timersStopped = false` at the start of each touch), abort_cancel_test.dart and outcomes_test.dart both pass. The fake test's `beforeClosing` is a no-op, so the second touch still reads a running timer and `stops` is true again.

VERDICT: do not merge yet. One path remains where the diver is told something false after a failed abort ("Nothing changed" while a timer was stopped) and where a stopped timer's alert stays pending. The brief names this as a blocker. The fix is small (see "Must be corrected").

TOOLS/CHECK.SH
- Command: `TMPDIR=<scratch>/tmp timeout 3000 tools/check.sh`, run once at 532eaf1, detached in my worktree /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_1eb3e0db-e51-2 (`git rev-parse --short HEAD`: 532eaf1).
- Exit code: 0.
- Last lines: "06:55 +8616 ~1: All tests passed!", the Linux integration tests "02:49 +10: All tests passed!", "PASS", "exit 0".
- Python suites: 21, 485, 18 and 9 tests, all OK.
- The hang the implementer saw in sub_steps_test did not happen in my run.
- `git status --short` was empty before and after.
- Not run: `tools/gate.py` (the brief names no milestone), and nothing on a device.

MUST BE CORRECTED BEFORE THE MERGE
M1. In abort_dialog.dart `_abort`, decide whether timers were stopped AFTER the queue has drained, not from a read made before `before()`.
- Recommended fix: keep the pre-read and read the run again once `before()` has returned. Set `stops` when any step whose record had no time held (or was not started) in the pre-read now holds a time held, or when either read failed. When `stops` is true, take the alerts off at once and set `_timersStopped`.
- Another option: change the order so that `_timersRun()` runs after `before()`, comparing against the records before. Either way, "a timer started but not yet saved" must count.
- Add a test with the real database (as in my probe A): the repository holds the save of a timer start, the abort is confirmed, the hold is then released and the abort fails. Expect TX686, and a cancelAll before the abort.

SHOULD BE CORRECTED (LATER)
S1. Stickiness of TX686 is not tested (fault F3 survives). Make the fake `beforeClosing` of "a timer ran" mark the timer stopped in the fake view, so that the second touch reads no running timer, then assert TX686 again.
S2. TX9's Shown line (letter (g)): the main session has to write it, or allow it to be written: "also on the disclaimer, above its text, in Spanish, German and Polish, with no button (decision D122 (e))".
S3. The doc comment of TimerAlertReach.notAvailable in lib/ui/common/timer_alerts.dart still says the screen says that the phone will not alert. That is stale now that TX541 says "does not know". The implementer reported this.
S4. The ARB description of timerAlertChannelName still says "Given in the language the application shows". That does not hold for an existing channel (a36).
S5. After a failed abort, the timer that the abort stopped shows "Critical warning: The test was stopped before its duration." on the run screen. I saw this in probe B. It was not caused by the diver's Stop. This behaviour existed before (D61 (h)) and the text is right, but the diver may find it surprising. Worth a line in the device notes.
S6. The partial failure where `beforeClosing` throws RunTimersNotSaved after some saves succeeded existed before this round: those timers are stopped and their alerts are not taken off. The implementer reported it.

EACH CHANGED TEXT, READ AGAINST THE CODE
- TX607 closingNotSaved: the text is unchanged. Its Shown line is true, except on the race path of M1.
- TX686 closingNotSavedTimersStopped (new): true when it is shown. Probe B shows that back on the checklist the timer shows "Held 0:02 of 60 s" and "Run again", the record holds the time held, and the alerts were taken off. So the Shown line's "the diver finds those timers stopped with their time held" is true.
  - fr, es, de and pl say the same as the English.
  - The new block is origin PROPOSED, the last of "## Interface texts", with an empty "Arnaud:" line.
- TX663 timerAlertChannelDescription: "The alerts at the end of the timer of a checklist step." It makes no promise.
  - I checked the plugin source (flutter_local_notifications 23.0.4) myself:
    - FlutterLocalNotificationsPlugin.java lines 510-529, canCreateNotificationChannel: an existing channel is changed only with the action Update.
    - notification_details.dart line 144: the default is createIfNotExists.
    - createNotification at lines 276-281 creates the channel when a notification is built.
    - No code in lib/ calls createNotificationChannel or sets channelAction.
  - So the channel "timer-end" on his phone is not touched. The Shown line says that an existing channel keeps its earlier words, which matches trip-release-package-17.md a36.
  - The two other channel descriptions promise nothing and are unchanged. The four translations are faithful.
- TX643 historyRecordUnreadable: it matches record_screen.dart:
  - `_unreadable` shows RecordHead with readable false: the outcome, the abort reason line (the reason, or historyNoAbortReason), the date, the unit;
  - RecordHashNotice shows nothing when the fingerprint matches;
  - then the recorded warnings.
  - The translations are faithful; the word for the unit is the existing one in each language (Appareil, Equipo, Gerät, Urządzenie).
- TX122 settingsRemindersSettingsFailed: it no longer names a path. The row opens the app's notification settings (cell_reminders_wiring.dart openSystemSettings, then openSettings). The text is true, and the four translations say the same.
- TX541 timerReachNotAvailable: "does not know … the end is shown on this screen". This is true for each case where the reach is notAvailable:
  - the start value of `_reach` (timer_alerts_wiring.dart line 397);
  - a failed read (line 667);
  - NoTimerAlerts.
  - The Shown line is true: `refresh()` is called again at start_up.dart line 316. The translations are faithful.
- TX547 and TX550 Shown/Placeholder: they match database_runs_repository.dart `_positiveChecks` (Off gives no rows; the diver's whole hours only when GR3 is usable) and redo_offer.dart withDiversDelay.
- TX559 and TX560 Placeholder: "already cut" matches the checker's sources.
- The sheet:
  - Only the hunks for the header, TX122, TX541, TX547, TX550, TX559, TX560, TX607, TX643, TX663 and TX686 changed.
  - No "Arnaud:" or "History:" line changed, apart from the new empty "- Arnaud:" of TX686.
  - TX1 to TX19 and the questions are untouched.
  - test/data/format/kept/app-texts.json and input_data/ are unchanged (the diff --stat is empty).
  - The tie passes.
- Letter (h): S1 is true (U9 at questions-for-arnaud.md line 161: "Yes, if the disclaimer changes it should be shown again."), and the S5 comment is right. For S2, the new `_expectNotCut` checks the text is not cut.
- Letter (g):
  - disclaimer_screen.dart shows NoticeBox(translationNotice) only when saysTranslationNotChecked(the shown language), that is es, de and pl.
  - Tests run on a 360x640 window at 1.0 and 2.0 in all five languages. 2.0 is the project's largest size (smallPhoneAt). They check that the notice is above the text, the text is not cut, and "Accept" is reached whole and opens home.
  - The REQUIREMENTS.md sentence is quoted correctly (line 38).

MY PROBES (in a copy of the project, now deleted; real database, outcomes_test harness)
- Probe A, a start still in the queue, then the abort fails: TX607 is said falsely, the timer is stopped with 2.6 s held, and its alert stays pending. FAILS (M1).
- Probe B, one timer running, the abort fails, then "Back to the checklist", then a second abort succeeds:
  - TX686 is said and cancelAll is called;
  - the screen shows the timer stopped ("Held 0:02 of 60 s", "Run again");
  - the second abort is written with the same record, one time held saved once, then cancelAll again.
  - OK.
- Probe C, two timers running, the abort fails then succeeds: TX686 is said, each time held is saved once, the records are unchanged after the abort, and the calls are cancelAll, cancelAll. OK.
- No timer running: covered by the implementer's tests, which I read. TX607 is said, nothing is written, no cancelAll.

MY FAULTS AND WHAT CAUGHT THEM
- F1, the notice shown in every language: caught by disclaimer_test PLAT-35 (en and fr, 4 failures).
- F2, a failed pre-read counted as "no timer ran": caught by abort_cancel_test ("the run cannot be read before the stop").
- F3, TX686 not kept for the dialog: NOT CAUGHT (abort_cancel_test and outcomes_test both pass), see S1.
- F4, the alerts not taken off after a successful abort with no timer: caught by abort_cancel_test (TX18 and others).
- F5, the Text of TX686 on the sheet changed: caught by test_app_texts_tie (block TX686) and TheTieFails.test_the_real_files_pass.

FOR THE DEVICE TESTER
1. Disclaimer:
   - Clear the data or make a new install.
   - In Spanish, German and Polish, at 100% and at the largest text size: photograph the notice above the four sentences, then scroll to "Accept" and touch it.
   - In English and French: no notice.
2. TX663: on a new install, let one timer end, then open Android's page for the channel "Timer alerts" and photograph its description. A phone that already holds the channel keeps its old words; that is expected, and worth recording.
3. Abort from the menu with a timer running:
   - The abort lands on the unit screen with its notice, and no alert rings afterwards.
   - A failed write cannot be made on a device.
4. TX541 may show briefly when the run screen opens: photograph it if it is seen.

WHAT I DID NOT REVIEW
- The Polish beyond a plain reading.
- The regenerated reading copy docs/step-7/views/app-texts.view.md, line by line. check.sh passed.
- Any Android build.

QUESTIONS FOR ARNAUD: none.
