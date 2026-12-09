DOMAIN CHECK OF A WHOLE SIDEWINDER RUN ON e770c08 (domain-checker, report only)

I checked HEAD e770c08 of the main checkout. "git diff --stat e770c08 HEAD -- lib test integration_test assets" was empty and "git status" was clean before and after. I changed nothing in the repository.

## Before anything else: the main checkout's generated files are stale

The generated files in the main checkout are out of date:
- `/home/arnaud/Code/universal-ccr-checklist/assets/checklists/sidewinder.json` is dated 2026-12-06 21:44. It does NOT match `docs/content/sidewinder.md`.
- The generated `lib/l10n/app_localizations*.dart` files date from 2026-12-07.

What I did about it:
- I regenerated the files into my scratch folder: `python3 -I -B tools/content/generate.py sheet docs/content/<sheet>.md <scratch>/<sheet>.json`, exit 0. app-texts.json and cell-types.json are byte-identical to the shipped ones. sidewinder.json differs.
- The stale file still has:
  - rows R12 (PPO2 display), R39 ("Turn displays on") and R43 ("Verify the sensor readings in air");
  - V4, and R10 as a typed "months old" number;
  - "undecided" for Q9, Q10, Q19, Q41 and Q43;
  - R22 and R23 as mandatory;
  - no 13 mV or 60 mV column limits, and no notes R50 or R51.
- The checkout that ran the check, `.claude/worktrees/review-m4w2-d` (HEAD f6c707e), has assets identical to what I generated. So the 5390 tests ran on the right file.
- Because the tests read `assets/checklists` from the working folder, I ran every test and probe in a copy made under my scratch folder (rsync without .git and build, the regenerated assets, `pub get --offline`, drift code and gen-l10n regenerated). I deleted that copy afterwards.

## 1. What I checked

- The sheet `docs/content/sidewinder.md` (a draft, not sealed), its reading copy `docs/step-7/views/sidewinder.view.md`, the generated Sidewinder, cell types and application texts files, REQUIREMENTS.md, decisions D60, D61, D63, D68 and D69, and `docs/content/app-texts.md`.
- The 280 keys of `lib/l10n/app_en.arb` added or changed between 362aea4 and e770c08 (278 added, 2 changed).
- Totals: 48 rows of the list, 15 value/limit groups, 6 closing behaviours, 13 texts (TX4 to TX8, TX10, TX11, TX14 to TX19), 4 record items, and the domain sentences among the 280 keys (about 30).

**Scripts run (all exit 0):**
- `python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`: exit 0. Only "info" lines: check 12 found M1 to M10 in the claims; check 17 on Q9.
- The same check on app-texts.md: exit 0 (info on Q2, Q3, Q4, Q11, Q14).
- generate.py, as above.

**Tests run, one file at a time, in the scratch copy (all exit 0):**

| Test file | Tests passed |
|---|---|
| test/ui/run/run_join_on_data_test.dart | 5 |
| test/completion/outcomes_test.dart | 11 |
| test/history/history_real_test.dart | 6 |
| test/rules/shipped_sidewinder_values_test.dart | 11 |
| test/rules/whole_run_test.dart | 4 |
| test/rules/shipped_levels_test.dart | 28 |
| test/rules/shipped_files_run_test.dart | 471 |
| test/ui/run_closing/closing_texts_test.dart | 13 |
| test/ui/run/run_units_setting_test.dart | 4 |
| test/history/record_test.dart | 18 |
| test/rules/r14_column_limits_test.dart | 24 |
| test/rules/lin22_printed_limits_test.dart | 2 |
| test/ui/screens_test.dart (runs run_cases.dart with real_sidewinder_reads.dart) | 835 |
| integration_test/outcomes_test.dart, run with `-d linux` under xvfb as tools/check.sh does | 4 |

The integration test printed: run 1 completed in two touches, run 2 aborted with its reason, run 3 cancelled and absent from the history, nothing left in progress.

