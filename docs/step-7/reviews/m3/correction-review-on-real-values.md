# Domain check of the M3 correction round (commit 4559478)

Nothing that was right has moved. Nothing the corrected engine records is made false by any possible answer. A few cases say less than every answer would give, and some documents and questions need small fixes. **Verdict: merge.** The fixes can follow the merge.

## Findings

| Finding (review, label) | Status | Evidence |
|---|---|---|
| Check on real values S1: Sidewinder battery never judged | Closed as D36 decides it (still "not judged") | Battery at 0.5, 1.2, 1.24, 1.249, 1.25, 1.2501, 1.26, 1.64 and 3 V gives "not judged V14#limits[0], Q17". rules.md:973 states it as a point for the main session and the sheet. Variant sw-A (side low, edge open) gives a warning below 1.25 V, "not judged" at 1.25 V, nothing above. |
| Values S2: failed step with an undecided tick gives no warning | Closed | R15, R16, R17 (Q14) and R46 (Q27) each give warning / failedStep / GR8, plus "not judged GR9" with the tick's question. Skipped gives nothing. |
| Values S3: duration taken from the role asked, not the row's | Closed | R37 asked for the negative check: no duration. R35 asked for the positive check or the pre-breathe: no duration. |
| Values S4: duration lost when only "keep going" is open | Closed | R46 returns 5 min, minimum, keep going `notDecided`, question Q28. |
| Values S5: solid state sensor has no millivolt protection | Not closed (not sent to the round) | Solid state at 5 mV in air: still only "not judged LV8". Waits for Q31 / MC. |
| Values R1: implementer questions that should not go to Arnaud | Closed | O13, O8, O6 and O9 are now written as decided, each with its sentence (rules.md §7). |
| Values R2: rounded column of the scans file | Closed | rules.md:691 |
| Values R3, R4, R5 (remarks) | No action needed; unchanged | probe output |
| Engine and closing review findings | Not mine to check (I ran the engine, I did not review the code) | – |
| N1: an undecided age edge says less | New | Variant J (LV1 edge open), limit day 2026-01-15: "not judged". Both answers give at least the info of the month before. |
| N2: an undecided level says less | New | Below the bound, every answer warns, yet the result is "not judged, wouldRaise true" (sw-B battery, H oxygen 30 mV, N linearity 74.99). In variants L and L2, the info of the month before is identical under every answer, yet it is "not judged". |
| N3: rules.md quotes D36 for words D36 does not hold | New (documentation) | rules.md:526, :537 and 9.29 |
| N4: record keyed GR8 names an "optional" step | New | GR8 "what" = "level of a failed step that is optional" |
| N5: tick and GR8 both undecided: only the tick's question is named | New, minor | Variant Q |
| N6: R46 returns its 5 min when asked for a check role | New, minor | duration probe |
| N7: wording of the four questions; the "already waiting" list | New | correction report, "Questions for Arnaud" |
| N8: `notJudgedAtClosing` has no text on the app-texts sheet | New | grep of app-texts.md: nothing |
| N9: a refused completion against L174 | Note only | D36 (2) |

## Blocks the merge

None.

## Does not block the merge

**N3. rules.md quotes as D36's words sentences that are not in D36.** Where: before the gate of M3.
- rules.md:526 and :537, and decision 9.29 ("D36 says so in so many words"), quote "A bound whose side is not decided is "not judged" (the answers differ)" and "A level that is not decided is "not judged"".
- Those sentences are only in the brief, `tools/workflows/m3-rules-corrections.js:24`. D36 in `docs/step-7/decisions.md` (main checkout) says "judged where every possible answer gives the same result, and only there … where the answers differ, nothing is judged".
- So the code does something other than D36's written text wherever every answer gives "nothing". It returns "not judged" in these cases:
  - sw-B battery at 1.25 V and above;
  - variant G, air at 10 mV and above;
  - variant H, oxygen at 35 mV and above;
  - variants L and L2, before the month before the limit;
  - R5.8 and R5.19.
- This never warns falsely. It only adds "not judged" entries.
- Correction: either the main session adds those two sentences to D36, or rules.md cites the brief and not D36. Under D36's text alone, those cases would give "nothing".

**N2. An undecided level says less than every answer.** Where: the main session decides. The month-before part belongs to M4.
- Below the bound, every answer raises at least info. For a printed limit, L88 makes it at least a warning ("a value outside a range printed by a checklist is a warning also for battery voltages"). The engine returns "not judged, wouldRaise true".
- The failed-step rule of D36 records the lower level for the same kind of situation.
- Gravest sub-case, variants L (LV7) and L2 (LV1), level open, inside the month before the limit:
  - The engine gives "not judged".
  - Every answer gives exactly the same info, cause `cellAgeNearing`, level from GR5, not from the open level.
  - So it is "not judged" where every answer gives the same result, which goes against D36's own text, not only the brief's.
- Correction: judge the month before independently of the open level of the limit.

