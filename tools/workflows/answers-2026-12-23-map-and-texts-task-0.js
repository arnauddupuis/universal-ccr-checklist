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
  name: 'answers-2026-12-23-map-and-texts-task-0',
  description: 'Map what each of Arnaud\'s answers of 2026-12-23 settles and changes (four read-only mappers, one domain-checker on their readings), and in parallel build Task 0 of the texts wave (the sheet tools grow: one implementer in a worktree, one reviewer). Seven agents.',
  phases: [
    { title: 'Map', detail: 'four read-only mappers, one per family of answers' },
    { title: 'Check', detail: 'one domain-checker: no reading wider than the question' },
    { title: 'Task 0', detail: 'the sheet tools grow: implementer, then reviewer' },
  ],
}

// args: { main }   main: the short hash of main when the run starts

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/home/arnaud/.claude/jobs/1e84495a/tmp/'
const QF = 'docs/step-7/questions-for-arnaud.md'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: Arnaud has asked that sub-agents never use it. Decide by yourself and report.`
const SAFETY = `THE SAFETY RULE OF THE PROJECT (its CLAUDE.md): a CCR diver's life depends on the checklist being right. Everything said about rebreathers, O2 cells, thresholds or procedures must be sourced: cite a file and location of the repository (REQUIREMENTS.md, a validated document of docs/, input_data/) for every domain claim. Never fill a gap from memory or by supposition: what is not sourced is an open question, returned in a list titled "Questions for Arnaud" (Arnaud is the domain expert; only the main session talks to him). Do not guess and do not pick a default. NOTHING ABOUT ANDROID FROM MEMORY either: docs/step-7/k14-research.md, the device reports docs/step-7/trip-release-package-*.md, the source of a plugin on this machine, each with file and line; what none says is "not sourced".`
const FEW = `Arnaud has asked for FEW questions (decision D20 of docs/step-7/decisions.md): a point of presentation or engineering is never a question for him; it is a point for the main session to decide, listed under "For the main session to decide" with your recommendation. A question for him is diving content only, short, in plain words, and never one he has already answered.`

const SITUATION = `THE SITUATION. The project is ${ROOT} (a Flutter application: a digital pre-dive checklist for Closed Circuit Rebreather divers; REQUIREMENTS.md is the source of truth; docs/HANDOFF.md says where the project stands). Arnaud came back from a dive trip where he tested the first build. On 2026-12-23 he was given one batch of questions at the top of ${QF} and answered there, and went on to answer most of the older questions of the same file: "git diff ac7e9c8 3043f2b -- ${QF}" shows EVERY answer he wrote that day (43 "Arnaud:" lines). The header of that file says: "I do not know" is a valid answer: the point then stays open. Silence accepts nothing. THE RULE FOR READING AN ANSWER (he stated it sharply on 2026-12-06 when a wider reading was proposed to him: "I answered your question only ... You were asking about solid state sensors and I answered **that** question."): an answer covers EXACTLY the question that was asked, with his words as typed, and nothing wider. Where a question had several parts and his words answer some, the others stay open. Where his words say something else than what was asked, the point stays open and his words are kept as a fact he gave.`

