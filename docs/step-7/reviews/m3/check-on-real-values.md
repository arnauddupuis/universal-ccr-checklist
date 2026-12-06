# Domain check of M3 (commit 18aaf0f): engine behaviour on real values against REQUIREMENTS.md

No wrong level, side, number or arithmetic was found on real values. Nothing must be corrected before the merge. There are 5 findings to correct later and 5 remarks. The full report is saved at `/tmp/claude-1000/rv-m3-domain/report.md`.

## What I checked, and how

- **Checkout:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m3-domain`, detached at 18aaf0f3b000d8bc731761cf87cb5fe89285ec0b.
- **Git status:** `git status --short` was empty before `tools/check.sh` and empty after; the generated files are git-ignored.
- **`tools/check.sh`:** exit code 0. Last lines:
  - "00:52 +1396 ~1: All tests passed!"
  - "test report: 79 suites, 1 skipped test(s), 1 allowed"
  - "coverage: 6336 of 6498 lines = 97.51% (minimum 85%)"
  - the Linux integration tests: "All tests passed!", then "PASS".
  - Full log: `/tmp/claude-1000/rv-m3-domain/check.log`.
- **Copy:** the checkout was copied with rsync to `/tmp/claude-1000/rv-m3-domain/copy`. `cmp` shows the generated files there are identical to the checkout's.
- **My probe:** `/tmp/claude-1000/rv-m3-domain/copy/test/probe/domain_probe_test.dart`.
  - It decodes the real files as `test/rules/shipped_files_run_test.dart` does.
  - It calls `judgeRun`, `judgeCellAge`, `computePart`/`shownForLimits`, `resolveDuration` and `judgeFailedStep`.
  - Command: `cd /tmp/claude-1000/rv-m3-domain/copy && /home/arnaud/Local_Installs/flutter/bin/flutter test test/probe/domain_probe_test.dart`. Exit 0.
  - Raw output: `/tmp/claude-1000/rv-m3-domain/probe-output.txt`.
  - Cleaned output: `/tmp/claude-1000/rv-m3-domain/probe-clean.txt`. It drops 7 "not judged" entries that every Sidewinder run carries: the `limitsWithoutValue` of R35, R37, R40, R41 and R45, all open questions (Q22, Q34).
- **Arithmetic check:** an independent script with Python `fractions` compared the engine's figures for all 27 worksheet rows: 27 match, 0 mismatch.
- **Handwriting check:** a second script compared each value Arnaud wrote with the exact value at his last digit.
- **Sheet checks:** `python3 -I -B tools/content/sheet.py check` on `docs/content/cell-types.md`, `sidewinder.md` and `app-texts.md`: exit 0, 0 and 0, only `info` lines. Logs: `/tmp/claude-1000/rv-m3-domain/sheet-*.log`.
- **Sources:** the three sheets are drafts, so they are not a source. Every expected value comes from REQUIREMENTS.md (Lnn is its line at 18aaf0f) or from an answer of the plan.
- **Run setup:**
  - Run date 2026-12-06; cells installed 2026-11-01 and manufactured 2026-10, so no age warning unless a row says otherwise.
  - Millivolts are typed in the Sidewinder worksheet columns `sidewinder.C1` (air, step R11) and `sidewinder.C3` (oxygen, step R42).
  - About 260 cases were judged.

## Point 1: millivolts in air and in oxygen

The sentences:
- L148: "mV in air: below 10 mV is an info, below 9.5 mV is a warning and below 9 mV is a critical warning ... The cell type has no upper limit in air."
- L149: "mV in O2: we don't want to dive with cells below 35 mV. This is a critical warning. The cell type has no upper limit in O2."

Galvanic cell:

| Case | Expected | Returned | Status |
|---|---|---|---|
| air 0, 5, 8.5, 8.99, -1 | critical | critical / valueLimit / LV5 (low 9, the number itself does not raise) | matches (requirement) |
| air 9, 9.01, 9.49 | warning | warning / LV4 | matches (requirement) |
| air 9.5, 9.51, 9.99 | info | info / LV3 | matches (requirement) |
| air 10, 10.01, 12.3, 13, 13.5, 20, 500 | nothing | nothing | matches (requirement) |
| oxygen 0, 20, 34.99 | critical | critical / LV6 | matches (requirement) |
| oxygen 35, 35.01, 50, 60, 61, 500 | nothing | nothing | matches (requirement) |
| air 8.5 | one warning, at the highest level | one warning, LV5 | matches (rules.md R3) |

Solid state sensor, the four sentences of L151:

| Sentence | Case | Expected | Returned | Status |
|---|---|---|---|---|
| "my own millivolt levels for galvanic cells ... do not apply to a solid state sensor" | the same 27 readings in air and in oxygen | no millivolt warning | none. Each run only has "not judged LV8, Q2", the open age-from-manufacture question | matches (requirement) |
| "a millivolt range printed by the model's checklist or manual does" | the KISS range "between 9 and 13" (quoted in L148) is not on the draft sheet (Q31 is open) | that range would apply | nothing, silently (not even "not judged") | waits for Q31; finding S5 |
| "the age limit ... always apply" | installed 2021-06-15 | info from 2026-05-15, warning from 2026-06-15 | the same, from LV7 | matches (requirement) |
| "the 75% linearity limit always apply" | air 21 with oxygen 74.99; air 12 with oxygen 42.85; air 8.8 with oxygen 30 | critical | critical / computedLimit / WP4#limits[0] | matches (requirement) |

## Point 2: linearity

The sentences:
- L114: "Divide that number by 0.21."
- L116: "Divide the actual millivolts by the theoretical value."
- L121: "shown as a percentage with 2 decimals".
- L124: "I wouldn't dive with a number below 75%: it is a critical warning"; "no rule for a result above 100%"; "74.996 is shown as 74.99 and raises the critical warning".

With 21 mV in air, the linearity in per cent equals the oxygen reading. Galvanic and solid state give the same results.

| Oxygen | Shown by the engine | Expected | Returned | Status |
|---|---|---|---|---|
| 75 and 75.00 | 75.00 | nothing | nothing | matches (requirement) |
| 74.99 | 74.99 | critical | critical / WP4#limits[0], on the oxygen reading | matches (requirement) |
| 74.996 | 74.99 | critical | critical | matches (requirement) |
| 74.9999 | 74.99 | critical | critical | matches (requirement) |
| 75.01 / 75.001 | 75.01 / 75.00 | nothing | nothing | matches (requirement) |
| 100, 100.00 | 100.00 | nothing | nothing | matches (requirement) |
| 100.5 | 100.50 | nothing | nothing | matches (requirement) |
| 120 | 120.00 | nothing | nothing | matches (requirement) |

Other readings:
- Air 12: oxygen 42.857 or 42.85 gives critical; oxygen 42.858 or 42.86 gives nothing.
- Air 10.5: oxygen 37.49 gives critical; oxygen 37.5 gives nothing.
- Air 0 with oxygen 40, galvanic: critical LV5, plus "not judged, zeroDivisor". This matches plan A4 (b).
- Air 0 with oxygen 40, solid state: only "not judged, zeroDivisor". This is open point O10, which no file decides.

### Arnaud's confirmed sheets

Where the readings come from:
- `docs/step-2/scans-reference-readings.json`, status "CONFIRMED by Arnaud on 2026-12-01".
- The 2026-01-31 "post flooding" table is the `other_handwriting` of the same file. It is covered by that status line, not confirmed field by field.
- N1 (Sidewinder) and N2 (O2ptima) come from `docs/step-7/m1-new-sheets-readings.md`, "Confirmed by Arnaud on 2026-12-05". N2 was judged with the same worksheet definition.

How to read the table:
- "Theo." is air ÷ 0.21. The sheet leaves its display open (Q3), so the engine shows nothing for it; the probe cut the exact value to 3 decimals for this table.
- "Engine" is the linearity as `shownForLimits` shows it: 2 decimals, cut.
- No run gave any warning.

| Sheet | Cell | Air | O2 | His theo. | Theo. exact (cut 3) | His linearity | Engine | Exact | Check by script |
|---|---|---|---|---|---|---|---|---|---|
| 2026-01-24 | 1 | 12.3 | 53.2 | 58.57 | 58.571 | 91 | 90.82 | 90.8293 | rounded |
| 2026-01-24 | 2 | 12.1 | 52.2 | 57.62 | 57.619 | 90.6 | 90.59 | 90.5950 | rounded |
| 2026-01-24 | 3 | 12.0 | 51.8 | 57.14 | 57.142 | 90.6 | 90.65 | 90.6500 | cut (rounding gives 90.7) |
| 2026-01-31 | 1 | 12.2 | 52.8 | 58.09 | 58.095 | 0.91 | 90.88 | 90.8852 | theo. cut; linearity rounded |
| 2026-01-31 | 2 | 12.1 | 51.9 | 57.62 | 57.619 | 0.9 | 90.07 | 90.0744 | rounded |
| 2026-01-31 | 3 | 11.9 | 51.5 | 56.66 | 56.666 | 0.91 | 90.88 | 90.8824 | theo. cut; linearity rounded |
| 2026-02-14 | 1 | 12.5 | 53.5 | 59.52 | 59.523 | 0.9 | 89.88 | 89.8800 | rounded |
| 2026-02-14 | 2 | 12.0 | 52.0 | 57.14 | 57.142 | 0.91 | 91.00 | 91.0000 | exact |
| 2026-02-14 | 3 | 12.3 | 51.7 | 58.57 | 58.571 | 0.88 | 88.26 | 88.2683 | rounded |
| 2026-02-27 | 1 | 12.5 | 53.4 | 59.52 | 59.523 | 90 | 89.71 | 89.7120 | rounded |
| 2026-02-27 | 2 | 12.1 | 52.3 | 57.62 | 57.619 | 90.7 | 90.76 | 90.7686 | cut (rounding gives 90.8) |
| 2026-02-27 | 3 | 12.6 | 52.7 | 60 | 60.000 | – | 87.83 | 87.8333 | no linearity written |
| 2026-09-12 | 1 | 12.3 | 55.1 | – | 58.571 | – | 94.07 | 94.0732 | nothing written |
| 2026-09-12 | 2 | 11.9 | 52.7 | – | 56.666 | – | 93.00 | 93.0000 | nothing written |
| 2026-09-12 | 3 | 12.0 | 53.1 | – | 57.142 | – | 92.92 | 92.9250 | nothing written |
| 2026-10-24 | 1 | 12.2 | 52.5 | 58.09 | 58.095 | 90 | 90.36 | 90.3689 | theo. cut; linearity rounded |
| 2026-10-24 | 2 | 11.8 | 50.0 | 56.19 | 56.190 | 89 | 88.98 | 88.9831 | rounded |
| 2026-10-24 | 3 | 11.9 | 50.6 | 56.66 | 56.666 | 89 | 89.29 | 89.2941 | theo. cut; linearity rounded |
| 2026-01-31 post-flood | 1 | 12.2 | 52.9 | 58.09 | 58.095 | 91% | 91.05 | 91.0574 | theo. cut; linearity rounded |
| 2026-01-31 post-flood | 2 | 12.0 | 52.5 | 57.14 | 57.142 | 92% | 91.87 | 91.8750 | rounded |
| 2026-01-31 post-flood | 3 | 12.1 | 52.2 | 57.62 | 57.619 | 91% | 90.59 | 90.5950 | rounded |
| N1 2026-07-31 | 1 | 12.2 | 53.2 | – | 58.095 | – | 91.57 | 91.5738 | nothing written |
| N1 2026-07-31 | 2 | 11.9 | 51.3 | – | 56.666 | – | 90.52 | 90.5294 | nothing written |
| N1 2026-07-31 | 3 | 11.9 | 51.7 | – | 56.666 | – | 91.23 | 91.2353 | nothing written |
| N2 O2ptima | 1 | 10.2 | 55.3 | – | 48.571 | – | 113.85 | 113.8529 | above 100%: no rule (L124), engine gives nothing |
| N2 O2ptima | 2 | 10.2 | 52.3 | – | 48.571 | – | 107.67 | 107.6765 | as above |
| N2 O2ptima | 3 | 10.3 | 56.1 | – | 49.047 | – | 114.37 | 114.3786 | as above |

**No difference is larger than a rounding or a cut of his last digit.** The engine's linearity is the exact fraction cut to 2 decimals in all 27 rows.

## Point 3: age of a cell

The sentences:
- L179: "It starts 1 month before the limit ...: an info (blue) during that month, then a warning (orange) at the limit."
- L146: "The limit is 12 months from the date of installation by default".
- L147: "a second warning at 18 months from the date of manufacture".
- L135: "When the date has no day, the limit counts from the 28 of that month." For a missing manufacture date: "It is an info (blue)."
- L151: "a 5 year limit, counted from the date of installation".

| Cell | Limit date | Before the month | Month starts (info) | Limit day | Status |
|---|---|---|---|---|---|
| galvanic, installed 2025-01-15 | 2026-01-15 | 2025-12-14 nothing | 2025-12-15 | warning; also the day after | matches (requirement) |
| installed 2024-08-31 | 2025-08-31 | 2025-07-30 nothing | 2025-07-31 | warning | matches |
| installed 2025-03-31 | 2026-03-31 | 2026-02-27 nothing | 2026-02-28 (31 Feb becomes 28 Feb) | warning | matches (decision E) |
| installed 2024-02-29 | 2025-02-28 | 2025-01-27 nothing | 2025-01-28 | 2025-02-28 warning | matches (decision E) |
| installed 2025-05-31 and 2025-10-31 | 2026-05-31, 2026-10-31 | nothing | 2026-04-30, 2026-09-30 | warning | matches (decision E) |
| manufactured 2024-08-31 | 2026-02-28 | 2026-01-27 nothing | 2026-01-28 | warning (LV2) | matches (decision E) |
| manufactured 2024-08, no day (counts from the 28th) | 2026-02-28 | 2026-01-27 nothing | 2026-01-28 | warning | matches (L135) |
| manufactured 2024-02, no day | 2025-08-28 | 2025-07-27 nothing | 2025-07-28 | warning | matches (L135) |
| manufactured 2024-09-30 | 2026-03-30 | 2026-02-27 nothing | 2026-02-28 | warning | matches |
| manufactured 2024-12-31 | 2026-06-30 | – | 2026-05-30 | – | matches |
| solid state, installed 2021-06-15 | 2026-06-15 | 2026-05-14 nothing | 2026-05-15 | warning (LV7) | matches (requirement) |
| solid state, installed 2020-02-29 | 2025-02-28 | 2025-01-27 nothing | 2025-01-28 | warning | matches (decision E) |
| solid state, installed 2021-08-31 | 2026-08-31 | 2026-07-30 nothing | 2026-07-31 | warning | matches |
| `judgeRun`, installed 2025-12-06, run 2026-12-06 | – | – | – | warning / cellAge / LV1 | matches (L179, A16 d) |
| no manufacture date (galvanic or solid state) | – | – | – | info / GR7 | matches (L135); for solid state, open point O2/Q4 |
| no installation date | – | – | – | "not judged, noInstallationDate" | open point O5 |

- **Decision E is applied**, both to the limit and to the start of the month before it.
- No sentence of REQUIREMENTS.md speaks against decision E. L103 ("we always choose the most conservative") supports the earlier day.
- **The edge found by the domain check of the specification (B1) was applied.** LV1, LV2 and LV7 have `numberRaises: true`, and the engine warns on the limit day itself, as L179 and A16 (d) say.

## Point 4: the Sidewinder checklist

| Case | Sentence | Expected | Returned | Status |
|---|---|---|---|---|
| Battery empty | L205: recording the voltage "is optional" | nothing | nothing | matches (requirement) |
| Battery 0.5, 1.0, 1.24 V | L88, and the printed "(>1.25V)" | warning | "not judged V14#limits[0], Q17", wouldRaise false | **differs: not judged where a sentence decides**; finding S1 |
| Battery 1.25 V | F2 is open | not judged | not judged | matches (open point) |
| Battery 1.26, 1.64, 3 V | inside the printed range | nothing | "not judged, Q17" | differs, harmless; S1 |
| R35, negative check | L219: "Its timer stops at 60 seconds, with no possibility to keep going" | 60 s, maximum, keep going not offered | 60 s, maximum, not offered | matches (requirement) |
| R36, the sentence shown | L219: "the application shows that sentence" | "(Longer is not necessary and will damage the diaphragm.)" | that text | matches (requirement) |
| R37, positive check, default | L219: "we default to 3 minutes"; P30: keep going offered | 3 min, offered | 3 min, minimum, offered, from GR2 | matches (requirement + P30) |
| R37 asked for the negative check role | rules.md R11 rule 3 | the row's own role | **60 s, maximum, not offered, from GR1** | differs from the specification; finding S3 |
| R46, pre-breathe, "for at least 5 minutes" | L91, L93 | 5 min, minimum; keep going still open (Q28) | "not decided, Q28": the 5 minutes are lost | differs; finding S4 |
| Held 30 s, 61 s or 2:59 on R37 | open point O7 | not judged | not judged, nothing recorded | matches (open point) |
| Failed R8, R20, R35 (mandatory) | L86 | critical | critical / failedStep / GR9 | matches (requirement) |
| Failed optional step | L86 | warning | warning / GR8, proved on the invented row `trial.R7` with the shipped cell types (the Sidewinder draft has no optional step) | matches (requirement) |
| Failed R15, R16, R17, R46 (tick undecided: Q14, Q27) | L86: at least a warning under either tick | warning | "not judged GR8", no warning | differs; finding S2 |

## Point 5: open points and questions

| Point | Really open? | Code meanwhile | Warns more? Anything false? |
|---|---|---|---|
| O1 | Yes (Q3) | exact value | Yes; makes no difference on his sheets |
| O2/Q4 | Yes | info for every cell | Yes; the info is true |
| O3 | Yes | applies | Yes; no sheet reaches it today |
| O5 | Yes, waits for R2 | not judged | – |
| O6 | Presentation (F9), not for Arnaud (D20) | judged | Yes |
| O7 | Yes | not judged | – |
| O8 | **Decided by L151** for the shipped file (LV9 names `all`) | applies to every cell | Yes; not a question for Arnaud |
| O9 | Engineering | judged | Yes |
| O10 | Yes, solid state only | not judged | – |
| O12 | For the main session | not judged | **No, it warns less:** S1 and S2 |
| O13 | Settled | applied | proved |
| O14 | Settled by L148 | – | – |
| O15 | For the main session | not judged | no shipped limit reaches it |
| Q2 | Yes | not judged | – |

The run proved that no galvanic millivolt level of Arnaud's is applied to a solid state sensor.

## Findings

### Must be corrected before the merge

None.

### Should be corrected, can come later

**S1. The Sidewinder battery is never judged, even at 0.5 V.** This is "not judged" where a sentence decides. It should be settled before the Sidewinder sheet is validated (gate 1), together with a decision of the main session on O12.
- **Where:** `assets/checklists/sidewinder.json`, value V14, has `side` and `numberRaises` both undecided (Q17). It comes from `docs/content/sidewinder.md`:475, "warning when ? (Q17) 1.25 V".
- **What is wrong:** Q17 (sidewinder.md:1078) asks only "Is a voltage of exactly 1.25 V a warning?" (F2). The sheet format writes side and edge in one word, so the side became undecided too.
- **Evidence (run):** 0.5, 1.0 and 1.24 V each return "not judged", wouldRaise false. L88 says "a value outside a range printed by a checklist is a warning also for battery voltages", and these values are outside "(>1.25V)" whatever F2 answers.
- **Correction:**
  - Let a sheet decide the side alone ("warning when below ? (Q17) 1.25 V"), or split the word in FORMAT.md, line 570.
  - Then apply O12 reading 2: judge when every answer of the open edge gives the same result.
- Until then, only the mandatory tick of the step protects the diver.

**S2. A failed step whose tick is undecided gives no warning.** It belongs with S1, under O12.
- **Where:** Sidewinder R15, R16, R17 (Q14) and R46 (Q27); `judgeFailedStep` in `lib/rules/answer_rules.dart`; rules.md R10.6.
- **Evidence (run):** "not judged GR8", no warning.
- **Why it is wrong:** L86 says "A failed step is a warning if the step is optional and a critical warning if it is mandatory", so either answer gives at least a warning.
- **Correction:** record the level that every answer reaches (the lower of GR8 and GR9) and leave only the rest as "not judged". Or have the sheets decide those ticks.

**S3. `resolveDuration` takes the role asked before the role of the row.** It should be fixed before the gate of M3, because M6's timers will call it.
- **Where:** `lib/rules/durations.dart`:143, `chosen.forRole ?? role ?? _singleRole(row)`.
- **Evidence (run):** `resolveDuration(R37, StepRole.negativeCheck, cellTypes)` returns 60 s, maximum, keep going not offered, from GR1, for the positive check. That is a wrong duration and a wrong kind for that step.
- **Why it is wrong:** rules.md R11 rule 3 says "the general rule whose `defaultFor` is the role of the row".
- **Correction:**
  - Use `chosen.forRole ?? _singleRole(row)`.
  - Return `NoDuration` or "not decided" when the role asked is not one of the row's roles.
  - Add an R11 row that asks for a role the row does not have.

**S4. A decided duration is lost when only "keep going" is open.** It should be fixed before M6, the timers.
- **Where:** `lib/rules/durations.dart`:125-131; any undecided part, `keepGoing` included, makes the whole result `DurationNotDecided`.
- **Evidence (run):** R46, the pre-breathe, printed "for at least 5 minutes", returns "not decided, Q28".
- **Why it matters:** L91 says the application "shows the duration of the test" and offers a timer; L93 says "the step and its timer are kept".
- **Correction:** return the number, unit and kind, with only "keep going" marked not decided. Add an R11 row for it.

**S5. A solid state sensor on a Sidewinder has no millivolt protection, and nothing says so.** It should be settled in Q31 of the Sidewinder sheet before gate 1, or in M4 when units are created.
- **Evidence (run):** a solid state sensor at 5 mV in air gives nothing.
- **Evidence (arithmetic, not run):** a low reading in air raises the linearity, so the 75% limit does not catch it: 5 mV in air and 25 mV in oxygen give 105%.
- **Why it is wrong:** L151 says "a millivolt range printed by the model's checklist or manual does" apply, and L148 quotes the KISS range "between 9 and 13". The draft leaves that range out, and Q31 (sidewinder.md:1188) does not mention solid state sensors.
- **What makes it reachable:** L138 says only the Symbios officially supports solid state sensors, but the model file has no list of allowed cell types.
- **Correction:** add the solid state case to Q31, or let a model file restrict its cell types (a format change for M4).

### Remarks

- **R1. Some implementer questions should not go to Arnaud.**
  - Report-1, question 1 (O13) is settled.
  - In report-2, O8 is decided by L151 and O6 is presentation.
  - Still open: O7, O10 and Q2/Q4 of the cell-types sheet. They are already in the sheets or in the next batch.
- **R2. The engine and the JSON's computed column differ by 0.01 in 6 rows.** The column `computed_linearity_pct` of `scans-reference-readings.json` is rounded, while the engine cuts, as L124 requires: 90.83/90.82, 90.60/90.59, 90.89/90.88, 88.27/88.26, 90.77/90.76, 90.37/90.36. No test may use that column as the engine's expected output.
- **R3. Arnaud's sheets use no single rounding mode.** He cuts the theoretical value in 5 cells (58.09, 56.66) and rounds it elsewhere (57.62). He cuts the linearity in 2 cells (90.6 for 90.65, 90.7 for 90.7686). This is evidence for Q3 and for the import (M9), not an engine defect.
- **R4. Every solid state cell carries "not judged LV8, Q2" on every run.** This is expected while Q2 is open; the M5 screen will show it each time.
- **R5. Real linearities go above 100%.** Arnaud's O2ptima sheet gives 107.67 to 114.37%. The engine rightly gives nothing (L124); M6 should expect such values.

## What I did not check

- The code and the tests themselves (the other two reviewers do that), and `run_closer`.
- Any model other than the Sidewinder, the FX CCR example of L143, and the R9 tolerances: there are no shipped sheets for them.
- The screens, and the translations.
- A run with two answers for one step. My first probe made one by mistake (R20 both passed and failed) and got no failedStep warning. I discarded that result and did not check whether the database or the adapter can ever produce such a run.

## Questions for Arnaud

None new. These are already written and waiting: F2/Q17, Q31 (S5 adds the solid state case), Q14, Q27 and Q28 of the Sidewinder sheet, Q2 and Q4 of the cell-types sheet, O7 and O10. S1 to S4 are for the main session.
