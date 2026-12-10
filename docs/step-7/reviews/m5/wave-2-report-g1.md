
# Task G1 (decision D93): the run screen and what it stores

## Read these first

**No seam changed.**
- `runs_repository.dart`, `run_view.dart`, `run_row_parts.dart` and `timer_alerts.dart` are unchanged.
- The route arguments and the constructors of `CompleteButton` and `RunClosingMenu` are unchanged.
- `database_runs_repository.dart` and the fake changed only for correction (2): the save now refuses more texts as programming errors.
- The doc comment of `RunsRepository.saveHoursAndMinutes` still says "a typedText that is not of the form of typedOf". I left it alone because it is a seam file (see "Changes needed in shared files").

**One premise of the task is partly false.** Correction (3) says that the comment of the duration field and `docs/step-7/database.md` cite line 169.
- The sentence "every time a field is changed, we need to save the current state" is on line 167 of REQUIREMENTS.md (`grep -n`: 167).
- The comment of the duration field did cite 169. I corrected it to 167.
- `docs/step-7/database.md` cites no line for that sentence (`grep -n "169\|every time a field" docs/step-7/database.md` finds nothing). The note of wave-2-review-f.md was wrong about that file. I added a paragraph there that explains D93 (1) and (2).

**The premises I checked in the code (at cceed20):**
- `durationFieldsOf` read any text of the form `RunEntryHoursAndMinutes.typedOf` (`run_duration_field.dart` L56). So "1:30" showed the fields "1" and "30". True.
- The save accepted any text of that form: `database_runs_repository.dart` L428 and the fake L431. True.
- The two decided "Should" points of wave-1b-review-a.md:
  - The sheet title was `runOtherAnswersTitle(number)` only, and the tooltip was `runOtherAnswers(number)` (`run_rows.dart` L519 and L659).
  - The spoken name of a value was `runStepValueSpoken(number, label)` (L1003, L119, L1321).
  - Both true.
- D88 (d), the button moving: true. In the font of flutter_test, "Start timer" was at y 104 and "Stop" at y 164 at 100% (the planted old code, below). At 200% it was 240 and then 408.

## tools/check.sh

- **Before any change** (cceed20, the new worktree): exit 0. 7638 unit and widget tests: "All tests passed!". The integration tests on Linux: "+10: All tests passed!", "PASS", "EXIT=0".
- **On my last commit** (c9250b8): exit 0. Its last lines:
```
08:43 +7699 ~1: All tests passed!   (unit and widget tests)
02:06 +10: .../integration_test/timer_background_test.dart: (tearDownAll)
02:06 +10: All tests passed!
PASS
EXIT=0
```
- `git status --short` after it: empty.
- `flutter analyze lib test`: "No issues found!".

**`python3 -I tools/gate.py`**, the same before and after:
- M4: 32 requirements, 0 not proven.
- M5: 27, 1 not proven (CHK-32).
- M6: 11, 1 (FIELD-43).
- M7: 35, 1.

No requirement moved: the corrections are of D93, not new requirements. The new tests name FIELD-16, CELL-05c, LIN-10, CELL-25, FIELD-05, CHK-07 and FIELD-01 where they prove them.

## Worktree, branch, commits

- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e78c895b-7f4-1`
- Branch: `worktree-wf_e78c895b-7f4-1`, started from cceed20.
- Commits, oldest first:
  - 346ed9f: corrections (1) to (3)
  - b8160ff: correction (4)
  - 1452ed1: correction (5)
  - dd5153b: tests of the hours and minutes
  - 9a0c5b1: comments of K10
  - 373a07d: fourth cell; the three notes
  - 06cfe1d: a sub-step blocker through the screens
  - 17cd25f: order of the boxes within one level
  - 240b692: header flag without a deprecated call
  - 0c3faf6: focus in one cell
  - f526adb: "Go" at 200% in Roboto
  - fd5cadb: the band tests of K10
  - c9250b8: an unused import removed
- `git status --short`: clean.

## The corrections decided

### (1) The hours and minutes read back strictly (346ed9f)
- `notADurationYetOf` in `lib/ui/run/run_duration_field.dart` accepts the typed form only when its minutes are a whole number of 60 or more.
- So "1:30", "1:", ":" and "000:5" now read as cannot be read:
  - in a run in progress, the two fields are empty with the one neutral line;
  - in a record, the line takes the place of the value.
- The repository still gives such a text as `RunEntryTyping`. It is judged as missing, so the screen and the judgement agree.
- Tests in `test/ui/run/run_duration_field_test.dart`:
  - a unit test of each text;
  - widget tests for a run in progress (once, and the line goes when he types) and for a record, for "1:30", "1:" and `RunEntryUnreadable`;
  - a closed run holding "1:75" still shows "1:75" with the line about the minutes.
- Faults planted in my scratch copy:
  - The old lax read failed 5 tests, for example `Expected: null, Actual: (1, 30)` and `Expected: 'Value: The value stored here cannot be read…' Actual: 'Value: 1:30'`.
  - Removing the line in a run in progress (faults F4 and F5 of the review) printed "Found 0 widgets with text 'The value stored here cannot be read…'".
  - Removing it in a record printed `Actual: 'Value: nothing entered'`.

### (2) The save refuses what the field never writes (346ed9f)
- `saveHoursAndMinutes` throws an `ArgumentError` and writes nothing for ":", "1:", "1:30", "000:5", "1:59" and "", in the real repository and in the fake.
- Over a stored 90 minutes, a refused "1:30" leaves the 90 in place.
- ":60" and "000:99" are still saved.
- Tests: `test/data/repositories/runs_repository_duration_test.dart` and `fake_runs_repository_test.dart`.
- Fault: the old check (`typedOf == null`) printed `Expected: throws <ArgumentError> Actual: <Closure…>` in both.

### (3) The citation (346ed9f)
- The comment of the duration field now cites line 167.
- `database.md`: see "Read these first".

### (4) The button of a timer keeps its place (b8160ff)
- In `lib/ui/run/parts/timed_step_part.dart`, the buttons are now drawn right under the lines that do not change: the duration, its default, and the question of "keep going". The lines that change come under the buttons: the time left and its bar, "Time reached", "Held …", and the clock moved back.
- While the end is being written, a disabled button that says it is saving keeps the place.
- Nothing about what a timer records, its alerts or its wiring changed.
- New test `test/ui/run/parts/timer_button_place_test.dart`, on the run screen of the real shipped Sidewinder list opened by its route with a controlled clock, at 412 x 915:
  - for R35, R37 and R46 at 100% and 200%;
  - the first button has the same top and left to the pixel before the start, while it runs, after its end, after "Run again", and after a stop;
  - the row does not move;
  - the timer is saved four times, in order.
- Fault: the old order printed `Expected: 104.0 Actual: 164.0` at 100% and `Expected: 240.0 Actual: 408.0` at 200%. All 6 tests failed.

### (5) The names of a sub-step (1452ed1)
- **The sheet of the other answers:** "Step 1" with the sub-step's text under it, read together as one header (key `runOtherAnswersSubStep`).
- **Its control:** `runSubStepOtherAnswers`, "Other answers for step {number}, {text}". This is the one new text, a draft in the five files.
- **Its value, for a screen reader:** "Step 1, <text of the sub-step>, Value". It is built from `runStepValueSpoken` and the label, the way the sub-step's box is read. It applies to the plain fields, the fields of a part and the worksheet (`RunRowsContext.spokenValueName`).
- A step keeps its own words. No shipped list has a sub-step, so nothing changes on his phone.
- Test in `sub_steps_test.dart` on the invented list "nest". Faults:
  - The spoken name without the text printed `Actual: 'Step 1, Value, bar, Optional'`.
  - The old tooltip printed `Actual: 'Other answers for step 1'`.
  - No text in the sheet printed "Found 0 widgets with key runOtherAnswersSubStep".
- Screen case added in `test/ui/screen_cases/sub_step_cases.dart`: the sheet of a sub-step (five languages, 100% and 200%, through `screens_test` and `screens_room_test`).

## Every point of every source

**wave-2-review-f.md**

| # | Point | Result |
|---|---|---|
| 1 | "1:30" shown as fields | Correction (1) |
| 2 | Save accepts texts it never writes | Correction (2) |
| 3 | No screen test of the unreadable line | Test added (346ed9f); faults F4/F5 above |
| 4 | Order hours/minutes spoken | Test added (dd5153b): 125 minutes reads "2 hours 5 minutes". Fault F6 (swapped) printed `Expected: '2 hours 5 minutes' Actual: '5 hours 2 minutes'` |
| 5 | Stale-read guard | Test added (dd5153b). Fault F7 (no `_superseded` check) printed `Expected: '30' Actual: '0'` |
| 6 | Record with V15 never typed | Test added in `test/history/history_real_test.dart` (dd5153b): "Value: nothing entered" once, the blank in the sentence, no old note. Fault (the old note in place of "nothing entered") printed `Expected: length 1, Actual: []` |
| 7 | `valuePresent` (lib/rules) | Not done: rules are not in this task |
| Note | Line 169 | Correction (3) |
| Note | Merge conflict with task E | Already done (fedb5e8 merged) |

**round-k10-review.md**

| # | Point | Result |
|---|---|---|
| S1 | Earlier band, then a new box answered | Test added for "Not now" and "Go", 100% and 200% (fd5cadb). Fault R3 (`_band = 0` removed) failed 4 tests |
| S2 | Band 0 in the frame "Go" is touched; no box at a return after "Go" | Lines added to the existing "Go from the top" test (fd5cadb). Fault (Go keeps the band) failed it at 100% and 200% |
| S3 | "Not now" a little below the top | Test added (fd5cadb). Fault (no box height in the give-back) failed it |
| S4 | Comments cite D88 (b) | Done (9a0c5b1): "D88 (b), round K10 (a)" in `run_screen.dart`, "(b)" in `redo_offer_box.dart` |

**round-k9-review.md**

| # | Point | Result |
|---|---|---|
| 1 and 3 | Order within one slot; the whole critical text | Test added (17cd25f): the two critical boxes of the R42 oxygen line of cell 3 written out from the limit the view gives (side, number, unit) and checked in order. Fault G7 (slot judgements reversed) failed it |
| 1 (mixed line) and 4 | Two criticals on one slot; "at least" info after a plain info | Test added in `worksheet_judgement_order_test.dart`. Reversed order fails it; "at least info as neutral" fails it after the neutral box was placed first in the view |
| 2 | Focus in one field keeps other cells' warnings | Test added (0c3faf6). Fault G4 (`_focused.isNotEmpty`) failed it |
| 5 | `RunJudgements` doc | Already done: `run_fields.dart` L39-42 already cites D84 and the sort by the line |

**wave-1b-correction-review-b.md**

| # | Point | Result |
|---|---|---|
| 1 | Return to front without an offer; "Not now" place | Already done by K10: tests `redo_offer_test.dart` "brought back to the front…" (L928 at cceed20) and the D88 (b) "Not now" tests |
| 2 | "Go" at 200%, button out of view | Test added (f526adb) in Roboto, a file of its own: en and de, 100% and 200%, the button whole in view; it passes. In the test font the button stays at y 1346 (probe), so the old test could not prove it. Fault (Go without scroll) printed `Actual: <10214.0>` |
| 3 | Clock in two files | Already done (K10): `run_opens_at_top_test.dart` L59-60 and `outcomes_test.dart` L50/158 use `changedAt(…, systemNow())` |
| 4 | Height compared | Already done: `_samePlace(…, height: true)` is used |
| 5 | `_typedIn` cleared | Already done: the test "a value typed with the box shown, the application left…" |
| 6 | The band | Accepted (D89 (c)) |

**wave-1b-review-b.md**

| # | Point | Result |
|---|---|---|
| 1 to 4 | | Already done by the D87 (b) correction round (tests D87 (1), D87 (2), `changedAt`) |
| 5 | | Accepted (D87 (c)) |
| 6 | | Not in this task (the sentence that scrolls inside its box) |

**wave-1b-review-a.md**

| # | Point | Result |
|---|---|---|
| 1 | Alert of a timed sub-step | Not in this task (D87 (d)) |
| 2 and 3 | Sheet and spoken value of a sub-step | Correction (5) |
| 4 | Fourth cell, all four entries | Lines added to the existing test (373a07d). Fault (field 4 also saves to position 1) printed `Expected: [ Actual: [` |
| 5 | Child notes place | Test added `test/ui/run/child_notes_place_test.dart`, R50/R11, R36/R35, R51/R42, 100% and 200%. Fault R8 printed `Expected: <104.0> Actual: <32.0>` |
| 6 | Parent not in view | Not done: see "Points that need a decision" |
| 7 | Completion through the closing screen | Test added (06cfe1d): the confirmation names the sub-step by its text alone, its line leads back, the run is completed by the two touches. Fault (stepPlace always numbered) printed `Expected: contains 'Invented sub-step with a mandatory tick'` |

**decisions.md**
- D87 (d): the sheet and value are correction (5); the notes are tested; the alert, the decimal delay and the scrolling sentence are not in this task.
- D88 (d): the button is correction (4). The back key at 200% is for the device, not code.
- D89 (d): K10 S1 to S4 above.

## Points that need a decision

**1. The two timers with "keep going" (R37, R46) at their end.**
- After the end, "Keep going" takes the first place, where "Stop" was. "Run again" is beside it at 100% in English, and under it at 200% or in German (my pictures and the printed bounds).
- So on these two rows, "Run again" then "Stop" still moves: Stop comes back to the first place.
- I kept the existing order. Putting "Run again" first would put it under a late touch of "Stop" at the end, and that would restart the test and overwrite the time held (D61 (h)).
- I recommend keeping it as built.

**2. A late touch on "Stop" just as R35 (maximum 60 s) ends.**
- With the place kept, a touch on "Stop" made just as R35 reaches its end now lands on "Run again", which restarts the negative check and overwrites the recorded end.
- Before, it landed 39 px off.
- Recommendation: let him look at it on the device. If needed, the button could refuse touches for a short moment after its label changes.

**3. wave-1b-review-a.md, "Should" 6: a ticked sub-step whose parent is not in the view** (its hardware is not fitted).
- It is drawn at level 1 and heard as "Step -".
- I recommend a check in the format that a sub-step's hardware is within its parent's (FORMAT.md). This is for a later format or rules task.

## Existing tests I corrected

- `test/ui/run/parts/timed_step_part_test.dart`, "the order a screen reader reads a running timer": the expected order changed from duration, time left, Stop, reach line to duration, Stop, time left, reach line. Its title changed with it. Reason: correction (4) draws the button above the lines that change. No assertion was weakened.
- Lines added (strengthened, nothing removed):
  - `four_cells_test.dart`: the four entries.
  - `redo_offer_test.dart`, the "Go from the top" test: the band in the touched frame, and no box at a return to the front.

## Pictures (correction (4))

- Made by a test in my scratch folder: the run screen of the real list, 412 x 915, the Roboto of the SDK, en and de, 100% and 200%, for R37 and R35.
- I looked at each with Read. The printed bounds show the first button at (104, 420) in every state, every language and both scales.
- Committed to `docs/step-7/trip-device-run/`:
  - `g1-timer-button-R37-en-100-running.png`: "Stop" right under "This is the default duration.", then "3:00 left" and the bar, then the line about the alerts.
  - `g1-timer-button-R37-en-100-end.png`: "Keep going" and "Run again" side by side where "Stop" was, then "Time reached: 3:00."
  - `g1-timer-button-R37-de-200-end.png`: "Weiterlaufen lassen", with "Erneut starten" under it 8 px apart. Both whole, no text cut.
  - `g1-timer-button-R35-en-100-stopped.png`: "Run again" in the same place, then "Held 0:20 of 60 s."
- Nothing was cut or squeezed, and the targets are whole and apart.

## New text in the five languages (the only one)

Key `runSubStepOtherAnswers`, after `runRequiredOnceTicked`, the last key of the run prefix:
- en: "Other answers for step {number}, {text}"
- fr: "Autres réponses pour l'étape {number}, {text}"
- de: "Weitere Antworten für Schritt {number}, {text}"
- es: "Otras respuestas para el paso {number}, {text}"
- pl: "Inne odpowiedzi dla kroku {number}, {text}"

It is marked as a draft. In de, es and pl it carries the note "to be reviewed by independent agents". It follows:
- REQUIREMENTS.md line 86: "behind a second, separate control on the same row";
- line 96: "They are shown under their step.";
- decision D93 (5).

## FOR THE DEVICE TESTER

1. **The timer button (100%, then 200%, then in German).** On a Sidewinder run:
   - Scroll to step 26 (R35, the negative check). Touch "Start timer": "Stop" appears at the same place and the countdown is under it.
   - Let it reach 60 s: "Run again" is at that same place, with "Time reached" under it.
   - Touch "Run again", then touch again at the same place: it is "Stop". The held time is under the button.
   - At step 31 (R37), after the end: "Keep going" is at the place of "Stop", with "Run again" beside it (or under it at 200% or in German).
   - Check with "The time has passed" notifications: the alerts are unchanged.
2. Corrections (1), (2) and (5) cannot be seen on his phone. (1) and (2) need a hand-edited database. (5) needs a list with sub-steps, and no shipped list has one.

## Decisions taken

- (4): the buttons are moved above the lines that change, rather than keeping a room the height of the tallest state, because text that wraps at 200% makes heights hard to predict. The existing order of "Keep going" and "Run again" is kept (point 1). A disabled "saving" button keeps the place while the end is written.
- (5): no new sentence for the sheet: the existing title plus the sub-step's text under it. The spoken value name is joined with a comma, as the screen already joins spoken names. One new text, for the control.
- The test of "Go" at 200% is in Roboto in a file of its own, so that the other offer tests keep the font of flutter_test.
- The screen case of the sheet is in `sub_step_cases.dart`, where the cases of the invented list "nest" live. That file is not in my list or in G2's.

## What I did not do

- Anything in lib/rules (wave-2-review-f.md, "Should" 7).
- The alert of a timed sub-step.
- The scrolling sentence of the offer.
- A decimal delay.
- The band after typing (D89 (c)).
- The back key.
- wave-1b-review-a.md, "Should" 6.
- No device and no Android build.

## Changes needed in shared files

- `lib/data/repositories/runs_repository.dart`, the doc of `saveHoursAndMinutes`: add "whose minutes are 60 or more (decision D93 (2))".
- `lib/l10n/*.arb`, the description of `runDurationNotReadable`: add "a text of the form of (b) whose minutes are 59 or less (decision D93 (1))". It is a description only, not text a diver reads.

## Scratch folder

`/tmp/claude-1000/s/999080772659/scratchpad/wave2-g1`: the copy of the project is deleted. Kept: the pictures, the tails of both checks, and two small scripts.

## Questions for Arnaud

none
