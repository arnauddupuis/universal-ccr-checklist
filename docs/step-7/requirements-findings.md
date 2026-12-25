# REQUIREMENTS.md at the start of M0: findings

Written on 2026-12-05, at the start of milestone M0 (step 7). Nothing here is decided. Arnaud has not answered any of it yet.

Note of 2026-12-23: R1 to R6 and W1 to W4 were answered on 2026-12-23. His words are in [questions-for-arnaud.md](questions-for-arnaud.md); each item below says so.

## 1. What this is

At the start of M0, REQUIREMENTS.md was read again, line by line: [requirements-reading.md](requirements-reading.md), 350 requirements. Beside that reading, agents looked for contradictions and checked the gaps found on 2026-12-02. Other agents then tried to refute each finding. This file records the outcome.

How it was made:

1. **First pass, 2026-12-05.**
   - One agent searched REQUIREMENTS.md for contradictions inside the file: 27 findings, ids F800.n.
   - One compared it with the record of Arnaud's answers and with the plan: 11 findings, ids F55.n.
   - One gave the status today of the 60 items of 2026-12-02: C1 to C6, T1 to T7, D1 to D7, G1 to G40 ([requirements-trace.md](../step-5/research/requirements-trace.md), sections 2, 3 and 4).
2. **Second pass.**
   - Four agents each tried to refute about ten findings.
   - Two agents checked the 60 statuses (38 reported as answered, 22 as not).
   - Two domain-checker agents compared the 350 rows of the reading with REQUIREMENTS.md. The 17 rows they found wrong are corrected in the reading (commit cecde31). They also raised four questions: two are in section 4 (S7, S18), two in section 6.
3. **This file.** A script checked that every quote is found word for word in the files of the project. For REQUIREMENTS.md it also checked the line. A quote cut with "..." was checked piece by piece.
   - Line numbers "L.." are those of REQUIREMENTS.md as committed in 476c1f1 (unchanged at a5cc958).
   - The plan, [plan.md](../step-5/plan.md), is cited by section and label.

Verdicts on the 38 findings:

| Verdict | Count |
|---|---|
| Refuted (11 settled by the record, 8 where the two sides do not conflict) | 19 |
| A question for Arnaud | 2 |
| For a content sheet (gate 1) | 11 |
| A correction of wording | 4 |
| A decision of a later milestone | 2 |
| **Total** | **38** |

What this file holds:

| Section | Items |
|---|---|
| 2. Questions for Arnaud | R1 to R7 |
| 3. Corrections of wording | W1 to W4 (REQUIREMENTS.md), X1 to X3 (our documents) |
| 4. For the content sheets | S1 to S22 |
| 5. Decisions of a later milestone | M-1 to M-10 |
| 6. Refuted or dropped | 19 findings and 2 questions |
| 7. The 60 items of 2026-12-02 today | 41 answered, 11 partly answered, 6 on a content sheet, 2 open |

**Labels.** The S numbers of this file are not the Sidewinder questions S1 to S36 of [side-by-side.md](../step-5/research/sidewinder/side-by-side.md), nor step ids such as S1.6 of a transcription. Where a foreign id appears, its document is named. "T6" is both a tension of 2026-12-02 and question 6 of the trace, section 6: the second one is written "question-map T6".

## 2. Questions for Arnaud

Numbered R1 to R7. These numbers do not change. Ordered by the first milestone that needs the answer.

**R1. The disclaimer in a test build. Needed in M0.**

- Question: may a build go to the testers with a disclaimer text that you have not validated yet?
- Case: the first build for the Play closed test is ready. Our proposed text is on its sheet, and you have not validated it. Does the build wait for your validation?
- Quotes:
  - L11: "I validate a proposal for its text."
  - L32, about units, not about the disclaimer: "On a unit that I have not validated yet, the application shows a visible notice"
  - Plan, "Upgrades": "A build never goes to a tester without the disclaimer"
  - Plan, "Three gates", title of gate 1: "nothing a diver reads is in the public release before Arnaud has validated it"
- None of them says whether a test build may carry a text he has not validated.
- From: gap G14 (second checker).
- Answered on 2026-12-23: see [questions-for-arnaud.md](questions-for-arnaud.md).

**R2. The installation date of cells created for a past checklist. Needed in M2.**

- Question: which installation date do the cells created for a past checklist get?
- Case: in the application, your Sidewinder has cells installed on 2026-10-01. You type a paper checklist dated 2026-03-15. No cell is recorded for that date, so the application creates cells for it. Which installation date do they get? For example the date of the checklist, no date, or a date you type.
- Quotes:
  - L170: "If no cell is recorded for that date, the value is recorded and the cells are created on demand (obviously the unit had cells at that time)."
  - L146: "The limit is 12 months from the date of installation by default, and it is a configurable setting."
  - Plan, "Answers from Arnaud", A13: "(b) If none is recorded, the value is recorded and the cells are created on demand."
