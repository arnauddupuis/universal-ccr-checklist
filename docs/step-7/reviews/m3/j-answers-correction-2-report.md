## Second correction round of the D39 task (M3): all six points are corrected

Nothing stopped the round. All six points have rows and each fault fails them. No probe output that was right has moved.

### Evidence
- **`tools/check.sh` on a6224fc:** exit 0. The last lines are `00:20 +2321 ~1: All tests passed!`, `00:18 +3: All tests passed!` and `PASS`. The one skipped test is the light-theme test, which is in the allowed list, as before. Log: /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/m3-j-corrections-2/check2.log
- **`python3 -I tools/gate.py M3`:** `M3: 49 requirements, 0 not proven`.
- **`sha256sum docs/content/cell-types.md`:** `b57fa65c479e68e7e12b420668fb2fe435dbf0e954e184711c86867db3eea052`, unchanged.
- **Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_5516d01e-e1a-1, branch `worktree-wf_5516d01e-e1a-1`.
  - Started from 55c0a6d. The branch-name and ancestor-of-main checks both passed.
  - Commits (new commits only, no amend, no merge, no push): 2e83302 (the six points), then a6224fc (R11.60 corrected, see "Decisions taken").
  - `git status --short`: empty.

### The six points
1. **Corrected (2e83302, a6224fc).**
   - Fix: in `lib/rules/events.dart`, an open part whose level rule cannot be read (GR10 or GR11 absent, or of another form) now gives "not judged", wouldRaise true, with the question of the open duration.
   - R11.58: GR11 absent, the negative check's duration open (`trial.Q35`) → `info GR10` and `nj GR11/trial.Q35 raise`.
   - R11.59 (the mirror): GR10 absent, the pre-breathe's duration open (`trial.Q37`) → `warning GR11` and `nj GR10/trial.Q37 raise`.
   - R11.60: GR11 made critical on the file of R11.59 → `critical GR11` and `nj GR10/trial.Q37 raise`. The entry is also given at the highest level.
2. **Corrected (2e83302).** Rows R11.61 (a negative check with no duration, held 12 s → warning GR11) and R11.62 (the positive check, the same). Both are under FIELD-10 and quote L91.
3. **Corrected (2e83302).**
   - R7.68: CT99, no dates, two values about cell 1 → one GR12 and one GR7. Each value also gets its own `cellTypeUnknown` entry, as before this round (probe E3 at 55c0a6d).
   - R7.69: two types, no dates → one GR12, one GR7 and one `cellTypesDiffer`.
4. **Corrected (2e83302), as wording.** R11.55, R11 rule 6 and 9.53 now say that a draft may hold more open roles than there are roles left, that every answer is judged, and that each takes the higher level of its short roles.
   - I checked the decoder claim myself: `lib/data/format/model_decoder.dart` line 629 refuses only `roles.toSet().length != roles.length` (`roleTwice`).
   - The decoder is not changed.
5. **Corrected (2e83302).** R11.63: [negative check, pre-breathe] both short at equal levels → the key is GR11. R11.64: [negative, positive, pre-breathe] with the two checks' durations open (Q35, Q36) and the pre-breathe short → one entry per question.
6. **Corrected (2e83302).**
   - Fix: in `_resolve` of `lib/rules/durations.dart`, a `DefaultDuration` whose role is not a check now gives `NoDuration`, as `timeToReachAs` does.
   - Row R11.65 is in the table of `resolveDuration`.
   - The same sentence is now in rules.md 2.6 (the row of `resolveDuration`), R11 rule 1 and 9.53, where M6 will read it.

### Rows
- **Changed:** R11.55 (its words only).
- **Added:** R7.68, R7.69, R11.58 to R11.65.
- **Text of rules.md:** R7 rules 6, 7 and 10; R11 rules 1 and 6; 2.6; 9.43 (names R11.63); 9.48; 9.53; a new "Corrected on" paragraph.

### Faults
Each fault was made in a copy of a6224fc in the scratch folder, with `flutter test test/rules test/data/repositories`, and the copy was restored after each. Results: /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/m3-j-corrections-2/faults2.json.out.json

