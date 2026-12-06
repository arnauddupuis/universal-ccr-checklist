# Domain check of the task on J1, J2 and J4 (commit bf4fe25, base b0aab8a)

**Verdict: merge.** On the real files, all three sentences give a diver exactly what Arnaud's words and D39 say. Nothing that was right before has moved. No rule reaches beyond its sentence: zero in air on a galvanic cell, zero in oxygen, a negative reading and 0.01 mV give exactly what they gave before.

| Point | State | Evidence |
|---|---|---|
| 1. The sheet | closed | sha256 is b57fa65c…a052. The diff of docs/content holds only GR10 to GR13 and "Last numbers". The reading copy, regenerated, is byte-identical. `sheet.py check` exits 0 on all three sheets, with 0, 10 and 5 lines, the same as the last check. The generated file has GR10 warning, GR11 critical, GR12 info, GR13 critical. |
| 2a. Timed tests on the real file | closed | R35 (60 s maximum) and R37 (3 min, from GR2): below the duration, critical GR11. At or above it, or with no time held, nothing from this rule (a failed step still gives its GR9). R46: below 5 min, warning GR10. |
| 2b. No installation date | closed | One info GR12 per cell, for both types, with or without a manufacture date, at the run date and on past dates. LV2 and GR7 are still judged. Nothing that was recorded before is missing. |
| 2c. Solid state sensor at 0 mV | closed | GR13 critical only for a solid state sensor reading 0 (any number of decimals) in air. A galvanic cell gives exactly what it gave on the base commit. |
| 3. Nothing moved | closed | All 27 confirmed cells, the linearity at 74.99, 75.00 and 75.01, the ages, the battery and the durations are identical. Every changed line is explained by the three sentences or by D39 (6). |
| 4. rules.md | closed | O5, O7 and O10 are settled with his sentences. Every sentence the last check listed as becoming false is gone. Every quotation was found. F2, F3 and F4 are closed. 25 sentences were run against the engine and all match. |
| 5. Decisions 9.40 to 9.51 | no contradiction; 2 points that do not block | 9.42 (hint about Q27) and 9.46 (GR12 held back for a cell of unknown or mixed type). |
| 6. Open for the gate | listed | The "not judged" entries of an ordinary run, and the screen texts (none exist). |

## Blocks the merge

None.

## Does not block the merge

**F1. The open role of R46 (Q27) carries a hint that no answer of Q27 can give.** Where: the content sheet, before the gate of M3 or the public release.
- 9.42 takes as answers of the open role `preBreathe`, `negativeCheck` and `positiveCheck`.
- Q27 is a yes or no question: "Is this row the pre-breathe of REQUIREMENTS.md…".
- The engine records warning GR10 below 5 min, and that is right whatever Q27 says. Both role variants Q27 allows (pre-breathe, or no role) give warning GR10. A mandatory pre-breathe is refused by the decoder ("mandatoryPreBreathe").
- Beside it, the engine also gives "not judged GR11, Q27, wouldRaise true". It says the level may be critical, which no answer of Q27 gives.
- In a variant with GR11 left open, R46 records **info**, below the warning that every answer of Q27 gives (J1 (c): "Yes warning for pre-breath"). No shipped file reaches it.
- Correction: decide Q27 in the Sidewinder sheet. No code change is needed.

**F2. 9.46 holds back the GR12 info when the cell's type is unknown or its values froze two types.** Where: M4.
- D39 (4) says "whatever its type", and CELL-33 names no type.
- The engine gives only `cellTypeUnknown` or `cellTypesDiffer`, never GR12, in those two cases.
- `cellTypeUnknown` cannot happen today: the triggers of schema.drift tie `cell_type_key` to the cell's own type.
- `cellTypesDiffer` can happen if a cell's type changes during a run, a case database.md leaves open for M4.
- Correction: give GR12 from the cell's dates alone, without its type, when M4 decides that case.

**F3. Two warnings for a failed check held short (9.44).** Where: nothing in the rules; presentation in M5 and M7.
- A failed R37 held 2 min records critical `failedStep` GR9 and critical `timedTestStopped` GR11.
- A time held on a skipped or unanswered row also warns.
- No sentence of REQUIREMENTS.md contradicts this. D39 (2) is about GR10 against GR11, and D36 says one warning per thing judged.

