# What is still open in the content a Sidewinder run shows (inventory for the trip of 2026-12-13)

Read on commit 0cc8de6 (checkout review-m4w2-d), with the Sidewinder sheet as it will be on main tomorrow (`/tmp/claude-1000/s/999080772659/scratchpad/sw3/give/sidewinder.md`, Q41 to Q46 applied, D57).

**The short answer.** For a run with galvanic cells, only one diving point is still open in the content: the unit of the weight (R24, V17, `? (Q9)`). It waits for his yes to W9 (a), which he already has. Every limit, level, tick, role and duration that a galvanic run meets is decided, either by REQUIREMENTS.md or by one of his answers. With a solid state sensor on the Sidewinder, which the application offers today (see R9), there is one real safety gap (R12) and one line of noise (Q2 / F14 (b)).

The labels below use these meanings:
- **SENT**: put to him in a chat message (`docs/step-7/last-message-to-arnaud.md` and its git history).
- **FILED**: written in `docs/step-7/questions-for-arnaud.md` or on a sheet, never put to him in a message.

## A. Every open mark and question a Sidewinder run meets

### A1. The Sidewinder sheet (sw3)

**V17, row R24 (sheet lines 588–607, `- Value V17: number, ? (Q9), required` at line 599)**
- **What is open:** the unit of the weight.
- **Question:** Q9 is answered ("a) by the Metric/Imperial setting"). D47 (2)–(4) writes `kg or lb` only after his yes to W9 (a): "`the Imperial setting only changes depths to feet and weights to pounds (lb).`" Line 37 of REQUIREMENTS.md still says "the Imperial setting only changes depths to feet." W9 was SENT on 2026-12-06 (commit 3578c95) and is not answered.
- **What the diver sees:** a required number with no unit, on a mandatory step, on every run. It has no limit, so nothing is judged. The screen must mark the unit as not decided.

**Q17, row R20 (limit at line 520: "warning when at or below 1.25 V"; Q17 has `Waits for: F2`)**
- **What is open:** nothing for this row. Q17 decided both the side and the edge.
- **Question:** F2 is SENT and open. Both of its answers agree with Q17 on ">1.25V".
- **What the diver sees:** a warning at 1.25 V or below.

**Q18 (waits for F6), label of V14 = none; label of V20 "Mixtures" (line 457, origin PROPOSED, D46 (b))**
- **What is open:** whether a label is a text the diver reads.
- **Question:** F6 is FILED, in Part 1 of his list, and never put in a message.
- **What the diver sees:** "Mixtures" beside the field of R17, as a draft text. This is presentation, not a diving point.

**Q10 (waits for F16), Q28 (waits for F17), Q46 (waits for F2)**
- **What is open:** nothing for the Sidewinder. Each is answered on the sheet. F16 and F17 are FILED; F2 is SENT.
- **What the diver sees:** nothing changes.

**The whole sheet: no `Arnaud:` "ok" on any block**
- **What is open:** his line-by-line validation (REQUIREMENTS.md L256, item 1; gate 1).
- **Question:** none; this is the content gate.
- **What the diver sees:** TX8 "Draft, not validated: do not use it for a dive" on the unit, its reminders and its past checklists. By Q7 (b) it is not shown at the top of a running checklist.

**Proposed texts on the sheet**
- B1 "Computer battery" (line 104).
- V20 "Mixtures".
- R50 "Range of the KISS manual in air: 9 to 13 mV" (new words, D52 (b)).
- These are draft texts. They need his ok on the sheet, not a question.

**Low ends of the KISS ranges for a solid state sensor (columns C1, line 123, and C3, line 147, hold only "critical when above 13 mV" and "warning when above 60 mV")**
- **What is open:** the low edge and level, below 9 mV in air and below 35 mV in oxygen, for a solid state sensor.
- **Question:** R12 of the list: "For a solid state sensor on a Sidewinder that reads below 9 mV in air, or below 35 mV in oxygen: which level?" It is FILED and NOT sent (HANDOFF line 5).
- **What the diver sees:** for a solid state cell, nothing at all. There is no "not judged" either; it is silent. A reading of 4 mV in air with 17 mV in oxygen gives a linearity of 89% and raises nothing. Only exactly 0 in air (GR13, critical), a linearity below 75% and the two high ends judge it. Galvanic cells are covered by LV5 and LV6.

