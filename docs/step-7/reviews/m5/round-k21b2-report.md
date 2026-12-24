# Round K21b continued: report of the implementer

Saved by the main session on 2026-12-24 from the result of the run wf_36e759eb-84f, whole. Branch trip-k21b, 3a4dd88..98070ae, check exit 0. The text: The checklist is not closed. The timers whose time could be saved are stopped. At least one timer could not be saved. Try again.

---

FIRST: SENTENCES THAT THE CODE PROVED FALSE
1. The brief's step 1 of the persona checks ("git merge-base --is-ancestor main HEAD" must exit 0) does not hold here: it printed 1. The merge base is 62e20de. main has moved on by documents only: decisions.md, the K21b report and review, and tools/workflows/trip-round-k21b.js. The brief says so ("main has moved on with documents: do not merge it"), so I went on. The four checks the brief asks all matched: toplevel /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_12c4e50a-f50-1, branch trip-k21b, HEAD 3a4dd88, an empty status.
2. The review's wording of TX687, sentence by sentence against the code:
   - "The checklist is not closed." True. In abort_dialog.dart the RunTimersNotSaved branch and the generic branch both return before the abort is written. The other TX687 path is _notSaved: there _partlyStopped is set and _timersStopped is not, which is reached only when beforeClosing threw. complete_button.dart returns before openConfirmation. One edge stays, the same one the review named: a save outcome of RunGone or RunAlreadyClosed.
   - "The timers whose time could be saved are stopped." True. These are savedStepKeys (run_join.dart, the throw of RunTimersNotSaved). At a later touch, they are the timers saved by an earlier touch, which stay saved.
   - "At least one timer could not be saved." True at the touch that shows it: savedStepKeys is not empty, and the error is thrown only when `failed` is not empty. At a later touch of the abort dialog whose read fails, the sentence is about the earlier attempt. In the meantime the screen's own queue could have written that timer's end. The sentence still describes what was tried, so it is not false, and I built it.
   - "Try again." True: _fail and _say set _busy back to false.
   - I found no case where a sentence is false, so I built the review's wording.

TOOLS/CHECK.SH, run once on 98070ae
- Run in the background with TMPDIR set to my scratch folder; no hang.
- Last lines:
  - "06:44 +8725 ~1: All tests passed!"
  - "test report: 282 suites, 1 skipped test(s), 1 allowed"
  - "coverage: 20495 of 21097 lines = 97.15% (minimum 85%), 202 files under lib/, 8 excluded"
  - integration: "02:07 +10: All tests passed!", "PASS"
  - "exit 0"
- sub_steps_test did not hang.
- python3 -I tools/gate.py M5 gives "M5: 27 requirements, 1 not proven" (CHK-32 NOT PROVEN, as before this round).

COMMITS (branch trip-k21b, started from 3a4dd88)
- 42e33cd: K21b continued (a, b).
  - The text in five languages.
  - The block TX687, written by script from app_en.arb: the Text, and in the Shown line the words the review asked.
  - The view regenerated.
  - The UP5 test.
- 98070ae: K21b continued (c), the review's S2.
- git status --short: empty.

GIT_OPTIONAL_LOCKS=0 git diff --stat 3a4dd88 HEAD
 docs/content/app-texts.md                          |  4 +-
 docs/step-7/views/app-texts.view.md                |  2 +-
 lib/l10n/app_de.arb                                |  2 +-
 lib/l10n/app_en.arb                                |  4 +-
 lib/l10n/app_es.arb                                |  2 +-
 lib/l10n/app_fr.arb                                |  2 +-
 lib/l10n/app_pl.arb                                |  2 +-
 lib/ui/run/run_join.dart                           | 39 +++++++++-
 lib/ui/run_closing/abort_dialog.dart               | 50 ++++++------
 lib/ui/run_closing/complete_button.dart            | 18 +++--
 lib/ui/run_closing/confirmation_screen.dart        |  7 +-
 test/completion/outcomes_test.dart                 | 78 +++++++++++++++----
 test/ui/run/run_join_partial_alerts_test.dart      | 68 ++++++++++++++++
 test/ui/run_closing/abort_cancel_test.dart         | 91 ++++++++++++++++------
 test/ui/run_closing/closing_partial_save_test.dart | 89 ++++++++++++++++++++-
 test/ui/run_closing/complete_button_test.dart      | 13 ++--
 test/ui/run_closing/confirmation_test.dart         | 11 ++-
 17 files changed, 387 insertions(+), 95 deletions(-)

