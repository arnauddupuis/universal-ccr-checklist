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
  name: 'texts-wave-assembly',
  description: 'The assembly of the texts wave (decisions D115 (c), D122): one content-drafter puts the 16 fragments (666 blocks) on the sheet of the application\'s texts, one implementer empties the list of keys without a block and runs the whole check, then two domain-checkers read every block. Four agents.',
  phases: [
    { title: 'Assemble', detail: 'the part "Interface texts" on the sheet' },
    { title: 'Check', detail: 'the list emptied, the whole check' },
    { title: 'Domain', detail: 'two domain-checkers, every block read once' },
  ],
}

// args: { main }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/home/arnaud/.claude/jobs/1e84495a/tmp/'
const DIR = 'docs/step-7/reviews/app-texts-1/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: Arnaud has asked that sub-agents never use it.`

const SITUATION = `THE SITUATION. Arnaud, the domain expert, asked to validate every text a diver reads, line by line. Decision D115 (c) of docs/step-7/decisions.md (READ IT WHOLE, with D122) decided how: the sheet docs/content/app-texts.md gets a second part, "## Interface texts", one block per key of lib/l10n/app_en.arb, tied to its key by a "Key" line; the generator does not carry that part; a test (tools/content/tests/test_app_texts_tie.py) fails when an English text and its block differ, and when a key has neither a block nor a line in tools/content/tests/app_texts_keys_without_block.txt. Eight drafters have written the 666 blocks as 16 fragment files, by screen, under ${DIR}fragments/ (their plan: ${DIR}fragments/plan.json: TX20 to TX685; their reports: ${DIR}drafter-T1-report.md to drafter-T8-report.md, each with a list "Texts to look at"). The main session checked by script that every block has the number and the key of the plan and the English text of its key. The form of the sheet: docs/content/FORMAT.md ("The two parts"; the rules of a Text block; who may change what: lines 48 to 58).`

const ASSEMBLE = `You are called as the content-drafter of this project (Universal CCR Checklist), for THE ASSEMBLY of the wave of the application's texts.

You work in your own new git worktree, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel" (your worktree, not ${ROOT}), "git rev-parse --short HEAD" (${args.main}) and "git status --short" (empty): if one differs, STOP and report. Create the branch texts-assembly ("git checkout -b texts-assembly") and commit on it only (new commits; never amend, merge or push). Run no tools/check.sh and no flutter command: the next agent does, in this same worktree. Your scratch folder, yours alone: ${SP}texts-assembly (create it; delete it at the end); write nothing under /tmp, nothing in the main checkout nor in another worktree.

${NO_ADVISOR}

${SITUATION}

WHAT YOU DO, BY A SCRIPT of yours (nothing is retyped): in docs/content/app-texts.md, add the part "## Interface texts" where FORMAT.md places it, holding the blocks of the 16 fragment files in the order 01 to 16 of the plan, each block EXACTLY as its fragment has it (byte for byte: prove it: the concatenation of the fragments equals the body of the new part, with only the blank lines the format wants between blocks); set "Last numbers" in the head of the sheet; regenerate the reading copy docs/step-7/views/app-texts.view.md ("python3 -I -B tools/content/sheet.py view docs/content/app-texts.md docs/step-7/views/app-texts.view.md"); "python3 -I -B tools/content/sheet.py check" passes for the three sheets of docs/content (quote what it prints). NOTHING ELSE OF THE SHEET CHANGES: TX1 to TX19, the questions Q1 to Q27, and EVERY "Arnaud:" and "History:" line stay character for character: prove it ("GIT_OPTIONAL_LOCKS=0 git diff ${args.main} HEAD -- docs/content/app-texts.md" shows only added lines, but for the one line "Last numbers"). IF THE CHECKER REFUSES A BLOCK: do NOT reword it and do NOT change its text: if the fault is one of form that the format settles without a choice (a missing blank line, an origin written in a form FORMAT.md does not have), correct the form in the sheet AND in its fragment file, and list each such correction with its TX number; if it needs a choice (an origin that the checker cannot find in REQUIREMENTS.md, a quotation that is not character for character), replace nothing by guesswork: remove ONLY the origin line that the checker refuses when the block keeps another origin, list it, and otherwise STOP on that block and report. You write no question block, no "ok", no "History:" line; you do not touch tools/, lib/ or any ARB file.

Final report (the field "report", plain text): what you did; the proof that the part equals the fragments; the proof that nothing else of the sheet changed; what "sheet.py check" prints for the three sheets; every correction of form, with its TX number and what the checker had said; the size of the sheet and of the reading copy; your commits; "git status --short"; "Questions for Arnaud": none is expected. "stopped" is true only if you stopped on a point that needs the main session.`

