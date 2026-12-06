## Verdict

The sheet can go to the implementer. Nothing must be corrected on the sheet. One companion file must be regenerated in the same commit, or `tools/check.sh` fails: see F1 under "For the implementer".

## 1. What I checked

- **Checkout:** `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/draft-celltypes`, HEAD `974f0f259f167c415016a5e6c2928a232db45e90`.
  - The only change is the uncommitted ` M docs/content/cell-types.md`, which `git status --porcelain` shows the same before and after my work.
  - `git diff`: 25 lines added and 1 changed, which are line 6 and lines 221 to 243 of `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/draft-celltypes/docs/content/cell-types.md`.
- **Sources read:**
  - REQUIREMENTS.md of the checkout, whole.
  - FORMAT.md, whole.
  - The sheet, whole.
  - `docs/step-7/chat-2026-12-06-m3-rules.md`.
  - `docs/step-7/questions-for-arnaud.md`: J1, J2 and J4, lines 236 to 262.
  - `docs/step-7/rules.md`: 2.5, 2.7, line 378, and O5, O7 and O10.
  - `docs/step-5/plan.md`: gate 2.
  - `docs/step-7/checklist-format.md`: General rules.
  - `lib/rules/general_rules.dart` and `lib/core/numbers`.
- **State of the sheet:** it is a draft, not sealed.
  - It has no `## Validation` part.
  - `docs/content/VALIDATIONS.md` does not exist.
  - Every `Arnaud:` line is empty and there is no `History:` line, so there is no `ok` to compare with git history.
  - Every status below therefore rests on REQUIREMENTS.md, not on a validated sheet.
- **Items:** 13 in all, each checked: the head line, and `What`, `Value` and `Origin` of GR10 to GR13.

## 2. Totals

- matches (requirement): 13
- says more: 0
- says less: 0
- wrong / differs: 0
- no source: 0
- matches (source document only): 0

## 3. One line per item

All REQ quotes were found with `grep -F`, once each, in REQUIREMENTS.md of the checkout.

| Sheet line | Value on the sheet | Status | Source |
|---|---|---|---|
| 6 | `Last numbers: CT2 LV9 WD1 WP4 GR13 Q4` | matches (form) | FORMAT.md, "Identifiers": a new block takes the next number. GR10 to GR13 follow GR9. `check` exits 0, and check 7 covers this line. |
| 222 | GR10 What: "level of a timed test stopped before its duration, the pre-breathe included" | matches (requirement). Not more: no never-started timer, no other test. Not less: the pre-breathe is in. | REQ L92: "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe." Overlap with GR11: see F3. |
| 223 | GR10 Value: `warning` | matches (requirement) | REQ L92: "...is a warning..." |
| 224 | GR10 Origin, REQ quote | matches. Found once, at L92. | REQUIREMENTS.md L92 |
| 228 | GR11 What: "level of a positive check or a negative check whose time defined by the checklist is not reached" | matches (requirement). Not less: both checks are named. Not more: no other test. | REQ L92: "For the positive and negative checks, if the time defined by the checklist is not reached, it is a critical warning." Arnaud, J1 (b), questions-for-arnaud.md L244: "No, for positive and negative checks if the time defined by the checklist is not reached it's critical." The reading that a timer never started raises nothing is only the main session's note (L246, "not his words"). Neither the sheet line nor the sentence says it. See F4. |
| 229 | GR11 Value: `critical` | matches (requirement) | REQ L92: "...it is a critical warning." |
| 230 | GR11 Origin, REQ quote | matches. Found once, at L92. | REQUIREMENTS.md L92 |
| 234 | GR12 What: "level of the warning that a cell has no installation date" | matches (requirement). Every kind of cell, as the sentence says "A cell". Not more, not less. | REQ L135: "A cell without an installation date gets a warning that says so." |
| 235 | GR12 Value: `info` | matches (requirement) | REQ L135: "It is an info (blue)" |
| 236 | GR12 Origin, REQ quote | matches. Found once, at L135. | REQUIREMENTS.md L135 |
| 240 | GR13 What: "level of the warning when a solid state sensor reads 0 mV in air" | matches (requirement). The line names only the solid state sensor, exactly 0 mV, and air. It names no galvanic cell, no oxygen reading and no negative reading. | REQ L151: "When a solid state sensor reads 0 mV in air, it is a critical warning: ..." Arnaud's refusal of a wider sentence: chat-2026-12-06-m3-rules.md, "S2. No, I answered your question only and my answer only applies to solid state sensor." |
| 241 | GR13 Value: `critical` | matches (requirement) | REQ L151: "...it is a critical warning" |
| 242 | GR13 Origin, REQ quote | matches. Found once, at L151. | REQUIREMENTS.md L151 |

### Item 2: what GR13 judges for each case

The written line is a level only. In the generated file it is `{"id":"cell-types.GR13","value":{"level":"critical"}}`. The conditions "solid state", "0 mV" and "in air" are only in `what`, which no code reads.

