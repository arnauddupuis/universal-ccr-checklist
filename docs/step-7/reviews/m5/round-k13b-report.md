## Round K13b: done
A checklist in progress now says the same words as the home screen for each cell. `tools/check.sh` exits 0 on my last commit, `be2ad37`.

### First: one sentence of the brief is false, plus one start check and one extra file
- **The brief is false here:** it asks for the case where "the cell of the position was changed after the run started". The code refuses that.
  - `LocalDatabase.changeCell`, its doc in `lib/data/db/local_database.dart` about line 2267: "Not while a checklist is in progress on the unit" (decision D40 (f)).
  - `start` and `saveDateTime` also refuse a run in progress with a position that holds no cell (decision D61 (a), `database_runs_repository.dart` about lines 263 and 330).
  - I built the closest case that can exist instead: the run is dated before the change (the CHK-31 situation). The run keeps the galvanic cell of its date, and today the position holds a solid state sensor.
- **One start check failed:** `git merge-base --is-ancestor main HEAD` exited 1.
  - `main` (`e06b329`) moved on from the base `a800901` with documents only (the decisions D100 and D101, the K13 report, review and domain check, `tools/workflows/trip-round-k13b.js`).
  - The four checks your brief names all passed: toplevel, branch `worktree-wf_ffb5687d-b50-1`, HEAD `fa69b8d`, clean status. So I went on, and read those documents with `git show main:…`.
- **One file of `lib/` outside my list:** `lib/widgets/cell_age/cell_age_warnings.dart`, one doc comment only.
  - It said "(the run screen: its view carries no kind)". That became false, so it now names `RunEntryCellAge.kind`.
  - No code changed in that file.

### Checks
- **`tools/check.sh` on `be2ad37`, clean tree, last lines:** unit tests `06:25 +7790 ~1: All tests passed!`, integration tests on Linux `02:05 +10: All tests passed!`, then `PASS`, `EXIT 0`.
- **One line "This database has already been closed" was printed in that run.**
  - Its stack is a rollback of the drift remote server (`ServerImplementation._abandonExecutor`), printed among the lines of `test/ui/units/units_on_data_test.dart`.
  - I could not reproduce it:
    - That file plus `cell_age_words_on_data_test.dart`, run twice: 0 such lines, exit 0.
    - `flutter test test/ui`: `05:18 +4070: All tests passed!`, 0 such lines.
  - No test I touched or added closes a database under a screen. I take it as a teardown race in another test and did not change anything for it.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 0 not proven`.
- **The kept files of closed runs still verify:** `flutter test test/data/db/kept/kept_file_test.dart test/data/schema_version_2_test.dart test/history/history_real_test.dart` gave `+19: All tests passed!`. They are also in the whole check.
- **`GIT_OPTIONAL_LOCKS=0 git diff fa69b8d HEAD -- lib/data/db`:** empty (0 bytes).
- **Worktree:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_ffb5687d-b50-1`, branch `worktree-wf_ffb5687d-b50-1`, started from `fa69b8d`. `git status --short` is empty.

**Commits:**
- `32d1eec` letters (a) and (c)
- `6c2d188` letter (b)
- `be2ad37` the pictures

**`GIT_OPTIONAL_LOCKS=0 git diff --stat fa69b8d HEAD`:**
```
 docs/step-7/trip-device-run/k13b-run-ages-100.png  | Bin 0 -> 73061 bytes
 .../step-7/trip-device-run/k13b-run-ages-200-2.png | Bin 0 -> 57529 bytes
 .../step-7/trip-device-run/k13b-run-ages-200-3.png | Bin 0 -> 61161 bytes
 docs/step-7/trip-device-run/k13b-run-ages-200.png  | Bin 0 -> 63483 bytes
 .../repositories/database_runs_repository.dart     |  10 +-
 lib/data/repositories/run_view.dart                |  19 +-
 lib/ui/run/run_rows.dart                           |   1 +
 lib/widgets/cell_age/cell_age_warnings.dart        |   5 +-
 .../runs_repository_cell_kind_test.dart            | 211 +++++++++++++++++++++
 .../repositories/runs_repository_seams_test.dart   |  28 +++
 test/ui/cells/cell_age_words_on_data_test.dart     |  98 ++++++----
 test/ui/run/run_warning_nearing_words_test.dart    |  64 +++++++
 12 files changed, 394 insertions(+), 42 deletions(-)
```