- The date changes the age warnings and the statistic of L229: "time since an O2 cell was changed (per cell)".
- From: finding F800.10; the side point of gap G36. Merged.
- Answered on 2026-12-23: see [questions-for-arnaud.md](questions-for-arnaud.md). The point stays open: follow-up FU1 of that file asks it again.
- Follow-up FU1 answered on 2026-12-25: see [questions-for-arnaud.md](questions-for-arnaud.md). One part is asked again there: follow-up FU13.

**R3. Imperial and the depths written inside texts. Needed in M2.**

- Question: with the Imperial setting, is a depth written inside a step or a reminder shown in feet, or as printed?
- Case: the FX CCR reminder says "a bubble check before 3 m"; the JJ reminder says "within the first 6 metres of descending".
- Quotes:
  - L37: "the Imperial setting only changes depths to feet."
  - L217: "a bubble check before 3 m"
  - docs/step-1/templates/jj-ccr.md: "Carry out a bubble check within the first 6 metres of descending."
  - Plan, "Answers from Arnaud", A19 (c): "Imperial only changes depths to feet"
- Depth fields are a separate case: the KISS checklist has a blank "________feet/meter." (kiss-predive-checklist.md). Whether it becomes a field is on the Sidewinder sheet (question-map S27 and S34).
- The answer decides the format of texts in M2: one text, or a text with an Imperial variant.
- From: finding F800.12.
- Answered on 2026-12-23: see [questions-for-arnaud.md](questions-for-arnaud.md).

**R4. The date that judges the age of a cell in a past checklist. Needed in M3.**

- Question: in a checklist dated in the past, is the age of a cell judged at the date of the checklist, or at today's date?
- Case: a cell was installed on 2025-06-01. You type a paper checklist dated 2026-03-15. On that date the cell was 9 months old. Today it is 18 months old. Does the checklist show an age warning?
- Quotes:
  - L170: "A checklist dated in the past: its millivolts belong to the cells that were installed at that date."
  - L179: "The warning is shown on the home screen, during the checklist and as a notification."
  - Plan, "Milestones", gate of M4: "Tests of each warning date, for today and for a run in the past."
- The storage research of 2026-12-02 wrote one way ("are computed from the run's date, not from today", storage.md, "First sketch of the entities"). It was never shown to Arnaud. It is not an answer.
- From: gap G16.
- Answered on 2026-12-23: see [questions-for-arnaud.md](questions-for-arnaud.md). Follow-up FU2 of that file asks which date is meant.
- Follow-up FU2 answered on 2026-12-25: see [questions-for-arnaud.md](questions-for-arnaud.md).

**R5. Are the words "so it is decided case by case" yours? Needed in M3.**

- Question: L103 ends with "so it is decided case by case". Your answer of 2026-12-02 stops before these words. Do you keep them, or strike them?
- Case: two sources give two different maximum durations for the same test. With the words: no general rule, one decision per case. Without them: L103 says nothing more for that case.
- Quotes:
  - L103: "When a duration is a maximum, there is no general rule for which one is the conservative one: it can depend on the actual value, so it is decided case by case."
  - docs/step-3/report.md, "Answers from Arnaud", follow-up 15e: "Whether a maximum is the conservative value is hard to say in general: it may depend on the actual value."
- The words came in with the recording of the answers (commit 552198c). They are not among the seven readings he confirmed (report, end of "Follow-ups").
- From: item D5.
- Answered on 2026-12-23: see [questions-for-arnaud.md](questions-for-arnaud.md).

**R6. An empty mandatory value: does it block the steps after it? Needed in M5.**

- Question: while a mandatory value is empty, can the diver still answer the steps after it?
- Case: on the Sidewinder, the millivolts in air are left empty. Can the diver tick the next steps, and fill the millivolts later?
- Quotes:
  - L84: "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing."
  - Plan, "Questions for Arnaud", A4, as it was asked: "(a) Can a checklist be completed while a mandatory value, for example a sensor's millivolts, is missing?"
  - docs/step-5/research/uiux.md, question U4, never asked to him: "only the final confirmation, or also the steps after it?"
- The completion is answered (L84). The steps after it are not named anywhere.
- From: gap G2.
- Answered on 2026-12-23: see [questions-for-arnaud.md](questions-for-arnaud.md).

**R7. The limits and the scope of the import. Needed before M9; asked at gate 3, after M1.**

- This is not a new question. It is open point 2 of REQUIREMENTS.md, and it is asked after the measurement of M1. It is listed so that gap G35 points somewhere.
- Quotes:
  - L257: "The limits and the scope of the import of paper sheets, which I set after the measurement on a device (gate 3 of the plan)."
  - Plan, "Three gates", gate 3: "He then chooses the scope among the options of section 7 of that file"
- From: gap G35.

## 3. Corrections of wording

### In REQUIREMENTS.md

This is Arnaud's own text. Each item says what is stale or unclear, and why. No new sentence is proposed. He decides each.

**W1. L179, the word "galvanic".**

- As it is: "We need to display a warning when the galvanic cells are nearing their end of life."
- Why: the same line ends with "It applies to the three age limits (installation, manufacture, solid state)." A solid state sensor is not galvanic (L138: "Some cells are galvanic, others are solid state sensors.").
- Evidence: plan, "Answers from Arnaud", A16: "(b) For the three age limits."
- The row CHK-19 of the reading repeats the word.
- From: finding F800.20.
- Answered on 2026-12-23: see [questions-for-arnaud.md](questions-for-arnaud.md). REQUIREMENTS.md line 179 was changed the same day.

