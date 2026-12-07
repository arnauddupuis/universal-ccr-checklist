## Result

`tools/check.sh` printed PASS and exited 0 on my last commit `b8d8550`, and the tree is clean afterwards. All seven tests that failed now hold their rule again: on invented copies of the shipped files, because no shipped file leaves those cases open any more. New tests hold what Arnaud's answers decided, on the real generated Sidewinder file. lib/ was not changed and showed no defect on the newly decided values.

## Evidence

**`tools/check.sh` on `b8d8550`**, last lines (`/tmp/claude-1000/s/825097398976/scratchpad/sw-tests/check3.log`):
```
00:26 +4: All tests passed!
PASS
exit=0
```
The run before the commit had the same content and also passed (check2.log): `test report: 87 suites, 1 skipped test(s), 1 allowed`; `coverage: 7595 of 7777 lines = 97.66% (minimum 85%)`; the Linux integration tests printed "All tests passed!"; PASS, exit 0. The script runs the integration tests itself.

**`python3 -I tools/gate.py M3`**: `M3: 49 requirements, 0 not proven`, exit 0.

**`python3 -I tools/gate.py M4`**: `M4: 32 requirements, 13 not proven`, exit 1. The 13 are PLAT-21, PLAT-30, PLAT-31, CELL-05b, CELL-06, CELL-07b, CELL-11c, CHK-01d, CHK-01e, CHK-01f, CHK-17, CHK-18 and CHK-19. I touched no M4 number: the test file names exactly the same requirement numbers before and after (CELL-33, CELL-34, FIELD-35, FIELD-39, FIELD-57, FIELD-58), checked with `git show HEAD:…` against the file.

