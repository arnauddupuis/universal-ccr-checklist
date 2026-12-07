## Review of the second correction round of task E (the level editor), M4 wave 2

**Verdict: do not merge yet.** One small test is missing (correction 4). Everything else in this round holds.

**What I reviewed:** commit ca1e80c (branch worktree-wf_44d224c3-b5c-2), in the checkout `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-e-reads`. That checkout's toplevel and HEAD were both checked. I read the second round, `git diff 1ef1d38 ca1e80c`, with its code commit c5d00e4. I did not repeat the first round.

### Checks
- **`tools/check.sh`**, run once in the checkout: exit 0.
  - Unit tests: `01:30 +2601 ~1: All tests passed!` and `test report: 95 suites, 1 skipped test(s), 1 allowed`.
  - Coverage: `8103 of 8312 lines = 97.49%`.
  - Linux integration tests: `00:35 +4: All tests passed!`, then `PASS`.
  - The log is `/tmp/claude-1000/s/825097398976/scratchpad/rc-m4w2-e-editor/check.log`.
- **`git status --short`**: empty before the check and empty after it.
- **`python3 -I tools/gate.py M4`**: `M4: 32 requirements, 12 not proven`. This is unchanged, and no test of this round names a requirement.
- **Closed schema**: `git diff 069a647 ca1e80c` changes none of these: schema.drift, drift_schemas, test/data/db/kept, app_database.dart, run_hash.dart, input_data, assets. Between 1ef1d38 and ca1e80c, immutability_test.dart did not change either.
- **Probes and faults**: all of them ran in a copy, `/tmp/claude-1000/s/825097398976/scratchpad/rc-m4w2-e-editor/proj`. The probes are in `proj/test/zzprobe`. The fault script is `/tmp/claude-1000/s/825097398976/scratchpad/rc-m4w2-e-editor/faults.py`, its output is `faults.out` beside it, and its logs are in `logs/`.
- **Not run:** nothing in this round needs a device.

### Each correction
1. **The editor is an interface that holds no layer — closed.**
   - Probes a and d of the first reviewers, copied under `lib/ui/zzprobe`, no longer compile. `flutter analyze` gives 5 errors of the form "The getter 'database' isn't defined for the type 'LevelEditor'".
   - Probes b and c fail the wall test.
   - I wrote my own fake for the editor screen of map H 4.2 (`fake_probe_test.dart`). It compiles using only public constructors, from `level_editor.dart`, `exact_decimal.dart` and `lib/data/format`. Nothing was missing. One nuisance: `WarningLevel` and `LimitSide` clash with `format_model.dart`, so a screen needs a `show` or a prefix.
   - There is another way to the layer that does not go through the interface: see S1 below.
2. **One refusal type — closed.**
   - My probe (`signal_probe_test.dart`) gets these results:
     - 12.5 months gives `notWholeCount`.
     - -1 gives `numberNotStorable`.
     - a level whose cell type is undecided gives `levelNotDecided`.
     - a level that no longer exists gives `DiverRowGoneException` (also through `backToShipped`).
     - the limit of a part gives an `ArgumentError`, which is allowed because the editor reports that level as not editable.
     - after each refusal the levels are unchanged.
   - `level_editor.dart` no longer exports `Refusal` or `RefusalException`.
   - `diverRefusalOf` is a switch with no default.
   - Faults G12 (wrong mapping), G13 (`StateError` in place of the typed exception), G15 (no storable check) and G17 (back to shipped not refused) each fail a test.
3. **Change signal, exports, order — closed.**
   - The signal gives 0 events after the five refusals and 2 after an edit and a reset (`{levels}` each).
   - Faults G7 and G8 (filter changed), G9 and G10 (order changed) each fail a test.
   - The order is proven on the invented file. The shipped file already lists its levels in identifier order, so the shipped test cannot prove a reordering.
4. **One whole-count test for the editor and the rules — not closed.**
   - The editor side is right. 12.5, 12.05 and 3.5 years are refused with nothing written. 12 and 12.0 are taken. 9.5 mV is taken. Faults G5 and G6c (editor checks months only) fail a test.
   - The rules side is not held by any test. In `lib/rules/cell_age.dart` I replaced the shared call with the rules' own test (`CalendarCount.of(..) == null || number.scale > 0`). With that change the rules treat 12.0 as not countable while the editor still accepts it. Fault G6b does this in the judgement (about line 322) and G6d in the dates (about line 803). **The whole suite passes with either one** (`TESTS=test`, exit 0).
   - The existing test only compares `CalendarCount.of(12.0)` with `CalendarCount.of(12)`. It never calls `judgeCellAge` or `ageLimitDates` on a 12.0 level.
   - There is no number and no unit word in the editor.
   - The lint of `lib/rules` is unchanged; `tools/lint` and `tools/check.sh` were not touched.
   - `rules.md` rule 9 names the function.
5. **The bound of a part — closed.**
   - In the copy I changed WP4's "75" to "70" in `assets/checklists/cell-types.json`. The editor then gave `[critical low raises=false 70 %]` and `level_editor_shipped_test` still passed. Back to 75, it gives `critical low raises=false 75 %`.
   - That shipped value matches REQUIREMENTS.md line 150: "Linearity: below 75% is a critical warning."
   - When the number is open, or the whole limit is open, it gives `PartLimitNotDecided(question)`; a tolerance gives `PartLimitNotABound` (tested).
