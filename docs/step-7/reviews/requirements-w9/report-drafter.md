## Summary

I updated the Sidewinder sheet for Arnaud's yes to W9 (a) and the new sentences of REQUIREMENTS.md. The check passes on all three sheets. The sheet and its reading copy are in one commit, 5e07ac1, on top of 9853461.

- **Worktree:** /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_ce89594a-bc4-1
- **Branch:** worktree-wf_ce89594a-bc4-1. It was clean before I started.
- **Rows:** none was added, removed or reworded. 11 origin lines were added or changed: 7 quotes of line 37 follow its new words, the origin of the C1 level now cites line 207 instead of line 88, the unit of V17 is decided, and 5 origins from line 207 were added.
- **Questions:** none is open now.
- **Changed text:** no text a diver reads changed. No row's text differs from its source in a new way.
- **Arnaud: and History: lines:** none was touched.

All 9 blocks I edited (C1, C3, R4, R9, R24, R40, R41, R50, R51) have an empty `Arnaud:` line. I did not change the head: no number was added or removed.

## The check on the three sheets

`python3 -I -B tools/content/sheet.py check docs/content/<sheet>.md`:

| Sheet | Exit code | Lines that are not "info" | Info lines |
|---|---|---|---|
| sidewinder.md | 0 | none | 11 |
| cell-types.md | 0 | none | 0 |
| app-texts.md | 0 | none | 5 |

On the Sidewinder sheet, 10 info lines are the usual check-12 lines for M1 to M10. The 11th is new:
`docs/content/sidewinder.md:1094: info: check 17 [Q9]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked`

This is expected. Q9 is answered and no `? (Q9)` is left in the sheet, so its old quote of line 37 is kept as the record of what he was asked. I left it unchanged, as FORMAT.md says.

`python3 -I -B tools/content/sheet.py view docs/content/sidewinder.md docs/step-7/views/sidewinder.view.md` printed "docs/step-7/views/sidewinder.view.md: written" and exited 0.

`git diff 9853461 --stat`:
```
 docs/content/sidewinder.md           | 23 +++++++++++++++--------
 docs/step-7/views/sidewinder.view.md | 17 +++++------------
 2 files changed, 20 insertions(+), 20 deletions(-)
```

## The four points

**1. The weight (block R24)**
- The value line changed:
  - old: `- Value V17: number, ? (Q9), required`
  - new: `- Value V17: number, kg or lb, required`
- Two origins were added after `PRINTED KISS S1.17 "lb/kg of weight."`:
  - `  - Origin: ANSWER Q9`
  - `  - Origin: REQ "the Imperial setting only changes depths to feet and weights to pounds (lb)."`
- `ANSWER Q10` is unchanged.
- The reading copy now shows "V17: number, kg or lb, required (in kg or lb, as the Metric or Imperial setting says)" and no longer lists Q9 on R24.

**2. The quotes of line 37**
- R4 (V1 origin) and R9 (Why origin):
  - old: `REQ "the Imperial setting only changes depths to feet."`
  - new: `REQ "the Imperial setting only changes depths to feet and weights to pounds (lb)."`
- R40 (Why and V18) and R41 (Why and V19), four lines:
  - old: `REQ "In the first version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet."`
  - new: the same sentence ending `...only changes depths to feet and weights to pounds (lb)."`
- Q9's own quote (now line 1094) is left as the record; it is the info line above.
- The check found no other quote of the old sentence.

**3. The origins of the limits and notes**
- **C1** (`- Limit: critical when above 13 mV`). One origin was replaced:
  - old: `REQ "If the manufacturer's manual says that diving is "prohibited" outside the limit, it is a critical warning (red)."`
  - new: `REQ "A reading above 13 mV in air is a critical warning (red): the manual says "DO NOT DIVE" outside that range."`
  - One origin was added after `ANSWER Q46`: `REQ "A reading of exactly 13 mV or exactly 60 mV raises nothing."`
  - The other origins stay: M6, Q31, M8, Q45 and Q46.
