## Review of round K13b (decision D101): merge

**Verdict: merge.** The commit can become the next package. A checklist in progress now shows the same lines as the home screen for each cell. I found nothing that makes a diver see or record something wrong, lose what he typed, or be unable to use a screen. Nothing that a run stores, records or hashes has changed.

### 1. What I reviewed
- **Commit:** `be2ad37` on branch `worktree-wf_ffb5687d-b50-1`. K13b is `git diff fa69b8d be2ad37`, three commits:
  - `32d1eec`: letters (a) and (c)
  - `6c2d188`: letter (b)
  - `be2ad37`: the pictures
- **Checkout:** my own worktree, `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_8631763c-4e8-2`, detached at `be2ad37`.
  - `git rev-parse --show-toplevel` gave that path.
  - `git rev-parse HEAD` gave `be2ad37e6c6abafa8c26126677b9e1c4800859a8`.
- **Scratch copy:** I made one copy of the project after the check, for my probe and the faults. I deleted it and the whole scratch folder at the end.

### 2. `tools/check.sh`
- **Result:** run once, in my checkout. It exited 0.
- **Last lines:** unit tests `06:52 +7790 ~1: All tests passed!`, integration tests on Linux `02:50 +10: All tests passed!`, then `PASS`.
- **"This database has already been closed":** printed 0 times in this run.
- **`git status --short`:** empty before and after the check, so nothing was left changed.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 0 not proven`. CHK-19 now also lists `runs_repository_cell_kind_test.dart`.
- **`python3 -I tools/gate.py M5`:** `27 requirements, 1 not proven` (CHK-32). K13b touches no M5 test file, so this comes from before the round.
- **Device:** not run. This is for the device-tester (see below).

### 3. My lens, point by point

**(1) Each letter**
- **(a), the field:** `RunEntryCellAge` gains `final Decided<CellKind>? kind`, documented and added to `props` (`lib/data/repositories/run_view.dart:964-980`).
  - It is read in `_cellAgeEntry` (`lib/data/repositories/database_runs_repository.dart:1705-1710`). It uses the same cell as `judged` (`_cellsById[at.cellId]`, which comes from `cellsAtRunDate`), the same `typeKey`, `frozen.cellTypes`, and the same `_closed ? null` condition.
  - `run_rows.dart:1226` passes `kind: entry.kind` to the widget.
- **(b):** no code change. The new test `test/ui/run/run_warning_nearing_words_test.dart` runs the five languages and every level. It reads both texts from the translation files.
- **(c):** the unit screen part of the test now reads each cell's boxes under `ValueKey('position:N')` (`unit_screen.dart:210`) and expects exactly that cell's line.
- **The faults D101 names (planted in my copy, restored after each):**
  - **F1, the run row does not hand the kind to the widget:** `+719 -5`, one failure per language in `cell_age_words_on_data_test`. en: `Expected: ['Info: Nearing its end of life: on 2026-12-21 it reaches 12 months from its installation.']`.
  - **F2, the kind is always galvanic:** `+1305 -6`. The repository test printed `Expected: Known[CellKind.solidState] Actual: Known[CellKind.galvanic]`, and the five languages failed too.
  - **F3, the kind is read from today's cell at the position:** `+1310 -1`. Only the repository test caught it: `Expected: Known[CellKind.galvanic] Actual: Known[CellKind.solidState]`.
  - **Fault 6 of the K13 review (`warningSentence` back to `cellAgeNearingNoLimit`):** the new test failed in five languages. en: `Expected: 'Nearing an age limit.' Actual: 'Nearing its end of life.'`.
  - **(c) fault (the unit screen not given the kind):** it now fails on the words: `en, unit, galvanic, installation: [Info: Nearing an age limit: … 12 months`.
- **The case the brief asked for cannot be built.** The brief wanted a cell changed after the run started. My probe confirms the code refuses it:
  - `changeCell` → `DiverRefusedException(runInProgress)`
  - `correctCell` of the type → `DiverRefusedException(runInProgress)`

  The implementer's replacement case is the closest one that can exist: a run dated before the change.

**(2) The checklist and the home screen say the same (my own probe)**
- **Setup:** a real database seeded with the shipped files, the Sidewinder model, today 2026-12-07, and a checklist started that day. I compared the home screen's warning lines with the run row's warning lines, in position order. I ran it in English and French, at 100% and 200%: 8 tests, all passed.
  - **Unit S1:** a galvanic cell near its limit from installation, a galvanic cell near its limit from manufacture, a solid state sensor near its limit.
  - **Unit S2:** the galvanic installation limit edited to 14 months before the cells were entered; one galvanic cell near both limits at once, one cell with no dates, one galvanic cell near the edited limit.
- **English, S1:** home and run both show:
  - "Nearing its end of life: on 2026-12-21 it reaches 12 months from its installation."
  - "Nearing an age limit: … 18 months from its manufacture."
  - "Nearing an age limit: … 5 years from its installation."
- **English, S2:** home and run both show:
  - "Nearing its end of life: … 14 months (edited) from its installation." and "Nearing an age limit: … 18 months from its manufacture." for the cell near both limits.
  - "Its installation date is missing." and "Its manufacture date is missing: …" for the cell with no dates.
  - "Nearing its end of life: … 14 months (edited) …" for the third cell.
- **French:** the same, with "Approche de sa fin de vie" and "Approche d'une limite d'âge".
- **The run keeps its own cells and its frozen cell types (English, 100%, after the start):**
  - **Level edited:** accepted, and the run row still says "12 months". That is right by decision D40 (h), "applies from the next run".
  - **Cell changed:** refused. **Cell's type corrected:** refused.
  - **Cell's installation date corrected:** accepted. The run row reads the corrected date ("on 2027-01-01 it reaches 12 months").
  - This is what `judged` already did before this round: the cell's dates are read now, the level and the kind come from the frozen cell types. The kind cannot drift, because the type of the cell cannot change during a run.
  - My read of the home screen after these edits had not refreshed, so I draw no conclusion about the home screen at that point.

**(3) Nothing stored moved**
- `GIT_OPTIONAL_LOCKS=0 git diff fa69b8d be2ad37 -- lib/data/db` is empty (0 bytes).
- `git diff --stat 864f610 be2ad37 -- lib/data/db drift_schemas lib/data/seeding` is empty too. So a run in progress stored by the package he has (`864f610`, an ancestor of `be2ad37`) opens with the same schema; the field is only computed when the run is read.
- The hash (`lib/data/db/run_hash.dart`) is untouched, and `lib/data/db` does not import `run_view`.
- The kept files of closed runs still verify: `kept_file_test`, `schema_version_2_test`, `history_real_test`, `run_hash_test` and `run_hash_storage_test` give `+41: All tests passed!`.
- **No line of a record can change.** In a record `kind` is null, like `judged` (the new test checks both after an abort). `RunCellAge` draws `CellAgeWarnings` only when `judged != null`, which never happens in a record.

**(4) The seam**
- Only the one field was added, as an optional named argument. Every reader still compiles and means the same:
  - `run_rows.dart:232` and `:1185` (type tests)
  - `history_fixtures.recordSlot` (drops `kind` as it drops `judged`, which is what a record does)
  - `run_fixtures` (gives no kind, so null)
- The seams test gained a "same each time" case and an inequality case for two entries that differ only by kind. Removing `kind` from `props` fails it ("every view type and outcome is compared by what it holds").
- No fake hides a fault behind a constant.

**(5) Nothing else changed**
- 12 files. Every hunk belongs to (a), (b) or (c), plus:
  - the four pictures;
  - one doc comment in `lib/widgets/cell_age/cell_age_warnings.dart`, which had become false and is now correct.
- No `.arb` file changed, no text, nothing under `input_data/`, `assets/` or `docs/content/`.
- The changed existing tests are stronger, not weaker:
  - the unit part now requires exactly the cell's line at its position;
  - the run part now requires, per position, the home line, plus a line-by-line comparison with the home screen.
  - The run part ignores boxes that do not start with a level word (the "Not decided yet" note). That is acceptable: the home screen does not draw that note.

**(6) My own faults**

| Fault | Result |
|---|---|
| M1: the kind given in a record too (`_closed` ignored) | caught: `cell_kind_test`, `Expected: null Actual: Known[galvanic]` |
| M2: `kind` left out of `props` | caught: the seams test |
| M3: a kind the sheet leaves open (`Undecided`) mapped to null | caught: `Expected: Undecided[cell-types.Q91] Actual: <null>` |
| M4: every position given the kind of the run's first cell | caught: `+985 -6` (repository test and five languages) |
| M5: the kind read from **today's** shipped cell types instead of the frozen ones | **NOT caught**: `+1141: All tests passed!`. See "Should be corrected" 1. |

**The pictures `docs/step-7/trip-device-run/k13b-*.png`, all four looked at**
- **`k13b-run-ages-100.png`:** row "3. Check age of sensors", Not answered.
  - Cell 1, "11 months, installed on 2025-12-21": a blue box "Info: Nearing its end of life: on 2026-12-21 it reaches 12 months from its installation."
  - Cell 2: "Nearing an age limit: … 18 months from its manufacture."
  - Cell 3, "59 months": "Nearing an age limit: … 5 years from its installation.", then a grey box "Not decided yet (question cell-types.Q2)."
  - Nothing is cut.
- **`-200`, `-200-2`, `-200-3`:** the same row at 200%, scrolled.
  - The app bar title wraps over two lines. Each box wraps over six or seven lines and is readable.
  - The bottom of each picture is cut only by the edge of the screen, at the scroll position.
  - The icons do not scale. That was already so before this round.

### Must be corrected before the merge
None.

### Should be corrected (later)
1. **No test proves the kind comes from the FROZEN cell types rather than today's.** In every test the run's frozen file equals the shipped content, so M5 passes. Today the code is right (`frozen.cellTypes`, line 1707).
   - Recommendation: one repository test where the run was frozen with a cell types file in which a type's kind differs from today's shipped content, for example `Undecided` in the frozen file and `Known(galvanic)` today. The entry must carry the frozen kind.
2. **Seen, from before this round:** the run row shows the internal note "Not decided yet (question cell-types.Q2)." under a solid state sensor, because it draws the widget in cell mode. The home screen does not show it.
   - Recommendation: decide whether a checklist should show a question identifier to the diver, and if not, draw the run row without that note.
3. **`run_warning_nearing_words_test` cuts the "end of life" words with `replaceAll('.', '')`**, which removes every full stop, not only the last one. It works for the five current texts.
   - Recommendation: remove only a full stop at the end.

### FOR THE DEVICE TESTER (not run: a device is needed)
On the Pixel 8a, use the review's table of three cells, each reaching its limit on 2026-12-24. Start a checklist on that unit and look at row 3 "Check age of sensors", at 100% and 200%, in English and French. Compare each line with the home screen on the same day:
1. **Galvanic cell, limit from installation:** "Info: Nearing its end of life: on 2026-12-24 it reaches 12 months from its installation."
2. **Galvanic cell, limit from manufacture:** "Nearing an age limit: … 18 months from its manufacture."
3. **Solid state sensor:** "Nearing an age limit: … 5 years from its installation.", plus the grey note.
4. **A run in progress started with the package `864f610`:** it opens, and its row 3 shows the same words.
5. **The bare warning of a run and a closed record:** both still say "Nearing an age limit."

### Requirements without a test, and gaps of the trace
- Every requirement of K13b has a test: CHK-19 (line 179, "The warning is shown on the home screen, during the checklist and as a notification.") and CHK-45 (line 179, "It applies to the three age limits").
- The only gap is the frozen-versus-today test, "Should be corrected" 1.
- I did not read section 4 of the requirements trace again for this small round. Nothing in this diff touches an open point.

### What I did not review
- The device.
- The K13 part of the branch (`a800901..fa69b8d`), already reviewed "merge", except where K13b touches it.
- The notification.

### Questions for Arnaud
None.
