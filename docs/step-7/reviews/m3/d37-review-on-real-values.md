# Domain check of the D37 task: commit 0e32a81 (task 6f433a4..0fb6a72, with main merged in)

I found no recorded warning or level that any possible answer would make false, and nothing that was right has moved. The three "says less" findings of the last check (N1, N2, N3) are closed. Two small gaps remain: an open general rule (point 3 in the table), and where the "at least" rule is written down (point 4).

**Verdict: merge.** The fixes below can go to the next small task of M3.

| Point | State | Evidence |
|---|---|---|
| 1. Nothing that was right has moved | closed | Domain probe: 289 lines, 2 differ (R15 and R46: only the `wouldRaise` hint, false to true, decision 9.36). Millivolts 60/0 differ, oxygen and linearity 63/0, the 27 confirmed cells 27/0, ages 119/0, battery 8/0, time held 8/0. Durations 12/12 identical. Variants: 543 lines, 61 differ, every one a D37 case (below). |
| 2. D37 on the real file and on the variants | closed | Real V14 is "not judged Q17" at 0.5, 1.2, 1.24, 1.249, 1.25, 1.2501, 1.26, 1.64 and 3 V. R15, R16, R17 (Q14) and R46 (Q27) still record warning / failedStep / GR8. Independent oracle: 661 value lines, 0 mismatches. On the pre-D37 output it gives 46 mismatches, exactly the 46 changed value lines. Age variants checked by eye. No recorded level above the lowest; no warning where one answer gives none. |
| N1 (age on its limit day, edge open) | closed | J at 2026-01-15: info / cellAgeNearing / LV1, edge empty, plus "not judged" LV1, `wouldRaise` true. Same for S (LV7) and R (level and edge open). |
| N2 (open level says less) | closed | sw-B below 1.25 V, H at 30 and 34.99 mV, N at 74.99 and 74.996: info plus "not judged", `wouldRaise` true. L and L2 in the month before: info / cellAgeNearing, with no "not judged". |
| N3 ("not judged" where no answer raises) | closed | sw-B at 1.25 V and above, G at 10 mV and above, H at 35 mV and above, N at 75 and above, L and L2 before the month: all now give nothing. The brief's sentences are gone from rules.md (grep -F: 0 hits). |
| 3. Open general rule (GR5 or GR8) | not closed, new finding | Y (GR5 open, inside the month before) and Q (GR8 and tick open, failed step) give only "not judged". Every answer gives at least an info. Not reachable today. |
| 4. Where "at least" is written for the screens | partly closed | rules.md 2.4.4 and R10 say it. database.md says it only for an open level. rules.md 2.9 (M4) does not say it. |
| 5. Real sheets: an info where L88 asks for at least a warning | none today | The only partly decided printed limit on a real sheet is V14, and its level is decided "warning" (sidewinder.md:475). The PO2 and pressure limits (lines 681, 683, 710, 712, 771, 793, 857) are whole limits left open: they are "not judged" and never recorded. |
| 6. Quotations added by the diff | closed | Every quotation of REQUIREMENTS.md, of D36/D37 and of the plan was found with grep -F. None is misquoted. |
| 7. rules.md sentences run against the engine (21) | 20 match, 1 incomplete | R7 rule 3, "in a file of two, a reached level is not judged", leaves out the time before (variant U). |

## Blocks the merge

None.

## Does not block the merge

**F1. An open general rule says less than every answer.** Where: the next small task of M3.
- **Variant Y** (GR5 open), galvanic cell in its month before:
  - Every answer gives a time-before warning at GR5's level: info, warning or critical. The lowest is info.
  - The engine gives only "not judged LV1 / Q92".
  - On the limit day with LV1's edge open, every answer also raises at least info. The engine gives only "not judged / Q90".
- **Variant Q** (GR8 and the tick both open), R15 failed:
  - Optional gives GR8, which may be info, warning or critical; mandatory gives GR9, critical. Every answer raises at least info.
  - The engine gives "not judged GR8 / Q14", with `wouldRaise` false.
  - GR8's own question is still not named (old N5).
- **Against D37:**
  - The R5 table of rules.md lists "a general rule" among the parts with no list of answers.
  - D37's list of such parts is "number, unit, centre, distance or whole limit", and it names "the level: one of the three" among the parts with few answers.
  - For a general rule whose value must be a level (GR5, GR7, GR8, GR9), the code therefore does something other than the letter of D37.
- **Reach:** none. GR1 to GR9 are all decided in the draft.
- **Correction:** enumerate the three levels for a general rule whose value is a level, as D37 (c) does elsewhere. Or, if the main session prefers, state in D37 or rules.md (R5 table) that an open general rule counts as a whole limit.

