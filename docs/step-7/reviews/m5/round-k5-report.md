## Report of round K5: the worksheet on a phone, the lists above the navigation bar, and the test that would have shown both (decision D72 (b) to (e))

All four letters are done and committed. `tools/check.sh` exits 0 on my last commit and the tree is clean. Nothing was guessed about rebreathers or cells: the worksheet shows exactly what the view of the runs repository gives. Only the layout changed.

### A SEAM I CHANGED (read this first)

**`lib/ui/run/run_row_parts.dart`: one addition, with a default.**
- New enum `RunNumberFieldForm { labelled, bare }`.
- New field `RunNumberFieldRequest.form`, which defaults to `RunNumberFieldForm.labelled`.
- In the `bare` form:
  - the field draws no label inside itself and no judgement under itself (the worksheet part draws the judgements, from the same slot);
  - read only, it shows the value with its unit alone, and nothing at all when nothing is stored;
  - a screen reader hears exactly what it hears today (the step, the cell and the column, then the value or "nothing entered").
- Nothing else in that file changed meaning. `runs_repository.dart`, `run_view.dart`, `timer_alerts.dart`, the route arguments and the constructors of `CompleteButton` and `RunClosingMenu` are untouched.

**Not seams, but changed:**
- `RunNumberField` in `run_fields.dart` gained two parameters with defaults: `bare` and `labelAbove`.
- `runFieldDecoration` now accepts `label: null`.
- The field builder in `run_rows.dart` passes `bare: request.form == RunNumberFieldForm.bare`.

### `tools/check.sh`
- **Before any change** (at 0b38367): exit 0. Unit and widget tests: `07:24 +5390 ~1: All tests passed!`; integration tests: `02:47 +10: All tests passed!`, then `PASS`, `EXIT=0`.
- **On the last commit, 988e750:** exit 0. Unit and widget tests: `04:31 +6370 ~1: All tests passed!`; integration tests on Linux: `01:51 +10: All tests passed!`, then `PASS`, `EXIT=0`.
- Two earlier runs failed and I fixed both causes:
  - the new text lacked the "to be reviewed" note in de, es and pl, and the French colon needed a non-breaking space (`translation_drafts_test`);
  - `integration_test/outcomes_test.dart` read the text drawn in a record (see below).

### Gates: `python3 -I tools/gate.py M5`, `M6`, `M7`
- `M5: 27 requirements, 3 not proven` (FIELD-16, CELL-05c, CHK-32)
- `M6: 11 requirements, 1 not proven` (FIELD-43)
- `M7: 35 requirements, 11 not proven` (FIELD-21, FIELD-51 to 54, CHK-28, CHK-29, CHK-30, CHK-47, PRE-22b, PRE-23)
- None of these three milestones is in `tools/gates-done.txt` (it lists M0, M2, M3). I removed no requirement number from any test, so this round cannot lower a count. I did not run `gate.py` before my changes, so I have no before/after comparison.

