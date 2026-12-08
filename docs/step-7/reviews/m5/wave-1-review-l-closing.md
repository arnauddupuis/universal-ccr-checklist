## Review of task L, part 2 (the closing transaction and the reads)

**Verdict: merge.** Nothing here makes a diver see or record something wrong, and nothing would send the next wave back into `lib/data/db`. The closing, the snapshot, the change signal and the light read all hold. Two code paths that are right have no test: a fault planted in either passes every repository test. Those go under "Should be corrected".

**What I reviewed:** commit `5c5e07effefb24fa93ea91636a7d53fdd89e1211` (branch `worktree-wf_7a297838-bd1-1`, cut from `b1869aa`). It was a detached checkout in `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7a297838-bd1-12`; `rev-parse --show-toplevel` and `rev-parse HEAD` confirmed both.

### tools/check.sh
- `tools/check.sh` exits 0. Last lines:
  - `03:39 +4091 ~1: All tests passed!`
  - `test report: 147 suites, 1 skipped test(s), 1 allowed`
  - `coverage: 12324 of 12587 lines = 97.91% (minimum 85%), 135 files under lib/, 8 excluded`
  - the Linux integration tests: `00:50 +4: All tests passed!`, `PASS`, `EXIT 0`
- The Sidewinder closing printed `48 rows, 11 values, 6 steps recorded as skipped … 90 ms` inside the full run.
- `git status --short` was empty before and after.
- The log is `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-l-closing/check.log`.
- Afterwards I deleted the git-ignored `build/linux` and `build/schema-dump` that the run created in the checkout. Nothing tracked changed.
- `python3 -I tools/gate.py M7`: `35 requirements, 29 not proven`. FIELD-30, 31, 36, 12 and 46 are named by `run_closer_test` and `completion_check_test`.

### Lens, point by point

**(1) The closing — holds.**
- Order in `_closeWith` (`drift_local_database.dart`, around lines 1160–1260): `_storable(reason)` → `_touch` → `_atClosing` → `skipped` (through `kept`) → `_recordSkipped` (every key checked before any write) → `_atClosing` again → `warnings` → checks → insert → `_close` (hash, then read back).
- All or nothing: every step of the run's closing is one drift transaction. The tests compare the run row (which carries `lastChangedAt`), the answers and the warnings before and after each fault: the skips throw, a refused key, the warnings throw, a warning the schema refuses, a warning of another run, and the clock at the close.
- A refused completion leaves no trace. My probe: no `DataChange` is sent (`_write` announces only after a commit).
- The first write is `_touch`, before the refusal; it is rolled back. That is acceptable.
- Two closings at once, my probe: `[[trial.R7], ClosedRunException]`. R7 is recorded once and the hash verifies. A completion and an abort at once: the first wins, the second gets `ClosedRunException`, and the hash verifies. The existing "closing twice" test is sequential only.
- The abort is never stopped:
  - by blockers: test at line 975, and my fault M13 fails 8 tests;
  - by a judgement that fails: `warningsAtAbort`, tested;
  - by a reason that cannot be stored: `AbortReasonRefusedException`, then the abort without the reason is recorded (test at line 705, existing).
- Schema and triggers are untouched. `immutability_test` passes with the two new read methods added to its pinned list.

**(2) The hash — holds.**
- `run_hash.dart`, `schema.drift`, `drift_schemas/` and `test/data/db/kept/` have no diff, and `kept_file_test` and the migration tests pass.
- Runs closed by the new code verify, also after the file is reopened.
- An answer skipped at the closing is stored and hashed exactly like one skipped by the diver: state `skipped`, nothing else. REQUIREMENTS.md does not ask to tell them apart. L86 says "An optional step left unanswered when the checklist is completed is recorded as skipped." L93 says "A pre-breathe left unticked appears in the record as skipped: we have no way of knowing if it has been done or not." Not a finding.

**(3) The snapshot — holds, with one test missing.**
- It is one transaction (`_readConsistently`; the interceptor test sees it).
- `atClosing` is the same read as the closing's `_atClosing`, and `cellsAtRunDate` comes from `cellsInstalledAt` at the run's date.
- Screen versus record: `judgeRun` reacts only to `failed` (`answer_rules.dart:140`), so `notAnswered` and `skipped` judge the same.
  - My probe: a trial run with R7 unanswered, judged from `runSnapshot`, equals what `RunCloser.complete` records, warning for warning. It passes.
  - My fault M14 (a skipped step judged as failed) also fails existing closing tests, so the equality is held, but only indirectly. No test compares the snapshot's judgement with the record directly.

**(4) The change signal — holds.**
- A field save sends `runContent` only. A date change sends `runs` and `runContent`. Start, complete, abort, cancel and `recordWarning` send `runs`.
- `UnitViewModel` listens to `runs`, which is enough for what it reads (`runsOf`, `runInProgress`).
- `HomeViewModel` does not listen to `runs` today. That is right for what it shows now; see "For the next wave".

**(5) The light read — holds.** It selects 7 columns by name (`selectOnly`), none of them a frozen copy. The non-UTF-8 test and the statement test both pass, and the counts are grouped by run and level. The tie-break order is not tested: my fault M4 survived (see below).

