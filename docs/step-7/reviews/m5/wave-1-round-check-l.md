## Domain check: trip build task L, round D63 (5c56752..f011e83)

**What I checked.** Worktree /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_7a297838-bd1-1. `git rev-parse --short HEAD` gives f011e83 and `git status --short` is empty. `git diff --stat 5c56752 f011e83` lists 4 files: docs/step-7/rules.md, lib/rules/completion.dart, test/completion/completion_check_test.dart and test/data/repositories/run_closer_test.dart. docs/content, assets and tools are not changed.

Items checked:
- Item 1: the 3 rules of rules.md section 10 that changed (2, 3 and 10.4) and the 56 table rows. I built my own truth table: 3 ticks × 4 states × the value cases.
- Item 2: D1 and D2, and also D3 and "should 1" of the first check.
- Item 3: 5 required values of mandatory steps, 2 required columns, 2 required values of optional steps.
- Item 4: one point.
- Item 5: 11 quote constants and 5 identifiers.

### Scripts (all read-only; output under /tmp/claude-1000/s/999080772659/scratchpad/dc-trip-l2)
- **Generator.** `python3 -I -B tools/content/generate.py folder docs/content /tmp/claude-1000/s/999080772659/scratchpad/dc-trip-l2/gen` wrote app-texts.json, cell-types.json and sidewinder.json. Exit 0. `cmp` against assets/checklists/*.json (present in the worktree, not tracked): all 3 identical.
- **Sheet check.** `python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`: exit 0, 10 lines, all `info: check 12 [M1..M10]`, no error.
- **VALIDATIONS.md** does not exist, so the Sidewinder sheet is still a draft. Arnaud's answers are recorded on it, but it is not sealed.
- **Quote check (my own Python).** Every `const x = 'Lnn: "…"'` of completion_check_test.dart is a substring of REQUIREMENTS.md line nn. Result: field30, field59, mandatoryValue (L84); field31 (L85); field36, notSkippable (L86); hardwareItems (L90); field12, field46 (L93); millivoltsWritten (L99); reminderRows (L100). 11 FOUND, 0 MISSING.
- **Table against test rows (my own Python).** Requirement and Result columns of rules.md CP.1–CP.56, compared with the `CompletionRow` of the test: 56 test rows, 56 table rows, 0 differences.
- **What the generated JSON says (my own Python).** Ticks, required values and fills of every row. Search for `{"undecided": …}`: in sidewinder.json, only lists/0/…/rows/16/values/0/unit = sidewinder.Q9 (R24 V17). In cell-types.json, only levels/7/limit (Q2) and worksheetDefinitions/0/parts/1/shown (Q3). No undecided kind, tick, required or values anywhere.
- **Not run:** flutter test and tools/check.sh. That the tests pass, the planted faults N1–N6, M12 and F10, and the gate lines all rest on the implementer's claim only.

### Totals
- Confirmed: 27. Each item is listed below.
- Differs: 2. Both are against main-session decision texts, not against a REQUIREMENTS.md sentence: item 4 (D63 (b)) and a misquote of D61 (g).
- Not sourced: 0.

### Differs (listed first)
**X1. D63 (b) as written, against what the code does.**
- D63 (b), decisions.md line 71: "A row whose kind is not decided on its sheet stops a completion and names its question". D61 (g), line 69: "an item whose tick or requirement is not decided on its sheet stops a completion and says so".
- The code (completion.dart `_hasTick`, `_tickOf`, `_row`) names the kind's question only when such a row has a tick and is left unanswered or skipped (CP.51, CP.52).
  - Passed or failed with V4 missing (CP.53, CP.54): it refuses with `requiredValueMissing` and does not name the kind's question.
  - Passed with V4 typed (CP.55): it completes.
  - With no tick or tick `none` (`_row`: `if (kind != step && kind != subStep && !hasTick) return;`): it asks nothing at all, and no CP row covers this case.
- In the other direction, CP.51 (kind undecided, tick `optional`, unanswered) is refused. No answer of the kind would refuse it: as a step it is optional and completes, and as a note it has no tick. This goes beyond rules.md 10.4's own rule ("refuses a completion only where one of its answers would").
- No shipped file has such a row (see item 4). REQUIREMENTS.md says nothing of an undecided kind, so this is engineering, not diving. The format allows such a row: checklist-format.md line 336, `kind` "… or undecided".

**X2. The D61 (g) quote is not word for word.** rules.md section 10, rule 2 (new text) and row 10.4 quote "an item whose tick or whose requirement is not decided on its sheet stops a completion and says so". decisions.md line 69 says "an item whose tick or requirement is not decided on its sheet stops a completion and says so". The extra "whose" was already in 10.4 before this round, and my first check repeated it.

### Item 1: rules.md section 10 against the sentences
**Rule 3 (`valuesAskedIn`).** Each quote checked against its line.
- Passed: asked. FORMAT.md line 550 is quoted word for word: "A `required` value belongs to its step: it is asked when the step is marked as passed." Confirmed.
- Failed, tick mandatory: asked. L84 "a checklist cannot be completed while a mandatory value is missing." and L99 "for the millivolts of the O2 sensors, in air and in oxygen, a tick is not enough, the value must be written." are both word for word. Confirmed.
- Failed, tick undecided: asked. This is D61 (g) in the refusing direction, not decided by the sentences. Confirmed as a decision.
- "an abort is never refused (decision D36)": D36 (2), decisions.md line 44, says "An abort is never stopped by the rules". Confirmed.
- Failed, tick optional: not asked. L84 second sentence, read with L86 "The diver marks a step as passed in one touch, on the box of the row" (word for word, L86). Confirmed.
- Unanswered or skipped: not asked. FORMAT.md line 550, "On an optional step that is skipped or left unanswered, no value is asked", word for word. On a mandatory step, the step itself refuses. Confirmed.

**Rule 2.** For an undecided tick this is confirmed, under D61 (g) and D37. For an undecided kind it differs (X1).

**Row 10.4.** Confirmed for a tick. For a kind, see X1 and X2.

**My truth table: what L84–L86 and L99 give, then what the table and code give.**

| Tick | State | What the sentences give | What the table and code give | Status |
|---|---|---|---|---|
| mandatory | unanswered | L85 "if and only if that step is marked optional": refused. Whether its values are listed too is not decided by the sentences. | Step only: CP.2, CP.3, CP.48, CP.56. | Confirmed (the outcome); the listing is engineering |
| mandatory | skipped | L86 "A step that is not optional cannot be skipped." The sentence speaks of the screen; refusing at completion agrees with it. | `mandatoryStepSkipped`, values not listed: CP.6, Sidewinder test. | Confirmed |
| mandatory | failed | L86 critical warning, L89 "does not prevent the checklist from finishing". L84 first sentence: a required value missing refuses; with the value present it completes. L99: millivolts must be written. | Required missing: CP.12, CP.24. Present: CP.8, Sidewinder failedTyped. Optional value missing completes (CP.11 is the passed case; the code asks only `required`). Required undecided and missing gives notDecided (D61 (g)). | Confirmed |
| mandatory | passed | L84 first sentence. | Missing: CP.9. Half typed: CP.10. Spaces: CP.17. Per cell: CP.18–20, CP.50. Columns: CP.22, CP.23. Optional value: CP.11 none. | Confirmed. Half typed counted as missing is D61 (b); the sentences do not define "present". |
| optional | unanswered | L85: completes. L86: recorded as skipped. L84 second sentence: no value asked. | CP.4, CP.14, CP.49. | Confirmed |
| optional | skipped | L84 second sentence: not ticked, so no value. | CP.7, CP.15. | Confirmed |
| optional | failed | L84 second sentence: a failed step is not ticked (L86), so no value. Completes (L89). | CP.16, Sidewinder R15 and R17 test. | Confirmed |
| optional | passed | L84 second sentence: ticked, so the required value is needed. | CP.13 (missing), CP.17 (spaces). | Confirmed |
| undecided | unanswered or skipped | Not decided by the sentences. D61 (g): stops and says so. | notDecided: CP.29–34 (unchanged). | Not decided by the sentences; the code follows D61 (g) |
| undecided | failed | Not decided. Under the answer `mandatory`, L84 refuses a missing value. | CP.46 (no value): none. CP.47 (V4 missing): refused. | Not decided by the sentences; the code refuses where one answer would |
| undecided | passed | Under either answer, a required value is asked. | Values asked (CP.29–34, earlier rows). | Confirmed |

**No difference** between the 56 rows and L84–L86 or L99. No other sentence found with "mandatory", "optional", "skipped", "failed" or "cannot be completed" (L84–L102, L142, L155, L173, L185, L186, L205, L209, L246) says otherwise. L102 and L205 ("ticking is mandatory and recording the measured voltage is optional") agree with R20 V14 staying optional.

### Item 2: the "must" items of the first check
- **D1: closed.**
  - CP.12 (test line 578, rules.md line 1451): FIELD-30, field30, expects `requiredValueMissing @R4.V4`.
  - CP.24 (test line 711, rules.md line 1463): FIELD-30, expects C1 p1–p3 at R7 and C3 p1–p3 at R8.
  - Sidewinder FIELD-30 test (about test lines 1631–1676): failed with the value empty gives `failed.blockers == empty.blockers`; failed with the value typed gives `isEmpty`.
  - Millivolts test (about 1742–1776): runs passed and failed at each position, asserts `ticks[c.row] == Tick.mandatory` from the sheet line, and with every cell typed and the step failed asserts `isEmpty`.
  - rules.md rule 3 is rewritten.
  - No text left in lib or docs/step-7 still says that a failed mandatory step asks nothing (grep).
- **D2: closed.** CP.24 now names FIELD-30 and quotes field30.
- **D3: closed.** CP.1 (test line 469) is now "none: the baseline of the table".
- **Should 1 (rows of undecided kind): in part.** See X1.

### Item 3: the shipped Sidewinder file (regenerated, identical to the assets)
Each line gives the generated file, then the sheet lines (docs/content/sidewinder.md).

**Mandatory steps with a required value (5):**
- R13 V8: `mandatory`, required. Sheet L373 "- Step: mandatory", L374 "- Value V8: number, %, required". Confirmed.
- R14 V9: sheet L392 and L393 "text, none, required". Confirmed.
- R24 V17: sheet L598 and L599 "number, ? (Q9), required"; the unit is still undecided (Q9). Confirmed.
- R40 V18: sheet L795 and L796 "number, bar, required". Confirmed.
- R41 V19: sheet L821 and L822 "number, bar, required". Confirmed.

**Required columns (2):**
- C1 at R11: sheet L343 "- Step: mandatory", L348 "- Fills: W1 C1, C2". Sheet L116/L119 "Column C1 … Part: WP1". cell-types.md L109 "Filled: by the diver" and L112 "Holds: cell millivolts in air, mV, required". Confirmed.
- C3 at R42: sheet L847 and L852 "- Fills: W1 C3, C4", L143 "Part: WP3". cell-types.md L125 and L128 "…in oxygen, mV, required". Confirmed.
- C2 and C4 are filled by the application and not asked. Confirmed.

**How the tests read the list.**
- They read it from the sheet lines (`ticksOfSheet`, `requiredOnSheet`, `columnRequiredOnSheet`) and assert that the file says the same.
- My JSON listing gives exactly these 5 values and 2 columns.
- Each one is held: failed with the value empty refuses with that value; typed, it completes. Confirmed by reading the test; not run.

**Optional steps:**
- R15 V10: sheet L412 "- Step: optional", L414 "text, none, required".
- R17 V20: sheet L452 and L454.
- Failed or skipped with the field empty, they complete and are not listed. Passed and empty, they are refused. Unanswered, they complete and are listed. Second sentence of L84. Confirmed.

### Item 4: a row whose kind is not decided
- The format allows one (checklist-format.md L336).
- No shipped file has one. I looked in two places:
  - No `- Kind:` line of sidewinder.md is open: 34 step, 7 header, 5 note, 2 reminder, 1 checklist.
  - A JSON search of the three generated files found no undecided kind (only R24's unit, Q9, and two parts of cell-types).
- Against D63 (b): it differs (X1).

### Item 5: the requirements named by the changed tests
Each quote is checked by script; the identifier is from requirements-reading.md.
- **FIELD-30**, row 131, REQ L84: "a checklist cannot be completed while a mandatory value is missing." Named by:
  - CP.12, CP.24 and CP.50, in full;
  - the `valuesAskedIn` test (quotes field30 and field59);
  - the Sidewinder FIELD-30 and millivolts tests (the latter with L99).
  - Confirmed.
- **FIELD-31**, row 133, REQ L85: "a checklist can be completed with a step left unanswered if and only if that step is marked optional." Named by CP.48 and CP.56 (the "only if" side). Confirmed.
- **FIELD-59**, row 132, REQ L84: "A mandatory value of an optional step is needed only when the step is ticked." Named by the Sidewinder optional-step test (R15, R17) and quoted in the `valuesAskedIn` test. Confirmed.
- **Quoted but not named:**
  - field31 in CP.1, CP.46 and CP.51;
  - field36 in CP.49;
  - notSkippable (FIELD-34, row 136) in CP.52;
  - field30 in CP.47 and CP.53–55.
  - All the quotes are found. Confirmed as quotes.
- **run_closer_test.dart, new test (line 1048):** it names no requirement. It is engineering (the positions of the frozen cells). Nothing to check against a sentence.

### Must be corrected
None.

### Should be corrected
1. **X1.** Either the main session restates D63 (b) as the code does it, or the code is made to follow D63 (b) as written. The code names the kind's question only for a row with a tick that is unanswered or skipped. A row of undecided kind with no tick, or tick `none`, passes in silence, and no CP row covers that case. CP.51 refuses where no answer of the kind would, which goes against rules.md 10.4. No shipped file is affected.
2. **X2.** Quote D61 (g) word for word in rules.md section 10, rule 2 and row 10.4: drop the second "whose".

### Remarks
- docs/content/FORMAT.md line 550 still says only "it is asked when the step is marked as passed". It says nothing of a failed mandatory step. This file is the main session's. The implementer suggests adding D63 (a) there.
- CP.49 (optional step unanswered, listed as skipped) quotes field36 but names "none". It could name FIELD-36 (part).
- In the Sidewinder tests, the list of required values comes only from the sheet. The tests assert `isNotEmpty`, not a count, so a sheet that dropped a value would shrink the test silently. The file-equals-sheet test holds that the file follows the sheet.
- R24 V17's unit is still `? (Q9)` on the sheet, while REQUIREMENTS.md now has weights in pounds under the Imperial setting (W9). This is outside this diff.

### What I did not check
- I ran no test, no flutter and no tools/check.sh. That the tests pass, and the implementer's fault runs, are unverified.
- I did not check judge_run.dart (not changed), the run screen (not yet built), or `rowApplies` against `_rowApplies`.
- I did not review the run_closer test's database calls beyond what it asserts.

### Questions for Arnaud
None. The rule for a failed mandatory step is taken from the text of L84 and L99, and no sentence of REQUIREMENTS.md says otherwise.

**Verdict: merge.**
