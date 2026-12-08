## Domain check, trip build wave 3, task C (the closing screens): commit 3995aa3

**Verdict: merge.** Nothing must be corrected. Five things should be corrected; the first two are text errors a diver could read on the trip.

Where I checked: worktree /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_d2f0e282-efc-1, branch worktree-wf_d2f0e282-efc-1. `git rev-parse --short HEAD` printed 3995aa3. The change is `GIT_OPTIONAL_LOCKS=0 git diff 57640f6 3995aa3`: 27 files.

I did not call the advisor. I changed no file. My only outputs are two regenerated views in /tmp/claude-1000/s/999080772659/scratchpad/dc-trip-c.

### Items checked: 107
- 10 TX keys, each checked against the sheet, against assets/checklists/app-texts.json and against how it is shown.
- 49 other "closing*" keys, in 5 languages.
- 6 Sidewinder rows (R8, R13, R15, R17, R46 used by the gate test; R16, R22, R23 checked against the sheet only).
- 17 requirement quotes in test/completion/outcomes_test.dart, plus FIELD-31, CHK-34 and CHK-24 in the tests that use the fake repository.
- 10 "Shown" quotes in test/ui/run_closing/closing_texts_test.dart.
- Every "closing*" key in fr, es, de and pl carries a "Draft, not validated" description: none missing.

### Sources and their state
- docs/content/app-texts.md and docs/content/sidewinder.md are **drafts**. Every "Arnaud:" line is empty, neither has a "## Validation" part, and docs/content/VALIDATIONS.md does not exist. Both JSON files say `"state": "draft"`.
- So the best status a sheet value can have here is "matches (source document only)", except where REQUIREMENTS.md itself gives the text.

### Totals
| Status | Count |
|---|---|
| matches (requirement) | 4 texts (TX4 to TX7), 20 requirement quotes, 3 Sidewinder rules |
| matches (source document only) | 6 texts (TX14 to TX19), 6 Sidewinder rows |
| differs | 1 (the TX17 "Shown" quote in the test) |
| no source | 0 diving claims |
| translations | drafts; remarks only, I cannot judge the languages |

### 1. The TX texts
I compared each key of lib/l10n/app_en.arb with its "Text:" line and its entry in app-texts.json by script: **all 10 are identical in the three places.**

| Text | Key | English | Status and source |
|---|---|---|---|
| TX4 | closingQuestion | "Are you certain that you correctly checked everything (need I remind you that your life depends on it)?" | matches (requirement), line 171 word for word |
| TX5 | closingBubbleCheck | "Always perform a bubble check." | matches (requirement), line 172 |
| TX6 | closingKnowYourPo2 | "Always know your PO2!" | matches (requirement), line 172 |
| TX7 | closingAbortedOutcome | "Aborted / Do not dive" | matches (requirement), line 173 |
| TX14 | closingAbortAction | "Abort / Do not dive" | matches (source document only): draft sheet plus Q18, Arnaud: "Q6. a) that's perfect." |
| TX15 | closingAbortTitle | "Abort this checklist?" | same as TX14 |
| TX16 | closingAbortLine | "It is recorded as "Aborted / Do not dive" and can no longer be changed." | same as TX14 |
| TX17 | closingAbortReason | "Reason (optional)" | same as TX14 |
| TX18 | closingAbortConfirm | "Abort / Do not dive" | same as TX14 |
| TX19 | closingAbortBack | "Back to the checklist" | same as TX14 |

Where each is shown, against Arnaud's answers:
- **TX4:** written on the big button (complete_button.dart:155) and on the big button of the confirmation (confirmation_screen.dart:385). It takes two touches, as in Q24 ("(1)…(2) The first touch opens the final confirmation… (3) A second touch on the big button completes", Arnaud: "Yes.") and Q19 ("a)"). The CHK-10 test says "W8 is open (line 171 still says one click)" and asserts that questions-for-arnaud.md contains W8. W8 still has an empty "Arnaud:" line. Confirmed.
- **TX5 and TX6:** shown only when the run's own read says it is COMPLETED (completed_screen.dart:96). After an abort the app goes to the unit screen and the tests assert the two lines are absent (CHK-39). This matches lines 172 and 173. Confirmed.
- **TX7 first with a critical warning:**
  - confirmation_screen.dart:368 and 494 to 505 draw the line "Critical warning: This checklist has a critical warning." and put TX7 first, filled.
  - The completion stays possible, as line 174 says.
  - The test runs on the real Sidewinder with R8 failed; R8 is "tick mandatory" on the sheet, so a critical warning by line 86.
  - Confirmed.