const ASM_SCHEMA = { type: 'object', properties: {
  worktree: { type: 'string' }, branch: { type: 'string' },
  end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of the last commit' },
  stopped: { type: 'boolean' }, report: { type: 'string' },
}, required: ['worktree', 'branch', 'end_commit', 'stopped', 'report'] }

const IMPL = (d) => `You are called as the implementer of this project (Universal CCR Checklist), to make the tools FOLLOW the assembly of the application's texts on their sheet, and to run the whole check.

YOU WORK IN AN EXISTING GIT WORKTREE, not in a new one and not in the folder you are started in: ${d.worktree}, on its branch ${d.branch}, whose tip is ${d.end_commit} (the assembly, by a content-drafter that has finished). START EVERY Bash CALL WITH "cd ${d.worktree} &&" and give every file tool an absolute path under that folder. Check first "git rev-parse --show-toplevel" (that path), "git branch --show-current" (${d.branch}), "git rev-parse --short HEAD" (${d.end_commit}) and "git status --short" (empty): if one differs, or if a command is refused because of the folder, STOP and report exactly what was printed. New commits on that branch only (never amend, merge or push).

LONG COMMANDS: "timeout 600 /home/arnaud/Local_Installs/flutter/bin/flutter test <file>" in the foreground; tools/check.sh takes more than the ten minutes one foreground call may last: start it as "TMPDIR=<your scratch>/tmp timeout 3000 tools/check.sh > <your scratch>/check.log 2>&1; echo exit $? >> <your scratch>/check.log" in the background (create that tmp folder first) and wait for it, changing no file while it runs; never two at the same time in the worktree (look with "ps" first). The worktree is new: the first tools/check.sh fetches the packages and generates the files. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

Your scratch folder, yours alone: ${SP}texts-assembly-impl (create it; delete it at the end). Write nothing under /tmp, nothing in the main checkout ${ROOT}, nothing in another worktree.

${SITUATION}

WHAT YOU DO: (1) EMPTY THE LIST: tools/content/tests/app_texts_keys_without_block.txt keeps its comment header and no key (every key now has its block: the tie test says so; rewrite the header's sentence about "until that assembly" so that it says what holds from now on: a new key of app_en.arb gets its block on the sheet in the round that adds it, never a line here). (2) Run tools/check.sh. (3) For each failure: a test or a tool that held the OLD state (a count of Text blocks, a size, the list not empty, a reading copy) is corrected IN ITS WRONG LINES ONLY, never an assertion weakened, each listed with its reason; "assets/checklists/app-texts.json" must be BYTE FOR BYTE what it was at ${args.main} (generate it at both commits in your scratch folder and cmp: the new part is not carried); no kept file, schema or format version moves. (4) ONE NEW TEST in test/l10n (the review of the preparation asked for it, "git show main:${DIR}prep-review.md", its S3): for every key of app_en.arb, the description "@key" begins with the draft mark the project uses ("Draft, not validated by Arnaud": find its exact form and the keys that are exempt today, and why) EXACTLY WHEN the block of its key on the sheet has no "ok" on its "Arnaud:" line (today: every block; the test reads the sheet; say how it will behave when he writes his first "ok": the description then loses its mark in the same commit: say so in the test's comment). (5) YOU DO NOT EDIT docs/content/*.md nor a fragment: if the sheet is wrong or the checker of the sheets refuses it, STOP and report. tools/check.sh at exit 0 on your last commit with a clean tree. The rules of the rounds before hold (tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX). A new file of a covered kind needs its Apache header ("python3 -I -B tools/license_headers.py write"). Nothing about diving from memory.

Final report (the field "report", plain text): the first tools/check.sh (its failures, whole); each changed line with its reason; the cmp of app-texts.json; the new test and what it holds; how long the content tests and the whole check take now; tools/check.sh on your last commit (last lines, exit code); your commits; "git status --short"; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.main} HEAD | tail -5"; "What I did not do"; "Questions for Arnaud": none is expected. "stopped" is true only if you stopped on a point that needs the main session.

THE ASSEMBLER'S REPORT:
${d.report}`

