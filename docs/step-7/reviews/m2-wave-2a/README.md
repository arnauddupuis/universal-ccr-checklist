# Milestone M2, second wave, part a: reports, reviews and what was done with each finding

Kept by the main session on 2026-12-05. Three pieces of work: what a closed run freezes and its hash (commit `5329e32` when reviewed), the generator of the checklist files (commit `b5ffa93` when reviewed), and the first draft of the cell types sheet.

| File | What it is |
|---|---|
| [report-freeze-and-hash.md](report-freeze-and-hash.md) | The implementer's report: the frozen copies, the triggers on what a run points to, the hash |
| [report-generator.md](report-generator.md) | The implementer's report: `tools/content/generate.py`, the step of `tools/check.sh`, the test of the draft sheets |
| [review-hash.md](review-hash.md) | Reviewer: looked for a change of a closed run that the hash does not see |
| [review-frozen-copies.md](review-frozen-copies.md) | Reviewer: the frozen copies, the new triggers, what they must still allow |
| [review-generator.md](review-generator.md) | Reviewer: the generator as a program (sheets changed one thing at a time) |
| [check-generated-files.md](check-generated-files.md) | Domain-checker: the three generated files against their sheets and against REQUIREMENTS.md, value by value: no difference |
| [sheet-draft-report.md](sheet-draft-report.md), [sheet-check-report.md](sheet-check-report.md), [sheet-correction-report.md](sheet-correction-report.md) | The cell types sheet: its draft, its check (22 findings), its one correction |

The labels are those of each review (M: must, S: should, R: remark).

The correction round and its review:

| File | What it is |
|---|---|
| [correction-report-freeze-and-hash.md](correction-report-freeze-and-hash.md) | The implementer's report (commit `b7654cc`); its "Incidents" say how it deleted a scratch folder that the other implementer used |
| [correction-report-generator.md](correction-report-generator.md) | The implementer's report (commit `44c6233`) |
| [correction-review-freeze-and-hash.md](correction-review-freeze-and-hash.md) | Reviewer: every finding closed, the first probes run again; verdict "merge"; N1 to N9 |
| [correction-review-generator.md](correction-review-generator.md) | Reviewer: every finding closed; the old and the new `sheet.py` give the same verdict everywhere; verdict "merge"; five points |

Both branches were merged into `main` on 2026-12-06 (`7b87c41`, the generator with the cell types draft; `ff118db`, the frozen copies and the hash), with `tools/check.sh` at exit 0 after each merge.

## Sent to the correction round

- **Hash:** M1 (a text that SQLite stores differently from what the caller gave: a lone surrogate), M2 (a run that cannot be read is a mismatch, never an error that hides the others), M3 (the migration fixture fills every hashed field), M4 (database.md says which identifiers are in the form and why), S1 (a kept file of version 1 whose hashes were stored by the code of version 1, never recomputed), S2 (why the hardware options are hashed as a list), the number CHK-37 out of the title of the test of the pure function.
- **Frozen copies:** M1 (`REPLACE INTO runs` and a new key of a run in progress), S1 (the frozen copy of the checklist is copied by `startRun` from the definition and held by a trigger: default P26), S2 (only its trigger: the position of a value's cell is within the number of cells that the run froze), S3 (database.md says what the seeding may and may not do), S4 (tests of what must still be allowed), R4, R5 (indexes).
- **Generator:** M1 to M4, S1 to S5.
- **Generated files:** 1 (the origins of the `Kind` of a general rule are carried), 2 (`questions` on a level, a part, a general rule and an application text of a draft), 3 (the specification says that a linearity part is shown as a percentage).

## Kept for part b of the second wave (repositories, seeding, opening the database, device test)

From the reviews of the corrections, small and to do first (one task, "leftovers"):

- **N1:** a text that starts with U+FEFF is stored but read back without it, so an abort with such a reason is rolled back and a change of that kind behind the triggers is not seen: refuse it like half a character.
- **N2:** after the verification met a run it cannot decode, a statement stays half read, and the layer fails with "database is locked" once another connection writes: read the texts so that a decoding error cannot happen while SQLite steps, and extend the test (damage the LAST run, write from a raw connection, then complete a run).
- **N3:** the kept file of version 1 holds default values in some hashed fields (altered 0, origin shipped, origin of the run "app", an empty copy of the levels, one level, one side, a closing instant equal to the start): give them other values and write the kept file again, while version 1 can still change.
- **N4, N5, N7:** a test of the branch that rethrows an error of SQLite; a test that the refusal of a text never holds the text (decision D7); one sentence of database.md moved back under its heading.
- **Generator, points 1 to 4:** a whole number written with leading zeros still reaches `int()` (the sheet is named, but with no line and no reason); the guard against a question named twice on a worksheet part has no test; the title of the DATA-04 test says "every number of a limit" and reads only the bounds of the values of rows; `questions` outside a draft has a malformed case on two of its six places.

Then:

- The seeding rewrites shipped rows with UPDATE, never REPLACE, an upsert or INSERT OR IGNORE; `REPLACE INTO cell_types` would delete the levels a user edited; a new version of the application cannot drop a number of cells or an option that a unit uses (frozen copies review, S3).
- If a second connection is ever opened, set a busy timeout (hash review, S3).
- A build needs the generator to have run: the device-tester's recipe and the release build must say so (generator review, S6).
- PLAT-07 of M2 has no test yet.

## Kept for later milestones

- **The run screen (M5, M7):** an abort must never be stopped by its reason: a reason that the database refuses is reported, and the abort without a reason is offered (review of the corrections, N6; REQUIREMENTS.md: "The diver can abort at any moment.").
- **M4:** which rule holds the copy of a cell inside one run (taken at the first write only, or taken again for every value when the run closes): today two values of one run can disagree after a cell was corrected in the middle of it (frozen copies review, S2). A corrected installation date can leave a past record's millivolts on a cell installed after the date of the run (R1). The number of cells of a unit cannot go below the position of a cell it ever had.
- **M4, M5:** whether the frozen copy of the levels of a run in progress may change (decision D23).
- **The main session, with FORMAT.md (decision D25):** the list of what the generator refuses and no check of the sheets does, in [report-generator.md](report-generator.md).

## The cell types sheet

The draft is `docs/content/cell-types.md`. Its four questions stay on the sheet until Arnaud asks for them (decision D20): Q1 and Q2 wait for F14 of the general list, Q3 for F19, Q4 is new. What its drafter could not settle is at the end of [sheet-correction-report.md](sheet-correction-report.md); the one point with a safety side is that an age limit is written "at or above" (REQUIREMENTS.md says both "past its age limit" and "a warning (orange) at the limit").
