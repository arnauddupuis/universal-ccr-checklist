# Texts wave, the corrections continued: report of the implementer

Saved by the main session on 2026-12-24 from the result of the run wf_27468a54-1cd, whole. Branch texts-wave-corrections, 532eaf1..3fc50a6, check exit 0.

---

STATEMENTS THE CODE PROVED FALSE: none in the brief or the review that this round builds on. I checked M1 in the code. At 532eaf1, abort_dialog.dart _abort called `_timersRun()` (a read of the run) before `before()`. RunTimersJoin.beforeClosing (lib/ui/run/run_join.dart:173-202) first awaits `queue.drained`, then reads the run and stops the timers. So a timer start still in the queue was not seen by the first read. Three things you should know first:
- The persona's start check `git merge-base --is-ancestor main HEAD` gave exit 1. That is expected, because the brief says main has moved on with documents and must not be merged. The four checks the brief asks for all matched: the worktree path, branch texts-wave-corrections, HEAD 532eaf1, a clean status. So I went on.
- Two lines of the sheet are now slightly incomplete. I did not change them, because the brief forbids it.
  - The Shown line of TX686 says "also when the checklist could not be read just before they were stopped". A read that fails AFTER the stop now also leads to TX686.
  - The ARB description of closingNotSavedTimersStopped says the same about "before the stop".
  - Both are still true in every case they name.
- The Shown line of TX662 (timerAlertChannelName) on the sheet still says "given in the language the application shows". That does not hold for a channel that already exists (a36). It is a sheet block, which this round may not touch. It is for the main session.

TOOLS/CHECK.SH on 3fc50a6, run once, with a clean tree and TMPDIR in my scratch folder:
- Python suites: 21 tests OK, 485 OK, 18 OK, 9 OK.
- Flutter tests: "06:39 +8621 ~1: All tests passed!".
- Linux integration tests: "02:05 +10: All tests passed!", then "PASS", then "exit 0".
- Exit code 0. Nothing hung.

COMMITS on texts-wave-corrections, starting from 532eaf1:
- a3ef1af: the abort decides whether timers were stopped once the queue has drained (M1 and S1).
- 69a82e0: the comment of TimerAlertReach.notAvailable and the description of timerAlertChannelName (S3 and S4).
- 3fc50a6: TX9's Shown line (D122 (e), S2).

`git status --short`: empty. Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_1eb3e0db-e51-1.

GIT_OPTIONAL_LOCKS=0 git diff --stat 532eaf1 HEAD:
 docs/content/app-texts.md                  |   2 +-
 docs/step-7/views/app-texts.view.md        |   2 +-
 lib/l10n/app_en.arb                        |   2 +-
 lib/ui/common/timer_alerts.dart            |  10 +-
 lib/ui/run_closing/abort_dialog.dart       |  88 +++++++++++---
 test/completion/outcomes_test.dart         | 180 ++++++++++++++++++++++++++++-
 test/ui/run_closing/abort_cancel_test.dart |  90 ++++++++++++---
 7 files changed, 336 insertions(+), 38 deletions(-)

(a) DONE (a3ef1af).

The way I chose is the review's recommended one: keep the read before `before()`, add a read after it, and compare the two. Compared with the other way (reading only after), the read before is what tells us that a timer was already running before the queue drained. Without it, a record that was already stopped and one that `before()` stopped would look the same.

What changed:
- `_timersRun()` is replaced by `_timers()`. It gives one of three results: a failed read; a run that is unreadable or gone; or a running flag plus the record of each step's timer, taken from `view.stepTimers`.
- The new function `_stopped(earlier, later)` returns true when any of these holds:
  - either read failed;
  - a timer ran at the earlier read (`runningTimerRows`);
  - the earlier read gave a run and the later one does not;
  - a step's record in the later read holds a time held and differs from its earlier record (a missing earlier record counts as different).
- A queued start, or a queued "Run again" followed by a stop, therefore counts.