The rules do not read GR10 to GR13 yet:
- `lib/rules/general_rules.dart` names only GR4 to GR9.
- The test log for each of the four says: "no probe for cell-types.GR13: write one, or say which milestone reads it in _readByNoRule".

So I ran no probe of the engine against it. What each case gets today, and what the line asks:

| Case | What the line asks | What the code does today |
|---|---|---|
| Solid state sensor at 0 mV in air | critical | "not judged", `zeroDivisor` (rules.md O10, R8.6), never recorded |
| Solid state at 0.01 mV in air | nothing: 0.01 is not 0 | nothing |
| Negative reading | nothing: the sentence does not name it | see below |
| Galvanic cell at 0 mV in air | nothing from GR13 | LV5, "critical when below 9 mV" |
| Solid state at 0 mV in oxygen | nothing: not named | linearity not judged |

On negative readings:
- `parseTypedDecimal` accepts a sign only with `allowNegative: true`. `grep` finds no caller in `lib/`; the only calls are in tests.
- rules.md L378: "A negative number (the typed parser accepts a sign): compared as it is."
- checklist-format.md L45: the numbers of a file have "no sign". This applies to the files only, not to what a diver types.

On the form "at or below 0 mV", which the drafter rejected: I agree with rejecting it.
- It would also judge negative readings, which the sentence does not name.
- It would be a millivolt level of the solid state type. REQ L151 gives that type no such level ("my own millivolt levels for galvanic cells ... do not apply to a solid state sensor").
- The test CELL-30 in `test/rules/shipped_levels_test.dart` L442 asserts that no millivolt level names the solid state type.

### Item 3: nothing else changed

- `git diff` touches only line 6 and adds lines 221 to 244.
- No existing level, rule, question, `Arnaud:` or `History:` line changed.
- I generated the files from the draft sheet and from `git show HEAD:docs/content/*.md`:
  - `app-texts.json` and `sidewinder.json` are byte-identical (`cmp`).
  - `diff` of `cell-types.json`, after `json.tool`, shows only the four added `generalRules` entries GR10 to GR13, each with its value and its one `requirements` source.

## 4. Scripts: command, output, exit code

All commands were run from the checkout, except the tests (see the last bullet). `$S` is `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/j-sheet-check`.

- **Quotes:** `grep -nF` and `grep -cF` of each quote in REQUIREMENTS.md: L92 (count 1), L92 (1), L135 (1), L151 (1).
- **`python3 -I -B tools/content/sheet.py check docs/content/cell-types.md`:** no output, exit 0.
- **`... check docs/content/sidewinder.md`:** exit 0. It printed 10 `info: check 12` lines for M1 to M10, all `source_id kiss-manual-r5`, with locators PDF pages 24, 24, 65, 67, 1, 27, 33, 27, 24 and 68.
- **`... check docs/content/app-texts.md`:** exit 0. It printed 5 `info: check 17` lines, for Q2, Q3, Q4, Q11 and Q14: an answered question quotes a sentence no longer in REQUIREMENTS.md.
  - My Bash call returned exit code 2 overall. That came from the trailing `ls assets/checklists`, which does not exist in a new checkout; each `check` exited 0.
- **`python3 -I -B tools/content/generate.py folder docs/content $S/gen-draft`:** exit 0. The same from `$S/committed-content` into `$S/gen-committed`: exit 0. Diff as in item 3.
- **`python3 -I -B tools/content/sheet.py view docs/content/cell-types.md $S/cell-types.view.md`**, then `diff` with the committed `docs/step-7/views/cell-types.view.md`: exit 1. The draft view adds the rows GR10 to GR13 after line 50, so the committed reading copy is stale (F1).
- **Tests:** run in a copy, `$S/copy`, made with `rsync` and without `.git`.
  - Setup: `generate.py folder docs/content assets/checklists`, `flutter pub get --enforce-lockfile`, `dart run build_runner build`, `drift_dev schema generate`, `flutter gen-l10n`.
  - **`flutter test test/rules test/data/format`:** exit 1, "+870 -5: Some tests failed." Log: `$S/test.log`.
  - **The same with the committed `cell-types.md`:** exit 0, "+871: All tests passed!" Log: `$S/test-baseline.log`. The draft run has 875 tests; the 4 extra are the per-rule probes for GR10 to GR13.
  - **`python3 -I -B -m unittest discover -s tools/content/tests`** (TMPDIR under `$S`): "Ran 385 tests ... OK", exit 0. This includes `test_real_sheet_numbers`.
  - **`python3 -I -B tools/lint/no_numeric_literals.py lib/rules`:** exit 0.
- No script was missing.

### Tests that fail with this sheet (item 5)

These are not faults of the sheet; they are the next implementer's work.

