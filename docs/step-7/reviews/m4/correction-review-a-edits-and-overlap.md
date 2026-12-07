## Review of the M4 wave 1 correction round, task A: edits, overlaps, R8/R2 naming, change signal

### 1. What I reviewed
- **Commit:** 5bed87e, branch worktree-wf_e397a7dc-305-1.
- **Checkout:** detached, at `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w1c-a-edits`.
- **Corrections:** the diff ae4e118..5bed87e, read against D41 (b), (c) and (d) and the corrections 3, 4, 5 and 9 of `tools/workflows/m4-wave-1-corrections.js`.
- **Code read:** `lib/data/seeding/**` and `docs/step-7/seeding.md` as they stand now.
- **Scratch folder:** `/tmp/claude-1000/s/255942815893/scratchpad/rc-m4w1-a-edits`. The project copy is `proj/`; I deleted its build and .dart_tool folders.
- **Probes:** in `proj/test/probe/`. My new ones are `edits_probe_test.dart` and `overlap_probe_test.dart`. I also ran the first reviewers' probes again: `layer_probe_test.dart`, `api_probe_test.dart` and `methods_probe_test.dart`.
- **Logs:** `probe1.log`, `oldprobes.log`, `check.log`, and `faults/all.out` (with one log per fault).

### 2. Checks
- **`tools/check.sh`** in the review checkout: **exit 0**. It ends with "01:24 +2376 ~1: All tests passed!", "coverage: 7211 of 7386 lines = 97.63%", "00:36 +3: All tests passed!", "PASS".
- **`git status --short`:** empty before the check, after it, and at the end.
- **`python3 -I tools/gate.py M4`:** "M4: 32 requirements, 20 not proven". This is unchanged from the first review; the 20 belong to later waves.
- **Old probes on 5bed87e:**
  - P1: now throws `RefusalException(cellsOverlap)`, which is the intended result.
  - P2: both writes are refused with `runInProgress`.
  - P3 and P4: as before ("P4 read in listener: Z").
  - P9 applies now: warning / high / 7.5, the shipped level.
  - P10 applies now: `UndecidedLimit[cell-types.Q2]`; a new edit gets `RefusalException(levelNotDecided)`.
  - LAYER P2: a change dated inside the life of a removed cell throws `cellsOverlap`.
  - api_probe passes.
- **Not run:** nothing in this lens needs a device.

### Each correction
**Correction 3, the edit compared with the SHIPPED level (D41 (d)): closed.**
- **Sheet variations probed.** On LV1/LV5, I edited a level, kept a run in progress, then seeded the application again with a sheet that changed one thing: the level word, the side, the edge, the unit, the number alone, the whole limit undecided, only the number undecided, another cell type, an undecided cell type, the level removed. Each was followed by the sheet back as it was, once without and once with a new edit in between.
- **Each time, the probe read:**
  - the cell types file "as it applies now";
  - what `frozenCopiesOf` builds;
  - a real run started and decoded from its own row;
  - the editor view;
  - whether a new edit is accepted;
  - whether the run in progress kept its copy byte for byte.
- **What a diver is judged with:**
  - No sequence judges a diver with a level word, side, edge or unit that the sheet lacks.
  - No sequence gives a number where the sheet decided nothing.
  - When only the number changes, the diver's number still applies.
  - When the sheet comes back as it was, the edit applies again.
  - The run in progress kept its copy byte for byte in every case.
- **Where the set-aside state lives.** No column was added: the state is computed by `editApplies` from the sheet now. So there is nothing for the migration or the kept v2 file to hold, and a run closed while an edit was set aside froze the shipped level.
- **Faults that a test catches:** F1 (`editApplies` without `sameButTheNumbers`), F2, F3, F4 and F6 (side, edge, unit or level word ignored), F7, F8, F9 (comparing with the stored row), F11 and F13.
- **Faults that no test catches:** F5, F10 and F12; see S2 below.

**Correction 4, cells of one position never overlap (D41 (b)): closed.**
- **The two sequences of the first reviews** are refused with `Refusal.cellsOverlap`, and the file is unchanged afterwards (`unchanged=true`).
- **The day of a change belongs to both cells:**
  - `correctCell(new, installation = day of change)` is accepted.
  - A removal date of the old cell one day later is refused.
- **A file that already holds an overlap** (I made one with raw SQL) opens and reads. Then:
  - corrections that keep the overlap the same or make it smaller are accepted;
  - corrections that make it worse are refused;
  - a cell's date set to null and then restored is refused;
  - `changeCell` works.
- **Every write that sets a date is checked.** I listed the five writes to `cells` (`addCell`, `setCellRemovalDate`, `correctCell`, `clearCellRemovalDate`, `changeCell`). Skipping the check in any one of them (O1 to O5) fails a test.
- **Other faults:** O6 (the day of a change counted as shared) fails 11 tests; O7 and O8 (the rule for an existing overlap) fail tests; O9 passes (see S3).

**Correction 5, R8 and R2 named "present behaviour, not decided": not closed.**
- The R8 test and the R2 test are named correctly.
- Five assertions in other tests still fix "the new cell on the day of a change" without that name (M1 below).