### (a) The line of a run learns the kind of its cell: done (`32d1eec`)
- **The field:** `RunEntryCellAge` gains `final Decided<CellKind>? kind`, an optional named constructor argument, with its doc comment; it is added to `props`. It is the same type as `CellView.kind` and the widget's `kind`. No other signature of a seam changed.
- **Where it is read:** `_cellAgeEntry` in `lib/data/repositories/database_runs_repository.dart`, next to `judged` and with the same condition.
  - The type key comes from the cell the run gives the position at its date (`_cellsById[at.cellId]`).
  - The kind comes from `frozen.cellTypes.cellTypes.where((t) => t.id == typeKey).firstOrNull?.kind`: `Known` (galvanic or solid state), `Undecided` (left open by the sheet), or null (the type is not in the frozen file).
- **In a record:** the field is null, like `judged`. A record draws no `CellAgeWarnings` (it is drawn only when `judged != null`), so no line of a record changes.
  - The contract sentence "In a record ([RunRecord]): ALWAYS null…" is unchanged, and `run_seams_contracts_test` passes.
  - Nothing stored, recorded or hashed changes.
- **The run row:** `lib/ui/run/run_rows.dart` passes `kind: entry.kind` to `CellAgeWarnings`.
- **Wall test:** none lists the fields of this class. In `runs_repository_seams_test.dart` I added one more case to the "same each time" list (an entry with a kind) and one check that two entries differing only by kind are not equal. Reason: decision D101 (a), an added field. Nothing was removed.

**Tests:**
- **`test/data/repositories/runs_repository_cell_kind_test.dart` (new, CHK-19 with its line-179 quote):**
  - On the invented files "trial" and "F", with one more cell type CT23 whose kind is left open (invented question) and one row holding the age of each cell: the kind of each entry equals the frozen kind for a galvanic cell, a solid state sensor and the open type.
  - In a record: `judged` and `kind` are null.
  - A position with no cell can only exist in a record (D61 (a)). I built it by correcting the cell's installation date after the closing: the record shows `RunNoCellAtPosition`, with `RunEntryEmpty` and no line of age.
  - On the shipped files: the run dated before the change keeps the galvanic cell and `Known(galvanic)`, while today's cell is solid state.
- **`test/ui/cells/cell_age_words_on_data_test.dart`, five languages, on a real database:**
  - The run screen of a started checklist now expects "end of life" for the galvanic cell from its installation and the neutral words for the other two.
  - It compares the warning lines of the run row, ordered by position, with the lines under `CellAgeWarnings` on the home screen, line by line.
  - The run row draws the widget in cell mode. For the solid state sensor it adds a note "Not decided yet (question cell-types.Q2).", as the cell screen does. So only lines that start with a level word are compared.

**Faults (in a scratch copy, each restored after):**
- **F1, the kind not handed to the widget by the run row:** 5 failures, one per language. en: `Expected: ['Info: Nearing its end of life: on 2026-12-21 it reaches 12 months from its installation.'] Actual: ['Info: Nearing an age limit: on 2026-12-21 it reaches 12 months from its installation.']`.
- **F2, the kind always galvanic:** 6 failures. The repository test printed `Expected: Known<CellKind>[CellKind.solidState] Actual: Known<CellKind>[CellKind.galvanic]` (position 2, cell-types.CT22). The widget test printed `Actual: ['Info: Nearing its end of life: … 5 years from its installation.']`.
- **F3, the kind read from today's cell at the position:** 1 failure, `Expected: Known<CellKind>[CellKind.galvanic] Actual: Known<CellKind>[CellKind.solidState]`. Only the repository test catches this one.

### (b) The bare sentence of a run's warning stays neutral: done (`6c2d188`)
- No code changed.
- **Test:** `test/ui/run/run_warning_nearing_words_test.dart` (CHK-45, line 179). In each of the five languages and for each level, `warningSentence` for `WarningCause.cellAgeNearing` equals `cellAgeNearingLimitNoLimit`. It does not contain the words of `cellAgeNearingNoLimit` without its full stop; both texts are read from the translation files.
- **Fault 6 of the review (the old key back):** `flutter test test/ui test/history test/widgets` gave `+4218 -5`, only the new test. en: `Expected: 'Nearing an age limit.' Actual: 'Nearing its end of life.'`; de: `Expected: 'Nähert sich einer Altersgrenze.' Actual: 'Nähert sich dem Ende ihrer Lebensdauer.'`.

