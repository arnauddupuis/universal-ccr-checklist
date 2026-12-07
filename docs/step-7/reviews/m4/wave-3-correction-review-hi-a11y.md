## Accessibility review of the M4 wave 3 correction round (tasks H and I merged)

**What I reviewed:** commit f92c035 (the merge of H at 060508b and I at 0048374), in /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-hic-a11y. `git rev-parse --show-toplevel` and `HEAD` match. Diffs read: 9ce482c..060508b (H) and 04a2462..0048374 (I). I also checked what the merge did to the shared files.

All probes and faults ran in one copy: /tmp/claude-1000/s/999080772659/scratchpad/rc-a11y/p. Its build and .dart_tool folders are deleted. Every planted fault was put back, and `diff -r` against the checkout's lib showed no difference.

### tools/check.sh (first run on the two branches together)
- **One run: exit 0.** Log: /tmp/claude-1000/s/999080772659/scratchpad/rc-a11y/check1.log
  - `03:35 +3985 ~1: All tests passed!`
  - `coverage: 11980 of 12258 lines = 97.73%`
  - `00:48 +4: All tests passed!`, `PASS`
- No "stale reading copy" message: the merge already carries de70a39, so a second run was not needed.
- `git status --short` was empty before and after.
- `python3 -I tools/gate.py M4`: "32 requirements, 2 not proven" (PLAT-30, PLAT-31; D44 (ae) keeps them out of the tests).
- No ARB file has a duplicate key after git's unread merge (I parsed all five).

### Each correction of my lens
- **H1, closed, but not in one state.** The dumps of the two-unit case read: Your name, Name, Optional, Your units, …, Default unit (group), radios, "None chosen…", Metric or Imperial, radios, "Not chosen yet.", the PLAT-30 note.
  - FH1 now fails 1 test.
  - **With exactly one unit, the order is still wrong:** see Must 1.
- **H2, closed.** Stacked at 200%, the buttons are 48 dp apart in all five languages, for both pairs (de Cancel 384–464, Save 512–592).
  - FH3 fails 1 test.
  - Without `actionsOverflowButtonSpacing` (X1), 6 tests fail.
  - Without the SizedBox (X1b), 1 test fails.
- **H correction 5, closed.**
  - "Change the number: Millivolts in air, Critical warning: below 8.5 mV" and its "Back to the shipped value: …" counterpart are read so.
  - The four settings groups are `radioGroup`s with their heading as label.
  - The dialog field is read "Number in millivolts (mV)" with the refusal as its hint, plus a live region.
  - FH4 fails 1 test. My faults N1 to N5 and N18 (labels and live region changed in a copy) each fail 1 test.
- **I1 and I3, closed.**
  - The dates are read "Installation date, optional, YYYY-MM-DD", and the calendar buttons "Open the calendar: Manufacture date, optional".
  - The unit head reads name (header), model, count, options. The cell head reads "Cell 1 · …" (header), kind, unit.
  - N9 fails 4 tests, N10 2, N15 2.
- **I2, closed.**
  - The first review's probe, run again, finds no cut in any language; it found seven before.
  - The two new screen cases are really checked: with the error cut to one line (FI11a), 10 tests of screens_test.dart fail, five per case (refused installation date and refused manufacture date, de/en/es/fr/pl).
  - A long label (X2) fails 1 test, a long hint (X3) 1, the manufacture hint (X4) 43.
- **I3 (the look of an error), closed on colour, not fully on look.**
  - It is neutral, uses `onSurface`, has an icon, and the field's red border is removed. It passes the four themes in the first review's probe (text contrast and 4.5:1 measured on the real Text).
  - N16 (red message) fails 9 tests, N17 (red border back) 4.
  - The implementer says D3a cannot fail a test: that is true. `neutralTheme` maps `error` to `onSurface` in that subtree, so nothing changes on screen.
  - The look is not the same as the form's `FieldMessage`: see Should 3.
- **I4 (a save that runs), closed for what is drawn.**
  - Probe on "Create the unit": the same node (id 46) stays a button, named "Saving…", disabled. The keyboard focus does not move.
  - **Nothing is announced when a save starts or succeeds**: no live region. A failure is announced: `OutcomeNotice` is a live region, and FI13 fails 1 test.
  - In H's dialog, Save is only disabled; nothing is said.
- **I5, closed.**
  - "Change cell 2", "Enter cell 3", "Fixture controller: fitted / not fitted". Each option group is labelled with its option name, and its heading is not read twice.
  - What is missing is read in the node of its field or group, as a live region.
  - FI1, FI3, FI9, FI10, FI12 and FI13 each fail a test; N6, N7 and N8 each fail 1.

**Faults of the first review, run again:** all of FH1 to FH11 and FI1 to FI13 now fail at least one test (FI11 and FI13 adapted to the new code, FH9 to the new suffix). In the first review, FH1, FH3, FH4, FI1, FI3, FI9, FI10, FI11, FI12 and FI13 passed every test.