**W2. L204, "3 checklists in `input_data`".**

- As it is: "The O2ptima CM has 3 checklists in `input_data`"
- Why: L222 names a fourth one there, the "Post Dive Checklist": "is in `input_data` for later."
- The folder holds three O2ptima PDF files; `O2ptima-Survival-Pre-Flight-Checklist.pdf` holds two lists.
- The three lists that ship are right (L204): "All 3 ship with the O2ptima CM".
- From: finding F800.25.
- Answered on 2026-12-23: see [questions-for-arnaud.md](questions-for-arnaud.md). REQUIREMENTS.md line 204 was changed the same day.

**W3. L143, the upper side of a printed range.**

- As it is: "A value outside the range printed by a checklist is a warning."
- Why: Arnaud confirmed "that printed upper limits still apply (2)" (docs/step-3/report.md, end of "Follow-ups").
- No sentence of REQUIREMENTS.md names the upper side of a printed range. L103 names it only for conflicting limits: "the higher of the low ends and the lower of the high ends".
- A test of M3 must cite a sentence (plan, "Three gates", gate 2: "Each row gives an input, the expected warning and the number of the requirement that says so.").
- From: item D2.
- Answered on 2026-12-23: see [questions-for-arnaud.md](questions-for-arnaud.md). Closed without a new question: nothing changes (decision D117 (a)).

**W4. L210 and L211, the count of rEvo documents.**

- As it is: L210 "taken from the 2 rEvo documents of `input_data`"; L211 "For the rEvo battery voltages, the two documents differ"
- Why: L256 says "there are now three rEvo documents in `input_data`, although this file still says two." The plan sends it to the rEvo sheet ("Review", "Findings that stay open": "It is corrected with the rEvo content sheet."). The content of the change waits for S18.
- From: item C6; finding F800.6.
- Answered on 2026-12-23: see [questions-for-arnaud.md](questions-for-arnaud.md). REQUIREMENTS.md line 210 was changed the same day; line 211 and line 256 wait for the rEvo sheet (decision D117 (b)).

### In our own documents

For the main session.

**X1. The plan says "completed" where the record says completed or aborted.**

- Where: [plan.md](../step-5/plan.md), five sentences:
  - "Technical choices", Immutability: "Completed runs are protected in the database itself"
  - "Milestones", gate of M2: "A migration test upgrades a database holding completed runs and checks every hash."
  - "Milestones", gate of M7: "A test proves that no screen offers a change of a completed run."
  - "Upgrades": "upgrades a database holding completed runs, recreates the triggers and checks every hash"
  - "Upgrades": "no row of a completed run is ever deleted by a statement"
- Why: L173: "An aborted checklist is kept in the history and is immutable like a completed one." A trigger built from these sentences would leave aborted runs open to change.
- Change: each sentence also names aborted runs. CHK-37 ("An aborted checklist is immutable like a completed one.") is given to M7 in [requirements-coverage.md](../step-5/requirements-coverage.md); a test of M2 should prove it in the database too. That table is generated: change the table `NEW` in `tools/step5-plan/generate.py`, not the file.
- From: finding F55.4.

**X2. The M1 row of the plan does not name the build that Arnaud tests.**

- Where: plan, "Milestones", row M1, and "Three gates", gate 3, the bullet "M1 measures".
- Why: L189: "At the end of the measurement of the recognition engines (milestone M1 of the plan), a build is made that I test on a real phone." The row ends with "A report with the numbers of gate 3." The answer is only in "Answers from Arnaud", third round, A24 (b).
- Change: the row (and the gate 3 bullet) name that build.
- From: finding F55.5.

**X3. The plan's count of partly covered gaps is stale.**

- Where: plan, "Review", "Findings that stay open", the bullet "Seven gaps of the requirements trace are only partly covered".
- Why: today 10 of the 40 gaps are partly answered: G2, G7, G12, G14, G16, G18, G19, G27, G33, G35 (section 7). The bullet names none of them.
- Change: point the bullet to section 7 of this file.
- From: the first-pass report on the 60 items.

## 4. For the content sheets

Gate 1 sends these to a sheet. The agent that drafts the sheet puts each one there as a question. No agent picks an answer (plan, "Three gates", gate 1: "Open choices are questions on the sheet").

Several points that verifiers wanted added to [FORMAT.md](../content/FORMAT.md) are already in its version 2 (a draft, not committed): the numbers of cells a model allows ("`Cells allowed` lists the numbers of cells a unit of this model may have."), the hardware options of a model, and whether the printed number itself raises the level. They need no item here.

### Every unit

**S1. Which steps are optional, and which values are required.** For every printed blank with no limit (gas content, cylinder pressures, the four FX CCR leak-test pressures, the Symbios battery percentages): is the value required? For every step: optional or not?

- L85: "a checklist can be completed with a step left unanswered if and only if that step is marked optional."
- Plan, "Three gates", gate 1: "its answer type, whether the tick and the value are required"
- Carried by question-map T6. From: gap G3; the remaining part of T2.

