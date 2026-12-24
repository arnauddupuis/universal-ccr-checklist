# Round K19 continued: report of the implementer

Saved by the main session on 2026-12-23 from the result of the run wf_8a00ab84-a01, whole. Branch trip-k19, 48f6fb0..f2960a0, check exit 0.

---

FIRST: SENTENCES THE CODE PROVED FALSE
- None in the brief or the review about what the code does. I checked M1 in the code: `_SeenOutcomeNoticeState.didUpdateWidget` scrolled only when `widget.text != oldWidget.text`. Each of the four view models sets `_outcome = null`, then sets the new outcome after `await runWrite`: cell_view_model.dart `_write`, remove_cell_view_model.dart `save`, change_cell_view_model.dart `change`, cell_form_view_model.dart `_write` and the counting branch of `save`. My new tests reproduce the failure: see fault 1.
- The pre-flight check passed: toplevel = the worktree, branch trip-k19, HEAD 48f6fb0, status empty. `git merge-base --is-ancestor main HEAD` exits 1. That is expected, because the brief says main has moved on with documents. I did not merge main.
- One more point, beside S6. plugin_notifications.dart line ~605 cites `getNotificationChannels` at "lines 2412 to 2480". In FlutterLocalNotificationsPlugin.java 23.0.4, `getNotificationChannels` runs 2412-2429 and `getMappedNotificationChannel` runs 2431-2486, so the citation stops mid-statement. docs/step-7/cell-reminders.md line 193 also still says "lines 1382 to 1436". I did not change either: the brief allows one citation only, and the doc is not my file.

TOOLS/CHECK.SH on f2960a0 (run once, TMPDIR in my scratch): exit 0. Last lines:
- "06:32 +8505 ~1: All tests passed!"
- "test report: 275 suites, 1 skipped test(s), 1 allowed"
- "coverage: 20326 of 20929 lines = 97.12% (minimum 85%), 200 files under lib/, 8 excluded"
- content tests: "Ran 477 tests ... OK", "Ran 18 tests ... OK", "Ran 9 tests ... OK"
- integration: "02:04 +10: All tests passed!"
- "PASS"
- "exit 0"

COMMITS (on trip-k19, after 48f6fb0):
- a39b21f K19 after its review, M1: the box is brought into view at the end of every write, told by its outcome object
- 110f965 K19 after its review, S1: the test of the guard after a failed read and a screen choice
- f2960a0 K19 after its review, S6: setupNotificationChannel ends at line 1437

git status --short: empty.

GIT_OPTIONAL_LOCKS=0 git diff --stat 48f6fb0 HEAD:
 .../notifications/plugin_notifications.dart        |   2 +-
 lib/ui/cells/cell_form_screen.dart                 |   1 +
 lib/ui/cells/cell_parts.dart                       |  25 ++-
 lib/ui/cells/cell_screen.dart                      |   8 +
 lib/ui/cells/change_cell_screen.dart               |   1 +
 lib/ui/cells/remove_cell_screen.dart               |   1 +
 .../startup/timer_end_choice_failed_read_test.dart |  50 +++++
 test/ui/cells/refusal_in_view_test.dart            | 230 +++++++++++++++++++++
 8 files changed, 312 insertions(+), 6 deletions(-)

(a) M1: DONE (a39b21f)
- What I built: `SeenOutcomeNotice` takes a new required `outcome` (Object?). didUpdateWidget scrolls when `text != null && !identical(widget.outcome, oldWidget.outcome)`, still after the frame (addPostFrameCallback + ensureVisible, keepVisibleAtEnd).
- Why identity fits all four view models: every write calls `runWrite`, which returns a NEW WriteDone/WriteRefused/WriteGone/WriteFailed object. Its constructors are called without `const` and not in a const context. The form's counting write also goes through `runWrite`. Rebuilds that are not writes keep the same object, or null after an edit. A sequence number was not needed.
- Call sites:
  - cell_screen.dart passes the outcome of `lastOutcome` for its own action (putBack, delete) through a local `outcomeOf`.
  - remove, change and form pass `model.outcome`.
- units_parts.dart is unchanged: OutcomeNotice did not need the identity.
- Tests in test/ui/cells/refusal_in_view_test.dart: 32 new cases (4 screens x 2 phones x 2 text sizes x {answered at once, held write}). Each case:
  1. writes and checks the refusal is in view;
  2. puts the button back at the bottom and checks the box is hidden;
  3. does the same action again:
     - at once: after one `pump()` the write was asked and the box already holds the refusal, so no build saw it empty;
     - held (holdWrites): after 500 ms the write was asked and the box is gone; then the write is released;
  4. checks the box is whole inside the visible list and is a live region (`isLiveRegion: true`).
- Measured limit: on four phone/scale pairs the list is too short to put the button at the very bottom. The test names them in `roomAt` and asserts each:
  - removal at 360x640 100%: the box is CUT by the bottom edge;
  - change at 412x915 100%: CUT;
  - removal and form at 412x915 100%: the list is shorter than the view (maxScrollExtent 0), so the box can never leave the view and the case only checks it stays in view.
  - The other 12 pairs hide the box entirely.
- Faults planted (in place, then the file restored; cmp confirmed it):
  - Fault 1, the box scrolled only when the text differs (the old condition): 14 tests failed. These are all the "answered at once, inside one frame" cases except the two pairs where the list is shorter than the view. All held-write cases pass under this fault, as the review predicted.
  - Fault 2, ensureVisible called at once instead of after the frame: 53 of the 60 tests of the file failed, the old first-refusal tests included. Errors: "Expected: true Actual: <false>" (the box is not inside the visible list) and StateError (no element).

(b) S1: DONE (110f965)
- New group in test/startup/timer_end_choice_failed_read_test.dart: "The guard the review of round K19 found without a test (S1)". The existing groups and tests are untouched.
- The test:
  1. alert kept on vibrationOnly, process restarted, the read fails (one warning, no change reaches the phone);
  2. `followTimerEndChoice(soundOnly)` with the phone failing that move once, so the alert stays on timer-end-vibration-only;
  3. the join gives "cancel, scheduleExact";
  4. the alert rings once on timer-end-sound-only.
- It cites FIELD-44 and FIELD-43, REQUIREMENTS.md line 92, as the file already does.
- Fault F4 (`_chosen == null` dropped from `_keptChannelsStay`): this test failed ("Which: at location [0] is [] which shorter than expected"), and the other 35 passed. The file was restored from a copy.

(c) S6: DONE (f2960a0). plugin_notifications.dart now says "lines 1382 to 1437". I checked it in ~/.pub-cache/.../flutter_local_notifications-23.0.4/.../FlutterLocalNotificationsPlugin.java: `setupNotificationChannel` opens at 1382 and closes at 1437. I also checked "1394 to 1407" and "1054 to 1066": both are exact.

DECISIONS TAKEN
- Identity of the outcome object rather than a sequence number, for the reason in (a).
- After the box is brought into view, a change of text with the SAME outcome no longer scrolls. That happens only for a change of language while a box is shown.
- The new S1 test is in a new group, so that no existing test name changes.
- The four short-list pairs are asserted explicitly ("cut" or "whole") rather than skipped.

WHAT I DID NOT DO
- S2 to S5 and S7.
- The citation "2412 to 2480" and the "1436" of docs/step-7/cell-reminders.md, listed first.
- No device run. Whether TalkBack announces again a live region with the same text stays NOT SOURCED, as the review says.
- Scratch folder deleted. Nothing written in main or in another worktree.

Questions for Arnaud: none.
