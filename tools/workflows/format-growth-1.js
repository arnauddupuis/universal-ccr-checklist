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
  name: 'format-growth-1',
  description: 'The sheet format (FORMAT.md version 3) and the checklist file format grow for the Sidewinder answers (decision D47): two implementers on Opus 5.5, one after the other in one worktree: the file format and the rules in Dart, then the grammar of the sheets, the generator and FORMAT.md',
  phases: [
    { title: 'Dart', detail: 'the kept folder, the file format, the decoder, the schema, the rules that judge the limits of a column' },
    { title: 'Sheets', detail: 'the grammar and its checks, FORMAT.md version 3, the generator, the heads of the sheets' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/825097398976/scratchpad/'
const MAP = 'docs/step-7/reviews/format-growth-1/map.md'

const COMMON = (round, scratch) => `You are called as the implementer of this project, for ${round} of ONE TASK beside milestone M4: the growth of the sheet format and of the checklist file format for the answers that Arnaud gave on the Sidewinder content sheet. Milestone for your first checks: M2, the data layer (docs/step-5/plan.md, "Milestones"; the checklist file format is its), with MC, the content sheets.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.

YOUR SCRATCH FOLDER: ${scratch} (create it). Nothing else under /tmp is yours to write or delete; /tmp is a memory disk with a quota: at most one copy of the project there, and delete its build and .dart_tool folders when you have finished. Never write in the main checkout ${ROOT}, nor in another worktree under its .claude/worktrees. A new worktree has no packages and no generated code: tools/check.sh makes them.

READ FIRST, whole, in your worktree:
- THE MAP: ${MAP}. It is your working plan: for each of the six points, what exists (with line numbers, to check: the files moved since), the smallest growth, the examples, the tests and the mutations, the alternatives rejected, the faults a reviewer will try (its section 8: make each of them fail a test before you report).
- DECISION D47 of docs/step-7/decisions.md, which answers the open points of the map (its section 10), and D46; D25, D29 and D31, which bind every change: the decoder refuses a piece of content only where a check of the sheets refuses it too; one grammar for the sheets, and the generator never writes a file that the decoder refuses; version 1 of the checklist file format may only GROW, and a decoder must read every older file as before, to the same bytes when it is encoded again. Where the map and D47 differ, D47 wins. They are choices of the main session, not requirements; if one cannot be done as written, stop on that point and report.
- docs/step-7/checklist-format.md and docs/content/FORMAT.md, whole; docs/step-7/reviews/sidewinder-answers-1/report-drafter.md, "What the format cannot write".

RULES. Test first. Nothing about rebreathers from memory: no limit, level, unit or duration is typed from what you know; the examples of the map quote the sheet and the manual, and a test reads its expected value from a file or quotes its source. No numeric literal in lib/rules (tools/lint/no_numeric_literals.py). A test names a requirement only beside its sentence (section 9 of the map says which, and which must NOT be named). Every new or changed row of a table of docs/step-7/rules.md has the same row in its table-driven test (test/rules/table_sync_test.dart). Arnaud is asked nothing about format, engineering or presentation (decision D20); a diving question that no file answers goes under "Questions for Arnaud", and you build nothing on a guess of its answer. You never edit a content sheet beyond what a step below names, never REQUIREMENTS.md, never input_data. Schema version 2 of the database is closed: lib/data/db/schema.drift and the kept files do not move. New commits only: never amend, never merge, never push. Commit as each step stands.

FOR EACH NEW CHECK, REFUSAL OR RULE: a fault that makes its test fail (made in a copy in your scratch folder), and what it printed. tools/check.sh must exit 0 on your last commit, with a clean tree, before you report.
`

const DART = COMMON('the FIRST of two rounds (the file format and the rules, in Dart)', SP + 'fg1-dart') + `
YOUR ROUND: steps 1, 2 and 3 of section 7 of the map. A second implementer comes after you in this worktree for the grammar of the sheets, FORMAT.md and the generator (steps 4 to 6): do not do them. It reads your report.
1. THE KEPT FOLDER FIRST (D47 (15)), before any change of the decoder: test/data/format/kept/ with the three checklist files generated from the sheets as they are committed at your start (run the generator as tools/check.sh does, copy its three files), and a test that decodes each as shipped and encodes it back to the same bytes. They are never written again: a test or a line of tools/check.sh must fail when one of them changes (say how you hold it; a check that you add to tools/check.sh gets a fault tried against it before it counts).
2. THE FILE FORMAT, points 2 to 6 of the map, as D47 decides: a placeholder of a step may name a value of a header of the same list; the key unitBySetting of a value (depth, weight); the value types hoursAndMinutes and cellAgeFromInstallation with their refusals; the limits of a column that has a part, only where the diver fills the part, with the unit of the part across files. The model, the decoder, the encoder (an old file encodes to the same bytes: no empty list written where none was), the typed errors, the JSON Schema, checklist-format.md key by key. One malformed-file case per new refusal.
3. THE RULES JUDGE THE LIMITS OF A COLUMN (D47 (11)): a reading of a typed column is judged by the limits of its part, by the levels of the cell type AND by the limits of its own column, each recorded warning naming its own limit (the key of a column limit names the model file, never the cell types file); the most conservative applies as the rules already say for two limits on one value; a limit whose edge is not decided is judged as decision D37 says. The rows in docs/step-7/rules.md and the same rows in a table-driven test; tests on invented files for a galvanic cell and a solid state sensor above, on and below the number.
Since no sheet can write these forms before the second round, your tests build their files by hand (test/data/format/fixtures.dart and the like); the generated files of the real sheets must decode exactly as before.

Final report: tools/check.sh (last lines, exit code); your worktree path and branch, the commit you started from and each commit you made; git status --short; each step and each point of the map: done (commit, tests, the faults of section 8 that concern it and what each printed), or not done and why; every new key, word and message of the file format, exactly as written, with one JSON example each (the second implementer makes the generator write exactly these, in the key order of your encoder); "Decisions taken"; "What I did not do"; "Questions for Arnaud" (a diving question only, or "none").
`

const SHEETS = (first) => COMMON('the SECOND of two rounds (the grammar of the sheets, FORMAT.md version 3 and the generator)', SP + 'fg1-sheets') + `
WHERE YOU WORK. You are NOT given a new worktree: work in the worktree of the first round, ${first.worktree_path} (branch ${first.branch}, at ${first.end_commit}, a clean tree). YOUR SHELL MAY START IN ANOTHER FOLDER: go into that worktree first, and check "git rev-parse --show-toplevel" and "git branch --show-current" before any change.

YOUR ROUND: steps 4, 5 and 6 of section 7 of the map. The first round grew the checklist file format, its decoder and the rules; its report is at the end of this brief: the generator must write exactly its keys and words, in the key order of its encoder. Do not change lib/ except where the generated files of the fixtures show a real disagreement between the generator and the decoder (then say which side was wrong and why).
4. THE GRAMMAR OF THE SHEETS (tools/content/sheet.py, one grammar: D29) and docs/content/FORMAT.md, which becomes version 3 (D47 (1)): the words "m or ft" and "kg or lb" on a typed number only; the type "hours and minutes"; the type "cell age from installation" with "filled by the application"; the types that a part can hold as a list of their own (D47 (18)); a limit that decides its side while the value exactly on the number stays a question ("at ? (Qn) or above", "at ? (Qn) or below"); the limits and the printed limits of a column of a worksheet that has a definition; a placeholder that names a value of a header of the same list; an answered question may name a removed block, an open one may not, and the words of Arnaud on a removed block move to a History line of the row it is merged into (FORMAT.md text); the check that a limit is in the unit of what it judges (D47 (12)), which leaves the list of exceptions of checklist-format.md. Every check has its test in tools/content/tests, the fixtures show every new form, and "python3 -I tools/content/mutation.py" reports nothing that is not caught. The reading copy (the "view" of sheet.py) shows each new form in plain words: read it on a fixture as Arnaud will.
5. THE GENERATOR (tools/content/generate.py) and its tests, the reader of tools/content/tests/test_real_sheet_numbers.py, and test/data/format/draft_sheets_test.dart: invented sheets that hold every new form are generated, decoded by the Dart decoder and encoded back to the same bytes.
6. THE HEADS: the line "- Format: 3" of docs/content/sidewinder.md, cell-types.md and app-texts.md, that line only, and their reading copies under docs/step-7/views written again by the script. Nothing else of a sheet changes: a content-drafter writes the six points on the Sidewinder sheet after the merge, and no "Arnaud:" line is yours to touch.
The kept folder of the first round must still decode to the same bytes at the end.

Final report: tools/check.sh (last lines, exit code); "python3 -I tools/content/mutation.py" (its last lines); the commit you started from and each commit you made; git status --short; each step and each point: done (commit, tests, the faults of section 8 of the map that concern it and what each printed), or not done and why; FOR THE CONTENT-DRAFTER, one exact example line of a sheet for each new form, taken from the fixtures, and for each of the six answers of Arnaud (Q4, Q6, Q9, Q11, Q19, Q25, Q26, Q31) the lines of sidewinder.md that the format can now take; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (a diving question only, or "none").

THE REPORT OF THE FIRST ROUND:
${first.report}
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

phase('Dart')
const first = await agent(DART, { label: 'implementer, round 1: the file format, the decoder, the rules of a column limit', phase: 'Dart', agentType: 'implementer', isolation: 'worktree', schema: SCHEMA })
if (!first || first.check_exit_code !== 0 || (first.stopped_on && first.stopped_on.trim() !== '')) {
  log('Round 1 did not end clean: round 2 (the sheets and the generator) is NOT started')
  return { first, second: null }
}
phase('Sheets')
const second = await agent(SHEETS(first), { label: 'implementer, round 2: the grammar of the sheets, FORMAT.md version 3, the generator', phase: 'Sheets', agentType: 'implementer', schema: SCHEMA })
return { first, second }