const MAP_FORM = `FOR EACH OF YOUR LABELS, one section, in this order:
1. THE QUESTION as it stands in the file (its line number; quote its asking sentences exactly; do not shorten what is asked).
2. HIS WORDS, exactly as typed, whole (typos included).
3. VERDICT, one of: SETTLES (every part asked is answered) / PARTLY (say which part is answered and which is not) / DOES NOT SETTLE (say why: "I do not know", "I don't understand", or words about something else). Then, in one sentence, THE NARROWEST TRUE READING of his words. Then what is NOT covered and must not be built on.
4. WHAT STANDS TODAY, with file and line: the sentence of REQUIREMENTS.md concerned; what docs/step-7/decisions.md decided meanwhile for this point (grep the label; say whether his answer AGREES with the decision or OVERRULES it); the rule in docs/step-7/rules.md and its open points; the content sheets (docs/content/*.md: the blocks and questions that waited for this answer; docs/content/FORMAT.md says how a sheet takes a general answer); the code (lib/) and the tests that hold today's behaviour; the requirement identifiers concerned ("python3 -I tools/gate.py M5", M6, M7 and the others list what is proven; docs/step-7/gates.md).
5. WHAT CHANGES: (a) REQUIREMENTS.md: the exact line concerned, and, ONLY where he has not already said yes to an exact sentence, a PROPOSED sentence built from the question plus his words and nothing else (do not number it; the main session gives it a label and asks his yes: REQUIREMENTS.md is never edited before his yes); where he said yes to an exact proposed sentence, say so and quote the sentence to write. (b) the content sheets: which block, which line, which "Arnaud:" line receives his words (only the main session writes those lines: you list them). (c) the documents (rules.md, requirements-findings.md, cell-reminders.md, the plan). (d) the code: the files and what they must do; (e) the tests; (f) which requirement of which gate it proves or unblocks. Or "NOTHING CHANGES: the application already does this", with the file, the line and the test that proves it.
6. SIZE (small: under a day of an agent; medium; large) and THE OTHER LABELS THAT TOUCH THE SAME FILES (for the cut into rounds: two agents never write the same file at the same time).
At the end: a table of all your labels (label | verdict | changes code yes/no | changes REQUIREMENTS.md yes/no | size | files); "For the main session to decide"; "Questions for Arnaud" (only what his answers leave open AND that is diving content; for a point he said he did not understand, propose the question again in simpler words with a concrete example, or say that the point is already decided elsewhere and need not be asked: check the decisions first).
Do not paste long file contents: locate and conclude. You change no file.`

