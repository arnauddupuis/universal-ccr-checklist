## What changed

I added four general rules to `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/draft-celltypes/docs/content/cell-types.md`. All three sheets pass `check`, the generated cell types file holds the four lines, and only the sheet changed.

- I inserted the four new blocks after GR9, before `## Questions for Arnaud`.
- The head line now reads `- Last numbers: CT2 LV9 WD1 WP4 GR13 Q4` (it was `GR9`).
- `Version` stays 1 because the sheet is not sealed.
- No existing rule, level, question, `Arnaud:` or `History:` line changed. I added no question.
- Each block follows the form of GR5, GR7, GR8 and GR9: `What`, `Value`, one `REQ` origin, and an empty `Arnaud:` line.
- A script extracted each quote from REQUIREMENTS.md of the checkout (lines 92, 135 and 151), and checked that each one is found word for word in a single line. All four were found.

The four blocks as written:

```
### General rule GR10
- What: level of a timed test stopped before its duration, the pre-breathe included
- Value: warning
  - Origin: REQ "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe."
- Arnaud:

### General rule GR11
- What: level of a positive check or a negative check whose time defined by the checklist is not reached
- Value: critical
  - Origin: REQ "For the positive and negative checks, if the time defined by the checklist is not reached, it is a critical warning."
- Arnaud:

### General rule GR12
- What: level of the warning that a cell has no installation date
- Value: info
  - Origin: REQ "A cell without an installation date gets a warning that says so. It is an info (blue): if the cell is too old, the linearity check will show it."
- Arnaud:

### General rule GR13
- What: level of the warning when a solid state sensor reads 0 mV in air
- Value: critical
  - Origin: REQ "When a solid state sensor reads 0 mV in air, it is a critical warning: the potential causes are multiple (lack of power, faulty wiring, sensor failure, reversed polarity, etc.) but are all life threatening."
- Arnaud:
```

No row is copied from a manufacturer's document, so no text differs from a source. The `What` lines are plain-words descriptions that the diver does not read.

## Line 4: written as a general rule (GR13), not as a level

FORMAT.md's limit grammar has only four words: `below`, `at or below`, `above` and `at or above`. None of them means "exactly 0".

- **`critical when below 0 mV`** would not fire on a reading of 0, so it fails his sentence.
- **`critical when at or below 0 mV`** is the closest level. It would judge:
  - a reading of 0: critical (what he said);
  - a reading above 0: nothing;
  - a reading below 0: critical. His sentence does not name this case.
- **Can a typed number be negative?** The code does not rule it out. Whether a minus sign is accepted is decided by whoever calls the parser:
  - `lib/core/numbers/typed_decimal_parser.dart`, its documentation: "A leading `-` is accepted only when [allowNegative] is true." The argument is declared `required bool allowNegative,`.
  - Its refusal branch: `if (negative && !allowNegative) { return const TypedDecimalResult.refused(TypedDecimalRefusal.negativeNotAllowed); }`
  - `grep -rn "allowNegative\|parseTypedDecimal" --include=*.dart .` finds no caller in `lib/` outside the parser file. The only call is in `test/core/numbers/decimal_formatter_test.dart:123`, with `allowNegative: false`.
  - `lib/core/numbers/exact_decimal.dart` stores signed values (`bool get isNegative => unscaled.isNegative;`).
  - Searching `docs/step-7/decisions.md` and `docs/step-7/questions-for-arnaud.md` for "negative" finds no decision that a typed millivolt value is never negative.

So `at or below 0 mV` is not equivalent to "exactly 0" for every number that can be typed. It would also judge negative readings, which his sentence does not name.

The rule names only the solid state sensor, a reading of 0 mV, and air. It cites only the 0 mV sentence, and the galvanic levels LV3 to LV6 are untouched. FORMAT.md describes general rules as values that belong to no unit and no cell type, while GR13 names the solid state sensor. That is a point of form for the main session, not a question for Arnaud.

## Commands

All run from `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/draft-celltypes`. The scratch folder `/tmp/claude-1000/-home-arnaud-Code-universal-ccr-checklist/d29a6742-d9e0-4921-9cc8-e204baf9f534/scratchpad/j-sheet-draft` is called `$S` below.

1. **`python3 -I -B tools/content/sheet.py check docs/content/cell-types.md`**: no output, exit 0.
2. **`python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`**: exit 0, no failure. It printed 10 `info: check 12` lines (M1 to M10 found in the `sidewinder` claims, `source_id` `kiss-manual-r5`).
3. **`python3 -I -B tools/content/sheet.py check docs/content/app-texts.md`**: exit 0, no failure. It printed 5 `info: check 17` lines (Q2, Q3, Q4, Q11, Q14: an answered question quotes a sentence no longer in REQUIREMENTS.md, kept as the record).
4. **`python3 -I -B tools/content/sheet.py view docs/content/cell-types.md $S/cell-types-view.md`**: output "written", exit 0. Rows GR10 to GR13 appear at lines 51 to 54 of the view, with the values warning, critical, info and critical.
5. **`python3 -I -B tools/content/generate.py folder docs/content $S/checklists`**: this is the generator command of `tools/check.sh` line 85, with the output sent to the scratch folder instead of `assets/checklists`. It wrote `app-texts.json`, `cell-types.json` and `sidewinder.json`, exit 0.
   - `$S/checklists/cell-types.json` holds all four lines:
     - `"id": "cell-types.GR10"`, `"value": {"level": "warning"}`, reference "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe."
     - `"id": "cell-types.GR11"`, `"value": {"level": "critical"}`, reference "For the positive and negative checks, if the time defined by the checklist is not reached, it is a critical warning."
     - `"id": "cell-types.GR12"`, `"value": {"level": "info"}`, reference "A cell without an installation date gets a warning that says so. It is an info (blue): if the cell is too old, the linearity check will show it."
     - `"id": "cell-types.GR13"`, `"value": {"level": "critical"}`, reference "When a solid state sensor reads 0 mV in air, it is a critical warning: the potential causes are multiple (lack of power, faulty wiring, sensor failure, reversed polarity, etc.) but are all life threatening."
   - Each also has `"what"` equal to the sheet's `What` line and `"kind": "requirements"`.
6. **`GIT_OPTIONAL_LOCKS=0 git diff --stat`**: ` docs/content/cell-types.md | 26 +++++++++++++++++++++++++-`, 1 file changed, 25 insertions(+), 1 deletion(-).
7. **`GIT_OPTIONAL_LOCKS=0 git status --porcelain`**: ` M docs/content/cell-types.md`, with no untracked file.

No script was missing.

## What I did not do

- I did not run `tools/check.sh` whole, and did not touch any test. Tests that count the general rules, or the rules code that must read GR10 to GR13, are the next agent's work.
- I wrote nothing to `assets/checklists/` in the checkout, nor anywhere in the main checkout.
- I did not write line 4 as a millivolt level, for the reasons above.
- I did not change the galvanic levels or any other block, and committed nothing.

## Questions for Arnaud

none
