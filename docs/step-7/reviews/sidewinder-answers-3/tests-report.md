## Point 6 first: the rules and decision D46 (a)

lib/rules does not go against D46 (a). Nothing in lib/rules reads `required`: `grep -rn "\.required\b" lib/` finds it only in `lib/data/format` (the model and the encoder). The database and `run_closer.dart` do not read it either. On the shipped file:
- R17 (V20) and R15 (V10) **left unanswered** or **skipped**, with their required value empty (no value in the run, or a value stored empty): `judgeRun` records nothing and leaves nothing not judged. This follows D46 (a), and the tests say so in their names.
- The same steps **passed with the field empty**: the rules also record nothing. So today nothing asks for the value. D57 (c) gives that asking to the run screen of M5. These tests are named "Present behaviour, the asking is not in lib/rules".

## tools/check.sh
- First run, before any change: exit 0 (`All tests passed!`, `PASS`).
- Run after the sheet (commit 3638d4d): **exit 1**, `01:47 +3991 ~1 -9: Some tests failed.` and `FAIL: "$F" test --coverage ...`. It stops at the step of the unit tests, so the integration tests did not run. It printed no "stale reading copy", so I made no second commit for the reading copy.
- Last run, on ae2f530 with a clean tree: **exit 0**. It ends with `00:24 +4: All tests passed!` and `PASS`, and this run includes the integration tests on the Linux target (durable_saving_test and disclaimer_test).
- `python3 -I tools/gate.py M3`: `M3: 49 requirements, 0 not proven`.
- `python3 -I tools/gate.py M4`: `M4: 32 requirements, 2 not proven`. The two are PLAT-30 and PLAT-31, the same two that were not proven before my change; they belong to the reminders task.

## Worktree, commits, state
- Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_3625871a-59a-2
- Branch: worktree-wf_3625871a-59a-2, started from 0cc8de6. Checks: `--show-toplevel` is the worktree, and 0cc8de6 is an ancestor of HEAD.
- Commits:
  - 3638d4d: the sheet and its reading copy only, unchanged.
  - 0704b0c: test/rules/shipped_files_run_test.dart.
  - ae2f530: new test/rules/shipped_sidewinder_values_test.dart.
- `git status --short`: empty.
- `cmp` of each given file with the committed file prints nothing for both (cmp1 OK, cmp2 OK).

## Work list of step 3: 9 failures, all in test/rules/shipped_files_run_test.dart
1. **FIELD-35, the invented copies with every tick undecided.** It expected `metShipped` positive and got 0: no shipped file leaves a tick open any more. I renamed it "On an invented file: no shipped file leaves a tick open since 2026-12-07" and dropped the guard on the shipped files only. The guard `met` positive stays, as the other invented-file tests of the file do.
2. **FIELD-35, R22 and R23.** It expected `- Step: ? (Q44)` and the sheet now says `- Step: optional`. The test now reads the tick from the line and expects one failedStep warning at the level of the general rule of that tick, nothing not judged, and nothing when the step is passed.
3. **CELL-31, column C3.** It expected `- Limit: warning when at ? (Q46) or above 60 mV`; the sheet says `- Limit: warning when above 60 mV`.
4. **Column C1.** It expected `- Limit: ? (Q45) when at ? (Q46) or above 13 mV`; the sheet says `- Limit: critical when above 13 mV`.
   - For 3 and 4, `columnLimitOf` now reads a decided line with the words of FORMAT.md (`limitWords`), and the open-edge regex is gone. A shared helper, `holdsDecidedColumn`, checks both cells (galvanic and solid state) at half, exactly, and twice the number.
   - Above the number: one warning at the level of the line, keyed by the column, with its place (column, cell), and `numberRaises` false.
   - Exactly on the number and under it: nothing of the column.
   - Never anything left not judged, so no "at least" level.
   - Both tests are named CELL-31 with the whole sentence of L151, and the name says which part they prove. The C1 test also quotes, without naming it, the L88 sentence that the sheet gives as the origin of the critical level, and checks that the level word of the line matches it.
5. **V15 and V1.** It expected `- Value V1: number, m or ft, ? (Q41)`; the sheet says `..., optional`. `required` is now read from the last word of the line: `Known(false)`.
6. to 9. **The whole runs of L1 "on the numbers" and "at twice the numbers", on 2000-02-29.** They expected the oracle's list of open entries to be non-empty and got `{}`, because nothing is open any more. These groups no longer use `meets`. They have a new guard, `alsoHolds`, that checks for every reading of a filled column:
   - on the numbers, every answer gives nothing;
   - at twice the numbers, every answer raises and the warning is asserted.

   Tests outside test/rules: none failed. test/startup/home_cells_test.dart and integration_test/durable_saving_test.dart pass unchanged, and I touched nothing in the other task's folders. tools/content/tests passed; no test in it, nor in test/data/format or test/data/seeding, needed a change.