**My own probes** (kept in `/tmp/claude-1000/s/999080772659/scratchpad/dc-trip-whole-run/`, logs `probe.log`, `probe2.log`, `probe3.log`, `integ.log`):
- `probe_test.dart`: a dump of the rows, plus boundary runs A to G on the real repository and the shipped files.
- `probe2_test.dart`: the exact 75%, the timers, a completion with its record, an abort and a cancel.
- `probe3_test.dart`: every text that the real run screen draws.
- `probe4_test.dart`: a cell with no installation date.

**Expected values in the tests:** none of the domain numbers I checked is typed. shipped_levels and shipped_files_run (PRE-40 to PRE-43, L207) read their numbers from REQUIREMENTS.md sentences or from the files, and r14 and lin22 use invented numbers.

## 2. Totals

- Confirmed: all items listed below.
- Differs from REQUIREMENTS.md: 1, column C2 "/ .21", which is not shown (a decided gap, D61 (i)).
- Not sourced: 0.
- Process finding: 1, the stale generated files in the main checkout.

## 3. Items, one line each

### (1) The list, row by row
Order, text, tick and values match the sheet and its answers; all 48 rows; probe3 compared with the sheet by eye.

| Row | What the application has | Source | Status |
|---|---|---|---|
| R1–R7 | Header in the order Diver, Date, Dive Location, Planned Depth (V1, m/ft by the setting, optional), Planned Set Point (V2, bar, optional), Today’s Dive Number (V3, optional), Dive Buddy | Q40, Q7, Q10, Q41, Q5 | confirmed |
| R8, R19, R21, R25–R29, R33, R30, R31, R34, R38, R44, R45 | Mandatory tick, nothing typed, words as on the sheet; R33 is between R29 and R30 | Q36 b | confirmed |
| R9 | Mandatory; shows the planned depth with its unit ("40 m") | Q6, Q41, line 37 | confirmed |
| R10 | Mandatory; age of each cell computed by the application, with installation date and level, not typed | Q11 c | confirmed |
| R11 | Mandatory; fills worksheet columns C1 and C2; note R50 "Range of the KISS manual in air: 9 to 13 mV" | line 207, Q31 a | confirmed |
| R13 | V8, %, required | Q10 | confirmed |
| R14 | V9, text, required | Q10 | confirmed |
| R15 | Optional tick; V10 required when ticked | Q14 a, Q10, line 84 | confirmed |
| R16 | Optional tick; V11 optional | Q14, Q10 | confirmed |
| R17 | Optional tick; V20 "Mixtures" required | Q14 b, Q43 | confirmed |
| R18 | Mandatory; V12, h, optional | line 94, Q15 b | confirmed |
| R20 | Mandatory; V14 V, optional, "(>1.25V)" | lines 102, 205 | confirmed |
| R22 | Optional tick; the value cannot be entered: "This value cannot be entered in this version of the application: the free notes can hold it." | Q44; cut by D61 (k) | confirmed as decided |
| R23 | Optional tick; V16 %, optional | Q19 b, Q44 | confirmed |
| R24 | Mandatory; V17 kg/lb by the setting, required | Q9 a, line 37 | confirmed |
| R32, R49 | Notes, no tick | — | confirmed |
| R35 | Mandatory; 60 s, maximum, cannot keep going; note R36 under the timer | line 219 | confirmed |
| R40, R41 | V18 and V19 in bar, required; no limit | Q34 a, line 37 | confirmed |
| R42 | Fills C3 and C4; note R51 (M7) | — | confirmed |
| R37 | After R42; 3 min (GR2), "default", keep going offered | line 91, P30, Q24 b | confirmed |
| R46 | Optional; 5 min minimum, keep going | Q27, Q28, line 93 | confirmed |
| R47, R48 | Shown as "Reminder:", no tick | Q29 b, line 100 | confirmed |

Nothing is added and nothing is dropped.

### (2) The values and their limits
Recomputed by hand. In probe runs A to D the cells had no manufacture date, so each also carried the line 135 info, which is not repeated below.

**Millivolts in air (line 148, levels LV3, LV4, LV5).** Run B: 10 gives nothing, 9.5 gives an info, 9 gives a warning. Runs C and A: 9.99 info, 9.49 warning, 8.99 critical. Confirmed.

