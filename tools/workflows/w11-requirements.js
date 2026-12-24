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
  name: 'w11-requirements',
  description: 'Arnaud said yes to W11 (the rule for a printed limit): one documenter adds the sentence to REQUIREMENTS.md with its reading and corrects three stale lines of the format documents, then one domain-checker reads the commit. On Opus 5.5.',
  phases: [
    { title: 'Record', detail: 'REQUIREMENTS.md, one sentence; the reading; the format documents' },
    { title: 'Check', detail: 'one domain-checker' },
  ],
}

// args: { main }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const DOC = `You are called as the documenter of this project. You work in a NEW git worktree of your own, cut from main at ${args.main}: check first "git rev-parse --show-toplevel", "git branch --show-current" and that ${args.main} is an ancestor of your HEAD. You commit on the branch of your worktree only (ONE new commit; never amend, never a merge, never a push, no git command that rewrites a file). Never write in the main checkout ${ROOT} nor in another worktree (many agents are at work under .claude/worktrees). A new worktree has no packages and no generated code: tools/check.sh makes them; run it once before any change (exit 0 is expected; report it) and once on your commit (exit 0, with a clean tree). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER: ${SP}w11 (create it). Nothing else under /tmp.

THE TASK. Arnaud, the domain expert, answered two things in the chat on 2026-12-07, already recorded by the main session (docs/step-7/questions-for-arnaud.md: F25, "Rule a"; W11, "yes"; docs/step-7/chat-2026-12-07-sidewinder.md, "The third and the fourth exchange"): the rule for a value exactly on a PRINTED limit is "rule a" (a printed limit is read as it is written), and he said yes to ONE sentence for REQUIREMENTS.md, filed between backticks under W11. REQUIREMENTS.md follows, its reading follows, and three lines of the format documents that his earlier yes to W9 (a) made stale are corrected. This task NAMES these files, and you change no other: REQUIREMENTS.md; docs/step-7/requirements-reading.json and what its tools generate (docs/step-7/requirements-reading.md, docs/step-5/requirements-coverage.md and the other files that tools/step5-plan/generate.py writes); tools/step5-plan/generate.py (its table NEW only); docs/content/FORMAT.md and docs/step-7/checklist-format.md (ONLY the lines named below). No code, no test, no content sheet, no questions-for-arnaud.md, no decisions.md, no HANDOFF.md.

NOTHING FROM MEMORY, AND HIS WORDS ARE NEVER IMPROVED: the sentence of W11 goes into REQUIREMENTS.md character for character as it is filed between backticks under W11 (copy it by script from docs/step-7/questions-for-arnaud.md and compare; mind the straight double quotes around ">" and the others).

WHAT YOU DO:
1. REQUIREMENTS.md, ONE change, with no line added or removed ("wc -l" the same before and after): the sentence of W11 is INSERTED right after the sentence on the FX CCR tables that ends "...and a value exactly on the tolerance is inside it." (search the file for "exactly on the tolerance"; the main session told him: "It sits beside the existing FX CCR sentence"), on the same line, before whatever follows it on that line. "git diff REQUIREMENTS.md" shows one changed line; the old line is kept whole around the insertion.
2. The reading follows (the procedure is in docs/HANDOFF.md, under "Milestone M0: where it stands": "After any change of REQUIREMENTS.md"; read how the two changes of the same day were made: "git log --oneline -6 -- docs/step-7/requirements-reading.json" and their diffs): ONE new row, of the family and after the last number that the reading gives to the rows about limits printed by a checklist (look at the row of the FX CCR sentence it stands beside, and at the rows of "a value outside a range printed by a checklist is a warning": say which family you chose and why), with the exact quote. ITS MILESTONE: the rule is applied when a content sheet writes the side and the edge of a printed limit (docs/content/FORMAT.md, "Questions that concern every unit"), so it goes to MC, the milestone of the content sheets, unless the reading puts the rules about how a limit is READ elsewhere: look at where the FX CCR sentence's row is; if it is in a milestone listed in tools/gates-done.txt (M0, M2, M3), do NOT put the new row there (you write no test): put it in MC and say in your report that a test of the rules may also be owed, with the row you compared it to.
3. docs/content/FORMAT.md: (i) in the table of the units, the row of "kg or lb" (about lines 570 to 571) says that the weight follows the setting only "after his yes to W9 (a)" and that "no sheet writes it before that yes": he said yes on 2026-12-07 and line 37 of REQUIREMENTS.md now says "the Imperial setting only changes depths to feet and weights to pounds (lb)": the row cites line 37 as it stands and says nothing that is no longer true; the row of "m or ft" quotes the sentence as it stands; (ii) in "Questions that concern every unit", after the paragraph that explains "ANSWER GENERAL F2", ONE sentence: the rule of F2 was decided on 2026-12-07 by his answer to F25 ("Rule a") and is now a sentence of REQUIREMENTS.md (give its line): a limit that waited for F2 is written by reading the printed words as they are written, with the origin "ANSWER GENERAL F25" or the REQ quote of that sentence. Check with "python3 -I -B tools/content/sheet.py check" on the three sheets of docs/content that nothing changes for them (exit 0 each, before and after), and say whether the checker accepts "ANSWER GENERAL F25" as it accepts "ANSWER GENERAL F2" (read tools/content/sheet.py: do not change it; report what you find).
4. docs/step-7/checklist-format.md: the two places (about lines 385 and 793) that say the weight follows the setting only after his yes to W9 (a), or that quote the old sentence of line 37: the same correction. Nothing else of that file.
5. tools/check.sh on your commit: exit 0. Then "python3 -I tools/gate.py M0", M2, M3, M4: each line, unchanged.

