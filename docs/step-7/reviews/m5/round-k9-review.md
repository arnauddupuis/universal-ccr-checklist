## Review of round K9 (decisions D83 (b) to (d), with D84 in place of D83 (a))

**Verdict: merge.** I found nothing that would make a diver see or record something wrong, lose what he typed, or be unable to use a screen. Two tests are missing; they are under "Should be corrected".

### 1. What I reviewed
- **Commit:** 23bffec (branch worktree-wf_cabe54a3-224-1, cut from main at 5f2d68c). The round is `git diff 5f2d68c 23bffec`, four commits: 944f23b, 173aa50, d6c1035, 23bffec.
- **Checkout:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_c026d1a9-2d1-2, detached. `git rev-parse --show-toplevel` gives that path. `git rev-parse HEAD` gives 23bffeca991a3b4eaba659480c4ebc90e494980a.
- **Files changed (8):**
  - lib/ui/run/parts/worksheet_part.dart
  - test/ui/run/parts/worksheet_judgement_order_test.dart (new)
  - test/ui/run/worksheet_most_serious_real_test.dart (new)
  - test/ui/run/worksheet_focus_real_test.dart
  - four PNG files under docs/step-7/trip-device-run/
- **Also read:**
  - D80, D81, D82, D83 and D84 in docs/step-7/decisions.md of main.
  - Both reports: /home/arnaud/Code/universal-ccr-checklist/docs/step-7/reviews/m5/round-k9-report.md and the second implementer's report in the brief.
  - round-k8-review.md, "Should be corrected".

### 2. Checks
- **`tools/check.sh`**, run once in my checkout: **exit 0**. It printed `04:57 +6541 ~1: All tests passed!`, then the 10 integration tests on Linux, `02:47 +10: All tests passed!`, then `PASS`. Its tail is in /tmp/claude-1000/s/999080772659/scratchpad/rv-trip-k9/check.tail.txt.
- **`git status --short`:** empty before the check and empty after it.
- **`python3 -I tools/gate.py M5`:** "27 requirements, 3 not proven". The three are FIELD-16, CELL-05c and CHK-32, the same three the K8 review listed. This round removes no proof.
- **Device:** not run. See "For the device tester".

### 3. My lens, point by point

**(1) Each letter**
- **(a), D84:** done. `_judgements` (worksheet_part.dart lines 741–766):
  - It first collects the boxes in the order of the view: for each drawn slot, in column order, its judgements, leaving out those that are not about the cell when that slot's field has the focus.
  - It then draws them one level at a time over that same list, using `WarningLevel.values.reversed`, then the neutral boxes.
  - `_levelOf` gives `RunWarningAt` and `RunWarningAtLeast` their `warning.level`, and null for `RunNotJudged`. That switch is complete: the class `RunJudgementView` (run_view.dart:953) has exactly these three subclasses.
  - The same code draws a run and a record: `_judgements` is called at lines 433 (the table) and 611 (the cell-by-cell form).
- **Which end of WarningLevel is the most serious:**
  - format_model.dart:296–304 declares `info('info')`, `warning('warning')`, `critical('critical')`, in that order.
  - docs/step-7/rules.md:331 says "the order of the levels is the order of `WarningLevel` (`index`), never a number", and rules.md:644 says "The lowest is the first in the order of the levels (`WarningLevel`)".
  - REQUIREMENTS.md:89 says "there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)".
  - So the last value, `critical`, is the most serious, and `.reversed` starts with it. This is correct.
- **(b):** done. `NotJudgedReason.cellTypeUnknown` has moved to the side that waits (lines 296–300), and the comment cites `_levelChecks`. The unit table drops it from `cellReasons`, and a widget test was added.
- **(c):** done. The test is in worksheet_judgement_order_test.dart: an INVENTED critical `valueLimit` warning on the C1 slot of cell 1 in air, on the shipped W1.
  - It is hidden while the field has the focus, and still hidden after "10.35" is typed.
  - It is shown again when the focus leaves, above the info.
  - The expectations are written out (`en.warningLine(...)` and the prefix "Critical warning: "); none is taken from `aboutTheCell`.