**Above 13 mV in air (line 207, Q45).** 13 gives nothing; 13.01 gives a critical warning, shown as "Above 13 mV". Confirmed.

**Millivolts in oxygen (line 149, level LV6).** 35 gives nothing; 34.99 gives a critical warning. Above 60 mV (line 207): 60 gives nothing; 60.01 gives a warning, shown as "Above 60 mV". Confirmed.

**Linearity (lines 114 to 124).** The formula is O2 / (air / 0.21), cut to 2 decimals, critical below 75%.

| Air (mV) | O2 (mV) | Hand calculation | Application | Level | Status |
|---|---|---|---|---|---|
| 10.5 | 37.498 | 37.498 / 50 = 74.996% | "74.99%" | critical | confirmed |
| 10 | 35.712 | 35.712 × 2.1 = 74.9952% | 74.99% | critical | confirmed |
| 10 | 35.715 | 75.0015% | 75.00% | none | confirmed |
| 7 | 25 | exactly 75%, through a non-terminating 7 / 0.21 | 75.00% | none | confirmed |
| 14 | 50 | exactly 75% | 75.00% | none | confirmed |
| 10.5 | 37.5 | exactly 75% | 75.00% | none | confirmed |
| 9.5 | 47.2 | 104.34% | — | no rule above 100% | confirmed |
| 10 | 35 | 73.5% | — | critical | confirmed |

**Computer battery (lines 102 and 205, Q17).** 1.25 gives a warning, shown as "At or below 1.25 V". 1.24 gives a warning. 1.26 gives nothing. Confirmed.

**Timed rows (lines 91 to 93 and 219).**
- R35 held 30 s: critical (GR11).
- R37 held 2:59: critical (GR11).
- R46 held 4 min: warning (GR10).
- All three held their full time (60 s, 3 min, 5 min): nothing.
- Confirmed.

**Ages of the cells (lines 135, 146, 147, 179).** The run date was 2026-12-06.
- Run E: installed 2025-12-06 gives a warning at exactly 12 months. Made 2025-06, with no day, counts from 2025-06-28, and is in the month before 2026-12-28: info. Confirmed.
- Run F: installed 2025-12-07 gives an info; made 2025-06-06 gives a warning at exactly 18 months. Confirmed.
- Run G: installed 2026-01-06, exactly one month before its limit: info. Made 2025-05: past its limit, warning. Confirmed.
- No manufacture date: an info. No installation date: an info, and the run still starts (probe4). Confirmed.

**Units (line 37).**
- Depth and weight follow the Metric or Imperial setting.
- Pressures and the set point are in bar.
- The conversions are the exact NIST definitions, 0.3048 m per foot and 0.45359237 kg per pound (`database_runs_repository.dart` lines 51 to 67). That is a source by URL.
- Confirmed.

### (3) The closing
- **What stops a completion (lines 84 to 86, 99; D63 (a), D60 (e)):**
  - A failed mandatory step R13 with its value cleared blocks the completion (valueMissing). This follows D63 (a).
  - The optional R15, ticked without its value, blocks.
  - The optional R15, unticked with its value empty, does not block.
  - Confirmed.
- **Optional steps recorded as skipped (lines 86, 93):** R15, R16, R17, R22, R23 and R46, also when R46's timer was run. Confirmed.
- **The two closing lines (TX5, TX6; lines 172, 173):** shown only when the run is completed (`completed_screen.dart`). They are absent after an abort (outcomes tests). Confirmed.
- **Critical warning (TX7; lines 89, 174):** the final confirmation says "This checklist has a critical warning." and puts "Aborted / Do not dive" first (`confirmation_screen.dart`, the critical branch). Confirmed.
- **Abort with a reason:** the record keeps the reason and its fingerprint matches. Confirmed.
- **Cancel (line 168):** nothing is recorded; only the aborted run appears in the summaries. Confirmed.
- **The texts:**
  - TX4 to TX7 and TX14 to TX19 are word for word the same as the generated application texts file (closing_texts_test, 13 tests).
  - TX8 is on the unit screen, the history and the record, and not on the running checklist.
  - TX10 and TX11 come from the file and are shown under the worksheet at R11 and R42.
  - All confirmed. I did not check the blue colour.