## Decision D54 (b), done
- The whole runs now compare the "not judged" entries by **key and place**, written `key@v<value>`, `key@c<cell>` or `key@r<row>`.
- They also **assert the warning** wherever every answer of a limit raises one. At that place there must be a warning at the lowest level of those answers or higher, and if the recorded one carries that key, its level is exactly that lowest level.
- The oracle `undecidedMet` now returns `(expected, nothing, raised)`. The new helpers are `_placeOf` and `_placeOfWarning`.
- The CELL-31 constant now holds the whole sentence of L151.

## New file test/rules/shipped_sidewinder_values_test.dart
- R15 and R17: optional steps whose text value is required, read from their lines; then the point 6 tests above.
- R12, V6 and V7 are in `- Removed:` of the sheet, and the generated file has no row, value or text with those identifiers.
- **PRE-03** (L205 quoted): R20 keeps its tick (mandatory), V14 (battery, V, optional) and its one limit. PRE-03 is in section MC of the coverage table.
- "Present behaviour, not decided": the unit of V17 is open with sidewinder.Q9, and a number stored for it is judged nothing.
- L84 and L85 are quoted without their numbers: their requirements are proven at the completion (M7).

## Faults
Each fault was made in one copy of the project in /tmp/claude-1000/s/999080772659/scratchpad/sw3-tests, restored after each run, and deleted at the end. The script and logs are faults.py, faults.log and f5b.log in that folder.

| Fault | What failed | What the first failure printed |
|---|---|---|
| F1: C1 back to a warning | The C1 test | Expected `'- Limit: critical when above 13 mV'`, Actual `'- Limit: warning when above 13 mV'` |
| F2: C1 raises at exactly 13 mV | 8 tests: the C1 test, the column guard test, 6 whole runs "on the numbers" | The line differs |
| F3: C3 raises at exactly 60 mV | 8 tests, the same way | The line differs |
| F4: C3 made critical | The C3 test | Expected `'- Limit: warning when above 60 mV'`, Actual `'- Limit: critical when above 60 mV'` |
| F5: R12 back on the sheet | The generator refused the sheet before any test ran | `check 19.twice [R20]: KISS S1.5 is cited as a whole more than once` |
| F5b: R12 back, and its source line taken off R20 so that the sheet passes | The R12 test | Expected `contains all of ['R12', 'V6', 'V7']`, Actual `[... 'R39', 'R43']` |
| F5c: a row `sidewinder.R12` put into the generated JSON only | The R12 test | `Expected: not contains 'sidewinder.R12'` |
| F6: V1 required | The V1 test | Expected `'... optional'`, Actual `'... required'` |
| F7: V20 optional | 2 tests on R17 | Expected `'- Value V20: text, none, required'` |
| F8: the tick of R22 mandatory | The R22/R23 test | Expected `'- Step: optional'`, Actual `'- Step: mandatory'` |
| F9 (code): a solid state sensor skipped on a column limit | 8 tests, of which **6 whole runs** (L1 at twice the numbers), plus both CELL-31 tests | Expected `[(WarningLevel.warning, sidewinder.C3#limits[0])]`, Actual `[]` |
| F10 (code): the warning beside a "may be higher" dropped, in `_emit` | 26 tests, **all whole runs** (the variants with a level open) | `Expected: contains a value greater than or equal to <0>, Actual: []` |
| F11 (code): the "not judged" entries kept only for cell 1 (the key survives, the place does not) | 151 tests, of which 150 whole runs | — |
| F12 (code): a required value missing on a step not passed, left "not judged" | 16 tests, among them the 4 "Follows decision D46 (a)" tests | — |

F9 and F10 are the two faults that D54 (b) says passed the whole runs before; the whole runs now catch both.

## Decisions taken
- In the FIELD-35 test on invented copies, the guard "the shipped files leave a tick open" is dropped rather than turned into "none does", following the other invented-file tests of the file.
- Only the limits of typed numbers, columns and parts get the "warning wherever every answer raises" check. Ages are left out (their warnings are cellAge and cellAgeNearing, with their own tests in r07 and r13).
- On one place, the recorded warning is the highest level raised (rules.md, R14). So the check asks for a warning at the place at the lowest level or higher, and asks for exactly the lowest level only when that warning carries the limit's key.
- I quote L88 beside the C1 test without naming its requirement, since it is about printed limits that are not about cells (D57 (d) gives it as the origin with Q45).
- I named PRE-03, because the test proves it on the shipped file.
- tools/check.sh writes /tmp/tmp* folders by itself; that is the script, not my writing.

## What I did not do
- No change to lib/ or to any sheet or reading copy. No lib/data/format comment needed rewording (D54 (c) did not come up).
- No device and no Android build.
- I did not rerun the faults against the old test file to prove again that F9 and F10 passed it; the review of round 2 records that.

## Changes needed in shared files
None.

## Questions for Arnaud
none
