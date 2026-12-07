## Domain check: M4 wave 1, task B (the dates of the age warnings). Commit 5f6fede, checkout /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w1-b-dates

### 1. What I checked
- **Files:** lib/rules/cell_age.dart (`judgeCellAge`, `ageLimitDates`, `_datesOfLevel`), lib/rules/calendar.dart, docs/step-7/rules.md (section 2.9, R7 rules 1–8, R13 rule and rows R13.1–R13.29), test/cells/warning_dates_test.dart, and assets/checklists/cell-types.json, generated from the draft docs/content/cell-types.md.
- **Sources:** REQUIREMENTS.md L135, L146, L147, L151 and L179, plus docs/step-5/plan.md L401 (A16 (d)).
- **Status of the sheet:** a draft. Every `Arnaud:` line is empty and docs/content/VALIDATIONS.md does not exist. `python3 -I -B tools/content/sheet.py check docs/content/cell-types.md` printed nothing, exit 0.
- **How I compared:** a throwaway Dart test called both functions on the real generated file. A Python script with its own `calendar`/`datetime` computed every expected day from the numbers of REQUIREMENTS.md. A third script compared the two.
- **Count:** 62 dated cases. That is 413 day probes plus 62 schedule entries, 490 comparisons by script, **0 differ**. I also read 8 cases with a missing date or LV8 over 5 days each, 4 past-run dates, and the 29 R13 rows, recomputed by script.
- **Scratch files** (the copy of the checkout was deleted afterwards):
  - /tmp/claude-1000/s/255942815893/scratchpad/rv-m4w1-b-dates/py/gen.py, extra.py, compare.py, r13.py
  - /tmp/claude-1000/s/255942815893/scratchpad/rv-m4w1-b-dates/probe/zz_probe_dates_test.dart
  - /tmp/claude-1000/s/255942815893/scratchpad/rv-m4w1-b-dates/cases_all.json (expected) and actual.json (returned)

### 2. Totals
- **differs: 0.**
- **matches (requirement):** every limit, level, notification day and missing-date info whose day exists in the calendar.
- **no source (decision D35, not a difference):** every date where a day does not exist in the month reached, listed below. The same goes for decision D40 (l) (shown at once, 09:00, a new notification after a correction) and for R13.27 / R13.28 (an edited limit shorter than the month before).
- **matches (source document only):** none. The draft sheet is not a source.

### 3. One line per item
**What REQUIREMENTS.md says must come out:**
- L146: "The limit is 12 months from the date of installation by default, and it is a configurable setting."
- L147: "a second warning at 18 months from the date of manufacture."
- L151: "we start with a 5 year limit, counted from the date of installation."
- L135: "When the date has no day, the limit counts from the 28 of that month."
- L179: "It starts 1 month before the limit … an info (blue) during that month, then a warning (orange) at the limit." and "The notification is sent once per cell and per limit, when the month before the limit starts."
- The warning on the limit day itself is supported by L179 and by plan L401, A16 (d): "a warning at the limit". L146 says "A cell past its age limit is a warning"; A16 (d) settles the edge as "at".

**Probes, for every case:**
- the day before `nearingFrom`: nothing;
- `nearingFrom`, the day after it, and the day before the limit: info / `cellAgeNearing`;
- the limit day, the day after it, and a year after: warning / `cellAge`;
- the `ageLimitDates` entry: `nearingFrom` (the day of the notification), info, `reachedFrom` = limit, warning, `limitDateRaises` = true.

All of them match the script.

**Galvanic cell from installation (LV1, 12 months):**

| Installed | Info and notification from | Warning from | Status |
|---|---|---|---|
| 2025-01-01 | 2025-12-01 | 2026-01-01 | matches (requirement) |
| 2025-01-15 | 2025-12-15 | 2026-01-15 | matches (requirement) |
| 2025-01-28 | 2025-12-28 | 2026-01-28 | matches (requirement) |
| 2025-01-29 | 2025-12-29 | 2026-01-29 | matches (requirement) |
| 2025-01-30 | 2025-12-30 | 2026-01-30 | matches (requirement) |
| 2025-01-31 | 2025-12-31 | 2026-01-31 | matches (requirement) |
| 2025-03-28 | 2026-02-28 | 2026-03-28 | matches (requirement) |
| 2023-03-29 | 2024-02-29 | 2024-03-29 | matches (requirement) |
| 2024-08-31 | 2025-07-31 | 2025-08-31 | matches (requirement) |
| 2025-11-30 | 2026-10-30 | 2026-11-30 | matches (requirement) |
| 2025-12-01 | 2026-11-01 | 2026-12-01 | matches (requirement) |
| 2025-12-15 | 2026-11-15 | 2026-12-15 | matches (requirement) |
| 2024-02-29 | 2025-01-28 | 2025-02-28 | no source (D35) |
| 2025-03-29 | 2026-02-28 | 2026-03-29 | no source (D35) |
| 2025-03-30 | 2026-02-28 | 2026-03-30 | no source (D35) |
| 2025-03-31 | 2026-02-28 | 2026-03-31 | no source (D35) |
| 2025-05-31 | 2026-04-30 | 2026-05-31 | no source (D35) |
| 2025-12-31 | 2026-11-30 | 2026-12-31 | no source (D35) |

