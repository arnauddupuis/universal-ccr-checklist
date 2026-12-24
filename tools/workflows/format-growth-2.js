// Copyright 2026 Arnaud Dupuis
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

export const meta = {
  name: 'format-growth-2',
  description: 'The small round after the review of the format growth (decision D50): one implementer on Opus 5.5 in a new worktree, then one reviewer in a detached checkout that the main session makes',
  phases: [
    { title: 'Correct', detail: 'four checks of the sheets and the generator, a rule between two answers, four rows of the column limits, FORMAT.md examples' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/825097398976/scratchpad/'
const FG = 'docs/step-7/reviews/format-growth-1/'

const BRIEF = `You are called as the implementer of this project, for ONE SMALL TASK beside milestone M4: the round that follows the review of the growth of the sheet format and of the checklist file format (FORMAT.md version 3, merged on main). Milestone for your first checks: M2, the data layer (the checklist file format is its), with M3 (the rules) and MC (the content sheets). Keep it small: you correct what four reviews found, as the main session decided it (decision D50), and nothing else.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.

YOUR SCRATCH FOLDER: ${SP}fg2 (create it). Nothing else under /tmp is yours to write or delete; /tmp is a memory disk with a quota: at most one copy of the project there, and delete its build and .dart_tool folders when you have finished. Never write in the main checkout ${ROOT}, nor in another worktree under its .claude/worktrees. A new worktree has no packages and no generated code: tools/check.sh makes them.

READ FIRST, in your worktree: DECISION D50 of docs/step-7/decisions.md (the last row of its table: your specification, letter by letter), with D47, D46, D25, D29 and D31 above it; the four reviews, ${FG}review-format.md, review-rules.md, review-sheets.md and review-domain.md (each finding has its evidence and the correction its reviewer recommends); the map of the task they read, ${FG}map.md; docs/content/FORMAT.md and docs/step-7/checklist-format.md, the parts that a correction touches. The scratch folders of the reviewers may still hold their probes, read only: ${SP}rv-fg1-format, rv-fg1-rules, rv-fg1-sheets, rv-fg1-domain.

RULES. Test first. Nothing about rebreathers from memory: no limit, level, unit or duration is typed from what you know; a test reads its expected value from a file or uses invented values marked as such. No numeric literal in lib/rules (tools/lint/no_numeric_literals.py). Every new or changed row of a table of docs/step-7/rules.md has the same row in its table-driven test (test/rules/table_sync_test.dart). The decoder refuses a piece of content only where a check of the sheets refuses it too (D25); the generator never writes a file that the decoder refuses (D29); version 1 of the checklist file format only grows, and the kept folder test/data/format/kept is never written again (D31). Schema version 2 of the database is closed. Arnaud is asked nothing about format, engineering or presentation (decision D20). You never edit REQUIREMENTS.md or input_data; of the content sheets you touch NOTHING (not their rows, not an "Arnaud:" line): a content-drafter writes them after you. New commits only: never amend, never merge, never push. FOR EACH CORRECTION: a test that fails without it (the fault made in a copy in your scratch folder, and what the test printed). tools/check.sh must exit 0 on your last commit, with a clean tree, before you report; so must "python3 -I tools/content/mutation.py" report nothing that is not caught.

THE CORRECTIONS.
1. (D50 (a); review-sheets S2; review-format, remarks) tools/content/sheet.py: a limit with a number on a value whose type holds no number ("cell age from installation", "hours and minutes"; say which other types the same part covers and why) is refused by the checker, in the check that holds the limits. The item leaves the list "What the generator refuses" of checklist-format.md; the generator keeps its own refusal as a second line (D29) with its test.
2. (D50 (a); review-sheets S1; D47 (7)) A placeholder in a text that names a value "filled by the application" is refused by the checker: its field stands under the sentence, never inside it. FORMAT.md, "Blanks in a sentence", says that the check holds it.
3. (D50 (a); review-sheets S4) On a value whose unit follows the setting ("m or ft", "kg or lb"), a limit is "none" or a question "? (Qn)" and nothing else: a limit with a number and a "? (Qn)" in place of its unit is refused, since no answer could ever be written there. FORMAT.md, "Values and their limits", says it. The decoder side: say what the decoder does today with the file that such a line generates, and whether D25 asks for anything.
4. (D50 (a); review-sheets S3) tools/content/generate.py: a limit on a column of a worksheet with a definition, when the generator cannot read the part it judges (no cell types sheet beside the sheet), is refused, in place of writing a file that the decoder then refuses.
5. (D50 (b); review-format S1) lib/rules: a rule between two answers gives "not judged" with the reason that the units differ when the two values do not follow the same setting unit (one follows it and the other does not, or one is a depth and the other a weight), or when one of them is of type hoursAndMinutes or cellAgeFromInstallation. The row or rows in the table of that rule in docs/step-7/rules.md and the same rows in its table-driven test; the row "Accepted today, to decide" of checklist-format.md that the reviewer names is corrected. Two values that both have no unit and follow no setting are compared as before: an existing row must hold that nothing moved.
6. (D50 (c); review-rules S1 to S4 and its first remark) docs/step-7/rules.md, section R14, and test/rules/r14_column_limits_test.dart: a row where the column's own limit and the part's limit are raised at the same level by the same reading (the column's is recorded: the reviewer's fault F3 must fail it); the row R14.15 gives BOTH columns their limits and asserts the number of the limit recorded (fault F8 must fail it); a row for a cell whose type is unknown or missing (the column's warning, and "not judged" for the levels of the type); the value exactly on each number, for both kinds of cell, or the claim of the section narrowed to what the table holds. And lib/rules/judge_run.dart: a column limit that meets a part known to be filled by the application records "not judged" with its reason, in place of nothing (the decoder refuses such a file; the rules then defend it as they defend a unit that differs: its row).
7. (D50 (d); review-format S2) test/data/migration_test.dart: the frozen copies of the closed runs of the two kept databases are also encoded again and compared, byte for byte.
8. (D50 (e); review-domain S1, S2, R1 to R5; review-sheets, remarks) docs/content/FORMAT.md and docs/step-7/checklist-format.md, text only: "hours and minutes" cites Arnaud's answer Q19 (a) of the Sidewinder sheet; the example of a column limit, the example of the History line of a removed block, the example near "above 13" and the example of a placeholder that names a header value no longer use the real rows, numbers, labels or questions of the Sidewinder sheet whose answers are open (the level above the ranges of the KISS manual is question Q45, and R12 is "removed or kept", question Q42): invented identifiers and "…" for a number, and where a level must be shown in the example of a manual's range, the mark of a question; the move of his words to a History line is said to be held by no check; "kg or lb" names W9 (a) of docs/step-7/questions-for-arnaud.md beside D46 (h); FORMAT.md and checklist-format.md say the same thing about which unit each setting shows (the sentence of REQUIREMENTS.md line 37 for the depth; for the weight, his answer Q9, which waits for his yes). If a fixture of tools/content/tests or a test quotes one of the sentences that you change, it follows.
YOUR FILES: tools/content/sheet.py, generate.py and their tests and fixtures; docs/content/FORMAT.md; docs/step-7/checklist-format.md; lib/rules (the rule between two answers, judge_run.dart) with docs/step-7/rules.md and test/rules; test/data/migration_test.dart; test/data/format where a correction needs a case. NOT lib/data/format (no change of the file format is asked: if one seems needed, stop on that point and report), not the kept folder, not the content sheets, not lib/ui, lib/navigation, lib/l10n (another task is at work there).

Final report: tools/check.sh (last lines, exit code); the last lines of the mutation script; your worktree path, your branch, the commit you started from and each commit you made; git status --short; each numbered correction: done (commit, test, the fault and what it printed) or not done and why; "Decisions taken"; FOR THE CONTENT-DRAFTER: anything of the six answers of Arnaud (Q4, Q6, Q9, Q11, Q19, Q25, Q26, Q31) whose line on the sheet changes because of this round; "What I did not do"; "Questions for Arnaud" (a diving question only, or "none").
`

const SCHEMA = {
  type: 'object',
  properties: {
    worktree_path: { type: 'string' },
    branch: { type: 'string' },
    start_commit: { type: 'string' },
    end_commit: { type: 'string' },
    check_exit_code: { type: 'integer' },
    advisor_called: { type: 'boolean' },
    stopped_on: { type: 'string', description: 'empty when nothing stopped the task' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['worktree_path', 'branch', 'end_commit', 'check_exit_code', 'report'],
}

phase('Correct')
const result = await agent(BRIEF, { label: 'implementer: the small round after the review of the format growth', phase: 'Correct', agentType: 'implementer', isolation: 'worktree', schema: SCHEMA })
return { result }