- **C3** (`- Limit: warning when above 60 mV`). Two origins were added after `ANSWER Q46`:
  - `REQ "A reading above 60 mV in oxygen is a warning (orange)."`
  - `REQ "A reading of exactly 13 mV or exactly 60 mV raises nothing."`
- **R50 and R51.** One origin was added to each Why: `REQ "The millivolt steps of the Sidewinder show the ranges of the KISS manual: 9 to 13 mV in air, 35 to 60 mV in oxygen."`
  - On R50 it goes before `PROPOSED`.
  - On R51 it goes after `ANSWER Q31`.
  - Their texts are unchanged.
- No level, side, edge or number changed.
- A script copied every quote from REQUIREMENTS.md lines 37 and 207, and checked that each appears once in its line before writing it.

**4. Nothing else**
- Nothing was written for F2 or for a solid state sensor.
- The battery limit of R20 is unchanged.
- W9 (b) and (c) match the sheet, so no row differs from the two new sentences:
  - R35 and R37 have `Value: none` and `Limit: none`, so they are a tick only.
  - R37 comes right after R42 (after its note R51).
  - R33 is among the assembly steps (between R29 and R30), with `Place: moved`.

## Open questions in the reading copy

"Questions for Arnaud: still open (0)", then "None."

The answered table now has 44 questions, Q9 included.

## What the generated checklist file will carry differently (for the implementer)

**The weight.** The generated sidewinder.json will give V17 of R24 a unit set by the Metric/Imperial setting (weight, as for `kg or lb`), where it had the open unit `sidewinder.Q9`. Its sources gain ANSWER Q9 and the new sentence of line 37.
- `test/rules/shipped_sidewinder_values_test.dart` lines 238–262 must follow. They are the test "Present behaviour, not decided ... V17 ...".
- It expects `'- Value V17: number, ? (Q9), required'` and `value.unit == Undecided('sidewinder.Q9')`.
- From now on the value is decided (`UnitBySetting.weight`).

**The depths and pressures.** The sources of V1, V18, V19 and the Why lines of R4, R9, R40 and R41 now carry the new line 37. The quotes of the old sentence must follow:
- `test/rules/r09_answer_rules_test.dart` line 22;
- `test/rules/shipped_files_run_test.dart` lines 90–91 (`depthBySetting`), as the documenter reported.

**The limits of C1 and C3.** No level, side, edge or number changed, but their sources did:
- C1 no longer cites line 88. It cites line 207's "A reading above 13 mV in air ..." and "A reading of exactly 13 mV ...".
- C3 gains "A reading above 60 mV in oxygen ..." and the sentence on the edge.
- R50 and R51 gain the sentence on the ranges.

In `test/rules/shipped_files_run_test.dart`:
- The constant `prohibitedIsCritical` (lines 93–98) quotes line 88 and is described as "the origin of the critical level of the limit of the column C1". It still passes, because line 88 is unchanged, but that description is no longer true.
- It should become the line 207 sentence, and the check `contains('${words.level.wire} warning')` should be made on that sentence; it contains "critical warning".
- Line 1494 and the tests of the edge may also want to quote line 207's sentence on the edge.

## Points for the main session

1. Five places outside this sheet still say Imperial changes only depths. They were not mine to change:
   - FORMAT.md line 570 (the `m or ft` table row);
   - FORMAT.md line 571, which still says "REQUIREMENTS.md is to follow it after his yes to W9 (a) ... and no sheet writes it before that yes". The yes is now given, so the row is out of date;
   - `settingsMeasurementNote` in the .arb files;
   - checklist-format.md;
   - D44 (ae).
2. I added the line 37 sentence as an origin on the V17 value only. The Why line of R24 still cites ANSWER Q9 and not the REQ sentence. I left it that way to stay in scope.
3. My scratch folder /tmp/claude-1000/s/999080772659/scratchpad/w9/drafter is deleted.

## Questions for Arnaud

None.