**Galvanic cell from manufacture (LV2, 18 months):**

| Made | Info and notification from | Warning from | Status |
|---|---|---|---|
| 2025-01-01 | 2026-06-01 | 2026-07-01 | matches (requirement) |
| 2025-01-15 | 2026-06-15 | 2026-07-15 | matches (requirement) |
| 2025-01-28 | 2026-06-28 | 2026-07-28 | matches (requirement) |
| 2025-01-29 | 2026-06-29 | 2026-07-29 | matches (requirement) |
| 2025-01-30 | 2026-06-30 | 2026-07-30 | matches (requirement) |
| 2024-02-29 | 2025-07-29 | 2025-08-29 | matches (requirement) |
| 2025-03-28 | 2026-08-28 | 2026-09-28 | matches (requirement) |
| 2025-03-29 | 2026-08-29 | 2026-09-29 | matches (requirement) |
| 2025-03-30 | 2026-08-30 | 2026-09-30 | matches (requirement) |
| 2023-03-29 | 2024-08-29 | 2024-09-29 | matches (requirement) |
| 2025-11-30 | 2027-04-30 | 2027-05-30 | matches (requirement) |
| 2025-12-01 | 2027-05-01 | 2027-06-01 | matches (requirement) |
| 2025-12-15 | 2027-05-15 | 2027-06-15 | matches (requirement) |
| 2025-01-31 | 2026-06-30 | 2026-07-31 | no source (D35) |
| 2025-03-31 | 2026-08-30 | 2026-09-30 | no source (D35) |
| 2025-05-31 | 2026-10-30 | 2026-11-30 | no source (D35) |
| 2024-08-31 | 2026-01-28 | 2026-02-28 | no source (D35) |
| 2025-12-31 | 2027-05-30 | 2027-06-30 | no source (D35) |

In the 2025-03-31 row the code counts the month before from the shortened limit date: 2026-08-30, one day earlier than "start + 17 months" (2026-08-31). Neither reading has a source.

**Galvanic cell, manufacture date without day (from the 28th, L135):** all match (requirement).

| Made | Info and notification from | Warning from |
|---|---|---|
| 2026-08 (the example of L135) | 2028-01-28 | 2028-02-28 |
| 2024-02 | 2025-07-28 | 2025-08-28 |
| 2025-12 | 2027-05-28 | 2027-06-28 |
| 2025-01 | 2026-06-28 | 2026-07-28 |
| 2023-06 | 2024-11-28 | 2024-12-28 |

**Solid state sensor from installation (LV7, 5 years):**

| Installed | Info and notification from | Warning from | Status |
|---|---|---|---|
| 2025-01-01 | 2029-12-01 | 2030-01-01 | matches (requirement) |
| 2025-01-15 | 2029-12-15 | 2030-01-15 | matches (requirement) |
| 2025-01-28 | 2029-12-28 | 2030-01-28 | matches (requirement) |
| 2025-01-29 | 2029-12-29 | 2030-01-29 | matches (requirement) |
| 2025-01-30 | 2029-12-30 | 2030-01-30 | matches (requirement) |
| 2025-01-31 | 2029-12-31 | 2030-01-31 | matches (requirement) |
| 2025-03-28 | 2030-02-28 | 2030-03-28 | matches (requirement) |
| 2023-03-29 | 2028-02-29 | 2028-03-29 | matches (requirement) |
| 2024-08-31 | 2029-07-31 | 2029-08-31 | matches (requirement) |
| 2025-11-30 | 2030-10-30 | 2030-11-30 | matches (requirement) |
| 2025-12-01 | 2030-11-01 | 2030-12-01 | matches (requirement) |
| 2025-12-15 | 2030-11-15 | 2030-12-15 | matches (requirement) |
| 2024-02-29 | 2029-01-28 | 2029-02-28 | no source (D35) |
| 2025-03-29 | 2030-02-28 | 2030-03-29 | no source (D35) |
| 2025-03-30 | 2030-02-28 | 2030-03-30 | no source (D35) |
| 2025-03-31 | 2030-02-28 | 2030-03-31 | no source (D35) |
| 2025-05-31 | 2030-04-30 | 2030-05-31 | no source (D35) |
| 2025-12-31 | 2030-11-30 | 2030-12-31 | no source (D35) |

