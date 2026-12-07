## Last-round review of tasks H and I (D58), merged commit 0a8ad33

**What I reviewed:** commit 0a8ad335ebdddb2a58cc19ca0b8418ca8da751d0, in /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-hil (`rev-parse --show-toplevel` and `HEAD` checked). I read the whole round, `git diff f92c035 0a8ad33` (23 files), the three reviews it answers and the two reports of the round. I did not call the advisor.

### tools/check.sh (first run on H and I together after the round)
- **Exit 0.** Log: /tmp/claude-1000/s/999080772659/scratchpad/rl-hi/check.out
  - Unit and widget tests: `01:39 +4000 ~1: All tests passed!`
  - Coverage: `11993 of 12271 lines = 97.73% (minimum 85%)`
  - Integration: `00:42 +4: All tests passed!`, `PASS`
- `git status --short` was empty before the run and after it (also at the end of the review).
- `python3 -I tools/gate.py M4`: `M4: 32 requirements, 2 not proven`. The two are PLAT-30 and PLAT-31, kept out of the tests by D44 (ae).

All probes and faults ran in one copy, /tmp/claude-1000/s/999080772659/scratchpad/rl-hi/p.
- Every fault was put back, and `diff -rq` of lib and test against the checkout is empty.
- The copy's build and .dart_tool folders are deleted.

### D58, point by point

**(a) Two "must": closed.**
- I used the accessibility reviewer's semantics probe, adapted in two ways: it always prints the empty nodes, and its cases are built from the test fixtures, not from screen cases. Dump: /tmp/claude-1000/s/999080772659/scratchpad/rl-hi/sem.txt
- **Settings**, in en and de, with no unit, one unit, two units, no unit and one archived, and one unit and one archived. In every state the order is:
  - the "Your units" header;
  - each unit row, a button of its own;
  - "Add a unit";
  - "Archived units (1)", when there is one;
  - the "Default unit" header, then its sentence or its group.

  Nothing is read twice and nothing drawn is left unread.
- **The "Levels of the cell types" row: the implementer of H is right.**
  - In my dump, the button and two empty nodes are siblings. One empty node holds the "Cell age reminders" header, the other holds the text.
  - The reviewer's own empty-node dump on f92c035 (rc-a11y/sem-rect.txt, #72 to #76) shows the same siblings. The dump without empty nodes made them look like children of the button.
- **The cell screen** (fixtureFullCellDetail: ten limits, the first one edited, en and de):
  - `[HEADER] "Age limits"` comes first.
  - Then one node per limit, #46 to #55.
  - Every date and level line drawn is read once, under its own limit, in the order drawn (I compared the dump with the drawn Text list).
- **Faults:**
  - F1, `_OwnNode` not a container: 2 tests fail.
  - X7, adapted to `_OwnNode`: 3 tests fail.
  - The implementer's P1a to P1c were not rerun.

**(b) Nothing opens another screen during a write: closed.**
- Probe with a held deletion (/tmp/claude-1000/s/999080772659/scratchpad/rl-hi/held.txt):
  - unit screen: every button and both cell rows are disabled, and a touch on each opens nothing;
  - cell screen, installed cell and removed cell: the same.
- The system back and the bar's back leave the screen in place.
- When the deletion ends, the diver is on the home screen.
- When the deletion is **refused** (`DiverRefusal.recordedRuns`):
  - the diver stays on the screen;
  - every button works again;
  - the sentence "Checklists are recorded on this unit: it can be archived, not deleted." is shown;
  - "Correct the unit" or "Correct the cell" then opens its form.
- No form can be open during the write, so nothing typed can be lost.
- **Faults:** R7 fails 1 test, F4 (cell rows left enabled) 1, F5 ("Correct the removal date" left enabled) 1.

**(c) The running save, the date error, and the missing tests: closed.**
- **The dialog shows "Saving…".** I probed it at 200% on a 360×640 phone, with the save held (`probes/zz_rl_saving_layout_test.dart`):
  - In all five languages the two buttons are stacked 48 dp apart (for example de: Cancel 344–424, Save 472–592).
  - Nothing overflows and no text is cut.
  - The four themes pass the tap-target, labelled-target and text-contrast guidelines.
  - N13b ("Saving…" has no name) fails 1 test; F12 (Save still enabled) fails 2.
- **The date error is read once, announced, and drawn in one shared look.** Probe in the five languages: /tmp/claude-1000/s/999080772659/scratchpad/rl-hi/datefield.txt
  - Each field reads "name, optional, form" and then the error, in one node, as a live region (LIVE).
  - The drawn error is not a node of its own.
- **Each fault named in D58 fails the tests:**

| Fault | Tests failing |
|---|---|
| X5 | 1 |
| X7 | 3 |
| X13 | 1 |
| R7 | 1 |
| R8 | 1 |
| R9 | 1 |
| N11 (adapted) | 3 |
| N12 (adapted) | 1 |
| N13 | 10 |
| N14 | 1 |

- **Faults of my own:**
  - F6 (the error read before the name): 3 tests fail.
  - F9 (the drawn label read again): 7 fail.
  - F10 (no name without `semanticsLabel`): 1 fails.
  - F13 (the form message not a live region): 2 fail.
  - F2, F3, F7, F8 and F11 fail no test: see below.
