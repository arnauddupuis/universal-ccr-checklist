## Review of the last task of M3 (decision D39): commit bf4fe25

I reviewed commit `bf4fe25` (base `b0aab8a`, 25 files, 7 commits) in the detached checkout `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-j-a`. My probes and copies are in `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/rv-j-code` (`src/` holds the probes, the oracle and the fault runner; `*.out.json` holds the fault results).

**Verdict: correct first.** One fix is needed before the merge: give the warning of GR12 to a cell without an installation date whatever its type, including a type missing from the frozen file and a cell whose values froze two types (B1). Everything else can merge, with the corrections of N1 to N4 before the gate of M3.

| Point | Status | Evidence |
|---|---|---|
| `tools/check.sh` | passes | exit 0. "Ran 385 tests", "Ran 18 tests", "00:42 +2261 ~1: All tests passed!", "81 suites, 1 skipped", "coverage: 6557 of 6721 lines = 97.56%", Linux integration "+3: All tests passed!", "PASS". `git status --short` empty before, after the check, and at the end. |
| `gate.py M3` | closed | "M3: 49 requirements, 0 not proven" |
| Schema, kept file, `run_hash.dart` | closed | The diff of these paths is 0 bytes. `run_hash.dart:72` hashes `warning.cause`; `migration_test` passes. |
| (a) Timed test | new defects, no shipped row reaches them | 2 of my 30 row shapes are cases that lib/rules gets right and I left out of the oracle (the default without a role, refused by the format; two open roles, N4). A time held absent, zero, 1 µs below, equal or above, minimum, maximum, default, GR10 and GR11 at each level, open or missing, and every state of the step: 0 differences on rows with one role, the shape of R46 included. Differences appear only on rows with two roles, an open kind of a duration, or a role with no duration (N1 to N4). |
| (b) Installation date | **new defect (B1)** | 640 cases. 0 differences for galvanic, solid state, open kind, with or without a manufacture date, a run dated today or in the past, GR12 at each level, open or missing, and once per cell with 2 values. 160 differences, all on a cell whose type is not in the frozen file; the two-types case was probed once. |
| (c) Zero in air | closed | 1,620 cases: V1, V2, C1, C3, C5, C6 × 0, 0.0, 0.00, -0, -0.00, 0.01, 0.001, -0.5, 45 × the cells × GR13 in 5 states. 0 differences: GR13 only for solid state AND air AND zero. Every entry other than GR13 is identical to b0aab8a, and `zeroDivisor` is kept. |
| (d) Open general rule whose value is a level | closed | GR8 and GR9 against the tick: 75 cases, 0 differences. GR5 in 5 states × 3 dates match D37 (c). GR7 open or warning: 0 differences. GR12 and GR13 open are inside (b) and (c); GR10 and GR11 open are in (a). |
| 15,900 recomputed cases | closed | 0 differences (bound 596, tol 172, lin 7,076, age 7,056). That sums to **14,900**: the brief and the author both say 15,900. |
| D37 enumeration | closed | The output on bf4fe25 is **byte-identical** to the earlier `rv-d37-code/probe.json`. Its oracle gives only the 400 known N1 cases, which D39 (7) now accepts. |
| Gate 2 | closed | The added lines of lib hold no level word, no zero and no duration. Only microseconds-per-unit and the identifiers GR10 to GR13 remain. tools/ is unchanged, so the lint got no new exception. `isZero` is a method of ExactDecimal; "-0" and "0.00" are zero (probe C). |
| `shipped_levels_test` | closed | Each level word of GR10 to GR13 changed in a copy of the sheet, then regenerated: it fails 4 times out of 4 ("Expected … warning / Actual … critical", and so on). |
| `data_drives_warning_test` | closed | I fixed each level in the code, not in the decoded copy: it fails 4 times out of 4 ("cell-types.GR1x: the judgement moves with it"). |
| Record (item 4) | closed | Faults F15, F16 and F17 each fail `closing_record_test`; F18 (the wire word) fails 27 tests. Each new row is distinct (2.4.1, 2.4.2, 2.4.4). |
| N1, N2, N3, N4, N6 (code review) | closed | 2.4.4 is rewritten and R7.62 added. `candidates`, `readLevelRule` and the two reasons have no reference left. N3: `shipped_files_run_test.dart:532`. N4: R8.35 and the "hardware open" variant. D38 (C) and (F) are cited; "never applied" is gone. |
| F1 to F4 (domain check) | closed | F1 is D39 (6). F2: database.md points to 2.4.4, and 2.4.4 names M4. F3: the "any entry not judged…" sentence. F4: R7 rule 3 now covers the time before. |
| Rows of rules.md | closed | 252 rows before, 297 after: 45 added, 11 changed, none removed. All 45 have a test under test/rules. |
| Quotes | closed | Every new quote of REQUIREMENTS.md, of D39 and of Arnaud's answer is found word for word with `grep -F`. |
| Loosened tests | closed | `run_closer_test` still asserts that something is not judged. The diffs of `closing_record_test` are re-indentation; the removed lines of `shipped_files_run_test` belong to the old oracle, which a new one replaces. |
| Sheet fingerprint | closed | sha256 is b57fa65c…eea052, the same as in the brief. |
| `judgeRun` never throws | closed | 103,343 probe cases plus 6 runs with every part open at once, a held of -5 s, 0 and 1 h, and an open role with no duration: no throw, and the same result twice. |