const IMPL_SCHEMA = { type: 'object', properties: {
  end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of the last commit of the branch' },
  final_check_exit: { type: 'integer' }, stopped: { type: 'boolean' }, report: { type: 'string' },
}, required: ['end_commit', 'final_check_exit', 'stopped', 'report'] }

const LENSES = [
  { key: 'measured', title: 'WHAT IS MEASURED AND REFUSED', fragments: '05 (levels), 06 (units), 07 (cells), 08 (cell age and warning lines), 09 (refusals and shared words), 10 (run), 11 (timers and the offer to redo), 12 (worksheet)',
    lens: `cells, ages, limits, levels, millivolts, units, durations, the worksheet: for each block that carries a number, a unit, a level word (info, warning, critical), a duration, an age, or a sentence about a cell, a limit or a test: (1) the text says nothing that REQUIREMENTS.md, a content sheet (docs/content/cell-types.md, sidewinder.md) or an answer of Arnaud does not give: a diving fact stated with no source is a finding (the text is not yours to change: say which sentence, and what the sources say); (2) each "REQ" origin really gives the text or asks for it (not a word found by chance); (3) each "Placeholder" line says what the code puts there (open the call site); (4) each "Shown" line is true against the file that shows the key (check a third of them by opening the code, and all those of a text that carries a number or a level).` },
  { key: 'outcome', title: 'WHAT THE DIVER IS TOLD ABOUT THE OUTCOME, THE RECORD AND THE PHONE', fragments: '01 (start), 02 (home), 03 (about), 04 (settings), 13 (closing), 14 (history), 15 (notifications of Android), 16 (reminder lists), and, in fragments 10 and 11, every sentence that says what is recorded, what stops a completion, or what the phone will do',
    lens: `the disclaimer and the notices, completing, aborting, cancelling, what is recorded and can no longer change, what the phone will alert, what the settings promise: for each block: (1) the text promises nothing that the application does not do and that no source gives (a sentence that says an alert WILL sound or vibrate, that something IS saved or cannot be lost, that a checklist is safe: against the code, docs/step-7/cell-reminders.md, docs/step-7/database.md and the decisions; a claim with no source is a finding); (2) each "REQ" origin really gives the text or asks for it; (3) each "Shown" line is true against the file that shows the key (check a third by opening the code, and all those of the closing and of the alerts); (4) HIS EXISTING BLOCKS: TX1 to TX19 and Q1 to Q27 are character for character what "git show ${args.main}:docs/content/app-texts.md" holds, but for the "Key" lines that were already there.` },
]

