Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_deebfbc5-7af-1. Branch: worktree-wf_deebfbc5-7af-1. Commit: 894d549 (one new commit on top of 93665ae; 93665ae is an ancestor of it). I did not call the advisor.

## tools/check.sh
- Before any change, at 93665ae: exit 0. Last lines: "00:49 +4: All tests passed!" / "PASS".
- On commit 894d549, with a clean tree: exit 0. Last lines: "00:31 +4: All tests passed!" / "PASS". Coverage line: "12297 of 12588 lines = 97.69% (minimum 85%)".
- Logs: /tmp/claude-1000/s/999080772659/scratchpad/w11/check-before.txt and /tmp/claude-1000/s/999080772659/scratchpad/w11/check-after.txt

## git diff 93665ae --stat
 REQUIREMENTS.md                       |  2 +-
 docs/content/FORMAT.md                |  6 ++++--
 docs/step-5/requirements-coverage.md  |  7 ++++---
 docs/step-7/checklist-format.md       |  4 ++--
 docs/step-7/requirements-reading.json | 11 ++++++++++-
 docs/step-7/requirements-reading.md   |  5 +++--
 tools/step5-plan/generate.py          |  5 +++++
 7 files changed, 29 insertions(+), 11 deletions(-)
The other files that generate.py writes (question-map.md, sidewinder-merge-worksheet.md) did not change.

## 1. REQUIREMENTS.md
One line changed: line 127. `wc -l` gives 257 before and after. A script took the sentence from between the backticks on the W11 line of docs/step-7/questions-for-arnaud.md and inserted it with one leading space. A second script checked three things:
- line 127 is the only changed line;
- with the inserted text removed, line 127 is exactly the old line;
- the sentence is character for character the W11 text, straight double quotes included.

The sentence just before the insertion: "On the FX CCR tables, a reading outside the printed tolerance is a warning, and a value exactly on the tolerance is inside it."

The inserted sentence: `A printed limit is read as it is written: ">" or "<" leaves the number itself outside the limit, and "between", "min", "max" or "x to y" keep it inside.`

The sentence just after the insertion: "A general formula editor is not wanted for now (this may be reconsidered later)."

His words behind it, as recorded by the main session in questions-for-arnaud.md:
- F25: `- Arnaud: "Rule a" (chat, 2026-12-07)`
- W11: `- Arnaud: "yes" (chat, 2026-12-07)`

## 2. The new row of the reading
- Identifier: LIN-22. Status: new. Line: REQ L127. It is placed right after LIN-21.
- Milestone: MC.
- Quote: the W11 sentence, whole. The text of the row is the same sentence.
- Note: "New on 2026-12-07 (his answer "Rule a" to F25 and his yes to W11 of docs/step-7/questions-for-arnaud.md; docs/step-7/chat-2026-12-07-sidewinder.md): how a printed limit is read, beside the edge of the tolerance of the FX CCR tables (LIN-21)."
- Commands, all exit 0:
  - `reading.py stamp`: "369 rows ... result: OK", "stamped bb2cdd39d6d9".
  - `reading.py render`: OK.
  - `tools/step5-plan/generate.py`: "requirements: 369 {... 'MC': 84, ... 'M3': 49 ...}".

**Why the family LIN.** In this reading, the family of a row is always the section of REQUIREMENTS.md where its quote sits. A script checked all 368 earlier rows: every row's prefix matches its section (the SECTIONS list of tools/requirements-reading/reading.py). The sentence is on line 127, under "Linearity worksheet", beside the FX CCR sentence. That sentence's rows are LIN-20 and LIN-21, both M3. The rows of "a value outside a range printed by a checklist is a warning" are FIELD-39/FIELD-40 (line 88, "Fields", M3) and CELL-09 (line 143, "O2 cells", M3). They sit in other sections, so their families do not apply to line 127. LIN-22 is the next free LIN number: LIN ended at 21, and 22 is neither withdrawn nor in the reading of 2026-12-02.

**Why the milestone MC.** LIN-21, the row of the FX CCR sentence it stands beside, is in M3. M3 is listed in tools/gates-done.txt, so I did not put LIN-22 there: I write no test. The rule is applied where a content sheet writes the side and the edge of a printed limit (FORMAT.md, "Questions that concern every unit"), so it goes to MC. The comment in the table NEW of generate.py says this. **A test of the rules may also be owed for LIN-22**, compared with LIN-21 (M3, proven by a test of the gate of M3), because lib/rules judges on the side and edge that the sheets give.

## 3. docs/content/FORMAT.md
(i) The table "Unit by the setting":
- Row "m or ft", before: `REQUIREMENTS.md: "the Imperial setting only changes depths to feet"`
- Row "m or ft", after: `REQUIREMENTS.md, line 37: "the Imperial setting only changes depths to feet and weights to pounds (lb)"`
- Row "kg or lb", before: `Arnaud's answer Q9 (a) of the Sidewinder sheet, "by the Metric/Imperial setting", for the weight; REQUIREMENTS.md is to follow it after his yes to W9 (a) of [...] (decision D46 (h)), and no sheet writes it before that yes`
- Row "kg or lb", after: `REQUIREMENTS.md, line 37: "the Imperial setting only changes depths to feet and weights to pounds (lb)", since Arnaud's yes to W9 (a) of [docs/step-7/questions-for-arnaud.md](../step-7/questions-for-arnaud.md) on 2026-12-07, which follows his answer Q9 (a) of the Sidewinder sheet, "by the Metric/Imperial setting", for the weight (decision D46 (h))`
- Both rows keep 4 cells and no "|" inside a cell. test/rules/shipped_sidewinder_values_test.dart reads this row by splitting on "|".