What the dialog does on TX18, step by step:
1. It reads the run (earlier).
2. It awaits `before()`: the queue drains, then the timers that run are stopped and saved.
3. It reads the run again (later).
4. If `_stopped` is true, it sets `_timersStopped` (which stays set for this dialog) and calls cancelAll at once, before the abort is asked.
5. It writes the abort.
6. If the abort fails, it says TX686 when `_timersStopped` is set, otherwise TX607.
7. If the abort is written and the alerts were not already taken off, it calls cancelAll.

In each case of the letter:
- A start still in the queue: the earlier read shows the step not started. The later read shows a time held, so the timer counts as stopped. cancelAll comes before the abort, and after the scheduleEnd of that start. A failed abort says TX686.
- A timer running at the earlier read: it counts.
- No timer at all: the two records are equal and nothing is running. No cancelAll before the abort, and a failed abort says TX607, as before.
- A read that fails, before or after: this is the safe side. The alerts are taken off and the dialog says TX686, never "Nothing changed". It loses no alert, because `before()` returned, so every timer of a run it read in progress is stopped. It tells nothing false about the timers, because any timer that ran is now stopped and saved. If none ran, TX686 describes no timer: a timer that never ran could not have been stopped.
- `before()` throws something other than RunTimersNotSaved: unchanged, TX607 unless an earlier touch stopped timers.

The order of the alerts:
- The part schedules the start's alert in its microtask chain right after its save ends.
- The closing's cancelAll comes only after the database read, the saves and the second read.
- StartedTimerAlerts serialises its calls (`_serial`, lib/startup/timer_alerts_wiring.dart:759 and :904), so the cancel runs after that schedule.
- The tests check this order: scheduleEnd comes before the last cancelAll.

Tests, all on the real database, in test/completion/outcomes_test.dart, group "a timer started but not yet saved at the abort". Each cites FIELD-45, REQUIREMENTS.md line 92: "The time a test was really held is recorded."
- Probe A: the repository holds the start of R35, which was touched on the screen. The abort is confirmed while the start is held (no abort asked and no time held yet). Then the hold is released and the abort fails. Result: TX686 and not TX607; the alerts seen when the abort was asked end with cancelAll, which comes after the scheduleEnd; the run is still in progress; heldSaves == [(R35, held)], exactly one save.
- The same with the abort succeeding: the unit screen opens; cancelAll comes before the abort and after the last scheduleEnd; the run is aborted; one time held, saved once; one summary of the run in its unit.
- Two timers, R35 saved and R37 in the queue: TX686; cancelAll before the abort; each time held saved once.
- The case with no timer ("an abort that fails with no timer running", TX607, nothing touched) is unchanged and passes.

Tests added in test/ui/run_closing/abort_cancel_test.dart, on the fake repository:
- A start not yet saved, simulated by a beforeClosing that writes a stopped R35: TX686, and cancelAll before the abort.
- The read after beforeClosing fails: TX686 and cancelAll.

(b) DONE (a3ef1af). In "a timer ran …", the fake beforeClosing now replaces the view with R35 stopped (an invented time held of 5 s). The second touch therefore reads no timer that runs. The test now asserts TX686 again at the second failure, and that no second cancelAll was made. These are new assertions; none was weakened.

Planted faults, each restored afterwards; the file was checked byte for byte against its copy:
- F1, the decision taken again from the read before the drain (`_stopped(earlier, earlier)`). These tests failed:
  - abort_cancel: "a timer started but not yet saved …";
  - abort_cancel: "the run cannot be read once beforeClosing returned …";
  - outcomes: probe A (abort fails);
  - outcomes: probe A (abort written: "no alert left").
- F2, the alerts taken off only when the read before saw a timer (or failed). The same four tests failed. The two-timer test passed, as expected, because R35 runs at the read before.
- F3, `_timersStopped = true` removed, so TX607 is said after a timer was stopped. These tests failed:
  - abort_cancel: "a timer ran …";
  - abort_cancel: "a timer started but not yet saved …";
  - abort_cancel: "the run cannot be read once …";
  - abort_cancel: "the run cannot be read before the stop …";
  - outcomes: "A timer running at an abort that fails …";
  - outcomes: probe A (abort fails);
  - outcomes: the two-timer test.