const FAMILIES = [
  { key: 'run', title: 'the run, the timers, the record',
    labels: 'R15, R16, R17, R18, R6, R5, R3, U3, F19, F9',
    hints: `POINTS TO CHECK, not conclusions: R17: the question has two halves (what can be turned off; whether opening Android's settings is enough or switches inside the application): which did he answer; and can "both cannot be OFF at the same time" be held at all if the sound and the vibration are changed in Android's own settings of the notification channel (docs/step-7/k14-research.md, docs/step-7/cell-reminders.md, the plugin's source; decision D86)? R18: where the default of 6 hours and the general rule live (docs/content/cell-types.md, the general rules GR; decision D91), and what "up to 24h" bounds. R3: his words are "in feet"; is the figure in feet for "3 m" given anywhere (it must not be invented)? U3: read his sentence word by word: what exactly is the exception, and what does the application do today with a third decimal (decision D21, lib and tests)? F19 against the "/ .21" column question Q3 of docs/content/cell-types.md. R16: which warning, recorded where, by which rule of rules.md, and what the gate of M7 needs. R15: is anything to change, or does the test of today already hold it. R6 and F9: what the application does today.` },
  { key: 'cells', title: 'cells, levels, past checklists',
    labels: 'R2, R14, the question "After Q15 of the sheet of the application\'s texts", R4, R8, R9, R10, R11, R12, F14',
    hints: `POINTS TO CHECK, not conclusions: R2: the question asks which installation date a cell created for a past checklist gets; do his words answer that, or do they correct the date of the example? Does his answer to R14 cover it? What do CHK-32 (gate M5) and the plan need before the cells of a past checklist can be built? After Q15: three things were asked; which are answered; what does CHK-47 (gate M7) still need? R4: compare the consequence of his "yes it does" with rule R13 of docs/step-7/rules.md and test/cells/warning_dates_test.dart (a run in the past): is the age judged at the date of the checklist or today, and what does his yes mean for the example of the question (9 months at the date, 18 months today)? State both readings if his words allow two. R8: "I'm not sure, I think it's the new one." R10: (b) has two halves. R11: (a) "yes" to "does the application refuse some numbers, or warn": which, and with which bounds? F14: he wrote "a level that each cell carries" (the question said "each cell type"); record as typed, and say what each reading would change; (b) "no (it shoud be 5 years to remain consistent)": against REQUIREMENTS.md lines on the solid state sensor and docs/content/cell-types.md (the levels LV, the questions Q1 to Q4 of that sheet, which waited for F14 and F19: say what each of Q1 to Q4 can now be given and how FORMAT.md lets a sheet take a general answer). R9 and R12: the level words "a warning", "warning" against the three levels of REQUIREMENTS.md.` },
  { key: 'interface', title: 'the interface, the start, the build',
    labels: 'U2, U4, U5, U6, U7, U8, U9, U11, U14, R1, F8, N2.12',
    hints: `POINTS TO CHECK, not conclusions: most of these may be "NOTHING CHANGES": prove it with the file, the line and the test. U8: the question holds a point "which word do divers use for rebreather in ..."; what does "that's correct" confirm? U9 and U14 against decision D10 and the questions Q26 and Q27 of docs/content/app-texts.md (Q27 waited for U14). U11: what exists today (a NOTICE file, the About screen, the headers of the source files; "The copyright owner is Arnaud Dupuis." in REQUIREMENTS.md), and what "both, starting 2026, yes for the Apache header" asks, file by file kind (Dart, Python, shell, Kotlin, Gradle, generated files excluded). U5: "themes that resemble Unabara's themes (park that for later)": record, nothing built; say where a parked point of his is kept. F8: he wrote "I don't understand the question."; is the point already decided (decisions D30, D32, docs/step-7/seeding.md on the draft notice and the three sheets)? If it is, say that it need not be asked again. N2.12: where the O2ptima value lives (the sheets of 2026-12-04, docs/step-3 or docs/step-2 transcriptions) and what records his answer. R1: what it allows.` },
  { key: 'sheets', title: 'the content sheets and the sentences of REQUIREMENTS.md',
    labels: 'F1, F6, F10, F11, F12, F18, F21, F22, F23, F24, W1 to W4 (four points), W8, W12, and the points still EMPTY: F16, F17, the note R32 (the last line of the batch section)',
    hints: `POINTS TO CHECK, not conclusions: W8 and W12: he said yes to an exact sentence: quote the sentence, the line of REQUIREMENTS.md, and list everything that quotes the old sentence character for character (the "REQ" origins of docs/content/*.md, the tests that quote REQUIREMENTS.md, tools/gate.py and docs/step-5/research/requirements-trace.md, docs/step-7/requirements-findings.md), because changing REQUIREMENTS.md is a checked change (tools/workflows/w11-requirements.js and w9-f2-r13-answers.js are how it was done before). W1 to W4: read docs/step-7/requirements-findings.md, section 3, and his four answers one by one: W1 gives words; W2 and W4 say to change a number ("change the 3 to 4...", "The correct 2 and put 3 instead..."): which number in which sentence, and is that unambiguous; W3: "I don't understand: outside the upper limit is still outside the range, is it not?": explain the point again in simpler words with an example, or say that it is settled by a later answer (REQUIREMENTS.md line 127, his "Rule a" to F25, docs/content/FORMAT.md line 77). F1, F6, F18, F21 to F24: which already match what docs/content/sidewinder.md and FORMAT.md do (several were first answered on the Sidewinder sheet: Q5, Q34, Q39), and what they change for the units not yet drafted. F10, F11, F12: what they allow (F12: an "ok" in the chat recorded by the main session; FORMAT.md lines 189 to 210). The EMPTY ones: say what waits for each and whether anything of the next milestones is held by it.` },
]

const MAP_SCHEMA = { type: 'object', properties: {
  map: { type: 'string', description: 'the whole map, Markdown' },
  table: { type: 'array', items: { type: 'object', properties: {
    label: { type: 'string' }, verdict: { type: 'string', enum: ['SETTLES', 'PARTLY', 'DOES NOT SETTLE', 'EMPTY'] },
    changes_code: { type: 'boolean' }, changes_requirements: { type: 'boolean' },
    size: { type: 'string' }, files: { type: 'string' }, one_line: { type: 'string' } },
    required: ['label', 'verdict', 'changes_code', 'changes_requirements', 'size', 'files', 'one_line'] } },
  questions_for_arnaud: { type: 'array', items: { type: 'string' } },
}, required: ['map', 'table', 'questions_for_arnaud'] }

