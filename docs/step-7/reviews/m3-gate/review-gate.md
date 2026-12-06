## Review of the gate of M3: main at d8cd753

**Verdict: the gate is met.** Command 1 and command 2 both exit 0. All 49 requirements are proven, each line of row M3 fails when a fault is made against it, all six points of the last round are closed, and nothing that was right has moved. I found five things that do not stop the gate.

**What I reviewed**
- Commit d8cd753 (main), in the detached checkout `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m3-gate`.
- Every fault was made in a copy: `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/gate-m3/copy`.
- The fault specifications and their results are in the same folder: `fa`, `fb`, `freq`, `fd`, `fd2`, `fe`, `fe2`, `fe5` and `f4`, each a `.json` with its `.json.out.json`. The probes are in `copy/test/probe/`, with their output in `dom/` and `rc/`.

### 1. Command 1: `tools/check.sh`
- **Exit code:** 0. The full log is `.../gate-m3/check.log`.
- **Last lines:**
  - "Ran 385 tests", then "Ran 18 tests".
  - "00:27 +2321 ~1: All tests passed!"
  - "81 suites, 1 skipped test(s), 1 allowed"
  - "coverage: 6647 of 6822 lines = 97.43%"
  - Linux integration tests: "00:29 +3: All tests passed!", then "PASS".
- **`git status --short`:** empty before and after. In the main checkout, the only change is `?? tools/workflows/m3-gate-review.js`, which is the main session's file, not mine.
- **Device parts:** not run. Row M3 has none.

### 2. Command 2: `python3 -I tools/gate.py M3`
- **Exit code:** 0. Last line: "M3: 49 requirements, 0 not proven".
- **Quotes:** every sentence each test quotes was found word for word at its line, both by my own scan and by the tests' own `expectQuoted`.

| Requirement | Test opened | Verdict |
|---|---|---|
| PLAT-12 | statements_test: bar against bar is judged, mV gives unitsDiffer, the input has no imperial/metric | proven as far as the rules can |
| FIELD-35 | R10.1–R10.18; shipped_levels reads the GR8/GR9 levels from L86 | proven |
| FIELD-04 | R5/R6 rows; closing_record_test | proven |
| FIELD-39 | R1.10, R1.11, R2.5–R2.7; shipped_files_run | proven |
| FIELD-40 | R1.12, R2.1–R2.4 | proven (critical when the limit is made critical) |
| FIELD-05 | R3.1–R3.7, R3.13, R3.14 | proven |
| FIELD-06 | run_closer_test: 4 critical warnings, the run completed, the hash verified | proven: fault e5 (completion refused when a warning is critical) fails 5 tests |
| **FIELD-10** | shipped_levels: 60 s, maximum, and 3 min, read from L91 (the positive check "not a maximum" comes from P30, which Arnaud accepted); R11.61, R11.62, R11.65 | proven: the faults 61 s, 60 min, 4 min, 3 s and the kind each fail |
| **FIELD-57** | GR10 level read from L92; 8 R11 rows; the real Sidewinder R46 held 3 min gives warning GR10 plus "not judged" Q27 | proven |
| **FIELD-58** | GR11 level read from L92; 31 R11 rows; the real Sidewinder R35 held 40 s and R37 held 2:59 give critical, and nothing when held the full duration | proven |
| FIELD-23 | R12.1–R12.6 | proven |
| LIN-01 | R8.14, R8.21, R8.22, R8.27, R8.28 | proven |
| LIN-02, LIN-04 | the parts filled by the diver, in mV (shipped_levels); R8 rows | proven |
| LIN-03 | the divisor read from L114 (fault 0.21→0.2 fails); R8.10, R8.16 | proven |
| LIN-05 | the formula WP3/WP2; R8 rows | proven |
| LIN-09 | statements_test: paired by cell, not by the order typed | proven as far as the rules can |
| LIN-10, CELL-17 | the 75, below, critical, read from L124 and L150 (faults on number and level fail) | proven |
| LIN-11 | one low limit, nothing on the high side; R8.5 | proven |
| LIN-18 | R8.2, R8.3, R8.11 quote L124 | proven by r08. shipped_levels names LIN-18 beside L121, which is LIN-07's sentence (finding 4) |
| **LIN-19** | R8.1, R8.12; shipped_levels builds readings that give exactly 74.996, then asserts 74.99 shown and critical (faults "rounded" and "3 decimals" fail) | proven |
| LIN-13, LIN-20, LIN-21 | R9 rows (the reading exactly on the tolerance is inside it; outside it, a warning) | proven |
| LIN-14 | statements_test: exact formula, no purity in the input | proven as far as the rules can |
| CELL-23 | GR6 read from L135 (fault 28→27 fails); 8 R7 rows | proven |
| **CELL-33** | GR12 info read from L135; 14 R7 rows, R7.68 and R7.69 included; shipped_files_run, each type, once | proven |
| CELL-07a, CELL-07c, CELL-29, CELL-31 | R4 rows | proven |
| CELL-08, CELL-09 | R3.8–R3.12; R1 rows | proven |
| **CELL-10, CELL-11a, CELL-11b** | LV1: 12 months, warning, high side, at the limit, all read from L145, L146 and L179 | proven: the faults 12→13, months→years, warning→critical and the edge each fail |
| **CELL-12** | LV2, 18 months, from L147 | proven (fault 18→17 fails) |
| **CELL-13** | LV3–LV5 numbers and levels read from L148 | proven (faults 9→8, 10→11, warning→critical, info→warning and the side each fail) |
| **CELL-14, CELL-16b** | no high side | proven |
| **CELL-15** | the real file: 8.5 and 8 mV each give critical LV5 | proven |
| **CELL-16a** | LV6, 35 mV, critical, from L149 | proven (the number and the side fail) |
| **CELL-18, CELL-27** | LV7: 5 years, warning, at the limit, from L151 | proven (fault 5→6 fails) |
| CELL-28, CELL-30, CELL-32 | shipped_levels and R4 rows | proven |
| **CELL-34** | GR13 critical read from L151; R4.21–R4.33; the real file with 0, 0.00 and 0.01 | proven. The "0" itself is code (`isZero`, decision D39 (3)); the pattern `reads \d+ mV` does not compare it with the sentence |

