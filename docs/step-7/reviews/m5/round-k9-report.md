## Round K9: the implementer's report

**Seams: none changed.** No file under lib/data, run_row_parts.dart, timer_alerts.dart, the route arguments, CompleteButton or RunClosingMenu was touched. The only lib file changed is `lib/ui/run/parts/worksheet_part.dart`.

### FIRST: the stated result of D83 (a) does not happen in the oxygen line. The main session must decide.

I built D83 (a) as written: the boxes come in the order the view gives them, by the order of the slots of the line and then the order within each slot. On the oxygen line, that order still draws the blue info ABOVE the red critical warnings, just as K5 and K8 did. So the picture "red box above the blue one" in oxygen, and the device-tester's photograph "the critical box above the info", cannot be made with the mechanism D83 gives.

**Proof.** A probe test in my scratch copy (`k9_probe_test.dart`) listed what the real repository puts on each slot. The state is `stoppedShort` of `real_sidewinder_reads.dart`. Here is line 3 at R42:

```
sidewinder.R42 p3 sidewinder.C1 atThisRow=false target=true [info/cellManufactureDateMissing]
sidewinder.R42 p3 sidewinder.C3 atThisRow=true  target=true [critical/valueLimit, critical/computedLimit]
```

- **Where the info goes.** The rules put the info on the first value about the cell (`_firstValueOfCell`, lib/rules/judge_run.dart around line 307). That is the reading in air, column C1, row R11.
- **Where the critical warnings go.** The linearity is attached to the input whose row comes last (`_attachment`, judge_run.dart line 851). That is the reading in oxygen, column C3.
- **The result.** C1 comes before C3, so the order of the view puts the info first. The K5 picture `docs/step-7/trip-device-run/k5-worksheet-R42-100-warnings.png`, taken before K8, shows the same: blue first, then "Below 35 mV" and "Below 75 %". So "it was the order on the screen before K8" is not true for this line.

**Where the order does change.** Only where a value warning and the info share one slot. In the air line, both sit on the C1 slot, and there the critical warning is now drawn above the info (picture below).

**The choice I did not make.** To get the red above the blue in the oxygen line too, the line would have to draw every box that is not about the cell before every box that is, across all its slots. That contradicts D83's own words, "IN THE ORDER THE VIEW GIVES THEM … nothing is moved", so I did not pick it. The two options are:
- keep the order of the view (what is committed now);
- draw the values first across the whole line.

The test that pins the order of the view across slots is `worksheet_focus_real_test.dart`, test 2. I only added a comment to it explaining why the info sits above there.

### `tools/check.sh`
- **Before any change, on 5f2d68c: exit 0.** 6531 tests (~1 skipped), plus the 10 integration tests on Linux, "All tests passed!", "PASS".
  - My first run overlapped with a second run that I started by mistake. That combined run failed in `tools/test_report.py` (JSONDecodeError) because both wrote the same report. The run alone was then clean, at exit 0.
- **On my last commit, 173aa50, with a clean tree: exit 0.** The last lines:
  ```
  04:48 +6536 ~1: All tests passed!
  …
  02:01 +10: …/integration_test/timer_background_test.dart: (tearDownAll)
  02:01 +10: All tests passed!
  PASS
  ```
  That is 6536 tests (5 new), and the integration tests ran on Linux inside the script.

### Worktree, branch, commits
- **Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_cabe54a3-224-1
- **Branch:** worktree-wf_cabe54a3-224-1. `git merge-base --is-ancestor 5f2d68c HEAD` gave "yes"; started from 5f2d68c.
- **Commits:**
  - 944f23b: letters (a) to (c)
  - 173aa50: letter (d) and the pictures
- `git status --short`: empty.

### The letters

**(a) Done as specified, but see FIRST** (commit 944f23b).
- `_judgements` now walks the slots in column order and, within a slot, the judgements in the view's order. It leaves out a judgement only when its slot's field has the focus and `aboutTheCell` is false. Nothing is sorted. The same code serves a run and a record. The doc comments were updated.
- **Tests:** `test/ui/run/parts/worksheet_judgement_order_test.dart`, new. It uses the real W1 at R11, built by `Shipped.sheetView`, with the C1 slot of cell 1 given judgements built by hand.
  - In a run and in a record: a valueLimit warning followed by the info gives the critical box first.
  - The info followed by the valueLimit warning keeps the info first.
- **Fault F1, the boxes about the cell drawn first again:** 4 tests failed. They printed "Expected: true / Actual: <false>" on `_isCritical(drawn[0])` in the run and the record tests and in test (c), and a text mismatch in the (b) test.

**(b) Done** (944f23b).
- `NotJudgedReason.cellTypeUnknown` moved to the `false` side of `_reasonIsTheCell`, with a comment that quotes `_levelChecks`.
- **Tests:**
  - the unit table (corrected line, see below);
  - a widget test: a hand-built cellTypeUnknown on the field's slot is hidden while the field has the focus and comes back when it leaves.
- **Fault F3, cellTypeUnknown counted as about the cell:** 2 tests failed.
  - The unit table: "Expected: <false> Actual: <true>".
  - The widget test: "at location [0] is 'Not judged: its cell type is not one this version of the application knows.'"

**(c) Done** (944f23b).
- **The test:** on the C1 slot of cell 1 in air, an INVENTED critical valueLimit warning, then an INVENTED cellManufactureDateMissing info. The expected texts are written out: `en.warningLine(en.warningLevelInfo, en.cellManufactureDateMissing)` and the prefix "Critical warning: ".
  - With no focus, the two boxes are drawn with the critical one first.
  - Once the field has the focus, only the info is drawn, and still only the info after "10.35" is typed.
  - When the focus leaves, the two boxes come back in the same order.
