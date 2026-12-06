# Milestone M2, second wave, part b: reports, reviews and what was done with each finding

Kept by the main session on 2026-12-06. Two branches: the database leftovers followed, in the same worktree, by the seeding, the frozen copies, the start-up and the home screen (commit `634a204` when reviewed); and the generator leftovers (commit `272f7b6` when reviewed). The brief is `tools/workflows/m2-data-layer-wave-2b.js`, with decision D30.

| File | What it is |
|---|---|
| [report-database-leftovers.md](report-database-leftovers.md) | The implementer's report: N1 to N5 and N7 of the last database review |
| [report-seeding-and-start-up.md](report-seeding-and-start-up.md) | The implementer's report: seeding, frozen copies, repository, start-up, home screen, device test file, schema version 1 closed |
| [report-generator-leftovers.md](report-generator-leftovers.md) | The implementer's report: four points |
| [review-seeding.md](review-seeding.md) | Reviewer: every seeded value compared with the generated files (no difference); the closed run decoded after every change; the rules of the seeding |
| [review-start-up.md](review-start-up.md) | Reviewer: the real data of this machine untouched by the tests; the failure cases; the disclaimer; the home screen; the five translations of the draft notice |
| [review-database.md](review-database.md) | Reviewer: the leftovers closed; the SQL attacks on the final schema; the hash; the kept file; the opener |
| [review-generator-leftovers.md](review-generator-leftovers.md) | Reviewer: the four points closed; two older places where the checker and the generator read a number differently |

The labels are those of each review.

## Sent to the correction round

Schema version 1 closes with this part (decision D30), so everything that touches the schema or the kept file goes now:

- **Database review:** M1 (the kept file holds every stored word of version 1), S1 (no cache of prepared statements, so a damaged text never leaves the layer locked), S2 and S3 with the seeding review's S1 and S2 (a run starts only with copies that decode, never on a retired list; a unit is never added to a retired model; a level is edited only in its own unit and never when it points to a part), S4 with the start-up review's 2 (the file carries an application identifier of ours and its schema is compared with the kept one before anything is written), S5 (a recorded warning can hold a tolerance: its distance, in the table and in the hash), R1 (no empty name or unit), R3 (the cell types protected like the units, and no delete in cascade of the levels).
- **Seeding review:** S1, S2, S3 (a read of the levels that apply now), R1, R2, R4.
- **Start-up review:** 1 (the draft notice unless the model, the cell types and the application texts are all sealed), 2, 3 (a locked file or a folder that cannot be written is not "not a database"), 5 (a widget test on the real shipped content), 6 (the English notice pinned to TX8 of the shipped texts), R4 (French typography; the note on the three machine-translated languages), R8.
- **Generator leftovers review:** 1 (the number of a question is kept as written), 2 (one sentence and a test: check 35 compares the numbers of cells as written), 3 (a test that ties every number of a limit, a level, a duration and a general rule of each real sheet to the generated file, read from the lines of the sheet and not through the generator).

## The correction round, its review, and the second small round

| File | What it is |
|---|---|
| [correction-report-seeding-and-start-up.md](correction-report-seeding-and-start-up.md) | The implementer's report (commit `faa7d78`): the last change of schema version 1, the kept file written once more |
| [correction-report-generator.md](correction-report-generator.md) | The implementer's report (commit `a8208a4`) |
| [correction-review-database-and-seeding.md](correction-review-database-and-seeding.md) | Reviewer: every finding closed; the kept file holds every stored word; 162 SQL attacks in each of four modes change no closed run; verdict "merge"; B1 to B3 before the gate |
| [correction-review-start-up.md](correction-review-start-up.md) | Reviewer: every finding closed; the real data of this machine untouched; verdict "merge"; A to D before the gate |
| [correction-review-generator.md](correction-review-generator.md) | Reviewer: 79 one-line faults of the generator all caught by the new test; verdict "correct first", two points |

Sent to the second small round (no change of the schema, of the hash form or of the kept file):