### Worktree, branch, commits
- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_03fec4da-de7-1`, branch `worktree-wf_03fec4da-de7-1`, started from 0b38367.
- Commits, in order:
  - 797384a (c): the test that every text and field has room
  - 7705aeb (b): the worksheet drawn cell by cell
  - eb3f2e8 (d): the three lists end above the navigation bar
  - 726a0cf (e): the big button's text stays inside its shape
  - 6c59669: the translation-note fix for the new text
  - 988e750: the outcomes test fix and the six pictures
- `git status --short`: empty.

### (b) The worksheet on a phone: done (7705aeb, 6c59669)

**What `lib/ui/run/parts/worksheet_part.dart` now draws:**
- **The table**, with its columns side by side, only where the width holds every column with its content (`WorksheetPart.tableWidth`).
- **Otherwise, cell by cell (key `worksheetCells`)**, for each position:
  - the cell's name;
  - beside it, the field that this row fills, under its column heading, with no label inside (`bare` form). If the width left beside the name is less than the field width, the field goes under the name;
  - under the field: Required, not saved, not a number yet, too many decimals (the field's own lines);
  - each other column as a line "heading:" followed by its value: a computed number, nothing while a reading is missing, the dash of a computation not done;
  - a column typed at another row: its entry read only, nothing drawn when it has no entry yet (a screen reader still hears "… nothing entered");
  - then the judgement boxes of all the cell's slots, at the full width of the worksheet, once per row.
- **While the field takes input**, its own boxes wait until it loses the focus, as the field did before (rule R3.18). The part follows this with a `Focus` around the field.
- **Unchanged:** the lines under the worksheet (no cell, several cells, the one line of question Q3) and TX10 and TX11.
- **A record** uses the same layout, with every typed reading shown as a value.

**Deleted:** `lib/ui/run/parts/linked_scrolls.dart`. It was the linked sideways scroll, and nothing uses it now.

**The fallback (`RunWorksheetFallback`):** it already drew one field per line at the full width of the list, with the judgement boxes under each field at full width. Its fields are now named above them (`labelAbove`), never inside.

**New text:** `worksheetColumnHeading`.

| Language | Text |
|---|---|
| en | `{column}:` |
| de | `{column}:` |
| es | `{column}:` |
| pl | `{column}:` |
| fr | `{column} :` (non-breaking space before the colon) |

All five are drafts, added after the last `worksheet…` key.

**New tests:**
- `test/ui/run/parts/worksheet_part_phone_test.dart`, with the real `RunNumberField` on the shipped W1:
  - on a 412 dp phone at 100% and 200%, in five languages: cell by cell, no table, nothing scrolling sideways, every text and field has room;
  - FIELD-19 (REQUIREMENTS.md line 99): no label, hint or label text in the field; the field is at least `fieldMinWidth × scale` wide; the heading sits above the field and the cell name before it; the value typed ("10.35") shows;
  - LIN-09: the cells come in the order of the view;
  - lines "heading: value", "nothing entered" never drawn, an empty column heard as empty;
  - judgement boxes at the full width of the worksheet, hidden while the field has the focus and shown after;
  - a record has no field and shows each reading as a value;
  - both sides of the table width: at the width the table needs, a table; 1 px less, cell by cell. Run for read only and not. The test also checks that 412 dp is narrower than the table at R42.
- `test/ui/run/run_worksheet_fallback_phone_test.dart`: the fallback at 360 and 412 dp, 100% and 200%, five languages: each field named above it, and room everywhere down the list.

**Faults**, each applied alone in a copy of the project in my scratch folder, then the tests run:
- F1, the field back in a 72 dp column: 10 tests fail. `Expected: a value greater than or equal to <127.5> Actual: <72.0>`, and the room check fails.
- F2, a label floating inside the field: 10 tests fail. `Expected: null Actual: ExcludeSemantics:<ExcludeSemantics(excluding: true)>`.
- F3, the judgement boxes drawn in the field's column: `Expected: a numeric value within <0.5> of <396.0> Actual: <283.09…>`.
- F4, "nothing entered" drawn for an empty column: `Expected: no matching candidates Actual: … Found 3 widgets with text containing nothing entered`.
- F7, the wide table on a narrow screen: 25 tests fail, for example `Found 0 widgets with key [<'worksheetCells'>]` and `Expected: … >= <127.5> Actual: <118.0>`.

### (c) The test that would have shown it: done (797384a)

**`test/ui/screens_room_test.dart`** runs every case of every screen: 91 cases × 5 languages × 100% and 200%, on 360×640 (the small phone of rule R8.13), scrolled to the end. The cases list and how a case is opened moved, unchanged, into `test/ui/screen_cases/all_cases.dart`, which `screens_test.dart` now imports.

**The two checks, in `test/ui/text_room.dart`:**
1. **No text of more than two lines is narrower than four ems** of its own letter size, or than its own longest word when that word is shorter.
   - Why four ems: they hold about eight letters of Roboto, a whole common word in all five languages. Narrower than that, words are cut into pieces, down to one letter per line.
   - A box of four ems may still break one very long German or Polish word at 200% on a small phone. That remains readable, so it is let pass.
   - Using "narrower than the text's longest word" as the bar instead flagged legitimate texts: "niezatwierdzona" at 200% (248 px in a 232 px box).
2. **Every text field's editable area is at least as wide as "10.35"** in its own style and at its text size, plus the cursor. The unit is drawn beside that area.

**Why a separate file, in Roboto:** the font of flutter_test draws every letter one em wide, about twice as wide as Roboto. In it, "manufacturer's" at 200% is wider than a whole small phone. The new file loads the Roboto of the Flutter SDK (`bin/cache/artifacts/material_fonts`) for its own process only. `screens_test.dart` keeps the wider font for its overflow checks, so those are not weakened. If the SDK's Roboto cannot be found, the test fails; it does not skip.

**Run on the code before (b):** 110 tests failed, all on the run screen and the record (the worksheet). For example, "the real Sidewinder run: the timers stopped short…, en", normal text size:
```
'"Cell 1, column MV": 4 lines in 42.7 px, it needs 56.1 px for a word',
'"Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.": 79 lines in 0.0 px, it needs 64.0 px for a word',
'"Critical warning: Below 35 mV.": 26 lines in 0.0 px, it needs 64.0 px for a word',
'"Critical warning: Below 75 %.": 25 lines in 0.0 px, it needs 64.0 px for a word',
'"Cell 1, column Actual": 5 lines in 42.7 px, it needs 56.1 px for a word', …
```
**After (b):** `01:37 +921: All tests passed!`

### OTHER SCREENS THE NEW TEST OF (c) FOUND
None. Every failure before (b) came from the worksheet in run-screen and record cases. All other screens (home, units, cells, settings, closing, history) pass at 100% and 200% in the five languages.

### (d) The lists end above the navigation bar: done (eb3f2e8)
- The home screen and the screen of a unit wrap their body in `SafeArea`. The run screen, the final confirmation and the record now do the same.
- New test `test/ui/run_closing/lists_above_bar_test.dart`, on a 412×915 phone with a bottom view padding of 48:
  - each of the three lists ends at or above 867 and its last element is whole above that;
  - on the run screen, the free-notes field, brought into view by the focus, sits above the bar.
- Faults F5a (run), F5b (confirmation) and F5c (record): each prints `Expected: a value less than or equal to <867.0> Actual: <915.0>`.

### (e) The big button's text stays inside its shape: done (726a0cf)
- `ClosingButton` in `closing_texts.dart` (filled and outlined) is now a rectangle with corners of 12 (`cornerRadius`) instead of Material's pill. The pill's rounded ends grow with the button's height; a corner no larger than the padding (12 above, 16 beside) keeps every line inside.
- New test `test/ui/run_closing/big_button_shape_test.dart`: at 200%, five languages, on 412 and 360 dp. For the big button of the run screen and of the final confirmation, every corner of each text box lies inside the button's drawn shape.
- Fault F6 (back to the pill): 10 tests fail, `Expected: true Actual: <false>`.

### The pictures, and what I saw
- **How they were made:** a test in my scratch folder pumped the run screen on the real shipped Sidewinder list. The state is `stoppedShort` from `real_sidewinder_reads.dart`: every reading typed (invented values), cell 3's oxygen reading low. Surface 412×915 with a bottom padding of 48, at 100% and 200%, in Roboto and Material Icons loaded from the SDK.
- **Copied and committed** in `docs/step-7/trip-device-run/`:
  - `k5-worksheet-R11-100.png`
  - `k5-worksheet-R42-100.png`
  - `k5-worksheet-R42-100-warnings.png`
  - `k5-worksheet-R11-200-typing.png`
  - `k5-worksheet-end-100.png`
  - `k5-worksheet-end-200.png`
- **What I saw:**
  - Each cell shows "Cell n" beside its column heading, with the field below the heading. The value (10.5, 47.2, 21.3) is fully visible with "mV" at the right, with nothing in the field but the value and the unit.
  - "Required" sits under the field, then "/ .21: —", "Actual: 47.2 mV" and "%: 94.40%". The info box about the manufacture date is at full width.
  - Under cell 3: the info, then "Critical warning: Below 35 mV." and "Critical warning: Below 75 %." at full width.
  - Then the Q3 line, TX10 and TX11.
  - At 200%, the field drops under the name and shows "10.35 mV" while typing. The focused cell's info box is hidden until the focus leaves.
  - The end of the list: the big button whole above the bar area, at 200% its text wrapped inside the rounded rectangle.
- **Also noticed, not changed:**
  - "Required" stays under a field after a value is typed (the device look noted it too).
  - At 200% the app bar title wraps onto two lines.
  - "%: 94.40%" repeats the % sign, because the heading is the column label.

### Existing tests I corrected, each with its reason
- `test/history/record_test.dart` and `test/history/history_real_test.dart` (FIELD-19): they looked for the drawn text "Cell n, column X: value". The value is now drawn alone at its cell and heard with its label. The check now looks for a `Text` whose drawn text is the value and whose spoken label is "label: value". This is stricter, not weaker.
- `test/ui/run/parts/worksheet_part_test.dart`: the 200% small-phone test of the sideways scroll is replaced, because D72 (b) removes that scroll. It now checks cell by cell: no table, no scrolling, each name in its line, no overflow.
- `test/ui/run/run_fields_test.dart` (the `_field` finder and the fallback's `widgetWithText(TextField, …)`) and `test/ui/run/run_screen_test.dart` (the per-cell fields of the fallback): the fallback's label is now above its field, not inside. They now find the `TextField` of the `RunNumberField` that draws that label text.
- `integration_test/outcomes_test.dart`, in `_expectRecordShows`: I added `_heard()`. For a value drawn alone it takes what a screen reader hears, and only when that ends with the value drawn. This is the only finder there that changed.
- `test/ui/screens_test.dart`: the cases list and `_open` moved to `all_cases.dart`. No check changed.

### FOR THE DEVICE TESTER
Photograph, at the normal text size and at 200%:
- R11 and R42 with readings typed. Each value must be visible in its field, with "mV" beside it and no label inside.
- Moving the focus from cell 1 to cell 2. The info box must appear at full width under cell 1, never one letter per line.
- A cell with a low oxygen reading. Its critical boxes must be at full width.
- The end of the run list. The big button must be whole above the navigation bar.
- The free-notes field, focused. It must sit above the bar.
- The final confirmation scrolled to its end, and a record scrolled to its end. Both must end above the bar.
- The big button at 200%. The text must stay inside the rounded rectangle.
- If possible, the worksheet in landscape. Where the table fits it should appear as a table, otherwise cell by cell.

### Decisions taken (presentation, D20)
- **Field width:** at least 128 dp at the normal text size, growing with the text, or wider if measured "10.35" + unit + paddings needs it. "10.35" plus its unit box (at least 48 wide, or unit + 20) plus 40 of padding, measured in the field's own font.
- **Field position:** beside the cell name when the width left (width − name − 16) holds it, otherwise under the name.
- **Table width:** the sum of the column widths, each the widest of its heading, unit, values and field width, plus a gap of 8. The table is used only when the width is at least that; it then spreads the extra width across the columns, rounded down to whole pixels. Table cells have 8 above and below so no text touches the rules between lines.
- **Name style:** titleMedium for the cell name, labelLarge for headings.
- **Judgement boxes:** in the table too, they are drawn under the line at full width.
- **Room-check widths:** four ems for a word, and "10.35" for a field, as described in (c).
- **Navigation bar:** `SafeArea`, as on the home screen.
- **Closing buttons:** corners of 12.

### What I did not do
- I started no device and no Android build.
- The fallback, read only, still shows "label: nothing entered" at full width. Nothing in the application uses the fallback, because the route puts the M6 parts in the slot.
- I left "Required" under a filled field, and the wrapped title at 200%, as they are.
- `FixtureNumberField` (a test fixture) ignores `form`, as it did before.
- My scratch copy of the project is deleted. Only small logs, the picture test and the pictures remain in `/tmp/claude-1000/s/999080772659/scratchpad/trip-k5`.

### Changes needed in shared files
None beyond the seam addition above.

### Questions for Arnaud
None.