const mapPrompt = (f) => `You are a read-only planning agent on the project Universal CCR Checklist. You change no file. Your product is ONE MAP of a family of Arnaud's answers: ${f.title}.

${SAFETY}

${FEW}

${NO_ADVISOR}

${SITUATION}

YOUR LABELS (find each in ${QF}; read the whole question and his whole answer there): ${f.labels}.

${f.hints}

${MAP_FORM}

If you need a scratch folder: ${SP}map-${f.key} (create it; delete it at the end). Never write under /tmp nor in the repository. The generated checklist files of the main checkout (assets/checklists/) may be old: do not judge from them; read the sheets. Run no flutter command and no tools/check.sh: another agent is building in a worktree.`

const CHECK_SCHEMA = { type: 'object', properties: {
  report: { type: 'string' },
  findings: { type: 'array', items: { type: 'object', properties: {
    label: { type: 'string' }, status: { type: 'string', enum: ['OK', 'WIDER THAN ASKED', 'MISQUOTE', 'UNSOURCED DOMAIN CLAIM', 'MISSED PART'] },
    what: { type: 'string' } }, required: ['label', 'status', 'what'] } },
}, required: ['report', 'findings'] }

const checkPrompt = (maps) => `You are called as the domain-checker of this project. You report only; you change no file.

${NO_ADVISOR}

${SITUATION}

Four read-only agents have each mapped a family of his answers of 2026-12-23: for each label, the question, his words, a verdict (SETTLES / PARTLY / DOES NOT SETTLE), the narrowest true reading, and what would change. The main session will cut code rounds and propose sentences for REQUIREMENTS.md from these maps. YOUR ONE LENS: IS ANY READING WIDER THAN THE QUESTION THAT WAS ASKED, OR THAN HIS WORDS? For EVERY label of the four maps (and check that no answer of "git diff ac7e9c8 3043f2b -- ${QF}" is missing from them): (1) compare the quoted question and the quoted answer with the file, character for character: a difference is a MISQUOTE; (2) is the verdict right: a part of the question that his words do not answer and that the map treats as answered is a MISSED PART; (3) does "what changes" or a proposed sentence for REQUIREMENTS.md say more than the question plus his words give (a wider scope, another cell type, another unit, a number he did not give, a level he did not name, a default picked for him): WIDER THAN ASKED, with the words that go too far and the narrow wording; (4) every domain value or sentence in the map (a level, a limit, a duration, a unit conversion) has a source in the repository with file and line, and the source says it: else UNSOURCED DOMAIN CLAIM. A point of engineering or presentation is not your subject. One finding line per label, "OK" included, then a short report: the findings that must be corrected before anything is built, first. "Questions for Arnaud": only if a map missed one that his answers leave open (diving content only).

THE FOUR MAPS:

${maps.map((m, i) => `===== MAP ${i + 1}: ${FAMILIES[i].title} =====\n${m ? m.map : '(THIS MAPPER RETURNED NOTHING: say so first)'}`).join('\n\n')}`

// ---------- Track B: Task 0 of the texts wave ----------