**Git**
- Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/agent-ad45c2f22487bd4ee`
- Branch: `worktree-agent-ad45c2f22487bd4ee`
- Started from `a339bbb`.
- Commit `8f7e36e`: "The Sidewinder sheet with Arnaud's answers applied, as the main session gave it" (the two files only).
- Commit `b8d8550`: the tests, `docs/step-7/rules.md` and one comment.
- `git status --short`: empty.
- `cmp` of the two sheet files against the two given paths: no difference for either (`same1`, `same2`).

## What no shipped file leaves open any more

I read the markers left in the generated files. Sidewinder still leaves open only units, types and `required` of some values (Q9, Q10, Q19, Q41, Q43). The cell-types file leaves open LV8 (Q2) and WP2 `shown` (Q3). The app-texts file leaves nothing open. So every proof below moved to invented copies, built in memory from the generated file and never written. They use the invented question `<model>.Q99`, and a new test, "the invented question of the copies made in memory is asked by no shipped file", holds that no shipped file names it.

## The seven tests (all in `test/rules/shipped_files_run_test.dart`)

1. **FIELD-35, failed step with an undecided tick**
   - Held: rules.md R10 and D36 (1) / D37 (c). The lower of the GR8 and GR9 levels is recorded, and "not judged" is left with the question of the tick.
   - Now: same assertions, run on the shipped files plus copies whose ticks are all made undecided. The name starts "On an invented file: no shipped file leaves this open since 2026-12-06".
   - Fault F1 (in lib, an open tick gets only the answer "mandatory"): this test fails, `Expected: WarningLevel.warning | Actual: WarningLevel.critical`.

2. **FIELD-39, printed limit whose side is undecided**
   - Held: rules.md R5, case (d). It stays not judged also at half and at twice the number.
   - Now: shipped files plus copies whose battery bounds have the side made open, alone or together with the edge. The name is marked as an invented file.
   - Fault F4 (in lib, an open side gets only the answer "low"): this test fails, and 54 whole-run tests fail with it.

3. **Duration whose only open part is "keep going"**
   - Held: rules.md R11, rules 1 to 4.
   - Now: shipped files plus copies with "keep going" made open, with roles as given and with roles made open. It now also counts that a row with an open role is met. The name is marked.
   - Fault F6 (in lib, an open "keep going" becomes "not offered"): this test fails, `Expected … KeepGoing.notDecided, sidewinder.Q99 | Actual … KeepGoing.notOffered`.

4. **FIELD-57, R46 with its role open**
   - Held: R11 rule 6 and D37 (c). The GR10 level is recorded and `nj GR11/<question> raise` is left.
   - Now: a copy of the real file with R46's role made open. Both levels are read from the cell types file, and the test checks first that GR10 is below GR11. The name is marked.
   - Fault F8 (in lib, an open role gets only the answer pre-breathe): fails, "Actual: ['warning/timedTestStopped/cell-types.GR10 @sidewinder.R46'] … shorter than expected".
   - Fault F7b (in lib, the pre-breathe takes the checks' level): fails this test and new test (d) below.

5. and 6. **Whole runs of sidewinder.L1 on 2000-02-29, failed and passed**
   - Held: a guard that the comparison of the oracle with `judgeRun` is not empty. On that date, before the dates of the cells, only the battery limit with its side open gave it.
   - Now: the shipped runs keep the full comparison, and keep the non-empty guard on the other two dates (through LV8, Q2). On 2000-02-29 the guard moved to a new invented variant: "its side and its edge open in one word, as the Sidewinder draft wrote V14 until 2026-12-06 (on an invented file: no shipped file leaves this open since 2026-12-06)". It is asserted on every date for every list holding such a limit.
   - Fault F9 (in the test support, a whole run types no battery value): exactly the four 2000-02-29 runs of that variant fail, `Expected: non-empty | Actual: {}`.

7. **"the variants decode, and there are some of each kind"**
   - Held: the battery variants exist.
   - Now: where the side of a battery bound is decided, the variants use the invented question; there is a fourth variant (the one-word variant above); and the test also requires that variant to exist.
   - Fault F10 (the old rule: variants only where the side is open): fails, `Expected: non-empty | Actual: []`.

## New tests on the real generated file

Each is marked "draft sheet, not validated". Each checks that its sheet line is in the row's block of `docs/content/sidewinder.md`, and reads the expected values from that line or from the file.

- **(a) FIELD-35: R15, R16, R17 and R46 are optional** ("- Step: optional", Q14 and Q27). Failed, each gives exactly one warning at the GR8 level, keyed GR8, and nothing is left not judged. It also quotes L93 "The step can stay unticked when the checklist is completed", without its number.
  - Fault F2 (generated copy, R15 made mandatory): `Expected: Known[Tick.optional] | Actual: Known[Tick.mandatory]`.
  - Making R46 mandatory instead stopped the copy from decoding at all (a failure at loading), so I used R15.
- **(b) R47 is a reminder** ("- Kind: reminder", Q29). It has no tick. An answer failed and held short on it is judged nothing, while the same answer on R46 is judged. It quotes L100 without its number.
  - Fault F3 (in lib, a row without a tick is judged as mandatory): `Actual: ['critical/failedStep/cell-types.GR9 @sidewinder.R47']`.
- **(c) FIELD-39: battery V14** ("- Limit V14: warning when at or below 1.25 V", Q17). The line is parsed with the words of FORMAT.md, "Limits", and the level, side, edge, number and unit are compared with the file. Half the number and the number itself raise one warning at that level; twice the number raises nothing; nothing is left not judged.
  - F5 (generated copy, edge false): `Expected Known[true] | Actual Known[false]`.
  - F5b (generated copy, level critical): `Expected Known[warning] | Actual Known[critical]`.
- **(d) FIELD-57: R46 is the pre-breathe** ("- Role: pre-breathe", Q27) with "- Duration: 5 min, minimum, keep going yes" (Q28). `resolveDuration` gives exactly that line, with keep going offered. Held 3 min, the whole judgement is one GR10 warning; held exactly 5 min, nothing.
  - F7 (generated copy, keepGoing false): `Expected … KeepGoing.offered | Actual … KeepGoing.notOffered`.
- **Guard on the invented question.** Fault F11 (a copy naming `sidewinder.Q99`): `Expected: not contains '"sidewinder.Q99"'`.

All faults were made in a scratch copy of the project and run with `faults.py`, which restores the file after each fault; the output is in `/tmp/claude-1000/s/825097398976/scratchpad/sw-tests/faults.log`. The copy is deleted.

## Sentences corrected

**`docs/step-7/rules.md`** (prose only, no R-numbered table row):
- 2.4.4 "At least": "(the real `sidewinder.R46`)" now says R46 was this case in the draft until 2026-12-06.
- The R5 table, row "the role of a row…": "the real `sidewinder.R46`" now says it is an invented copy since then.
- R5: the paragraph "The real Sidewinder battery…" is now in the past tense, with where the case is held now.
- R5.19 note: "the Sidewinder battery of the draft until 2026-12-06".
- R11 rule 6: "the real `sidewinder.R46` is that case" now says it is held on an invented copy since Q27.
- Decision 9.32: R46's role "was `? (Q27)` in the draft until 2026-12-06".
- Section 8: the paragraph and its three bullets are rewritten. They say what each case was, where it is held now, and what the sheet says today. They also say that only Q9, Q10, Q19, Q41 and Q43 remain open in the file. That V15 with its type open (Q19) still gives `nj -/sidewinder.Q19` (R5.17) was checked with a probe run on the generated file.

**`test/data/format/real_cases_test.dart`**: the header comment now says its blocks are the sheet as it stood before the answers of 2026-12-06, kept as an invented draft. Nothing in lib/ named these questions.

## Decisions taken
- The invented question is `<model id>.Q99`, the same form as the existing `cell-types.Q99`. A test holds that no shipped file names it.
- FIELD-12 (M7) and FIELD-55 (M5) are quoted but not named in the new tests. A rules test does not prove what the completion or the run screen must show, and naming them would let `gate.py` count them as proven (the same reasoning as D41 (m)).
- The expected values are parsed from the quoted sheet line, using FORMAT.md's own table of words for limits, never typed separately.
- On 2000-02-29 the shipped whole runs keep their full comparison but no non-empty guard. That guard now lives in the invented one-word variant.

## What I did not do
- I did not edit the sheet, its reading copy, FORMAT.md, tools/content, REQUIREMENTS.md or lib/.
- No changes are needed in shared files.

## Questions for Arnaud
None.