- **TX14:** the first item of the menu in the bar, which is there whenever the run is in progress. Q18 says "reachable during the whole checklist". Confirmed. The bar itself shows an icon whose tooltip is closingMenu, not TX14 (remark).
- **TX15 to TX19:** one dialog, AbortDialog, opened from the menu and from TX7. This matches Q23: "it also open "Abort this checklist?" with its reason field." Confirmed.
- **Q26:** still open (empty "Arnaud:"). The test group in abort_cancel_test.dart:236 and the test in outcomes_test.dart are both named "present behaviour, not decided (Q26)". Confirmed.
- **TX17 Shown quote — differs:** closing_texts_test.dart quotes the TX17 "Shown" line as "…aborts (Q18); the reason is optional (REQUIREMENTS.md, line 173)". The sheet's line has "(Q18); also on the screen opened by the button "Aborted / Do not dive" of the final confirmation (TX7) (Q23); the reason is optional…". The middle is dropped with no ellipsis. The test still passes because it only checks characters 7 to 60 of each quote. My script found the other 9 quotes whole on their "Shown" lines.

### 2. The other "closing*" texts
None of them says anything about diving that no file gives. None calls anything "safe", and "do not dive" appears only inside TX7, TX14, TX16 and TX18.

- **closingHasCritical**, "This checklist has a critical warning.": says no more than line 174 ("the final confirmation says so"). Confirmed.
- **closingSkippedNote**, "An optional step left unanswered is recorded as skipped.": line 86 word for word in meaning. The Sidewinder pre-breathe R46 is "tick optional, pre-breathe", so line 93 is covered without adding anything. Confirmed.
- **closingNoChangeAfter**, "Once completed, it can no longer be changed.": consistent with line 175 ("neither modified nor deleted"). Confirmed.
- **closingCancelLine**, "It is deleted and is not recorded.": line 168, "a cancelled checklist is not recorded". Confirmed.
- **closingAbortedReasonNotKept**, "The checklist is aborted. The reason could not be saved.":
  - shown only when `RunAborted(reasonKept: false)` comes back with a reason typed (abort_dialog.dart:142);
  - a reason of spaces only is sent as null;
  - this follows the contract of abort() (D65 (7)).
  - Confirmed.
- **closingBlockerNotAnswered and closingBlockerSkipped:** lines 85 and 86 ("A step that is not optional cannot be skipped"). Confirmed.
- **closingBlockerMissing and its three variants:** line 84. Confirmed.
- **closingBlockerNotDecided:** decision D61 (g), "an item whose tick or requirement is not decided on its sheet stops a completion and says so". Confirmed.
- **closingTimersRunningLine**, "A test stopped before its duration is recorded as stopped.": the words of D66 (a). Confirmed.
- **closingWarningsHeading**, "Warnings that will be recorded": **differs from what is drawn under it.**
  - `placedJudgements` (closing_texts.dart) also lists the RunNotJudged entries, in a neutral box, under this heading.
  - docs/step-7/rules.md line 245 and 2.4.4 say that a "not judged" item is never recorded.
  - The gate test itself counts boxes "where j is! RunNotJudged" against the recorded rows. It passes only because the shipped Sidewinder run has no "not judged" item.
- **closingNotJudged, closingUnreadable, closingGone, closingRefused, closingNotSaved, closingTimersNotSaved and the rest:** they describe what the application did, not diving. No source needed.
- **Translations:** all are drafts.
  - fr, es and pl keep "abort" and "cancel" as two different words: abandonner/annuler, abortar/cancelar, przerwać/anulować.
  - de uses "abbrechen" for abort and "verwerfen" for cancel.
  - No number or unit in these texts; "PO2" is kept in all five languages.

### 3. The blockers on the Sidewinder run of the gate test
I read each row in docs/content/sidewinder.md, in its view and in assets/checklists/sidewinder.json. The view I regenerated with `sheet.py view` is identical to docs/step-7/views/sidewinder.view.md.

| Row | Sheet | JSON | What the gate test does | Status |
|---|---|---|---|---|
| R13 | "Step: mandatory", "Value V8: number, %, required" | same | R13 failed, V8 missing: a `valueMissing` blocker, listed with its place ("Step N: …"); TX4 replaced by one sentence; nothing written | matches (source document only) for the row. Rule confirmed by line 84, line 99 and D63 (a) ("A FAILED step that is MANDATORY still asks its mandatory values") |
| R15 | "Step: optional", "V10: text, none, required" | same | left unticked: no blocker (`_fill` ends with `expect(blockers, isEmpty)`); listed as skipped and recorded as skipped | matches (source document only). Rule confirmed by line 84 ("needed only when the step is ticked") and D60 (e) |
| R17 | optional, "V20: text, required" | same | left unticked, no blocker | same as R15 |
| R16, R22, R23 | optional; values optional | same | the test asserts only R15 and R46 by name, and that every key of `skippedAtCompletion` is listed | matches (source document only) for the sheet values. Remark: the full list is held by the repository, not by this test |
| R46 | optional, pre-breathe, 5 min minimum, keep going allowed | same | listed as skipped and recorded as skipped | matches (source document only). Rule: lines 86 and 93 |
| R8 | mandatory, no value | same | failed: critical warning, TX7 first | rule: lines 86 and 174 |

### 4. Requirements named by the tests
I extracted each quote from outcomes_test.dart and compared it with its line of REQUIREMENTS.md: **all 17 are found word for word at the line given.** The identifiers and lines match docs/step-7/requirements-reading.md.