6. **D44 (l), a level whose cell type is undecided — closed.**
   - My probe on invented files (`d44l_probe_test.dart`) follows LV1 (cell type CT1, mV). The diver sets 6.25 and a run is started on another unit with that number.
   - **Step A: the sheet leaves the cell type of LV1 undecided, and the application is seeded again.**
     - A new run freezes the shipped level: undecided cell type, 7.5, source `proposed`.
     - The cell types as they apply now give the same.
     - The editor shows the edit set aside, with the diver's number 6.25, and not editable.
     - The editor refuses a new edit with `levelNotDecided`, and the layer refuses it with `Refusal.levelNotDecided`, given the true shipped row.
     - The stored row keeps its place (type CT1, edited).
     - The run in progress keeps its copy byte for byte, through the seeding and through its completion.
   - **Step B: the sheet goes back.** A new run freezes the diver's 6.25 (source `user`), and the editor shows the edit applied.
   - I did not find a sequence that judges a diver with their number at a place the sheet has not decided. I also did not find one that silently loses an edit: dropping it takes an explicit "back to shipped".
   - The other cases of D41 (d) still behave as before (`d41d_probe_test.dart`). For each of level word, side, edge, unit, limit undecided, moved to CT2, moved to all, cell type undecided and removed:
     - the new run freezes the shipped level (absent when removed);
     - the editor shows the edit set aside, editable only where the level is still decided;
     - when the sheet goes back, the diver's number applies again.
   - Faults G1 (the old rule), G1b, G2 (layer check removed) and G3 (`editable` ignores the scope) each fail a test.
   - The kept-file hash tests pass in check.sh. `database.md` decision 55 and `seeding.md` were rewritten.
7. **Nothing that was right moved — closed.**
   - F10 fails 2 editor tests, F12 fails 1 and F5 fails 1.
   - PROBE 1 of the reads review, with only its constructor changed, passes. Probes 2 and 3 pass too.

### Must be corrected before the merge
- **M1 (correction 4).** No test fails when the rules stop using `isNotWholeCalendarCount` (faults G6b and G6d above). The claim "the two cannot differ" rests only on how the code calls the function.
  - Add a test that runs `judgeCellAge` and `ageLimitDates` on a frozen level of 12.0 months and 1.0 year, and asserts the same verdict and dates as for 12 and 1, with no `notWholeCalendarCount`.
  - It can go in `level_editor_test.dart`, next to the 12.0 run already there, or in `test/rules/r07_cell_age_test.dart` and `r13_age_dates_test.dart`.
  - G6b and G6d must then each fail it.

### Should be corrected, can come later (before the screens of wave 3 are merged)
- **S1 (wall test).** A screen file can still reach the layer and build the editor itself. `proj/lib/ui/zzprobe/probe_e_cast.dart` imports only `level_editor.dart`, `units_repository.dart` and `application_data.dart`. Analysis passes and the wall test passes. It does three things:
  - `(data as DatabaseApplicationData).open()` gives `.database`, where it calls `deleteUnit`;
  - `(await data.units()) as DatabaseUnitsRepository` gives `.database` and `.content`;
  - `DatabaseLevelEditor(database, anyContent)` builds an editor over a shipped content the screen chooses. That sidesteps D42 (d), since the layer trusts the shipped row its caller gives, and with it the D44 (l) check.
  - This makes `database.md` "never `LocalDatabase`" and D43 (p) overstate what is held.
  - Recommendation: make the wall test refuse, in `lib/ui`, `lib/navigation` and `lib/widgets`, the names `DatabaseLevelEditor`, `DatabaseApplicationData`, `OpenedData`, `DatabaseUnitsRepository` and `DatabaseDiverSettingsRepository`. Alternatively, move the implementations into files that the wall forbids to the screens.
- **S2 (brief of wave 3).** Map H 4.2 still tells the screen to catch `RefusalException(levelNotDecided / notShipped)` and `StateError`. The brief of the wave 3 screen must name `DiverRefusal.levelNotDecided`, `levelNotShipped`, `notWholeCount`, `numberNotStorable` and `DiverRowGoneException`.

### Remarks
- **Faults that survive and are acceptable:**
  - **G4** (the editor's own check of an undecided cell type removed) survives on purpose: the layer refuses the same edit and it is mapped to the same refusal, as the author reported.
  - **G11, G14 and G18** cannot be reached from a decoded file:
    - G11: the decoder refuses `hardware` on a part limit of the cell types file (`shared_decoders.dart:338`, `const LimitPlace()`).
    - G14: a retired level has no shipped entry, so it never shows as applied.
    - G18: every shipped cell type is in the file's order.
  - **G16** (the race guard `withDiverRefusals` around the layer write) has no test; the author said so.
- **`editNumber` can skip the whole-count test.** At `level_editor.dart:291-295`, an unknown quantity or unit word skips it without a word; the layer then throws an `ArgumentError`. This cannot happen with decoded content. Throwing there would be cleaner.
- **The shipped test will fail, not adapt,** the day the sheet leaves the linearity bound open (`fileLimit['number'] as String`).

### Requirements and the trace
- This round names no requirement. The editor rests on REQUIREMENTS.md line 139 ("They are a configuration option that the user can edit, with 3 limiting factors") and line 150 (the linearity bound, checked above).
- Section 4 of `requirements-trace.md` was not re-read for this round.

### What I did not review
The first correction round (deleteCell, units, cells), the scheduler and the settings. My scratch copy keeps its sources and probes, about 108 MB; its `build`, `.dart_tool` and `tmp` folders are deleted.

### Questions for Arnaud
None.
