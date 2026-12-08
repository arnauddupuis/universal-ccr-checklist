## Domain check: task P of trip-build wave 2 (timer part and worksheet part)

### 1. What I checked
- **Commit:** 6d29c64 on branch worktree-wf_e836e29a-cad-3. `git rev-parse --short HEAD` printed 6d29c64. `git status --short` was empty at the start and again after my probes.
- **Change:** `git diff 7ea7905 6d29c64`, 17 files. I read `lib/ui/run/parts/{timed_step_part,worksheet_part,part_texts}.dart`, the 58 `timer*`/`worksheet*` keys of `lib/l10n/app_en.arb` (and the same keys in fr, de, es and pl for numbers and units only), and `test/ui/run/parts/{timed_step_part_test,worksheet_part_test,m6_run_row_parts_test}.dart`.
- **Sheets:** `docs/content/sidewinder.md` (R11, R35, R36, R37, R42, R46, W1 C1–C4, Q22, Q28), `docs/content/cell-types.md` (WD1 WP1–WP4, GR1, GR2, GR10, GR11) and `docs/content/app-texts.md` (TX10, TX11, Q9, Q20, Q25).
- **Generated files:** `assets/checklists/{sidewinder,cell-types,app-texts}.json` are present but not committed. I read them; I did not generate them.
- **Sources:** REQUIREMENTS.md (whole), `docs/step-1/templates/sidewinder.md`, `docs/step-7/requirements-reading.md`, plan P30, decisions D44 and D64, the M5/M6 maps and the wave-1 reviews.
- **Items:** 3 timed rows × (number, kind, default, keep going, levels when stopped early) = 15; worksheet: 4 labels, 4 units, 2 fill rows, TX10, TX11 = 12; 58 arb keys; 12 quoted requirements; 3 hand computations. 100 items, all checked.

**All three content sheets are drafts.** Every row, column, rule and text block I used has an empty `- Arnaud:` line, and `docs/content/VALIDATIONS.md` does not exist. So nothing can be "matches (validated sheet)". Arnaud's recorded answers on the sheets (Q28, Q9, Q20, Q25) are quoted as answers, not as a validation.