**Correction 9, the change signal: closed for the writes the brief lists; other writes of a run are not tested.**
- Every write of a run goes through `_writeOfRun`, which adds the unit.
- The listener test covers `correctCell`, `editLevel`, `resetLevel`, a value, `saveRunText`, the closing, a cancel, and writes that fail.
- **Faults that a test catches:** S1, S5, S7, S9, S10, S11 (a failed write announces), S12 and S13 (the signal sent before the write).
- **Faults that pass every test:** S2 (`saveRunDateTime`), S3 (`saveStepState`), S4 (`saveStepTimer`) and S6 (`recordWarning`), each made to announce without its unit (S4 below).

### Findings

#### Must be corrected before the merge
**M1. Tests that are not named R8 still fix the R8 behaviour, against D41 (c) ("its test is named present behaviour, not decided").** Each of these asserts that `cellsInstalledAt` on the day of a change gives the new cell:
- `test/data/db/units_cells_settings_test.dart` L582, in the CELL-19 test (`[newCell, second]` at `_day(3, 4)`);
- the same file, L824, L861 and L882, in the D41 (b) group;
- `test/data/schema_version_2_test.dart` L234 (`[newCell]` on 2026-02-01, the day of the change).

Correction: assert on the day before and the day after the change only, and leave the day itself to the R8 test. If Arnaud answers R8 the other way, these tests would fail under the names CELL-19 and D41 (b).

#### Should be corrected, can come later
**S1. `editLevel(..., shipped:)` trusts its caller (wave 2 or 3, with the repository the screens will use).**
- The layer cannot read the shipped content, so it compares with whatever `ShippedLevelRow` it is given.
- The test helper `shippedAsStored` (`test/data/db/support.dart` L85) builds that argument from the stored row, which is the misuse D41 (d) forbids.
- **Probe L:** with the stored row passed as `shipped`, a new edit of a level whose sheet is now undecided is ACCEPTED by the layer. It is then set aside, so it is never frozen and the editor shows "setAside". The refusal holds only through `LevelEditor`.
- Correction: screens must reach edits only through `LevelEditor`, not through `LocalDatabase` (see S2 of the first review: `DiverData` hands screens the whole `LocalDatabase`). Also stop using `shippedAsStored` in tests where the stored row is not the shipped one.

**S2. Three faults of correction 3 pass every test (this round, or wave 3 before the editor screen).**
- **F10:** `editLevel` no longer writes the edit at the shipped place. A new edit of a level that the sheet moved would then stay at the old place and be set aside; my probe "otherType newEdit=true" shows the right behaviour today (the edit moves to type 2 and applies).
- **F12:** `diversNumber` returns the shipped number for a level the diver never edited.
- **F5:** `sameButTheNumbers` ignores the edge of a tolerance. No shipped level is a tolerance today.

Add one test for each.

**S3. D41 (b) cannot hold as written alongside D41 (b)/(c) for R2; this is a point of the decision, for the main session.**
- "Only cells that both have an installation date are compared" together with "a cell without an installation date counts as installed at every date before its removal" lets version-2 writes put two cells at one position on one date.
- **Probe O2:** an undated cell is removed on 2026-01-01, then `addCell` with an installation on 2025-01-01 is accepted. `cellsInstalledAt(2025-06-01)` then gives [4, 5] at position 1.
- What exists today:
  - the comment of `cellsInstalledAt` (`local_database.dart`) speaks only of files of version 1;
  - no test holds this case;
  - fault O9 (comparing an undated cell from the start) passes.
- Correction: say it in `database.md` and in that comment as present behaviour tied to R2, and add a test named so, before M5 maps positions to cells.

**S4. The unit of four writes of a run is not tested (before M5 or M7 rely on it).** `saveRunDateTime`, `saveStepState`, `saveStepTimer` and `recordWarning` can announce without their unit and every test still passes (faults S2, S3, S4, S6). Add them to the listener test.

#### Remarks
- **The sheet back after a new edit:** the new edit replaced the first one, so the first edit is gone. The editor shows the new edit as "setAside", so the loss is visible, not silent. This follows from one row per level.
- **A level whose cell type the sheet left undecided** still takes an edit that applies (probe "typeUndecided newEdit=true"; `database.md` decision 55). This is the main session's reading of D40 (i), which says a level the sheet has not decided cannot be edited. I name it here only.
- **Order of the signal:** with one drift connection, a listener's read waits for the transaction, so no test can tell a signal sent inside the transaction from one sent after it. The author says the same of fault C9c.
- **`seeding.md` row 12** still states the old rule; it is marked "changed by decision 19", which is acceptable.

### Requirements without a test, and gaps of the trace
- The 20 requirements that `gate.py` lists as not proven belong to later waves; unchanged.
- No new gap of the trace in this lens. R2 and R8 are open (S3, M1).

### Not reviewed
- The migration, the closing of version 2 and its kept file, the fingerprint, and corrections 1, 2, 6, 7, 8 and 10 (the other reviewer).
- I recomputed no hash of a closed run. The frozen copy of a run that was in progress through each seeding stayed the same byte for byte.

### Questions for Arnaud
None.

Verdict: do not merge yet (M1 only; it is a change to five test assertions).
