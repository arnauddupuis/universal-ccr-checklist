## Review of task I, second round (the screens of the cells), M4 wave 3

### 1. What I reviewed
- Commit 47e4ac9005c28c55d48379ef4d3d5294ec3acad6 (branch worktree-wf_783ee934-979-2), in the detached checkout /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-i-cells. `git rev-parse --show-toplevel` and `git rev-parse HEAD` both match.
- The cells part is `git diff f1a601a 47e4ac9`: lib/ui/cells/**, lib/widgets/manufacture_date_field/**, units_routes.dart and their tests.
- I read REQUIREMENTS.md lines 30-39 and 118-185, D40, D41, D43, D44 (u)-(ae), D45, D48, D53 and D55, sections 2 and 6.5 of map I, and the report wave-3-report-i2.md.
- All probes and faults ran in one copy at /tmp/claude-1000/s/825097398976/scratchpad/rv-i-cells/copy, now deleted. The fault log is /tmp/claude-1000/s/825097398976/scratchpad/rv-i-cells/faults.log.

### 2. Checks
- **`tools/check.sh` in the checkout:** exit 0. Last lines: `00:52 +4: All tests passed!` / `PASS`. Coverage: `11034 of 11300 lines = 97.65%`. Log: /tmp/claude-1000/s/825097398976/scratchpad/rv-i-cells/check.log.
- **`git status --short`:** empty before the check and empty after it (also at the end of the review).
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 6 not proven`. The six are PLAT-30, PLAT-31, CELL-07b, CELL-11c, CHK-01d and CHK-01f. None belongs to this round: CELL-07b and CELL-11c come with branch H, and PLAT-30 and PLAT-31 are decided at the gate (D44 (ae)).
- **Device:** none started. The 200% check with the real font is "not run": it goes to the device-tester.

### 3. My lens, point by point

**1. The dates, on a real database, through the form.**
- Setup: the shipped files, the clock on 2026-12-07, phone languages en_US, fr_FR, es_MX, de_DE, pl_PL and ja_JP (which falls back to English).
- What was saved is what was typed: `2026-08` → month 2026-08 with day null; `2026-08-28`; `2024-02-29`. The cell screen shows each date as typed, in every language.
- The age limit from manufacture counts from 2026-08-28 for `2026-08` (REQUIREMENTS line 135, "the limit counts from the 28 of that month"). A cell with the day 2026-08-28 gets exactly the same dates.
- The same holds under TZ=Pacific/Kiritimati and TZ=Pacific/Pago_Pago, with the clock at 00:30 local. No time zone or locale changes any date.
- Typed values (`refused` = the form stays open and nothing is written):

| Typed | Result | Message |
|---|---|---|
| `08/2026` | the field keeps only digits and hyphens, `082026`: refused | shape |
| `2026-8`, `26-08`, `2026-08-` | refused | shape |
| `2026-13`, `2026-00`, `2025-02-29`, `2026-04-31` | refused | shape (see S2) |
| `2024-02-29` | stored | – |
| `2027-01` (a month after this one), `2026-12-08` (a day after today) | refused | "This date is after today." |
| installation `2026-12-08` | refused | "This date is after today." |
| installation `2026-9-1`, `01/09/2026` | refused | shape |
| manufacture `2026-10` with installation `2026-09-30` | refused (D44 (aa)) | – |
| manufacture `2026-09-02` with installation `2026-09-01` | refused (D44 (aa)) | – |
| manufacture `2026-09` with installation `2026-09-01` | accepted | – (see R2) |
| both dates empty | stored as null/null | – |

- With both dates empty, the home screen shows "Info: Its installation date is missing." and "Info: Its manufacture date is missing: …". Nothing is filled in silently.
- D44 (y): the number of recorded checklists is asked with the new date and said only when it is not 0 (fault M5 is caught). That was proven on fakes only. On a real database I checked only the 0 case: a correction with no recorded run asks nothing. I did not probe a real database with recorded checklists.

**2. Change, remove, delete. Probe of the view models on a real database:**
- **Change:** today by default, the type in place proposed, the earliest day is the installation of the cell in place. One `changeCell`: the old cell is removed on 2026-12-07 and the new one installed on 2026-12-07.
- **Overlap:** correcting the new cell's installation to 2026-06-01 gives "Two cells of this position would be installed on the same days.". Nothing is written.
- **Put back while another cell is installed:** "Another cell is installed at this position.". Nothing is written.
- **Removal date before the installation:** "The removal date is before the installation date.".
- **Undoing a mistaken change:** deleting the new cell through `RepositoryDeletions` works, its screen goes to `ScreenGone`, and putting the old cell back restores the first state.
- **A checklist in progress on the unit** (started with RunStarter):
  - change, remove, delete, a corrected position and a new cell are each refused with "A checklist is in progress on this unit: complete or cancel it first.", and nothing is written;
  - a corrected installation date is saved, as D40 (f) allows.
- **Deletion refusal sentences:** they use `deletingACell: true` (fault O9 is caught).
- **Archived unit:**
  - the screen offers only "Correct the cell" and, for a removed cell, "Correct the removal date" (faults M1 and M11 are caught);
  - the layer does not refuse cell writes on an archived unit, as D45 (i) says.

**3. The screen of a cell.**
- `CellAgeWarnings` in `CellAgeMode.cell` (author's fault G6 is caught). The limit dates are shown with the word of their level. The draft notice is there (PLAT-21 test).
- A removed cell: the screen checks `cell.installed`, but see S4.
- A number given again (D48 (d), D53 (h)): I deleted cell 2 while its screen, its form and its removal form were open, then added a new cell that took number 2.
  - All three went to `ScreenGone`.
  - Save on the form returned `CellStays` and the removal form returned false.
  - The new cell 2 was untouched.

**4. The frame.**
- The four view models extend `RowReadingViewModel` with `isGone(d) => d == null`.
- The screens use `ScreenBar`.
- The wall test (test/data/repositories/screens_reach_the_repositories_test.dart) is untouched and passes.
- Deletion goes only through `DiverDeletions.deleteCell`.
- `UnsavedFormGuard` wraps all three forms.

**5. Requirements named by the round's tests.** Each quote matches REQUIREMENTS.md word for word:

| Requirement | Line | Quote | Test |
|---|---|---|---|
| CELL-01 | 131 | "Every cell has its own identity." | cells_on_data |
| CELL-19 | 132 | "Cells are changed one by one: …" | change_and_remove, cells_on_data |
| CELL-20, part | 133 | "does not move to another unit" | cell_form |
| CELL-02, CELL-22 | 135 | (the two sentences) | form, field, on data; fault M4 fails 10 tests |
| CELL-24, CELL-25 | 135 | (the two sentences) | on the cell screen, on data |
| CELL-06, first sentence only | 138 | "Some cells are galvanic, …" | cell_form, cell_screen, on data |
| CHK-17, CHK-18 | 179 | (the two sentences) | change_and_remove, cell_form, on data; faults O3 and O4 are caught |
| PLAT-21 | 32 | (the draft notice) | cell_screen |

- R9 is named "present behaviour, not decided" and quotes nothing.
- No test of this round touches R8 or R2: those belong to M5.

**6. Faults.** 24 faults, run against test/ui/cells, test/widgets/manufacture_date_field and test/ui/units. Eleven come from map 6.5, the report and D44, twelve are my own, and one more (O14) tests D40 (g).
- **Caught:**
  - M1 change on an archived unit: 1 test fails
  - M2 a touch outside a question confirms: 1
  - M3 `latest` dropped from the date fields: 2
  - M4 `2026-08` stored as `2026-08-28`: 10
  - M5 the count asked with the old date: 2
  - M7 no new read on a change of the levels: 1
  - M9 a type preselected for a new cell: 4
  - M11 Delete offered on an archived unit: 1
  - O1 a month alone of the same month refused: 3
  - O2 `latest` dropped from the manufacture field: 1
  - O3 the typed change date ignored: 1
  - O4 the new cell's manufacture date dropped: 1
  - O5 a removal correction starts on today: 2
  - O6 a corrected manufacture date not sent: 3
  - O7 a refused manufacture text does not stop the save: 2
  - O8 no earliest day on the change: 1
  - O9 the deletion refusal shown under "Put back": 2
  - O10 a calendar day stored as its month: 1
  - O11 a manufacture date alone is not a change: 4
  - O12 the error shown at each keystroke: 1
  - O13 today refused as a manufacture day: 1
- **Not caught:**
  - **M8** (`cell.installed &&` dropped, so a removed cell is shown with its age): passes. See S4.
  - **M10** (`DateTime.now()` for the change date): passes only because the fixture day, 2026-12-07, is today's real date. It would fail on any other day. Not a defect.
  - **O14** (the count not asked when the installation date moves earlier): passes. See S3.

**7. The author's request for lib/widgets/date_field: confirmed for the errors.**
- Probe: `CalendarDateField` as `CellDateField` uses it, 360x640 dp, text at 200%, `RenderParagraph.didExceedMaxLines`.
- Every date error is cut in all five languages: "This date is before 2026-01-10.", "This date is after today.", and their translations.
- A long label ("Installation date, optional") is cut too. The author's heading plus the short label "Date" avoids that, so a nullable label is not needed.
- Smallest correction: one line in the `InputDecoration` of date_field.dart (line 376), `errorMaxLines: 6`.
  - With `errorMaxLines: 4`, every message fits except the Polish "Ta data jest późniejsza niż dzisiaj.", which needs 5 lines in the test font.
  - The existing date field tests pass with the line added (`+56`).
  - Adding `hintMaxLines` is optional.

### Findings

**Must be corrected before the merge:** none.

**Should be corrected, can come later**
- **S1. Error messages cut at 200%.**
  - Where: date_field.dart:376 has no `errorMaxLines` (task G's file). The field of this round, manufacture_date_field.dart:280, has `errorMaxLines: 4`.
  - Proven cut: the shape error in fr and de, and "after today" in pl.
  - Effect: no wrong date is ever stored, but the diver cannot read why a date is refused.
  - Correction: `errorMaxLines: 6` in both fields, plus a screen case of a cell form with an error shown at 200%.
  - When: a small round before wave 4, or wave 4. The device pass checks it with the real font.
- **S2. The manufacture field gives a misleading message.**
  - For `2026-13`, `2025-02-29` and `2026-04-31` it says "Write the date as YYYY-MM or YYYY-MM-DD." although the shape is right. The installation field says which part is wrong.
  - Correction: add month, day and year reasons to `ManufactureDateError` (manufacture_date_field.dart:10), mapped to the existing `cellDateErrorMonth`, `cellDateErrorDay` and `cellDateErrorYear` in cell_parts.dart:55. Wave 4.
- **S3. Test gap on D40 (g).**
  - D40 (g) asks for the number before saving any corrected installation date. No test covers a date moved EARLIER (fault O14 passes).
  - Correction: add one view model test with an earlier date and a non-zero count. Wave 4.
- **S4. Test gap on D45 ("a removed cell is told by installed, never by a null").**
  - The guard at cell_screen.dart:191 is never proven: the removed-cell fixtures carry a null age, as the repository does (units_repository.dart:338), so fault M8 passes.
  - Correction: add a test with a removed cell whose fixture carries an age, so that the guard is held. Wave 4.

**Remarks**
- R1. The real date equals the fixture day: today's `DateTime.now()` faults pass by coincidence. Nothing to correct.
- R2. A manufacture month alone is never "after" a day of its own month, by design (it is tested):
  - `2026-12` is accepted on 2026-12-07, and `2026-09` with an installation on 2026-09-01;
  - by line 135 their manufacture limits then count from the 28th, after today or after the installation;
  - this is the main session's reading of D44 (aa); it states no diving fact.
- R3. remove_cell_screen.dart shows no draft notice, while the form and the change screen do. D44 (u) names only the screen of a cell, so this is a matter of consistency.
- R4. Row CELL-06 of requirements-coverage.md holds the whole bullet (Symbios, rEvo), but the tests name its first sentence only. The gate review decides what proves the rest.
- R5. For the text reviewers:
  - `'$from ${texts.cellEditedLevel}'` (cell_screen.dart:360) joins two texts, which fixes the word order in every language;
  - French "Fabriquée en 2026-08-28" uses "en" before a full day.

### 4. Requirements without a test, and gaps of the requirements trace
- In this round, none: the 6 that gate.py lists are not this round's.
- Gaps of the requirements trace (section 4):
  - G20 and G21 are now answered by REQUIREMENTS.md lines 132 and 135;
  - G16 and G36 (which cells a past checklist uses) wait on R2 and R8 and belong to M5.

### 5. What I did not review
- The units (round I-1), task H, accessibility, and the wording of the texts.
- The 200% check on a device.
- D44 (y) with recorded checklists on a real database.
- The screen cases beyond check.sh passing.

### 6. Questions for Arnaud
none

### Verdict
merge
