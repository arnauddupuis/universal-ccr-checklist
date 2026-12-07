## Review of tasks H and I, wave 3 of M4: accessibility and presentation

**Verdicts:** H: do not merge yet. I: do not merge yet. Each needs small corrections, listed under "Must be corrected before the merge".

**What I reviewed:**
- **H:** a1a6dab in /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-h-a11y. `git rev-parse --show-toplevel` and `HEAD` match.
- **I:** 47e4ac9 in /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-i-a11y. `git rev-parse --show-toplevel` and `HEAD` match.
- **Probes and faults:** run in one copy at a time in /tmp/claude-1000/s/825097398976/scratchpad/rv-hi-a11y/p, which is now deleted.
- **What is left in the scratch folder:**
  - the probe sources, in `probes/`;
  - the logs `h-probe.log`, `i-probe.log`, `h-faults.out`, `i-faults.out`, `check-h.log`, `check-i.log`.
- Every fault was restored and compared with its checkout: no difference.

### tools/check.sh
- **H:** run once. Ends `00:53 +4: All tests passed!`, `PASS`, exit 0. `git status --short` empty before and after.
- **I:** run once. Ends `01:03 +4: All tests passed!`, `PASS`, exit 0. `git status --short` empty before and after.
- **`python3 -I tools/gate.py M4`:** "32 requirements, 6 not proven" on each branch alone.
  - H lacks CHK-17, CHK-18 and four more I did not print.
  - I lacks CELL-11c, CHK-01d, CHK-01f and three more I did not print.
  - These are the other task's requirements. I did not check the two branches merged.

### The lens, point by point

**1. Screens, states and cases**

What the cases hold:
- **H:**
  - settings: two units, long names, the phone in Spanish (the lines on translations), every write refused, opening, open failure, read failure;
  - levels: every state of a level (edited, set aside, not decided, the part limit), opening, read failure.
  - The dialog is tested apart in test/ui/levels/level_dialog_layout_test.dart, in two states (with a message; the question before leaving). That test runs the four guidelines plus 4.5:1 on the dialog's texts and 200% in 5 languages, so the dialog is checked as the screens are (only the tall view is missing).
  - Its premise is partly wrong: in my I probes, `textContrastGuideline` over the whole tree passed with a dialog open in all four themes.
- **I:** 33 cases, including a long name, five positions, three warnings on one cell, an archived unit, a removed cell, the refusals and "what is missing".

States with no case, probed (4 themes with android, labeled, textContrast and 4.5 custom; 200% at 360x640 in 5 languages):
- **I, the installation date field with an error** ("2026-13-45"):
  - **cut at 200% in all five languages**, e.g. `CUT(maxLines) "The month is from 01 to 12."` and `"Der Monat geht von 01 bis 12."`.
  - The cause is `CalendarDateField`'s errorText, which has no `errorMaxLines`. The author of I is right.
  - Themes pass.
- **I, the manufacture date field with an error:** cut in de and fr, even with `errorMaxLines: 4` (`"Schreiben Sie das Datum als JJJJ-MM oder JJJJ-MM-TT."`). en, es and pl pass.
- **I, four confirmation dialogs** (delete a unit, delete a cell, put a cell back, leave a form with input): all pass in the four themes and at 200%. The question before saving a corrected installation date (recorded checklists) was not probed.
- **H, the dialog at 200%:** see Must H2.

**2. Nothing said by colour alone**
- H, holds:
  - a level carries its word ("Critical warning: below 8.5 mV");
  - an edit says "Changed by you"; one set aside, "Your number, 31 mV, is set aside…"; an undecided level, "Not decided yet: this level cannot be changed.";
  - refusals are neutral `NoticeBox`es.