| Requirement | Line | What the test says it proves |
|---|---|---|
| CHK-10 | 171 | two touches; one completion for a double touch |
| CHK-11 | 172 | the two lines after the completion |
| CHK-12, CHK-33, CHK-34, CHK-35, CHK-39 | 173 | the abort from the bar and from TX7; the reason kept or absent; no lines after an abort |
| CHK-13 | 174 | the critical line, TX7 first, the completion still possible |
| FIELD-07 | 89 | same as CHK-13 |
| CHK-22 to CHK-25 | 168 | the run is gone, missing from the unit's past checklists, home screen shown |
| FIELD-30, FIELD-59 | 84 | R13 blocker; R15 with its required value empty does not block |
| FIELD-36 | 86 | the optional steps left unanswered recorded as skipped |
| FIELD-46 | 93 | the pre-breathe R46 recorded as skipped |

In the other test files:
- FIELD-31 quote (confirmation_test.dart:341): line 85, word for word.
- CHK-34 quote (abort_cancel_test.dart:67): line 173.
- CHK-24 quote (abort_cancel_test.dart:260): line 168.
- confirmation_test.dart:260 names "FIELD-07 and CHK-13, REQUIREMENTS.md line 174". The sentence is at both line 89 and line 174, but requirements-reading gives L89 for FIELD-07 (remark).

### Scripts
| Command | Output | Exit |
|---|---|---|
| `python3 -I -B tools/content/sheet.py check docs/content/app-texts.md` | 5 "info" lines (check 17: Q2, Q3, Q4, Q11, Q14) | 0 |
| `python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md` | 11 "info" lines (check 12: M1 to M10 found in claims; check 17: Q9) | 0 |
| `sheet.py view` of each sheet into the scratch folder, then `diff -q` with docs/step-7/views/ | identical for both | 0 |
| inline python: arb against app-texts.json and the sheet; draft marks in fr, es, de, pl; requirement quotes; "Shown" quotes | as reported above | — |

No script the plan names was missing. I ran no flutter test: I read the tests' expectations instead.

### Must be corrected
None.

### Should be corrected
1. **closingWarningsHeading.** "Warnings that will be recorded" sits above "not judged" boxes, which are never recorded (rules.md line 245 and 2.4.4). Either give them their own heading or leave them out of this section. The gate test equality (`_warningBoxes` excludes RunNotJudged) would not hold on a run that has one.
2. **French TX7, once H is merged.** H's key historyOutcomeAborted on main is "Interrompue / Ne pas plonger". C's closingAbortedOutcome and its TX16 are "Abandonnée / Ne pas plonger". One outcome would have two French names. The keys differ, so the merge will not show a conflict. Arnaud validates the French (REQUIREMENTS.md), so the content-drafter should bring him one word. es, de and pl agree between the two keys.
3. **TX17 "Shown" quote** in closing_texts_test.dart: it drops the Q23 clause without an ellipsis. The test compares only characters 7 to 60 of each quote, so it cannot catch this.
4. **CHK-47, a run dated in the past.** A run whose date was moved into the past still shows TX5 and TX6. map-m7 O10 accepts this for the trip, and the plan lists CHK-47 as later. This is said here only so the device tester knows.
5. **German "bereits abgeschlossen".** closingAlreadyClosed reads "bereits abgeschlossen: Abgebrochen / Nicht tauchen", and "Abgeschlossen" is also this file's word for Completed. An aborted run reads "already completed: aborted". It is a draft translation; I cannot judge it, so a reviewer of the German should.

### Remarks
- TX14 is behind an icon of the bar (two touches to reach it). It is reachable at any moment, which is what Q18 asks.
- The FIELD-07 test in confirmation_test.dart cites line 174; requirements-reading gives L89 (the sentence is at both).
- The running-timer dialog does not say that stopping a negative or positive check early gives a critical warning (line 92). It does not contradict line 92, and the confirmation then shows the warning.
- closingGone says the run "was cancelled". From the contract a run can only be gone by a cancel; this is not a diving claim.
- I cannot judge the translations: fr "contrôle des bulles", de "Blasentest", pl "pęcherzyków" for the bubble check; pl "ogniwo" for a cell (open under D65 (n)); the pl TX4 is informal and masculine ("sprawdziłeś").
- TX7 is held by two keys once H is merged; both English values equal TX7.

### Not checked
- The repository's own list `skippedAtCompletion` beyond R15 and R46 (task R; it was domain-checked there).
- The fault table of the implementer, and tools/check.sh (I was told not to run it).
- What happens on a device.

### Questions for Arnaud
1. A warning that is "at least warning" and may be critical, because a question of its sheet is open: does the final confirmation then say "critical" and offer "Aborted / Do not dive" first? Only the working map gives an answer (map-m7.md, O5: "does not reorder the buttons"); no decision or requirement does. No shipped sheet reaches this case today (outcomes_test.dart says so).
2. The French name of the outcome "Aborted / Do not dive": "Interrompue / Ne pas plonger" (the history screens) or "Abandonnée / Ne pas plonger" (the closing screens and the abort sentence of TX16)?

Verdict: merge