THE TEXT IN FIVE LANGUAGES, BEFORE -> AFTER (the draft descriptions are kept)
- en: "...At least one timer could not be saved and is still running. Try again." -> "The checklist is not closed. The timers whose time could be saved are stopped. At least one timer could not be saved. Try again."
- fr: "...Au moins un minuteur n'a pas pu être enregistré et tourne encore. Réessayez." -> "La checklist n'est pas close. Les minuteurs dont le temps a pu être enregistré sont arrêtés. Au moins un minuteur n'a pas pu être enregistré. Réessayez."
- de: "...Mindestens ein Timer konnte nicht gespeichert werden und läuft noch. Versuchen Sie es erneut." -> "Die Checkliste ist nicht abgeschlossen. Die Timer, deren Zeit gespeichert werden konnte, sind angehalten. Mindestens ein Timer konnte nicht gespeichert werden. Versuchen Sie es erneut."
- es: "...Al menos un temporizador no se pudo guardar y sigue en marcha. Inténtelo de nuevo." -> "La lista de comprobación no está cerrada. Los temporizadores cuyo tiempo se pudo guardar están detenidos. Al menos un temporizador no se pudo guardar. Inténtelo de nuevo."
- pl: "...Co najmniej jeden minutnik nie został zapisany i nadal działa. Spróbuj ponownie." -> "Lista kontrolna nie jest zamknięta. Minutniki, których czas udało się zapisać, są zatrzymane. Co najmniej jeden minutnik nie został zapisany. Spróbuj ponownie."
- The English description of the key no longer says that the failed timer "keeps no time held". It now says "the time held of the timer whose save failed is not changed".

GIT_OPTIONAL_LOCKS=0 git diff 3a4dd88 HEAD -- docs/content/app-texts.md
@@ -5398,9 +5398,9 @@
 ### Text TX687
 - Key: closingTimersPartlySaved
-- Text: "The checklist is not closed. The timers whose time could be saved are stopped. At least one timer could not be saved and is still running. Try again."
+- Text: "The checklist is not closed. The timers whose time could be saved are stopped. At least one timer could not be saved. Try again."
   - Origin: PROPOSED
-- Shown: ...; the timers whose time held was saved are stopped, and the alerts of those stopped before their end are taken off; the timer whose save failed has no time held and keeps its alert; nothing is tried again by itself
+- Shown: ...; the timers whose time held was saved are stopped, and the alerts of those stopped before their end are taken off; the time held of the timer whose save failed is not changed, and that timer keeps its alert; nothing is tried again by itself
 - Arnaud:
- Nothing else of the Shown line or the sheet changed, and no "Arnaud:" or "History:" line.
- sheet.py check exits 0. tools/content/tests: 485 tests, OK.

(b) THE UP5 TEST
- Where: test/ui/run_closing/closing_partial_save_test.dart, the new group "The saves of R46 fail and R46 passes its end BEFORE the closing". It runs on the real database through the screens, under FIELD-44 and FIELD-45.
- Setup: `_start` gained an optional `r46EndsIn`. R46 is started so that it ends 8 s after now, its duration read from the view. Its saves fail, and real time passes until the row shows the timerReached prefix and the screen's own write (R46, false) is recorded.
- Then the abort. The test asserts:
  - TX687 is shown, and TX611, TX607 and TX686 are not;
  - the closing saved R35 once and only failed for R46;
  - the run is in progress, R35 has a time held, and R46's time held is still null;
  - the row of R46 still shows "Time reached";
  - R35's key is cancelled and R46's is not; R46's alert stays pending.
