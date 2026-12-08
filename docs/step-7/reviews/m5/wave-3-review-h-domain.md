## Domain check of task H (the history), wave 3 of the trip build

I found nothing that blocks the merge. The record shows the levels, units and states that the closing recorded. Two texts say more than their source, and a few wrong strings come from files of task G or from Thursday's round.

### What I checked
- **Code:** worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_95838e07-72c-3`. `git rev-parse --short HEAD` gave `1dc015b` and `git status --short` was empty, before and after my work. The change is `GIT_OPTIONAL_LOCKS=0 git diff 07d0e69 1dc015b`: 23 files.
- **Sources:**
  - `REQUIREMENTS.md`.
  - `docs/content/sidewinder.md` and its reading copy `docs/step-7/views/sidewinder.view.md`.
  - `docs/content/cell-types.md` and `docs/content/app-texts.md`.
  - `docs/HANDOFF.md`, `docs/step-7/requirements-reading.md` and `docs/step-5/requirements-coverage.md`.
  - D28 and D36 in `docs/step-7/decisions.md`, and `lib/data/repositories/run_closer.dart`.
- **Sheet status:** neither `sidewinder.md` nor `app-texts.md` has a "## Validation" part, and `docs/content/VALIDATIONS.md` does not exist. Both are drafts, so no status below is "matches (validated sheet)".
- **Items:** 52 (list below).
  - 37 match the requirements.
  - 9 match a source document or draft sheet only.
  - 3 differ.
  - 1 has no source.
  - 2 could not be tested on the real Sidewinder data.

### Scripts
1. **`python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`:** exit 0. Only "info:" lines: checks 12 [M1]–[M10] found in claims, and check 17 [Q9] (a quote kept as the record of what he was asked).
2. **`python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen`,** then `cmp` with `assets/checklists/*.json` in the worktree:
   - the generator exited 0;
   - `app-texts`, `cell-types` and `sidewinder` are the same. The shipped files the tests read are the current output of the sheets.
3. **`python3 -I -B tools/gate.py M5 / M6 / M7`:**
   - "M5: 27 requirements, 3 not proven", exit 1;
   - "M6: 11 requirements, 1 not proven", exit 1;
   - "M7: 35 requirements, 19 not proven", exit 1. FIELD-20 is proven by `history_real_test.dart`.
   - `gate.py M2` gives "CHK-37: 12 test file(s)" and "M2: 16 requirements, 0 not proven". CHK-37 is in the M2 section of `requirements-coverage.md` (line 79), not M7.
4. **`<scratch>/quotes.py`:** checks the 11 quoted requirement sentences of the task's tests against their stated lines. All 11 are found at that line, exit 0.
5. **`<scratch>/arb.py`:** the 28 `history*` keys are present in all 5 `.arb` files. Every description starts with "Draft, not validated by Arnaud", and es, de and pl add "to be reviewed by independent agents". Exit 0.
6. **My own probe** (`<scratch>/probe/record_probe_test.dart`, run from the worktree with `flutter test <that path>`, not copied into it): "+4: All tests passed!". It uses the real repository on the shipped files, and its output is in `<scratch>/probe/out.txt`.
   - **Run A:** completed in Metric, invented values. R4 = 30, R20 V14 = 1.10, R24 = 6.5, R40 = 200, R41 = 210. Millivolts in air C1: 8.5 / 14 / 10.2; in oxygen C3: 45 / 50 / 65. R15 failed (optional), R35 failed (mandatory), R46 left unticked, no timer run.
   - **The same record** read again after switching the setting to Imperial.
   - **Run B:** the same values typed under Imperial.
   - **Run C:** aborted with no reason while the judgement throws, to get `notJudgedAtClosing`.

`<scratch>` is `/tmp/claude-1000/s/999080772659/scratchpad/dc-trip-h`.

### Differs, no source, source document only, not tested

**Differs**
- **D1. `historyHashDiffers`** (the same in en, fr, es, de and pl): "This record does not match its fingerprint: it was changed outside the application."
  - D28 (`decisions.md` line 36) says: "A hash detects a migration or an import that altered a record; it is not a signature."
  - A migration is the application's own code, and the check (`_hashOf`, `database_runs_repository.dart` 663–668) finds only that the content differs. The cause "outside the application" is more than the check finds.
  - The same words come from map M7 W8 and from the seam's comment (`run_view.dart` 1279).
- **D2. The read-only step box, spoken on every record** (`run_rows.dart` 461–471, task G's file). TalkBack reads the label `runBoxClear` ("Step {number}, passed: touch to clear it") or `runBoxPass` ("…: touch to mark it passed") even when `readOnly` is true.
  - REQ L175: "Once a checklist is marked completed it is immutable: it can be neither modified nor deleted".
  - The diver hears an action that a record forbids. I confirmed it in the code; the implementer reported it too.
- **D3. The header rows of every record** draw "Diver:: Invented Diver", "Date:: 2026-12-06 07:45", "Dive Location:: nothing entered" and "Dive Buddy:: nothing entered" (seen in my probe). The sheet's labels already end with ":" (R1 "Diver:", R2 "Date:", R3 "Dive Location:", R7 "Dive Buddy:"). The cause is `runLabelledValue` in `_HeaderRow` / `RunDateTime` (task G's file).

**No source**
- **N1. The draft notice (TX8):** the list uses the unit's status today (`history_view_model.dart` 72), and the record uses the status of its frozen copies (`record.showsDraftNotice`).
  - Q7 says "it stays as long as you have not validated that unit". Q22 (b) is "yes".
  - Nothing says whether a record run on draft content keeps the notice after the unit is validated. Today both are drafts, so the trip is not affected.

**Matches (source document or draft sheet only)**
- **S1. C2 "/ .21":** "—" with "Column / .21: how it is shown is not decided yet (question cell-types.Q3)". The question is in `cell-types.md`; it is not a requirement.
- **S2. C1 above 13 mV:** "Critical warning: Above 13 mV." The sheet has "critical when above 13 mV" (`sidewinder.md` line 123; Q45 "b").
- **S3. C3 above 60 mV:** "Warning: Above 60 mV." The sheet has "warning when above 60 mV" (line 148; Q46 "No (greater than these values)").
- **S4. R20 / V14:** "Value: 1.10 V | Warning: At or below 1.25 V." The view has "V14: warning when at or below 1.25 V" (printed "(>1.25V)"; Q17 "Yes a warning (orange)").
- **S5. R35:** "Duration: 60 s, maximum." The view has "timer 60 s, maximum, the diver cannot keep going". REQ L91 also gives "60 seconds for the negative check, as a maximum".
- **S6. R46:** "As printed: for at least 5 minutes | Duration: 5 min, minimum." The view has "printed "for at least 5 minutes" … timer 5 min, minimum".
- **S7. R50, R51, R36, R32 and R49** are drawn as notes with the sheet's text, word for word, compared by eye.
- **S8. The info "Its manufacture date is missing…"** at each cell. `cell-types.md` line 205 gives REQ "It is an info (blue)." It is drawn at R11 and at R42, as D65 (i) says.
- **S9. R10 ages** ("1 month, installed on 2026-11-02") come from today's cells. D65 (h) keeps this for Thursday; it was not checked as a value of the record.

**Not tested on the real Sidewinder data**
- **T1. "Never GR8's text for a failed step whose tick was open":** the shipped Sidewinder has no open tick. The view lists "Questions for Arnaud: still open (0)".
  - `record_test.dart` (the levels test) checks the "at least" form on a fixture (fixture.V14, fixture.Q17) and checks that the decided line is absent.
  - Nothing tests a failed step with an open tick. I read that test; I did not run it.
- **T2. "At least" on real data:** no Sidewinder row can produce it now, for the same reason.

### One line per item (my probe, run A unless another run is named)
1. **R4 depth, Metric:** "Value: 30 m". REQ L37: "the Imperial setting only changes depths to feet and weights to pounds (lb)". Matches (requirement).
2. **R4, the same record under Imperial:** "98.43 ft". 30 / 0.3048 = 98.425, rounded half up, as `_toShown` says. The NIST foot is cited in the code. Matches (requirement).
3. **R4, typed under Imperial (run B):** "30 ft". Matches (requirement), L37.
4. **R9 `{V1}` inside the step text:** "planned dive depth of 30 m", "98.43 ft" and "30 ft". Matches (requirement), L37.
5. **R5:** "1.3 bar" in every setting. L37 "PO2 is always in bar"; sheet Q7 "bar". Matches (requirement).
6. **R24, Metric:** "6.5 kg". Matches (requirement): L37, and HANDOFF RESUME point 3 ("W9 … the weight of row R24 by the setting").
7. **R24, Metric record read under Imperial:** "14.33 lb" (6.5 / 0.45359237 = 14.330). Matches (requirement).
8. **R24, typed under Imperial (run B):** "6.5 lb". Matches (requirement).
9. **R40:** "200 bar" in all three runs. L37: "every pressure is typed and shown in bar, also in Imperial". Matches (requirement).
10. **R41:** "210 bar" in all three runs. Matches (requirement), L37.
11. **R11 and R42, C1 cell 1:** 8.5 mV with "Critical warning: Below 9 mV.". REQ L148: "below 9 mV is a critical warning". Matches (requirement).
12. **C1 cell 2:** 14 mV, "Critical warning: Above 13 mV." See S2.
13. **C3 cell 3:** 65 mV, "Warning: Above 60 mV." See S3.
14. **C3 cells 1 and 2:** 45 and 50 mV, no warning. REQ L149: critical below 35 mV only. Matches (requirement).
15. **C4 linearity:** 111.17%, 75.00% and 133.82%.
    - I recomputed them by hand: 45 / (8.5 / .21), 50 / (14 / .21) and 65 / (10.2 / .21), cut to 2 decimals. They agree.
    - No warning at 75.00%: `cell-types.md` line 141 has "critical when below 75 %". Matches (source document only).
16. **Each typed reading appears at R11 AND R42**, with the same warnings at both. This is D65 (i), confirmed.
17. **R8, R9, R13, R14, R18–R21, R25–R31, R33, R34, R38, R40–R45:** "Passed", each step text equal to the view's text (by eye). Matches (requirement), L86.
18. **R15:** "Failed (optional step) | Warning: This step failed." REQ L86: "A failed step is a warning if the step is optional"; GR8 = warning (`cell-types.md` 209). Matches (requirement).
19. **R35:** "Failed | … | The timer was not run. | Critical warning: This step failed." L86: "a critical warning if it is mandatory". No time held of 0 (HANDOFF line 132). Matches (requirement).
20. **R16, R17, R22 and R23** left unanswered: "Skipped / not applicable (optional step)". L86: "An optional step left unanswered when the checklist is completed is recorded as skipped." Matches (requirement).
21. **R46** left unticked: "Skipped / not applicable (optional step)". L93: "A pre-breathe left unticked appears in the record as skipped". Matches (requirement).
22. **R37:** "Duration: 3 min, minimum. | This is the default duration. | The timer was not run." L91: "3 minutes for the positive check". Matches (requirement).
23. **R35, R37 and R46:** "The timer was not run.", never 0. HANDOFF line 132: "when no timer was run, the screen writes no time held (never 0)". Matches (requirement), confirmed.
24. **R47 and R48:** "35. Reminder: …" and "36. Reminder: …", with no box.
    - L100: "steps that happen at or after entering the water are shown as a reminder only".
    - The view marks R47 and R48 as "reminder".
    - Matches (requirement), confirmed by my probe and by `history_real_test` (FIELD-20).
25. **R22:** "This value cannot be entered in this version of the application: the free notes can hold it." That is task S's text; I did not change its status (outside task H).
26. **Head, run A:** "Completed | Date and time: 2026-12-06 07:45 | Unit | Diver | Dive location | Dive buddy".
    - L175 "marked completed"; L39 dates YYYY-MM-DD; L101 "Dive Location", "Dive Buddy".
    - Matches (requirement). The labels "Diver:" etc. are repeated by D3.
27. **Head, run C:** "Aborted / Do not dive | No reason was given for the abort." TX7 is in `app-texts.md` line 64, and REQ L173 says "a reason can be given (optional)". Matches (requirement).
28. **Run C, at the top:** "Warning: This checklist could not be judged when it was aborted."
    - `run_closer.dart` 187–208: `warningsAtAbort` returns `notJudgedAtClosing` when the judgement throws, at "level `warning`" (D36 (2)).
    - HANDOFF line 131: "The cause `notJudgedAtClosing` has no limit and no answer, and must be shown."
    - It says what the rules record and no more. Matches (source document only): D36 is a decision, not a requirement.
29. **Run C, the steps:** "Not answered", not skipped. D61 (g), and `run_closer.dart` 112: "a step left unanswered stays unanswered". Matches (source document only).
30. **TX7 in the list:** `historyOutcomeAborted` = "Aborted / Do not dive".
    - `app-texts.md` TX7, Shown: "shown on an aborted checklist in the list of past checklists (Q6)".
    - Q6: "b) yes these words." Matches (requirement): the text quotes L173.
    - `history_list_test.dart` 400–411 compares it with `app-texts.TX7` of the shipped file. I read that test; I did not run it.
31. **TX7 in the record:** "… also when one aborted checklist is opened (Q22)". Q22: "a) yes." Confirmed by my probe and by `history_real_test` (CHK-36).
32. **TX8 in the list and in the record:** `DraftNotice` → `homeDraftNotice` = "Draft, not validated: do not use it for a dive".
    - TX8, Shown: "on its past checklists (Q7), also when one past checklist is opened (Q22)".
    - Q7: "a) yes. For the others same."; Q22: "b) yes". REQ L32. Matches (requirement). See N1 for the condition.
33. **TX7 and TX8 are drafts:** the "Arnaud:" lines of TX7 and TX8 are empty, and the key description says "Draft". Confirmed.
34. **`historyNotJudgedAtAbort`, 5 languages:** same meaning in all of them, read by eye. fr "n'a pas pu être évaluée lors de son interruption"; de "konnte beim Abbruch nicht bewertet werden". Matches (source document only).
35. **`historyWarningsRecorded`:** a count of all levels with no level word.
    - The count comes from the database warning rows (`database_runs_repository.dart` 559–563), not from the view, so a worksheet warning is counted once.
    - Nothing false. See remark R1.
36. **`historyCriticalRecorded`:** "{level}: recorded on this checklist.", shown only when `recordedWarnings[critical] > 0`. L89. Matches (requirement).
37. **`historyHashDiffers`:** differs, see D1.
38. **`historyHashNotChecked`:** "could not be checked". `RunHashCheck.cannotBeChecked` ("Never read as "matches""). It says no more than the check. Confirmed.
39. **`historyRecordUnreadable`:** "only its outcome, its date, the warnings recorded and the check of its fingerprint are shown". The screen also shows the unit and, on an aborted run, the reason (`record_screen.dart` 276, `RecordHead`). See remark R2.
40. **`historyAbortReason` / `historyNoAbortReason`:** L173. Matches (requirement).
41. **`historyLocationLabel` / `historyBuddyLabel`:** "Dive location" / "Dive buddy". L101: "Dive Location" and "Dive Buddy". Matches (requirement); only the capitals differ.
42. **The other 18 `history*` texts** (title, loading, read failed, gone, empty, in progress, open, labels):
    - none states anything about diving;
    - all are drafts in 5 languages;
    - the four translations say the same, read by eye, with one small exception in es (remark R3).
43. **CHK-16 quote:** found at L178 (script); reading id CHK-16, "REQ L178". Proven for the list and for the record. Confirmed.
44. **CHK-36 quote:** found at L173; reading CHK-36. List and record. Confirmed.
45. **CHK-14 quote:** found at L175; reading CHK-14. The screen half (`no_change_test`, `history_real_test`). Confirmed.
46. **CHK-37 quote:** found at L173; reading CHK-37 ("REQ L173"). Its coverage section is M2, not M7. Confirmed.
47. **FIELD-20 quote:** found at L100; reading FIELD-20 ("REQ L100", "same"). Confirmed.
48. **FIELD-19 quote:** found at L99; reading FIELD-19 ("…a tick is not enough: the value must be written"). The test proves that the written millivolts are recorded and shown, not that writing them is mandatory. Partly proven; see remark R4.
49. **Other quotes:** L32 (draft notice), L89 (levels), L92 ("The time a test was really held is recorded.") and L39 (dates), with "a reason can be given (optional)" at L173. All found at their stated lines. Confirmed.
50. **Units of the read-only number field:** they come from the repository by today's setting (`database_runs_repository.dart` 1415–1427 and 1585–1592). A record follows today's setting, as L37 asks.
51. **Shipped files equal to the sheets:** confirmed by script 2.
52. **No time held of 0 and no fresh age judgement** (`CellAgeWarnings` absent): confirmed by my probe. `history_real_test` checks it as well.

### Must be corrected
None in task H.

### Should be corrected
1. **D1:** reword `historyHashDiffers` in the 5 languages so that it states only what the check finds: the record no longer matches the fingerprint stored when it was closed. Correct the seam comment at `run_view.dart` 1279 the same way. This is for the content-drafter or Thursday.
2. **D2:** the read-only box label speaks "touch to clear it" / "touch to mark it passed" on every record and every closed run. This is task G's `run_rows.dart`. The implementer's fix (a `runBoxReadOnly` "Step {number}: {state}") is right in substance. I found no review of wave 2 that lists it.
3. **D3:** "Diver::", "Date::", "Dive Location::" and "Dive Buddy::" on every record and closed run. This is task G's `run_rows.dart`. I found no review of wave 2 that lists it.

### Remarks
- **R1.** "{count} warnings recorded" counts the infos too: in my probe, the three "manufacture date is missing" infos. "Warning" is also the word of the middle level (L89), so a run with only infos reads "3 warnings recorded". This is presentation, nothing false.
- **R2.** `historyRecordUnreadable` lists what is shown and leaves out the unit and the abort reason that are shown too.
- **R3.** es `historyListUnreadable` uses "verificación" where every other es key says "lista".
- **R4.** FIELD-19 is named by `history_real_test` for "what the record shows" only. Gate.py counts that file as a proof of M5 FIELD-19, which two other files already prove. The name claims a part that is not the requirement's own (mandatory writing).
- **R5.** CHK-37 is gated in M2 (`requirements-coverage.md` line 79), not in M7, as the implementer says.
- **R6.** If the Metric or Imperial setting were ever unset, a record would show a stored metre or kilogram number with the "unit not decided" text (`_entryOf`: `_ => number`). This is the repository of task R, not H, and probably cannot happen after a start (D65 (f)).
- **R7.** D65 (h): R10 ages in a record follow today's cells. This is Thursday's work and unchanged here.
- **R8.** Not checked:
  - list rows on the real repository beyond what `history_real_test` asserts;
  - the TX7 comparison test in `history_list_test` (read, not run);
  - TalkBack on a device;
  - translations by a native reader.
  - My comparison of step texts with the view was by eye, not by script.

### Questions for Arnaud
- **N1 (not needed for the trip):** you validate the Sidewinder later. Should a past checklist that was run while it was still a draft keep the notice "Draft, not validated: do not use it for a dive" when it is opened, or lose it with the unit? Q7 says the notice "stays as long as you have not validated that unit"; Q22 (b) does not say which.

Verdict: merge