- **(d):** done. See the picture below.

**(2) The order, from my own probe on the real list**

I added a `debugPrint` to `_judgements` in a copy and ran the real-list tests on 412 x 915 with a bar of 48. Log: probe1.log.

| Line | What the view gives (slot, level, cause) | What the screen draws, top to bottom |
|---|---|---|
| Oxygen line, R42 cell 3, run, no focus | C1 info cellManufactureDateMissing; C3 critical valueLimit; C3 critical computedLimit | critical valueLimit, critical computedLimit, info |
| Same line, focus in the C3 field | the two C3 criticals wait | the info alone |
| Same line, after the focus leaves | as without focus | the three again, criticals first |
| Same line in a record (aborted run, read back by `runs.record`) | as in the run | criticals first, then the info |
| Air line, R11 cell 3, INVENTED 14 mV | C1 critical valueLimit (high 13); C1 info | critical, then info |

- Lines 1 and 2 show only their info.
- In each case nothing is missing and nothing is drawn twice.
- No neutral judgement occurs on the real list. The hand-built test covers one: it is drawn last, after the info.

**(3) Nothing judged earlier; what K8 gained is kept**
- The filter `!waits || aboutTheCell(j)` is the K8 filter, with `cellTypeUnknown` moved to the side that waits. So nothing that judges a typed value is drawn earlier than before.
- The D80 (a) test is unchanged and passes at 100% and 200%. It checks that the info stays at the same place and that the bounds of the rows are the same before, during and after the focus, in air.
- In the oxygen line the info now moves up when the field takes the focus, because the red boxes above it wait. D84 says this is wanted.

**(4) Every hunk belongs to a letter**
- **lib:** one file. The other changes are the import of `WarningLevel` and the comments of (a) and (b). No seam, no text and no rule changed. Nothing under `input_data/`, `assets/`, `docs/content/` or `lib/rules/` changed.
- **Changed lines of existing tests:**
  - **worksheet_focus_real_test.dart, R3.18 test at R42:** the old check was "each box other than the info starts below the info's bottom". It is now "ends above the info's top", which is the reverse order that D84 asks for.
  - **The same test, while the focus is in the field:** `getRect(info) == infoBefore` became "the info's top is the first box's top". The info does move under D84. The check after the focus leaves, `getRect(info) == infoBefore`, is kept.
  - **The unit table:** `cellTypeUnknown` was removed from `cellReasons`, for D83 (b).
  - **The new order test:** its expectations changed between 944f23b and d6c1035 because D84 replaced D83 (a). All of this is in a file that is new to the round.
  - None of these weakens a check beyond what D84 changed.

**(5) My own faults, planted one at a time in a copy (logs g1–g7.log)**

| Fault | What I changed | Result |
|---|---|---|
| G1 | the least serious level first (`WarningLevel.values` instead of `.reversed`) | 11 tests failed |
| G2 | neutral boxes not drawn | 2 failed (the mixed line, and the (b) test) |
| G3 | an "at least" warning counted as neutral | 1 failed (the mixed line) |
| G4 | a focus in any field hides the value judgements of every slot (`_focused.isNotEmpty` instead of `_focused.contains(place)`) | **none failed** (test/ui/run and test/history, 437 tests) |
| G5 | `cellTypeUnknown` about the cell again | 2 failed (the (b) widget test and the unit table) |
| G6 | slots walked in reverse column order | 1 failed (the mixed line) |
| G7 | the judgements within one slot reversed | **none failed** (test/ui/run and test/history, 437 tests) |