const T0_SPEC = `WHAT IS BUILT: TASK 0 OF THE WAVE OF THE APPLICATION'S TEXTS (decision D115 (c) of docs/step-7/decisions.md: READ IT WHOLE, with D110 (e); the map of the wave is docs/step-7/reviews/app-texts-1/map.md: READ IT WHOLE, its sections 1, 2, 3 and 5 are your specification, option B2). The wave will put every text of lib/l10n/app_en.arb (653 keys) on the content sheet docs/content/app-texts.md, one block per key, so that Arnaud validates them; today the sheet holds TX1 to TX19. Task 0 makes the sheet format and its tools able to hold them, BEFORE any drafter writes a block:
(a) A SECOND PART OF app-texts.md, "## Interface texts", placed after "## Texts" and before "## Questions for Arnaud": the same block form ("### Text TX<n>"), the same TX numbering as the first part (one sequence over both parts; "Last numbers" and check 7 as today). THE GENERATOR DOES NOT CARRY THE BLOCKS OF THIS PART: assets/checklists/app-texts.json stays BYTE FOR BYTE what it is today (a test holds it against the file generated before your change); no kept file, no schema version, no format version of the checklist files moves; no Dart file changes.
(b) A "Key" LINE on a Text block of either part, naming ONE key of lib/l10n/app_en.arb: optional in "## Texts", REQUIRED in "## Interface texts"; a key is named at most once in the sheet; the key must exist in app_en.arb (the checker finds that file the way it finds the other files it reads: FORMAT.md line 37).
(c) A TEXT OF THE NEW PART MAY BE AN ICU MESSAGE as the ARB writes it (17 ARB texts are plurals, for example "{count, plural, =1{1 month} other{{count} months}}"): check 3 reads the ARGUMENTS of the message as its placeholders (count here), not every brace group; a "Placeholder" line per argument, as for a plain text. In "## Texts" nothing changes (those texts enter the generated file, whose decoder refuses such names).
(d) A "Shows" of a row or of a worksheet definition NEVER names a block of the new part (a check, with its failure name).
(e) THE READING COPY (tools/content/sheet.py view; docs/step-7/views/app-texts.view.md) shows both parts, the key of each block, and each form of a plural text on its own line.
(f) THE TIE, ONE TEST in tools/content/tests (it runs in seconds, without Flutter), on the real files: every block with a Key: its Text equals the English text of that key in lib/l10n/app_en.arb CHARACTER FOR CHARACTER, and its placeholders are those of the ARB text; the differences known today are an explicit list in the test, each with its reason (the map says TX1 and disclaimerText differ: the application shows one sentence, TX1 has four, and a later code round corrects it: decision D115 (c) (4)); an entry of that list that no longer differs FAILS the test. THE COMPLETENESS HALF ("every key of app_en.arb is named by exactly one block") is written now and held by an explicit list of the keys that have no block yet, in a file of tools/content/tests that the test reads: a key in that list that HAS a block fails, a key with no block that is NOT in the list fails; the assembly of the wave will empty it.
(g) THE "Key" LINE ON THE EXISTING BLOCKS: add it to the blocks TX1 to TX19 that have a key (the map, section 2, gives the pairs; VERIFY each in the code; TX7 has two keys in the application: it takes closingAbortedOutcome, and historyOutcomeAborted will get a block of its own in the new part, by the drafters: one block per key, decision D115 (c) (2); TX10 to TX12 have no key). NOTHING ELSE of docs/content/app-texts.md changes: no text, no "Shown", and NEVER an "Arnaud:" line, a "History:" line or a question block: "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} HEAD -- docs/content/app-texts.md" shows only added "Key" lines (and the empty new part with its heading, if the format wants the heading present). The reading copy is regenerated in the same commit.
(h) docs/content/FORMAT.md says all of it where its rules stand (the part, the Key line, the ICU reading, the new checks with their numbers and failure names, the key table at the end), and docs/step-7/checklist-format.md, "The generator", says that the part is not carried. EVERY NEW FAILURE OF THE CHECKER HAS ITS TEST (FORMAT.md line 18).
NOT IN THIS TASK: any new Text block; any wording; any ARB file; any Dart file; the French; REQUIREMENTS.md.`

const T0_IMPL_SCHEMA = { type: 'object', properties: {
  first_check: { type: 'string', description: 'the last lines and the exit code of tools/check.sh run FIRST, on the untouched checkout' },
  end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of the last commit' },
  branch: { type: 'string' }, worktree: { type: 'string' },
  final_check_exit: { type: 'integer' }, stopped: { type: 'boolean' }, report: { type: 'string' },
}, required: ['first_check', 'end_commit', 'branch', 'worktree', 'final_check_exit', 'stopped', 'report'] }

