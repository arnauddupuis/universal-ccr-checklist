# His answers of 2026-12-25 (FU1 to FU11, W13 to W38): the map of the code

2026-12-25. One read-only planning agent, started by the main session with the Agent tool, reading the main checkout at `63275db`. No file changed. The report as the agent gave it. Paths are relative to the repository. Gates run: M5 27 requirements, 1 not proven (CHK-32); M7 35, 1 (CHK-47); M6 11, 0. The narrow readings of the answers are in [check-of-the-readings.md](check-of-the-readings.md): where the two differ on what an answer settles, the check of the readings wins.

No answer needs a schema version (the schema is at version 2, `lib/data/db/app_database.dart` L75; a change would be version 3) and none needs a new field of the checklist file format.

## The eleven answers

**FU1 (yes: the installation date is typed). CHK-32.**

1. Today no cell is created. A start or a date change is refused unless each position holds exactly one cell at the date: `lib/data/repositories/database_runs_repository.dart` L349-356 and L417-424 (`RefusedCellsAtDate`, D61 (a)). Screens: `lib/ui/home/home_screen.dart` L759-784, `lib/ui/run/run_rows.dart` L857-878. Texts: `runStartRefusedCells`, `worksheetNoCell`, `runCellNone` (`lib/l10n/app_en.arb` L177, L2283, L3161). The layer refuses cell writes while a run is in progress (`lib/data/db/drift_local_database.dart` L2154-2206). Pinned by `test/data/repositories/runs_repository_test.dart`, `test/ui/units/unit_start_test.dart`, `test/data/db/units_cells_settings_test.dart` L755 and L776 ("not decided (R2)").
2. Build:
   - one transaction that creates the cell and changes the date (or starts): `lib/data/db/local_database.dart`, `drift_local_database.dart`, `runs_repository.dart`, `database_runs_repository.dart`, `test/support/fake_runs_repository.dart`;
   - the refusal becomes an offer that opens the cell form pre-filled from the installed cell (`lib/ui/cells/cell_form_*`, `run_rows.dart`, `run_row_parts.dart`, `lib/ui/run/parts/worksheet_part.dart`, `home_screen.dart`);
   - the three texts change and new ones are drafts.
   - `NewCell` has no removal date (`local_database.dart` L863-871) and a second installed cell at a position is refused, so the created cell needs a removal date in the same transaction.
3. L: layer, repository, three screens, texts, and the two proofs that `docs/step-7/gates.md` L47 asks.
4. Blocked on one point: the removal date (question 1).
5. Seen.

**FU2 (a: the age on the date written on the checklist).**

1. Already so: `lib/rules/judge_run.dart` L1258 (`input.date`), `lib/data/repositories/run_closer.dart` L362-373 and L404. Tests: `test/cells/warning_dates_test.dart` L707 and L728, named "present behaviour, not decided (R4)".
2. No `lib` change. The two tests become decided; `docs/step-7/rules.md` R7; a test that the abort judges at the date of the run (kept in D118 (c)).
3. S. 4. Nothing. 5. Not seen.

**FU3 (warning).**

1. A unit with some cells entered shows a neutral line per empty position: `lib/widgets/cell_age/unit_positions.dart` L160, `lib/ui/units/unit_screen.dart` L461. Only "none entered" is critical (`lib/widgets/cell_age/unit_cell_notices.dart` L76-98). Tests: `test/ui/units/cells_not_entered_test.dart` L195, `test/ui/units/unit_screen_test.dart` L213, `test/startup/home_cells_test.dart` L635 ("FU3 is open").
2. Build: those three `lib` files and three tests; one new text (a draft; ARB in five languages, a block on `docs/content/app-texts.md`).
3. S to M (two screens, screen reader lines). 4. Nothing. 5. Seen.

**FU4 (0 accepted with a warning; no largest age; equal numbers not allowed).**

1. The editor refuses a sign, too many digits, decimals for months or years, and levels strictly out of order: `lib/data/repositories/level_editor.dart` L321-345, `lib/data/seeding/frozen_copies.dart` L293-304 (`compared > 0`, strict). Equal numbers and 0 pass with nothing said (`test/data/repositories/level_order_test.dart` L241). Messages: `lib/ui/levels/level_dialog.dart` L132-146.
2. Build:
   - (3) the comparison of `frozen_copies.dart` becomes non-strict; `level_editor.dart` and `diver_refusal.dart` L111-116 follow; `level_order_test.dart` L241 is rewritten;
   - (1)(2) a warning for 0 in `level_dialog.dart` and `lib/ui/levels/levels_screen.dart`, with a new draft text; no upper bound is added.
