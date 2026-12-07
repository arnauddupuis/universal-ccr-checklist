## Review of the correction round of task I (D56), merged commit f92c035

**What I reviewed.** Commit f92c0351b3f52e9f5b7f7972989f5816e79f1a40 (H at 060508b and I at 0048374, merged), in the checkout /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-hic-i. I checked `rev-parse --show-toplevel` and `HEAD` before starting. My lens is `git diff 04a2462 0048374` on lib/ui/units, lib/ui/cells, lib/widgets, lib/navigation, lib/l10n and test. I did not call the advisor. The scratch folder is /tmp/claude-1000/s/999080772659/scratchpad/rc-i. The copy's build and .dart_tool folders are deleted; the probes are in `probes/` and the logs in `out/`.

### tools/check.sh (the first run on H and I together)
- **Run 1: exit 0.**
  - Ends `00:49 +4: All tests passed! / PASS`.
  - Unit and widget tests: `03:32 +3985 ~1: All tests passed!`.
  - Coverage: `11980 of 12258 lines = 97.73%`.
  - The content-sheet step passed: there was no stale reading copy, so I ran no second run.
- **`git status --short`:** empty before the run and empty after it (also at the end of the review).
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 2 not proven`. The two are PLAT-30 and PLAT-31, which are decided at the gate (D44 (ae)).
- **What the merge did:**
  - Every file of task I in f92c035 is byte-identical to 0048374 (`git diff --stat 0048374 f92c035` lists only H's files and additions to the five .arb files).
  - No .arb file has a key written twice.
  - The shared lists of test/navigation and screens_test only gain H's lines.
- **Not run:** anything that needs a device.

### The corrections, one by one
Corrections 1, 2, 5 and the look of 3 are the accessibility reviewer's; I did not read them.

**3, which part of a manufacture date is wrong: closed.**
- My own table of 39 typed texts went through the form on a real database with the shipped files (probe `probes/zz_probe_typed_mine_test.dart`). I ran it on this commit and on the screens of 04a2462 swapped into the copy (`out/typed-mine-old.txt`, `out/typed-mine-new.txt`).
- **No text changes between accepted and refused.** Both runs store or refuse exactly the same texts.
- The only changes are 13 messages, the ones D56 (c) asks for. Each was "Write the date as YYYY-MM or YYYY-MM-DD." before:
  - month: 2026-13, 2026-00, 2026-00-10, 2025-13-45;
  - day: 2026-02-29, 2024-02-30, 1900-02-29, 2026-04-31, 2026-05-00, 2026-05-32, and 2026-02-29 with an installation on 2026-03-01;
  - year: 0000-05, 0000-05-10.
- Unchanged:
  - the form message for 2026-02-, 2026-1, 2026-01-1, 20260101 and 2026--01;
  - "after today" for 2026-12-08, 2026-12-31, 2027-01 and 9999-12;
  - "after the installation date" for 2026-09-15 / 2026-09-14 and 2026-10 / 2026-09-30.
- **Stored as typed, and counted from the day expected:**
  - 2026-02 and 2026-12 count from the 28;
  - 2024-02-29, 2000-02-29 and 2026-12-07 (today) are stored as typed;
  - 2026-09 with an installation on 2026-09-01 is accepted and counts from 2026-09-28.
- The parts are a message only: `_whyNot` (manufacture_date_field.dart:157) runs only after `ManufactureDate.tryParse` has refused the text, so acceptance cannot change.
- My faults R3 (month and day swapped), R4 (the month form never read), R5 (no message) and R6 (the year said as the month) fail 2, 2, 11 and 1 tests. D3d fails 2.

**4, a save that runs: closed for every form, with two findings below (S1, S2).**
- Probe `probes/zz_held_probe_test.dart`: a real database seeded from the shipped files, with the real UnitsRepository wrapped so that each write waits on a completer and may fail. Log: `out/held2.log`, `out/held3.log`.
- **One write, never two,** after two touches, the done key and back twice, on every form:
  - create and correct a unit;
  - a new cell;
  - change, remove and correct the removal date;
  - archive and bring back;
  - put back and delete a cell, after their confirmations.
- While a write runs, the button says "Saving…" or "Deleting…", back neither leaves nor asks, and no question is shown.
- **A unit cannot be created twice.** I touched "Create the unit" at every frame after the held write was let go, through the replacement by the unit screen: 1 write, units 1 → 2.
- **A write that fails while held, with back pressed during the hold:** the form stays and says "The change could not be saved." under its button; nothing is written. This held for a unit and for a cell.
- The question "is a failure said after the diver left the form by back during the save" does not arise: back is blocked on every form.
- Faults: D4a–D4h fail 6/10/6/2/2/1/2/1 tests; my R10 to R13 fail 6/2/1/1.

**6, one text with its placeholders: closed** for task I's files.
- My script finds the same placeholders in all five languages for all 306 keys.
- No join or `+` of two translated texts remains in lib/ui/units, lib/ui/cells or the two date fields.
- The removal screen shows the draft notice (fault D6c fails 1); D6a and D6b fail 1 each.
- See R1 and S3 for what remains.

**7, the missing tests: closed.**
- O14 fails 1, M8 fails 1, W7 fails 1 and W17 fails 2. D7a to D7d fail 2, 2, 1 and 1.
- **CELL-23** quotes REQUIREMENTS.md line 135 word for word: "When the date has no day, the limit counts from the 28 of that month."
  - It checks `from == 2025-06-28` for a month alone, and that the screen shows the same days as for a cell made on the 28.
  - Every expected day is read from the repository; none is typed in the test.
  - The repository gives the days through `ageLimitDates`.
- The solid-state test (with and without a manufacture date) is named "present behaviour, not decided (Q2, Q4)".
- On the real database, each refusal shows its sentence, and the unit row (archived or not, number of cells) is checked after.

**8, nothing right moved: closed.**
- The domain probe of the cell dates gives output identical to rv-hi-domain/probe-cell-dates.txt (`cmp` silent).
- The typed-dates probe (20 cases) matches the table of the cells review line for line, except the four changes of D56 (c) for 2026-13, 2026-00, 2025-02-29 and 2026-04-31.
- **The change to the probe, and whether the screen is at fault:**
  - The implementers' rebuilt probe without its `_run` helper ("as is", plain `tester.runAsync` reads) hangs at case 9, at the read that follows the save.
  - It hangs at the same step with the screens of 04a2462 swapped in (`out/typed-asis-old.log`).
  - Case 9 (`2026-00`) is a refused text: it starts no write.
  - So the hang comes from the harness (a read in `runAsync` without pumps), not from correction 4.
  - The running indicator is a static `Icon(Icons.hourglass_top)`, so a pump and settle cannot hang on it.
  - Every save ended in all runs.
- **Faults of the first reviews, again on this commit:**
  - cells: 23 of 24 fail a test. M10 still passes, because the real date is the fixture day.
  - units: 39 of 40 fail a test. W19 still passes; it is equivalent.

### Must be corrected before the merge
None.

### Should be corrected, can come later (wave 4)
- **S1. A deletion that ends pops the wrong screen.**
  - Where: unit_screen.dart:263 and cell_screen.dart:304, `navigator.pop()`.
  - While a delete runs, "Correct the unit" on the unit screen stays enabled, and so do "Correct the cell", "Change the cell" and "Remove the cell" on the cell screen.
  - Probe P4: delete held, then "Correct the unit" opens the edit form. When the delete ends, the pop closes the edit form, and the unit screen stays with "This unit no longer exists." Any input typed in that form is dropped without the question.
  - Probe P7: the same on the cell screen with "Change the cell" (ChangeCellScreen popped; "This cell no longer exists.").
  - This contradicts the code's own comment: "a deletion that ends leaves this screen, never the one under it".
  - No wrong data is written.
  - Correction: disable the buttons that open another screen while `running != null`, or remove the screen's own route. Add a test with a held delete followed by that touch.
- **S2. A save that never ends locks the form.**
  - Probe P3: after 5 minutes and back, the form still says "Saving…" and back does nothing. Only killing the app gets out.
  - D56 (e), "the way back waits", has no limit here. Writes have no time limit, unlike the reads of the settings.
  - Correction: after a time limit, say that the save is still running or has an unknown outcome, and let the way back work.
- **S3. Test gaps found by my faults.**
  - R8, an edited manufacture limit drawn without "(limit edited by you)" (cell_screen.dart:366): no test fails. Only the installation case is tested.
  - R9, a month alone drawn with `cellMadeOnDay` (units_parts.dart:71): no test fails. "Made {date}" is the same English text for both keys, and the only French test is of a day (cells_screen_reader_test.dart:425).
  - Correction: a test of the edited manufacture heading, and a test of a month alone in French ("Fabriquée en 2026-08").

### Remarks
- **R1.** Two texts are still joined in code outside task I's files: lib/widgets/cell_age/cell_age_warnings.dart:151 and :155 put `cellEditedLevel` beside a number or sentence. This is the design of D51 (i), and D56 (h) says "never two texts joined". The main session decides; it is not task I's file.
- **R2.** unit_screen.dart:156 joins option names with `', '`. This was there before the round. It is a list separator, the same in every language.
- **R3.** R7, the archive button enabled while a delete runs, makes no test fail. The view model writes nothing more, so the effect is only the look.
- **R4.** The changes to the shared date field for the screens of later milestones:
  - its API stays compatible (`semanticsLabel` is optional);
  - its label and hint are drawn as widgets and wrap;
  - its error is drawn by `DateFieldMessage`, neutral and with an icon;
  - inside the field, `colorScheme.error` becomes `onSurface`, so no later form can show a red date error;
  - today only lib/ui/cells uses the field.
  - Faults R1 (label dropped) and R2 (hint dropped) fail 6 and 1 tests.
- **R5.** Row CELL-23 of requirements-coverage.md says "When the manufacture date has no day". REQUIREMENTS.md line 135 says "When the date has no day". The test quotes REQUIREMENTS.md, and CELL-23 is not in M4's list of gate.py.

### What I did not review
- The accessibility of both tasks, including how the forms look while a save runs.
- Task H.
- The device pass.
- The implementer's a11y faults (i_faults.json) and the 16 implementer faults outside groups D3d, D4, D6 and D7: not run again.

### Questions for Arnaud
None.

**Verdict: merge.**
