# Review of correction round K5 (D72 (b) to (e), D73 (b) to (f)): commit f6f3943

**Verdict: merge.** Nothing I found makes a diver see or record something wrong, lose what he typed, or be unable to use a screen. Six points should be corrected after the trip. The most important one is that a screen reader hears nothing for the empty cells of the worksheet.

## 1. What I reviewed
- **Commit:** f6f3943 (branch worktree-wf_03fec4da-de7-1). The round is `git diff 0b38367 f6f3943 -- lib test integration_test`: 34 files, +2820 / −395.
- **Checkout:** my worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_28609859-1df-2`, made a detached checkout with `git checkout --detach f6f3943`.
  - `git rev-parse --show-toplevel` gives that path.
  - `git rev-parse HEAD` gives f6f39433761fcfb60a5bbfaabf3fc31d2587379b.
- **Scratch:** `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-k5`.
  - It holds a copy of the commit (`git archive`), with its build and .dart_tool deleted at the end.
  - It holds my pictures in `pics/`, the record pictures in `copy/test/history/rvrec_*.png`, and the logs.
- I did not call the advisor tool.

## 2. tools/check.sh
- **Run:** in my checkout, once, first.
- **`git status --short` before:** empty. **After:** empty.
- **End of the output:**
  ```
  04:52 +6405 ~1: All tests passed!        (unit and widget tests)
  02:49 +10: All tests passed!             (integration tests on Linux)
  PASS
  EXIT=0
  ```
- **Gates:** `python3 -I tools/gate.py M5 / M6 / M7` gives:
  - M5: 27 requirements, 3 not proven;
  - M6: 11 requirements, 1 not proven;
  - M7: 35 requirements, 11 not proven.
  - These are the counts both implementers reported; the round lowers none.
- **Not run:** anything on a device (see "For the device tester").

## 3. My lens, point by point

### (1) The worksheet as a diver uses it
**How I made the pictures:** a test in my scratch copy, built on the first implementer's method.
- It uses the real shipped Sidewinder list (`real_sidewinder_reads.dart`), the real routes, and Roboto and the Material icons of the SDK.
- Sizes: 412×915 and 360×640, each with a 48 dp bar, at 100% and 200%.
- States: ready (nothing typed), running (every reading typed), stoppedShort (cell 3 low in oxygen, so critical warnings). For each, R11 and R42, a value being typed, and the end of the list.
- Also a record of a completed run (the FIELD-19 run of history_real_test, 412 dp), and landscape 915×412.

**Empty:** `pics/ready-412/R11-100-a.png`, `R42-100-a.png`.
- For each cell: "Cell n", the heading "MV" (or "Actual" at R42), and an empty field 307 dp wide with "mV" inside on the right, nothing else in it. Then "Required".
- The lines "/ .21:", "Actual:" (or "MV:") and "%:" carry no value.
- Nothing that reads as 0, and no letter-per-line column.

**While typing:**
- At 412 dp, 100%: `ready-412/R11-100-typing.png` shows "10.35 mV" whole, in a focused field.
- At 360 dp, 200%: `stoppedShort-360/R11-200-typing.png`, and the committed `k5-worksheet-R11-200-typing.png` at 412 dp. The field drops under the name at full width and "10.35 mV" is whole.
- The boxes of the focused cell wait for the focus to leave.

**Every reading typed:** `running-412/R42-100-a.png` and the committed `k5-worksheet-R11-100.png`.
- The field shows "47.2" (or "10.5") with "mV".
- Then "MV: 10.5 mV", "/ .21: —", "%: 94.40%".
- The Info box about the manufacture date is at full width under the cell.

**Critical warning:** `k5-worksheet-R42-100-warnings.png` and `stoppedShort-360/R42-100-b.png`.
- Cell 3 shows "21.3 mV", "%: 42.60%", the Info, then "Critical warning: Below 35 mV." and "Critical warning: Below 75 %.", red, full width and readable.
- At 360 dp, 200% (`stoppedShort-360/R42-200-a.png`, `-b.png`), everything wraps whole, about five words per line at worst.

**Record:** `rvrec_sidewinder.R11_a.png`, `R42_b.png`.
- Each cell shows "MV: 10.1 mV", "/ .21: —", "Actual: 46.4 mV", "%: 96.47%", with the Info boxes at full width.
- Then the new line "This version of the application does not show the values of column / .21 yet.", TX10 and TX11.
- The record has no field; the icons are boxes only because this test did not load the icon font.

**Landscape:** `pics/land/R11-100-a.png`. The table is used (each column wide enough for its content), with a field 300 dp wide showing "10.5 mV". Readable.

**What I saw in every picture:**
- No value I could not read, no text squeezed or cut, nothing under the bar.
- The big button is whole above the bar and its text stays inside its shape at 200% (`stoppedShort-360/end-200.png`).
- Nothing is drawn twice in a row. Cell 3's oxygen warnings also show at R11: that is as before (D61 (f): a field draws the judgements of its slot).

**Which column takes input** (my routing test, `test/rv_routing_test.dart` in the scratch copy):
- At R11: 3 text fields. At R42: 3 text fields. A column filled at the other row is drawn as text, never as a field.
- I typed into cells 3, 1, 2 in that order. The fake recorded:
  ```
  saveNumber(41, sidewinder.R11, sidewinder.C1, AboutCell[3], 13.3, …)
  saveNumber(41, sidewinder.R11, sidewinder.C1, AboutCell[1], 11.1, …)
  saveNumber(41, sidewinder.R11, sidewinder.C1, AboutCell[2], 12.2, …)
  saveNumber(41, sidewinder.R42, sidewinder.C3, AboutCell[3], 43.3, …)
  ```
  and cells 1 and 2 of R42 in the same way.
- Each value goes to the right step, the right column and the right cell.

### (2) The values are untouched
- I searched the lib diff for any change of a rounding, a comparison, a format, a parse or a save. None changes a value.
- The new `floorToDouble` and `math.max` lines only compute column widths in `WorksheetPart.columnWidths` and `fieldWidth`.
- `numberWithUnit` and `phoneDecimalMark` are used there to measure text, not to show it.
- In `_tableCell`, the branches `ShownNumber`, `ComputationNotDone` and the empty-cell branch are unchanged, except the text alignment.
- The read-only bare field shows the same stored text and unit as before.
- `requirementText` changes words only. The judgements drawn are still `slot.judgements` of the view.
- No change under input_data, docs/content, assets, drift_schemas or the rules.

### (3) Each letter of the two decisions

| Letter | Done as decided | A test fails without it (my faults) |
|---|---|---|
| D72 (b) cell by cell | Yes (pictures above) | F6, F7, F8, F12, F14 below |
| D72 (c) room test | Yes | F9 below |
| D72 (d) SafeArea on the run screen, the confirmation and the record | Yes | F10 (record): `Actual: <915.0>` |
| D72 (e) rectangle with corners of 12 | Yes (`end-200.png`) | The first implementer's F6; I did not plant it again |
| D73 (b) | Yes | F1 |
| D73 (c) | Yes (`k5-screens-new-run-top.png`) | F2, F13 |
| D73 (d) | Yes (`k5-screens-failed-optional-value.png`) | F3, F4 |
| D73 (e) | Yes (pictures, all five languages) | The second implementer's F4; my F11 on the fallback is caught by no test |
| D73 (f) | Yes (`k5-screens-confirmation-skipped.png`) | F5 |

**D73 (b), reproduced.** With the unfocus removed (F1), `bring_back_real_test.dart` fails 3 of its 5 tests on the real list:
- early step: fails;
- middle step: `Expected: a value greater than or equal to <104.0> Actual: <-9219.0>`;
- last step: `Expected: … <= <867.0> Actual: <15508.0>`;
- the case with nothing focused passes.

So the cause the implementer names is the one I find: the field that had the focus takes it back when the run screen is on top again, and brings itself into view over the row asked. The device note on picture 73 agrees ("the free notes field still focused").

What the correction costs: every change of a field is saved as it is typed (`onChanged` in run_fields.dart lines 507 and 714). So losing the focus loses nothing typed.

### (4) The new test of every screen
**It can fail on another screen.** I put the confirmation's `closingSkippedNote` into a 40 px box (F9) and its cases fail: `"An optional step left unanswered is recorded as skipped.": 13 lines in 40.0 px`, and the same in the other languages.
- A bare `SizedBox(width: 40)` inside a Column that stretches its children is forced back to the full width. The first attempt therefore did nothing; I had to wrap it in an `Align`.

**Nothing is skipped silently.**
- 921 tests, none skipped.
- If Roboto is missing it throws (`StateError`); it does not skip.

**Cost:** 104 s on its own, inside a unit-test step of 4:52.

### (5) What a screen reader hears
I printed the semantics tree at R11, with nothing typed and with readings typed.
- **The field:** heard as "Step 4, Cell 1, column MV, mV, Required", with its value "10.5".
- **The heading:** "MV" is excluded, so it is not heard twice.
- **Read-only values:** heard once, for example "Cell 1, column Actual: 47.2 mV".
- **The new line about the "/ .21" column:** heard in its new words.
- **The new "required" words:** heard through the same function; the implementer's test checks both what is drawn and what is heard.
- **A defect (should be corrected):** an empty cell is heard as nothing. See point 1 of "Should be corrected".

### (6) Nothing else changed
- **Every hunk belongs to a letter.** The extra fix in `_openingRow` (the free notes counted as a place) belongs to (c).
- **The new `RunNumberFieldRequest.form`** defaults to `labelled`, and nothing else changes. `FixtureNumberField` ignores it, as before.
- **Changed lines of existing tests:**
  - run_places_test, 3 tests: they now expect the top of the list, as (c) requires. They first check that the invented view answers no step.
  - worksheet_part_test and run_fields_test: they now expect the new line, and that no question identifier is drawn. Stricter.
  - The 200% small-phone test: it now checks the cell-by-cell layout, and still checks that nothing overflows (line 559).
  - history tests and run_screen_test: their finders now match the value drawn alone, together with what a screen reader hears.
- **integration_test/outcomes_test.dart:** one finder changed (`_heard`). A text counts only when what is heard ends with what is drawn, and the drawn text must not be empty. It still drives the application through its screens. No assertion is weakened.

### (7) My faults

| Fault | Planted | Result |
|---|---|---|
| F1 | unfocus removed | 3 fail |
| F2 | a new run opens at step 1 | 4 fail, for example `Actual: <1076.0>` |
| F3 | the new "required" case disabled | fail: `Expected 'Required only when the step is ticked.' Actual 'Required'` |
| F4 | the worksheet field no longer told its step | fail |
| F5 | the old skipped-steps text while blocked | fail: `['An optional step…', 'None.']` |
| F6 | every worksheet column takes input at both rows | fail: `Found 6 widgets … TextField` instead of 3 |
| F7 | warnings shown while the field has the focus | fail: 4 boxes instead of 2 |
| F8 | no warnings for the read-only cells | fail: 0 boxes instead of 2 |
| F9 | a text in a 40 px column on the confirmation | fail |
| F10 | SafeArea off the record | fail |
| F11 | the fallback's line no longer drawn once per column | **NO TEST FAILS** |
| F12 | read-only value without its unit | fail: no "10.5 mV" |
| F13 | the free-notes place ignored | fail |
| F14 | the computed columns dropped on a phone | fail: no "%:" |

## Must be corrected before the merge
None.

## Should be corrected (after the trip)
1. **A screen reader hears nothing for the empty cells of the worksheet.**
   - At R11 with nothing typed, "/ .21", "Actual" and "%" give empty nodes. "Cell n, column Actual: nothing entered" is not in the tree at all; I grepped the dump.
   - **Cause:** `said('')` in worksheet_part.dart and the `runNumberFieldEmpty` node in run_fields.dart (around line 191) put their label on `SizedBox(width: double.infinity)`, which has a height of 0. Flutter drops a node with no area from the tree.
   - **Before the round,** the Actual column was a visible "…: nothing entered" text, so it was heard. This is a regression for a screen reader only. Arnaud reads the screen, so it does not block the trip.
   - **The test does not prove it:** worksheet_part_phone_test.dart lines 248–256 checks the widget's `properties.label`, not the semantics tree.
   - **Correction:** put the label on the `_columnLine` container, or give the empty node the height of a line. Test with `find.bySemanticsLabel` under `ensureSemantics`.
2. **The fallback's one line per column is untested** (`RunWorksheetFallback`, run_rows.dart line 1295; F11 above). The application does not draw the fallback today. Add a test with two cells waiting for the same question.
3. **Empty container nodes in the tree:** the line nodes and the `_columnLine` nodes have no label. Merge each "heading: value" line into one node.
4. **The room test covers only 360×640 in portrait.**
   - The table layout (landscape, or 412 dp and wider) never goes through `expectTextsHaveRoom`. My landscape picture reads well, but a 915-wide case should be added.
   - It drags every Scrollable vertically, so a sideways Scrollable would be tried 60 times without moving.
5. **D72 (b) says "under it at full width" for what the field says.**
   - When the field sits beside the cell name, "Required" or a "not a number yet" message has the field's column (about 300 dp at 412), not the full width.
   - It is readable in every picture. Align it with the decision, or record that this is accepted.
6. **Cosmetic, some already listed by D73 for after the trip:**
   - "%: 94.40%" repeats the "%";
   - "Required" stays under a field that holds a value;
   - the title wraps onto two lines at 200%.

## For the device tester
On Arnaud's phone or a Pixel 8a-sized device, with the soft keyboard. These are the checks I could not run here.

1. **R11 and R42**, at 100% and 200%:
   - type in cells 3, 1, 2;
   - each value must be visible with "mV", and the keyboard must not hide the field being typed;
   - the Info and critical boxes must be at full width once the focus leaves.
2. **D73 (b):** type a free note, keep the keyboard up, touch the big button, then on the confirmation touch the card of step 9, then of a step after the first worksheet, then the last card. The run must come back at that step with the keyboard closed.
3. **D73 (c):** a new run opens with Diver, Date and Time in view. Tick step 1, leave the run, continue it: it opens at step 2.
4. **D73 (d):** step 7 Failed shows "Required only when the step is ticked."; step 8 skipped shows "Optional"; step 5 shows "Required".
5. **D73 (e):** the "/ .21" line has no "(question …)", in the run and in a record.
6. **D73 (f):** while something blocks, the new line and step 8 are shown, with no "None.". Once unblocked, the old sentence and step 34 are back.
7. **The end of the run list, of the confirmation and of a record:** whole above the navigation bar. At 200% the big button's text stays inside its shape.
8. **Rotate the phone on R11:** the table must be readable.
9. **Optional:** TalkBack on R11 with nothing typed, to confirm point 1 above.

## Requirements without a test, and gaps
- The gate's list of requirements not proven is unchanged by the round:
  - M5: FIELD-16, CELL-05c, CHK-32;
  - M6: FIELD-43;
  - M7: FIELD-21, FIELD-51 to 54, CHK-28, CHK-29, CHK-30, CHK-47, PRE-22b, PRE-23.
- **Tests that name a requirement:**
  - FIELD-59 (line 84) is proven by run_requirement_words_test.
  - FIELD-36 (line 86) is proven by confirmation_skipped_test.
  - CHK-27 (line 169: "it reopens where it was left") is proven by run_opens_at_top_test, run_places_test and run_screen_test.
- I did not reread section 4 of the requirements trace.

## What I did not review
- The documents of main merged into the branch.
- The translations of de, es and pl beyond their placeholders; they are drafts marked "to be reviewed".
- The four-theme contrast of the new layout, which screens_test checks.
- Anything on a device.

## Questions for Arnaud
None.