YOUR FINAL ANSWER (short): your worktree path, your branch, your commit; tools/check.sh before and after (last lines, exit codes); "git diff ${args.main} --stat"; the changed line of REQUIREMENTS.md with its number, the sentence before and the sentence after the insertion; the new row (identifier, milestone, quote) and why that family and that milestone; the changed lines of the two format documents, before and after; what the checker does with "ANSWER GENERAL F25"; the gate lines; "Points for the main session"; "Questions for Arnaud" (a diving question only, or "none").`

const CHECK = (doc) => `You are called as the domain-checker of this project.

To check: ONE commit, ${doc.end_commit}, on the branch ${doc.branch}, whose worktree is ${doc.worktree} (a documenter wrote it and has finished: you read it there, READ ONLY: start every Bash call with "cd ${doc.worktree} &&" and check "git rev-parse --short HEAD" first; you change no file anywhere, run no git command that changes anything, and do not run tools/check.sh). The change is "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${doc.end_commit}". Your scratch folder, if you need one: ${SP}w11-check (create it); nothing else under /tmp.

${NO_ADVISOR}

THE FACTS. Arnaud, the domain expert, answered in the chat on 2026-12-07: to F25 (docs/step-7/questions-for-arnaud.md), "Rule a"; to W11, "yes". The record of both exchanges, with the words that were put to him, is docs/step-7/chat-2026-12-07-sidewinder.md, "The third and the fourth exchange". The sentence he said yes to is filed between backticks under W11. REQUIREMENTS.md is written in his voice: nothing enters it that he did not say yes to, character for character.

WHAT TO CHECK, one by one, each with a status (confirmed, with its source; differs, both quoted; not sourced):
1. REQUIREMENTS.md: one line changed, the same number of lines; the inserted sentence is, byte for byte, the sentence of W11 (compare by script); it stands right after the sentence on the FX CCR tables ("...a value exactly on the tolerance is inside it."), as he was told; the rest of the line is unchanged. Read the line whole: can the new sentence be misread as being about the FX CCR tables only, or about tolerances only? Then every sentence of REQUIREMENTS.md that states a limit with its edge or that a printed limit could meet (search: "below", "above", "at or", "between", "min ", "exactly", "inside", "outside the range", "printed"): does any CONTRADICT the new rule, or is any now ambiguous (for example a level "below 9 mV" of a cell type is not a PRINTED limit of a checklist: say for each which kind it is)? Quote each pair. In particular line 127 itself ("a value exactly on the tolerance is inside it") and the sentences of line 207 on the Sidewinder ("A reading of exactly 13 mV or exactly 60 mV raises nothing."; the manual's words are "between 9 and 13" and "35‐ 60 mV": read quotes M6 and M7 of docs/content/sidewinder.md) and the battery of the Sidewinder ("(>1.25V)": his answer Q17 on the sheet, "Yes a warning (orange)", for exactly 1.25 V): each agrees with the rule as written, or not.
2. The rule against EVERY printed limit of the transcriptions of the checklists (docs/step-1/templates/*.md and docs/step-5/research/sidewinder/kiss-predive-checklist.md): list each printed form of a limit that you find (">", "<", "min", "max", "between", "x to y", "+/-", "at least", "should hold", "above", a bare number, others) with one example and its file, and say for each whether the sentence of W11 tells how to read it. A printed form that the sentence does NOT cover ("+/- 2 mV", "above 1.00", "should hold .18/.19", "at least") is not an error of the commit: it is the list that the main session needs before the sheets of the other units are drafted. Do not propose how to read them.
3. The reading: the new row: its quote is found character for character in REQUIREMENTS.md at its line; the row says what its quote says and no more; its number follows the last of its family; its milestone is not in tools/gates-done.txt; no older row changed except what the tools rewrite. "python3 -I -B tools/requirements-reading/reading.py check docs/step-7/requirements-reading.json" (it only reads): its output.
4. docs/content/FORMAT.md and docs/step-7/checklist-format.md: each changed line says what is true NOW (line 37 of REQUIREMENTS.md as it stands; his yes to W9 (a) given; F2 decided by F25 and by the new sentence, with its line) and nothing more; no other line of the two files changed; "python3 -I -B tools/content/sheet.py check" on the three sheets of docs/content: exit codes, and whether any info or failure line names F2 or F25.

Report: the items checked, each with its status and its source; then "Must be corrected", "Should be corrected", "Remarks"; the list of point 2 as a table; "Questions for Arnaud" (a diving question that no file answers, or "none"); one line: your verdict, "merge" or "do not merge yet".

THE REPORT OF THE DOCUMENTER (trust none of its claims):
${doc.report}`

const SCHEMA = {
  type: 'object',
  properties: {
    worktree: { type: 'string' },
    branch: { type: 'string' },
    end_commit: { type: 'string' },
    check_exit_code: { type: 'integer' },
    stopped: { type: 'boolean' },
    report: { type: 'string' },
  },
  required: ['worktree', 'branch', 'end_commit', 'check_exit_code', 'stopped', 'report'],
}

phase('Record')
const doc = await agent(DOC, { label: 'documenter: REQUIREMENTS.md after W11, the reading, the format documents', phase: 'Record', agentType: 'documenter', isolation: 'worktree', schema: SCHEMA })
if (!doc || doc.stopped || doc.check_exit_code !== 0) return { doc, check: null }
phase('Check')
const check = await agent(CHECK(doc), { label: 'domain-checker: the sentence of W11 and every printed limit', phase: 'Check', agentType: 'domain-checker' })
return { doc, check }