### (4) The record
- **Completed run:** every typed value is at its row and cell (worksheet lines 1 to 3, V8, V9, V17, V18, V19). The six recorded warnings equal the judgement before closing; the fingerprint matches; the draft notice is set. Confirmed.
- **Aborted run:** the reason is kept and the fingerprint matches. Confirmed.
- **The line under the cell ages (D68 (c)):** "These installation dates and ages are computed from the cells as they are recorded today: they are not stored with this checklist." It is shown only when read-only (`run_rows.dart` line 887; run_read_only_rows_test). Confirmed.
- **A fingerprint that differs:** "This record no longer matches the fingerprint stored when it was closed.", in the warning colour (`record_screen.dart` line 485). Confirmed.

### (5) The application's own sentences
- All 280 added or changed keys have an @description that starts with "Draft, not validated by Arnaud" (checked by script: 0 without it).
- The domain sentences each cite their line of REQUIREMENTS.md or a decision. Among them: timerStoppedEarly and runWarningTimedTestStopped (line 92), runWarningSolidStateZero (line 151), timerDurationDefault (line 91), runTimerKeepGoingNotOffered (line 91), closingSkippedNote (line 86), closingTimersRunningLine (line 92), closingHasCritical (line 174), closingCancelLine (line 168), closingNoChangeAfter (line 175), runStartUnitsWhy (line 37), runCellAgesFromToday (D68 (c)), runStartRefusedCells (D61 (a), a behaviour of the application). Confirmed.
- No text of the application mentions the scrubber, the absorbent, soda lime or the pre-breathe (a script search of the whole English file). Line 93 is met.

## MUST BE CORRECTED BEFORE THE BUILD GOES ON HIS PHONE

1. Build the package only after `tools/check.sh`, or at least after `python3 -I -B tools/content/generate.py folder docs/content assets/checklists` and the code generation, in the checkout that is built. Then check that `assets/checklists/sidewinder.json` is byte-identical to the generator's output.
   - Today the main checkout's sidewinder.json is the file of 2026-12-06.
   - Built as it is, his phone would get rows R12, R39 and R43, which he removed; R22 and R23 as mandatory; undecided items that stop a completion; and neither the red above 13 mV nor the orange above 60 mV.
   - This is a build step, not a code fault.

## Should be corrected

1. Column C2 "/ .21" shows a dash and "Column / .21: how it is shown is not decided yet (question cell-types.Q3)."
   - REQUIREMENTS.md line 114 says the theoretical value is "Computed by the application", and his paper form fills that column.
   - The value is computed inside the application (the linearity is right) but not shown. This was decided in D61 (i).
   - The question behind it is cell-types Q3 (how many decimals, cut or rounded).

## Remarks

1. A number field takes at most 2 decimals by the application's own default, `runFieldDefaultDecimals` (D21). A third decimal is "counted as missing". On a millivolt field that blocks the completion, and "1.250" is refused although it is the same number as 1.25. This is presentation, not a limit.
2. R22's hours and minutes field is cut (D61 (k)); the screen tells him to use the free notes.
3. The worksheet's critical warnings show at both rows R11 and R42, because the table appears at both (D68 (b)).
4. "Below 75 %." has a space before % while the value shows "74.99%". Cosmetic.

## What I could not check

- The colours: blue for TX10 and TX11, orange and red on the device.
- Real sound and vibration on his phone.
- The French, Spanish, German and Polish texts.
- Imperial in a probe of my own (I relied on run_units_setting_test passing).
- Behaviour on Android: the integration test ran on the Linux target.

## Questions for Arnaud

1. Only cell-types Q3, already on the sheet and waiting on F19: in column 2 ("/ .21") of the linearity worksheet, how many decimals should the theoretical value in O2 show, cut or rounded? Until he answers, the column shows a dash.

not clean (one build-step must: regenerate assets/checklists before building; no domain value in the code or the generated files differs from its source)
