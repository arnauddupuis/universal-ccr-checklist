# Review of part G1 of task G (D93): the run screen and what it stores

**Verdict: merge.** I found nothing that would make a diver see or record something wrong, lose what he typed, or be unable to use a screen. No seam and no stored form changed, and the whole check passes. Two of my planted faults fail no test; both are listed under "Should be corrected".

## 1. What I reviewed
- **Commit:** c9250b8 (branch worktree-wf_e78c895b-7f4-1). The part is `git diff cceed20 c9250b8`: 31 files, 13 commits.
- **Checkout:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e78c895b-7f4-4`, detached with `git checkout --detach c9250b8`.
  - `git rev-parse --show-toplevel` gives that path.
  - `git rev-parse HEAD` gives c9250b825ec0d11925463424d40756e31db3ec22.
- **Read first:** D87, D88, D91 and D93 of docs/step-7/decisions.md; the constants HOW and G1 of tools/workflows/after-trip-wave-2-g.js; the "Should be corrected" sections of the six reviews named in the brief; the implementer's report.

## 2. Checks
- **`tools/check.sh`**, run once in my checkout: **exit 0**. Its last lines:
  ```
  07:11 +7699 ~1: All tests passed!          (unit and widget tests)
  02:55 +10: .../integration_test/timer_background_test.dart: (tearDownAll)
  02:55 +10: All tests passed!
  PASS
  EXIT=0
  ```
  The log is in `/tmp/claude-1000/s/999080772659/scratchpad/rv-wave2-g1/check.log`.
- **`git status --short`:** empty before the check and empty after it.
- **`python3 -I tools/gate.py`:**
  - M5: 27 requirements, 1 not proven (CHK-32).
  - M6: 11 requirements, 1 not proven.
  - M7: 35 requirements, 1 not proven.
  - These match the implementer's report. The part adds or removes no requirement.
- **Device:** not run (see "FOR THE DEVICE TESTER").

## 3. My lens, point by point

### (1) The table: points sampled, among them every one marked "already done"
- **wave-2-review-f, note "merge conflict with task E": true.** fedb5e8 (the merge of E and F) is an ancestor of cceed20 (`git merge-base --is-ancestor`).
- **round-k9 5: true.** At cceed20, the doc of `RunJudgements` (run_fields.dart L39-42) already says that a line of the worksheet hands it boxes already sorted (D84).
- **wave-1b-correction-review-b 1: true.**
  - At cceed20, redo_offer_test.dart has the test "the application brought back to the front…" (L928).
  - The K10 review (round-k10-review.md L31-35) records the tests that the return with no offer keeps the place, at 100% and 200%.
- **wave-1b-correction-review-b 3: true.** At cceed20, run_opens_at_top_test.dart L59-60 uses `changedAt(…, systemNow())`, and outcomes_test.dart uses it at L50 and L176.
- **wave-1b-correction-review-b 4: true.** At cceed20, `_samePlace(…, height: true)` is at redo_offer_test.dart L266, 677, 682, 684, 850, 858, 896 and 923.
- **wave-1b-correction-review-b 5: true.** At cceed20, the test "a value typed with the box shown, the application left…" is at L957, and run_screen.dart L346 clears `_typedIn`.
- **wave-1b-review-b 1-4: true.** These are the four items of D87 (b), which say so word for word. The review of that correction round confirms them. Item 3 ("Go" at 200%) is also covered now by the new Roboto test.
- **wave-1b-correction-review-b 2: test added, as reported.** redo_offer_go_roboto_test.dart, in en and de at 100% and 200%, asserts that "Start timer" of R37 is wholly inside the list after "Go".
- **K10 S2: lines added, as reported.**
  - The band is 0 in the frame "Go" is touched.
  - No box comes back at a return to the front after "Go".
- **wave-1b-review-a 4: as reported.** four_cells_test.dart now asserts the four (position, entry) pairs.
- **The brief's premise for correction (3) is partly false, as the implementer said.**
  - At cceed20, docs/step-7/database.md has no "169" and no "every time a field" (grep exits 1).
  - The sentence is on REQUIREMENTS.md line 167 (grep -n).
  - The comment of the duration field now cites 167.
  - No other file of lib or test cites 169 for that sentence. The remaining "line 169" citations are about the offer to redo the positive check, and they are correct.

### (2) Each new test proves its point
I planted faults in a scratch copy of the project:
- **Correction (1), the old lax read** (`notADurationYetOf` = `typedOf`): 5 tests of run_duration_field_test.dart fail (the unit test, and four screen tests for a run in progress and a record).
- **Correction (4), the old `timed_step_part.dart` of cceed20:**
  - all 6 tests of timer_button_place_test.dart fail, for example `Expected: 240.0 Actual: <408.0>`;
  - the 3 reading-order tests of timed_step_part_test.dart fail.
- **Correction (5) and the saves:** see my faults in (5) below.

### (3) The corrections decided, by my own probes

**(3.1) Texts written by hand into a real database.** Probe A:
- **Setup:** `RunsFixture` with the shipped files, one run per text. 90 minutes saved first, then the three columns rewritten by hand to NULL, NULL and the text (`writeByHand`). Each run read by the real repository, then aborted and read back as a record.
- **Screens:** 412 x 915, at 100% and 200%.
- **"1:30", "0:59", "1:", ":", "000:5", "1:00", "1:59":**
  - In a run in progress: both fields empty, "The value stored here cannot be read by this version of the application." once, no line about the minutes, no "h … min".
  - In the record screen (HistoryRoutes.openRecord): "Value: The value stored here cannot be read…" once, no field.
- **"1:60" and ":99":**
  - In a run in progress: the fields show (1, 60) and ("", 99), with "The minutes go from 0 to 59." once.
  - In the record: "Value: 1:60" and "Value: :99", with the line about the minutes.
- **Result:** 36 of 36 pass.

**(3.1b) A duration typed on the screen is stored as before.** Probe C:
- **Setup:** the real Sidewinder views on the fake.
- **Typed:** "1"/"30", ""/"45", "2"/"", "0"/"0" and "01"/"05", plus "1"/"75" and ""/"60".
- **Compared:** the `saveHoursAndMinutes` calls of the old `run_duration_field.dart` (cceed20) and the new one.
- **Result:** identical call for call. For example, the old and new lists for "1:30" are both (60, null), (63, null), (90, null); for "1:75" both end with (null, 1:75).
- `durationOfFields` and the save of a number are untouched in the diff, so the three stored columns are unchanged.

**(3.2) The save refuses every text the field never writes, and writes nothing.**
- runs_repository_duration_test.dart refuses ":", "1:", "1:30", "000:5", "1:59" and "" on the real database. The columns stay NULL, or stay (90, 0, NULL) over a stored 90. ":60" and "000:99" are saved.
- The fake does the same: fake_runs_repository_test.dart.
- The field can never produce a refused text: the minutes field takes at most 2 digits, and `durationOfFields` writes a text only when the minutes are 60 or more. Probe C shows that ":60" is saved as a text.

**(4) The timer button keeps its place; what the timer writes and its alerts are unchanged.** Probe B:
- **Setup:** the implementer's test made to print instead of assert, on the real list at 412 x 915, at 100% and 200%, for R35, R37 and R46.
- **Place, new code:** the first button stays at top 104 (100%) and 240 (200%), left 104, before the start, while it runs, after the end, after "Run again" and after a stop.
- **Place, old code:** "Stop" at 164 and "Run again" at 160 at 100%; 408 at 200%.
- **Saves and alerts:** I printed `runs.calls` (without the reads) and `FakeTimerAlerts.calls` for the 6 runs. Old and new are **identical, call for call**. For example, for R46 at 200%:
  - saveTimer(start, null), saveTimer(start, 300000000), saveTimer(restart, null), saveTimer(restart, 100000000);
  - scheduleEnd(34, 18:05:00), scheduleEnd(34, 18:10:01), cancel(34).
- **The picture g1-timer-button-R37-de-200-end.png** shows "Weiterlaufen lassen" above "Erneut starten", then "Zeit erreicht: 3:00.", nothing cut.

**(5) What a screen reader hears for a sub-step.** Probe D: the semantics tree of the invented list "nest", at 100%.
- **Row of the sub-step:**
  - "Step 1, Invented sub-step with a mandatory tick, Not answered: touch to mark it passed"
  - "Other answers for step 1, Invented sub-step with a mandatory tick"
  - "Step 1, Invented sub-step with a mandatory tick, Value, bar, Optional"
- **The step itself keeps its own words:** "Other answers for step 1".
- **The sheet:** one header node, "Step 1\nInvented sub-step with a mandatory tick", then "Failed".

### (4) Nothing else changed
- **Every hunk belongs to a point:**
  - lib/ui/run/run_duration_field.dart: (1) and (3).
  - database_runs_repository.dart and the fake: (2) only.
  - timed_step_part.dart: (4).
  - run_rows.dart and the five .arb files: (5).
  - redo_offer_box.dart and run_screen.dart: comments only (K10 S4).
  - database.md: one paragraph explaining D93 (1) and (2). It is accurate: the repository still gives such a text as `RunEntryTyping`.
  - Every test file: a point of the table.
- **No seam changed.** runs_repository.dart, run_view.dart, run_row_parts.dart and timer_alerts.dart are unchanged. No schema, no stored form, nothing in lib/rules.
- **One new text:** `runSubStepOtherAnswers`, a draft in the five languages, as (5) allows.
- **Changed lines of existing tests:**
  - timed_step_part_test.dart: the expected reading order now has "Stop" before the time left. This is the consequence of (4). The same four items are still required, in a fixed order, so nothing is weakened.
  - four_cells_test.dart and redo_offer_test.dart: lines added only.
- **The files of G2 are untouched.** G1's file list and the G2 tip (c367241) have no file in common.
- **Two files outside the brief's list** (test/ui/screen_cases/sub_step_cases.dart and four PNG files under docs/step-7/trip-device-run/) are additions that G2 does not touch. The implementer reported both.

### (5) My own faults in what the corrections changed
| # | Fault | Result |
|---|---|---|
| F1 | `notADurationYetOf` reads "1:59" as not a duration yet (bound 59 in place of 60) | **caught**: the unit test of D93 (1), `Expected: null Actual: (1, 59)` |
| F2 | the repository refuses ":60" (`>` in place of `>=`) | **caught**: runs_repository_duration_test, D93 (2) |
| F3 | the repository accepts a text with no minutes, or any text (`minutes == null \|\| …`) | **caught**: 2 tests, `Expected: throws ArgumentError` |
| F4 | the fake accepts ":" and "1:" (`m != null && m < 60`) | **caught**: fake_runs_repository_test, D93 (2) |
| F5 | no button while the end is being written (the new `else if (_writing)` branch disabled) | **NOT caught**: all of test/ui/run/parts/ and redo_offer_test pass (193 tests) |
| F6 | the value of a sub-step spoken without its text | **caught**: sub_steps_test, `Actual: 'Step 1, Value, bar, Optional'` |
| F7 | `MergeSemantics` of the sheet title removed | no test fails, and the semantics tree is the same: still one header "Step 1\n<text>". The wrapper is redundant, so this is not a fault |
| F8 | while it keeps going (R37, R46), "Stop" drawn under the elapsed time instead of first | **NOT caught**: all 498 tests of test/ui/run/ pass |

## Must be corrected before the merge
None.

## Should be corrected (later)
1. **The "keep going" phase of a timer is not held by any place test (fault F8).**
   - timer_button_place_test.dart never touches "Keep going" on R37 or R46.
   - Today's code is right: "Stop" is first in that phase.
   - Fix: on R37 and R46, touch "Keep going" after the end and assert that "Stop" is at the same top, at 100% and 200%.
2. **The disabled "saving" button while the end is written has no test (fault F5).**
   - This branch is new in this part (timed_step_part.dart L705). Without it, the line "Time reached" moves up into the button's place for the length of the write.
   - Fix: hold the end's write open on the fake, then assert the button is in its place, disabled, with the text `timerSaving`.
3. **After a successful write of the end, there may be a moment with no button.**
   - At that point `_writing` is false and `recorded` is still false, until the run is read again, so the status line can sit in the button's place for that moment.
   - I did not see it with the fake. To be looked at on the device (below).
4. **The spoken name of a sub-step's value includes the text of the sub-step with its placeholders filled.**
   - So when the sub-step's sentence holds its own value, the field's name says that value and changes with each keystroke.
   - No shipped list has a sub-step.
   - Fix when a list with sub-steps is shipped: build the name from the sentence with blanks, as `runBoxPass` would need too.
5. **Two doc texts still say the old contract. The implementer reported both.**
   - The doc of `RunsRepository.saveHoursAndMinutes` (seam file): add "whose minutes are 60 or more (D93 (2))".
   - The description of `runDurationNotReadable` in the .arb files.
6. **The `MergeSemantics` around the sheet title is redundant (F7).** It is harmless.
7. **The implementer's "Points that need a decision" 2: a late touch on "Stop" just as R35 ends now lands on "Run again".**
   - My probe B shows this is NOT new. With the old code, "Stop" (top 164) and "Run again" after the end (top 160) already overlapped by 44 of 48 px at 100%.
   - The device should still look at it.

## FOR THE DEVICE TESTER
1. **The timers, at 100%, then 200%, then in German.** On a Sidewinder run:
   - **R35, step 26:** "Start timer", then "Stop" at the same place, with the countdown under it. At 60 s, "Run again" is at the same place, with "Time reached" under it. "Run again", then "Stop" at the same place.
   - **R37 and R46 at their end:** "Keep going" is at the place of "Stop".
   - **R37 and R46, after touching "Keep going":** "Stop" must be at that same place (point 1 above).
2. **At the instant a timer ends:** watch whether the line "Time reached" flashes into the button's place before the buttons appear (point 3 above).
3. **The alerts at the end of a timer** are unchanged: a notification posted with the application in the background.
4. **TalkBack on a running timer:** the duration, then "Stop", then the time left, then the line on the alerts.

## Requirements without a test; gaps of the trace
- The gates are unchanged:
  - M5: CHK-32 not proven.
  - M6: 1 not proven (FIELD-43, per the implementer's report; gate.py printed only the count).
  - M7: 1 not proven.
- This part adds no requirement. Its new tests name FIELD-16, CHK-07, FIELD-01 and LIN-10 where they prove them.
- I did not re-read section 4 of the requirements trace. This part is a list of corrections decided in D93, not new requirements.

## What I did not review
- A device or an Android build.
- The translations of `runSubStepOtherAnswers` beyond their placeholders and draft notes.
- Every point of the table beyond the ten sampled.
- The child-notes test and the worksheet order tests beyond their presence and the whole check.

My scratch folder is `/tmp/claude-1000/s/999080772659/scratchpad/rv-wave2-g1`. It holds the check log, the outputs of the probes and the old and new copies of the four planted files. The copy of the project, with its build and .dart_tool, is deleted.

## Questions for Arnaud
none