- It passes.

(c) THE REVIEW'S "SHOULD BE CORRECTED"
- S1 (TX611 after a partial failure, at a later touch of the big button or of an abort dialog opened again). It loses no alert. It tells nothing false: at that touch no save succeeded and nothing was closed, and the review itself calls it "true of what that touch did". It is only open to a misreading. Left as it was.
- S2 (cancelAll before the abort or the confirmation). This CAN lose an alert. The case: R35 runs; R46 has passed its end, its notification in the shade or its alarm late and still pending. The diver aborts (or touches the big button), and beforeClosing succeeds. cancelAll then took R46's notification out of the shade, or cancelled its late alarm. Then the abort write fails, or the diver goes back from the final confirmation. The checklist stays in progress, and R46's alert is lost (against D108 (c), as the review says).
  - What I changed:
    - run_join.dart: beforeClosing, when every save succeeds, cancels by slot only the timers it stopped BEFORE their end. It uses the same _stoppedBeforeItsEnd as the partial path. A failure of one cancel is passed over; the wiring logs its own.
    - abort_dialog.dart: no cancelAll before the abort is written. cancelAll always runs once it is written (the alertsOff flag is removed).
    - complete_button.dart: no cancelAll before the confirmation opens. The confirmation already calls cancelAll once the completion is written.
    - confirmation_screen.dart: also calls cancelAll when the completion finds the run already closed or gone.
  - Tests changed only in the lines that asserted the old cancelAll before the closing:
    - outcomes_test: the helper _alertsOffAfterTheLastAsked now requires that each slot asked is cancelled after it was last asked, by cancel(slot) or cancelAll. `.last == 'cancelAll'` became `'cancel(<slot of R35>)'` plus no cancelAll. On the completion path, cancelAll is now asserted after the completion is written. A count of cancelAll became a count of every cancel.
    - abort_cancel_test: the fake beforeClosing cancels R35's slot, as the join does, and the test asserts exactly that. In the safe-side cases (reads fail), the dialog takes nothing off before the write.
    - complete_button_test: no cancel before the confirmation.
    - confirmation_test: cancelAll on RunAlreadyClosed, not before.
  - New test (run_join_partial_alerts_test), every save succeeding: R35 is stopped, R37's alert is late (still pending) and R46 is in the shade. Exactly one cancel, for R35. R37 rings once, and R46 stays in the shade.
  - Planted fault: cancelling every saved slot. It is caught: "Expected ['cancel 2000100026'] Actual [... 3 cancels]". Restored afterwards.
- S3 (lines of the sheet and ARB descriptions that no diver reads). It loses no alert and tells the diver nothing. Left as it was. Because of my S2 change, the Shown line of TX686 is now also out of date: "their alerts taken off ... the alerts are taken off all the same". Before the abort is written, only the timers stopped before their end lose their alerts. See the shared-file changes below.

DECISIONS TAKEN
- The cancel by slot goes in the join, so that the BeforeClosing type and run_screen.dart, which is not one of my files, do not change.
- I added cancelAll on RunAlreadyClosed/RunGone in the confirmation, because the big button no longer clears the alerts first.
- I updated the code comments that said TX687 "still runs".

WHAT I DID NOT DO
- No device run.
- S1 and S3 are untouched.
- TX686's Shown line and the descriptions of closingNotSavedTimersStopped and closingTimersNotSaved: not edited, they are outside my files. Changes needed there:
  - On the sheet, TX686 Shown should say that, before the abort is written, the alerts of the timers stopped before their end are taken off and those of timers that reached their end stay until the abort is written. Its read-failure clause should no longer say that the alerts are taken off all the same.
  - The ARB description of closingNotSavedTimersStopped needs the same change.

Scratch: /home/arnaud/.claude/jobs/1e84495a/tmp/trip-k21b-b holds check.log only. No copy of the project was made.

Questions for Arnaud: none.