- **Database and seeding:** B1 (a level cannot be edited to a number that the format cannot write, and the copies report their own failures as their typed error), B2 (an edit of a level applies only at the place it was made for), B3 (two tests named CHK-37 without proving it), R-a (an emptied name, location or buddy is stored as nothing), R-c.
- **Start-up:** A (the check of the file runs on a read-only connection, so a refused file keeps its `-wal`), B (a test that the application's own file is accepted after a tool ran ANALYZE or VACUUM on it), C, D.
- **Generator:** 1, decided by the main session as the reviewer recommends: the format keeps one spelling for an identifier, and the generator refuses every identifier written with a zero in front, with its line; 2 (the test that ties a real sheet to its file also compares what a level judges: its cell type and its quantity, the role of a default, the kind of a cell type).

The second small round and its review:

| File | What it is |
|---|---|
| [correction-2-report-seeding-and-start-up.md](correction-2-report-seeding-and-start-up.md) | The implementer's report (commit `3f65ada`): no change of the schema, of the hash form or of the kept file |
| [correction-2-report-generator.md](correction-2-report-generator.md) | The implementer's report (commit `822c74b`) |
| [correction-2-review-seeding-and-start-up.md](correction-2-review-seeding-and-start-up.md) | Reviewer: every point closed; no committed row lost and no data file deleted in any case tried; verdict "merge"; eight points that do not block |
| [correction-2-review-generator.md](correction-2-review-generator.md) | Reviewer: every point closed; no false refusal of a legitimate line; verdict "merge"; two points that do not block |

Both branches were merged into `main` on 2026-12-06 (`a560c73`, the generator; `11a727f`, the seeding and the start-up), with `tools/check.sh` at exit 0 after each merge. Schema version 1 is closed since `11a727f`.

Sent to one last small task before the gate of M2 (from the last two reviews): the helper files that the read-only check created are deleted only when the file is refused (point 1); the fallback for a `-wal` whose index cannot be rebuilt becomes a failure, or gets a test (2); the sentence of `DatabaseFileRefusedException` (4); a test of an edit shipped with an undecided cell type (5); one word of database.md (7); the example `R0` of checklist-format.md (generator 2).

## Decided by the main session

- **Decision D31:** within format version 1 the decoder may only accept more (database review S6, seeding review S4, and the implementer's own remark).

## Kept for later

- **M3, and it matters:** nothing mechanical ties a number of a sheet to the sentence of REQUIREMENTS.md that the row quotes: a reviewer changed a level from 10 to 11 on a copy of the cell types sheet and `sheet.py check` passed. Today only a `domain-checker` compares them. The gate of M3 asks for a test that asserts each shipped level against its requirement: it must read the number from the quoted sentence, not from the sheet.
- **FORMAT.md and `tools/content/sheet.py` (main session):** check 4 should refuse an identifier written with a zero in front, so that the checker and the generator agree (correction review of the generator).
- **M5:** the test that only `RunStarter` starts a run can be bypassed by a tear-off (correction review of the database, R-b).
- **Before the first build goes to a tester:** a kept folder of generated files that every later decoder must read; a check that a list never changes its kind without a new version (seeding review S4, S5).
- **M3:** a warning takes the kind of its source from the frozen copy of the run, not from the table of levels (seeding review R3).
- **M4:** once a later version ships a level at another reading or cell type, the row of an edited level stays at the old place: the reads of the table show it there, and `editLevel` can only edit the old place; a way to drop an edit, or to edit at the new place, may need schema version 2 (last review of the seeding, point 6). The home screen listens to the database instead of reading it once (start-up review 4); the draft notice on the screen of a unit names PLAT-21 (R7).
- **M3 or later:** `frozenCopiesOf` catches every `Error` and reports it as "not written" with its type only, which can hide a programming error: catch what the encoder throws, or keep the type in the log (last review of the seeding, point 8).
- **With check 4 of `sheet.py`:** the scan of identifiers with a zero in front and its two patterns leave `generate.py` (decision D29; last review of the generator, point 1).
- **M5:** a cell type whose kind is not decided refuses every value about its cells: the run screen must say why (database review R2).
- **The sheet of the application's texts:** the failure screen gives the diver no next step (start-up review R5): a text for Arnaud's sheet, not for the code.
- **M11:** the import checks a file with the same checks as the opener before it replaces the database.

## The gate

The device run is [../../m2-device-run.md](../../m2-device-run.md). Two reviewers read the gate on `main`: [../m2-gate/review-gate-line-by-line.md](../m2-gate/review-gate-line-by-line.md) (the gate was not met for one reason: the line of `tools/check.sh` for PLAT-07, written by the main session, could never fail; corrected, and seen to fail on a copy with the permission added) and [../m2-gate/review-what-the-next-milestones-find.md](../m2-gate/review-what-the-next-milestones-find.md) (nothing needs schema version 2; its list is in the handoff, "Kept for later from M2, by milestone"). M2 is in `tools/gates-done.txt` since 2026-12-06.