const T0_IMPL = `You are called as the implementer of this project, for ONE TASK in your own new git worktree, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel" (your worktree, not ${ROOT}), "git rev-parse --short HEAD" (${args.main}) and "git status --short" (empty): if one differs, STOP and report. Create the branch app-texts-task-0 in your worktree ("git checkout -b app-texts-task-0") and commit on it only.

FIRST, BEFORE ANY EDIT: a new worktree has no packages and no generated files: run "timeout 3000 tools/check.sh" once, in the FOREGROUND, and note its last lines and its exit code: it also tells the main session whether main is green after the merge of this morning (it must exit 0; if it does not, report the failing tests FIRST and go on only if they do not concern your files). Then copy assets/checklists/app-texts.json to your scratch folder: it is the file your change must leave byte for byte.

EVERY LONG COMMAND IN THE FOREGROUND WITH A TIME LIMIT ("timeout 3000 tools/check.sh"; "timeout 600 python3 -I -B -m unittest discover -s tools/content/tests"; "timeout 600 /home/arnaud/Local_Installs/flutter/bin/flutter test <file>"), never as a background command that you wait on: a hung test cost a round half an hour this morning. Never two tools/check.sh at the same time, and change no file while one runs. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}app-texts-task-0 (create it). Write nothing under /tmp, nothing in the main checkout ${ROOT}, nothing in another worktree. At most ONE copy of the project in it (for the faults you plant); delete the whole copy at the end.

RULES THAT HOLD: those of the rounds before: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (new commits only, never amend, never a merge, never a push, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS: a usage limit of the account may cut you, and only what is committed is kept; an existing test corrected in its wrong lines only, never an assertion weakened, each listed with its reason; the wall tests never loosened; tools/check.sh at exit 0 on your last commit with a clean tree before you report). The safety rule of the project holds: nothing about rebreathers, cells, thresholds or procedures from memory; this task writes no sentence that a diver reads. BEFORE YOU BUILD ON A SENTENCE OF THIS BRIEF OR OF THE MAP ABOUT WHAT THE CODE DOES, VERIFY IT IN THE CODE; if one is false, say it FIRST in your report and build what the letter wants.

YOUR FILES: tools/content/sheet.py, tools/content/generate.py, tools/content/tests/** (new files included), docs/content/FORMAT.md, docs/step-7/checklist-format.md ("The generator" only), docs/content/app-texts.md (letter (g) only), docs/step-7/views/app-texts.view.md (regenerated), tools/check.sh only if the new test needs a line there (say why). No file of lib/, test/, integration_test/, android/, assets/.

${T0_SPEC}

Plant at least five faults in your copy and report which test fails for each (the generator carrying a block of the new part; a Key named twice; a Key that is not in app_en.arb; a block of the new part without a Key; a Text that differs from its ARB text by one character; a "Shows" naming a block of the new part; a plural text whose argument has no Placeholder line).

Final report (the field "report", plain text): a sentence of this brief or of the map that the code proved false, FIRST; the first tools/check.sh (last lines, exit code); tools/check.sh on your last commit (last lines, exit code); the worktree path, the branch, your commits; "git status --short"; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.main} HEAD" whole; "cmp" of assets/checklists/app-texts.json against the copy of the start; each letter (a) to (h): done (commit, tests, each fault and what it printed) or not done and why; the exact form a drafter must give a block of the new part (a model block, plain and plural); how the list of keys without a block is to be emptied by the assembly; "Decisions taken"; "What I did not do"; "Questions for Arnaud": none is expected. "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const T0_REVIEW_SCHEMA = { type: 'object', properties: {
  verdict: { type: 'string', enum: ['merge', 'do not merge yet'] }, report: { type: 'string' },
}, required: ['verdict', 'report'] }

const T0_REVIEW = (fix) => `You are called as the reviewer of this project. You read ONE TASK that another agent wrote and has finished: the commits ${args.main}..${fix.end_commit} of the branch ${fix.branch}.

YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" (your worktree, not ${ROOT} and not ${fix.worktree}) and "git rev-parse --short HEAD" (${fix.end_commit}). A new checkout has no packages and no generated files: run "timeout 3000 tools/check.sh" in it once, first, in the FOREGROUND (never two at the same time); report its last lines, its exit code, and "git status --short" before and after. Every long command in the foreground with a time limit, never a background command you wait on. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-app-texts-task-0 (create it). Write nothing under /tmp, nothing in the main checkout nor in another worktree. At most one copy of the project in it; delete the whole copy at the end. A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${T0_SPEC}

If you say "merge", eight drafters will write 636 blocks in the form this task defines, and Arnaud will validate them one by one: a hole in the checker or in the tie is found then, at a high price. Say "do not merge yet" for: a generated file that is not byte for byte the one of ${args.main} (generate both and cmp: app-texts.json, cell-types.json, sidewinder.json); a kept file, a schema or a format version that moved; an "Arnaud:" or "History:" line or a question block of docs/content/app-texts.md that changed (read "git diff ${args.main} ${fix.end_commit} -- docs/content/app-texts.md" line by line); a tie that can pass while an ARB text and its block differ; a new failure of the checker with no test; a rule of FORMAT.md that the checker does not hold or holds otherwise. Everything else goes under "Should be corrected (later)".