### 2. Totals
- matches (requirement): 29
- matches (source document only: draft sheet, plan default or Arnaud's answer recorded on a draft sheet): 13
- confirmed as present behaviour, no diving claim (arb labels, kind a): 46
- confirmed by quoteOf against the REQ line: 12
- differs: 0
- no source: 0

Every "source document only" item:
- R37 kind "minimum": GR2 "Kind: minimum", origin ANSWER P30. Plan P30: "On the 3 minute default of the positive check, "keep going" is offered, since it is not a maximum." REQ L252 keeps P1–P31. REQ never says "minimum" for this check.
- R37 "keep going yes": the same P30 and REQ L252. REQ L219 gives the 3 minutes but says nothing about keep going for the Sidewinder.
- R46 "keep going yes": sheet Q28 "When the timer reaches 5 minutes, may the diver let it run on?", Arnaud: "Yes" (draft sheet).
- C1 label "MV", C2 "/ .21", C3 "Actual", C4 "%": printed Protec table, transcription `docs/step-1/templates/sidewinder.md`:20 "| MV | / .21 | Actual | % |".
- C2 unit mV: WP2 "Holds: number, mV" (draft). REQ L114 says only "theoretical value in O2".
- TX10 "Shown": "a small line below the table, in blue (Q9); with every linearity worksheet". Q9: "a) yes with every table whatever the model. … d) in blue."
- TX11 "Shown": "with the result of each linearity worksheet (REQUIREMENTS.md, line 122); … as a small line below the table, in blue, like TX10 (Q20)". Q20: "c) yes."
- TX10 and TX11 wording: "Origin: PROPOSED", following REQ L127 and L122.

### 3. One line per item

**(1) The three timed rows.** The part's tests draw every number from the model's own `TimedRow`, so they fix none of them. I read the values with a probe on the shipped files, `/tmp/claude-1000/s/999080772659/scratchpad/dc-trip-p/probe_test.dart`:
- `R35 60 seconds maximum keepGoingOffered=false rule=null`
- `R37 3 minutes minimum keepGoingOffered=true rule=cell-types.GR2`
- `R46 5 minutes minimum keepGoingOffered=true rule=null`

The fixed numbers are pinned only by the wave-1 test `test/timers/timer_gate_test.dart`.

R35, sheet line 756 "Duration: 60 s, maximum, keep going no":
- 60 s → matches (requirement). REQ L219: "Its timer stops at 60 seconds".
- Kind maximum, "Duration: 60 s, maximum." → matches (requirement). REQ L219: "with no possibility to keep going"; KISS M1: "(Longer is not necessary and will damage the diaphragm.)".
- At the end: "Time reached: 1:00." and "Run again" only, no "Keep going", no "Stop" (code lines 556–575; test "FIELD-41 … a maximum stops by itself") → matches (requirement). REQ L91: "Where a duration is a maximum, the possibility to keep going is not offered."; L219.
- Stopped early → critical (probe2: `R35 held=0:00:59.999 -> critical/timedTestStopped`; `held=0:01:00 -> []`) → matches (requirement). REQ L92: "For the positive and negative checks, if the time defined by the checklist is not reached, it is a critical warning."
- The R36 sentence "(Longer is not necessary…)" is a note row (parent R35), not drawn by this part. REQ L219: "the application shows that sentence". Not checked here; see Remarks.

R37, sheet line 894 "Duration: default, keep going yes":
- 3 min → matches (requirement). REQ L219: "we default to 3 minutes"; L91.
- "This is the default duration." because `generalRule = GR2` (code line 396) → matches (requirement), L219 "we default". **No test asserts this line**: `grep timerDurationDefault test/` finds nothing.
- Kind minimum → matches (source document only), see section 2.
- At the end: "Keep going" offered once the end is recorded, plus "Run again" → matches (source document only), P30.
- Stopped early → critical, including at 1:00 (probe2) → matches (requirement), REQ L92.

R46, sheet line 948 "Duration: 5 min, minimum, keep going yes":
- 5 min → matches (requirement). REQ L93: "it is a full 5 minutes of breathing and monitoring"; KISS S2.10: "for at least 5 minutes".
- Kind minimum → matches (requirement plus printed text), "for at least 5 minutes".
- "Keep going" offered → matches (source document only), Q28 "Yes".
- Stopped early → warning, not critical (probe2: `R46 held=0:03:00 -> warning/timedTestStopped`) → matches (requirement). REQ L92: "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe."
- Timer kept and step never ticked by the part (test "the step is never ticked": only `saveTimer` calls) → matches (requirement), REQ L93 "the step and its timer are kept"; "The step can stay unticked".

**(2) The worksheet W1 / WD1.** Probe output: `COL C1 label MV unit millivolts diver=true`, `C2 "/ .21" millivolts diver=false`, `C3 Actual millivolts`, `C4 % percent`.
- Label C1 "MV" (tested: field label "Cell n, column MV") → source document only, Protec header.
- Label C2 "/ .21" (tested in the line "Column / .21: how it is shown is not decided yet (question …)") → source document only.
- Label C3 "Actual" (shown; no test asserts the text) → source document only.
- Label C4 "%" (tested in the screen-reader label) → source document only.
- Units: C1 and C3 mV → matches (requirement), REQ L113, L115 "millivolts". C4 % → matches (requirement), REQ L121 "shown as a percentage". C2 mV → source document only. The units under the headings ("mV" under MV, "/ .21" and "Actual"; none under "%") are drawn by `worksheet_part.dart`:251 but no test asserts them.
- R11 fills C1 and C2; R42 fills C3 and C4 (test "the shipped list fills W1 at R11 (C1, C2) and at R42 (C3, C4)", LIN-06 tests) → matches (requirement plus sheet). Sheet R11 "Fills: W1 C1, C2", R42 "Fills: W1 C3, C4"; Protec S1.1 "fill in coloumn 1 and 2", S1.12 "Fill coloumn 3 and 4"; REQ L120.
- C2 drawn as a dash, with one line naming Q3 → matches (source document only). WP2 "Shown: ? (Q3)"; D64 (a).
- C4 cut at 2 decimals with a percent sign → matches (requirement), REQ L121, L124.
- TX10 text equals the shipped text, under the table, info style, at R11 and R42 → matches (source document only). The wording comes from REQ L127.
- TX11, same at R11 and R42 → matches (source document only), REQ L122. It is shown at R11, where no result exists yet. Map M6 O7 says "TX11 only where C4 is shown". See Should.

**(3) The arb texts (58 keys, all checked).**
- Every one of the 58 descriptions starts with "Draft, not validated by Arnaud" (asserted by `m6_run_row_parts_test`).
- No text says "safe", "dive", "pass", "fail", "good", "proof" or "scrubber". I grepped the dumped list: no output.
- Kind (b) texts and their sources:
  - `timerDurationMinimum` and `timerDurationMaximum` → REQ L91.
  - `timerDurationDefault` → REQ L91 and L219.
  - `timerStoppedEarly` ("The test was stopped before its duration.") → REQ L92, which itself calls the pre-breathe a timed test.
  - The three `timerReach*` texts → D63 (f). They describe what the phone will do, with no diving content.
  - `worksheetZeroDivisor` → arithmetic, nothing about diving.
- REQ L93 says "The application does not describe the pre-breathe as a test of the scrubber: a pre-breathe cannot reliably detect a missing or failed scrubber". The test FIELD-13 refuses "scrubber", "absorbent", "sorb", "soda" and "co2" in the English of the 58 keys → confirmed.
- Translations, numbers and units only: a script compared the placeholders, numbers and units mV/s/min/% across the five files. It found 0 real differences; 2 hits were false positives (French "s'il" matched "s").

**(4) Requirements named by the tests.** For each, the quoteOf text, the line, the identifier in requirements-reading.md and what the test proves. All quotes are word for word at their line.
- FIELD-09, L91 "the application shows the duration of the test and offers a button to run a timer if the user wants to." (reading.md:148) → duration line and Start button on R35, R37, R46. Confirmed.
- FIELD-41, L91 "Where a duration is a maximum, the possibility to keep going is not offered." (reading.md:150) → R35 has no Keep going. Confirmed. For R37 and R46 the test accepts whatever `keepGoingOffered` says.
- FIELD-45, L92 "The time a test was really held is recorded." (reading.md:154) → start, stop, end and kept-going stop are saved. Confirmed.
- FIELD-42, L92 "the application shows it" (reading.md:151: "shows it, vibrates and plays a sound") → shown in a live region and `showNow` called. This proves only the first part; see Should.
- FIELD-11, L93 "the step and its timer are kept." (reading.md:157) → confirmed.
- FIELD-13, L93 "The application does not describe the pre-breathe as a test of the scrubber" (reading.md:159) → only the part's own texts. Confirmed.
- LIN-06, L120 (reading.md:197) → only C1 takes input at R11, only C3 at R42. Confirmed.
- LIN-07, L121 (reading.md:198) → scale 2, '.' and ',', percent sign. Confirmed.
- LIN-08, L122 "The application presents the result as the linearity of the cell up to 1.0 bar at the surface." (reading.md:199) → TX11 shown. Confirmed.
- LIN-15, L127 (reading.md:208) → TX10 shown. Confirmed.
- LIN-09, L123 "The cells are entered in the order of the dive computer." (reading.md:200) → the lines keep the view's order. The test assumes that position order is the computer's order. Confirmed for what the part does.
- Unnamed quote, L124 "I wouldn't dive with a number below 75%: it is a critical warning." → the critical judgement reaches the C3 field of line 3. Confirmed.
- Unnamed quote, L98 "No one checks if you wrongfully tick a box …" → confirmed.

**(5) Linearity on the invented readings.** REQ L114: "Divide that number by 0.21. This gives the theoretical value in O2." L116: "Divide the actual millivolts by the theoretical value." L121: "shown as a percentage with 2 decimals". L124: "That value is cut, not rounded". So C4 = C3 / (C1 / 0.21) × 100, cut at 2 decimals.
- Cell 1: 46.1 × 0.21 / 10.5 = 9.681 / 10.5 = 0.922 → **92.20%**. Probe: `ShownNumber:92.20`. Matches.
- Cell 2: 49.73 × 0.21 / 11.2 = 10.4433 / 11.2 = 0.9324375 → **93.24%** (cut). Probe: `93.24`. Matches.
- Cell 3: 30.4 × 0.21 / 12.1 = 6.384 / 12.1 = 0.527603… → **52.76%**. Probe: `52.76`. Matches.
- 52.76 < 75, so critical (REQ L124). The test's expectation `critical == [3]` agrees with the hand computation.
- The part tests themselves read these numbers from the view and fix none. The rule is fixed in `test/worksheet/confirmed_readings_test.dart` (LIN-07; the 74.996 example at line 709).

### Must be corrected
None.

### Should be corrected
1. **The "default" line of R37 has no test.** "This is the default duration." on R37 (`timed_step_part.dart`:396–397) is never asserted. Add one assertion on R37, and one that R35 and R46 do not show it.
2. **The part tests fix no number of their own.** Duration, kind and keep going are all read from the model's `TimedRow`. If the generated file changed (for example R37 to 90 s with no keep going), every part test would still pass. Only `test/timers/timer_gate_test.dart` holds the numbers. Assert in the part test the words a diver reads for each row: "Duration: 60 s, maximum." / "Duration: 3 min, minimum." / "Duration: 5 min, minimum.", Keep going present on R37 and R46. Each expected value should be quoted from its sheet line or REQ L219 / L93.
3. **FIELD-42 is counted as proven although only its first part is.** `python3 -I -B tools/gate.py M6` (exit 1; prints "M6 FIELD-42: 1 test file(s)", "M6: 11 requirements, 2 not proven") counts it, yet "vibrates and plays a sound" is not proven (task A). This is the same issue wave-1-review-t.md item 2 raised for FIELD-09. Whoever reviews the M6 gate must check it by hand.
4. **TX11 is shown at R11, where no result exists.** Its "Shown" line says "with the result of each linearity worksheet", and map M6 O7 says "TX11 only where C4 is shown". At R11 the sentence "This result is the linearity…" points to an empty C4. This is presentation, not diving content: the main session should decide.

### Remarks
- **Shared with G:** REQ L219 says "the application shows that sentence" for R35. R36 is a note row and the run screen (G) must draw it with R35. This part does not.
- The column units under the headings and the label "Actual" are drawn but not asserted by a test.
- `worksheetNoCell` says "nothing can be entered" for a position with no cell at the checklist date. REQ L170 (CHK-32) says the value is recorded and cells are created on demand. map-m5.md:40 marks CHK-32 LATER (question R2) and the trip plan (verdict 3) refuses the start in that case, so this is present behaviour only. Revisit when CHK-32 is built.
- `timerStoppedEarly` calls the pre-breathe "the test". REQ L92 does too ("A timed test … this includes the pre-breathe"), and it does not say "test of the scrubber", so it meets L93.
- The implementer's "Changes needed" 1 and 2 (the C4 level marker, and `held == length` read as keeping going) state no diving fact. I did not check them as engineering.

### Commands
- `python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md` → exit 0, info lines only (check 12 M7–M10; check 17 Q9).
- The same for cell-types.md → exit 0. For app-texts.md → exit 0, check 17 infos only.
- Logs: `/tmp/claude-1000/s/999080772659/scratchpad/dc-trip-p/check-*.log`.
- `flutter test /tmp/claude-1000/s/999080772659/scratchpad/dc-trip-p/probe_test.dart` → "All tests passed!" (output quoted above).
- `flutter test /tmp/claude-1000/s/999080772659/scratchpad/dc-trip-p/probe2_test.dart` → judgement levels quoted above, "All tests passed!".
- `python3 -I -B tools/gate.py M6` → exit 1 (2 not proven: FIELD-43, FIELD-44), quoted above.
- The arb dump `/tmp/claude-1000/s/999080772659/scratchpad/dc-trip-p/arb_en.txt` and the five-language comparison were inline `python3 -I` scripts (results above).
- No script is missing for this scope. I did not run tools/check.sh, as instructed.

### Not checked
- The wording of the fr, de, es and pl translations (only their numbers and units).
- The fingerprints of the sheets: the sheets are drafts either way.
- The screen cases (`run_parts_cases.dart`) beyond their invented readings.
- Accessibility, and anything not about diving content in the engineering.
- Tasks A, G, C and H.
- Whether the run screen draws R36 with R35.

### Questions for Arnaud
None.

**Verdict: merge.**