**F4. M5 timer.** Where: M5.
- Times are compared to the microsecond (9.51). R35 held 59.999 s is critical, and so is a time held of 0.
- A timer that runs to its end must record a time equal to the duration.
- When no timer was run, M5 must write null, never 0.

**F5. A cell with no value in a run gets no GR12 in that run's record.** Where: nothing. It is the design of D35, and GR7 behaves the same; the home screen of M4 shows it.

**F6. Small notes.** Where: nothing.
- "-0" gives GR13 (it is zero). Whether a minus sign can be typed is M5 (D39 (8)).
- The author's report is stale in two places:
  - It says FORMAT.md still needs amending; it is already amended at FORMAT.md:757.
  - It lists R7.9 as "critical"; that is the level in the invented test file F, not the shipped info.

## Detail

**Statuses of the domain values** (the sheets are drafts: there is no docs/content/VALIDATIONS.md):
- GR10 warning: matches (requirement). REQUIREMENTS.md:92 "…is a warning; this includes the pre-breathe."
- GR11 critical: matches (requirement). REQUIREMENTS.md:92 "…if the time defined by the checklist is not reached, it is a critical warning."
- GR12 info: matches (requirement). REQUIREMENTS.md:135 "It is an info (blue)".
- GR13 critical: matches (requirement). REQUIREMENTS.md:151 "When a solid state sensor reads 0 mV in air, it is a critical warning".
- Each Origin of the four is word for word in REQUIREMENTS.md.
- Durations, unchanged:
  - R35, 60 s maximum: from REQUIREMENTS.md, via the sheet's Origin.
  - R37, default: GR2, 3 min.
  - R46, 5 min minimum: printed KISS S2.10, and REQUIREMENTS.md:93 "a full 5 minutes".
- Totals: 7 matches (requirement), 0 differs, 0 no source.

**2a. What I expected, then what the engine gives** (`j-output.txt`).

Expected:
- R35 and R37 below their duration: critical.
- R46 below its duration: warning.
- At or above the duration: nothing.
- No time held: nothing.

Engine:

| Row | Time held | Passed | Failed | Skipped |
|---|---|---|---|---|
| R35 | none | nothing | GR9 critical | nothing |
| R35 | 1 s, 59 s, 59.999 s, 0 s | critical GR11 | GR9 + GR11, both critical | critical GR11 |
| R35 | 60 s, 61 s | nothing | GR9 | nothing |
| R37 | none | nothing | GR9 critical | nothing |
| R37 | 1 s, 2:00, 2:59, 2:59.999999, 0 | critical GR11 | GR9 + GR11 | critical GR11 |
| R37 | 3:00, 3:01 | nothing | GR9 | nothing |
| R46 | none | nothing | warning GR8 + "not judged GR9, Q27" | nothing |
| R46 | 1 s, 3:00, 4:59, 0 | warning GR10 + "not judged GR11, Q27" | GR8 + GR10 | warning GR10 + "not judged GR11, Q27" |
| R46 | 5:00, 5:01 | nothing | GR8 | nothing |

- A not-answered row behaves as a skipped one.
- The recorded row (`newWarningOf`) holds: the level, the cause `timedTestStopped`, the `answerId`, the key GR10 or GR11, `source=requirements`, no value and no limit numbers. The time held stays in `answers.held_ms`.
- The recorded level is right under every answer of Q27 (variants pre-breathe/optional, none/optional, none/mandatory: warning GR10). See F1.

**2b. No installation date.**
- Every case gives GR12 info, once per cell. Three cells (one with dates, one without installation date, one with no dates) give 2 × GR12 and 1 × GR7.
- Galvanic cell, manufactured 2023-10 or 2024-12-15: also warning LV2 when it is past its 18 months, on 2026-12-06 and on 2025-06-01.
- Solid state sensor: GR12 only, beside "not judged LV8 (Q2)". It is told nothing else about its age. That is consistent with REQUIREMENTS.md:135 "if the cell is too old, the linearity check will show it".
- Before this task the case was "not judged, noInstallationDate", which was never recorded. Nothing recorded has been lost.
- A cell of unknown type gives `cellTypeUnknown` only (F2). A cell with no value in the run gives nothing (F5).

