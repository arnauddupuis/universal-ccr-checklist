## Review of M2, wave 1, format task, through the lens "what the format can say"

### 1. What I reviewed
- Commit 06729ca, on branch worktree-wf_99638254-8b2-2: two commits on top of 411b95f.
- Checkout: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m2w1-fmt-c (detached).
- What I read whole:
  - REQUIREMENTS.md
  - docs/content/FORMAT.md, docs/content/sidewinder.md (49 rows) and docs/content/app-texts.md (19 texts)
  - docs/step-7/checklist-format.md, docs/step-7/decisions.md, the brief in tools/workflows/m2-data-layer-wave-1.js
  - the plan: "Technical choices", "Data model", "Milestones", "Three gates", "Upgrades", "Proposed defaults", "Open", "What the answers changed"
  - requirements-coverage.md, section M2; requirements-trace.md, section 4
  - test/data/format/real_cases_test.dart and fixtures.dart
  - the relevant parts of lib/data/format (format_model.dart up to line 520, model_decoder.dart up to line 260, format_reader.dart sources and decimals)
  - the author's report (I could read it; I trusted none of its claims).

### 2. Checks
- `tools/check.sh`: not run, because another reviewer runs it.
- `flutter pub get`: done; `git status --short` was empty before and after.
- `set -o pipefail; flutter test test/data/format/`: ends with "+177: All tests passed!", exit 0. (An earlier run printed `exit=$?` after `| tail`, which was tail's exit code; this rerun with pipefail is the valid one.)
- `python3 -I tools/gate.py M2`: "M2: 16 requirements, 9 not proven".
  - Named by this task's tests: MOD-03, MOD-04, MOD-05, FIELD-01, FIELD-02, FIELD-03, FIELD-08.
  - Not proven: PLAT-07, DATA-04, DATA-05, MOD-01a, MOD-01b, MOD-02a, MOD-02b, CELL-21, CHK-37.
- Throwaway probes, each run with `dart --packages=<checkout>/.dart_tool/package_config.json run`: /tmp/claude-1000/review-fmt-c/probe.dart, probe2.dart and probe3.dart. Nothing was written in the checkout.
- `git status --short` at the end: empty.
- Device: nothing of this task needs one. The timing of durable saving belongs to the database task, second wave.

### 3. Findings
Each finding says whether I proved it by running something or by reading.

#### Must be corrected before the merge

**M1. A shipped file without `sheet` loads as not a draft, so the draft notice fails open.** Proven by running.
- Where: lib/data/format/format_model.dart:457 (`bool get isDraft => sheet?.state == SheetState.draft;`) and model_decoder.dart:79-91 (`sheet` is optional, even for `ChecklistOrigin.shipped`).
- Probe P1: `sealedModelJson()` with `sheet` removed, origin shipped, prints `accepted; isDraft=false sheet=null notices=[]`.
- The same holds for an application texts file: a marker-free file without `sheet` prints `errors=0 isDraft=false`.
- REQUIREMENTS.md: "On a unit that I have not validated yet, the application shows a visible notice". A file that does not prove it is sealed must never count as validated.
- Correction:
  - The decoder refuses a shipped model file, a cell types file or an application texts file that has no `sheet`.
  - Replace the negative test by a positive one (`isValidated => sheet?.state == sealed`), so that the application shows TX8 unless the file is sealed.
  - Add a test of each case.

**M2. The format has no source "edited by the user", which the plan gives to a limit.** Proven by running.
- The plan, "Data model", Limit: "its source: printed on the form, the manufacturer's manual, Arnaud, or edited by the user".
- `SourceKind` (format_model.dart:271-290) has printed, manual, requirements, arnaud and proposed only.
- Probe P6: `"kind": "user"` gives `notAllowedWord … Write one of: "printed", "manual", "requirements", "arnaud", "proposed"` and then `missingSource`.
- Consequence for a shipped checklist that the user altered (plan, A20):
  - Read as `shipped`, a limit the user added or changed needs a source, and none fits.
  - Read as `created`, every source is dropped, also on the limits the user left unchanged (probe P4: `ignoredSources`, `sources []`).
  - An editor that keeps the old `printed` source on a changed number would record a warning that says the form printed that number.
- The author's report says this is "a mark of the database". The specification does not say so, and the database stores the definition as JSON text.
- Correction:
  - Add a source kind `user`, allowed in any origin.
  - Keep the sources of a `created` file.
  - In checklist-format.md, say for each checklist origin what a recorded warning gives as the origin of its limit.

**M3. The "hard rows" test claims a structure that it does not keep.** Proven by reading.
- Where: test/data/format/real_cases_test.dart:2-6, 175-208, and checklist-format.md:459 ("with their structure").
- The test's R40 carries a rule whose `first` is `und('cases.Q35')`. The real R40 (sidewinder.md:755-775) has no `Rule`, and Q35 is in `Removed` (sidewinder.md:6).
- The test's WP5 has `filled` undecided. The sample sheet has `Filled: by the application` (tools/content/tests/fixtures/cell-types.md:106).
- R37 is missing from "the hardest rows". It is the one `Duration: default` of the real sheet, on a step with role, undecided values and two printed limits whose decisions wait. My probe 3 shows that it decodes, so only the test is missing.
- Correction:
  - Remove the invented rule from R40, or move it to fixtures.dart.
  - Give WP5 the `filled` of the sample sheet.
  - Add R37.
  - Make the comments and the specification say exactly what was changed.

**M4. A real limit of a rebreather sits in lib/.** Proven by grep.
- Where: lib/data/format/format_reader.dart:285 and :294, in two error messages: `such as "1.25"`.
- That is the Protec printed limit of the Sidewinder battery (sidewinder.md:465 and 474-476, `Printed limit: PROTEC S1.2 "(>1.25V)"`). The brief says no domain value in the code (gate 2).
- Correction: use a number that is no limit of any sheet. Line 305 already uses "0.3", "7" and "12.75".

**M5. FORMAT.md lets `Holds` be a `choice` or a battery, and the format can carry neither; the specification is silent.** Proven by reading.
- FORMAT.md, "Tables of keys": `HOLDS = TYPE or linearity, …`, and `TYPE` includes `choice` and `battery B<n>`.
- `PartType` (format_model.dart:335-357) and checklist-format.md:291 have number, text, date, the two millivolt types and linearity only.
- The table "Sheet key, where it goes" maps `Holds` without that exception, and "What a sheet can say and the format cannot yet" does not list it. The brief asked that list to be complete.
- Correction: list it under "cannot yet", or narrow `HOLDS` in FORMAT.md, which is the main session's file.

**M6. The MOD-03 test does not prove "several checklists".** Proven by reading.
- Where: format_decoder_test.dart:233-242 on `fullModelJson()`.
- L1 is a checklist, L2 is a reminder, and the kind of L3 is undecided (fixtures.dart:607-651). Only one list of kind checklist is proven.
- Correction: give the fixture a second list of kind `checklist`.

**M7. The MOD-05 test presents an open point as decided.** Proven by reading.
- Where: format_decoder_test.dart:254-261. Its title adds, outside the quote: "carried by the numbers of cells a model allows and by its hardware options".
- checklist-format.md:619 itself leaves this open ("decided on the rEvo sheet"), and REQUIREMENTS.md, "Open points", item 1, keeps the rEvo variations open.
- The format also cannot say "3 minimum for a mCCR, 4 minimum for a hCCR" (REQUIREMENTS.md, "Pre-configured checklists") inside one model file: `cellsAllowed` is not tied to an option.
- Correction: name the test "as far as the format carries it", and claim only what it proves.

#### Should be corrected, can be in the second wave

**S1. A draft file presents as decided the rows whose open question is not in a value.** Proven by reading checklist-format.md:540, 559 and 565-566.
- `Questions`, `Source: ? (Qn)`, `Place: ? (Qn)` and `Kept: ? (Qn)` are not carried, so no marker reaches the file.
- Rows of the Sidewinder sheet with such a question:
  - whether the row exists at all: R7 (Q5), R39 (Q25)
  - merge or place: R11 (Q12, Q31), R20 (Q16), R33 (Q20, Q36), R35 (Q21), R37 (Q23, Q24), R42 (Q24, Q26, Q31), R43 (Q26), R44 (Q37), R38 (Q23)
  - one value for two rows, or meaning: R4 and R9 (Q6), R6 (Q8), R10 (Q11), R12 (Q13), R18 (Q15), R22 (Q10, which is in `Questions`)
  - wording: R40 and R41 (Q9, Q24, Q38), R45 to R47 (Q38)
  - list and section: L1 (Q30, Q40), S1 (Q3)
- The source items N1 and N2 (Q4), N3 and N7 (Q32), N4 to N6 (Q39) are absent from the file.
- The brief asked for a marker "so that the application can show the row as not decided".
- Correction: an optional `questions: ["<m>.Q<n>"]` on the model, a list, a section or a row, allowed in drafts only. The generator fills it from `Questions` and from the `? (Qn)` of `Source` and `Place`.

**S2. No depth unit that follows the Metric or Imperial setting.** Proven by reading.
- REQUIREMENTS.md: "the Imperial setting only changes depths to feet". `FormatUnit` (format_model.dart:205-236) has no depth unit, and neither has FORMAT.md. Sidewinder Q9 says so for V1 and V4.
- checklist-format.md, "What version 1 leaves open", does not mention it. This is trace gap G31.
- Correction: list it now, and add the unit together with FORMAT.md.

**S3. An import drops a `draft` state as it drops a `sealed` one.** Proven by running (probe P3).
- checklist-format.md:94 makes a feature of it: "can never pass for a validated sheet, nor for a draft".
- Dropping `sealed` is the safe side. Dropping `draft` removes the notice "Draft, not validated: do not use it for a dive" from a shared copy of unvalidated content.
- The notice `ignoredSheet` does not say which state was dropped.
- Correction: keep in the result whether the dropped sheet was a draft, and decide in M8 that such an import keeps a notice.

**S4. Nothing checks the fingerprint yet, and nothing enforces a release of sealed files only.** Proven by running (probe P2: any `sha256:fff…` is accepted).
- checklist-format.md:85 hands the check to `tools/check.sh` "also the next wave". Today the check is missing.
- No check is specified for "A public release is built only from sealed files".
- No check compares the `version` of each list with the `L<n>=` versions of the VALIDATIONS.md line.
- Correction: specify these three checks, and build them in the generator wave.

**S5. No key of a sheet feeds `maxDecimals`.** Proven by reading FORMAT.md.
- So the generator can never write it, and every shipped value falls back on D21. The specification does not say so.
- Correction: say it, or add a key to FORMAT.md.

**S6. An imported file keeps whatever makes it look like a manufacturer's checklist.** Proven by running (probes P3 and 3).
- An imported file keeps `sources[].document` and `revision`, `madeFrom`, the list `version` and the `printed` words of a limit, for example `(invented printed)` kept with `sources []`.
- So its "About" tab and its printed words can name a manufacturer's document and its printed limit, under the mark "imported".
- Answer to item 5 of the task: under the present specification, the origin of a limit of an imported file is recorded only as the checklist origin "imported" (checklist-format.md:95). The plan asks: "Every recorded warning keeps its origin: the limit that was applied and where it came from".
- Correction: say that the database stores the checklist origin with each recorded warning; see M2 for the source kind.

**S7. Two things that neither FORMAT.md nor the format can say are not listed.**
- A number of cells that depends on an option (rEvo mCCR or hCCR).
- A hardware condition on two options at once.
- Correction: add both to "What version 1 leaves open". That the rEvo needs them is decided on the rEvo sheet.

#### Remarks
- **The coverage table of the specification (item 1 of the task).** I walked every table of keys of FORMAT.md, and the constructs outside the tables:
  - Constructs checked: `{V7.2}` and `{C1.2}`, a text of several cells as a list, `none printed`, the `Hardware` sub-line, `, for <role>`, a row of undecided kind, a word that covers `side` and `numberRaises`, a `? (Qn)` in place of `more than`, `Limit: WP4`, `divided by <number>`, a general rule `Value: LEVEL`, a placeholder `{name}`.
  - Every key and construct is placed in the file or named as not carried, except the `choice` and battery types of `Holds` (M5).
  - The origins of `Duration: none` and of `Value: none` are lost. They fall under item 1 of "cannot yet" in spirit, but not by its words.
- **The quotes of FIELD-01 and FIELD-03.**
  - FIELD-01 joins the bullets of lines 74-78; it is not a character-for-character quote. The comment says so.
  - FIELD-03 quotes an exact sub-string of line 84, which is cut before ": a checklist cannot be completed…".
  - FIELD-02, FIELD-08, MOD-03, MOD-04 and MOD-05 quote exact sub-strings.
- **The Sidewinder rows, row by row.** Every kind of content of the 49 rows has a place, apart from S1 and S2.
  - My probe 3 proved that R6 (a number with unit `null`), R45 (no values, with a printed limit whose decision waits), R37, and three blanks with `cellsAllowed [3,4]` decode. The probe also shows that a fifth cell is refused.
  - The application texts: none of the 19 has a placeholder, and every key has its place.
- **The FX CCR tables can be written** as a `printedTable`. The printed "8.5 - 13" becomes a `content` text plus limits on the "Measured in AIR" column, the ±2 mV and ±0.05 become rule tolerances between columns, and TX10 and TX11 go through `shows`. I read this from fx-ccr.md:93-118 and did not run it.
- **Invented values.** I grepped the fixtures and tests for 1.25, 0.21, 60, 75, 35, 9.5, 1.4, 3.4 and 2.6: none was found there. The only real value is M4.
- **D21.** No default lives in lib/data/format. `maxDecimals` is optional; the decoder reads it only on number, millivolt and battery values and on `holds`. The JSON Schema has no `default` and no `maximum` on it: it is an integer, minimum 0, at lines 933 and 1665.
- **A pointer for the other reviewer.** A full model file without `sheet` reports one error only (`$.model.options[1].name.undecided`), while it has many markers: the decoder stops after the head of the model.
- **The M2 gate.** docs/step-7/gates.md, row M2, names `test/data/format_test.dart`; the tests are in `test/data/format/`. The author reported it; it is for the second wave.

### 4. Requirements without a test, and gaps of the trace
- Not proven for M2 today: PLAT-07, DATA-04, DATA-05, MOD-01a, MOD-01b, MOD-02a, MOD-02b, CELL-21, CHK-37.
  - All but DATA-04 belong to the database task or to the second wave.
  - DATA-04 was given to neither task of this wave.
- Named but not proven as named: MOD-03 (M6) and MOD-05 (M7).
- Gaps of requirements-trace.md, section 4, that touch the format:
  - G18 (what a rEvo variation is) and G19 (hardware options): open until the rEvo sheet.
  - G30 (limits that are not a range): the format cannot say a level raised by a choice; it is listed.
  - G31 (Imperial): REQUIREMENTS.md answers it, but the format has no depth unit (S2).
  - G33 (decimals): D21.
  - G34 (the format, and what "validated" means for an import): P25 and M8.
  - G17, G24 and G25 are answered by the plan.

### 5. What I did not review
- The decoder against malformed files, the malformed fixtures and the schema validator (the other reviewer's lens).
- format_encoder.dart, format_parts.dart and json_duplicate_keys.dart in detail, format_model.dart after line 520, and the JSON Schema beyond `maxDecimals`.
- The database task.
- `tools/check.sh` itself.

### 6. Questions for Arnaud
None.