**S2. Which printed step is "the pre-breathe".** The pre-breathe may stay unticked. The JJ step 21 case must be ticked. For each unit, which printed steps are which?

- L93: "The step can stay unticked when the checklist is completed" and "It is a normal step, not a pre-breathe: it must be ticked like the others."
- Candidates: FX CCR "Pre-Breathe (5 minutes)" (fx-ccr.md); O2ptima assembly "perform a 5 minute pre-breath confirming correct solenoid operation" (o2ptima-cm.md); the KISS item on the Sidewinder sheet.
- Already answered, not to ask again: the pre-entry lists are reminders (docs/step-3/report.md, follow-up 12a: "all of them are reminders, the O2ptima Preflight and the rEvo pre-jump check included."). A failed optional step is a warning (L86: "A failed step is a warning if the step is optional").
- From: finding F800.2, part (b).

**S3. The ends of each printed range.** Is a value exactly on a printed limit inside it? The rule exists for the FX CCR tables only.

- L127: "a value exactly on the tolerance is inside it."
- L217: "both intermediate pressures within 9.5 ± 0.5 bar and stable"
- Case: 10.0 bar on the FX CCR intermediate pressure.
- Each `Limit` line of FORMAT.md version 2 says whether the number itself raises the level, or is `? (Qn)`. Drafts before M3.
- From: finding F800.13.

**S4. The kind of each printed duration.** Minimum, maximum or plain, and "keep going" or not.

- L218: "the other units keep the durations of their own documents."
- Carried by question-map T15 (rEvo), T18 (JJ), T20 (O2ptima CM), T23 (FX CCR). The Symbios has no numbered question: its checklist prints no duration; the brief of its sheet must name it.
- From: gap G12.

**S5. Scrubber time.** For each unit other than the O2ptima CM: time used or time left, in which unit of time, and is the field added where the paper has none?

- L94: "in scope as an optional field"
- L214, O2ptima only: "the minutes are the time already used."
- Carried by question-map T34. From: gap G32.

### Sidewinder

Also for this unit: S1 to S5.

**S6. Printed PO2 limits.** Do they get a value field, and one value per cell?

- L208: "when a checklist prints a limit but no blank to write the value (JJ intermediate pressures, rEvo and FX CCR battery voltages), the pre-configured checklist adds a field to record the value."
- The examples are pressures and voltages only. Carried by question-map T8 (Sidewinder and rEvo). This is the earliest moved question: the Sidewinder sheet is first.
- From: gap G26.

**S7. "DO NOT DIVE" outside the KISS millivolt range: orange or red?** This exists only if the merged checklist prints the KISS range (question 13 of side-by-side.md, Part C, sent to the Sidewinder sheet).

- Case: the sheet prints 9 to 13 mV in air. A cell reads 13.5 mV in air. Below 9 mV is already red: L148 "below 9 mV is a critical warning". Above 13 mV is the open case.
- L143: "A value outside the range printed by a checklist is a warning."
- L88, under "Printed limits that are not about cells": "If the manufacturer's manual says that diving is" ... "outside the limit, it is a critical warning (red)."
- KISS manual, page 27, in docs/step-3/evidence/sidewinder.md, Q7: "It is extremely important that the sensors millivolt readings are in the correct range" and "If even just one of these 3 items doesn't comply, DO NOT DIVE!!"
- Not settled by the cell type: L148 "The cell type has no upper limit in air."; report, follow-up 2e: "none in the cell type. Only the lower side of the KISS range is used." Both are about the cell type, not about a range printed by a checklist.
- L88 says "prohibited"; the KISS manual says "DO NOT DIVE". Whether they count the same is part of the question.
- From: a question of the domain checkers. It was R6 in a draft of this file; it is here because the case exists only if the sheet prints the range.

### O2ptima CM

Also for this unit: S1 to S5.

**S8. Durations of the Survival Checklist.** It asks for positive and negative checks and prints no duration. The assembly form of the same unit prints them.

- L91: "When neither the checklist nor the manufacturer's manual gives a duration for the negative or the positive check, the default is 60 seconds for the negative check, as a maximum, and 3 minutes for the positive check."
- o2ptima-preflight.md: "the form prints no duration and no criterion."
- docs/step-3/evidence/o2ptima-cm.md: "The durations are printed only on the assembly checklist (steps 24 and 25)."
- Carried by question-map T20. Its old wording names the old 3 minute default; the sheet uses L91.
- From: finding F800.14.

**S9. The step that points at the Preflight.** The Survival Checklist ends with "Complete the Preflight Checklist before diving" (o2ptima-preflight.md, S1.6, printed with a tick box). The assembly form has the footer "Always complete the Preflight Checklist prior to beginning the dive" (o2ptima-cm.md). The Preflight ships as a reminder (L204). What do these two lines become?

- No numbered question carries them: the brief of the sheet must name them.
- From: gap G7.

**S10. The internal battery.** The form prints "(min depends on type of battery used)" with no number (o2ptima-cm.md). Recorded with a limit, or without?

- Carried by question-map T21. From: gap G30.

