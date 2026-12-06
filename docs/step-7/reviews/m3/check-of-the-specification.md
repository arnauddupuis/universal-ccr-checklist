## Domain check of the M3 rules specification (no code yet)

I found **no row with a wrong expected output** and no wrong level or side. There are no blocking findings. Two rules say more or less than the source (A1, A2), one decided point is presented as open (B1), and several weaker findings follow.

**What was checked:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_ae789bdb-c8d-1/docs/step-7/rules.md` (858 lines), at commit `6543242762a7a29b117495f64545fdba0af2195e` of branch `worktree-wf_ae789bdb-c8d-1`. `git status --short` in that worktree is empty. It is checked against:
- REQUIREMENTS.md of the same worktree;
- `docs/step-5/plan.md`: "Answers from Arnaud", P30, and the row "Numbers";
- `docs/step-5/requirements-coverage.md`, section M3;
- `docs/step-7/decisions.md`, D20.

`docs/content/cell-types.md` is a draft and was not used as a source. I wrote nothing in the repository. My scripts are in `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/dc-m3/`.

## Counts

| What | Checked | Result |
|---|---|---|
| Quotations of REQUIREMENTS.md in the form `L<n>: "…"` | 76, by script | 76 found at the line given (`q.py`, exit 0) |
| Other REQUIREMENTS quotes | 5, by `grep -F` | all found: L103 "the higher of the low ends", L179 "then a warning (orange) at the limit", L148 "below 10 mV is an info…", L145 "we cannot make a rule out of it", L143 "a cell at 8.8 mV is inside that range" |
| Quotes of the plan | A17 (d), A6 (d), A4 (b), row "Numbers", P30, gate 2 | found, by grep |
| Quotes of decisions A to F | decision C, decision E | found in the main checkout only, in `tools/workflows/m3-rules.js` lines 27-30. D35 is staged in `docs/step-7/decisions.md` of the main checkout and absent from the worktree |
| Requirement rows of M3 | section 1 against the coverage file | 45 = 45, the same IDs and lines (diff by script: SAME). The brief's "46" is wrong; the coverage file says 45 |
| Rules | R1 to R12, general rules 2.5, section 4 (12 lines), section 5 (21 lines), open points O1 to O14 | see findings |
| Decision-table rows | 165 (R1 14, R2 7, R3 13, R4 15, R5 16, R6 6, R7 27, R8 18, R9 16, R10 11, R11 16, R12 6); the author says "about 170" | see below |

On the 165 rows:
- **Right: 164.** **Wrong expected output: 0.** One row, R8.16, is not testable (no input of its own).
- **Recomputed by my own scripts:**
  - all of R2, R3, R7, R8, R9;
  - R1.1-R1.7, R1.9, R1.14 and R1.10/R1.11 (via V3 at 6.34 and 6.35);
  - R4.1-R4.6 and R4.13;
  - the wouldRaise of R5.1 and R5.4-R5.6, and the decided limit of R5.16;
  - R12.2 and R12.3;
  - the 8.8 mV example against L148, and the fixtures of LIN-18/19 and CELL-15.

  Tools: `calc.py` (exact fractions; calendar adding months with the last day of the month; time before = limit date minus GR4) and `rows.py` (Decimal comparisons).
- **Checked by reading the rule only:** the other rows of R1, R4, R5, R6, R10, R11 and R12.

## Findings

### A. A rule that says more or less than its sentences

**A1. R8 rule 5 (rules.md:598), "Every limit and every rule judges a computed value as shown, never its exact value."** It widens to every computed value a rule given for the linearity. The sources disagree; I pick none:
- Plan line 61, "Numbers": "A computed value such as the linearity is not stored as a rounded number: the two readings are stored. **One exception**, decided by Arnaud (A6): the 75% limit is judged on the percentage as it is shown, with two decimals, cut and not rounded."
- Decision F (`m3-rules.js` line 30) ends "…and the limit is judged on the value as shown", in a sentence about "the linearity and every other computed value".
- A6 (c) and (d), and L124, are about the 75% only.

R9 rule 5 inherits this widening, and it would apply to the computed columns of the FX CCR tables. No row tests it on a value other than the linearity. The main session should settle it; it is not a question for Arnaud.

**A2. R11 rule 1 (rules.md:698), "None: no duration."**
- L91: "When neither the checklist nor the manufacturer's manual gives a duration for the negative or the positive check, the default is 60 seconds for the negative check, as a maximum, and 3 minutes for the positive check."
- FORMAT.md lines 597 and 606 allow `Duration: none`. Check 31 (line 909) forbids `default` without a role, but does not forbid `none` on a row whose `Role` is negative check or positive check.
- So such a row, in a sheet or later in a checklist made by the user, gets no duration. L91 says it gets the default.
- What is right: either the format refuses `none` on such a row, or R11 falls back to the general rule. This is engineering: L91 decides the content.

### B. A decided point presented as open, or an open point presented as decided

**B1. O13, the edge of an age limit (rules.md:823), and the author's question 1.** The sentences, with no choice made:
- L146: "A cell past its age limit is a warning."
- L151: "A solid state sensor past its limit is a warning."
- L179: "an info (blue) during that month, then a warning (orange) at the limit."
- A16 (d) (plan:401): "Yes: an info during the month before a limit, a warning at the limit."
- L147: "a second warning at 18 months".

L179 and A16 (d) name the exact moment the warning starts. With the "after the limit date" reading, nothing in those sentences covers the limit day itself. The point looks answered by L179 and A16 (d), not open.

The document is also inconsistent with itself. Section 5 (lines 774, 776, 789) pins `numberRaises` true as backed by L179 for CELL-11a, CELL-12 and CELL-18, while O13 calls the same point open. The shipped-values test therefore decides it meanwhile. Either drop the question or stop citing L179 as the source in section 5.

**B2. The FX CCR example (rules.md:401).** It says both "the level and the edges of its printed range are not decided" and "Nothing is 'not judged'". Under R5 / decision C, an undecided edge of the printed range gives a "not judged" entry. The claim holds only once the FX CCR sheet decides that range. The result for the cell is right: one critical warning, `cell-types.LV5`. My check: 8.8 is below 10, below 9.5 and below 9, and inside 8.5 to 13.

**B3. O7, a test held for less than its minimum (rules.md:817), and R11 rule 6.**
- L91: "offers a button to run a timer if the user wants to". So a short `held` is not proof of a short test.
- L92 says only "The time a test was really held is recorded."
- Showing the diver a "not judged / heldBelowMinimum" entry says more than these two sentences. The question itself is fair diving content. Under D20 it can wait for the batch of questions, and the interim could show nothing.

**B4. O10, a reading of zero in air.** A4 (b) (plan:358): "a saved 0.0 is a recorded measurement (a critical warning, a zero on the charts, no linearity)". That decides "no linearity" and the critical warning of a galvanic cell (through its millivolt level). It does not decide the solid state sensor, whose only protection is the 75% limit (L151). So O10 is open for the solid state sensor only, and the question should say so.

**B5. O3.** It is a real reading of L151 ("a millivolt range printed by the model's checklist or manual does"). But no sheet has such a limit today (rules.md:813), so under D20 it need not go to Arnaud now.

**B6. Q2 of the draft (rules.md:448, 832).** It may be answered by these two sentences, but they are not decisive. I pick none:
- L179: "It applies to the three age limits (installation, manufacture, solid state)." This counts one limit for the solid state sensor.
- L151: "the age limit and the 75% linearity limit always apply" (singular).

The behaviour while it is open ("not judged" with Q2) follows decision C.

### C. A sentence that is missing from the specification

- **C1. L86: "A step that is not optional cannot be skipped."** It is in no rule and given to no milestone. R10.4 judges only an optional step that was skipped. A mandatory step with state `skipped` in the input (a scan, an import) gives nothing, and the specification does not say so.
- **C2. L104** ("when a manufacturer's checklist and its manual disagree, the more conservative always wins") is quoted nowhere. It is a matter for the sheets, like L103, but R3 and R11 cite only L103.
- **C3. L216** ("any drop is a warning") and **L217** ("both intermediate pressures within 9.5 ± 0.5 bar and stable ("It is prohibited to dive the unit" otherwise)") are not quoted. R9.9-R9.16 and R2 follow them in shape and are marked as content (MC). They should be named as left to the FX CCR sheet.
- **C4. L93** (a pre-breathe left unticked appears in the record as skipped) is not named. It belongs to M7, like the other line on unanswered steps.
- **C5. L127**: "a reading outside the printed tolerance is a warning", together with the PO2 table's "+/- 0.05" printed without a unit. R9 rule 4 gives `unitsDiffer`, never a warning, unless the FX CCR sheet gives that tolerance a unit. bar is the unit, from L37: "PO2 is always in bar". The specification should say that the sheet must write it.

All the other sentences of "### Fields", "### Linearity worksheet", "### O2 cells" and the limits of "### Pre-configured checklists" are either:
- in a rule: L84 (left to M7), L86 failed step, L87, L88, L89, L91, L92 (O7), L99 (sheet), L102, L103, L109-L124, L127, L135, L143, L145-L151, L179;
- or left to a content sheet: L208, L209, L211, L218, L219, L221.

### D. Other

- **D1. Fixture values equal to real ones** (the task's rule on invented inputs):
  - R8.5 uses C3 = 60.00 mV in oxygen. `docs/content/sidewinder.md:66` has "Good sensors should be in the range of 35‐ 60 mV", and line 1190 has "35 to 60 mV in oxygen". The author says 60 was replaced; it was not here.
  - R11.15 holds the negative check for 30 s; L91 has "negative check for 30 seconds".
  - R7.12 sets GR6 to 31 on `2023-02`, which falls back to the 28th, the real day of L135. Code holding 28 passes R7.12 (it fails R7.10 and R7.11). A 30-day month would tell the two apart.
- **D2. rules.md:301** says the levels "are all chosen unlike the shipped ones". That is false for these levels:
  - LV23, LV24 and LV25 are info, warning and critical, all "below", like the draft's LV3, LV4 and LV5;
  - LV27 is "warning when at or above", like LV7.

  Code that holds "a solid state age limit is a warning" passes R7.19 and R4.15.
- **D3. R4.10 and R4.11** give `what` = `trial.V1`. Section 2.3 says `what` is the key of a level, limit, rule or general rule (2.4.3), or null.
- **D4. R7.24.** Rule 9 ("for GR4 and GR5, only when the level is not raised") would also ask for GR4 for LV22 of cell 1, whose manufacture date 2024-05-10 is after the run. The expected output takes rule 8 ("Before the start…nothing") first. The order of rules 8 and 9 should be written.
- **D5. R8.16** has no input of its own, so it is not a testable row.
- **D6. R3 rule 2: one warning per thing judged.** In R3.9 the checklist's warning (L143: "A value outside the range printed by a checklist is a warning") is not recorded beside the critical level. The highest level is kept, so nothing is lost for the diver at the final confirmation. The record no longer names the printed range. This is engineering (9.4); I note it only.

## One line per item

| Item | Source | Status |
|---|---|---|
| 76 L-quotes and 5 other quotes | REQUIREMENTS.md at the lines given | matches (requirement) |
| R1.1-R1.14 | L88, L143 | matches; the rows are invented |
| R2.1-R2.7 | L88; tolerance arithmetic | matches |
| R3.1-R3.13 | L89, L143; the highest level raised | matches |
| The 8.8 mV example, one critical warning `LV5` | L143, L148 | matches (requirement); see B2 |
| R4.1-R4.15 | L151 sentence by sentence, A17 (b), (c), (d) | matches (requirement) |
| R4 table of the four solid state sentences | L151, A17 (d) | matches (requirement) |
| R5.1-R5.16 | decision C | matches the decision; wouldRaise recomputed |
| R6.1-R6.6 | rule of the specification; O6 open | consistent |
| R7.1-R7.27 | L135, L146, L147, L151, L179, decision E; dates recomputed | matches; see D4 |
| R8.1-R8.18 | L114, L116, L121, L124, L150; values recomputed | matches (requirement); R8.16 not testable; see A1 |
| R9.1-R9.16 | L127 (tolerance, "exactly on the tolerance is inside it"), L216 | matches |
| R10.1-R10.11 | L86 (levels taken from GR8 and GR9 of the fixture) | matches |
| R11.1-R11.16 | L91, L103, P30 | matches, except A2 |
| R12.1-R12.6 | L102 | matches |
| Section 5 CELL-13, 14, 16a, 16b, 17, LIN-10, 11, 18, 19, LIN-02 to 05, CELL-30, CELL-32, FIELD-10, FIELD-35 | sentences quoted | matches (requirement). FIELD-35: GR8 warning and GR9 critical, as L86 says. LIN-19 fixture: 74.996 / (21 / 0.21) × 100 = 74.996, shown 74.99, critical. CELL-15: 8.5 and 8 are below 9, so critical |
| Section 5 CELL-11a, CELL-18 `numberRaises` true | L179, A16 (d) against L146 and L151 | sources disagree; see B1 |
| O1, O2, O4, O5, O6, O8, O9 | | open: no sentence decides them |
| O3, O7, O10 | | open but limited or not urgent; see B3, B4, B5 |
| O11, O14 | O14 settled by L143 with L148 | engineering, or decided by sentences; agree |
| O12 | decision C | the main session's point |
| O13 | | see B1 |

## Scripts

All are in `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/63c04285-a8f0-4056-97cf-34125324bddc/scratchpad/dc-m3/`.

| Script | Command | Output | Exit |
|---|---|---|---|
| Quotes | `python3 -I -B q.py` | `76 quotes 0 not found` | 0 |
| Dates and linearity | `python3 -I -B calc.py` | every R7 and R8 row as the specification says. R8.10 is 68.14811…, shown 68.148. R8.1 rounded would be 61.500 | 0 |
| Bounds, tolerances, comparisons | `python3 -I -B rows.py` | every recomputed row as the specification says | 0 |

The requirement IDs and lines (awk + diff against the coverage file) gave SAME. The fixture numbers were searched with grep against REQUIREMENTS.md and `docs/content/*.md`; the collisions are in D1.

No script of the project was run: `tools/content/sheet.py` does not apply, since no sheet is a source here.

## Not checked

- The engineering quotes of database.md, seeding.md, checklist-format.md, `schema.drift` lines 301-331, and the HANDOFF.
- Whether `lib/data/format` really has the classes and fields named in 2.2 and 2.4.
- The author's own scripts and logs (`verify_rows.py`, `check_quotes.py`, `tools/check.sh`).
- Decisions A to F could be read only from `tools/workflows/m3-rules.js` and from D35 staged in the main checkout. They are not in the worktree.

## Questions for Arnaud

None of my own. The author's questions 1 (O13), 2 (O3) and 3 (O7) can wait or are answered by the files (B1, B3, B5). His question 4 (O10) is a real diving question, but only for the solid state sensor (B4). His question 5 (46 rows) is answered: 45.
