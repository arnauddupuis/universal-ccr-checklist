## Review of the last round of M4 wave 2, tasks E and F (decision D48)

**Verdict in short:** F can merge. E has one small blocking point: the wall test misses the plain form of an export of the layer, and a sentence this round added to database.md says it catches it. The code of E is right. The fix is a few lines, or that sentence can be cut back.

### What I reviewed
- **E:** checkout `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-e-writes`, HEAD 802ba39. That is a clean merge of main 4a9c28d into the round commit eee34cd.
- **F:** checkout `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-f-code`, HEAD ce3e893. That is a clean merge of 4a9c28d into 23a0e53, and the round is b1dc117..23a0e53.
- Both merges have an empty `--cc` diff, so nothing was resolved by hand.
- Files touched:
  - E: database.md, lib/data/repositories/*, and tests under test/data/db, test/data/repositories and test/startup.
  - F: cell-reminders.md, lib/reminders/cell_reminders.dart, test/reminders/*.
  - Neither touches lib/data/db, the schema, the kept files, the pinned interface list or lib/rules.

### tools/check.sh
| | Result | Exit | `git status --short` before / after |
|---|---|---|---|
| E | `PASS`; unit and widget tests "00:31 +2692 ~1: All tests passed!"; coverage 97.52%; integration "00:28 +4: All tests passed!" | 0 | empty / empty |
| F | `PASS`; unit and widget tests "+2771 ~1: All tests passed!"; coverage 97.85%; integration "+4: All tests passed!" | 0 | empty / empty |

- `python3 -I tools/gate.py M4` prints "32 requirements, 12 not proven" on both. That is the state of the whole milestone, not of this round.
- **Not run:** the device part of the M4 gate (`integration_test/cell_notification_test.dart`). It is for the device-tester.

### Branch E

**1. The wall (D48 (a)): closed for the names and the fields. Not closed for exports.**
- With the probes under lib/ui of my copy:
  - e, g and the editor's cast probe are refused by the analysis: "The getter 'database' isn't defined for the type 'DatabaseUnitsRepository'", and the same for Settings, Catalogue and CurrentCellTypes. They are also refused by the source test.
  - f compiles and is refused only by the source test ("probe_f_open.dart -> DatabaseApplicationData").
- Faults in the code:
  - Caught: a public getter on DatabaseUnitsRepository; a new repository file with a public `LocalDatabase` field; a screen that names `OpenedData`.
  - **Not caught:**
    - cf1: a new file `lib/data/repositories/zz_new.dart` holding `export '../db/local_database.dart';` with no `show` clause. The test passes (exit 0), yet this exports `LocalDatabase` and every refusal of the layer.
    - cf4: an export through a `package:` address. The test passes.
    - cf3: `typedef Layer = db.LocalDatabase; Layer get database`. The test passes.
    - cf7: `(db.LocalDatabase, int) get pair`. The test passes.
- Faults in the test's own patterns (tf1 to tf6: `OpenedData` dropped from the list, `LocalDatabase` dropped from the never-exported list, comments kept, `get` dropped from the regex, only the editor file read, screens limited to lib/ui): each makes a test fail.
- Comments and strings: a name inside a comment is ignored, as it should be. A name inside a string is refused, which is harmless.
- Ways for a screen to reach the layer without naming anything (both compile and pass the wall test):
  - r1: `final dynamic opened = await (data as dynamic).open(); await opened.database.cancelRun(1);`
  - r2: `import '../../startup/start_up.dart'; … final opened = await app.data.open(); await opened.database.deleteUnit(1);`. `StartedApplication.data` is a public field typed `DatabaseApplicationData` (lib/startup/start_up.dart:58), and the type is inferred.
- `test/startup/application_data_test.dart`:
  - It now proves that the settings write into `opened.database` (setName, then read back).
  - The units are shown reading rows whose ids equal those of `opened.database`. A second database seeded the same way would give the same ids.
  - The identities of the shared `CurrentCellTypes` and of the settings' `units` are no longer asserted. No behaviour depends on them, so this is a remark.

**2. deleteCell and "a row that is gone" (D48 (b)): closed.**
- n2 fails both new tests: the one at the layer in units_cells_settings_test and the one in the repository in units_repository_test.
- n14 fails "a row that is gone … typed exception".

**3. Whole counts (D48 (c)): closed.**
- My probe after `editNumber(LV2, 12.0)` printed:
  - "stored value 12.0 scale 1"
  - "asTheyApplyNow number 12 scale 0"
  - `parseCanonicalDecimal('12.0')` = null
- So no path of the application gives the rules a scale above zero:
  - The stored row (12.0) reaches the home screen and the scheduler only through `frozenCopiesOf`. That encodes in canonical form and then decodes.
  - The decoder refuses "12.0" (`canonicalDecimalPattern`, format_values.dart:197). That covers a file from an earlier build and an import.
- The new test hands the rules a file built in memory, which the application cannot produce. That is what D48 (c) asks, and G6b and G6d each fail it.
- `knownQuantityAndUnit` throws a `StateError`. Its inputs come from `ShippedLevelRow`, which is built from decoded shipped content, so a decoded file cannot reach the throw.
- Two faults on the changed lines of `editNumber`, which I adapted, fail tests: G5 (no whole-count check) and G6c (months only).
- The author's fault c4 (the unknown word skipped): I did not rerun it.

**4. A number given again after a deletion (D48 (d)): closed.**
- The units review's probe now prints "delete o1b (highest id 4) … new cell gets id 4 (reuses: true)" and "stale screen setRemovalDate(o1b) => OK; that cell now on unit 1".
- The schema matches what database.md and the comment on `UnitsRepository` now say: `cells.id` and `units.id` are `INTEGER NOT NULL PRIMARY KEY` without AUTOINCREMENT; `cell_notifications.id` has AUTOINCREMENT.

**5. Nothing broken: closed.**
- n1 to n15, with the patterns moved to `_database.` and `_content.`: all fail a test except n5.
- G1 to G18: all fail a test except G4, G11, G14, G16 and G18.
- The survivors are the same as in the earlier reviews, each accepted there: n5 is the redundant explicit DELETE; G11, G14 and G18 cannot be reached from a decoded file; G4 is the layer refusing the same edit; G16 has no race test.
- One fault no longer applies: G6 targets old `editNumber` lines that are gone. G6c replaces it.

### Branch F

**6. The cancel before the forget (D48 (f)): closed, with one gap in the tests.**
- In the error path, `rethrow` sits in the outer catch, so the first error goes on even when the cancel throws.
  - f2 (the cancel's error not ignored) and f8 (the cancel's error replacing the first) each fail "the cancel after the error throws too".
  - N7, adapted, fails "two levels of one cell".
- The reviewer's probe: every E branch prints `displays={2: 1}`, one display. The branches are ScheduleNew-schedule, ScheduleNew-passed-show, ShowNow-M0, ShowNow-listed, ScheduleAgain-schedule and ScheduleAgain-passed-show.
- I found no sequence with a single failure that shows a reminder twice beyond the two the document already names (R prints `{1: 2}`, the race).
- I found no single failure that records a reminder as shown that was never shown.
- What the cancel adds:
  - If the cancel succeeds and the forget then throws (a database error) in ScheduleAgain, an alarm that was set correctly is removed and the row stays scheduled.
  - If its moment passes before the next pass, it is recorded as shown but was never shown.
  - This needs two failures. Before this round, the old alarm stayed in place in that case.

**7. The accepted case (D48 (g)): closed.**
- The test is named exactly "present behaviour, accepted for M4 (decision D48 (g)): …".
- `zz_rc_moved_test.dart`, run beside it, prints "fail=true … rows [c1 LV21 2024-11-01 shown] … shown 0", which is what the test asserts.
- A fault that sends the moved day (Tc M4, `news.add(ShowNow(facts))` with no condition) fails it: "Expected: <0> Actual: <1>".
- Section 3 says nothing that the code does not do.

**8. Nothing that was right moved: closed.**
- Product probe: "CASES 1680 FAILURES 130". plain 0, deadAlarm 0 and revokeAfterFire 0; firedWhileRevoked 110 and grantLater 20. The list of failures is line for line the same as the review's product.out.
- Days: "comparisons: 953, differences: 0". expected.json, regenerated from the shipped cell-types.json, is byte-identical to the author's.
- Faults on the changed lines:

| Fault | Result |
|---|---|
| f1, no cancel | 5 tests fail |
| f2, the cancel's error not ignored | 1 fails |
| f3, forget before cancel | **0 fail** |
| f4, cancel of the wrong key | 6 fail |
| N7 | 1 fails |
| f6, wrong id in showNow | 2 fail |
| f7, wrong id in schedule | 4 fail |
| f8, the cancel's error replaces the first | 1 fails |

### Findings

**Must be corrected before the merge**
- **E-M1.** The wall test does not see an export of the layer that has no `show` clause, nor one through a `package:` address (faults cf1 and cf4, test exit 0).
  - `_layerExports` (screens_reach_the_repositories_test.dart) only matches `export '../db/local_database.dart' show …`.
  - The sentence added to database.md says the test fails when a repository file "exports `LocalDatabase` or a refusal of the layer". For the plain export, which is the ordinary form and not one of the four bypasses of D48 (e), that is false.
  - Fix: resolve the address the way `_resolved` already does, and refuse any export of a `lib/data/db` file that has no `show` clause or has a `hide` clause. Add cf1 and cf4 as fixtures of the test.
  - If you prefer to put this in task G along with D48 (e), cut that sentence of database.md back to "an export with `show`", and E can then merge.

**Should be corrected, can come later**
- **E-S1** (task G of wave 3, D48 (e)): r1 (a dynamic call), r2 (the inferred type from `StartedApplication.data` in lib/startup/start_up.dart:58), cf3 (a typedef) and cf7 (a record) get past both the analysis and the test. Recommendation:
  - Read static types with the analyzer package: no expression under the screen folders whose type is `LocalDatabase`, `ShippedContent`, `OpenedData` or `DatabaseApplicationData`.
  - Enable the `avoid_dynamic_calls` lint.
  - Refuse an import of `lib/startup/start_up.dart` under the screen folders.
- **F-S1** (the next touch of the scheduler, in wave 4): no test holds the order that D48 (f) sets; fault f3 (forget before cancel) passes every test. Add a test where the forget throws after the phone's error: the cancel was called first, and the forget's error goes on.

**Remarks**
- **E:** the 12.0 test could say in its comment that no application path produces the file it builds, since the decoder refuses a non-canonical number. application_data_test does not prove that `units` sits on `opened.database` itself (equal ids only).
- **F:** cell-reminders.md, section 3 should name the two-failure case where the cancel succeeds and the forget throws. That case loses a reminder that was correctly scheduled, against the rule "never records shown for what was not shown". It is covered today only by "as after a crash".
- **F:** if `show()` posts and then throws, the cancel takes the notification out of the shade and the next pass shows it again: two sounds from one failure. That is the same count as before the round, and unlikely with `PluginNotifications.show`.

### Requirements and the trace
No requirement is added or removed by this round. gate.py reports M4 at 32 requirements with 12 not proven on both branches, which is the state of the unfinished milestone.

### What I did not review
- The device part of the gate.
- The rest of waves 1 and 2 outside these two diffs.
- Fault c4 of E, which I did not rerun.

My scripts and their outputs are in `/tmp/claude-1000/s/825097398976/scratchpad/rl-m4w2/` (`scripts/wall_faults.py`, `scripts/old_faults.py`, `scripts/f_faults.py`, `wall_faults.out`, `old_faults.out`, `f_faults.out`, `fprobe/`). The project copy is deleted.

### Questions for Arnaud
none

E: do not merge yet
F: merge