**An edited level (LV1 set to another number, source `user`, cell installed 2025-03-31; L146 "configurable"):**
- In all three cases the month before stays 1 month (L179), info then warning, and the entry is marked `edited=true`.
- The months themselves match (requirement). Each date also uses the last day of a shorter month, so it is no source (D35):

| Edited to | Info and notification from | Warning from |
|---|---|---|
| 6 months | 2025-08-30 | 2025-09-30 |
| 13 months | 2026-03-30 | 2026-04-30 |
| 24 months | 2027-02-28 | 2027-03-31 |

**Missing dates (outputs read by eye over 5 days from 2019 to 2040, not compared by script):**
- **Galvanic cell without manufacture date:** info / `cellManufactureDateMissing` / GR7 on every day. No LV2 warning. LV2 is `AgeNoDate(cellManufactureDateMissing)`, no guessed date. Matches (requirement) L135: "a warning tells the user that the cell is missing its manufacture date, and it stays as long as the date is empty. It is an info (blue)."
- **Solid state sensor without manufacture date:** the same info. LV8 is `AgeNoDate(cellManufactureDateMissing)`, and the "not judged Q2" entry is gone. This rests on Q4, which is open: see finding S1.
- **Galvanic cell or solid state sensor without installation date:** info / `cellInstallationDateMissing` / GR12 on every day. LV1 and LV7 are `AgeNoDate(cellInstallationDateMissing)`. Matches (requirement) L135: "A cell without an installation date gets a warning that says so. It is an info (blue)". With both dates missing, both infos are given.

**What is open stays open:**
- A solid state sensor with a manufacture date, with or without a day: LV8 is `AgeNotDated(WaitsFor cell-types.Q2)`, with "not judged LV8/Q2", `wouldRaise` false, and no warning from a default. Nothing comes before the manufacture date. Its test is named "present behaviour, not decided (Q2)".
- **A run dated in the past (R4):** `judgeRun` judges at the run's own date. For a cell installed 2025-01-31, a run dated 2025-11-30 gives nothing, 2025-12-31 gives info `cellAgeNearing`, 2026-01-31 gives warning `cellAge`. Both of its tests are named "present behaviour, not decided (R4)" and quote no sentence.

**The generated cell-types.json against REQUIREMENTS.md:** all match (requirement).

| Rule | File | REQUIREMENTS.md |
|---|---|---|
| LV1 | warning, high, at or above, 12 months | L146 and L179 |
| LV2 | warning, at or above, 18 months | L147 |
| LV7 | warning, at or above, 5 years | L151 |
| GR4 | 1 month | L179 |
| GR5 | info | L179 |
| GR6 | 28 | L135 |
| GR7 | info | L135 |
| GR12 | info | L135 |
| LV8 | undecided, Q2 | open on the sheet, as it should be |

**rules.md, table of section 2.9:**
- Row 1, the home screen through `judgeCellAge`: matches (requirement) L179 "shown on the home screen" and L135.
- Row 2, the notifications through `nearingFrom`: matches (requirement) L179 "when the month before the limit starts".
- The paragraph "shown at once / none from `reachedFrom`", the 09:00, and the key (cell, level, day): no source (D40 (l)).

**rules.md, R13.1–R13.29:** these are invented fixtures, not domain values. Every date recomputed by r13.py matches its row. The rule they follow (the month before, then the level at the limit) matches L179. The R13.4, R13.6 and R13.12 dates are no source (D35). R13.27 and R13.28 are no source.

**test/cells/warning_dates_test.dart:** each of its 13 quotes is word for word in its line of REQUIREMENTS.md (L135, L146, L147, L151, L179), checked by script. The numbers 12, 18, 5, 28 and 1 and the levels info and warning are read from the quotes. The other dates are invented fixtures.

### Findings
**Must be corrected before the merge:** none found on the dates.