**F2. The "at least" rule is not where M4 and M7 will read it.**
- **database.md** (RunCloser paragraph) gives "at least" only for "an open level". Three recorded shapes are missing:
  - **Open tick:** a row keyed GR8 or GR9 whose own frozen copy is decided; the open part is the tick of the answer's row (R15, R46).
  - **Limit day, edge open:** the cellAgeNearing row of the limit day with an empty edge (J, R7.38). It looks the same as the month-before row, which is exact.
  - **Open level on another limit:** the recorded limit is decided and the open one is a different limit of the same value. Examples: R4.20 (LV23 recorded, LV24 open); G at 8.99 mV (warning / LV4, with "not judged LV5", `wouldRaise` true); Z at 9.2 mV (warning / LV4, LV3 open).

  Only computing the judgement again shows those. rules.md 2.4.4 says so; database.md does not.
- **rules.md 2.9** (M4, `judgeCellAge` on the home screen) says nothing about "at least". Yet R, S, J, L, L2 and T return a warning plus a `wouldRaise` entry. 2.4.4 names only M5 and M7.
- **Correction:**
  - database.md: refer to 2.4.4 for every shape.
  - rules.md 2.4.4 and 2.9: say that M4 shows a warning that has a `wouldRaise` entry beside it as "at least" its level.
- **Where:** the next small task of M3, or M4 at the latest.

**F3 (minor). A `wouldRaise` entry next to a critical row.** Where: M5 and M7 (presentation), or nothing.
- Z at 8.5 mV gives critical / LV5 plus "not judged LV3", `wouldRaise` true. Nothing is higher than critical, so "at least critical" says nothing.
- More broadly, a "(d)" entry (`wouldRaise` false) beside a decided row also means the value may be higher: F at 9 mV gives warning / LV4 plus "not judged LV5", and one answer makes it critical. 2.4.4 marks "at least" only through `wouldRaise` true.
- **Correction:** one sentence in 2.4.4 saying that any "not judged" entry about the same value means the value's level may be higher.