**2c. Zero in air.**
- Solid state at 0, 0.0, 0.00, 0.000, -0 and -0.0: critical GR13, about the value.
- With oxygen 50: GR13, plus "not judged WP4, zeroDivisor".
- Solid state at 0.01, 0.1, -0.01, -1, and oxygen 0: nothing from GR13. Negative air readings with oxygen 50 give the critical WP4 they gave before.
- Galvanic cell at 0 and every other value, in air and in oxygen: identical to the base commit (LV5 or LV6, and WP4).
- No type: `cellTypeUnknown`.
- R11 failed with a solid state sensor at 0: GR9 and GR13.
- Variants:
  - CT2's kind left open: "not judged GR13, Q91", case (d).
  - CT1's kind left open: the galvanic cell keeps exactly LV5, plus "not judged GR13, Q91".
  - GR13 left open: info plus "not judged".
  - GR13 absent: `generalRuleMissing`.

**3. The old probes rerun** (from copies, their output paths changed; the API changes did not touch them).

| Probe | Lines | Lines that differ | Explained by |
|---|---|---|---|
| domain_probe | 289 | 7 | 2 solid state at 0 (GR13); 1 no installation date (GR12); 4 held times (R35 30 s, R37 30 s, 1:01 and 2:59 now critical GR11) |
| duration_probe | 12 | 0 | |
| partial_probe | 543 | 4 | variant Q (GR8 open): info GR8, "not judged GR9 (tick question)" and "not judged GR8, Q90", by D39 (6) |
| d37_probe | 393 | 51 | 12 no installation date; 30 held times; 4 solid state at zero; 5 variant Y (GR5 open, D39 (6)) |

- SHEET lines: 27 of 27 identical. SHOWN: 9 of 9. Linearity: 45 lines, the only change "solid air 0 oxy 40" (GR13). Ages: 115 of 115. Battery: 8 of 8.
- The independent oracle gives "661 lines compared, 0 mismatches". Its mutants give 20, 91 and 546, as at the last check.
- Base run: my own j probe on the copy of 0e32a81. `git diff 0e32a81 b0aab8a -- lib assets tools/content` is empty. 229 lines, 116 changed, every one explained by the three sentences. 16 of them also carry the "not judged GR11, Q27" hint.

**4. Sentences of rules.md run against the engine (25, all match).**
- R11 rule 6:
  - no time held gives nothing;
  - equal to the duration gives nothing;
  - longer gives nothing;
  - GR11 for the two checks;
  - GR10 otherwise;
  - an open role gives the lower level plus "is it higher?" (R46);
  - several roles give one warning (variant R35 with two roles);
  - an open duration gives "not judged" with GR11 named (variant);
  - the state does not matter, and two warnings for a failed check;
  - the comparison is exact.
- R7 rule 7: GR12 once per cell, whatever the type; beside GR7; nothing left "not judged" for LV1 and LV7; GR12 open gives info plus "is it higher?".
- R4 rule 7: the three conditions; 0, 0.0, 0.00 and -0 are one value; a negative reading gets nothing; an unknown type gives `cellTypeUnknown`; an open kind is case (d); `zeroDivisor` stays.
- O10 "not for the computation".
- 2.9: GR12 from `judgeCellAge`, and no age gives `wouldRaise` with the shipped file.
- 9.41: the place of each new row.
- 9.46: what an unknown type, a cell not in the input and two types give.
- 9.50.

Other checks on rules.md:
- The sentences of the last check's point 4: grep -F gives 0 hits for each. The three words still present are on lines that record their removal (lines 19, 180, 1153). "never applied" is now only in R4.30, in a new sense.
- F2 closed: database.md refers to 2.4.4 for every shape.
- F3 closed: rules.md:258, "any entry not judged … with `wouldRaise` true or false, means that the level … may be higher".
- F4 closed: R7 rule 3 now covers the time before.
- Quotations: 73 quoted strings on the added docs lines.
  - 65 found by script, each in REQUIREMENTS.md, decisions.md, questions-for-arnaud.md, the chat file, the plan, checklist-format.md, database.md, FORMAT.md or a sheet.
  - The other 8: "## M3: Rules and shipped cell types" is in requirements-coverage.md. The D38 (F) quotation with "[...]" has both parts in decisions.md. The rest are labels or terms ("Judgement", "Not judged", "decision D38 (C)", "no role") or regex mis-pairs.
  - Checked by eye: the long D39 quotations at rules.md 520, 678 and 928, and the multi-line FIELD-57, FIELD-58, CELL-33 and CELL-34 constants in test/rules. All match REQUIREMENTS.md lines 92, 135 and 151.
  - None of our sentences is presented as Arnaud's.