### Symbios CM

Also for this unit: S1 to S5 (S4: no numbered question carries its durations).

**S11. Titles of the four lists.**

- L224: "The title of the Symbios checklist is" ... "for now." The title it gives is "Symbios".
- L212: "Each titled checklist of a document is a separate checklist in the application (four for Symbios)."
- What is titled "Symbios": the model, or each list? Also: which of the four lists gets the millivolt fields of L209 (plan, "What the answers changed in the plan": "where they go in each checklist is decided on the content sheets of the JJ, the Symbios, the O2ptima CM and the rEvo.").
- From: finding F800.19.

**S12. "Recent IP check (~7 bar)".** A tick only, or a value, and which range? Carried by question-map T25. From: gap G30.

**S13. The GreenFlash sensor and the millivolt fields.** The form prints "Sensor 3 (GF or Galvanic)" (symbios-cm.md). L209 adds mandatory millivolt fields to the Symbios: "These added fields are mandatory, like all sensor millivolts". Does a GreenFlash sensor give a millivolt reading to type? No file says. From: the side point of gap G28.

### FX CCR

Also for this unit: S1 to S5, S22.

**S14. The pre-jump drill and the two in-water steps.**

- L100: "A reminder that is one step inside a checklist, such as the FX CCR pre-jump drill, is shown in place, without a tick."
- The same line names the drill among the lists: "All the pre-entry lists (O2ptima Preflight, rEvo pre-jump check, JJ 9.2, FX CCR pre-jump drill) are shown as a reminder too", and of a list: "It is shown after the checklist is completed, and it can be shown at any time from the unit."
- Question for the sheet: is the drill shown only in place, or also as a list after completion and from the unit? Where do the two in-water steps of L217 go ("The last two happen in the water, so they are reminders")?
- Carried by question-map T23. From: findings F55.1 and F800.7; the side point of T5; gap G7. Merged.

**S15. "Yellow" and "Red".** The form prints "Yellow- battery must be be changed/charged. Red- battery must be changed/charged immediately." (fx-ccr.md). How is it answered? No numbered question carries it: the brief of the sheet must name it. From: gap G30.

### rEvo

Also for this unit: S1 to S5.

Before this sheet is drafted, the main session has two things to do:

1. The v0.6 card has no transcription in docs/step-1/templates/.
2. The rEvo page that Arnaud gave for A28 has not been read (plan, "Answers from Arnaud", A28: "has not been read yet").

**S16. Variations and options.** Which of the seven differences change a checklist, which steps each one switches, and what the default variation assumes for each?

- L210: "rEvo units differ by their size, frame material, canister size, counterlung size, manual (mCCR) or hybrid (hCCR), the rEvo Monitoring System (rMS) for real-time scrubber tracking, and the computer (with or without a Shearwater Petrel)."
- Plan, "Answers from Arnaud", A28: "Which of the options above it assumes is decided on the rEvo content sheet."
- From: gaps G18 and G19.

**S17. Numbers of cells in the first version.** Can a diver create a rEvo unit with 3 or 4 cells, or only with 5?

- L210: "They use 3 to 5 galvanic cells" and "The first version ships the default variation, with 5 cells."
- From: finding F800.16; gap G18.

**S18. The third document.** Which of the three documents are sources? Does the v0.6 card change the steps? Do 1.4 V and 3.4 V still stand?

- L211: "The most conservative values are used: 1.4 V and 3.4 V."
- L256: "For the rEvo this includes the variations and the source documents"
- docs/step-3/evidence/revo.md, on the English v0.6 card: "the figures 1.25V and 3.30V are no longer on that line"
- Carried by question-map T11 and T13. From: item C6, item D4, finding F800.6, and a question of the domain checkers. Merged.

**S19. "eCCR" and "hCCR".**

- L246: "such as a Shearwater controller (for eCCR units rather than manual mCCR units)"
- L210: "manual (mCCR) or hybrid (hCCR)"
- docs/step-3/evidence/revo.md: "the manual v0.5 names only mCCR, hCCR and rMS"; "so we change the unit from an mCCR into an eCCR"; "e/hCCR: same as for mCCR, but start with 4 sensors"
- Same kind of rEvo, or two kinds? Which word names the option that switches the Shearwater items?
- From: findings F55.8 and F800.8. Merged.

The PO2 limits of the rEvo are in S6, and its durations in S4.

### JJ

No item for the JJ alone. Its items are S1 to S5 (S2 for step 21, S4 with question-map T18) and S22 (the warning on re-used absorbent, L215).

### Cell types

**S20. The 18 months from the manufacture date.**

- L147: "Age from the date of manufacture: a second warning at 18 months from the date of manufacture. It is one general setting for all models." It is a sub-item of L144: "Galvanic cells:"
- L139: "The rules live in the **cell type**." (the asterisks are in the file)
- L135, for any cell: "When a cell has no manufacture date, the warning from the manufacture date cannot be shown"
- Questions for the sheet: is the 18 months a level of the galvanic cell type, or one setting of the application? Does the missing-date info appear on a solid state sensor?
- From: finding F800.5.

### Application texts