| Fault | Exit | Rows that failed | What the test printed |
|---|---|---|---|
| P1a (mine): point 1 reverted | 1 | R11.58, R11.59, R11.60 | `Actual: ['info/timedTestStopped/cell-types.GR10 @R12']`, the entry is missing |
| P1b (mine): the "unless highest" exception put back | 1 | R11.60 | `Actual: ['critical/timedTestStopped/cell-types.GR11 @R12']` |
| F2'' (the reviewer's) | 1 | R11.61, R11.62 | `Expected: ['warning/timedTestStopped/cell-types.GR11 @R12'] Actual: []` |
| M1 (the reviewer's) | 1 | R7.68 | GR12 given a second time where GR7 was expected |
| M1b (mine), the per-value repeat in the two-types branch | 1 | R7.65, R7.67, R7.69 | a missing-date warning given a second time |
| P4 (mine): the old words of R11.55 put back in rules.md | 1 | `table_sync_test` ("the rows that ran are the rows of the document…") | `Expected: empty` |
| M6 (the reviewer's) | 1 | R11.63 | `Actual: ['warning/timedTestStopped/cell-types.GR10 @R12']` |
| M8 (the reviewer's) | 1 | R11.64 | the entry of `trial.Q36` is missing |
| P6 (mine): point 6 reverted | 1 | R11.65 | `Expected: 'none' Actual: 'not decided generalRuleMissing'` |

M1 changes only the unknown-type branch, so it cannot reach a cell with two types. That is why M1b exists.

### Probes rerun
The probes were run from copies in the scratch folder: one copy at 55c0a6d, one at a6224fc.
- **At 55c0a6d:** the 7 domain probe outputs are byte-identical to the reviewer's `rv-j-corr/dom`.
- **On a6224fc against 55c0a6d:**
  - d37, duration, j, j-variants, ordinary, partial and probe: identical, line for line.
  - The recomputed cases of /tmp/claude-1000/rc-m3-code: bound 596, tol 172, lin 7,076 and age 7,056, 0 differences. The output file is byte-identical.
- **The reviewer's `rvc_edge_test`** differs only on the lines this round meant to change:
  - The 4 lines E1 and E2 with GR11 or GR10 "missing" or "number": each now ends with `nj …/trial.Q35 raise` or `nj …/trial.Q37 raise` (point 1).
  - The line `E6 resolveDuration pre`: it now reads `NoDuration[]` and no longer `DurationNotDecided[generalRuleMissing]` (point 6).

### Decisions taken
- **9.48 completed: the entry carries the question of the open duration** (`o.why`), the same choice as R11.56. The sheet must answer that question before anyone can tell whether the role is short.
- **9.48: the entry is given even when the warning is already at the highest level (R11.60).**
  - At 2e83302 I had made an exception for a critical warning.
  - I removed it in a6224fc after a probe in the copy: with the pre-breathe's duration decided at 20 s (GR10 absent, GR11 critical, held 12 s), the code gives `nj cell-types.GR10/generalRuleMissing` and no warning. A short role whose rule cannot be read is not judged.
  - So a bare "critical" would not be what every answer gives.
- **Point 4 handled as wording, not as a decoder check.** `lib/data/format` is not mine.

### API changes for M6
- `resolveDuration` now gives `NoDuration` for any `default` that resolves to the pre-breathe. Before, it gave `DurationNotDecided(generalRuleMissing)`.
- This covers the named shape: [negative check, pre-breathe] with one `default` without `for`, asked for the pre-breathe.
- It also covers a [preBreathe]-only row with `default`, and a `default` with `for` the pre-breathe. The decoder already refuses both of these (`defaultWithoutRole`, model_decoder.dart lines 862 to 876), so they exist only in a model built in memory.
- No signature changed.

### What I did not do
- I added no decoder check, and did not touch `lib/data/format`, `docs/content/**`, `tools/check.sh` or any generated file.
- I did not rerun the first reviewer's oracle of `j_probe_test`. Its expectations for an unreadable rule predate point 1.
- I did not act on the reviewer's point 7 (wording, nothing to do).
- No shared files need changing.

### Questions for Arnaud
None.
