# Gate review of M4: the age of the cells, the warning dates, the reminders and what is stored (reviewer A)

## 1. What I reviewed

- **Commit:** `e6d13c5`, detached, in my own worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_c92ad99c-8ff-1`. `git rev-parse --show-toplevel` gives that path, and `git rev-parse --short HEAD` gives `e6d13c5`.
- **Scratch folder:** `/tmp/claude-1000/s/999080772659/scratchpad/gate-m4-a`. The logs are kept there:
  - `check.log`
  - `probe_screens.log`
  - `probe_reminders.log`
  - `summary.txt` and `summary_r1.txt`
  - `faults/*.log`
  - the probes and fault scripts, in `probes/`
- **Fault copy:** I planted faults in one copy of the checkout, `copy/`, and deleted the whole copy at the end.

## 2. Checks

| Check | Result |
|---|---|
| `git status --short`, before `tools/check.sh` | empty |
| `tools/check.sh`, run once in my worktree | **exit 0**. The unit and widget tests ended with `09:39 +7768 ~1: All tests passed!`. The integration tests on Linux ended with `02:56 +10: All tests passed!`, then `PASS`. |
| `git status --short`, after `tools/check.sh` | empty |
| `python3 -I tools/gate.py M4` | exit 0. Last line: `M4: 32 requirements, 0 not proven`. Each of my 12 requirements is named by a test. |
| Schema version 2 is closed | Since `a22c04c` ("version 2 closed again"), `GIT_OPTIONAL_LOCKS=0 git log --oneline -- lib/data/db/schema.drift` shows no commit. Nothing changed `drift_schemas/` or `test/data/db/kept/*.sqlite` since `a22c04c`. |
| Kept files: one byte of a stored hash changed, in a copy | **`closed_runs_v2.sqlite`** (run 1, first hex digit changed): `migration_test.dart` "CHK-37 the kept file of version 2 … upgrades" fails with `Expected: empty / Actual: [Instance of 'RunHashMismatch']`. |
| | **`closed_runs_v1.sqlite`**: 3 tests fail, in `schema_version_2_test.dart` (2) and `migration_test.dart` (1), each with `RunHashMismatch`. Both files were put back byte for byte (`cmp`). |
| Device line of the gate: `integration_test/cell_notification_test.dart` after a start and after a restart of the device | **Not run (needs a device): for the device-tester.** The only recorded device run (`docs/step-7/trip-device-run.md`) is at `f6c707e`. After it, K7 (d), (e) and (g) changed `plugin_notifications.dart`, `start_up.dart` and `cell_reminders_wiring.dart`, and K12 (e) changed the test itself. So that record does not cover `e6d13c5`: the line must be run on this commit. |

## 3. My 12 requirements

Every sentence below was found word for word with `grep -F` in `REQUIREMENTS.md`.

| Req | Sentence of REQUIREMENTS.md | Tests opened | Verdict | Why |
|---|---|---|---|---|
| CELL-24 | L135 "When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user that the cell is missing its manufacture date," | `test/cells/warning_dates_test.dart` (the info of a missing date), `test/startup/home_cells_test.dart`, `test/reminders/cell_reminders_test.dart` | **proven** | The rules give the info and no warning from the manufacture date; the home box says it; no reminder is sent while the date is missing. Fault F4 is caught. |
| CELL-25 | L135 "and it stays as long as the date is empty." | `warning_dates_test` (3 days, up to 2030), `home_cells_test` (a day far past every limit, then the date typed) | **proven** | The info stays on every day and goes as soon as the date is entered, with no restart. |
| CELL-26 | L135 "It is an info (blue)." | `warning_dates_test` (the level is read from the sentence), `home_cells_test` (`style == colours.info`) | **proven** | F4 is caught. |
| CELL-07b | L139 "They are a configuration option that the user can edit, with 3 limiting factors:" | `test/ui/levels/levels_shipped_test.dart` | **proven as far as M4 can** | The diver edits the number of every decided level, and it applies. The linearity cannot be edited while F14 (a) is open; the test records this as present behaviour. |
| CELL-11c | L146 "The limit is 12 months from the date of installation by default, and it is a configurable setting." | `levels_shipped_test` CELL-11c | **proven** | The shipped value is 12 months. Edited to 10, the date of the rules moves. |
| CHK-19 | L179 "We need to display a warning when the galvanic cells are nearing their end of life. The warning is shown on the home screen, during the checklist and as a notification." | `home_cells_test` (in the four themes), `cell_reminders_shipped_test` "CHK-19 … as a notification", `runs_repository_test` CHK-19 (the checklist part, for M5) | **proven for M4** (home screen and notification) | The first proof that `gates.md` asks of M4 is there. |
| CHK-43 | L179 "It starts 1 month before the limit, which seems sufficient to order new cells:" | `warning_dates_test`, `home_cells_test`, `cell_reminders_shipped_test` | **proven** | F1 (30 days) is caught by 6 tests of the gate file. |
| CHK-44 | L179 "an info (blue) during that month, then a warning (orange) at the limit." | `warning_dates_test` (the levels are read from the sentence), `home_cells_test` (the colours) | **proven** | F3, F5 and O2 are caught. |
| CHK-45 | L179 "It applies to the three age limits (installation, manufacture, solid state)." | `warning_dates_test` CHK-45, `home_cells_test` CHK-45, `cell_reminders_shipped_test` | **proven** | Each limit is dated and shown. The manufacture limit of a solid state sensor is left open by Q2 of the sheet, and the tests record that as present behaviour. |
| CHK-46 | L179 "The notification is sent once per cell and per limit, when the month before the limit starts." | `cell_reminders_test`, `cell_reminders_shipped_test`, `cell_reminder_plan_test` | **proven on the fake phone** | R1, R2a and R2b are caught. On a device it is the gate's device line, not run by me. |
| PLAT-30 | L37 "In the first version every pressure is typed and shown in bar, also in Imperial" | `test/data/repositories/runs_repository_test.dart` | **proven, repository part** | One pressure (R40/V18) keeps `bar` under Imperial (see finding 2). |
| PLAT-31 | L37 "the Imperial setting only changes depths to feet and weights to pounds (lb)." | `runs_repository_test`, `runs_repository_round_test` | **proven, repository part** | Depth (exact foot) and weight (the pound of D65 (a)) are stored and shown back. "Only" holds by construction: `UnitBySetting` has two members, depth and weight. |

D44 (ae) left it to this review whether these tests prove PLAT-30 and PLAT-31 for M4. My answer is yes, for the repository part: no screen of M4 shows a pressure.

**"Requirements that two milestones must prove" (`gates.md`):**
- **CHK-19:** its first proof in M4 is there (home screen and notification).
- **CHK-31:** its first proof exists, in `runs_repository_test` CHK-31 (fault F7 is caught there). `warning_dates_test`, group "a run dated in the past", holds the warning dates of a past run, but as present behaviour, not decided (question R4), naming no requirement.
- **CHK-32:** no test names it anywhere (see finding 1).

## 4. Faults planted, one at a time, in the copy

| # | Fault (file) | Test that failed, and what it printed |
|---|---|---|
| F1 | The month before is 30 days, not a calendar month (`cell_age.dart`, both functions) | `warning_dates_test`, 6 tests, e.g. "CHK-43 … the age from installation": `Expected: (cellAgeNearing, info) / Actual: <null>` |
| F2a | The manufacture limit counted from the installation date | `warning_dates_test`, 3 tests ("the age from manufacture", "without day", CHK-45): `Expected (cellAgeNearing, info) / Actual null` |
| F2b | The installation limit counted from the manufacture date | `warning_dates_test`, 4 tests: `Expected: null / Actual: (cellAge, warning)` |
| F3 | "At the limit" one day late | `warning_dates_test`, 5 tests: `Expected (cellAge, warning) / Actual (cellAgeNearing, info)` |
| F4 | The info of a missing manufacture date not given | `warning_dates_test` "CELL-24 … CELL-25 … CELL-26" and the Q2/Q4 test: `Expected [info] / Actual []` |
| F5 | LV1 level warning changed to critical, in a copy of the generated `assets/checklists/cell-types.json` | `warning_dates_test` "CHK-43 … the age from installation": `Expected (cellAge, warning) / Actual (cellAge, critical)` |
| F6 | The date of a past run ignored (`judge_run.dart` judges at `DateTime.now()`) | `warning_dates_test`: the L179 test (`judgeRun`) and both "a run dated in the past (R4)" tests: `Expected [(cellAgeNearing, info)] / Actual [(cellAge, warning)]` |
| F7 | A cell removed before the date of the run is still installed at that date (`cellsInstalledAt`) | Not caught by the gate file. Caught by `runs_repository_test` CHK-31: `Expected RefusedCellsAtDate[[RunCellAtPosition[1,4]]] / Actual …RunCellsAtPosition[1,[1,4]]` |
| F8 | A hardware option that conditions an age limit is ignored | Not caught by the gate file (no shipped age level depends on hardware). Caught by 8 tests: `r07_cell_age_test` R7.41, `r13_age_dates_test` R13.15 and R13.16, `table_sync_test`, `cell_reminders_open_parts_test`, e.g. `Expected ['nj …Q55'] / Actual ['critical/cellAge/…LV21']` |
| R1 | Reminder scheduled at the limit, not on the first day of the month before (`cell_reminder_plan.dart`) | 83 tests, among them `cell_reminders_test` CHK-46 and `cell_reminders_shipped_test` CHK-43/45/46: `Expected ['c1 LV21 2024-11-01 scheduled'] / Actual ['c1 LV21 2025-01-01 scheduled']` |
| R2a | Scheduled twice for one cell and limit | 20 tests, e.g. `cell_reminders_test` CHK-46 "once per cell and per limit": `Expected <1> / Actual <2>` |
| R2b | Shown again for a cell and limit already shown on an earlier day | 3 tests of `cell_reminder_plan_test` and `cell_reminders_test`: `Expected ['mark 5'] / Actual ['mark 5', 'show LV21 2024-11-01']` |
| R3 | Not cancelled when the cell is removed or changed (`cell_reminders.dart`) | `cell_reminders_test` "a cell changed" and "a removal date": `Expected empty / Actual [1]` |
| R4 | A level not decided (GR5 absent) schedules a reminder | `cell_reminder_plan_test` and `cell_reminders_open_parts_test` "GR5 absent (R13.31)": `Expected empty / Actual ['show LV21 2024-11-01']` |
| O1 | GR6 ignored: a month with no day counts from the 1st, not the 28th | `warning_dates_test` "without day", plus 10 more (R7.11, R7.12, R13.3, R13.5, `data_drives_warning_test` GR6, `cells_dates_on_data_test` CELL-23) |
| O2 | GR5 ignored: the month before is a warning, not an info | `warning_dates_test`, 5 tests; 21 in the wide run (R7.59, `data_drives_warning_test` GR5, `cell_reminders_shipped_test` CHK-19, …) |
| O3 | A reminder still sent past the limit | 8 tests, e.g. `cell_reminders_test` "past the limit, nothing is sent", `cell_reminders_shipped_test` "on the limit day …": `Expected empty / Actual ['show LV21 …']` |
| O4 | An archived unit keeps its reminders | `cell_reminders_test` "a unit archived …": `Expected empty / Actual [Instance of 'ScheduledNotification']` |
| O5 | D35 broken: a day missing in its month goes to the 1st, not the last day (`calendar.dart`) | `warning_dates_test`, 3 tests; 90 in the wide run |
| O6 | A limit in years counted as months (the solid state 5 years) | `warning_dates_test`, 2 tests (solid state, CHK-45); 174 in the wide run |
| K1, K2 | One byte of a stored hash, in a copy of `closed_runs_v2` and of `closed_runs_v1` | See section 2: `RunHashMismatch` |

No fault survived the tests. The gate file itself catches F1 to F6, O1, O2, O5 and O6. F7 (which cells are in a past run) and F8 (no shipped age limit depends on hardware) are caught only outside it, by the CHK-31 test (`runs_repository_test.dart`) and by the R7 and R13 rule tests.

## 5. Probes

**The screens** (`probe_screens.log`): a real database seeded with the shipped files, seven units of one cell each. The home screen was read on 9 days, and the screen of each cell on 2026-06-14. Two galvanic cells are given as examples: G1, installed 2025-06-15 and made 2025-01 (no day), and G2, which has no manufacture date.

- **Before the month (2026-05-14):** no age line.
- **The month before the installation limit (2026-05-15 to 2026-06-14):** "Info: Nearing its end of life: on 2026-06-15 it reaches 12 months from its installation."
- **The limit (2026-06-15) and after:** "Warning: Age limit reached: 12 months from its installation."
- **Manufacture date:** 2025-01 with no day counts from the 28th, so the limit is 2026-07-28. Its info starts on 2026-06-28 (none on 2026-06-27), and it becomes a warning on 2026-07-28.
- **No manufacture date (G2):** "Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown." on every day.
- **No installation date:** "Info: Its installation date is missing."
- **Solid state sensor installed 2021-06-15:** info from 2026-05-15, then "Warning: Age limit reached: 5 years …" on 2026-06-15.
- **Screen of a cell:** it lists the same days, for example "Info from 2026-05-15 / Warning from 2026-06-15". For the manufacture limit of a solid state sensor it says "Not decided yet (question cell-types.Q2)".

Each line matches L135, L146, L147, L151 and L179, and the levels of `docs/content/cell-types.md` (LV1, LV2, LV7, GR4 "1 months", GR5 "info", GR6 "28", GR7 "info", GR12 "info"). No line says more, less or something else.

**The reminders** (`probe_reminders.log`, on the fake phone, with the shipped file):
- **First start:** 3 reminders, one per cell and limit, at 09:00 on the first day of each month before (2024-12-31, 2025-01-28, 2025-01-28).
- **Second start, and a restart:** the same 3 keys; nothing doubled.
- **Installation date corrected:** the old reminder is cancelled and the new day scheduled under a new key.
- **Manufacture date emptied:** its reminder is cancelled.
- **Cell changed:** the old reminders are cancelled and the new cell gets its own.
- **Unit archived:** everything is cancelled. Taken out of the archive, the reminders are scheduled again.
- **Alarm fired:** recorded as shown, and not repeated.
- **First start inside a month:** shown at once, once.
- **Permission refused:** nothing is scheduled and the report says 3 reminders are waiting. Once the permission is given, all 3 are scheduled.
- **First start after every limit:** nothing.

## 6. Findings

### Stops the gate

None in the code, tests and stored data of my part. The device line is not run, and the recorded run does not cover this commit (section 2). The gate needs that line done on `e6d13c5` by the device-tester (D99) before M4 goes into `tools/gates-done.txt`.

### Does not stop the gate

1. **The CHK-31 and CHK-32 row of `docs/step-7/gates.md` (line 46) says something the tree does not hold.** It gives M4 their first proof: "the warning dates of a past run".
   - CHK-32 ("If no cell is recorded for that date, the value is recorded and the cells are created on demand") is named by no test (`grep -rn CHK-32 test integration_test`: nothing). D41 (a), D86 and the "Kept for later" of the M4 README move it to M5.
   - The past-run tests of `warning_dates_test` name no requirement, because R4 is open.
   - A diver sees nothing wrong today.
   - **Correction:** in the same commit that marks M4 done, change that row:
     - CHK-31, first proof: `runs_repository_test` "CHK-31" and `warning_dates_test` "a run dated in the past" (present behaviour, R4);
     - CHK-32: both proofs move to M5 (D41 (a)), and the M5 reviewer must find them.
2. **PLAT-30 is proven on one pressure out of three.**
   - `runs_repository_test.dart:795` checks that one value (R40/V18) keeps `RunUnitOfFile(bar)` under Imperial. The shipped `sidewinder.json` has 3 values in `bar`, and no widget test shows "bar" on the run screen under Imperial.
   - By construction nothing else can change (`UnitBySetting` = depth, weight), so a diver sees nothing wrong.
   - **Correction:** a repository test that loops over every value whose unit is `bar` in every shipped file under Imperial, and one widget assertion on the run screen.

## 7. Requirements without a test, and gaps of the trace

- **Requirements without a test:** none among my 12. Outside my list, CHK-32 (an M5 requirement) is named by no test (finding 1).
- **Gaps of `requirements-trace.md` section 4 that touch M4:**
  - **G16, "which date drives the cell-age warnings of a checklist entered for a past date": still open, as R4 of `questions-for-arnaud.md`.** The "run in the past" part of the gate line rests on recorded present behaviour (judged at the run's own date); fault F6 shows that this behaviour is held by tests.
  - **G36:** partly open, as R8 (the cell on the day of a change). It is for M5.
  - **Solid state sensors and the manufacture date:** whether they have a limit from it, and the missing-date info for them, are still open as Q2 and Q4 of `cell-types.md`. The screens say "not decided" or record present behaviour.
  - **G21, G22, G23, G31:** now answered by L135, L179, L151 and L37.

## 8. What I did not review

- The device line, and anything on a phone (TalkBack, font sizes).
- The other 20 requirements of M4 (settings, units, cell forms, the editor of the levels beyond CELL-07b and CELL-11c): they are the other reviewer's part.
- The texts in fr, de, es and pl.
- Whether each value of `docs/content/cell-types.md` matches its sources one by one: that is the domain-checker's work. I only compared the sheet's levels with the sentences quoted above.

## Questions for Arnaud

None new. R4 (`docs/step-7/questions-for-arnaud.md`, the age of a cell in a past checklist) is still open. The "run in the past" tests will have to follow his answer.

The gate of M4 is met for my part. The device line of the gate (`integration_test/cell_notification_test.dart`, after a start and after a restart) remains for the device-tester, on `e6d13c5`: the record of `f6c707e` predates changes to what it tests.