**S21. The disclaimer.** The main session proposes a text; Arnaud validates it (L11: "I validate a proposal for its text."). Whether a test build may carry it before that is R1. From: gap G14.

**S22. The warning on re-used absorbent.** L215: "Their checklists keep the scrubber time field, with a warning saying so." Its wording. From: gap G32.

## 5. Decisions of a later milestone

The main session decides these, or proposes a default to Arnaud, when the milestone starts. None is decided yet.

| | Milestone | What | Quotes | From |
|---|---|---|---|---|
| M-1 | M0 | Draft the proposal of the disclaimer text on the sheet of the application's own texts (S21) | L11: "I validate a proposal for its text." | G14 |
| M-2 | M1, M6 | Give two facts to the agents that use Arnaud's sheets as reference data. Whether the calibration issue changes how his millivolts are read is a question for him, if an agent needs it. | docs/step-3/report.md, "Answers from Arnaud": "Arnaud's Sidewinder has KISS K-22D sensors." and "they measure 0.23 in ambient air." | D6 |
| M-3 | M2 | Propose a default for the decimals of the units that P3 does not name: percent and minutes at least | Plan, P3: "Millivolts, volts and bar accept up to two decimals and are stored exactly as typed." | G33 |
| M-4 | M7 | When the diver redoes the positive check, does the new result replace the earlier answer, or are both kept? | L169: "We can offer to redo the positive check"; L92: "The time a test was really held is recorded." | F800.18 |
| M-5 | M7 | On a unit with several checklists (O2ptima CM: assembly and Survival), after which completion the reminder list opens. Also: is it shown after an abort? One checker read L100 as "no" (an abort is not a completion); the checker of G6 said that no file says it. Not decided. | L100: "It is shown after the checklist is completed, and it can be shown at any time from the unit."; L173: "A checklist can also end with an"; plan, P22: "The application does not chain one checklist into the next." | F800.7, G6 |
| M-6 | M7 | How the duration of the general timer of the reminder screen is set. A duration taken from a reminder's text would be a domain value: it goes to that unit's sheet. | L100: "it is not tied to a step and nothing is recorded." | G8 |
| M-7 | M8 | How the edit screen offers "a copy is preferred", and how the shipped original is shown beside an altered one | L177: "A pre-configured checklist can be edited by the user (a copy is preferred)." | F800.11, G24 |
| M-8 | M8 | Where the wizard asks the numbers of cells allowed by a model the user creates | L166: "the number and type of O2 cells needs to be configurable (see `O2 cells` above)." | F55.2, T6, G17 |
| M-9 | M10 | Which unit the statistics open on, and whether the diver chooses the period | Plan, P17: "the battery chart is in the unit recorded" | G27 |
| M-10 | M10 | Whether the filter for aborted checklists is built. Arnaud said "maybe". | L173: "Its values count in the statistics (maybe with a filter to exclude the aborted ones)." | G10 |

## 6. Refuted or dropped

One line each: what settles it, and where.