**My own faults in the new semantics:** N1 to N11 and N15 to N18 each fail at least one test. Three pass every test:
- **N12:** the manufacture error dropped from the field's hint. It is still read, as a child node.
- **N13:** the running button has no name (`semanticsLabel: ''`). `expectWriteHeld` looks for the drawn text only.
- **N14:** the option heading read twice (its `ExcludeSemantics` turned off).

### Must be corrected before the merge
1. **The settings with ONE unit read the unit row before "Your units"** (settings_screen.dart:382, `_UnitRow`).
   - With a single `ListTile` in the section, its tap action merges into the section's node. The whole section, 368 dp tall, becomes one button labelled "Fixture unit … / Fixture model / Default unit".
   - Its children "Your units", "Add a unit", "Default unit" and the paragraph come after it. Probe, en and de: `#31 [button] label="Fixture unit with a long invented name …"` before `#32 [HEADER] "Your units"`.
   - This is the most common state, one unit and none archived. It breaks D56 (a), "each heading before its field".
   - The order test (settings_screen_test.dart:730) only reads the two-unit state.
   - Correction: give `_UnitRow` a node of its own (`Semantics(container: true)` around the `ListTile`), and add the one-unit state to the order test. The "Levels of the cell types" row has the same structure: the reminders heading and its text are children of that button.
2. **The cell screen reads its age limits before their heading** (cell_screen.dart:323–353, `_AgeLimits`).
   - Every line of every limit, about 20, is merged into ONE node read before `[HEADER] "Age limits"`. Probe: `#44 [] label="Counted from the installation date (limit edited by you) / Info from 2030-10-09 / …"` then `#45 [HEADER] "Age limits"`.
   - This predates the round, but it is the cell screen of D56 (a) ("what a screen reader reads follows what is drawn"), and these are the dates of the warnings.
   - Correction: one node per limit (`Semantics(container: true)` on each limit's Column, or on each `CellLine`), and a test of the order.

### Should be corrected, can come later
1. **Wave 4: headings read twice.** In the settings, each group of choices is read as the heading and then as the group label with the same words ("Default unit" header, then "Default unit" radioGroup). The same happens in I's forms ("Model", "Number of cells", "Type of the new cell"). The option groups avoid it by excluding the drawn heading. Pick one of the two, after the device check that TalkBack stops on the group node.
2. **Wave 4: a date error is read twice.** It is the field's hint, and the `DateFieldMessage` text is also a child node (`#57 [] "This day does not exist in that month."`). It is not a live region, so it is not announced when it appears on leaving the field, unlike `FieldMessage`. Exclude the drawn text from semantics and announce it as `FieldMessage` does.
3. **Wave 4: the date error does not look like the form's messages (D56 (c)).** `DateFieldMessage` uses `bodyMedium` with an 18 dp icon (date_field.dart:661–670). `FieldMessage` uses `bodyLarge` with a 24 dp icon and other padding (units_parts.dart:89–110). Share one style.
4. **Wave 4: tests missing for N12, N13, N14.** A semantics check that the running button keeps a name (its label "Saving…"), that the option heading is read once, and that the manufacture error is the field's hint.
5. **Wave 4: R1.7 and what a screen reader hears during a save.** A start and a success are not announced, and H's dialog shows only a disabled Save. Consider a live announcement of "Saving…" and of the end, after the device check below.

### Remarks
- In the dialog of a level, "mV" is read again after the field's label "Number in millivolts (mV)", and the refusal is read twice (hint and live region). Harmless.
- "Change the number: …" names the quantity and the limit, not the cell type: two types with the same quantity and limit would read the same. The headings give the context.
- The first review's probe gives the same bar heights as before (fr "Correct the removal date" 352 dp, pl "Archived units" 296 dp). That is for the device pass.

### Not reviewed
- The behaviour and the domain content (the other reviewers).
- Nothing ran on a device. For the device tester, in wave 4:
  1. TalkBack on the settings: one stop per heading and per radio group, or two? Is the order right with one unit (after Must 1)?
  2. TalkBack on a cell form: a refused date, said on leaving the field? read once?
  3. TalkBack on "Create the unit" and "Delete the cell" with a slow save: is "Saving…" or "Deleting…" said? where does the focus go after the screen closes?
  4. TalkBack on the dialog of a level: the refusal is announced; a success closes it silently.
  5. Android at its largest font size, with the real font: the bars (fr "Corriger la date de retrait", "Niveaux des cellules"); the dialog's two buttons stacked and 24 dp apart; the date errors on several lines.
  6. The `datetime` keyboard of Android offers "-".
  7. The colour-blind check of R2.5 on the neutral date error.

### Questions for Arnaud
None.

All logs and fault results are in /tmp/claude-1000/s/999080772659/scratchpad/rc-a11y/. The fault results are `n-faults.out`, `h-faults.out`, `i-faults.out` and `x-faults.out`; the semantics dumps are `sem.txt` and `sem-rect.txt`.

**Verdict: do not merge yet** (Must 1 and Must 2: each is a few lines with an order test).