3. M: the set-aside logic also runs at each start of a run.
4. Question 4 for the equal numbers; the 0 part is not blocked.
5. Seen.

**FU5 (b: red).**

1. A Sidewinder unit can hold a solid state sensor: every type is offered (`lib/data/repositories/units_repository.dart` L696-706) with the orange warning of R9 (`solid_state_support.dart` L37). Below 9 mV in air nothing is raised for it: column C1 has only "critical when above 13 mV" (`docs/content/sidewinder.md` L116-130), and LV5 is galvanic only (`docs/content/cell-types.md` L64). Exactly 0 mV is critical by GR13 (L240). The oxygen side of R12 (warning below 35 mV, column C3 L141-153) is not built either.
2. Build: content only. A content-drafter adds the low limits on C1 and C3; the Sidewinder file is generated again; `test/rules/shipped_files_run_test.dart`. No `lib` change.
   - `ANSWER GENERAL FU5` does not pass the sheet tool today: `tools/content/sheet.py` L82 takes one letter then digits, and L678 wants `**label.`; the file writes `**FU5 (after R12).`. The main session must choose how a follow-up is cited before any content round on FU5 or FU6.
   - A column limit applies to every cell. For a galvanic cell below 9 mV the record would then name the column limit in place of LV5 (`rules.md` R3, rule 3: the checklist's limit first at equal level).
3. S plus the tool point. 4. Question 2. 5. Seen only with a solid state sensor on a Sidewinder.

**FU6 ((a) each cell type; (b) no warning from the manufacture date).**

1. The 75% lives once, in part WP4 (`cell-types.md` L142). LV9 is "Cell type: all, Limit: WP4, Questions: Q1" (L96-101). The editor shows it and never edits it (`level_editor.dart` L132-136, L246). The rules judge WP4's own limit for every cell (`judge_run.dart` L927-931). LV8 is "? (Q2)" (L90): nothing is dated for it (`warning_dates_test.dart` L413). The info of a missing manufacture date is still shown for a solid state sensor (L584, "not decided (Q4)").
2. Build (a):
   - sheet: LV9 per type and a new LV10, Q1 closed; `docs/content/FORMAT.md` L763 says the limit is written once, in the part;
   - `level_editor.dart` and `lib/ui/levels/*` (editable);
   - `judge_run.dart` L915-940: an edited level of the cell's type must replace WP4's limit, or an edit to a lower number has no effect; `rules.md` R8;
   - tests: `test/ui/levels/levels_shipped_test.dart` L196 and L400, `test/rules/r08_linearity_test.dart`.
   - The format already takes a bound on a linearity level (`docs/step-7/checklist-format.md` L452).

   Build (b): LV8 leaves the sheet and Q2 closes. The tests that use LV8 as their undecided level need invented fixtures: `warning_dates_test.dart` L413, `test/reminders/cell_reminders_open_parts_test.dart` L263, `cell_reminders_shipped_test.dart` L280.
3. (a) L: sheet, format document, editor, rules. (b) S.
4. (a) nothing. Q4 of the sheet stays open (question 3).
5. Seen: the levels screen; the cell screen in draft mode.

**FU7 (yes).**

1. Only an abort with no value about any cell stores the age warnings: the guard of `run_closer.dart` L307 returns nothing as soon as one reading exists. Pinned by `test/data/repositories/r16_abort_age_test.dart` L561 and L1105.
2. Build: `cellAgesAtAbort` gives an empty age value for each position whose cell has no value of the run; `warningsAtAbort` L229-255 keeps its filter on `ageCauses`; the two tests are rewritten.
3. M: the closing; the hash verified after reopening. 4. Nothing (question 5 is beside it).
5. Seen in the record. Side effect of D118 (c), now for more cells: such a cell can no longer be deleted nor have its type or position corrected.

**FU8 (a). CHK-47.**

1. Every run is written `origin: app` (`database_runs_repository.dart` L364). The words `typed` and `scanned` exist in the schema (`lib/data/db/schema.drift` L290); nothing writes them. The origin is not frozen on a run in progress (trigger L582-592) and is in the hash of a closed run (`docs/step-7/database.md` L229). The two lines are shown for every completed run: `lib/ui/run_closing/completed_screen.dart` L124 and L177-187, `confirmation_screen.dart` L283. A past checklist exists only as a run whose date was changed (`saveDateTime`, L406-426).
2. Build: `saveRunDateTime` (`drift_local_database.dart` L937) also writes `typed` when the date moves to an earlier day; `RunHead` (`run_view.dart` L116) carries it; the two screens hide the lines; the fake; `test/completion/outcomes_test.dart` and a screen test that names CHK-47.
3. M. 4. Nothing for his answer; questions 6 and 7 are beside it.
5. Seen.

**FU9 (yes: cut, no message).**

1. Extra decimals are refused: `lib/core/numbers/typed_decimal_parser.dart` L183-186. The run field keeps the text, shows `runTooManyDecimals` (ARB L3439) and counts the value as missing: `lib/ui/run/run_fields.dart` L366-384. Tests: `test/core/numbers/typed_decimal_parser_test.dart`, `test/ui/run/run_fields_round_test.dart` L249-330.
2. Build: the parser or the run field cuts and stores the cut number; the field shows the stored number; `runTooManyDecimals` leaves the five ARB files and its block (`app-texts.md` L3948); `python3 -I tools/gate.py M0` must stay green (`test/core/numbers/research_cases_test.dart`). The level dialog (`level_dialog.dart` L140) is not named by FU9: unchanged.
3. S to M. 4. Nothing. 5. Seen.

**FU10 (b, as today).**

1. `database_runs_repository.dart` L604-609 (`CompletionNotJudged`), `confirmation_screen.dart` L235; texts TX401, TX609, TX610 (ARB L2709, L3717, L3721). Tests: `test/data/repositories/runs_repository_closing_test.dart` L324, `test/ui/run_closing/confirmation_test.dart` L176 and L726, `test/ui/run/run_screen_test.dart` L682.
2. Nothing changes. A decision records it; REQUIREMENTS.md L174 ("still never blocks") needs a proposed sentence for his yes.
3. S (documents). 4. Nothing. 5. Not seen.

**FU11 (b).**

1. The abort dialog asks nothing about timers (the "A timer is running" dialog is for the completion only, `complete_button.dart` L138). It calls `beforeClosing` (`lib/ui/run/run_join.dart` L201-232), which writes the time held of each running timer as ordinary saves, then `abort` (`abort_dialog.dart` L254). At the abort the rules see a time held below the duration and raise `timedTestStopped` (`judge_run.dart` L378-400; `warningsAtAbort`, `run_closer.dart` L229). The record shows only recorded warnings (`database_runs_repository.dart` L756-761).
2. Build: `beforeClosing` returns the steps it stopped; `abort` takes them (`runs_repository.dart`, `database_runs_repository.dart` L618, `run_closer.dart`, the fake); `warningsAtAbort` drops `timedTestStopped` for those steps. The time held is already stored (`answers.held_ms`). `rules.md` R11 and 2.8; tests `test/data/repositories/closing_record_test.dart`, `test/ui/run_closing/abort_cancel_test.dart`.
   - The stored record: one warning row fewer in a new aborted run. No column, no change of the hash form; closed runs are untouched.
   - Nothing stores "stopped by an abort". If an abort fails after the timers are stopped and the diver leaves the dialog, a later abort records the warning. The dialog can remember the steps across its own touches only.
3. M (it touches the closing path of the rounds K20 to K21b). 4. Nothing. 5. Seen in the record.

## The rounds

- **A. W13 to W38: a documenter, alone and first.** T4 added no line (`T4_SPEC`: "no line added or removed"), because tests fail on a shifted line.
  - 213 quotes of the form `L<n>: "…"` in `test/` are checked against line n (`test/rules/support/trial.dart` L854-866, `test/timers/support/timer_fixtures.dart` L81).
  - "REQUIREMENTS.md, line n" appears 212 times in 71 test files, 73 times in 47 `lib` files and 187 times in `app_en.arb`; those are comments and descriptions, not checked.
  - So each sentence goes on an existing line. The main session chooses the place first for those with none (W19, W21, W26, W27, W28, W31, W32, W33, W38).
  - W22 replaces a sentence that 13 `Origin: REQ` lines of `app-texts.md` quote (L984 to L5261), plus `lib/startup/timer_alerts_wiring.dart` L118: they follow in the same commit.
  - Each new row of `docs/step-7/requirements-reading.json` placed under M0, M2, M3 or M4 (`tools/gates-done.txt`) needs a test that names it in the same commit.
  - The same documenter writes, in a file only, the sentences proposed from FU1 to FU11.
- **B. FU8 (CHK-47), FU2 (test names), FU10 (record).** M.
- **C. FU3 and FU4.** M.
- **D. FU9.** S.
- **E. FU7 and FU11**, the record of an abort. M.
- **F. FU1 (CHK-32).** L, after his line on question 1.
- **G. Content: FU6 (b), then FU6 (a), FU5 with the oxygen side of R12.** A content-drafter, an implementer, a domain-checker; after the choice on how a follow-up is cited.
- Then the gate reviews of M5 to M7, and one package with one device run for everything seen.

Order and what can run together:

- A first. Then B, C and D together.
- E after B: both write `runs_repository.dart`, `database_runs_repository.dart` and `test/support/fake_runs_repository.dart`.
- F after E: the same three files, plus `drift_local_database.dart` and `saveDateTime` shared with B, and `run_fields.dart` shared with D.
- G's `lib` part after C: `level_editor.dart`, `lib/ui/levels/*`.
- `warning_dates_test.dart` is shared by B and G.
- Every round that adds a text shares the five `lib/l10n/app_*.arb`, the generated `app_localizations*.dart`, `app-texts.md` and `tools/content/tests/app_texts_keys_without_block.txt`: merge those one after the other.
- The handoff puts FU1 before FU8. FU8 is unblocked and smaller, and FU1 waits for one line: I would build FU8 first.

## What is already built

- FU2: the code already judges at the date of the checklist.
- FU10: the block is in place.
- FU1 to FU9 otherwise each change something.
- W13 to W38: his yes changes no code.

## Questions for Arnaud

1. **FU1.** A cell created for a past checklist was taken out later. Is its removal date typed by you too, or is it the day the next cell at that position was installed?
2. **FU5 and W30.** You wrote that the Sidewinder does not support solid state cells and that the app does not support such modifications. W30, your yes, says a solid state sensor is offered on a unit that is not a Symbios, with an orange warning. On a Sidewinder: a) still offered with that warning, as today; b) not offered.
3. **Q4 of the cell types sheet (still empty).** A solid state sensor has no warning from its manufacture date (FU6 b). Is the blue info "manufacture date missing" still shown for it? Yes or no.
4. **FU4.** A number that makes two levels equal: a) refused, as numbers out of order are today; b) accepted with a warning, as 0.
5. **FU7.** For a cell with no reading in an aborted checklist: does the record also carry the info of a missing installation or manufacture date? Yes or no.
6. **FU8.** You change the date to an earlier day, then back to the day you started. Is it still a past checklist typed by hand? Yes or no.
7. **FU8.** After a past checklist typed by hand is validated, are the reminder lists that follow a checklist still shown? Yes or no.