No requirement is only named.

### 3. Row M3 of gates.md, with a fault against each line

| Line | Done? | Faults made, and the result |
|---|---|---|
| (a) test/rules holds the tables | done | Each fault fails `table_sync_test`: the Result of R11.60 changed in rules.md; the same Result changed in rules.md and in the test's copy of the line; RuleRow R11.61 commented out ("R11.61 of the document did not run"); a row R11.99 added ("did not run"). |
| (b) shipped_levels_test | done | 31 one-word faults on cell-types.md all fail it: every mV and O2 number, every level word, two sides, the edge, every age number and unit, the 75 and its level, cut→rounded, the decimals, the divisor, 60 s/61 s, 60 min, 3 min/4 min, 3 s, both kinds (the GR2 kind is refused at generation), GR6, GR8 and GR10 to GR13. |
| (b), change in REQUIREMENTS.md as well | done | REQUIREMENTS.md and the sheet changed together, test unchanged: the test fails on its own quote. The test's quote changed as well (61 s): shipped_levels passes, but `reading.py check` fails ("FIELD-10: quote found in 0 lines… REQUIREMENTS.md is not the file this reading was made from"), so check.sh fails. In the 9→8 mV case, the generation also refuses the change (sidewinder.md Q31 quotes the sentence). |
| (c) the lint | done | It refuses: 75, 0, 0.0, Duration(seconds: 60), Duration(minutes: 3), 0x4B, 7_5, 7.5e1, "75", parse("75"), "${75}", `.critical.index`, `values[2]`, `values.length` and `Duration.secondsPerMinute`. It lets through `WarningLevel.values.last`, `'aaaa'.length` and `isZero`; these are already kept for later (N5) or decided by D39. A level named directly is check (d)'s job. lib/rules uses no `WarningLevel.x` as a value; the only `LimitSide`/`DurationKind` names are in the comparison switches. |
| (d) data_drives_warning_test | done | It fails on: the level fixed to critical in limits.dart; the side fixed to low; the bound number fixed to 9; the general-rule level fixed in events.dart; the age number fixed to 12; the decimals fixed to 2. It passes with the duration fixed to 60 s and with every duration compared against one minute (finding 3); R11 rows and shipped_files_run catch both. |
| (e) FIELD-06 and the record | done | `run_closer_test` fails on fault e5. `closing_record_test` fails with timedTestStopped recorded as info, cellInstallationDateMissing as warning, critical mapped to warning, and solidStateReadsZero as info or as critical. My first solidStateReadsZero→warning changed nothing, because GR13 is a warning in the test file (trial). |

### 4. The last correction round (55c0a6d..a6224fc): the six points

| Point | Closed? | Fault made again, and the rows that fail |
|---|---|---|
| 1. A rule that cannot be read is now said | closed | P1a (reverted) fails R11.58, R11.59 and R11.60; P1b (said only below critical) fails R11.60. |
| 2. A check with no duration takes its default | closed | F2'' fails R11.61 and R11.62. |
| 3. Missing-date warnings once per cell | closed | M1 fails R7.68; M1b fails R7.65, R7.67 and R7.69. |
| 4. The fallback is reachable from a draft | closed, as wording | R11.55 now says "a shape that a draft may hold: the decoder refuses only a role written twice". |
| 5. At equal levels, the check's rule keeps the key; one entry per question | closed | M6 fails R11.63; M8 fails R11.64. |
| 6. resolveDuration agrees with timeToReachAs | closed | Reverted, it fails R11.65 ("Expected 'none', Actual 'not decided generalRuleMissing'"). |

**Is the R11.60 entry right under D37?** Yes, as far as the code goes. It mirrors the decided case, where a short role whose rule cannot be read makes the whole event "not judged". But that decided case is itself a defect (finding 1).