**Solid state sensor offered on a Sidewinder**
- **What is open:** whether it is offered at all, and whether a warning is shown.
- **Question:** R9 (a) and (b). FILED, NOT sent.
- **What the diver sees:** every cell type is offered on every unit, and nothing warns.

**Row R9 with an empty planned depth (D57 (e))**
- **What is open:** what the text shows in `{V1}`.
- **Question:** none. This is presentation for M5.
- **What the diver sees:** an empty placeholder.

**W10 (a) and (b): sentences for REQUIREMENTS.md after Q31, Q43, Q45 and Q46**
- **What is open:** only the wording in REQUIREMENTS.md. The sheet already follows his answers.
- **Question:** W10, still to put to him (HANDOFF line 96).
- **What the diver sees:** nothing changes. Until then, the origin of C1 cites L88 (D57 (d)).

**W9 (b) and (c)**
- **What is open:** only the wording in REQUIREMENTS.md.
- **Question:** SENT with W9.
- **What the diver sees:** nothing changes.

### A2. The cell types sheet (`docs/content/cell-types.md`, never sent, D20)

**LV8, line 93: `- Limit: ? (Q2)`**
- **What is open:** the whole limit on the age from manufacture of a solid state sensor.
- **Question:** cell-types Q2, which waits for F14 (b): "(b) Does the warning at 18 months from the manufacture date also apply to a solid state sensor?" FILED, never put in a message.
- **What the diver sees:** for every solid state cell that has a manufacture date, "not judged LV8 (cell-types.Q2)" on every run and every day on the home screen. A galvanic cell never meets it.

**WP2, line 121: `- Shown: ? (Q3)`**
- **What is open:** the decimals, and cut or rounded, for the "/ .21" value.
- **Question:** cell-types Q3, which waits for F19: "With how many decimals, cut or rounded, are the other values that the application computes shown, for example the "/ .21" column of the worksheet?" FILED, never put in a message.
- **What the diver sees:** column 2 of the worksheet marked as not decided, for every cell on every run (rules.md §8). The linearity does not use it (O1: the exact value is used).

**Q1 (LV9, WP4), which waits for F14 (a)**
- **What is open:** nothing for the shipped file. REQUIREMENTS.md L151 decides it (rules.md O8).
- **What the diver sees:** a critical warning below 75% for every cell.

**Q4 (GR7, CT2)**
- **What is open:** whether a solid state sensor without a manufacture date gets the info.
- **Question:** cell-types Q4. FILED, never put in a message.
- **What the diver sees:** the info "Its manufacture date is missing…" for a solid state cell too (O2, reading 1).

**The whole sheet is not validated**
- **What is open:** what a test build shows meanwhile.
- **Question:** F8. FILED (Part 2), never put in a message.
- **What the diver sees:** levels whose numbers all quote REQUIREMENTS.md, with no draft marking of their own.

**CT1 "Galvanic cell" and CT2 "Solid state sensor"**
- These are PROPOSED texts; they need his ok on the sheet.

### A3. The sheet of the application's texts (`docs/content/app-texts.md`)

- **Q26 (TX7, TX16, TX18, TX19):** is the abort screen opened from the final confirmation the same screen as during the checklist? SENT (1ba4443), not answered. This is presentation.
- **Q27 / U14:** the disclaimer. SENT, not answered. Presentation.
- **W8:** the wording of line 171 about the two touches. SENT, not answered. The behaviour is already decided by Q24 and P11.
- **No text has an ok** (HANDOFF line 191). F12 is FILED. R1 (may a build carry a disclaimer he has not validated) is FILED (Part 1). His answer to Q1 of that sheet was "Keep all of them. I think it's enough."

### A4. General questions a run meets that are not on a sheet