### Pictures, looked at with Read
- **k9-worksheet-critical-above-info.png:** Cell 3, "Actual 21.3 mV", then "MV: 10.5 mV", "/ .21: —", "%: 42.60". Then, in order, red "Critical warning: Below 35 mV.", red "Critical warning: Below 75 %.", and the blue "Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.". Under them: a grey neutral "This version of the application does not show the values of column / .21 yet." and two blue texts of the worksheet. This matches D84.
- **k9-worksheet-typing.png:** the field has a dark border and shows "20.4". The blue info is the first box and there is no red box. "%: 42.60" still shows the stored reading, which is earlier behaviour and out of scope.
- **k9-worksheet-air-critical-above-info.png:** Cell 3, "MV 14 mV", red "Critical warning: Above 13 mV." above the blue info. At the bottom: "Range of the KISS manual in air: 9 to 13 mV".
- **k8-settings-reminders-200.png:** at 200%:
  - the end of the paragraph;
  - "Notifications are not allowed.";
  - the outlined button "Allow notifications";
  - "Notifications are still not allowed; they are turned on in the notification settings of Android.";
  - the row "Notification settings of Android" with its icon.
  Nothing is cut off. The line is the one of D81, so (d) is done.

### Must be corrected before the merge
Nothing.

### Should be corrected (later)
1. **No test fixes the order within one slot (fault G7).** On the real oxygen line, "Below 35 mV" and "Below 75 %" could swap without any test failing. Both are critical, so the most serious still comes first. Recommendation: in worksheet_most_serious_real_test.dart, check the exact texts of the two critical boxes in their order, and add two judgements of the same level on one slot to the hand-built mixed line.
2. **No test covers the focus in one field leaving the value warnings of other cells drawn (fault G4).** For example, at R11, with a critical warning on cell 1 and the focus in the field of cell 3, the warning of cell 1 must stay. This gap is older than this round. Recommendation: a test on the real list with value warnings on two cells, the focus in one of them.
3. **(c) checks the critical box only by its prefix "Critical warning: ".** Write out the whole text.
4. **The mixed line has only an "at least" at the warning level.** Add an "at least" info, placed after a plain info in the order of the view.
5. **Comment:** the doc of `RunJudgements` (lib/ui/run/run_fields.dart:32) still says "in the order of the view". That remains true of the widget itself, but a note that the lines of the worksheet sort the boxes before they reach it (D84) would avoid a wrong reading.

### For the device tester
1. **Oxygen line at R42:** for cell 3, type 10.5 in air and 21.3 in oxygen (INVENTED), then leave the field. Expect red "Below 35 mV", red "Below 75 %", then the blue info, in that order.
2. **Back in that field:** touch it again. The red boxes go and the info moves up to the top. Type something: still no red box. Leave the field: the red boxes come back above the info.
3. **Air line at R11:** type 14 in air (INVENTED) for a cell with no manufacture date and leave the field. Expect red "Above 13 mV." above the blue info. Then type in another cell's field at R11: the red box of the first cell must stay (this is fault G4, which no test covers).
4. **A record of that run:** the same order as in points 1 and 3.
5. **D80 (a):** at 100% and 200%, touch and leave the field of cell 1 in air, with no reading judged. Nothing moves.
6. **Settings at 200%:** refuse the notifications. The line of D81 shows under the button.

### Requirements without a test, and gaps of the trace
- The new tests quote LIN-10 (REQUIREMENTS.md:124: "I wouldn't dive with a number below 75%: it is a critical warning."), CELL-25 (line 135) and FIELD-05 (line 89).
- The M5 gate still lists FIELD-16, CELL-05c and CHK-32 as not proven. This round did not cause it.
- I did not re-read section 4 of the requirements trace for this round.

### What I did not review
- Any device or Android build.
- The scratch scripts of the implementers (`faults.py`, `faults2.py`); I planted my own faults instead.
- Translations: no text changed.

### Questions for Arnaud
None.

My scratch folder is /tmp/claude-1000/s/999080772659/scratchpad/rv-trip-k9 (708K: the logs and the tail of the check). The copy of the project, with its build and .dart_tool, is deleted.