- **Fault F2, a judgement of a value shown while its field has the focus:** 4 tests failed.
  - Test (c): "at location [0] is 'Critical warning: Outside a limit of the checklist.' instead of 'Info: …'".
  - The (b) test.
  - The R3.18 test of `worksheet_focus_real_test` at 100% and 200%: "Found 3 widgets … is too many".
- **Fault F4, the info of the cell hidden while its field has the focus (the fault of K8):** 4 tests failed.
  - Test (c) and the (b) test: "[] which shorter than expected".
  - The D80 (a) test at 100% and 200%: "Found 0 widgets … but one was expected".

The faults were planted in a scratch copy by `faults.py`; the copy was restored afterwards.

**(d) Done** (173aa50). `docs/step-7/trip-device-run/k8-settings-reminders-200.png` was made again, under the same name, at 412 x 915 with a bar of 48, at 200%, in Roboto.
- The status starts as not permitted with 2 waiting; a touch on "Allow notifications" asks and changes nothing.
- The picture shows, from the top: the end of the paragraph, "Notifications are not allowed.", the button, "Notifications are still not allowed; they are turned on in the notification settings of Android.", and the row "Notification settings of Android". Nothing is cut.

### The pictures, and what I saw
They were made by `k9_pictures_test.dart` in my scratch folder, with `--update-goldens`, on the real shipped list at 412 x 915 with a bar of 48, at 100%, in the Roboto and Material Icons of the SDK.

All readings are INVENTED and come from `real_sidewinder_reads.dart`, state stoppedShort:
- in air: 10.5 mV for each cell;
- in oxygen: 47.2, 47.2 and 21.3 mV.

For cell 3 the application shows "%: 42.60" (21.3 / (10.5 / .21) = 0.426).

- **`k9-worksheet-oxygen-info-above-critical.png`** (the focus elsewhere): R42, cell 3. Under "Actual 21.3 mV", the lines "MV: 10.5 mV", "/ .21: —" and "%: 42.60", then in this order:
  1. the blue "Info: Its manufacture date is missing…";
  2. red "Critical warning: Below 35 mV.";
  3. red "Critical warning: Below 75 %.".

  This is the picture the brief named `k9-worksheet-critical-above-info.png`. I did not commit it under that name because it shows the opposite (see FIRST).
- **`k9-worksheet-typing.png`:** the same line with the focus in the field and "20.4" typed. The field border is dark. The blue info stays at the same place. Both red boxes are gone, and the line of the column "/ .21" and the texts of the worksheet move up under the info.
- **`k9-worksheet-air-critical-above-info.png`** (extra): R11, cell 3, read 14 mV in air (INVENTED). The view gives "Critical warning: Above 13 mV." (the shipped C1 limit, `docs/step-7/views/sidewinder.view.md` line 44: "critical when above 13 mV"). It is drawn ABOVE the blue info, both on the C1 slot. This is the case where D83 (a) changes the screen.

### Existing tests I corrected
In `test/ui/run/worksheet_focus_real_test.dart`:
- **The unit table of `aboutTheCell`:** `NotJudgedReason.cellTypeUnknown` was removed from `cellReasons`, because D83 (b) makes it wait like a value. The description gained "and D83 (b) … a cell type unknown waits like a value". No other assertion changed.
- **The R3.18 test at R42:** only a comment was added, saying why the info sits above the oxygen warnings (it is on the C1 slot). No assertion changed.

### FOR THE DEVICE TESTER
1. **Oxygen line (what D83 expected).** Type a low reading in oxygen at R42, for example cell 3 read 10.5 in air and 21.3 in oxygen, which gives 42.60 %. Leave the field. On this build the blue info stays ABOVE the two red boxes, as in K8, because they sit on different slots. Photograph it for the main session.
2. **Air line (where the order changed).** At R11, type a reading above 13 mV in air for a cell with no manufacture date. Leave the field. "Critical warning: Above 13 mV." appears above the blue info, and the info moves down. Touch the field again: the red box goes, and the info stays where it was.
3. **A record of that run:** the same order as in point 2.
4. **The settings at 200%:** touch "Allow notifications" and refuse. The line of D81 shows under the button.

### Decisions taken
- **The pictures got honest names.** The oxygen picture is named `k9-worksheet-oxygen-info-above-critical.png`, not `k9-worksheet-critical-above-info.png`, because it shows the info above the critical boxes. I added `k9-worksheet-air-critical-above-info.png` to show the case where (a) does put the red first.
- **Test (c) is on the worksheet part.** It is not on the whole run screen. It uses the real W1 of the shipped list, through `Shipped.sheetView`, with the run screen's own `RunNumberField`. The brief allows "the smallest view that draws the worksheet part". This way the slot can be given hand-built judgements without rebuilding a whole `RunView`.

### What I did not do
- I did not order the boxes "values first across the line", which is what would put the red above the blue in the oxygen line. That needs a decision; see FIRST.
- Nothing about the floating line or the info that appears only with a cell's first reading. No rule, content sheet, text or seam changed.
- No device and no Android build.
- **Scratch folder** (/tmp/claude-1000/s/999080772659/scratchpad/trip-k9): the copy of the project, with its build and .dart_tool, is deleted; the folder is now 476K. What is kept: `faults.py`, `faults.log`, `k9_pictures_test.dart`, `k9_probe_test.dart`, the pictures, and the tails of the check logs.
- No shared files needed changing.

### Questions for Arnaud
None about diving. The point under FIRST is for the main session: in the oxygen line, should the warnings of the values come before the info of the cell across the whole line, or is the order of the view kept, which still shows the info first there?