- **R6** (an empty mandatory value: may the steps after it be ticked?): FILED, Part 2.
- **R10** (a unit whose cells are not entered): FILED, NOT sent.
- **F9** (a row still undecided in a test build): FILED. It is presentation (rules.md O6).
- **U2, U3, U6** (time format, typed numbers with a space or unit, red for a wrong entry): FILED, Part 1. Presentation.
- **R2, R4, R8** (past checklists): not met on the trip.

## B. What matters for the trip, in order of cost to a diver

### 1. A reading the sources call dangerous goes unjudged

**B1. A solid state sensor on a Sidewinder below 9 mV in air or below 35 mV in oxygen, other than exactly 0.**
- This is silent today: no warning and no "not judged".
- It can be closed without him (see C1). If the main session does not take that chain of sources, the filed wording is **R12**.
- The edge at exactly 9 or exactly 35 then waits for **F2** (SENT). Under D37 (d) the screen shows "not judged" there, which is honest.
- It only happens if a solid state cell is entered (R9).

**B2. Readings saved with no cell (`NoSubject`, which gives `noCell`).**
- LV3 to LV6 then do not judge them: a galvanic cell at 7 mV in air would not be critical.
- This is engineering for M5, not a question; see the points for the main session. R10 (FILED) only asks about a warning on the home screen.

### 2. "Not judged" or "not decided" shown on a healthy reading

**B3. Column 2 ("/ .21") shown as not decided on every run.**
- It is presentation: nothing is judged on it (rules.md O1).
- If it must go to him after all, the filed wording is **F19**. It is better decided as a point for the main session.

**B4. A solid state cell with a manufacture date shows "not judged LV8" on every run.**
- Filed wording: **F14 (b)** (cell-types Q2). Only with a solid state sensor.

**B5. The weight field has no unit on every run.**
- Filed wording: **W9 (a)**, already SENT.

### 3. Units and texts

**B6. Q4:** the info for a missing manufacture date on a solid state sensor. Filed wording: cell-types Q4. It only matters if F14 (b) is "no".

**B7. "Mixtures", "Computer battery", R50, CT1 and CT2:** draft texts that wait for his ok on the sheets. Not questions.

**B8. The texts of a run that do not exist yet:** see D.

## C. Work for a content-drafter, not questions (already decided by a source)

**C1. The low ends of C1 and C3 for a solid state sensor on the Sidewinder.**
- REQUIREMENTS.md L151: "if the documentation of the CCR model gives values for the galvanic cells, we use the same values for the solid state cells" and "a millivolt range printed by the model's checklist or manual does".
- The KISS range is given for the K-22D, a galvanic cell: `docs/step-5/research/sidewinder/side-by-side.md:157`, "The K-22D sensors are safe to dive if the millivolt reading is between 9 and 13".
- L143: "A value outside the range printed by a checklist is a warning."
- L88: "If the manufacturer's manual says that diving is "prohibited" outside the limit, it is a critical warning (red)."
- M8: "If even just one of these 3 items doesn't comply, DO NOT DIVE!!!!"
- This is the same chain he accepted for the high end in Q45 "b".
- **Result:**
  - C1: "critical when below 9 mV". Its source is the "DO NOT DIVE" of M8, which stands on the page of the range in air.
  - C3: "warning when below 35 mV". M7 carries no "DO NOT DIVE"; this is the same reading as his "Orange" for above 60 mV.
  - Both edges are written `at ? (Qn) or below`, waiting for F2.