## Blocks the merge

**B1. A cell without an installation date gets no GR12 when its type is not in the frozen file, or when two of its values froze two types.**
- **What the code does:** `judge_run.dart` `_judgeCells` stops at `cellTypeUnknown` or `cellTypesDiffer` before it calls `judgeCellAge`. The author wrote this narrowing as his own decision 9.46.
- **What it contradicts:** D39 (4) says "gets its info whatever its type". The brief, item C, says "once per cell, whatever the type of the cell". REQUIREMENTS.md L135: "A cell without an installation date gets a warning that says so."
- **Probe:** 160 differences of the form `{'kind':'CT99','inst':'no',…} → ['nj -/cellTypeUnknown @R1.V1 c1']`, where my oracle expects `info/cellInstallationDateMissing`. Two frozen types give `['nj -/cellTypesDiffer @R1.V1 c1']` and nothing else.
- **Reach, today and later:**
  - The frozen copy holds only the shipped cell types (`frozen_copies.dart:170`, `cellTypes: shipped.cellTypes`).
  - Seeding marks a type retired when a later shipped file drops it (`drift_local_database.dart:1611-1614`, decision D32), and the cell keeps that type.
  - So after such a content update, a cell without an installation date records no warning at all.
- **Correction:**
  - In `_judgeCells`, give GR12 through `judgeEvent` for a cell of the input with no installation date before the type checks, beside `cellTypeUnknown` or `cellTypesDiffer`.
  - Add rows to R7 for an unknown type and for two types.
  - Rewrite 9.46.
  - GR7 does the same thing today, which predates this task; correct it in the same place.

## Does not block the merge

No shipped row reaches N1 to N3. The only shipped rows with a role or a duration are R35, R37 and R46: each has one role, and every kind is decided (GR1 and GR2 included). Each of these defects says less than every answer, against D37.

**N1. A row with two roles: GR11 always wins, whatever the levels.** Before the gate of M3.
- **What the code does:** `_judgeHeld` contains `if (raised != stoppedCheckLevelRule) raised = rule;`, so GR11 is taken as soon as a check is short.
- **What it contradicts:** rules.md R11 rule 6, the author's 9.43 ("the highest level") and D36. D39 (2) does not settle a row with two roles.
- **Effect:** with GR10 decided at warning and GR11 open, the code records info, while every answer gives at least warning. 560 cases (GR10 above GR11, or GR11 open).
- **Correction:** under each answer, take the higher level among the short roles.

