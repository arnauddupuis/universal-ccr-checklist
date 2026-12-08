## Domain check: trip build task L (completion rules and what the closing records)

**What I checked.** Worktree /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7a297838-bd1-1. `git rev-parse --short HEAD` gives 5c5e07e and `git status --short` is empty. The diff is b1869aa..5c5e07e: 14 files, including docs/step-7/rules.md, lib/rules/completion.dart, lib/data/repositories/run_closer.dart, test/completion/completion_check_test.dart, test/data/repositories/run_closer_test.dart and test/data/db/run_closing_test.dart. docs/content/ is not changed by the diff.

Items checked:
- 22 quotes of REQUIREMENTS.md in the tests.
- The 9 requirement identifiers named.
- The 45 rows CP.1 to CP.45.
- The Sidewinder lists: 48 rows, 6 optional steps, 30 mandatory steps, 7 required values, 2 required columns.
- Section 8 of rules.md against the view and docs/step-7/questions-for-arnaud.md.

### Scripts
- **Generator.** `python3 -I -B tools/content/generate.py folder docs/content /tmp/claude-1000/s/999080772659/scratchpad/dc-trip-l/gen` wrote app-texts.json, cell-types.json and sidewinder.json. Exit 0. `cmp` against assets/checklists/*.json (present, not tracked): all three are identical.
- **Sheet check.** `python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md` printed only info lines (check 12, M1 to M10). Exit 0. The same check on docs/content/cell-types.md also exits 0.
- **Quote check (my own read-only Python).** For every `const x = 'Lnn: "..."'` in the three test files, the quote is a substring of REQUIREMENTS.md line nn. All 22 are found, none missing.
- **Ticks and required values from the generated JSON (my own Python).** The output is listed under item (3).
- **Not run:** `flutter test`, because it writes into the worktree, and tools/check.sh, as the task asks. That the tests pass rests on the implementer's claim only.
- **No validations file:** docs/content/VALIDATIONS.md does not exist, so both sheets are drafts. Arnaud's answers recorded on the sheet are his words, but no sheet is validated.

### Totals
- **Confirmed:** 69.
- **Differs:** 4. Item (1): the test title of completion_check_test.dart L1456. Item (2): CP.12, CP.24 and CP.1 (weak). The undecided-kind case under rule 2 is reported below as a gap, not counted here.
- **Not sourced:** 0, beyond the four main-session decisions noted under each row.

### Differs (listed first)
**D1. A failed mandatory step asks for none of its mandatory values.** This covers CP.12, CP.24, the Sidewinder test at completion_check_test.dart:1456-1498 (titled "FIELD-30 …; failed, its step asks for none (decision D61 (g))") and rules.md 10, rule 3.
- REQUIREMENTS.md L84 says: "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing. A mandatory value of an optional step is needed only when the step is ticked."
- L99 says: "for the millivolts of the O2 sensors, in air and in oxygen, a tick is not enough, the value must be written."
- D61 (g) says: "no value is asked on a failed step (REQUIREMENTS.md line 84, as his yes to W10 (b) completes it)".
- W10 (b), i.e. FIELD-59, is about optional steps only, so it does not cover a mandatory step.
- On the shipped Sidewinder this means that R11 (C1, millivolts in air) or R42 (C3, millivolts in oxygen) marked failed can be completed with no millivolts written. The same holds for R13 V8, R14 V9, R24 V17, R40 V18 and R41 V19.
- For an optional step (CP.16), FIELD-59 does cover it: failed is not "ticked", since L86 says "The diver marks a step as passed in one touch, on the box of the row". So CP.16 is confirmed.

**D2. CP.24 cites the wrong sentence.** CP.24 quotes `field59` (L84, "A mandatory value of an optional step…"), but its rows R7 and R8 are mandatory. The sentence it cites does not cover the row.

**D3. CP.1 is weak support for FIELD-31.** CP.1 is named FIELD-31, but its input has no step left unanswered. It holds the baseline only. The "if" side is CP.4 and the "only if" side is CP.2 and CP.3. This is a remark, not a fault.

**Gap in rule 2: a row whose kind is undecided.** rules.md 10, rule 2 and completion.dart:315-320 and :348 say a row of undecided kind "has no tick to answer", and its values are not asked either.
- D61 (g) says: "an item whose tick or requirement is not decided on its sheet stops a completion and says so."
- A row whose kind is open may be a step with a tick. The code lets it pass in silence; it should stop the completion with its question.
- No CP row covers it.
- No shipped sheet has `- Kind: ?` (grep of docs/content/*.md: none).
- The implementer flagged this himself.

### (1) The sentences of REQUIREMENTS.md that the tests name
Each line: the identifier and line, the quote and what was checked, the test that proves it, the status. The quote check is by script and the identifier comes from requirements-reading.md.

- **FIELD-30, L84.** "a checklist cannot be completed while a mandatory value is missing." The quote is found; reading row 131 is FIELD-30, REQ L84.
  - Proven by: CP.9, 10, 17-20, 22, 23, 25, 38 and 41; the Sidewinder tests at 1456 and 1560; run_closer_test 861, 909 and 1129.
  - Confirmed, except the failed-step clause of test 1456, which differs (D1).
- **FIELD-59, L84.** "A mandatory value of an optional step is needed only when the step is ticked." The quote is found; reading row 132.
  - Proven by: CP.13, 14 and 15; Sidewinder test 1500 on R15 V10 and R17 V20; run_closer 1050 (unanswered with an empty value, completes) and 1129.
  - Confirmed.
- **FIELD-31, L85.** "a checklist can be completed with a step left unanswered if and only if that step is marked optional." The quote is found; reading row 133.
  - Proven by: CP.2, 3, 4 and 40; Sidewinder tests 1400 and 1426; run_closer 861 and 941.
  - Confirmed. CP.1 is weak (D3).
- **FIELD-36, L86.** "An optional step left unanswered when the checklist is completed is recorded as skipped." The quote is found; reading row 138.
  - Which steps (part): CP.5 and Sidewinder test 1400.
  - The record (part): run_closing_test 163 (in the closing transaction, hash checked after reopening), run_closer 941 and 1050.
  - Confirmed.
- **FIELD-12, L93.** "The step can stay unticked when the checklist is completed". The quote is found; reading row 158.
  - Proven by: Sidewinder test 1400 (R46 found by "- Role: pre-breathe", optional, unanswered, completes) and run_closer 1050.
  - Confirmed.
- **FIELD-46, L93.** "A pre-breathe left unticked appears in the record as skipped: we have no way of knowing if it has been done or not." The quote is found; reading row 160.
  - Proven by: run_closer 1050 (`states[preBreathe] == skipped`, hash matches) and Sidewinder test 1400 (listed).
  - Confirmed.
- **FIELD-34, L86.** "A step that is not optional cannot be skipped." The quote is found; reading row 136. It is quoted in CP.6, CP.30 and test 1426, which is correctly not named as proof (M5). Confirmed.
- **FIELD-06, L89.** "A critical warning is recorded but does not prevent the checklist from finishing." Reading row 145; rules.md 10, rule 8. Confirmed.
- **Quotes with no identifier named.** Confirmed as quotes: L87 (FIELD-04), L173 "The diver can abort at any moment." and "An aborted checklist is kept in the history…", L90, L99 and L100.
- **Abort.** run_closer 975: an abort is not stopped and unanswered steps stay unanswered. This follows L173. Confirmed.

### (2) The table "Completion" of rules.md section 10
For each row I checked that the test setup does what the Input column says. The word-for-word match with rules.md is held by the test's own sync test, which I did not run.

- **CP.1:** FIELD-31, complete run → none. Confirmed, but weak (D3).
- **CP.2 and CP.3:** mandatory step unanswered or notAnswered → refused. L85, "only if". Confirmed.
- **CP.4:** optional step unanswered → completes and is listed. L85 and L86. Confirmed.
- **CP.5:** both optional steps listed in list order. L86. Confirmed.
- **CP.6:** mandatory step skipped → refused. L86, "A step that is not optional cannot be skipped." Confirmed.
- **CP.7:** optional step skipped → completes, nothing listed. L86. Confirmed.
- **CP.8:** mandatory step failed → completes. L86 (a failed step is a critical warning) with L89 (does not prevent finishing). Confirmed.
- **CP.9, CP.10, CP.17:** required value missing, half typed, or only spaces → refused. L84; D61 (b) for the half-typed case. Confirmed.
- **CP.11:** optional value missing → none. L84 applies to mandatory values only. Confirmed.
- **CP.12:** mandatory step failed with its required value missing → completes. Differs from L84 (D1).
- **CP.13 and CP.14:** FIELD-59. Confirmed.
- **CP.15:** optional step skipped → completes. FIELD-59 (skipped is not ticked) and D46 (a). Confirmed.
- **CP.16:** optional step failed → completes. FIELD-59 (failed is not ticked) and D61 (g). Confirmed.
- **CP.18 to CP.20 and CP.22:** per-cell values and columns missing → refused. L84 and L99. Confirmed.
- **CP.21:** position 3 of a 2-cell run is not asked. Engineering; consistent with L84. Confirmed.
- **CP.23:** a column filled at a sub-step is asked when its step is passed. L84. Confirmed.
- **CP.24:** mandatory step failed with no millivolt columns → completes. Differs from L84 and L99, and its cited sentence is wrong (D1, D2).
- **CP.25:** a required header value is always asked. L84, "a value is needed to move forward". Confirmed.
- **CP.26 to CP.28:** hardware. L90; open point O6 and decision 10.2. Confirmed.
- **CP.29 to CP.34:** an open tick, `required` or values refuses where one answer would refuse. D61 (g) (main-session decision); consistent with L84 and L85 in the refusing direction. Confirmed.
- **CP.35 to CP.37 and CP.42 to CP.45:** open or unreadable worksheet parts → notDecided or notReadable. D61 (g) and decision 10.7 (main-session decisions); consistent with L99. Confirmed.
- **CP.38:** a choice whose text is not one of its options → missing. L84; decision 10.6 is a proposal. Confirmed.
- **CP.39:** reminder and note rows ask nothing. L100: "A reminder list is text only … it has no ticks". Confirmed.
- **CP.40:** every reason, in list order. L84 and L85. Confirmed.
- **CP.41:** printed-table column C5 missing → refused. L84. Confirmed.

### (3) The shipped Sidewinder file (regenerated, identical to the assets)
The sheet is docs/content/sidewinder.md, a draft. Each item gives the generated file, the sheet line, and the answer that decides it.

**Optional steps (6):**
- **R15, R16, R17:** file `optional`; sheet "- Step: optional" at L412, L432, L452. Q14 (a): "a) yes". Confirmed.
- **R22, R23:** file `optional`; L555, L576. Q44: "Yes". Confirmed.
- **R46:** file `optional`, role preBreathe; L933 and L936. Q27: "Yes". Confirmed.

**Mandatory steps (30):** R8, R9, R10, R11, R13, R14, R18, R19, R20, R21, R24 to R29, R33, R30, R31, R34, R35, R38, R40, R41, R42, R37, R44, R45.
- Each has "- Step: mandatory" on the sheet (L280 to L914) and `mandatory` in the file.
- Source: Q30, "I answered in Q10" → Q10, "The others are mandatory" (D46 (f) and Q44 settle the ticks of R22 and R23). Confirmed.
- R47 and R48 are reminders and R32, R36, R49, R50 and R51 are notes: no tick in the file. Q29: "b". Confirmed.

**Required values (7), each required in the file:**
- **R13 V8:** "number, %, required" (L374). Q10 "others mandatory". Confirmed.
- **R14 V9:** "text, none, required" (L393). Q10. Confirmed.
- **R15 V10:** "text, none, required" (L414). Q10. Confirmed.
- **R17 V20:** "text, none, required" (L454). Q43: "Yes (I might come back on this later after I field test the app)". Confirmed.
- **R24 V17:** "number, ? (Q9), required" (L599). Q10. Confirmed. Its unit stays open: Q9 is answered, but W9 (a) is unanswered.
- **R40 V18:** "number, bar, required" (L796). Q10. Confirmed.
- **R41 V19:** "number, bar, required" (L822). Q10. Confirmed.

**Optional values, not asked:**
- **R4 V1:** L214, Q41 "No (it's optional)", and Q10. Confirmed.
- **R5 V2, R6 V3, R16 V11, R22 V15, R23 V16:** Q10 "Optional: R4, R5, R6, R16, R22, R23". Confirmed.
- **R18 V12:** REQUIREMENTS L94, "in scope as an optional field". Confirmed.
- **R20 V14:** sheet origin REQ "recording the measured voltage is optional". Confirmed.
- **R10 V5:** "filled by the application, per cell", from Q11 "c". The file says required false; completion treats it as never missing. Confirmed.
- **Row R12 and its values V6 and V7:** absent from the file. Q42: "a". Confirmed.

**Required columns:**
- **C1 at R11:** part WP1, "Filled: by the diver" and "Holds: cell millivolts in air, mV, required" (cell-types.md L109 and L112). Confirmed.
- **C3 at R42:** part WP3 (L125 and L128). Confirmed.
- **C2 and C4:** filled by the application, not asked. Confirmed.
- Source: REQUIREMENTS L99.

**Cells by default:** 3 (sheet L98) is the run's cell count. Confirmed.

**Note on the tests.** The tests read all of this from the sheet lines, not from a typed list, and assert that the file says the same (completion_check_test.dart 1228-1283 and 1370-1398).

### (4) rules.md section 8 after its correction
- **Q41 to Q46** are now given as answered, each with its answer as the sheet records it: Q41 "No (it's optional)", Q42 "a", Q43 "Yes", Q44 "Yes", Q45 "b", Q46 "No (greater than these values)". Sheet lines: C1 "critical when above 13 mV" (L123) and C3 "warning when above 60 mV" (L147). Confirmed.
- **Nothing answered is still listed as open.** Section 8 lists only "the unit of the value V17 of R24 (`? (Q9)`)". This matches the view docs/step-7/views/sidewinder.view.md, "still open (1)": Q9, "Answered, and "? (Q9)" is still written in: R24". It also matches the sheet, where `? (Q9)` is the only open mark (grep: 1 match, L599), and W9 is unanswered in questions-for-arnaud.md. Confirmed.
- **Nothing open is dropped.** The 44 questions on the sheet all have a "- Arnaud:" line, which a script found. R13, F2, W8 and W9 are general questions, not Sidewinder sheet marks. Confirmed.

### Must be corrected
1. **D1: a failed mandatory step and its mandatory values.** CP.12, CP.24, the clause "failed, its step asks for none" of the Sidewinder test titled FIELD-30 (completion_check_test.dart:1456), and rules.md 10, rule 3, let a mandatory step marked failed be completed with its mandatory values missing. This includes the millivolts in air and in oxygen of R11 and R42. REQUIREMENTS.md L84 ("a checklist cannot be completed while a mandatory value is missing") and L99 ("a tick is not enough, the value must be written") say otherwise. D61 (g) grounds the exemption in L84 "as his yes to W10 (b) completes it", but W10 (b) covers optional steps only. Two ways out:
   - limit "no value on a failed step" to steps that are not mandatory; or
   - get Arnaud's words, and REQUIREMENTS.md following them, before this behaviour ships.
2. **D2: CP.24 cites FIELD-59's sentence for a mandatory step.** The sentence does not cover the row.

### Should be corrected
1. **Rows of undecided kind.** rules.md 10, rule 2, and completion.dart:315-320 and :348 let a row of undecided kind (`Kind: ? (Qn)`) pass in silence: no tick asked, no values asked. D61 (g) says "an item whose tick or whose requirement is not decided on its sheet stops a completion and says so". Add a CP row. No shipped sheet has such a row today.
2. **CP.1.** Name it "none" or the baseline, or give it an unanswered optional step, so that what it names as FIELD-31 is shown.

### Remarks
- rules.md 10, rule 3 attributes to "decision D46 (a)" the words of FORMAT.md L550 ("On an optional step that is skipped or left unanswered, no value is asked"). D46 (a) itself reads "An optional step that is skipped or left unanswered asks for no value". The meaning is the same; the source should be FORMAT.md L550.
- Section 8 could say that Q9 is answered ("a) by the Metric/Imperial setting") and that its mark waits for W9 (a). The view says so.
- On the draft sheet, the C1 limit "critical when above 13 mV" (L123) has origins MANUAL M6, ANSWER Q31 and MANUAL M8, and none for ANSWER Q45, which gives its level. This is outside this diff.
- The Sidewinder closing tests type '45' for every value, millivolts in air included. These are invented and only presence counts, as the test says.

### What I did not check
- I did not run any test, flutter or tools/check.sh. The implementer's claims of passing tests, the 15 planted faults and the gate lines are unverified.
- I did not review the layer code (snapshot, summaries, change areas) beyond what the closing records. It holds no domain value.
- I did not check the text proposed for docs/step-7/database.md.

### Questions for Arnaud
1. When a mandatory step that carries a mandatory value is marked failed, must that value still be written before the checklist can be completed? On the Sidewinder this means the millivolts in air (R11) and in oxygen (R42), the diluent and oxygen pressures (R40, R41), the oxygen % (R13), the mixture (R14) and the weight (R24). REQUIREMENTS.md L84 and L99 say yes as written; decision D61 (g) says no.

**Verdict: do not merge yet.**