- This changes no level for a galvanic cell (LV5 and LV6 are critical at the same numbers, R14 rule 2). It does change which key is recorded (O11: the checklist's limit comes first), so the tests on the real file move.
- The main session filed R12 as a question. Here it is answerable by the sentences above; if the main session disagrees, R12 goes in the batch unchanged.

**C2. Q1 / F14 (a):** L151, "the age limit and the 75% linearity limit always apply" (rules.md O8).

**C3. F22 for the Sidewinder ("fill column 1 and 2", "Fill column 3 and 4"):** Q12 "Yes"; Q26 (a) "Yes (Keep Protec word only)"; L207 "when both documents have the same step the Protec words are kept".

**C4. F16, F17, F21, F23, F24 for the Sidewinder:** closed by Q10, Q28, Q34 ("a"), Q39 and Q5.

**C5. F2 for R20:** Q17, "Yes a warning (orange)".

**C6. A required value on an optional step (R15 V10, R17 V20):**
- L85: "a checklist can be completed with a step left unanswered if and only if that step is marked optional".
- L86: "An optional step left unanswered when the checklist is completed is recorded as skipped".
- Q43: "Yes".
- D46 (a) and D57 (c). W10 (b) only records this in REQUIREMENTS.md.

**C7. Above 60 mV in oxygen is a warning:** his Q31 (b) "Orange", D52 (a). His reading of Q45 as the air only was said to him on 2026-12-07 and not contested.

**C8. Durations:**
- R35: 60 s, a maximum, no keep going, and the sentence R36 is shown (L219, M1, M2).
- R37: the default of 3 min, keep going (L219, P30).
- R46: 5 min, a minimum, keep going (Q28).
- Stopped early: GR10 is a warning, GR11 is critical (L92).

**C9. Display rules already given:**
- The draft notice is not shown at the top of a running checklist (app-texts Q7 (b)).
- TX10 and TX11 are shown under the worksheet, in blue (Q9, Q20, Q25).
- The closing lines are shown after a run is completed only (L172).
- The final confirmation follows Q24, P11, P12 and L174.
- The abort from the final confirmation opens the second confirmation (Q23).
- Pressures are in bar (L37).

## D. Texts a run needs

### D1. Texts that are neither on app-texts.md nor in app_en.arb

Each must say the sentence of REQUIREMENTS.md given with it.

**The step and its states**
- The two states of a step and their control: "failed" and "skipped / not applicable", behind a second, separate control (L86).
- The free notes field (L95).
- The start of a run: the unit chosen (the default unit is used unless another is picked), and the pre-filled editable date and time (L167, P2).

**Warnings recorded in a run**
- A failed optional step is a warning (GR8); a failed mandatory step is critical (GR9) (L86).
- A value outside a printed limit (L88, L143), for example the battery at or below 1.25 V.
- The cell levels in a run: in air below 10, 9.5 and 9 mV (L148); in oxygen below 35 mV (L149); above 13 mV and above 60 mV (Q31, Q45, Q46); the linearity below 75% (L124, L150).
- The three warnings that M3 added (HANDOFF "Kept from M3"):
  - a timed test stopped early (GR10, L92);
  - a positive or negative check that does not reach its time (GR11, L92);
  - a solid state sensor at 0 mV in air (GR13, L151).
- "Could not be judged" at the closing (`notJudgedAtClosing`, D36 (2)).

**"Not judged" and "not decided"**
- The reasons a run can give that have no text yet: `zeroDivisor` ("the linearity cannot be computed"; plan A4 (b)), `noCell`, `unitsDiffer`.
- "Not decided" for the unit of a value (V17) and for the display of WP2.

**Timers**
- The duration and the button to run the timer (L91).
- The end of the timer: shown, vibration, sound, and the notification when the phone is in the background or locked (L92).
- "Keep going" (L91, P16).
- The sentence when the exact-alarm permission is refused (plan line 64).
- The wording on the pre-breathe must never call it a test of the scrubber (L93).

**Pause, one checklist at a time, cancel**
- The offer to redo the positive check after 6 hours (L169, GR3).
- The refusal to start a second checklist, which names complete, abort and cancel (L168). The existing `refusalRunInProgress` omits abort.
- The confirmation of a cancel: "a cancelled checklist is not recorded" (L168, P31).

**Completion and abort**
- The completion refused while a mandatory value is missing (L84, A4).
- The final confirmation:
  - the words that say the checklist has a critical warning (L174);
  - the headings of the lists of warnings, failed steps and skipped steps (P12; Part 3 of his list);
  - that a pre-breathe left unticked is recorded as skipped (L93).
- An abort whose reason was refused by the database: say so, and offer the abort without a reason (HANDOFF, M2 kept).

**Reminders and About**
- The reminders after the completion, and the general timer: "nothing is recorded" (L100).
- The About tab: our version, the manufacturer's document and its revision, and the text shown for "none printed" (L223; FORMAT.md line 262).

### D2. Texts in app_en.arb but not on app-texts.md

These must go on the sheet for his validation (D44 (a), F7 answered "a"):
- `warningAtLeastLine` ("at least")
- `warningLine`, `warningLevel*`
- `cellNotDecidedYet`, `cannotJudge*`, `cellAgeCannotBeJudged*`
- `cellAge*`
- `cellManufactureDateMissing` (L135), `cellInstallationDateMissing` (L135)
- `commonWriteFailed`
- `dataFailureTitle` and `dataFailureText`: the failure screen, which says "Nothing was deleted." and gives no next step
- `settingsMeasurementNote`, which must change after W9 (a)

### D3. Texts on the sheet but not yet in app_en.arb

- TX4, TX5, TX6, TX7, TX10, TX11, TX14 to TX19. M5 to M7 add them.

## E. The batch

### Questions for Arnaud

**Needed for the trip:**
1. **W9 (a)**, already sent: "`the Imperial setting only changes depths to feet and weights to pounds (lb).`" Yes, or your words?

**Only if a solid state sensor can be fitted to his Sidewinder:**
2. **R12**, only if the main session does not take C1: "For a solid state sensor on a Sidewinder that reads below 9 mV in air, or below 35 mV in oxygen: which level?"
3. **F14 (b)**: "Does the warning at 18 months from the manufacture date also apply to a solid state sensor?"
4. **cell-types Q4**: "If a solid state sensor has no warning from its manufacture date (F14 b, Q2), is the info for a missing manufacture date still shown for it?"
5. **F2**, already sent. It only matters for readings of exactly 9 mV or 35 mV once C1 is written.

**Not needed for the trip; put them when convenient:** W9 (b) and (c), W10 (a) and (b).

### Points for the main session

1. **Write C1 now** (one content-drafter, the two checks, the tests on the real file move). This closes B1 without him. Correct rules.md §8, which is stale against sw3: it still lists Q41, Q10, Q43, Q44, Q45 and Q46 as open.
2. **Decide the display of WP2 as presentation** (D20). On his paper sheets, "/ .21" is written with two decimals and no fixed rounding (`docs/step-2/scanned-checklists-analysis.md:100`). No judgement depends on it (O1). Keep F19 for the computed values that carry a limit (O15, FX CCR).
3. **Make sure no reading is saved with no cell.** Before the build, his cells must be entered. The run screen must either refuse, or create the cell on demand as D41 (a) does, or say that the cell levels cannot judge the reading. Otherwise a galvanic 7 mV is not critical (B2).
4. **Refuse a minus sign in the millivolt fields** (D39 (8)). If it is accepted instead, a negative reading of a solid state sensor needs C1, or else a question.
5. **Decide R6 yourself.** L87: "The application does not block". L120: the worksheet "cannot be filled in one go". A4 decides only the completion. D46 (a) already asks for the value when its step is marked as passed. R6 stays filed for his overrule on the build.
6. **Decide yourself:** F9, F8 (what a test build shows for the unvalidated cell types), app-texts Q26, the empty `{V1}` of R9 (D57 (e)), and whether "Mixtures" is shown (F6). Record each as a decision; he overrules on the build.
7. **R1 / F12 (the disclaimer and texts without an ok in a build for his own phone).** He is the only user and keeps his paper checklist. Say it in the summary of the build; it is not a diving question.
8. **Not met on the trip:** R2, R4, R8 (past checklists), R3, J3, O3 (other units).

### Critical files for implementation
- /tmp/claude-1000/s/999080772659/scratchpad/sw3/give/sidewinder.md (C1 and C3 at lines 117–150; R24 at line 588)
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/docs/content/cell-types.md (LV8 line 93, WP2 line 121)
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/docs/content/app-texts.md
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/docs/step-7/questions-for-arnaud.md
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/docs/step-7/rules.md (§2.3 notJudged, §5 R5, §7 open points, §8 stale)
- /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d/lib/l10n/app_en.arb
