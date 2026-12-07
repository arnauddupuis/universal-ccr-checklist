## Review of the last small round of task G: the wall test (M4, wave 3)

**Verdict for the wall: merge.** Nothing has to be corrected before the merge. Three gaps should be fixed later, in wave 4.

**What I reviewed:** commit b013119 in /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-gc-wall. `rev-parse` gives that folder and b0131193fbc4…. I read the wall part of the round (commit a1e2233, diff c2c9231..3eb0a72): wall.dart, the test, the fixtures, database.md, the comments in lib/app.dart and diver_deletions.dart. The frame and the home screen are left to the other reviewer.

Scratch folder: /tmp/claude-1000/s/825097398976/scratchpad/rl-g-wall. It holds my copy (lib/ and test/ back to the commit, build and .dart_tool deleted, 58 MB), `check.log`, `faults.out`, `probes.out`, `tools/faults.py`, `probes/` and `wave4/`.

### tools/check.sh
- **Ran once in the checkout. It passes, exit 0.** The unit tests end with `All tests passed!` and `test report: 116 suites, 1 skipped test(s), 1 allowed`. Coverage is 97.57%. The integration tests end with `All tests passed!`, then `PASS`, `real 2m47,238s`.
- **`git status --short`:** empty before and after.
- **The wall test alone, in my copy:** `+62: All tests passed!`.

### The corrections
**M1, a self-bounded type parameter: closed.**
- The probe fbound.dart now gives 0 findings and no stack overflow.
- My probe of ordinary code also gives no wall finding: `sortedBy<T, K extends Comparable<K>>`, `Node<T extends Node<T>>`, a mixin `Same<T extends Same<T>>`, an enum that implements `Comparable<Level>`, and an extension on `Iterable<T extends Comparable<T>>`. Its one analysis error is my own code (line 59, `reduce(pick)`), not the wall.
- My fault n1 (the check of visited parameters removed) fails form-allowed and the lib test.

**S1, the rest of lib/data is read as screens: closed.**
- The q1 helpers are refused: lib/data/settings/zq_helper.dart gives 8 findings, lib/data/zznew/helper.dart gives 6.
- Faults that fail:
  - n2 (the seeding import allowed) fails form-seeding;
  - n8 (lib/data/ excluded again) fails 3 tests;
  - n9 (seeding read as a screen) fails 2;
  - a-t1 and c1 now also fail form-data-folder.
- The real lib/data/format and lib/data/settings pass the lib test. They needed no change: the round touches no file under lib/data.

**S2, only lib/app.dart builds RepositoryDeletions: closed.**
- Refused in a screen: q1 line 15, and in my probe a typedef alias `R(d)`, `R.new`, `[RepositoryDeletions.new].first(d)` and `Function.apply(R.new, …)` (4 of 4).
- Faults that fail:
  - n3 (lib/app.dart no longer exempt) fails the lib test;
  - n4 (the check on the constructor name removed) fails form-builds-deletions and p4;
  - n5 (the check on the identifier removed) fails form-builds-deletions.
- database.md now names the gaps that stay: helpers that delete in lib/data/repositories and application_data.dart, and closures or a `DiverDeletions` handed in by code that is not a screen.

**S3, how wave 4 wires the scheduler: closed for the deletions.**
- **My probe, in my copy:**
  - lib/startup/zr_scheduler_deletions.dart holds `SchedulerDeletions implements DiverDeletions`. Unlike the author's probe, it builds a real `CellReminderScheduler`, one for the life of the application, from `_data.open()` (`opened.database`, `opened.currentCellTypes`, a `Notifications`, the texts).
  - Each deletion goes through `runDeletion(through: (delete) => s.deleteUnit(unitId, delete), delete: () async => (await _data.units()).deleteUnit(unitId), …)`, and the same for `deleteCell`.
  - start_up.dart passes `deletions: SchedulerDeletions(data: data, notifications: PluginNotifications(), texts: …, log: log)`.
  - lib/app.dart gains `final DiverDeletions? deletions` and provides `deletions ?? RepositoryDeletions(...)`.