**N1. An undecided age edge says less than both answers.** Where: main session, with N2; M4.
- Variant J (LV1 edge open), on the limit day 2026-01-15: the engine gives "not judged".
- Edge true gives warning / cellAge; edge false gives info / cellAgeNearing. Both give at least info. The day before shows that info.
- This follows D36 ("where the answers differ, nothing is judged"). It is inconsistent with the failed-step rule, which records the lower level.
- Correction: decide whether "record the level that both answers reach" also covers an age edge, an undecided level and a linearity level.

**N4. A failed step with an undecided tick is recorded under GR8, whose text describes an optional step.** Where: a sentence in rules.md R10 before the gate of M3; the history screen in M7.
- The level (warning) is true under both answers: L86, "A failed step is a warning if the step is optional and a critical warning if it is mandatory".
- But GR8's "what" in the cell types file is "level of a failed step that is optional". If Q14 or Q27 is answered "mandatory", the immutable record names the rule of an optional step.
- The frozen copy keeps the undecided tick, so a reader can tell the two apart.
- Correction: say in R10 that such a row means "at least this level". The M5/M7 screens must not show GR8's "what" for a row whose frozen tick is undecided.
- Reachable only with draft sheets: gate 1 forbids shipping a draft.

**N5. Tick and GR8 both undecided.** Where: nothing, or later.
- Variant Q gives "not judged GR8, question Q14". GR8's own question (Q90) is not named, though answering Q14 "optional" still leaves the case unjudged.
- Not reachable today: GR8 is decided in the cell types draft.

**N6. R46 returns its duration when asked for a check role.** Where: M6.
- R46's role is open (Q27). Asked for the negative or the positive check, it returns 5 min, minimum, keep going `notDecided`.
- Q27 ("Is this row the pre-breathe …? Yes or no") cannot make R46 either check. This follows R11.25 by design.
- Correction: M6 asks a row only for its own decided role.

**N7. The four questions for Arnaud, and the "already waiting" list.** Where: the main session, before it sends the batch.
- Each quote was found word for word in REQUIREMENTS.md with `grep -F` (1 hit each). Each point is open: no sentence and no plan answer decides it. A9 (c) only says the time held is recorded; A4 (b) is about galvanic cells.
- **Q1 (O7):** fine. "its minimum" is our word, not his (P30 says only "not a maximum"). "a warning, or only recorded" leaves out the other two levels.
- **Q2 (O10):** "A solid state sensor reads 0 mV in air" reads as a fact about such sensors. Write "When a solid state sensor reads 0 mV in air, …".
- **Q3 (O3):** asks two things, and half of it is already decided.
  - For a limit "we added", L151 and answer A17 (c) decide it: "if it does not, we use the 75% threshold by default"; "my own millivolt levels for galvanic cells, which come from no model's documentation, do not apply to a solid state sensor". It does not apply.
  - Only the user-edited limit is open. Narrow the question to that case and drop "Meanwhile the code applies it".
  - The code's interim choice contradicts L151 for limits we added. It cannot be reached today: the only limit of the Sidewinder file is V14, a battery limit. It should be corrected before the Symbios sheet (MC).
- **Q4 (O5):** "the same info" suggests the answer. Better: "Does a cell without an installation date get a warning? At which level?"
- The "already waiting" list omits Q3 (O1) of the cell types sheet and Q31 (S5) of the Sidewinder sheet.
- O2, O4 and O15 are correctly left out of the four questions. O2 is Q4 of the cell types sheet. O4 goes to the general list (F19). O15 is for the main session.

**N8. The "could not be judged" row has no text on the app-texts sheet.** Where: before M7.
- No text for `notJudgedAtClosing` is on `docs/content/app-texts.md`. A text a diver reads must be on a validated sheet (gate 1).

**N9. A refused completion and L174.** Where: nothing (D36 (2) decides it).
- L174 says "The application still never blocks: the diver can complete the checklist." A completion is refused when the rules throw.
- This is reached only through a bug or an unreadable frozen copy, and the abort stays possible. rules.md 2.8 could quote L174 and say why.

**S5 (from the first check), still open:** waits for Q31 / MC.

## Point by point

**1. Nothing that was right has moved.**
- The first check's probe ran unchanged on 4559478. I changed only its output path. 289 lines of output; 278 are judgement lines:
  - air 36;
  - oxygen 18;
  - linearity 31 (22 runs, 9 shown values);
  - other linearity readings 14;
  - **Arnaud's 27 confirmed cells**;
  - ages 118 (the day before, the limit day, the day after, the month before, end-of-month installations, no manufacture date, no installation date);
  - battery 8, durations 9, time held 8, failed steps 8, one whole run.