## Risks

- **FU2.** His R4 "yes it does" must not be read as "the day it is typed": no sentence from the example of R4.
- **FU3.** "warning" is the level for the unit with some cells entered only: nothing in a run, no notification, the critical of "none entered" unchanged.
- **FU4.** (1) covers the bad numbers of (2), which is 0. A wide reading would undo the refusal of R11 (b). No largest age, and no bound for the percentage once the 75% is editable (not asked). Package `0a799b3` accepts equal numbers: after the build such an edit on a phone is set aside at the next start.
- **FU5.** His parenthesis decides nothing: removing the solid state sensor from a Sidewinder is not said (question 2). The low limit would also change what a galvanic record names.
- **FU6.** "it should be 5 years to remain consistent" is not a level from the manufacture date. (b) does not answer Q4.
- **FU7.** Age causes only; only cells with no reading.
- **FU8.** A run left overnight with its date untouched is not a past checklist. Scanned sheets are M9. The reminder lists sit in the same widget as the two lines (`completed_screen.dart` L187): hiding the widget would hide them without his word.
- **FU9.** Run fields only. A space or a unit is still refused (W27). A field that takes fewer than 2 decimals is not in his example (none ships).
- **FU11.** Only a timer that the abort stopped. A timer the diver stopped himself before aborting keeps its warning, and a completion keeps its dialog and its warning. REQUIREMENTS.md L92 then needs a sentence for his yes.

### Critical files

- lib/data/repositories/database_runs_repository.dart
- lib/data/repositories/run_closer.dart
- lib/data/db/drift_local_database.dart
- lib/data/repositories/level_editor.dart
- docs/content/cell-types.md