**Should be corrected, can come later (before the wave of M4 that builds the screen of a cell and the notification scheduler):**
- **S1. lib/rules/cell_age.dart L632–641 (`ageLimitDates`) and L71–78 (`judgeCellAge`).**
  - **What is wrong:** for a solid state sensor without manufacture date, the undecided LV8 (`? (Q2)`) becomes `AgeNoDate(cellManufactureDateMissing)`, and the entry "not judged LV8/Q2" disappears. Proved by running.
  - **Why it matters:** this presents the solid state sensor as having an age from manufacture that only lacks its date, which is the open answer to Q2 and Q4. The cell screen would lose "not decided yet: Q2".
  - **Not covered:** no test names it. The test "present behaviour, not decided (Q4)" checks only the GR7 info, through `judgeCellAge`. Section 2.9 ("Open questions that this shows as decided") does not list it.
  - **Correction:** either check `UndecidedLimit` before the missing date (keep `AgeNotDated(WaitsFor Q2)` and keep the not-judged entry), or keep the present behaviour, add it to 2.9 and test it under "present behaviour, not decided (Q2, Q4)" (D40 (p)).
- **S2. Section 2.9 "The notifications" and D40 (l), against L179.**
  - **What is wrong:** the key (cell, `levelKey`, day) sends a second notification for the same cell and the same limit when a corrected installation date moves the day. L179 says "The notification is sent once per cell and per limit", and A16 (c) says "sent once".
  - **Whose:** this is D40 (l) itself, not the code (the scheduler is not built yet). It is a place where D40 strains REQUIREMENTS.md.
  - **Correction, in the scheduler wave:** either key on (cell, limit) only, or state in D40 that a corrected date makes a new limit, citing L179 as departed from.

**Remarks:**
- **R1. Decision D35 rests on no source.** Several dates use the last day of a shorter month (the "no source (D35)" rows above): the limit day, and the first day of the month before when it is counted from that shortened limit. They always come earlier. REQUIREMENTS.md does not say this. The test names D35, which is correct. It belongs with Arnaud's validation of the cell types sheet.
- **R2. rules.md 2.9 is slightly inaccurate.** It says "every solid state sensor with a manufacture date gives nj LV8/Q2 on every day". There is nothing before its manufacture date (rule 8), proved by running on 2019-01-01 with a manufacture date of 2019-12-01. Write "from its manufacture date on".
- **R3. Weak spots in test/cells/warning_dates_test.dart.**
  - L178–243, `expectWarningDates`: it probes 1 month after the limit, not later. My probe covered a year after.
  - Line ~408: `expect(words.groupCount, 3)` is a tautology of its own regex.
  - The CHK-45/46 test compares `nearingFrom` with the code's own `limitDate`, not with an independent one. The other tests cover that.
  - **Correction:** add a probe a year after the limit, and drop or replace the groupCount assertion.
- **R4. R13.27 and R13.28 have no source.** With an edited limit shorter than the month before, the time before starts on the installation date. This comes from rules.md R7 rule 4, not from REQUIREMENTS.md.

### 4. Scripts
- **`git status --short` in the checkout:** empty before tools/check.sh and empty after it.
- **tools/check.sh** (log at /tmp/claude-1000/s/255942815893/scratchpad/rv-m4w1-b-dates/check.log):
  - The steps up to analysis passed ("No issues found!").
  - `flutter test --coverage` then stalled at +282 in test/data/db/cell_types_pointed_test.dart. It stayed idle for more than 30 minutes, waiting on a futex with no tester child.
  - I stopped my own process. The script's last lines were "test report: 47 suites, 0 skipped test(s), 1 allowed / FAIL: python3 -I tools/test_report.py build/test-report.json / exit=1".
  - This exit 1 comes from my kill, not from a test that failed.
- **Later runs in my copy** hit "OS Error: Disk quota exceeded" on /tmp, and an "SqliteException(778) disk I/O error" in test/data/db/what_a_run_points_to_test.dart. This is the environment (/tmp at 80% of 63G, with a quota), not this commit, which does not touch lib/data.
- **`flutter test --no-pub test/cells/warning_dates_test.dart test/rules/r13_age_dates_test.dart`** in my copy: "+43: All tests passed!", exit 0.
- **My probe** `flutter test --no-pub test/cells/zz_probe_dates_test.dart`: exit 0. `python3 -I -B py/compare.py cases_all.json actual.json`: "checks 490 differ 0".
- **The R13 dates:** `python3 -I -B py/r13.py` matches every date of R13.1–R13.6, R13.12, R13.21, R13.27 and R13.28.

### 5. Not checked
- The full suite and coverage did not complete (environment, above).
- The other R7 rows beyond the dates.
- The data layer (task A) and the notification plumbing (task C).
- Translations.
- The device test of the notification.

### 6. Questions for Arnaud
none. Q2, Q4 and R4 are already open in the files. D35 belongs to the validation of the cell types sheet.