**N2. A role whose duration is open, beside a role that is short, loses "is it higher?".** Before the gate of M3.
- **Example:** at the shipped levels, a row [negativeCheck, preBreathe] with the check's duration open and a short time held records `warning/timedTestStopped/GR10` with no entry beside it. The check could make it critical.
- **What it contradicts:** D37 (c), and the sentence of 2.4.4 "with no such entry beside it, has the level of every answer". 669 cases.
- **Correction:** return the open duration as a "may be higher" entry with its question.

**N3. A duration whose kind alone is open is "not judged".** Before the gate of M3.
- **What the code does:** an open kind on the row or on a default rule gives "not judged". R11.40 pins this, and so do my row probes: `held 10 s of 13 s → nj GR11/trial.Q60`.
- **What it contradicts:** D39 (1), "whatever the kind of that duration". Both answers agree, so D37 (b) records GR11 below the number and nothing at or above it.
- **Correction:** do not stop on an open kind when judging a time held, and correct R11.40.

**N4. Smaller points, none recorded.** Nothing, or M5.
- **No duration on the row:** a pre-breathe with a time held gives `nj GR10/generalRuleMissing` instead of nothing. An open role with no duration and a long time held gives an entry not judged where every answer gives nothing. The cause is `resolveDuration(row, preBreathe)`, which looks for a default the pre-breathe has none of, against R11 rule 1. This existed in the resolver before; it now surfaces in `judgeRun`.
- **Two open roles on one row:** their answers include the same role twice, which the format forbids ("none twice"). This gives a lower level, or an entry not judged where every valid answer raises.
- **Two general rules with one question:** the entry not judged is duplicated, and `what` names GR8 for a mandatory step.

**N5. Wording.** Nothing.
- The "15,900" of the brief and of the author's report is 14,900.
- The four new patterns of `shipped_levels_test` fix the level word, as the older claims do. A sentence of REQUIREMENTS.md changed in a copy makes the test fail at the quote: "Expected: contains 'A timed test stopped …'".

## My faults (item 5)

The tests ran were test/rules and test/data/repositories. Every fault failed at least one test:

| Fault | Fails |
|---|---|
| F1: time held rounded to whole seconds | R11.28, real R46 |
| F2: default duration not used | R11.13, GR11 probe, closing record (17 tests) |
| F3: GR11 chosen by the kind of the duration | R11.13, R11.33 (15 tests) |
| F4: GR12 given again for each value of the cell | R7.58 only |
| F5: GR13 in oxygen | R4.26, R8.7 |
| F6: open general rule recorded at the middle level | 20 tests |
| F7: question of the tick or role dropped when a general rule is open | R10.13, R10.16, R11.37, … (18 tests) |
| F8: zero tested on its text | R4.22 |
| F9: time held judged only on a passed step | R11.33, R11.42 |
| F10: a time held equal to its duration counted as short | R11.14, R11.27 |
| F11: the pre-breathe takes GR11 | R11.32 |
| F12: an open kind taken as galvanic | R4.27 |
| F13: no GR12 for a solid state sensor | R7.53, CELL-33 real |
| F14: a negative reading taken as zero | R4.24, R1.14 |
| F15, F16, F17: wrong cause written in the record | closing record |
| F18: wire word changed | 27 tests |
| F19: early return when the file has no air levels | R4.33 |

F20 changed nothing in the code. It was a control that the harness reports a pass, and it did.

## Requirements without a test, and gaps of the trace

None: 49 requirements, 0 not proven. Section 4 of the trace has no open gap on these four sentences: G11, whether the time held is recorded, is now answered by L92, and G23 by L151.

## Not reviewed

- The texts a diver reads, and what he is told on the real files (the domain-checker's work).
- Any device part of the gate of M3: not run, for the device-tester.

## Questions for Arnaud

None.
