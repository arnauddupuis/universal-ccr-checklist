## Round K9, continued: decision D84 (the most serious box first)

Decision D84 is built. In a line of the worksheet, the critical warnings in oxygen are now drawn above the blue info of the cell. `tools/check.sh` exits 0 on my last commit, 23bffec, with a clean tree. Only one picture changed. No seam changed.

### Checks before any change
- `git rev-parse --show-toplevel` gave the worktree path. The branch was `worktree-wf_cabe54a3-224-1`, HEAD was 173aa50, and `git status --short` was empty.
- `git merge-base --is-ancestor main HEAD` gave 1. This is expected: the D84 commits are on main, and the round was cut at 5f2d68c. `git merge-base --is-ancestor 5f2d68c HEAD` gave 0.

### `tools/check.sh` on 23bffec: exit 0
It ran once, alone, and ran the integration tests on Linux itself. Its last lines:
```
04:44 +6541 ~1: All tests passed!
...
01:58 +10: All tests passed!
PASS
```
That is 6541 tests (5 more than at 173aa50) plus the 10 integration tests.

### Commits and tree
- **d6c1035:** letter (a) of D84, its tests, and the corrected tests.
- **23bffec:** `k9-worksheet-oxygen-info-above-critical.png` removed and `k9-worksheet-critical-above-info.png` added.
- `git status --short` is empty.

### Which end of WarningLevel is the most serious
It is the last value. In `lib/data/format/format_model.dart` lines 296–304, `enum WarningLevel` is `info('info')`, `warning('warning')`, `critical('critical')`, in that order. This is the type of `JudgedWarning.level` (lib/rules/judgement.dart line 194).

docs/step-7/rules.md says the same:
- line 332: "the order of the levels is the order of `WarningLevel` (`index`), never a number";
- line 644: "The lowest is the first in the order of the levels".

### What I changed in `lib/ui/run/parts/worksheet_part.dart`
- **What waits while a field has the focus:** unchanged (D80 (a), D83 (b)). The boxes are first collected in the order of the view.
- **The order:** then they are drawn one level at a time, from `WarningLevel.values.reversed` (critical, then warning, then info), and the neutral boxes last. Each level is one pass over the order of the view, so the order within a level stays the view's.
- **"At least":** a new helper, `_levelOf`, gives `RunWarningAt` and `RunWarningAtLeast` their `warning.level`, and null for `RunNotJudged`.
- **Comments:** they now say what is true and cite D84, rules.md and REQUIREMENTS.md line 124.
- **Import:** `format_model.dart show WarningLevel`, as other UI files already do.

### Tests (all pass inside `tools/check.sh`)
New file `test/ui/run/worksheet_most_serious_real_test.dart`, on the real shipped list at 412 x 915 with a bar of 48:
1. **In a run, focus elsewhere, R42 line 3.** The test first checks what the view gives: the info on the C1 slot, two critical warnings on the C3 slot, and C1 before C3. The screen draws critical, critical, then the info.
2. **Focus in the field of cell 3 in oxygen.** Only the info is drawn, also after "20.4" is typed. When the focus leaves, the screen draws critical, critical, info.
3. **In a real record.** A run with the same INVENTED readings is aborted and read back with `runs.record`, then opened on the record screen. The same check on the view, then critical, critical, info.
4. **Air line, R11 cell 3, INVENTED reading of 14 mV.** The test checks that the view judges it critical, then the screen draws the critical box above the info.

Added to `test/ui/run/parts/worksheet_judgement_order_test.dart`:
- **A line built by hand** (INVENTED judgements, named so).
  - C1 slot: a warning (answersRule), the info, a critical (failedStep).
  - C3 slot: an "at least" warning (timedTestStopped), a box not judged (noCell), a critical (solidStateReadsZero).
  - In a run and in a record, the exact texts are, in order: critical failedStep, critical solidStateZero, warning answersRule, the "at least" warning, the info, then "Not judged: no cell…".

