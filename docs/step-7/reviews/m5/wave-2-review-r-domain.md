DOMAIN CHECK: task R (the runs repository), commit 830f1e3, branch worktree-wf_e836e29a-cad-1

## 1. What I checked
- Worktree /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_e836e29a-cad-1. `git rev-parse --short HEAD` gave 830f1e3. The change is `git diff 7ea7905 830f1e3`: 9 files, +3801 lines.
- Read whole:
  - test/data/repositories/runs_repository_test.dart, runs_repository_closing_test.dart, runs_repository_at_least_test.dart and runs_repository_support.dart.
  - The parts of lib/data/repositories/database_runs_repository.dart that decide units, values, cell age, the record and the placing of judgements (lines 40-100, 340-450, 590-1011, 1225-1285, 1400-1730).
  - REQUIREMENTS.md, docs/step-7/views/sidewinder.view.md, questions Q9-Q18 and Q43 of docs/content/sidewinder.md, D61, D63 and D64 of docs/step-7/decisions.md, docs/HANDOFF.md "Kept for later from M3".
- The sheet is a DRAFT. The shipped file says `"sheet": {"file": "sidewinder.md", "state": "draft"}`, and no row has an `ok` from Arnaud. docs/content/VALIDATIONS.md does not exist. So no item below can be "matches (validated sheet)". Where Arnaud's recorded answer on the sheet decides an item, I cite it.
- The generated files assets/checklists/{sidewinder,cell-types,app-texts}.json are present: the implementer's check.sh made them. I did not generate them.
- Items found and checked: 48 rows and 4 worksheet columns (item 1), 6 unit cases (item 2), 30 requirement quotes (item 3), items 4, 5 and 6.

## 2. Totals
- Item 1:
  - 48 of 48 rows: the shipped file matches the draft sheet in order, kind, text, tick, roles and value specs. This was compared by script (below).
  - Where his answer decides, it matches his recorded answer.
  - The repository tests compare the view with the frozen row, never with the sheet. The sheet-to-file link rests on the generator alone.
- Item 2: 5 confirmed by test or code against REQUIREMENTS.md L37. 1 is code only, with no test: the weight in kg or lb.
- Item 3: 30 of 30 quotes are found word for word at the line that requirements-reading.md gives. One test proves less than its quote: FIELD-19 "in oxygen".
- Item 4: confirmed.
- Item 5: not in this change. There is no sentence.
- Item 6: partly confirmed. "At least" in a record is not taken from the recorded row alone. "Could not be judged at the closing" has no test on the record read.

Differs:
- D1. REQUIREMENTS.md L170, second sentence: "If no cell is recorded for that date, the value is recorded and the cells are created on demand". The repository refuses the start instead (`RefusedCellsAtDate`, decision D61 (a)). D61 (k) cuts this from the trip build on purpose ("cells created for a run dated in the past", "each said on the screen where it would be"). It is a declared cut, not a mistake. The screen must say so.

No source:
- N1. The exact factors `_footInMetres = 0.3048` and `_poundInKilograms = 0.45359237` (database_runs_repository.dart:60 and :67).
  - Both cite NIST Handbook 44, Appendix C, which no file of the repository holds.
  - The implementer had no web access, and I have none either.
  - The test of the depth (runs_repository_test.dart:80) types the same 0.3048 from the same citation. A wrong factor in both places would pass.

Matches (source document only): none beyond the draft-sheet items below. Their source is the draft sheet plus his recorded answers or REQUIREMENTS.md.

## 3. Items

### (1) Row by row
Script: /tmp/claude-1000/s/999080772659/scratchpad/dc-trip-r/bin/cmp.py, run as `python3 -I cmp.py <worktree>`. It compares the shipped list with the reading copy.
- Output: all 48 rows have text=ok, kind=ok and roles=ok.
- A second script compared the order of the row ids of the JSON with the view: `True 48`.
- The one "MISSING" line in its output is the table header "Row" (a parse artifact).

What the repository tests say about every row. runs_repository_test.dart:251-365 is a loop over `rowsOfList(frozen.list)`. For each row it checks:
- its key, in order;
- its number (steps and reminders only);
- its kind, its text and its parent;
- its tick (`shown.step!.tick == r.tick`), with state notAnswered;
- `maySkip` only when the tick is Known(optional);
- the timer equal to `rowTimerOf(frozen row)`;
- the printed durations and the app texts it shows.