**F4 (minor, documentation). R7 rule 3 is incomplete.** Where: the next small task of M3.
- The sentence "An open cell type: … in a file of two, a reached level is not judged (R7.40)" leaves out the time before.
- In variant U (LV7's cell type open), a solid state cell in its month before also gets "not judged LV7" (some answers give the time before, others nothing).
- Also: an open hardware on an age level (R7.41, R7.42) cannot come from a file. The decoder refuses `hardware` on a level of the cell types file ("Unknown key "hardware"") and on its limit ("not allowed on this limit"). It is reachable only in memory. Nothing to do.

**F5 (for content, MC). L88 and an open level on a sheet.** Where: a later milestone (content); nothing in the rules.
- If a future sheet leaves open the level of a printed range for a battery, an intermediate pressure or a PO2, D37 records info.
- L88 ("a value outside a range printed by a checklist is a warning also for battery voltages, intermediate pressures and PO2.") already decides that level.
- The sheets should write it, not leave it open. No real sheet does today (point 5 of the table).

## Detail

**1. The 61 changed lines of the variants probe, each a D37 case**

| Variant | Lines | Old result | New result | D37 case |
|---|---|---|---|---|
| sw-B (V14 level open) | 4 | not judged, below 1.25 V | info + "not judged", `wouldRaise` true | (c) |
| sw-B | 7 | not judged, at or above 1.25 V | nothing | (a) |
| G (LV5 level open) | 15 | "not judged LV5" removed where LV5 is not raised (9 mV and above, and the air value 21 of the linearity lines) | nothing for LV5 | (a) |
| H (LV6 level open) | 2 | not judged | info / LV6 + "not judged" | (c) |
| H | 8 | not judged | nothing for LV6 | (a) |
| N (WP4 level open) | 4 | not judged, galvanic and solid 74.99 / 74.996 | info + "not judged" | (c) |
| N | 6 | not judged, 75 and above | nothing | (a) |
| J (LV1 edge open) | 1 | not judged, limit day | info / cellAgeNearing + "not judged", `wouldRaise` true | (c) |
| L (LV7 level open) | 1 | not judged, before the month | nothing | (a) |
| L | 2 | not judged, month before | info / cellAgeNearing | (b) |
| L | 2 | not judged, limit day and after | info / cellAge + "not judged" | (c) |
| L2 (LV1 level open) | 5 | as L | as L | (a), (b), (c) |
| Shipped ticks R15, R16, R17, R46 | 4 | `wouldRaise` false | `wouldRaise` true | hint only (9.36) |

Total 61. The recorded level of the real ticks is unchanged.

**2. Variants: what every answer gives, then the engine**

Value variants (sw-A, B, D, E, F, G, H, I, Z; E, F, G, H, H2, I, M, N, O, X, Z, V1, V2, W, 1A): the expectation was computed by `scripts/oracle.py`, written from the text of D37, not from lib/rules. 661 lines, 0 mismatches.
- I checked the oracle by breaking it on purpose:
  - recording the highest answer instead of the lowest gives 20 mismatches;
  - dropping case (d) gives 91;
  - reading case (a) as (d) gives 546.

Main shapes (V14 = 1.25 V, LV3 to LV5 = 10, 9.5 and 9 mV, LV6 = 35 mV, WP4 = 75 %):

| Variant | Value | Every answer gives | Lowest | Engine |
|---|---|---|---|---|
| sw-A (side low, edge open) | below 1.25 | warning under both edges | warning | warning, edge empty (b) |
| sw-A | 1.25 | warning or nothing | – | "not judged Q17" (d) |
| sw-A | above | nothing | – | nothing |
| sw-B (level open) | below | info, warning or critical | info | info + `wouldRaise` (c) |
| sw-B | 1.25 and above | nothing | – | nothing |
| sw-D (hardware open) | below | warning or nothing | – | "not judged Q91" (d) |
| sw-D | 1.25 and above | nothing | – | nothing |
| sw-E (side open, edge false) | below | warning or nothing | – | "not judged" (d) |
| sw-E | 1.25 | nothing | – | nothing (a) |
| sw-E | above | warning or nothing | – | "not judged" (d) |
| sw-F (side open, edge true) | 1.25 | warning on both sides | warning | warning, side empty (b) |
| sw-F | elsewhere | – | – | "not judged" (d) |
| sw-G (level and edge open) | below | a level under every answer | info | info + `wouldRaise` (c) |
| sw-G | 1.25 | the edge decides | – | "not judged Q91", the edge named (d), 9.34 |
| sw-G | above | nothing | – | nothing |
| sw-H (level and hardware open) | below | – | – | "not judged Q91", hardware named (d) |
| sw-H | 1.25 and above | nothing | – | nothing |
| sw-I (real V14 + level open) | every voltage | – | – | "not judged Q17" (d) |
| G at 8.99 mV | | LV4 warning; LV5 info to critical | cell at least warning | warning / LV4 + "not judged LV5", `wouldRaise` true |
| I (LV4 cell type open, 2 types) | galvanic 9.2 | type CT1 or "all" raise; CT2 does not | – | info / LV3 + "not judged LV4" (d) |
| 1A (one cell type, LV4 type open) | 9.2 | warning under every answer | warning | warning / LV4 (b) |
| V1 (WP4 side open, edge true) | 75.00 | critical on both sides | critical | critical, side empty (b) |
| V1 | 74.99, 75.01 | – | – | "not judged" (d) |
| V2 (WP4 side open, edge false) | 75 | nothing | – | nothing (a) |
| X (LV3 level and side open) | 9.7 | low side raises, high does not | – | "not judged", side named (d) |
| X | 10 | nothing | – | nothing (a) |
| X | 12 | – | – | "not judged" (d) |
| W (LV6 side open) | 30, 50 | – | – | "not judged" (d) |
| W | 35 | nothing | – | nothing (a) |

Age variants, by eye. Galvanic cell installed 2025-01-15: limit 2026-01-15, month before from 2025-12-15. Solid state cell installed 2021-06-15: limit 2026-06-15. All match D37.
- **J (LV1 edge open):**
  - day before the month: nothing;
  - month before: info / cellAgeNearing, edge empty (b);
  - limit day: edge true gives warning / cellAge, edge false gives info time before. Lowest info time before, plus "not judged" (c);
  - day after: warning, edge empty (b).
- **S (LV7 edge open):** the same on the solid state dates.
- **R (LV1 level and edge open):**
  - limit day: info cellAge or info time before, equal levels, so the time before (9.38), plus "not judged";
  - after the limit: info / cellAge plus "not judged".
- **L and L2:** as in the table of point 1.
- **T (LV2 level open):** manufactured 2024-08, which counts from 2024-08-28, so the limit is 2026-02-28.
  - 2026-01-28 and 2026-02-27: info time before (b);
  - 2026-02-28 and 2026-03-01: info / cellAge plus "not judged" (c);
  - 2026-01-27: nothing.
- **AS (LV1 side open, edge true):**
  - before the month: low raises, high nothing, so "not judged" (d);
  - month before: high gives the info time before, low gives a warning, so info time before plus `wouldRaise` (c);
  - limit day: warning on both sides, side empty (b);
  - after: "not judged" (d).
- **K and U (cell type open in a file of two types):** "not judged" wherever one type answer raises and another does not.
- **1B (one cell type, LV1 type open):** as a decided level.
- **Y and Q:** see F1.

**3. rules.md sentences run against the engine (21)**

| Sentence | Run | Result |
|---|---|---|
| R5 (a) "No answer raises anything: the result is nothing." | sw-B 3 V; V2 75 | matches |
| R5 (b) | sw-F 1.25; 1A 9.2 | matches |
| R5 (c), with `wouldRaise` true | sw-B 0.5 | matches |
| R5 (d) | sw-E 0.5 | matches |
| R5 "The real Sidewinder battery … at every voltage the answers differ … not judged" | shipped V14 | matches |
| R5 table, cell type: "only when the file has another type, not" | I vs 1A | matches |
| 9.34, the question named under (d) | sw-G 1.25 gives Q91; sw-H gives Q91 | matches |
| R4 rule 2 | I and 1A | matches |
| R7 rule 3, open edge: after the limit, before it, on the limit day | J, S, R | matches |
| R7 rule 3, open level | L, L2, T | matches |
| R7 rule 3, open side (R7.48, R7.49) | AS | matches |
| R7 rule 3, open cell type | 1B, U | incomplete (F4) |
| R10, open tick | R15, R46 | matches |
| 2.4.4, "An open edge … For `cellAgeNearing` …" | J | matches |
| 2.4.4, "An open side … the value was exactly on the number" | sw-F, V1 | matches |
| Section 8, failed steps and battery | real file | matches |
| Section 8, "decision D37 judges every voltage but exactly 1.25 V" | sw-A | matches |
| 2.3, `wouldRaise` | Z 8.5 | matches; F3 is minor |
| O10, "zeroDivisor … never recorded" | solid 0 mV with 50 mV in oxygen | matches |
| R11 rule 6, `heldBelowMinimum` | R37 held 30 s | matches |
| R7 rule 7, `noInstallationDate` | galvanic and solid state | matches |

The R9 sentences have no shape in the real files, so I could not run them there. They are covered only by the repository's tables.

Quotations added or changed by the diff (grep -F):
- **REQUIREMENTS.md:** "A critical warning is recorded but does not prevent the checklist from finishing", "A failed step is a warning if …", "Its values count in the statistics", "The diver can abort at any moment.", "an info (blue) during that month, then a warning (orange) at the limit". All found.
- **D36 and D37:** every quotation found in decisions.md, including (a), (b), (c), (d), "at least this level" and "is it higher?".
- **Plan:** A16 (d), "Yes: an info during the month before a limit, a warning at the limit." Found.
- **Not found in REQUIREMENTS.md or decisions.md, each resolved:**
  - The Q17 text and "Limit V14: warning when ? (Q17) 1.25 V" are in sidewinder.md (1 hit each).
  - "A value that is missing gives no warning about its range" is in the brief tools/workflows/m3-rules.js:27. It is cited as "decision C" and was already there before this task.
  - "level of a failed step that is optional" is GR8's "what" in the cell types file.
  - "The same warning" and "warning when below ? (Q17) 1.25 V" are not quotations.
  - "never applied" (9.3) has no source that I found. It is older wording (6f433a4), on a line the diff changed.

**4. Where the three sentences of 2026-12-06 start from today (not applied yet; next task)**

All on the real files. My probe filters out the "not judged" entries for LV8 and for the limits without value; the unfiltered domain probe shows "not judged LV8 / Q2" on solid state cells (probe-output.txt lines 20 and 103).

(i) A timed test stopped early. REQUIREMENTS.md now says "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe. For the positive and negative checks, if the time defined by the checklist is not reached, it is a critical warning."
- **R35, negative check, 60 s maximum**, passed and held 1, 30 or 59 s: nothing at all. A maximum gets no `heldBelowMinimum` entry, so the next task starts from nothing here, not from an entry.
- **R37, positive check, 3 min from GR2**, held 1 s to 2 min 59 s: "not judged R37, heldBelowMinimum", never recorded. At 3 min and above: nothing.
- **R46, pre-breathe, 5 min minimum, role and tick open**, held under 5 min: "not judged R46, heldBelowMinimum". If it is also failed: warning / GR8 plus "not judged GR9 / Q27".
- A failed R35 or R37 gives critical / GR9 whatever the time held.

(ii) A solid state sensor that reads 0 mV in air:
- 0, 0.0 or 0.1 mV alone: no warning (only "not judged LV8 / Q2").
- With 50 mV in oxygen: "not judged WP4, zeroDivisor", never recorded.
- For comparison, a galvanic cell at 0 mV gives critical / LV5.

(iii) A cell without an installation date: "not judged LV1" (galvanic) or "not judged LV7" (solid state), reason `noInstallationDate`, and no info. With no manufacture date either, it gets info / GR7 plus the same "not judged".

Sentences of rules.md that will be false once the next task applies them (O5, O7 and O10 must each change):
- **O5 (line 990):** "REQUIREMENTS.md gives a warning for a missing manufacture date only.", "No warning. / An info, …", "**Open, a question for Arnaud, not asked yet**", "Meanwhile: "not judged", `noInstallationDate` …, recorded nowhere." The first sentence is already false on this commit.
- **R7 rule 7 (line 633):** "No warning: no sentence of REQUIREMENTS.md gives one (open point O5)."
- **2.3, reason `noInstallationDate` (line 162):** "(open point O5)".
- **O7 (line 992):** "Nothing says it is a warning.", "**Open, a question for Arnaud.**", "Meanwhile: … never recorded". The point also covers only "less than its minimum", while the new sentence covers the 60 s maximum of the negative check.
- **2.3, reason `heldBelowMinimum` (line 171):** "no sentence says whether that is a warning (open point O7); it is never recorded".
- **R11 rule 6 (line 867):** "**No warning** comes from a duration.", "no sentence says whether it is a warning (open point O7), so nothing is recorded", "a short time held is not a proof of a short test, which is why the entry is not a warning".
- **R11.13 and the rows after line 894:** "they name no requirement (open point O7)".
- **O10 (line 995):** "**Open for a solid state sensor only** … it gets no warning unless the checklist prints a range.", "**Open, a question for Arnaud, for the solid state sensor only.** Meanwhile: "not judged", `zeroDivisor` (R8.6), never recorded."

## Scripts and commands

- **tools/check.sh** in /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-d37-b: exit 0.
  - Last lines: "00:41 +2147 ~1: All tests passed!", "test report: 81 suites, 1 skipped test(s), 1 allowed", "coverage: 6486 of 6652 lines = 97.50% (minimum 85%)", then the Linux integration tests "00:31 +3: All tests passed!" and "PASS".
  - Log: /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/rv-d37-domain/check.log
- **git status --short** in the checkout: empty before check.sh, after it, and at the end. HEAD is 0e32a81.
- **python3 -I tools/gate.py M3:** "M3: 49 requirements, 4 not proven" (FIELD-57, FIELD-58, CELL-33, CELL-34), exit 0. As the task expected.
- **python3 -I -B tools/content/sheet.py check docs/content/{cell-types,sidewinder,app-texts}.md:** exit 0 each. 0, 10 and 5 lines, identical to the last check. docs/content is unchanged since 4559478. No VALIDATIONS.md exists, so all three sheets are drafts.
- **Copy of the checkout:** rsync to …/rv-d37-domain/copy. The three generated files are identical (cmp) to the last check's copy. `make_variants.py` regenerates the 19 old variants byte-identical.
- **Probes** (`flutter test test/probe/`, exit 0). The old probes ran unchanged except for their output paths; no API change touched them.

| Probe | Lines | Differ from the last check |
|---|---|---|
| domain_probe_test.dart | 289 | 2 |
| duration_probe_test.dart | 12 | 0 |
| partial_probe_test.dart | 543 | 61 |
| d37_probe_test.dart (new: 18 variants from scripts/make_variants2.py and two added by hand; item 5) | – | – |

- **Oracle:** `python3 -I -B scripts/oracle.py partial-output.txt d37-output.txt` gives "661 lines compared, 0 mismatches". Mutants give 20, 91 and 546 mismatches; on the old partial output it gives 46.
- **Quotations:** a Python grep -F of every quoted string on the added lines of `git diff 6f433a4 0fb6a72 -- docs/`.

Every file is under /tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/rv-d37-domain (copy/, variants/, variants2/, scripts/, probe-output.txt, partial-output.txt, duration-output.txt, d37-output.txt, sheet-*.log, added.txt).

## Not checked

- The code and the tests as code, the 15,900 cases of the code review, and the faults of the author's report.
- closing_record_test beyond check.sh passing.
- Screens and translations.
- A model other than the Sidewinder.
- REQUIREMENTS.md beyond lines 64 to 152, and the plan beyond A4 (b), A16 (d), A17 (d) and "Open".
- The main checkout has two untracked files (tools/workflows/m3-j-answers-sheet.js and m3-rules-d37-review.js). They are not mine, and I did not touch them.

## Questions for Arnaud

None.
