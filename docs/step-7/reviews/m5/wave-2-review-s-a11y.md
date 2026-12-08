## Review of task S (the run screen): wet hands and a screen reader

**What I reviewed.** Commit 3d1bb4b (branch worktree-wf_e836e29a-cad-2, cut from 7ea7905), as a detached checkout in my own worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e836e29a-cad-8`. `git rev-parse HEAD` gives 3d1bb4be…. I did not call the advisor.

**The seams.** The diff changes none: no file of runs_repository.dart, run_view.dart, run_row_parts.dart or timer_alerts.dart changed, and none of the run's route argument. The diff touches 30 files, all within S's allowance. No seam change, so no other task is broken.

### tools/check.sh
- **Command:** `tools/check.sh` in the checkout.
- **Exit code:** 0.
- **Last lines:**
  - `03:08 +4511 ~1: All tests passed!`
  - `test report: 169 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 14292 of 14668 lines = 97.44%`
  - `01:08 +5: All tests passed!` (the integration tests)
  - `PASS`
- **`git status --short`:** empty before and empty after.
- **`python3 -I tools/gate.py M5`:** `27 requirements, 6 not proven`. The 6 are FIELD-16, CELL-05c, CHK-04, CHK-05, CHK-31 and CHK-32, as the implementer says. None of them belongs to my lens.
- **Log:** `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-s-a11y/check.log`

### Point by point

**(1) Semantics.** I dumped the whole tree, empty nodes included, on a run with every row kind and three levels of warning. Probe: `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-s-a11y/zz_probe_test.dart`, output in `probe.log` beside it.

What holds:
- The order read is the order drawn: bar title, progress, header fields, then for each step its box, its text with its state, its "more" button, and the boxes placed on it.
- The progress is read as "4 of 14 steps answered".
- The second control says its step: "Other answers for step 1".
- A field is read by its step, its cell, its column, its unit and its requirement, plus "not a number yet" and "missing", in one node. For example: "Step 4, Cell 1, Fixture typed one, mV, Required". Another: "Step 5, Value, %, Required / Not a number yet… Missing…".
- A unit not decided is read in the name.
- Every drawn message is read once, inside its field's node.
- A level is read by its word: "Critical warning: This step failed."
- Nothing that is drawn goes unread, except decorative icons.

What does not hold:
- **The box is read BEFORE the step text, and its label holds no text.** It says "Step 3, Not answered: touch to mark it passed", and only the next node says "3. <text> / Not answered". So a TalkBack user hears what a touch does before knowing which step it is. The state is also read twice.
- **A warning under a field is a separate node after the field, and it does not name its cell.** It comes right after the cell's field, so the meaning holds when read in order.
- **A not-done worksheet cell is read as "Cell 1, Fixture computed one: —".** The dash means nothing to a listener. Its reason comes later, under the table.

**(2) Targets.** Checked by probe at 200% on 360x640 in en, fr, es, de and pl.
- The box and the "more" button are 64 dp. The box is at least 200 dp from the "more" button.
- Between two rows there are only paddings (8+8 dp), so a touch there hits nothing.
- The bottom sheet's tiles are full-width rows of at least 64 dp. The sheet scrolls in German, where its second tile goes past the screen edge.
- The repo's own check of targets runs only in English at 100%: nothing checks 200% or the four other languages.

**(3) 200% on the narrowest phone.**
- `screens_test` runs the three cases of the screen at 200% in five languages on 360x640, scrolling to the end.
- Faults B16 (the cell-age line cut to one line) and B17 (the step text cut to two lines) were each caught there. So those row kinds really are covered at 200%.
- **The REAL shipped Sidewinder list at 200% is not tested in the repo.** My probe ran it on 360x640 at 200% in five languages, scrolling to the end: no text cut, no exception.
- No case puts a warning box under a field. The warnings are on step R8 only.

**(4) Contrast 7:1.**
- The four themes are checked by `CustomMinimumContrastGuideline` on every `Text` of the whole list, the three levels included. B3 was caught.
- A level is never shown by colour alone: it has its word and its icon. B10 was caught.
- **The typed values are not checked.** They are drawn by `EditableText`, not `Text`. B4 (typed text grey #9E9E9E) was not caught. Today it holds only because the field uses the same `onSurface` style.
- The bottom sheet passes 7:1 in the four themes (my probe), but no repo test opens it.

**(5) Focus and keyboard.**
- **The done key does NOT move on.** `onSubmitted: (_) => _focus.unfocus()` (run_fields.dart:375) closes the keyboard. My probe: after "done", neither the first nor the second field has the focus.
- A field near the bottom stays above a 300 dp keyboard (my probe: bottom edge at 325, the keyboard starts at 340). The "Required" or "not saved" line under it can be hidden.
- **A warning can jump the list while typing.** The warnings of the focused field wait for the focus to leave, but those placed elsewhere do not wait (unplaced ones, row ones, another slot's). My probe: a read that came back with a run-level warning and a row warning above the focused field moved it from y=72 to y=284, while it kept the focus.
  - The view's doc puts the linearity warning "on a typed value of the line" (run_view.dart:1159). If that slot is the air millivolts at R11 while the diver types the O2 millivolts at R42, the warning appears above, for a half-typed number, against rule R3.18.
- A screen put on top and removed gives the focus back: run_screen_test.dart:762 asserts it.

**(6) The screen kept on.**
- Holds:
  - kept on only for a run in progress shown on top;
  - released on hidden and paused, asked again on return (B21 caught), on dispose, and when the run closes;
  - covered by a page: released (B11 caught).
  - The Kotlin side only adds and clears FLAG_KEEP_SCREEN_ON, with no permission and no package.
- **Does not hold for popups.** `ModalRoute.isCurrentOf` is also false under a popup. My probe: opening the run's own "more" sheet released the screen (`calls=[keepOn, release]`). The same will happen under the calendar dialog and under the closing dialogs of task C.
  - REQUIREMENTS.md line 36 says "keep the screen on while a checklist is running", and rule R6.2 says "on only while the checklist-run screen is displayed with a checklist in progress". The run is still in progress under its own sheet.

### Faults (21 planted in a copy)
Script `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-s-a11y/faults.py`, log `faults.log`. 16 were caught, 1 was not a fault, 4 were not caught.

Caught:
- B1 box drawn 48 dp, and B2 "more" button 48 dp: the guidelines test printed "Expected ≥ 64.0, Actual: <48.0>".
- B3 run text at 60% alpha: contrast failed in the guidelines test.
- B5 box label without the step number, and B6 "more" tooltip without the step: run_semantics_test printed "Actual: <-1>".
- B8 field name without its unit: semantics test, "does not contain 'mV'".
- B9 field name without "Required": semantics test.
- B10 warning without its level word: run_screen_test, "Found 0 widgets with text 'Critical warning: …'".
- B11 screen not released under a page: the D62 (e) test, "Expected: false, Actual: <true>".
- B14 the text and the state of a step not merged: semantics test.
- B15 spoken progress removed: progress test.
- B16 cell-age line cut, and B17 step text cut at 200%: screens_test, didExceedMaxLines.
- B18 empty time label: contrast guideline (it saw an empty Text).
- B20 the box's semantic tap removed: run_screen_test.
- B21 never asked again once released: PLAT-10 test, "Expected: true, Actual: <false>".

Not a fault:
- B12, resume ignored: inactive already asks again.

Not caught:
- B4: typed-value contrast.
- B7: name of a per-cell number field without its cell, on the `RunValue` path. The Sidewinder fills its per-cell numbers through worksheets, so this path is untested but unused by the Sidewinder.
- B13: section title not marked as a header. The Sidewinder's one section has no title.
- B19: the 24 dp gap before the "more" button removed. The box is still ≥200 dp from the "more" button, so this is not a defect.

### Must be corrected before the merge
None. Nothing in my lens makes a diver see or record something wrong or lose what he typed, and no seam is broken.

### Should be corrected, can come later
1. **The screen kept on under popups.** Keep it on while only popups (sheet, dialog) are above the run's route. Release it only under a page, or keep the rule but have each closing screen keep the screen on itself. Where: wave 3, before task C lands its dialogs. run_screen.dart:141.
2. **The warnings that jump the list while typing.** Placement: while a field of the screen has the focus, keep drawing the judgements of the read from before the focus, everywhere, not only those of the focused slot. Where: wave 3, with G and P, since the worksheet part replaces the fallback. Add a test where a read during typing brings a warning above the field.
3. **The box read before the step and without its text.** Fix: give the box's label the step text ("Step 3, <text>, Not answered: touch to mark it passed") and drop the state from the text node. Or order the box after the text (OrdinalSortKey). Where: Thursday. run_rows.dart:461-476.
4. **The done key.** Use `TextInputAction.next` with the focus moving to the next field, and done on the last. Where: Thursday. run_fields.dart:368-375.
5. **Tests to add:**
   - Targets at 200% in five languages (the guidelines test is en at 100% only).
   - The contrast of typed values (a finder on `EditableText`).
   - The real shipped Sidewinder list at 200% on 360x640: my probe passes, so it can be lifted as is.
   - A warning box under a field in the cases.
   - Opening the bottom sheet in the gate.
   
   Where: Thursday.
6. **The dash of a computation not done.** Give it a spoken label such as "not computed", or put the reason in the same node. Where: with P's worksheet part.

### Remarks
- A header value whose value has no label is named "Value" (node "Value, m, Optional"). Its row text is read just before it, but touch exploration of the field alone says only "Value". Use the row text as the field's name.
- The not-a-number, missing and not-saved messages and the unit-not-decided sentence are excluded and merged into the field's name: correct, nothing is read twice.

### FOR THE NEXT WAVE
- **C:** every dialog or sheet you push over the run screen currently releases the screen-on (point 6). A confirmation the diver reads at the water may let the phone sleep unless this is changed first or your screen keeps the screen on itself.
- **G:** the parts of P are drawn inside the step row's column, under the text, at an offset of 72 dp from the start. They must keep 64 dp targets and give each field the spoken name "Step n, Cell p, column". `RunRowsContext.partOf(row).numberField` already builds that name only if the part passes a label with the column. The cell and the step are added only in `RunValue` and in the worksheet fallback, not in `partOf`'s builder (run_rows.dart:74-80 passes `request.label` as the spoken name as is).
- **G and P:** the linearity warning placed on an unfocused slot shows while typing (point 5).
- **H:** read-only rows merge "label: value" into one node; the box keeps a checked state and has no tap.

### Requirements without a test, and gaps
- PLAT-08 (REQUIREMENTS.md L36: "readable in sunlight") is proven for `Text` only, not for typed values.
- PLAT-09 ("usable with wet hands (large touch targets)") is proven at 100% in English only.
- PLAT-10 ("keep the screen on while a checklist is running") is proven, except under a popup, where the code does the opposite.
- I did not review section 4 of the requirements trace beyond these three rows.

### Not run, not reviewed
- Not run (they need a device): TalkBack on a phone; the FLAG_KEEP_SCREEN_ON check by `dumpsys` (the device-tester has the commands in the implementer's report); the save-and-kill phases (they wait for wave 3).
- Not reviewed, outside my lens: the state, the writes and the queue, and the texts' wording.

### Questions for Arnaud
none

**Verdict: merge**