1. `test/rules/data_drives_warning_test.dart`, "each general rule of the shipped file cell-types.GR10: the judgement moves with it": "no probe for cell-types.GR10: write one, or say which milestone reads it in _readByNoRule" (line 919).
2. The same test for GR11, with the same message.
3. The same test for GR12, with the same message.
4. The same test for GR13, with the same message.
5. `test/rules/shipped_levels_test.dart`, "each level, each part of the worksheet definition and each general rule of the shipped file is claimed by exactly one group above" (line 821):
   - Expected GR1 to GR13 unordered, got GR1 to GR9.
   - "Which: has too few elements (9 < 13)".

## Must be corrected on the sheet

(none)

## For the implementer

These are engineering points under D20, each with the correction I recommend.

- **F1. The reading copy is stale.** `docs/step-7/views/cell-types.view.md` does not match the draft sheet, and `tools/check.sh` (step "content sheets", `same_after ... view`) fails with "stale reading copy".
  - Correction: regenerate it with `python3 -I -B tools/content/sheet.py view docs/content/cell-types.md docs/step-7/views/cell-types.view.md`, in the same commit as the sheet.
  - The drafter's report ("only the sheet changed") did not cover this file.
- **F2. Make the five failing tests pass by reading the rules, not by skipping them.**
  - Name GR10 to GR13 in `lib/rules/general_rules.dart`, each with its REQ sentence.
  - Add them to the table of rules.md 2.5.
  - Add a probe for each in `data_drives_warning_test.dart`.
  - Add a group that claims each one in `shipped_levels_test.dart`, tying each identifier to its sentence: L92 for GR10 and GR11, L135 for GR12, L151 for GR13.
  - Close O5, O7 and O10 of rules.md with them.
- **F3. GR10 and GR11 overlap.** A positive or negative check stopped early is also "a timed test stopped before its duration".
  - Arnaud, J1 (b): "No, for positive and negative checks if the time defined by the checklist is not reached it's critical."
  - Recommended: for the roles `positive check` and `negative check`, apply GR11 in place of GR10, so that one entry is recorded, not two.
  - Optional tightening of the sheet, not required: GR10 What "..., the pre-breathe included; the positive and negative checks follow GR11". Its source is J1 (b), questions-for-arnaud.md L244.
- **F4. GR11 covers a maximum, not only a minimum.**
  - J1 (b) is a negative check stopped at 40 of its 60 s maximum.
  - rules.md R11 and 2.4 only know `heldBelowMinimum` against a minimum.
  - Recommended: compare the time held with the resolved duration of the role, whatever its kind, `default` included (GR1 and GR2), as the main session's note at L246 reads "the time defined by the checklist".
  - A test with no time held raises nothing. That rests on the main session's note (L246) and on REQ L91 "offers a button to run a timer if the user wants to". It is not Arnaud's words.
- **F5. GR13 must be implemented strictly.**
  - Only for a cell whose type is of kind `solidState`, and only for the reading in air.
  - Equality to zero by value: `ExactDecimal.isZero`, so "0", "0.0" and "-0" are all zero, and no numeric literal is needed for the lint.
  - Nothing for 0.01, nothing for a negative reading, nothing for a galvanic cell (LV3 to LV5 stay), nothing for oxygen.
  - The `zeroDivisor` "not judged" of the linearity stays as it is.
  - A cell whose type is undecided gets the question of its type, as R7.34 does, never GR13 by default.
- **F6. GR13 does not fit FORMAT.md's definition of a general rule.** FORMAT.md, "General rules": "One block per value ... that belongs to no unit and to no cell type"; GR13 names the solid state sensor.
  - Recommended: keep GR13 as a general rule, and have the main session amend that FORMAT.md sentence.
  - Reason: a Level block "critical when at or below 0 mV" on CT2 would be editable by the user, would judge negative readings, and would contradict REQ L151 and test CELL-30. The condition, a reading of zero, is the definition of the event, as "a failed step" is for GR8 and GR9. Only its level is a domain value, and that lives in the file, as gate 2 asks.
- **F7. Let the millivolt fields refuse a sign when M6 builds them.** Call `parseTypedDecimal` with `allowNegative: false` for the cell millivolt types. The negative-reading case of GR13 then cannot happen, and the question below falls away. If M6 chooses otherwise, the question below must be asked.

## 5. What I did not check

- `tools/check.sh` as a whole: analysis, format, coverage, the database steps beyond code generation, translations, and gates.
- The test suite outside `test/rules` and `test/data/format`.
- No device run.
- I ran no probe of the engine with GR13, because no code reads it yet.
- `assets/checklists/` is absent from the checkout. I did not generate it there, only in the scratch folder and in the copy.

## 6. Questions for Arnaud

Only if F7 is not followed, that is, if a millivolt field accepts a minus sign. It does not block the sheet, and should be batched with the next content questions.

- REQUIREMENTS.md L151 says: "When a solid state sensor reads 0 mV in air, it is a critical warning". If the diver types a reading below 0 mV in air for a solid state sensor, what level does it get, if any? No file answers this, and nothing on the sheet reaches it.