- **Results:**
  - `flutter analyze lib`: 4 infos (`prefer_initializing_formals`, in my probe), no error and no warning.
  - Wall test: the lib test passes. Only fixture p4 fails, because its expected line moved from 11 to 12: it copies lib/app.dart.
- **What the start-up must hand over:** one `DiverDeletions` object, built in lib/startup.
- **What lib/app.dart must accept:** a constructor parameter of type `DiverDeletions`, provided in place of `RepositoryDeletions`. It imports nothing of lib/reminders.

**S4, fixtures for r1, r9 and r12: closed.** All three faults now fail: r1 fails form-dynamic, r9 fails form-gives, r12 fails the lib test.

**S5, `call` torn off a typed function: closed.**
- Allowed: `g.call`, `[g].first.call`, `onTap?.call()`, `onTap?.call` torn off, and `f.call` with `F extends void Function()`.
- Still refused: `fn.call` on `Function` and `(o as Function).call`.
- Fault n6 (`call` allowed on anything) fails form-dynamic.
- The author's out file disagrees with its report: faults-wall.out shows k4b passing (`exit 0; failed 0`), while the report says it fails form-dynamic. My n6 is the same fault, and it fails, so the fixture does cover it.

### All the faults (output in faults.out)
- **The first reviewer's 21 and the author's 6:** all fail, except m20. m20 is the known dead branch for a top-level variable, and m20t (that branch made to throw) also passes.
- **The last reviewer's 15 (r1 to r15):** all 15 fail.
- **The 23 checks c1 to c23** (c20 has no fault in the script): all fail.
- **My 9 new ones:** n1 to n6, n8 and n9 fail. n7 passes: it turns the type-parameter branch of `_isFunctionValue` to false, and no fixture holds `call` on a type parameter bounded by a function type.

### Other probes
- **q2:** 5 refusals, as before.
- **q4 (deletions through a helper in lib/core):** 6 of 6 refused (an alias, an extension, `?.`, `then`, a cascade, a tear-off).
- **The 13 probes of the first review:** they are now fixtures, and the fixture tests pass.
- **False refusals:** both that the last review named (the F-bound and the tear-off of `f.call`) are gone. Reading more of lib/data as screens brought no new one.

### database.md, the paragraph, sentence by sentence
Each sentence matches the code, apart from the points below.

### Must be corrected before the merge
None.

### Should be corrected, can come later
1. **Wave 4 (database.md, cell-reminders.md): the permission path is not covered.**
   - docs/step-7/cell-reminders.md line 146 says that a screen calls `await scheduler.askPermissionAndRun();` and reads `report.wantsPermission`. Under the wall, a screen cannot hold a `CellReminderScheduler` or a `CellReminderReport`: importing lib/reminders is refused.
   - D53 (d) and database.md cover only the deletions.
   - Fix: state the same pattern for this path. An interface in lib/ui or lib/core, implemented in lib/startup, carries the permission request and its report, and cell-reminders.md 146 is updated to say so.
2. **Wave 4 (database.md, "How wave 4 wires the scheduler"): the text could lead to one scheduler per deletion.** "For each deletion it opens the data, then calls runDeletion(through: (delete) => scheduler.deleteUnit…" can be read that way. The author's probe even takes a factory `Future<CellReminderScheduler> Function(OpenedData)` for each call. The scheduler is "One object for the life of the application: its passes never overlap" (cell_reminders.dart, line 92). Fix: say that the deletions use the one scheduler that also runs the passes.
3. **With wave 4 (fixtures):**
   - Add `call` torn off a type parameter bounded by a function type to form-allowed, so that n7 fails.
   - Expect p4 to break: it copies lib/app.dart by line, so wave 4's change to lib/app.dart moves its expected line (11 to 12 in my probe).
   - Remove the dead branch for a top-level variable (m20), or comment it.

### Remarks
- database.md still says "`lib/app.dart` is read as a screen with no exception". It now has one: it may build `RepositoryDeletions`. A rewording would help.
- The `deletions ?? RepositoryDeletions(...)` fallback is how both probes are written, and it would let wave 4 forget to pass the scheduler's deletions with no error. Wave 4 should make the parameter required in production, or test that the start-up passes it.

### Questions for Arnaud
None.

**Verdict for the wall: merge.**