The expected values come from the frozen JSON, not from the sheet. No test of the repository checks `spec.required`, `label` or a row's limit against a sheet value.

Each row (sheet line in sidewinder.view.md; status of the shipped value against the sheet and his answer):
- R1 to R3, R7 headers (L54-56, L60): diver, date, location, buddy. Match the sheet. R7 is in REQUIREMENTS.md L101 and Q5 "Yes". Tests: diverName, date, location and buddy are read back (test:88-123, 583-661). The rows themselves are only in the generic loop.
- R4 (L57): V1, number, unit by setting (depth), optional. Matches Q9 a), Q10 "Optional: R4", L37. Tested: units (test:795-871).
- R5 (L58): V2, number, bar, optional. Matches Q7 "bar", Q10 and L37 "PO2 is always in bar". NO TEST looks at it.
- R6 (L59): V3, number, no unit, optional. Matches Q8 a and Q10. NO TEST.
- R8 (L62): tick mandatory. Matches. Tested: maySkip false, and states.
- R9 (L63): tick mandatory, shows {V1}. Matches Q6 "Yes" and Q41 "No (it's optional)". No test checks that R9 shows V1.
- R10 (L64): V5, cellAgeFromInstallation, months, per cell, filled by the application. Matches Q11 "c". Tested: one slot per position, age at the run date (test:304-312, 477-581).
- R11 (L65): fills W1 C1 and C2, tick mandatory. Matches Q12 and Q31. Tested.
- R50 (L66), R36 (L90), R51 (L95): child notes. Parent and text are in the generic loop. R36 is REQUIREMENTS.md L219 "the application shows that sentence". No specific test.
- R13 (L67): V8, %, required. Matches Q10 ("The others are mandatory"). NO TEST.
- R14 (L68): V9, text, required. Matches Q10. NO TEST.
- R15 (L69): tick optional, V10 text required. Matches Q14 a) and Q10. Tested: text saved (test:620-646).
- R16 (L70): tick optional, V11 optional. Matches Q14 a) and Q10. NO TEST.
- R17 (L71): tick optional, V20 text required, label "Mixtures". Matches Q14 b) and Q43 "Yes". NO TEST of the label or of required.
- R18 (L72): V12, h, optional. Matches Q15 "b" and L94 "optional field". NO TEST.
- R19, R21, R25 to R31, R33, R34, R38, R44, R45 (L73, L75, L79-86, L88, L91, L97, L98): tick mandatory, no value. Match the sheet. Only the generic loop looks at them.
- R20 (L74): tick mandatory; V14 battery `sidewinder.B1`, V, optional; limit warning, side low, numberRaises true, 1.25 V. Matches:
  - L102 and L205: "Ticking the box is mandatory and recording the measured voltage is optional";
  - Q17 "Yes a warning (orange)";
  - L127: ">" leaves the number outside.

  Tested: the target is AboutBattery(B1) (test:353-363). The limit number is read from the file and the warning is compared with judgeRun. Its level is NOT asserted.
- R22 (L76): V15, hoursAndMinutes, optional. Matches Q19 a) and Q10. NO TEST. D61 (k) cuts this field from the trip build.
- R23 (L77): V16, %, optional. Matches Q19 b) and Q10. NO TEST.
- R24 (L78): V17, unit by setting (weight), required. Matches Q9 a), Q10 and L37 "weights to pounds (lb)". Tested: only "setting not chosen" (test:806). See item 2.
- R32, R49 (L87, L102): notes. Only the generic loop.
- R35 (L89): negative check, tick mandatory, 60 s maximum, no keep going. Matches REQUIREMENTS.md L219. Tested: its timer equals rowTimerOf, and a run to the end is settled at the length (test:873-950). The 60 s itself is not asserted by R.
- R40 (L92): V18, bar, required. Matches Q9 and L37. Tested: the unit stays bar under Imperial, and the value is saved.
- R41 (L93): V19, bar, required. Matches Q9 and Q10. NO TEST.
- R42 (L94): fills W1 C3 and C4. Matches Q24 and Q31. Tested.
- R37 (L96): positive check, default duration, keep going. Matches L219 and cell-types.GR2 "3" "min". Tested: a stop at half time gives the timedTestStopped warning on the timer. Its level (cell-types.GR11 "critical", L92) is not asserted by R.
- R46 (L99): pre-breathe, tick optional, 5 min minimum, keep going. Matches L93 and KISS S2.10 "for at least 5 minutes". Tested: maySkip true; skipped at completion (closing:214-256).
- R47, R48 (L100, L101): reminders with no tick. Match L100 and Q29 "b". Tested: R47 has no step (test:297). R48 only in the generic loop.
- W1 C1 (view L44): critical when above 13 mV, numberRaises false. Matches L207 "A reading above 13 mV in air is a critical warning"; "exactly 13 mV ... raises nothing". Tested: a reading 1 mV above the file's number gives a critical warning on the C1 slot (test:445-450).
- W1 C2: computed. Matches D64 (a): ComputationNotDone once typed, ComputationMissing when half typed (test:1057-1068).
- W1 C3 (L44): warning when above 60 mV. Matches L207. NO TEST by R.
- W1 C4: computed. Tested as ShownNumber.

