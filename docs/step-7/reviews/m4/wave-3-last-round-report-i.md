## Task I, last round (D58): report

All five points are done. `tools/check.sh` exits 0 on the last commit, 6b79991, with a clean tree. Two of my choices need your eye. On point 3, the date error is read from the field's **label**, not its **hint**: Flutter's engine allows nothing else. On point 2, the **archive** button is now also checked during a deletion. Both are under "Decisions taken".

### tools/check.sh (last commit 6b79991, clean tree before and after)
```
01:12 +3793 ~1: All tests passed!
coverage: 11189 of 11454 lines = 97.69% (minimum 85%), 127 files under lib/, 8 excluded
00:27 +4: All tests passed!
PASS
exit 0
```
Log: /tmp/claude-1000/s/825097398976/scratchpad/m4w3-i/r5/check-final.log

### python3 -I tools/gate.py M4
`M4: 32 requirements, 6 not proven`. The six are PLAT-30, PLAT-31, CELL-07b, CELL-11c, CHK-01d and CHK-01f.
- `git grep` finds no test that names CELL-07b, CELL-11c, CHK-01d or CHK-01f, at 0048374 or at HEAD. They are task H's, so they are not proven on this branch alone.
- The reviewers counted "2 not proven" on the merge of H and I.
- My changes do not affect this count.