- The review's own F3 (`_timersStopped = false` at the start of each touch) is now caught by abort_cancel "a timer ran: stopped … also at a second failure …". outcomes_test passes with it.

(c) DONE (69a82e0).
- The comment of TimerAlertReach.notAvailable now says that the reach is not known in three cases: NoTimerAlerts; the first read of the permissions has not answered yet (timer_alerts_wiring.dart:397); that read failed (:667). It says that the screen says the application does not know whether the phone will alert, and that the end is shown on the screen (timerReachNotAvailable, app_en.arb:2094).
- The description of @timerAlertChannelName is changed in app_en.arb only. It now reads "in the language the application shows when the channel is created", and says that a channel that already exists keeps its name. The sources it gives:
  - flutter_local_notifications 23.0.4, FlutterLocalNotificationsPlugin.java lines 510-529, and notification_details.dart line 144. I read both myself in ~/.pub-cache: createIfNotExists is the default, and an existing channel is changed only with Update.
  - trip-release-package-17.md, a36.
- The four other ARB files were not changed. Their descriptions of that key are only "Draft, not validated by Arnaud. <language> translation of the English text …" and say nothing that does not hold.
- No text a diver reads changed. `flutter test test/l10n`: +81, all passed, the draft-mark test included. tools/content/tests, which hold the tie: 485 OK.

(d) DONE (3fc50a6). Only the end of TX9's Shown line changed. The reading copy was regenerated with `tools/content/sheet.py view`, and `sheet.py check` exits 0. GIT_OPTIONAL_LOCKS=0 git diff 532eaf1 HEAD -- docs/content/app-texts.md:
diff --git a/docs/content/app-texts.md b/docs/content/app-texts.md
index 4f849eb..21b8f7b 100644
--- a/docs/content/app-texts.md
+++ b/docs/content/app-texts.md
@@ -89,7 +89,7 @@
 - Text: "This translation was not checked by a human diver."
   - Origin: PROPOSED
   - Origin: REQ "I validate the English and the French; the other languages are reviewed by independent agents, and the application says in those languages that the translation was not checked by a human diver."
-- Shown: only in Spanish, German and Polish (plan, A29 c); the application follows the language of the phone (REQUIREMENTS.md, line 38, and Q17); when the diver selects the language: a line of text under the choice, in the colour of the info level (Q8, Q17); when the language of the phone is used: a toast that the diver can dismiss, on the main screen (Q8); the toast is blue (Q21); once dismissed, it never comes back (Q21)
+- Shown: only in Spanish, German and Polish (plan, A29 c); the application follows the language of the phone (REQUIREMENTS.md, line 38, and Q17); when the diver selects the language: a line of text under the choice, in the colour of the info level (Q8, Q17); when the language of the phone is used: a toast that the diver can dismiss, on the main screen (Q8); the toast is blue (Q21); once dismissed, it never comes back (Q21); also on the disclaimer, above its text, in Spanish, German and Polish, with no button (decision D122 (e) of the main session)
 - History: 2026-12-05, the Shown line was rewritten with his answer to Q8 and the part still open is written with the number of Q17, Arnaud: "A warning when the user select the language. If we use its phone language, a dismissible toast inside the application on the main screen."
 - Arnaud:

DECISIONS TAKEN:
- The two-read comparison, with a step's changed record holding a time held counting as stopped. The reason: it catches a start still in the queue and a "Run again" followed by a stop, with no change to the BeforeClosing type or its callers.
- A failed read after beforeClosing, or a run readable before and not after, counts as stopped (the safe side, explained under (a)).
- Of the five ARB files, only app_en.arb had the false sentence, so only it was changed.

WHAT I DID NOT DO:
- S5 and S6 (S6 is the partial RunTimersNotSaved path, whose alerts are still not taken off).
- The TX686 Shown line, the closingNotSavedTimersStopped description and the TX662 Shown line, described above.
- No device or Android build, and no gate.py run.
- One slip: I ran `python3 -m unittest` once without TMPDIR, so it wrote three tempfile folders under /tmp. They were already gone when I checked, and I re-ran with TMPDIR set.
- I deleted my scratch folder at the end.

QUESTIONS FOR ARNAUD: none.