**Can it appear where no answer raises anything?** Yes. Example: the pre-breathe at "5, unit open", the negative check at 3600 s, GR10 absent, GR11 critical, held 30 min. The result is `critical GR11` plus `nj GR10/trial.QU raise`, although 30 min reaches both 5 s and 5 min. D37 does make an open unit "not judged whatever the value", but `wouldRaise` true is false here (finding 2). Only a draft can reach it.

**resolveDuration on the real Sidewinder:** the duration probe is identical to 55c0a6d:
- R35: 60 s, maximum, from the row;
- R37: 3 min, minimum, from GR2;
- R46: 5 min, minimum.

No shipped row changed.

### 5. Nothing that was right moved
- **Recomputed cases** (/tmp/claude-1000/rc-m3-code, cmp.py): bound 596, tol 172, lin 7,076, age 7,056, **0 differences**.
- **Domain probes on main:** byte-identical to rv-j-corr/dom (55c0a6d): d37 393 lines, duration 12, j 392, j-variants 241, ordinary 31, partial 543, probe 289 (Arnaud's 27 confirmed cells).
- **`sha256sum docs/content/cell-types.md`:** b57fa65c479e68e7e12b420668fb2fe435dbf0e954e184711c86867db3eea052, as expected.
- **`git diff d5a2d78 d8cd753 -- lib/data/db/schema.drift drift_schemas test/data/db/kept`:** empty. The kept file still verifies: the seeding_test "kept file of version 1", 4 runs, no mismatch, passes in check.sh.
- **`lib/data/db/run_hash.dart`:** no diff since d5a2d78 (last change 0af4a45, in M2). The canonical form of the hash did not change.

### Findings

**Stops the gate:** none.

**Does not stop the gate:**
1. **A short check with a readable critical rule records nothing.**
   - Case: GR10 absent, GR11 critical, a row [negative check, pre-breathe], pre-breathe decided at 20 s, held 12 s (probe T2). The result is only `nj GR10/generalRuleMissing`.
   - The check is short and its rule is readable, and L92 says "it is a critical warning". Critical cannot be exceeded, so it holds under every reading of the pre-breathe.
   - Cause: `lib/rules/events.dart` lines 187–192 return "cannot tell" before the readable rule counts.
   - Reachable only by a cell types file without GR10/GR11: nothing refuses one (no check in lib/data or tools/content), but the shipped file has both.
   - Fix: when the highest readable level is the top level, record it with the "not judged" entry beside it (as R11.60 does), and add a row. Or refuse a cell types file without GR10–GR13 at decoding. For the main session, before gate 1.
2. **`wouldRaise` true where no answer raises** (probe T4, above).
   - Fix: when `level == null`, add the entry only if some answer of the open duration can be short, or give it `wouldRaise` false.
   - Draft only; it can wait for M7, where "at least" is shown.
3. **Check 2 of gate 2 never moves GR1/GR2 against a time held.** `probeDefaultDuration` (data_drives_warning_test.dart:781) stops at `resolveDuration`, so fault d6/d6b passes this test.
   - Fix: add a `heldFor` probe at n ± step for each default rule.
   - For the main session, small; R11 and shipped_files_run catch the fault today.
4. **shipped_levels_test.dart:585 names LIN-18 beside L121**, which is LIN-07's sentence (M6), against its own header rule.
   - Fix: quote L124 "The 75% is judged on the value shown with 2 decimals." under LIN-18, and leave L121 without a number.
5. **CELL-34's "0" is never compared with the sentence**: shipped_levels reads `\d+` and discards it. D39 (3) and (5) keep it in the code, so this is noted only, not reopened.

### 6. For the implementer of M4 (rules.md 2.9 and lib/rules)
- **No public function gives the dates of a cell's warnings.** The date a limit is reached and the start of the month before it (`limitDate` and `nearingStart`, cell_age.dart:320 and 357) are private. M4 needs both to schedule "one notification per cell and per limit, when the month before the limit starts" (plan, M4).
- **2.9 misleads on notifications.** It names `judgeCellAge` for them, but that function judges one date. M4 would either probe day by day or copy the arithmetic of decision E and GR4 out of lib/rules. Add a function such as `ageLimitDates(cell, typeKey, cellTypes)`, with rows.
- **Every solid state cell with a manufacture date gives `nj LV8/Q2`** (wouldRaise false) on every day. 2.9 explains only the "at least" entries, not how the home screen shows a plain "not judged" or a `cellTypeUnknown` (what = null).
- **The GR7 info for a solid state sensor follows open point O2** (reading 1) while Q4 is open. 2.9 does not say so, and M4 will show it as decided.
- **2.9's call omits `hardwareOptions`.** A level with a hardware condition would be judged with an empty set. No shipped level has one today.

### Requirements without a test, and gaps of the trace
- **Requirements without a test:** none.
- **Gaps of the trace:** section 4 of requirements-trace.md maps every gap that touches M3 (G5, G11, G12, G21–G23, G29, G33) to an answered question. The plan's "Open" says no question is open.

### Not reviewed
- Device parts (row M3 has none).
- The domain values of the sheet one by one (done by the domain-checker in j-sheet-check.md; the sha is unchanged).
- The texts a diver reads (there are none yet).

### Questions for Arnaud
None.

The gate of M3 is met.