(ii) Under "Questions that concern every unit", after the paragraph on `ANSWER GENERAL F2`, one new paragraph of one sentence:
"The rule of F2 was decided on 2026-12-07 by Arnaud's answer "Rule a" to F25, and it is now the sentence of REQUIREMENTS.md, line 127, "<the W11 sentence, exact>": a limit that waited for F2 is written by reading its printed words as they are written, with the origin `ANSWER GENERAL F25` or the `REQ` quote of that sentence."
- A script checked that the quoted sentence and both quotes of line 37 are exact substrings of the current REQUIREMENTS.md.
- No quote of the old line 37 is left in FORMAT.md or in checklist-format.md.

## 4. docs/step-7/checklist-format.md
- The "unitBySetting" item (about line 385), before: `A depth is shown in the unit of the setting (REQUIREMENTS.md, "Units": "the Imperial setting only changes depths to feet"); the weight follows the setting by Arnaud's answer Q9 (a) of the Sidewinder sheet, which REQUIREMENTS.md follows only after his yes to W9 (a) of [questions-for-arnaud.md](questions-for-arnaud.md) (decision D46 (h)).`
- After: `A depth and a weight are shown in the unit of the setting (REQUIREMENTS.md, "Units", line 37: "the Imperial setting only changes depths to feet and weights to pounds (lb)"; the weight since Arnaud's yes to W9 (a) of [questions-for-arnaud.md](questions-for-arnaud.md) on 2026-12-07, which follows his answer Q9 (a) of the Sidewinder sheet; decision D46 (h)).`
- Item 11 (about line 793), before: `REQUIREMENTS.md: "the Imperial setting only changes depths to feet".`
- After: `REQUIREMENTS.md, line 37: "the Imperial setting only changes depths to feet and weights to pounds (lb)".`
- Nothing else in that file changed.

## The checker and "ANSWER GENERAL F25"
I read tools/content/sheet.py and ran a small probe. I did not change the checker.
- **The checker accepts it as it accepts F2.** The origin grammar is `ANSWER GENERAL (?P<gen>LABEL)` with `LABEL = [A-Z]\d+(?:\.\d+)?`, and F25 matches it.
- `read_general` finds the line `**F25.` and its `- Arnaud: "Rule a" (chat, 2026-12-07)`, and `answered()` returns True for it (also for F2 and W11).
- The check of an origin only asks that the label exists in the questions file and is answered. It does not tie the label of the origin to the `Waits for` label of the sheet's question.
- **One gap:** the info line of `infos()` (check 36) still tells a question with `Waits for: F2` to write `ANSWER GENERAL F2`, not F25. Both pass the checker.

Sheet checks (`python3 -I -B tools/content/sheet.py check`): app-texts.md, cell-types.md and sidewinder.md each exit 0, before and after. The output of each is byte for byte the same before and after (cmp).

## Gate lines (after; the same as the handoff gives for main)
- M0: 19 requirements, 0 not proven
- M2: 16 requirements, 0 not proven
- M3: 49 requirements, 0 not proven
- M4: 32 requirements, 2 not proven

## Commands run
- `git rev-parse --show-toplevel`, `git branch --show-current`, `git merge-base --is-ancestor 93665ae HEAD`: all ok.
- `tools/check.sh` before: exit 0.
- The insertion script and the verification script for REQUIREMENTS.md: ok.
- The script that adds row LIN-22: ok, 369 rows.
- `reading.py stamp`: exit 0.
- `reading.py render`: exit 0.
- `generate.py`: exit 0.
- The sheet checks, before and after: exit 0 x6.
- The checker probe: ok.
- `git add` and `git commit`: one commit.
- `tools/check.sh` on the commit: exit 0.
- `gate.py` M0, M2, M3, M4: the lines above.
- `git status --short`: empty.

## Points for the main session
1. A test may be owed for LIN-22 (MC), compared with LIN-21 (M3, gate met). Today nothing in tests names LIN-22. If it is later moved to M3, `tools/gate.py M3` will fail until a test quotes it.
2. tools/content/sheet.py, check 36, still says "with the origin ANSWER GENERAL F2" for a question that waits for F2. FORMAT.md now says ANSWER GENERAL F25 or the REQ quote. Both pass the checker. Whether the info line should name F25 is a tool change, which I did not make.
3. One small difference: F25's option a) reads "leaves the number itself outside", while W11 (what he said yes to, and what is now in REQUIREMENTS.md) reads "leaves the number itself outside the limit". It is not a contradiction: W11 is the later sentence and his yes covers it.
4. The rest of FORMAT.md still uses F2 as the example label in "Questions that concern every unit". I left it unchanged; it explains the mechanism.
5. Scratch files are in /tmp/claude-1000/s/999080772659/scratchpad/w11 (logs and small scripts). Delete them when they are no longer needed.

## Questions for Arnaud
none