Values that NO repository test looks at: V2, V3, V8, V9, V11, V12, V15, V16, V19, V20. No test asserts `spec.required` or `label` for any value.

### (2) Units shown
REQUIREMENTS.md L37: "In the first version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet and weights to pounds (lb). PO2 is always in bar, even for people using imperial units."
- Depth V1 under Imperial: ft, stored in m. Confirmed by test:822-842.
- Depth V1 under Metric: m. Confirmed by test:843-852.
- Pressure V18 under Imperial: bar. Confirmed by test:826-829. V19 and V2 (PO2, bar) are not tested, but they take the same code path (`_unitOf`, line 1429: the unit of the file).
- Any depth or weight while the setting is not chosen: no unit, kept as text, judged missing. Test:805-820. This is not in REQUIREMENTS.md. L37 gives no default, so it agrees with "never a default".
- Weight V17 in kg or lb by the setting, stored in kg with 0.45359237: the code agrees with L37 (`_unitOf` lines 1414-1427; `_toStored`/`_toShown` 905-939). NO TEST under Metric or Imperial, and no fault of the implementer touched the pound. See Should S1.

### (3) Requirements a test names
Script: /tmp/claude-1000/s/999080772659/scratchpad/dc-trip-r/bin/quotes.py. Each quote is found in REQUIREMENTS.md at the same line that docs/step-7/requirements-reading.md gives:
- L37: PLAT-30, PLAT-31.
- L84: FIELD-30.
- L86: FIELD-32, FIELD-33, FIELD-34, FIELD-36.
- L92: FIELD-45.
- L93: FIELD-46.
- L95: FIELD-15.
- L99: FIELD-19.
- L101: FIELD-22.
- L167: CHK-04, CHK-05, CHK-07, CHK-08.
- L168: CHK-09, CHK-21, CHK-22/CHK-23.
- L169: CHK-26.
- L170: CHK-31.
- L173: CHK-12, CHK-33, CHK-35, CHK-36, CHK-37.
- L175: CHK-14.
- L178: CHK-16.
- L179: CHK-19.

What each test says it proves matches what it checks, except:
- FIELD-19 (closing:162-192). It quotes "in air and in oxygen" but asserts only C1 (air) blockers at R11, never C3 (oxygen).
- FIELD-22 (test:583). It shows that location and buddy are saved. That they are optional only follows from the completions of the closing test.
- FIELD-36 is named in the closing test but missing from the implementer's table.

### (4) Cells at the run date
REQUIREMENTS.md L170: "A checklist dated in the past: its millivolts belong to the cells that were installed at that date."

Test runs_repository_test.dart:745-793:
- The cell of position 1 is changed 7 days before the run day.
- A run dated the day before the change points position 1 to `fx.cells.first`, and the value is stored on that cell (`db.CellSubject(fx.cells.first)`, `cellAtWriting.position == 1`).
- A run on the run day points to `fresh`, the id returned by `changeCell`.
- Both expected cells are ids from the fixture or the layer. None is typed as a literal.

Status: confirmed.

### (5) The refusal for a position with no cell
There is no sentence in this commit: no new key in lib/l10n, no text. The repository gives `RefusedCellsAtDate` with each failing position (`RunNoCellAtPosition` or `RunCellsAtPosition` with the cell ids), tested at test:179-249. That is enough for a true sentence. The sentence belongs to the entry points (task E). Status: not checked, absent.