| Id | Finding | What settles it |
|---|---|---|
| F55.0 | "Mandatory" is one boolean in REQUIREMENTS.md, two flags in the plan | L85 is the second flag: "a checklist can be completed with a step left unanswered if and only if that step is marked optional." Plan, "Answers from Arnaud", A3 (c): "mandatory means every step that is not optional." |
| F55.2 | The number of cells: in the checklist or from the unit | Plan, "Data model": "The model says which numbers are allowed (CELL-04, CELL-05a); the worksheet and the millivolt steps take the number from the unit." The plan was validated whole (see the end of this section). The wizard part is M-8. |
| F55.3 | "An import replaces everything" against shipped levels never taken from a file | Plan, "Milestones", gate of M11: "A third asserts that the shipped limits after an import equal those of the installed application." He validated the milestones (plan, "What Arnaud decided"). |
| F55.6 | "never blocks" against a completion blocked by a missing value | L89: "A critical warning is recorded but does not prevent the checklist from finishing." Plan, "Contradictions in REQUIREMENTS.md", T1: "A4, answered: a missing mandatory value prevents completion" |
| F55.7 | P17 leaves out the time a checklist took | L252, on the defaults: "They are not copied into this file". Plan, P23: "any number recorded in a checklist can be shown over time." |
| F55.9 | The title of gate 1 is wider than the rule on translations | Plan, "Three gates", gate 1, Translations: "Arnaud validates English and French. Spanish, German and Polish are reviewed by independent agents (A29)." |
| F55.10 | "for real-time scrubber tracking" is not in the record of A28 | Nothing is built from it. L245: "The rEvo can be equipped with a CO2 absorbent monitor." Whether the five words are his cannot be told from the files. |
| F800.0 | A failed step is red, a value out of range is orange | Two separate records. L86: "The diver marks a step as passed in one touch, on the box of the row"; plan, P21: "typing the value does not mark the step as passed." |
| F800.1 | FX CCR: printed tolerance only, or also the 75% | L143: "When a checklist gives its own range for a value and the cell type has its own levels, the most conservative of the two applies." L150: "Linearity: below 75% is a critical warning." Whether the FX CCR row shows the percentage is a row of its sheet. |
| F800.3 | Hardware items: hidden, or optional steps | L90: "some items only apply when the unit is equipped with specific hardware". Plan, "Data model", Unit: "its hardware options". Each step's flag is on the sheet (S1, S16). |
| F800.4 | A paper sheet lacks the steps the application adds | L186: "The user reviews the data before it is saved and completes the fields that are missing, including the mandatory ones." Whether that is practical for another form is part of R7. |
| F800.9 | The 9 mV comes from the KISS range, yet "from no model's documentation" | L151: "a millivolt range printed by the model's checklist or manual does" (apply); the KISS manual is the manual of the Sidewinder (L219: "the durations of the loop tests are those of the KISS manual"). |
| F800.15 | "Mandatory" names a value, a step and a tick | Same as F55.0. |
| F800.17 | Info or warning on the day of the limit | L179: "an info (blue) during that month, then a warning (orange) at the limit." |
| F800.21 | "changed the O2 cells" in the plural | L132: "Cells are changed one by one". Plan, "Answers from Arnaud", A15: "(a) Changed one by one." |
| F800.22 | "never blocks" read alone | L174 opens with "When a checklist has a critical warning". Same as F55.6. |
| F800.23 | The open points leave out the disclaimer | L11: "I validate a proposal for its text." L256: "I validate each content sheet line by line before it ships (gate 1 of the plan)." The disclaimer is on a sheet of gate 1 (plan, "Three gates", gate 1, "Two more sheets"). |
| F800.24 | Battery "charge" against "voltage" | Plan, P17: "the battery chart is in the unit recorded". L230 still says "charge"; no change is needed to build it. |
| F800.26 | Step 2 describes the scans as Sidewinder sheets only | L199: "Two were added on 2026-12-04 as test material". Step 2 is closed. |
| Domain checkers, question 1 | Solid state sensor with no model values: no millivolt level, only the 75%? | L151: "So my own millivolt levels for galvanic cells, which come from no model's documentation, do not apply to a solid state sensor; a millivolt range printed by the model's checklist or manual does; the age limit and the 75% linearity limit always apply." Plan, "Answers from Arnaud", fourth round, A17 (d): "The reading of his default is correct". |
| Domain checkers, question 4 | Is the reminder step the only exception to "Every step is a tick"? | L100: "A reminder that is one step inside a checklist, such as the FX CCR pre-jump drill, is shown in place, without a tick." and "steps that happen at or after entering the water are shown as a reminder only." No source gives another step without a tick, so there is no case to ask about. |

Also dropped from the first-pass proposals (not findings):

- To confirm the Data model rule on the number of cells (T6, G17): asking again. The plan was validated whole. His words, in the plan, "What Arnaud decided": "The defaults stand and I validate the plan." and L252: "I validated the plan, `docs/step-5/plan.md`, on 2026-12-04."
- To confirm that P3 covers PO2 (G33): L37: "PO2 is always in bar, even for people using imperial units." P3 names bar.
- To ask for a general rule on "keep going" for a minimum (G12): each duration is a row of a sheet that he validates (S4).
- Row questions 2 and 3 of the domain checkers went to S18 and R6.

## 7. The 60 items of 2026-12-02 today

Status of the first pass, checked by a second agent. Where they disagree, the row says so. "Answered" means a sentence of REQUIREMENTS.md, an answer of the plan, or an accepted default covers it.