### Git
- Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_783ee934-979-2, branch worktree-wf_783ee934-979-2.
- Started from 0048374.
- abd316d: points 1 to 4.
- 6b79991: the held deletion of a unit also checks that "Archive" is disabled (the reviewer's fault R7).
- `git status --short`: empty.
- No other agent's commit or edit appeared while I worked.

### Each point

**1. Age limits read after their heading: done (abd316d).**
- Each limit in `_AgeLimits` of `lib/ui/cells/cell_screen.dart` is now its own node. The "not decided" and "not read" lines are too.
- New test in `test/ui/cells/cells_screen_reader_test.dart`, "the days of the age limits are read after their heading…". It uses a cell with ten limits, the first one edited. It holds:
  - "Age limits" comes first, then one node per limit, each with its lines in the order drawn;
  - every line with a date is read exactly as often as it is drawn.
- Faults, each fails this test (1 test each):
  - P1: a limit is not a container;
  - P1b: the limits have no node, as before the round;
  - P1c: a date line is read twice.
- The reviewer's semantics probe, run again: `#45 [HEADER] "Age limits"`, then `#46 "Counted from the installation date (limit edited by you) / Info from 2030-10-09 / Warning from 2031-04-09"`, then one node per limit, up to #55. Before the fix, all the limits were one node, #44, read before the heading.

**2. Nothing opens another screen during a write: done (abd316d, 6b79991).**
- While a write runs, these are disabled:
  - unit screen: "Correct the unit", "Enter the cell", "Change the cell", and the cell rows (installed and removed);
  - cell screen: "Correct the cell", "Change the cell", "Remove the cell", "Correct the removal date".
- New tests in `units_busy_test.dart` and `cells_busy_test.dart` (an installed cell and a removed cell). Each holds a deletion, checks that every such button is disabled and that touching it opens nothing, then releases the deletion. It ends on the home screen, with no form opened.
- Faults P2a to P2h (each button left enabled) each fail 1 or 2 tests. R7 (archive left enabled) now fails 1 test; before, it failed none.
- Reviewer probes, run again:
  - P4: `"Correct the unit" enabled during the delete: false`, `after its touch: top UnitScreen`, `after the delete ends: top HomeScreen`.
  - P7: correctCell, changeCell and removeCell all `disabled`, `after touching changeCell: top CellScreen`, `after the delete ends: top HomeScreen`. Before: all three `enabled`, ChangeCellScreen opened and was closed by the deletion.
- The code comment "a deletion that ends leaves this screen" is reworded and now true.

**3. The date error: read once, announced, one look: done (abd316d).**
- **One look, from one place.** The new file `lib/widgets/date_field/field_message_line.dart` holds `FieldMessageLine`: a 24 dp icon, an 8 dp gap, `bodyLarge` text in `onSurface`, and the shared padding. Both `FieldMessage` (the forms) and `DateFieldMessage` (both date fields) use it.
- **Read once.** The drawn error is excluded from the semantics tree. The error is read in the field's own node, after the field's name. The probe dump shows: `#47 [textField,LIVE] label="Installation date, optional, YYYY-MM-DD / This day does not exist in that month."` The separate node #57 is gone.
- **Announced.** The field's node is a live region while the error shows, the same way the forms' messages are announced.
- New tests in `cells_screen_reader_test.dart`:
  - read once in the field's node, after its name, as a live region, for both fields;
  - same text style, icon size and gap as a form message, starting at the left edge of the field like that message.
- The contrast test in the four themes and the two 200% screen cases still pass, and still fail on the reviewers' faults, adapted to the new code:

| Fault | Tests failing |
|---|---|
| N16 (red) | 6 |
| N17 (red border back) | 4 |
| FI11 (cut to one line) | 18 (screens_test.dart, five languages) |
| FI1 / D3c (no icon) | 7 |
| FI10 (not a live region) | 2 |
| X2, X3, X4 (label or hint cut) | 1, 1, 43 |
| P3a (no live region) | 1 |
| P3b (drawn text read as a second node) | 1 |
| P3c (error dropped from the field) | 3 |
| P3d (old look) | 1 |
| P3e (moved from the field's edge) | 1 |
| P3f (form message in another look) | 2 |

**4. The missing tests: done (abd316d).**

| Fault | What it does | Tests failing | Where |
|---|---|---|---|
| R8 | edited manufacture limit drawn without its mark | 1 | new test in `cell_screen_test.dart` |
| R9 | month alone drawn with the day's text | 1 | new French test: "Fabriquée en 2026-08" |
| N13 | running button has no name | 10 | `expectWriteHeld` now checks the button's label is "Saving…" / "Deleting…" |
| N14 | option heading read twice | 1 | option test in `units_screen_reader_test.dart` |
| N12 (adapted) | manufacture error dropped from its field | 1 | new read-once test |
| N11 (adapted) | shared date field error dropped | 3 | same, and the existing tests |

**5. Nothing that was right moved: done.**
- Typed-dates probe (20 cases) and cell-dates probe (domain check): byte-identical (`cmp`) to probe-typed-dates-final.txt and probe-cell-dates-final.txt of the round before.
- Earlier rounds' fault scripts, run again: 110 faults in faults_d56.py (groups mine, a11y, cells, units).
  - 100 fail at least one test.
  - M10 and W19 pass, as in the reviewers' run. The reviewer explains M10 (the real date is the fixture day) and calls W19 equivalent.
  - 8 were not run because their text moved (FI11b, D3a, D3a2, D3c, FI1, FI2, FI10, FI11). Their adapted versions fail tests (table above).
- Also run: N6 to N10 and N15 of the a11y review (1, 1, 1, 5, 2 and 2 failing), and R1 (adapted) to R13 of the I review. All fail at least one test except R7, which the new check of 6b79991 now catches.
- Logs: /tmp/claude-1000/s/825097398976/scratchpad/m4w3-i/r5/ (faults-r5.log, faults-earlier.log, faults-n.log, faults-rc.log, held-p4.log, held-p7.log, sem-final.txt). The fault scripts are in /tmp/claude-1000/s/825097398976/scratchpad/m4w3-i/tools/ (faults_r5.py, faults_n.py, faults_rc_again.py).

### Texts
No text changed and none is new. No file of lib/l10n was touched.

### Decisions taken
1. **Point 3: the date error is in the label of the field's node, not its hint.** D58 asks for the error to be the hint, read once and announced as a live region. With Flutter 3.50.1 those three cannot all hold:
   - The Android bridge announces a live region only when its **label** changes: `if (object.hasFlag(Flag.IS_LIVE_REGION) && object.didChangeLabel())`, AccessibilityBridge.java line 1683. A hint that changes is never announced.
   - Android sets NO_ANNOUNCE (`accessibilityFeatureFlags |= AccessibilityFeature.NO_ANNOUNCE.value`, line 571), so an explicit announcement is not supported there. Material's own date picker uses a live region in that case.
   - So I put the error in the label, after the field's name, with a live region while it shows. This is exactly how `FieldMessage` is read in the forms.
   - TalkBack hears the same words either way: for a text field, Android joins label and hint into one hint text (BaseRoleConfigurator.java, `setHintText(node.getTextFieldHint())`).
   - On iOS, a label is read even when the user has turned hints off.
   - The N12 test therefore holds that the error is read once in the field's node.
   - If the main session wants the hint after all, the change is one line in `DateFieldMessage.readWithField`, and the error is then not announced on Android.
2. To keep the name before the error, the shared date field and the manufacture date field now always read their name from `readWithField`. The label drawn inside the field is excluded from semantics. Without this, a field with no `semanticsLabel` would read its error before its name.
3. I corrected three existing lines that my change made wrong, without weakening them:
   - `cells_screen_reader_test.dart`: `hint == error` becomes `label == name + "\n" + error`;
   - `date_field_test.dart`: the same for the label;
   - `date_field_test.dart`: `(decoration.label as Text).data` becomes "finds the label text inside `decoration.label`".
4. The held deletion of a unit also checks that "Archive" is disabled (R7). This goes slightly beyond point 2 and costs one assertion.

### What I did not do
- I did not touch lib/ui/settings, lib/ui/levels, the shared lists, `tools/check.sh` or the wall test.
- I ran nothing on a device. For the device pass: whether TalkBack announces the date error when the diver leaves the field, and reads it once.
- The scratch copy's build and .dart_tool folders are deleted, and the probe files are removed from it.

### Changes needed in shared files
None.

### Questions for Arnaud
None.