### (c) The unit screen part of the test finds its boxes by position: done (in `32d1eec`)
- Each cell's boxes are read under `ValueKey('position:N')` of `lib/ui/units/unit_screen.dart`, and must equal exactly the expected line.
- **Fault (no kind handed to the widget on the unit screen):** 5 failures, now on the words. en: `en, unit, galvanic, installation: [Info: Nearing an age limit: … 12 months …]` where "Nearing its end of life" was expected.

### The pictures
- Made by a test in my scratch folder: the real run screen, 412 × 915 with 48 at the bottom, Roboto and Material Icons from the SDK. The unit has the three cells of the K13 test, and the run is dated 2026-12-07.
- **`k13b-run-ages-100.png`:** step "3. Check age of sensors", Not answered, then:
  - "Cell 1: 11 months, installed on 2025-12-21", with a blue Info box "Nearing its end of life: on 2026-12-21 it reaches 12 months from its installation."
  - "Cell 2: 1 month, installed on 2026-11-07", with "Nearing an age limit: … 18 months from its manufacture."
  - "Cell 3: 59 months, installed on 2021-12-21", with "Nearing an age limit: … 5 years from its installation.", then a grey note "Not decided yet (question cell-types.Q2)."
  - Nothing is cut.
- **`k13b-run-ages-200.png`, `-200-2.png`, `-200-3.png`:** the same row at 200%, in three scroll positions. Every box wraps to 6–7 lines; nothing is cut or squeezed.
- **Seen, and not from this round:** the run screen shows a question identifier ("cell-types.Q2") under a solid state sensor. That note comes from the widget in cell mode (`notDecided`) and does not depend on the kind. It was already drawn at `fa69b8d`. I did not touch it.

### Existing tests corrected
- **`test/ui/cells/cell_age_words_on_data_test.dart`:**
  - The header comment and the title now say the run screen gets the kind (D101 (a)).
  - The `_Cell` record gains `position`.
  - The unit screen part reads boxes by position, letter (c).
  - The run part expected the neutral words for every cell; it now expects the home screen lines, letter (a).
  - I also added one check that the home lines are in position order.
- **`test/data/repositories/runs_repository_seams_test.dart`:** cases added only, the added field.
- No assertion was weakened, and no test was skipped.

### FOR THE DEVICE TESTER
Use the review's table of three cells, with each limit reached on 2026-12-24. Start a checklist on that unit and look at row 3 "Check age of sensors", at 100% and at 200%, in English and in French:
1. **Cell 1 (galvanic, limit from installation):** "Info: Nearing its end of life: on 2026-12-24 it reaches 12 months from its installation." This is the same line as the home screen.
2. **Cell 2 (galvanic, limit from manufacture):** "Info: Nearing an age limit: … 18 months from its manufacture."
3. **Cell 3 (solid state sensor):** "Info: Nearing an age limit: … 5 years from its installation.", plus the grey note.
4. **The bare warning:** next to the first millivolt value of each cell, and in the record after closing, it stays "Nearing an age limit."

### Decisions taken
- **In a record, `kind` is null:** the same condition as `judged`, because nothing draws it there.
- **The position with no cell** is tested in a record (the only place it can exist).
- **The changed-cell case** is a run dated before the change (the only form the code allows).
- **The run and home comparison** uses only the warning lines: a line that starts with a level word.
- **Two more pictures** were committed for 200% (`-200-2` and `-200-3`), because the row is taller than one screen at that size.

### What I did not do
- I did not change the texts, keys, the notification, what a record stores, any rule or any level.
- I did not change the question-id note on the run screen.
- No device and no package build.
- The scratch copy is deleted. Only the logs, the fault script and the pictures remain in `/tmp/claude-1000/s/999080772659/scratchpad/trip-k13b`.
- No changes needed in shared files.

### Questions for Arnaud
None.