**5. Decisions.**
- 9.42: F1.
- 9.43: the highest level, which "the most conservative of the two applies" covers. No conflict.
- 9.44: F3.
- 9.46: F2.
- 9.40, 9.45, 9.47 to 9.51: no conflict with REQUIREMENTS.md or his answers.
- His J1 (a) gives "the time defined by the checklist". D39 (1) includes R37's default, which is Arnaud's own value (REQUIREMENTS.md, "we default to 3 minutes"). D39 is not mine to reopen.

**6. Still open for the gate of M3.**

On an ordinary run of the real Sidewinder draft (every step passed, readings 12.1 and 57.6 mV, battery 1.5 V, no warning), these are "not judged":

| What | Question |
|---|---|
| V14 battery, at every voltage | sidewinder Q17 ("Is a voltage of exactly 1.25 V a warning?") |
| V15, surface interval | Q19 (its type and unit) |
| R35 and R37 printed PO2 limits | Q22 |
| R35, R37, R40, R41, R45 printed states | Q34 |
| A solid state sensor's age from manufacture (LV8) | cell-types Q2 |

When they happen:

| Case | Question |
|---|---|
| R46 held short | "not judged GR11", Q27 |
| R46 failed | "not judged GR9", Q27 |
| R15, R16, R17 failed | "not judged GR9", Q14 |
| R46 "keep going" | Q28 |

Texts: docs/content/app-texts.md has no text for `timedTestStopped`, `solidStateReadsZero` or `cellInstallationDateMissing` (grep: none). A screen will need one for each: the time held against the duration of the step; a solid state sensor reading 0 mV in air, with its cell; a cell missing its installation date. That is for a later milestone (M5 and M7 for runs, M4 for the home screen).

## Scripts and commands

- **tools/check.sh** in /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-j-b: exit 0.
  - Last lines: "Ran 385 tests", "Ran 18 tests", "00:42 +2261 ~1: All tests passed!", "test report: 81 suites, 1 skipped test(s), 1 allowed", "coverage: 6557 of 6721 lines = 97.56%", then "00:30 +3: All tests passed!" and "PASS".
  - Log: /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/rv-j-domain/check.log
- **git status --short**: empty before check.sh, after it, and at the end. HEAD is bf4fe25.
- **python3 -I tools/gate.py M3**: "M3: 49 requirements, 0 not proven".
- **sha256sum docs/content/cell-types.md**: b57fa65c479e68e7e12b420668fb2fe435dbf0e954e184711c86867db3eea052.
- **Probes**, all `flutter test` in the copy, exit 0:
  - test/probe/{domain,partial,duration,d37,j,j_variants,ordinary}_probe_test.dart
  - j_probe_test.dart also in basecopy (0e32a81).
  - Variants: scripts/make_variants.py, make_variants2.py, and my new make_variants3.py. AS is the old file plus GR10 to GR13; the rest of it equals the new file.
- **Not run**: the 15,900 recomputed cases and the faults of the author (code review).

Every file is under /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/rv-j-domain:
- copy/, basecopy/, variants/, variants2/, variants3/, scripts/
- probe-output.txt, duration-output.txt, partial-output.txt, d37-output.txt
- j-output.txt, j-base-output.txt, j-variants-output.txt, ordinary-output.txt
- sheet-*.log, added.txt

## Not checked

- The code and the tests as code.
- A model other than the Sidewinder.
- Screens and translations.
- REQUIREMENTS.md beyond lines 86 to 151.

## Questions for Arnaud

None. Q27 is already a question of the Sidewinder sheet.