YOUR LENS: (1) each letter (a) to (h), by your own probes on fragments you write in your copy (a block of the new part, plain, with placeholders, plural with one and with two arguments, a select; the Key missing, twice, unknown; a "Shows" naming it; numbers with a hole; the part placed before "## Texts"; a block of "## Texts" given an ICU text: refused?). (2) THE TIE: plant six faults of your own (an ARB text changed by one character, by a trailing space, by a non-breaking space; a placeholder renamed; a key removed from app_en.arb; a block added without removing its key from the list of keys without a block; the known difference of TX1 made equal): which test fails for each, or none. (3) FORMAT.md read as a drafter would: can a block be written from it alone, without reading sheet.py? Write the model block you would give a drafter. (4) NOTHING ELSE CHANGED: every hunk belongs to a letter; no file of lib/, test/, integration_test/, android/, assets/. (5) The time the new tests take.

Final report (the field "report", plain text): a sentence of the brief or of the implementer's report that the code proved false, FIRST; your verdict; tools/check.sh (last lines, exit code, git status before and after); "Must be corrected before the merge" (file and line, the case, the correction); "Should be corrected (later)"; your probes, case by case; your faults and what caught each; the model block for a drafter; "Questions for Arnaud": none is expected.

THE IMPLEMENTER'S REPORT:
${fix.report}`

// ---------- the run ----------

const trackA = async () => {
  const maps = await parallel(FAMILIES.map(f => () =>
    agent(mapPrompt(f), { label: `map:${f.key}`, phase: 'Map', agentType: 'Plan', schema: MAP_SCHEMA })))
  const lost = maps.map((m, i) => m ? null : FAMILIES[i].key).filter(Boolean)
  if (lost.length) log(`MAPPERS LOST: ${lost.join(', ')}`)
  const check = await agent(checkPrompt(maps), { label: 'check:readings', phase: 'Check', agentType: 'domain-checker', schema: CHECK_SCHEMA })
  return { maps, lost, check }
}

const trackB = async () => {
  const fix = await agent(T0_IMPL, { label: 'task0:implementer', phase: 'Task 0', agentType: 'implementer', isolation: 'worktree', schema: T0_IMPL_SCHEMA })
  if (!fix) { log('TASK 0: the implementer returned nothing'); return { fix: null, review: null } }
  log(`Task 0: implementer ended at ${fix.end_commit} (check exit ${fix.final_check_exit}, stopped ${fix.stopped})`)
  if (fix.stopped || fix.final_check_exit !== 0) return { fix, review: null }
  const review = await agent(T0_REVIEW(fix), { label: 'task0:reviewer', phase: 'Task 0', agentType: 'reviewer', isolation: 'worktree', schema: T0_REVIEW_SCHEMA })
  return { fix, review }
}

const [a, b] = await parallel([trackA, trackB])
return {
  failures: { mappers_lost: a ? a.lost : 'TRACK A LOST', check_lost: !(a && a.check), task0_impl_lost: !(b && b.fix), task0_review_lost: !(b && b.review) },
  tables: a ? a.maps.map((m, i) => ({ family: FAMILIES[i].key, table: m ? m.table : null, questions_for_arnaud: m ? m.questions_for_arnaud : null })) : null,
  check: a ? a.check : null,
  task0: b ? { first_check: b.fix && b.fix.first_check, end_commit: b.fix && b.fix.end_commit, branch: b.fix && b.fix.branch, worktree: b.fix && b.fix.worktree, final_check_exit: b.fix && b.fix.final_check_exit, stopped: b.fix && b.fix.stopped, verdict: b.review && b.review.verdict } : null,
  note: 'The full maps, the implementer report and the review are in the journal of the run (each agent result): extract them to docs/step-7/reviews/answers-2026-12-23/ and docs/step-7/reviews/app-texts-1/.',
}