- `diff` against `/tmp/claude-1000/rv-m3-domain/probe-output.txt`: 7 lines differ, all intended (S3, S4, S2). Every millivolt, linearity, age and sheet line is byte-identical.
- The three generated JSON files are identical (`cmp`) to the first check's copy, so every difference comes from the engine.
- The first check's Python scripts (fractions, handwriting) are not in its folder. The 27 sheet lines are byte-identical to the output they verified.
- Sheet checks (`python3 -I -B tools/content/sheet.py check docs/content/<sheet>.md`):

| Sheet | Exit | Lines | Same as first check |
|---|---|---|---|
| cell-types | 0 | none | – |
| sidewinder | 0 | 10, all info | yes (`diff`) |
| app-texts | 0 | 5, all info | yes (`diff`) |

No sheet under `docs/content` changed between 18aaf0f and 4559478.

**2. Decision D36 (1).**
- On the real Sidewinder draft, R15, R16, R17 (Q14) and R46 (Q27) each record warning / failedStep / `cell-types.GR8`.
  - Every answer reaches that level under L86: optional gives a warning, mandatory gives a critical warning.
  - The diver still sees "not judged `cell-types.GR9`" with Q14 or Q27, that is, whether it is critical.
- The battery stays "not judged" at every voltage, and rules.md §8 says so.
- Invented variants (`/tmp/claude-1000/rc-m3-domain/variants`), each against what every answer gives:

| Variant | What every answer gives | Engine | Status |
|---|---|---|---|
| Edge open, side decided: V14 (sw-A), LV3, LV5, LV6, WP4 | Strictly beyond: both raise. On the number: they differ. Inside: neither raises. | Warning with no edge recorded / "not judged" / nothing (F at 9 mV: the warning of LV4, plus "not judged LV5") | Matches |
| Hardware open (sw-D) | Below 1.25 V: they differ | Below: "not judged"; on or above: nothing | Matches |
| Cell type open (I = LV4, K = LV1, O = LV9) | – | Not raised: nothing; raised: "not judged"; LV9: the part's limit still judges every cell | Matches |
| Level open (sw-B, G, H, N, L, L2) | – | Never a level higher than an answer would give | Says less: N2 and N3 |
| Age edge open (J) | – | Limit day: "not judged" | Says less: N1 |

- No case found where a recorded warning or level is made false by an answer.

**3. Durations on the real file.**

| Row | Result | Source | Status |
|---|---|---|---|
| R35, negative check | 60 s, maximum, keep going not offered | L219: "Its timer stops at 60 seconds, with no possibility to keep going" | matches (requirement) |
| R37, positive check | 3 min, minimum, keep going offered, from GR2 | L219: "we default to 3 minutes"; P30 | matches (requirement) |
| R46, pre-breathe | 5 min, minimum, keep going `notDecided` (Q28) | printed KISS S2.10 "for at least 5 minutes" | matches (source document only) |

- A role the row does not have gives no duration: R35 asked for the positive check or the pre-breathe; R37 asked for the negative check or the pre-breathe. The exception is R46 (N6).

**4. Open points.**
- O13 is written as decided (L179 and A16 (d)). So is O8 (L151, the linearity limit that always applies), and O6 and O9 as engineering points, each with its sentence.
- O7, O10, O3 and O5 are left open. O3 is only half open (N7).

**5. The abort row** (`notJudgedAtClosing`, level warning, no limit; rules.md 2.4.2 and 2.8).
- No sentence of REQUIREMENTS.md contradicts it:
  - L173 ("abort at any moment"; "kept in the history"; "Its values count in the statistics"): the row removes no value;
  - L89: "warning" is one of the three levels;
  - L87: "warn and record".
- No sentence says what such a record must show. Its level has no source, as D36 says. The text a diver reads is missing (N8).

## Scripts and commands

- **`tools/check.sh`** in `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m3c-b`: exit 0.
  - Last lines: "00:37 +1696 ~1: All tests passed!", "test report: 81 suites, 1 skipped test(s), 1 allowed", "coverage: 6463 of 6615 lines = 97.70% (minimum 85%)", then the Linux integration tests "00:30 +3: All tests passed!" and "PASS".
  - Log: `/tmp/claude-1000/rc-m3-domain/check.log`.
- **`git status --short`**: empty before and empty after.
- **Probes**, each run in the copy `/tmp/claude-1000/rc-m3-domain/copy` with `flutter test test/probe/<file>`, each exit 0. Output files are in `/tmp/claude-1000/rc-m3-domain`.

| Probe file | Output file |
|---|---|
| `domain_probe_test.dart` (the first check's, unchanged) | `probe-output.txt` |
| `partial_probe_test.dart` | `partial-output.txt` |
| `duration_probe_test.dart` | `duration-output.txt` |

- **Variant generator:** `python3 -I -B scripts/make_variants.py` (in my scratch folder), exit 0.

## What I did not check

- The code and the tests themselves, and the faults of the correction report.
- `closing_record_test` and the lint.
- Screens and translations.
- Any model other than the Sidewinder and the invented variants.

## Questions for Arnaud

None new. The fixes to Q1 to Q4 (N7) are for the main session.