- I, holds: the archived notice, the removed notice, and `FieldMessage` (neutral, with an icon).
- **Exceptions:**
  - The errors of the date fields (`CalendarDateField`, and I's new `ManufactureDateField`, manufacture_date_field.dart:279) are drawn by `InputDecoration.errorText`, in `colorScheme.error` (red), with a red border and no icon. That is against D44 (ad) and rule R5.28 ("each colour has one meaning"). In the same form, `FieldMessage` is neutral.
  - In the settings, an archived unit's row does not say "archived" (settings_screen.dart:292), only the heading above it does.

**3. What a screen reader reads** (semantics tree dumped in en, in a tall view)
- **H, settings, the reading order is wrong in three places:**
  - The text field "Name" is read before its heading "Your name".
  - "None chosen: the unit created first is the default one." becomes the label of the section's node, so it is read **before** "Your units".
  - "Not chosen yet. In this version every pressure is typed and shown in bar, …" is read **before** the heading "Metric or Imperial" and its radios.
  - The cause: a plain `Text` with no node of its own (`_Paragraph`) is merged into the list item's node.
- **H, the radio groups:** they get `role: radioGroup`, each radio is checked or not, and is in a mutually exclusive group. The group has no name: the heading is a separate node.
- **H, the dialog:**
  - The field is labelled "Number". "mV" is a separate node, against R3.16 ("also part of the field's accessibility label").
  - "At most 2 decimals." is a separate node: not tied to the field, not a live region.
- **H, the levels screen:** every row has a button "Change the number" and "Back to the shipped value", with no level in the label.
- **I, the unit screen:** "Fixture model / 4 cells / Hardware options: …" is the parent node, read **before** the header that holds the unit name. The cell screen has the same structure (cell_screen.dart:132-158; not probed).
- **I, the date fields:**
  - The manufacture field is read "YYYY-MM or YYYY-MM-DD". The installation field is read "YYYY-MM-DD / Date".
  - The heading that says which date ("Installation date, optional") is a child node, read after the field.
  - The two calendar buttons are both "Open the calendar".
  - The installation error is read as the field's hint, so it is tied to its field.
- **I, the hardware options:** each radio is read "Fitted" or "Not fitted", with no option name. "Choose fitted or not fitted." and "Give the unit a name." are live regions that are not tied to their field.
- **I, the unit screen:** "Change the cell" and "Enter the cell" are repeated for each position with no position number.
- **Bar titles:** a header that names the route on every screen (ScreenBar). Destructive actions say what they destroy: "Delete the unit", "Delete the cell". The confirmation dialog of a unit names it.

**4. Wet hands**
- **Sizes:**
  - Targets are at least 48 dp, by the guidelines on every case (uiux.md R1.1).
  - "Delete" stands 24 dp apart at the end of the unit and cell screens (D44 (z), R1.5), and tests hold it (fault FI4 fails a test).
  - In I's dialogs, Keep and Delete are full-width rows 24 dp apart.
- **Keyboards:**
  - the name fields open a text keyboard;
  - the dates open `TextInputType.datetime`, with digits and "-" only;
  - a level opens `number` for months, and `numberWithOptions(decimal: true)` otherwise (R3.11, R8.18).
- **A second touch while a save runs:**
  - H: the Save button of the dialog is disabled while `_saving` is true, but `onSubmitted` (the keyboard's done key) calls `_save` with no guard (level_dialog.dart:282).
  - I: the buttons stay enabled. The view models drop the second touch (`_busy`), so nothing is written twice, but nothing on screen shows that the touch was taken (R1.7).

**5. The shared bar, at 200% on 360x640, measured in the test font**
- The test font's square glyphs are wider than a real font, so the real heights are smaller. To measure again on the device pass.
- No screen gives an `AppBar` (screens_test.dart:264).
- H:
  - settings: 128 dp, 184 in de;
  - levels: 128, 184 in es and pl, **240 in fr** ("Niveaux des cellules").
- I:
  - most titles: 128 to 240;
  - "Correct the removal date": 240 in en and pl, 296 in es, **352 in fr**, which leaves 288 dp of a 640 dp screen;
  - "Archived units": 296 in pl;
  - "Add a unit": 240 in fr.

**6. Typography**
- French: every `:` `;` `!` `?` in the new keys has a no-break space (H: 77 keys, I: 120 keys).
- Polish plurals: `unitCellCount` has =1, few, many and other; `cellRecordedBefore` has one, few, many and other (the fraction form). They are complete.
- Two remarks:
  - French mixes "check-list" (`cellRecordedBefore`, and the refusals on main) with "liste de contrôle" (`unitInProgressNotice`, `unitDeleteNotOffered`). This is for the domain-checker.
  - No German or Polish sentence is cut at 200% in the screen cases, apart from the date errors above, so none is cut at 100%.

**7. Faults** (H: test/ui and test/navigation; I: test/ui, test/widgets and test/navigation)

| Fault | Result |
|---|---|
| FH1 settings headings lose `header: true` | all pass |
| FH2 level box drawn neutral | 1 fails |
| FH3 dialog Cancel and Save 0 dp apart | all pass |
| FH4 Save enabled during a save | all pass |
| FH5 translation line in the critical style | 1 fails |
| FH6 settings paragraphs in `outline` | 7 fail |
| FH7 "Back to the shipped value" not 24 dp below | 1 fails |
| FH8 "Changed by you" emptied | 6 fail |
| FH9 unit suffix removed from the dialog | 1 fails |
| FH10 Save shrunk to 24 dp | 9 fail |
| FH11 settings unit name ellipsised | 10 fail |
| FI1 FieldMessage loses its icon | all pass |
| FI2 FieldMessage in `error` red | 1 fails |
| FI3 unit deletion dialog, Keep and Delete 0 dp apart | all pass |
| FI4 "Delete the unit" right under "Archive" | 1 fails |
| FI5 WideButton 30 dp with shrinkWrap | 194 fail |
| FI6 dates of a cell row cut to one line | 10 fail |
| FI7 archived notice dropped | 1 fails |
| FI8 removed notice dropped | 2 fail |
| FI9 UnitsHeader not a header | all pass |
| FI10 FieldMessage not a live region | all pass |
| FI11 manufacture error at one line | all pass |
| FI12 cell confirmations (`askBefore`) 0 dp apart | all pass |
| FI13 OutcomeNotice not a live region | all pass |

### Must be corrected before the merge

**Task H**
- **H1, the reading order of the settings** (settings_screen.dart:228-252, 299-329, 472-480):
  - each heading comes before its field;
  - "None chosen" comes after the radios of the default unit;
  - "Not chosen yet" and the PLAT-30 sentence come after "Metric or Imperial" and its radios.
  - One way: `Semantics(container: true)` on `_Paragraph`, and on the column of the name. The same rule as D51 (f).
  - Add a test that reads the order of the semantics nodes of the settings.
- **H2, the buttons of the dialog at 200%:**
  - Cancel and Save, and Stay and Leave, stack with **0 dp** between them in all five languages. Probe, de: Cancel at y 432-512, Save at y 512-592.
  - The `SizedBox(width: 24)` gives no height once `OverflowBar` stacks them. That breaks R1.4 (8 dp) and R1.5 (opposed actions 24 dp apart, or full-width rows), and FH3 passes.
  - Set `actionsOverflowButtonSpacing: 24` on both `AlertDialog`s (level_dialog.dart:147, 253), or use I's layout (full-width rows 24 dp apart).
  - Add a test of the gap at 200%.

**Task I**
- **I1, the accessible name of the date fields** (cell_parts.dart:115-136, 174-186; manufacture_date_field.dart:275):
  - a field must be read as its date ("Installation date, optional, YYYY-MM-DD"), not as its shape, or as "Date";
  - each calendar button must name its field ("Open the calendar: installation date").
  - For example, pass the heading as the `semanticsLabel` of the field, or make the heading the decoration's `label:` widget, which wraps.
  - Add a semantics test.
- **I2, the date errors cut at 200%:**
  - `CalendarDateField` (lib/widgets/date_field/date_field.dart, which is G's) needs `errorMaxLines`.
  - The manufacture error needs more than 4 lines, or none.
  - Add a screen case with a refused date in each of the two kinds of field. Today no case shows it, and FI11 passes.
- **I3, the reading order of the head of the unit screen** (unit_screen.dart:119-155): the model, the count and the options are read before the unit name. Give each line its own node, in order. Do the same for the cell screen (cell_screen.dart:132-158). Add a semantics test (D51 (f)).

### Should be corrected, can come later

**Before the gate:**
- **The red of the date errors.** Show the date errors in the neutral style with an icon (D44 (ad), R5.28), as `FieldMessage` does, or theme `errorStyle` and `errorBorder` away from `colorScheme.error`.
- **Labels with their context:**
  - H: "Change the number" and "Back to the shipped value" carry the name of their level;
  - I: "Change the cell" and "Enter the cell" carry their position;
  - I: "Fitted" and "Not fitted" carry their option;
  - in each radio group, the heading is the group's label.
- **Errors tied to their field:**
  - H's dialog error (NoticeBox, level_dialog.dart:285): read with the field (`errorText`, or a live region);
  - I's `FieldMessage` under the name field and under each option: likewise;
  - the dialog field's label carries the unit (R3.16).
- **Untested a11y properties** (FH1, FH3, FH4, FI1, FI3, FI9, FI10, FI12, FI13 all pass): headers, the dialog spacing, Save during a save, the icon of a field message, the 24 dp of the confirmation dialogs, the live regions. Add tests.
- **The keyboard's done key** in H's dialog saves again while a save runs (level_dialog.dart:282). Guard it with `_saving`.

**At the merge of H and I (main session):**
- `ArchivedUnitsScreen` has no entry once both are merged: H lists archived units inline in the settings, without "Archived on {date}". H's report, point 5, says so.
- Either link the screen from the settings, as the map wanted (O15), or add "Archived on {date}" to H's rows and drop the screen.

**For the device pass:**
- Measure the bar on a real font at 200%, mainly fr "Corriger la date de retrait" (352 dp in the test font) and "Niveaux des cellules" (240).
- Consider shorter titles ("Removal date").
- Check the `datetime` keyboard of Android has "-".
- Check what TalkBack says on the forms.

**Wave 4:** on I's forms, show that a save runs (a disabled Save, or progress), per R1.7.

### Remarks
- I's confirmation dialogs pass everything that I probed. A case for each would keep it so.
- The dialog test of H checks at 800x600, with no tall view: enough today.
- French uses both "check-list" and "liste de contrôle" (domain-checker).

### Not reviewed
- The behaviour, the data flow and the domain content of the texts (the other reviewers and the domain-checker).
- The two branches merged together.
- Not run, for the device-tester:
  - TalkBack on Android;
  - the font size of Android at its maximum with a real font;
  - the colour-blind check of R2.5;
  - the keyboard each field opens.

### Questions for Arnaud
None.

**Verdict H: do not merge yet** (H1, H2).
**Verdict I: do not merge yet** (I1, I2, I3).