### (6) A record: "at least" and "could not be judged at the closing" (HANDOFF L130)
- The recorded rows are what is shown. Confirmed: the D63 (c) test (closing:426-477) shows that a fresh judgement would differ.
- "At least" in a record:
  - It comes from a fresh `judge(input)` on the frozen copies, paired by place and key (lines 612-645, 1237-1272), not from the recorded row and its frozen limit.
  - It is tested only on invented trial files, after an abort (at_least_test).
  - No shipped limit of a galvanic cell or of the Sidewinder file is undecided. LV8 is a solid state sensor, and the sidewinder.json has 0 "undecided". So it cannot arise on his trip.
  - Status: partly confirmed. See S3.
- `notJudgedAtClosing`:
  - When the record is read, `_warningOfRow` rebuilds that row with no place, so it goes to `unplaced`. When the rules still throw, `RecordUnreadable.recorded` holds it.
  - Nothing is dropped, by reading the code. No test reads a record of such a run: test:952-970 checks only the database row.
  - Status: not tested. See S2.

## Must be corrected
None.

## Should be corrected
- S1. Add a test that V17 is kg under Metric and lb under Imperial, that a weight typed in lb is stored in kg by the factor, and that it is shown back in lb. Today a typo in `_poundInKilograms` would pass every test. The main session should also check the NIST citation of both factors (N1).
- S2. Add a record test for a run aborted with `notJudgedAtClosing`: the row is shown, in `unplaced` or in `RecordUnreadable.recorded`. HANDOFF L130 says it "must be shown".
- S3. "At least" in a record should be told from the recorded row and the frozen copy:
  - D37: a recorded row whose frozen limit, level or tick was open means "at least".
  - Today it comes from a recomputation that reads the cell rows of today (`atClosing.cells`).
  - A row rebuilt by `_warningOfRow` has a different `place` and loses the pairing.
  - No effect on the shipped files today.
- S4. FIELD-19: also assert the C3 (oxygen) blockers, or narrow the claim of the test.

## Remarks
- R1. The REQUIREMENTS.md L170 cut (D1) and the R22 hours-and-minutes cut (D61 (k)) must be said on the screen (tasks E and S).
- R2. Behaviour while the units setting is not chosen:
  - On a fresh install the setting is not chosen, so V17 (required) blocks every completion.
  - A number typed before the setting is chosen stays as text, and is shown as "typing" in a kg or lb field after the setting is chosen, yet judged missing.
  - The run screen must say why (task S).
- R3. When no warning has the same key, the "at least" pairing falls back to every warning of the place. That can mark as "may be higher" a warning that cannot be higher. It errs on the cautious side.
- R4. `notReadable` is shown as `valueMissing`. That case only happens on files the decoder refuses.
- R5. The 60 s, 3 min and 5 min durations and the critical level of a check stopped short (GR11) are not asserted by task R. They rest on the tests of task T and of the rules, which I did not check.
- R6. Generated files are present but not committed: the sheet-to-file comparison is on the copy the implementer generated.
- R7. The plan said "no frozen copy loaded" for the history; `summaries` does load and decode the frozen copies of each run. This is engineering, not domain.

## 4. Scripts
- `python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`: EXIT 0. 11 info lines: check 12 for M1 to M10, all "found in claims of sidewinder", and check 17 [Q9] ("a sentence that this answered question quotes is not in REQUIREMENTS.md"; the old wording of L37).
- `python3 -I /tmp/claude-1000/s/999080772659/scratchpad/dc-trip-r/bin/cmp.py <worktree>`: 48 rows with text, kind and roles ok. The one "MISSING" line is the table header. Exit 0.
- An inline order check of the JSON row ids against the view: `True 48`.
- `python3 -I /tmp/claude-1000/s/999080772659/scratchpad/dc-trip-r/bin/quotes.py <worktree>`: 30 quotes, each at one line equal to the line in the reading. Exit 0.
- Missing scripts: none named by the plan for this check.

## 5. Not checked
- No test was run. A probe with flutter test would have needed a file inside the worktree or a separate package, so I read the tests' expectations instead.
- tools/check.sh was not run, as the brief says.
- The NIST citation could not be checked: no web access.
- The layer's `cellsInstalledAt` on the day of a cell change.
- The level that the rules give to each warning; that belongs to M3.
- The FORMAT.md checks left to a human on the sheet (whole sheet audit): not in scope, since the sheet did not change in this diff.

## 6. Questions for Arnaud
None.

Verdict: merge