**(6) Schema version 2 — untouched.** I saw the check.sh step "the database: its generated code, and the schema of each version kept in drift_schemas/" pass: its `cmp` raised no "the schema changed".

**(7) The API for task R — complete.**
- The layer already gives R:
  - start, the saves and the date change;
  - `runInProgress`, `definitionsOf` and `cellsInstalledAt`;
  - `runSnapshot`;
  - `RunCloser.complete` and `abort`, and `cancelRun`;
  - `runSummariesOf`;
  - for the record: `run`, `answersOf`, `valuesOf`, `warningsOf` and `verifyRunHash`.
- Nothing is missing that would send R back into `lib/data/db`.

### Faults planted (16, each in a copy, each restored)
Tests run: `run_closing_test`, `run_closer_test` (with my probes appended), `closing_record_test`, `units_cells_settings_test` and `test/completion`; for M14 also `test/rules`.

| # | Fault | Result |
|---|---|---|
| M1 | Duplicate-key check off | 1 failure (answered/twice test) |
| M2 | Closing body run only when `warnings` given | 1 failure (key that cannot be stored) |
| M3 | Snapshot `cells` = cells at the run's date | 1 failure (cells at the date of the run) |
| M4 | Summaries tie-break `id` ascending | **survived** |
| M5 | `runTime` ascending | 1 failure (summaries order) |
| M6 | Default area of run writes = `runContent` | 2 failures (area test, change-signal test) |
| M7 | Field save also sends `runs` | 3 failures |
| M8 | Summaries without in-progress runs | 3 failures |
| M9 | Skips function called without `kept` (exception remapped) | 9+ failures |
| M10 | Blockers ignored in `skipsAtCompletion` | 5 failures, plus my probe |
| M11 | `complete` returns `[]` | 4 failures, plus my probe |
| M12 | `completionInputOf` `cellCount = run.cells.length` (removed cells counted) | **survived**; fails only my probe |
| M13 | Abort asks the completion rules | 8 failures |
| M14 | `skipped` judged as `failed` | 4 closing tests and 10+ rules tests fail, plus my probe |
| M15 | Answers that exist but are not answered are not written over | 2 failures |
| M16 | Skips function called before the touch | 8+ failures |

Logs: `/tmp/claude-1000/s/999080772659/scratchpad/rv-trip-l-closing/fault_M*.log`. The copy is deleted.

### Must be corrected before the merge
None.

### Should be corrected, can come later
1. **Test for a unit whose cell was changed before the run (fault M12).** `completionInputOf` takes the cell count frozen with the run, which is right. But a fault that counts the unit's cells including removed ones passes every repository test. Its effect would be a run on a unit with a changed cell that can never be completed: a position 4 is asked on a 3-cell unit. Add a test: change cell 1 before the run, complete, expect `['trial.R7']`. My probe did exactly this and passes on the real code. Where: the next wave (R), or Thursday's correction round at the latest; Arnaud may change a cell before the trip.
2. **A direct test that the snapshot's judgement equals what the closing records, with skips recorded at the closing.** `rules.md` §10 claims it; today it is held only indirectly (M14). Where: R, which builds the live judgement on it.
3. **Two closings at once, and a completion with an abort at once.** Today they are held only by my probe. Where: Thursday.
4. **Test of the summaries' tie order** ("then the latest started", M4): two runs with the same date and no time. Where: Thursday or the history task.

### Remarks
- `docs/step-7/database.md` text and decision rows 76–81 are still to be placed by the main session (J owns the file).
- The implementer's claims that I checked hold: the order, the refusal through the skips function, the area of each write, newest first, the types in `run_reads.dart`, `complete` returning the skipped keys.

### For the next wave
- **Name clash.** `run_reads.dart` defines `RunSummary`. The seam planned in `run_view.dart` (plan §4) defines a pure `RunSummary` too. The runs repository will import both: use a prefix or `hide`.
- **The imports test.** The first `lib/` file outside `lib/data/db` that imports `run_reads.dart` must add it to the allowed imports in `test/data/immutability_test.dart`, with its reason.
- **Who listens to what.**
  - A run screen listens to `runs` and `runContent`.
  - Lists of runs listen to `runs` only.
  - `HomeViewModel.areas` has no `DataArea.runs`: if home shows or resumes the run in progress, add it.
- **Errors of the closing.**
  - `RunCloser.complete` throws `CompletionRefusedException` (blockers never empty), `FrozenRunException`, `ClosedRunException`, and whatever the rules throw.
  - Two closings at once: the second always gets `ClosedRunException`, so map it to `AlreadyClosed`.
  - `abort` throws `AbortReasonRefusedException`.
- **The snapshot.**
  - `cellsAtRunDate` can hold two cells at one position (the present behaviour of R2 and R8): R applies D61 (a) at the start and at a date change.
  - `runSnapshot` carries no warnings. For the record of a closed run, read `warningsOf` separately; that is safe because the run cannot change.
- **Timers at the closing.** D61 (h) (a running timer records the time elapsed) is not in the closing transaction: there is no hook for it. Settle the timers with `saveStepTimer` before calling `complete`, as map M7 W4 says. A completion refused after that leaves the timers stopped; wave 3 decides whether that is shown.

### Questions for Arnaud
none

**Verdict: merge**