- Fault results: /tmp/claude-1000/s/999080772659/scratchpad/rl-hi/faults.out. The 24 faults are in tools/faults.py of the same folder.

**Point 7, nothing that was right moved:**
- The cell-dates probe gives the same bytes as rv-hi-domain/probe-cell-dates.txt and as m4w3-i/probe-cell-dates-final.txt (`cmp` silent).
- The typed-dates probe (20 cases) gives the same bytes as probe-typed-dates-final.txt.
- The only change to the two probes is their output path, now my scratch folder.

### Point 3: my judgement on the error read in the label
**The claim is checked, and the choice is right.** The engine sources are on this machine, under /home/arnaud/Local_Installs/flutter/engine/src/flutter/shell/platform/android/io/flutter/view/:
- AccessibilityBridge.java:1683: `if (object.hasFlag(Flag.IS_LIVE_REGION) && object.didChangeLabel())` is the only event of a live region; `didChangeLabel()` is at :2397.
- :571 sets NO_ANNOUNCE.
- `getTextFieldHint()` (:2895) joins the label, then the hint, with ", ".
- BaseRoleConfigurator.java:358 calls `setHintText(node.getTextFieldHint())`.

So a hint that changes is never announced, and TalkBack hears the same words either way.

What follows for the name:
- The name is read first in all five languages. Example in fr: "Date d'installation, facultative, AAAA-MM-JJ / Ce jour n'existe pas dans ce mois."
- The tests find the fields by key. The semantics tests were updated to `name + "\n" + error`.
- A later screen that looks for a field by its exact semantics label will not find a field that shows an error.

The shared field's API stays compatible: `semanticsLabel` is optional and `readWithField` is documented. **But a caller can get a field read with no name:**
- with `label: ''`, or with `semanticsLabel: ''`, the field reads only the error, or nothing (probe output);
- with no `semanticsLabel`, the hint "YYYY-MM-DD" is read after the error, and only while the field is focused and empty.

See Should 2.

### Point 4: one look for the field messages
- **The import direction is allowed.** lib/ui using lib/widgets is fine. The wall test treats lib/ui and lib/widgets both as screens (screens_reach_the_repositories_test.dart:93–125). Neither wave-3-for-h-and-i.md nor rules.md restricts it.
  - field_message_line.dart imports lib/ui/common/notice_box.dart. That is the same widgets→ui edge as before: date_field.dart already imported it, and cell_age_warnings.dart still does.
- **The contrast is measured on the real widgets in the four themes:**
  - screens_test.dart:282 applies 4.5:1 to every Text, including the cases "what is missing said" and the two refused-date cases;
  - cells_screen_reader_test.dart:490 applies 4.5:1 to the DateFieldMessage text.
- **The form message did not change its look:** the same padding, `bodyLarge` in `onSurface`, and a 24 dp icon (no theme sets an icon size).
- The date error grew from `bodyMedium` with an 18 dp icon. screens_test passes at 200% in the five languages.

### Point 5: the new text `levelsSaving`
It is in all five ARB files with the draft mark and no placeholder, and it is laid out as shown above.

### Must be corrected before the merge
None.

### Should be corrected, can come later
1. **Gate of M4: the reading order of two states of the age limits has no test.**
   - F2 makes the "not dated" line (cell_screen.dart:354) a non-container; F3 does the same to the "dates not read" line (:340). Each brings back Must 2 in its state: the line is read BEFORE `[HEADER] "Age limits"` (probe notdated-F2F3.txt, `#44` before `#45`).
   - No test fails. Today's code is right (notdated.txt).
   - Correction: add these two states to the order test in cells_screen_reader_test.dart.
2. **Wave 4, before a screen of M5 uses the shared date field: it can be read with no name.**
   - Correction:
     - add `assert(label.isNotEmpty)` and `assert(semanticsLabel == null || semanticsLabel!.isNotEmpty)` in CalendarDateField, and the matching asserts in ManufactureDateField;
     - say in the docs that the error is read in the field's label, as a live region.
   - F11, the manufacture field with no label and no `semanticsLabel`: its hint is read twice and no test fails. No caller uses that case today. Add a widget test.
3. **Gate of M4: the shared look itself is not held by any test.**
   - F7 (`bodySmall`) and F8 (a 12 dp icon) pass every test, because the tests compare the date message with the form message, which change together.
   - Correction: assert the style (`bodyLarge`, `onSurface`) and the icon size (24) of `FieldMessageLine` once.

### Remarks
- Each radio of the settings has a labelled node with a second, unlabelled radio node under it (`#41 [radio,checked]`, no label). This predates the round: 112 such nodes are in the f92c035 dump. For the device pass: does TalkBack stop twice on each choice?
- During a held write the bar's back arrow is drawn enabled and does nothing (D56 (e)). A write still has no time limit; that is S2 of the earlier review, already in wave 4.
- `FieldMessageLine` serves the forms but lives in lib/widgets/date_field/. A folder of its own would read better.

### Not reviewed
- Anything on a device. For the device-tester: TalkBack announcing the date error when the diver leaves the field, the nested radio nodes, and "Saving…" in the dialog.
- The code of H and I outside the round's diff.
- The implementers' fault scripts (95 + 110 faults), not rerun.
- The gaps of section 4 of the requirements trace: this round changed no requirement, test name or domain value.

### Questions for Arnaud
None.

**Verdict: merge**