The tests name LIN-10 (L124), CELL-25 (L135) and FIELD-05 (L89), each with the sentence it quotes.

### Faults, planted one at a time in a copy (`faults2.py`, log in `faults2.log` in the scratch folder)
On the clean copy, the three test files passed (+15). Each fault made them fail:

| Fault | Failures | What it printed |
|---|---|---|
| F1, the order of the view again | 8 | "Which: at location [0] is 'Warning: Does not agree with another answer…'"; "Expected: a value less than or equal to <288.0> Actual: <544.0>" |
| F2, the least serious first | 11 | "at location [0] is 'Info: Its manufacture date is missing…'" |
| F3, a sort that is not stable (each level in reverse) | 1, the hand-built test | "at location [0] is 'Critical warning: The solid state sensor reads 0 mV in air.'" |
| F4, a neutral box before an info | 2 | "at location [4] is 'Not judged: no cell is known for this value.' instead of 'Info: …'" |
| F5, a judgement of a value shown while its field has the focus | 5 | "at location [0] is 'Critical warning: Below 35 mV.' instead of 'Info…'"; "Found 3 widgets … is too many" |

### Existing tests I corrected (wrong lines only)
In `worksheet_judgement_order_test.dart`:
- **The header:** it described the order of the view. It now describes D84.
- **The test "D83 (a): an info that the view puts first stays first":** the title and the two expectations are reversed. The critical warning is now first and the info second, which is the rule D84 replaced.
- **The run/record loop:** "D83 (a)" became "D84" in its title.
- **The D83 (b) test:** `before[1] == info` became `before[0] == info`. Under D84 the info comes before the neutral box.

In `worksheet_focus_real_test.dart`, the R3.18 test at R42:
- **Its title:** it said "under the info of the cell, which never moves". It now says the warnings show above the info, which comes back to its place.
- **The comment and the loop:** each box that is not the info must now end above the top of the info. Before, it had to start below the info.
- **While the focus is in the field:** `getRect(info) == infoBefore` became "the top of the info is the top of the first box". With the warnings waiting, the info moves up; D84 says this is wanted.

### Pictures (412 x 915, bar 48, Roboto, real list, INVENTED readings), each looked at with Read
- **`k9-worksheet-critical-above-info.png` (new).** Cell 3 at R42: "Actual 21.3 mV", "MV: 10.5 mV", "/ .21: —", "%: 42.60". Then, in order:
  1. red "Critical warning: Below 35 mV.";
  2. red "Critical warning: Below 75 %.";
  3. the blue "Info: Its manufacture date is missing…".

  Under them, the neutral box and the two blue texts of the worksheet.
- **`k9-worksheet-oxygen-info-above-critical.png`:** removed.
- **`k9-worksheet-typing.png` and `k9-worksheet-air-critical-above-info.png`:** made again and byte-identical (`cmp`), so not changed. Looked at:
  - typing: "20.4", the blue info alone at the top of the boxes;
  - air: red "Critical warning: Above 13 mV." above the blue info.
- **`k8-settings-reminders-200.png`:** made again and byte-identical. It was not touched.

### FOR THE DEVICE TESTER
1. **Oxygen line.** At R42, type for cell 3 a reading of 10.5 in air and 21.3 in oxygen (42.60 %), then leave the field. The two red boxes should be ABOVE the blue info of the missing manufacture date.
2. **Back in that field.** Touch the field again: the red boxes go and the info moves up to the top. Leave it: the red boxes come back on top and the info moves down. D84 says this movement is wanted.
3. **Air line.** At R11, type a reading above 13 mV and leave the field: the red box is above the info.
4. **A record of that run:** the same order as in point 1.

### Not done
- Nothing about the floating line, or about the info that appears only with a cell's first reading.
- No rule, content sheet, text or seam was changed.
- No device and no Android build.
- No shared file needed changing.
- **Scratch folder:** the copy was deleted, with its build and .dart_tool. The full check log was cut to `check2.tail.txt`. The folder is now 852K.

### Questions for Arnaud
None.