const CHECK = (l, d, f) => `You are called as the domain-checker of this project. You report only; you change no file and commit nothing.

YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${f.end_commit}", then check "git rev-parse --short HEAD" (${f.end_commit}); if a git command that writes is refused to you, read the files of that commit with "git show ${f.end_commit}:<path>" and say so. Run no tools/check.sh (the implementer ran it): read, and run only the quick sheet tools ("timeout 300 python3 -I -B tools/content/sheet.py check docs/content/app-texts.md"). Your scratch folder, yours alone: ${SP}texts-dc-${l.key} (create it; delete it at the end). Write nothing under /tmp nor in another checkout.

${NO_ADVISOR}

${SITUATION}

The sheet is assembled at ${f.end_commit}: docs/content/app-texts.md now holds the part "## Interface texts", TX20 to TX685. Arnaud will read it block by block and write "ok" or his words. BEFORE HE DOES, every block is read once by a checker; another checker reads the other screens. YOUR SCREENS: the blocks of the fragments ${l.fragments} (the plan ${DIR}fragments/plan.json gives the TX numbers of each fragment). YOUR LENS, ${l.title}: ${l.lens}

ALSO: the drafters listed "Texts to look at" in their reports (${DIR}drafter-T1-report.md to drafter-T8-report.md, the part at the top of each): for each item that concerns one of your blocks, say whether it stands, with the source.

NOTHING ABOUT REBREATHERS, CELLS, LIMITS OR PROCEDURES FROM YOUR MEMORY: a file and a line of the repository, or "no source". A point of wording, presentation or engineering is NOT a question for Arnaud (decision D20): he validates each wording himself on the sheet; your subject is what a text CLAIMS.

Final report (the field "report", plain text): first, the blocks where a text claims something that no source gives or that the code contradicts (TX, key, the sentence, what the sources say), most serious first; then the origins that do not hold; the "Shown" and "Placeholder" lines that are false; the drafters' items, one line each; how many blocks you read whole and how many "Shown" lines you verified in the code; for the lens that has it: his existing blocks, compared; "Questions for Arnaud": ONLY a diving point that a text raises and that no file answers, each with its TX number, short, in plain words (the main session filters them). In the structured answer: "serious" is the number of blocks of the first list.`

const CHECK_SCHEMA = { type: 'object', properties: {
  serious: { type: 'integer' }, blocks_read: { type: 'integer' },
  questions_for_arnaud: { type: 'array', items: { type: 'string' } }, report: { type: 'string' },
}, required: ['serious', 'blocks_read', 'questions_for_arnaud', 'report'] }

phase('Assemble')
const d = await agent(ASSEMBLE, { label: 'assemble:sheet', phase: 'Assemble', agentType: 'content-drafter', isolation: 'worktree', schema: ASM_SCHEMA })
if (!d) return { failures: ['the assembler returned nothing'] }
log(`assembly ended at ${d.end_commit} on ${d.branch} (stopped ${d.stopped})`)
if (d.stopped) return { failures: ['the assembler stopped'], assembler: d }
phase('Check')
const f = await agent(IMPL(d), { label: 'check:implementer', phase: 'Check', agentType: 'implementer', schema: IMPL_SCHEMA })
if (!f) return { failures: ['the implementer returned nothing'], assembler: d }
log(`implementer ended at ${f.end_commit} (check exit ${f.final_check_exit}, stopped ${f.stopped})`)
if (f.stopped || f.final_check_exit !== 0) return { failures: ['the implementer stopped or its check failed'], assembler: d, implementer: f }
phase('Domain')
const checks = await parallel(LENSES.map(l => () =>
  agent(CHECK(l, d, f), { label: `domain:${l.key}`, phase: 'Domain', agentType: 'domain-checker', isolation: 'worktree', schema: CHECK_SCHEMA })))
return {
  failures: checks.map((c, i) => c ? null : `domain-checker ${LENSES[i].key}: no result`).filter(Boolean),
  worktree: d.worktree, branch: d.branch, end_commit: f.end_commit,
  checks: checks.map((c, i) => c ? { lens: LENSES[i].key, serious: c.serious, blocks_read: c.blocks_read, questions: c.questions_for_arnaud.length } : null),
  note: 'The full reports are in the journal of the run: extract them to docs/step-7/reviews/app-texts-1/ (assembly-report.md, assembly-check-report.md, domain-check-measured.md, domain-check-outcome.md).',
}