| Id | The item | Status today | Evidence or what remains | Here |
|---|---|---|---|---|
| C1 | FX CCR tolerance against "no warning level above 75%" | Answered | L124 and L127 | answered |
| C2 | 3 minute default against the Sidewinder 60 seconds | Answered | L91, L219 | answered |
| C3 | Pre-breathe not a scrubber test, against JJ step 21 | Answered | L93 | answered; S2 |
| C4 | "neither modified nor deleted" against the import | Answered | L156 | answered |
| C5 | The open points said None | Answered | L254 to L257 | answered |
| C6 | "the 2 rEvo documents" is stale | On the rEvo sheet | L256; the 1.4 V and 3.4 V of L211 too | W4 (answered on 2026-12-23 for L210), S18 |
| T1 | "needed to move forward" against "never blocks" | Answered | L84; the steps after are G2 | answered |
| T2 | Are all other ticks mandatory? | Answered | L85; which steps are optional is per sheet | answered; S1 |
| T3 | No way to record a failed step | Answered | L86 | answered |
| T4 | No lead time for "nearing" | Answered | L179 | answered |
| T5 | The FX CCR drill: a list or a step | Answered | L100; whether it is also a list is on the sheet | answered; S14 |
| T6 | Where the number of cells is set | Answered. The first pass said partly; the checker said answered. | Plan, "Data model": "The model says which numbers are allowed (CELL-04, CELL-05a); the worksheet and the millivolt steps take the number from the unit." The plan was validated whole (section 6). The checker also cited a sentence of HANDOFF.md that is not in that file today; this status does not rest on it. | answered; M-8 |
| T7 | Battery "charge" against "voltage" | Answered | Plan, P17 | answered |
| D1 | Mandatory millivolts in air and oxygen | Answered | L99 | answered |
| D2 | Printed upper limits: only by implication | Partly answered | Confirmed by him; no sentence names it | W3 (answered on 2026-12-23) |
| D3 | Who drafts the merged Sidewinder checklist | Answered | Plan, "Answers from Arnaud", "Sidewinder worksheet" | answered |
| D4 | The rEvo v0.6 card is not named | On the rEvo sheet | L256 | S18 |
| D5 | "so it is decided case by case" was added | Open | L103 against report follow-up 15e | R5 (answered on 2026-12-23) |
| D6 | K-22D sensors and 0.23 in air: only in the report | Open | No decision needed | M-2 |
| D7 | The unconfirmed reading on the 3 minutes | Answered | L91 | answered |
| G1 | Completing with unticked steps | Answered | L85; plan, P12 | answered |
| G2 | What "mandatory" blocks | Partly answered | The completion: L84. The steps after: not said. | R6 (answered on 2026-12-23) |
| G3 | Which values are mandatory | On every unit sheet | Question-map T6 | S1 |
| G4 | How a failure is recorded | Answered | L86 | answered |
| G5 | Level of limits not about cells | Answered | L88, L216 | answered |
| G6 | How a reminder list is shown | Answered | L100; after which checklist: M-5 | answered; M-5 |
| G7 | Reminders inside a checklist | Partly answered | The drill: L100. The O2ptima line S1.6 and the footer: named nowhere. | S9, S14 |
| G8 | Timers on reminders | Answered | L100; how its duration is set: M-6 | answered; M-6 |
| G9 | A checklist in progress when another starts | Answered | L168, L169 | answered |
| G10 | Aborted / Do not dive | Answered | L173; the filter is "maybe" | answered; M-10 |
| G11 | Timers: several, background, end | Answered | L92; plan, P16 | answered |
| G12 | Kind of each duration | Partly answered | Rules: L91, L218, L219. Each duration: per sheet. | S4 |
| G13 | No link between checklists | Answered | Plan, P22 | answered |
| G14 | The disclaimer | Partly answered | When and acceptance: L11. The text: not written. | R1 (answered on 2026-12-23), S21, M-1 |
| G15 | A required value also needs a tick | Answered | Plan, P21 | answered |
| G16 | Header time; which date judges cell age | Partly answered | Time: plan, P2. Age: not said. | R4 (answered on 2026-12-23; follow-up FU2, answered on 2026-12-25: see questions-for-arnaud.md) |
| G17 | Where the number and type of cells live | Answered. The first pass said partly; the checker said answered. | Same quote and same reason as T6. Type: plan, "Data model", Cell: "Its own identity, type". | answered; M-8 |
| G18 | What a rEvo variation is | Partly answered | Which ships: L210. What each option switches: rEvo sheet. | S16, S17 |
| G19 | Hardware options | Partly answered | Mechanism: plan, "Data model". The list of options: rEvo sheet. | S16 |
| G20 | Changing cells | Answered | L131, L132, L135, L170 | answered |
| G21 | No manufacture date | Answered | L135 | answered |
| G22 | "Nearing end of life" | Answered | L179 | answered |
| G23 | Solid state cell type | Answered | L151 | answered |
| G24 | Editing a shipped checklist | Answered | L177; how the screen offers it: M-7 | answered; M-7 |
| G25 | Past records after an edit | Answered | Plan, "Technical choices", Immutability | answered |
| G26 | PO2 limits and value fields | On the Sidewinder and rEvo sheets | Question-map T8 | S6 |
| G27 | Statistics screens | Partly answered | Plan, P17, P23. Unit and period: not said. | M-9 |
| G28 | Millivolt fields added | Answered | L209; the GreenFlash case: S13 | answered; S13 |
| G29 | Linearity where the form asks for none (O2ptima) | Answered. The first pass said partly; the checker said answered. | L209: "Where both readings exist, the linearity is computed." The O2ptima assembly form records both: "Record mV readings" and "Check and record mV readings while filled with O2" (o2ptima-cm.md). The form was not named to him; the row is validated on the O2ptima sheet like every row. | answered |
| G30 | Limits that are not a range | On the O2ptima, Symbios and FX CCR sheets | Question-map T21, T25; FX CCR: no numbered question | S10, S12, S15 |
| G31 | Imperial | Answered | L37; depths inside texts: R3 | answered; R3 |
| G32 | Scrubber time | On every unit sheet | Question-map T34 | S5, S22 |
| G33 | Decimals and decimal mark | Partly answered | Plan, P3, P4. Percent and minutes: not said. | M-3 |
| G34 | Checklist import and export | Answered | Plan, "Technical choices", Checklist format; P25 | answered |
| G35 | Scan import: unit first; which checklists | Partly answered | Plan, P24. The scope: gate 3. | R7 |
| G36 | Past sheet: which cells | Answered | L170; the installation date of the created cells: R2 | answered; R2 |
| G37 | Google Drive | Answered | L156 | answered |
| G38 | Translations | Answered | L38 | answered |
| G39 | Rights | Answered | L203 | answered |
| G40 | Tests and sources | Answered | Plan, P18; gate of M12; gate 1, "Sources that are missing today" | answered |
