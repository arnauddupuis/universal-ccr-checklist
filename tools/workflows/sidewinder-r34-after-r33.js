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
  name: 'sidewinder-r34-after-r33',
  description: "Arnaud's first remark on the first build (2026-12-09): on the Sidewinder sheet the breathing hose test (row R34) goes right after the mushroom valve check (row R33). One content-drafter moves the row in a worktree, one implementer makes the tests follow, one domain-checker compares the sheet with his words, then one device-tester builds the new package and photographs the steps. Four agents on Opus 5.5, one after the other.",
  phases: [
    { title: 'Sheet', detail: 'the row moved on the sheet, with its origin and its reading copy' },
    { title: 'Tests', detail: 'the whole check, and the tests that pin the old order' },
    { title: 'Domain check', detail: 'the sheet and the generated list against his words' },
    { title: 'Package', detail: 'the new release package and pictures of the steps on a device' },
  ],
}

// args: { main }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const HIS = `WHAT ARNAUD SAID. Arnaud, the domain expert, installed the first build of the application on his phone and wrote on 2026-12-09 (docs/step-7/chat-2026-12-09-sidewinder.md keeps his message whole, with the table of the steps as the build numbers them): "in the sidewinder checklist, step 25 should actually be just after step 22 (mushroom valve check verify gas circulation and breathing hose negative check verify that they are air tight)". In that build, step 22 is row R33 of docs/content/sidewinder.md ("Inspect mouthpiece, and perform mushroom valve check") and step 25 is row R34 ("Perform breathing hose positive and negative pressure test to ensure that loop hoses are not damaged"); between them the build shows R30 (step 23) and R31 (step 24), and the note R32 sits just before R34 on the sheet. His sentence is recorded, word for word, on the "Arnaud:" line of question Q47 of the sheet (about R34), which the main session wrote after the fact. THE CHANGE, AND NOTHING ELSE: row R34 moves to RIGHT AFTER row R33, before R30. Every other row keeps its place, its text, its tick, its values and its limits.`

const DRAFT = `You are called as the content-drafter of this project.

THE SHEET: docs/content/sidewinder.md (a unit sheet, the Sidewinder; its format is docs/content/FORMAT.md: read "Who may change a sheet", "The \`Arnaud:\` line and \`History:\`", the keys of a row block, the origins, and "What the script checks"). ITS SOURCE DOCUMENTS do not change and you read none again: this task applies ONE answer of Arnaud.

You work in a NEW git worktree of your own, cut from main at ${args.main}: check "git rev-parse --show-toplevel", "git branch --show-current" and that ${args.main} is an ancestor of your HEAD. You commit on the branch of your worktree only (new commits; never amend, never a merge, never a push, no git command that rewrites a file). You write nothing in the main checkout ${ROOT}. Your scratch folder: ${SP}sw4-draft (create it); nothing else under /tmp.

${NO_ADVISOR}

${HIS}

WHAT YOU DO, on the sheet:
1. Move the WHOLE block of row R34 (its heading "#### R34" and every line of it up to the next heading) to right after the block of row R33, before the block of R30. No line of the block is lost; no other block moves.
2. In the block of R34, say that its place was moved and why, in the form the format gives for a row that is not at the place of its source (read how row R33 does it: its line "Place: moved" with its origin "ANSWER Q36", and what its "Why" line says of its place): "Place: moved" with the origin "ANSWER Q47"; and one sentence added to its "Why" line that says where the row is and whose word put it there, with NO reason of your own: the reason is his sentence, which you may quote from Q47 word for word, and nothing more (you state nothing about rebreathers from yourself). If the block's "Arnaud:" line is empty it stays empty; the block's "Questions" line gains Q47 if the format asks a row to list the questions about it (read how R33 lists Q20 and Q36, or does not).
3. The block of R33 is NOT changed (its place is the same). If the format asks the block of the list (L1) or the head of the sheet to change when a row moves (the "Arnaud:" line of the list is emptied: it is already empty; "Last numbers" already says Q47), do exactly what it asks and nothing more.
4. Run "python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md": exit 0, with no new failure line (quote its output). Regenerate the reading copy: "python3 -I -B tools/content/sheet.py view docs/content/sidewinder.md docs/step-7/views/sidewinder.view.md". Run the tests of the content tools as tools/check.sh runs them (read tools/check.sh for the exact commands on tools/content/tests) and the generator ("python3 -I -B tools/content/generate.py folder docs/content <your scratch>/gen"): in the generated sidewinder.json, the row of R34 comes right after the row of R33 and before R30, and NOTHING ELSE differs from the file generated from main's sheet (generate both and show the diff of the two JSON files: only the place of one row).
5. Commit the sheet and its reading copy in ONE commit. You change no other file (no test, no file of lib/, no REQUIREMENTS.md, no questions list).

Your final answer: your worktree path and your branch; your commit; "git diff --stat ${args.main} HEAD"; the block of R34 as it is now, whole; the order of the row identifiers of list L1 from R29 to R38; the output of the sheet check; the diff of the two generated files in a few lines; what you were unsure of in the format, each with the line of FORMAT.md you followed; "Questions for Arnaud" (a diving question that no file answers, or "none").`

const TESTS = (d) => `You are called as the implementer of this project, for ONE SMALL TASK: the tests follow a change of the Sidewinder content sheet.

WHERE YOU WORK. You are NOT given a new worktree. Work in the worktree of the task: ${d.worktree} (branch ${d.branch}, at ${d.end_commit}: one commit of a content-drafter on top of main at ${args.main}). Start every Bash call with "cd ${d.worktree} &&"; check first "git rev-parse --show-toplevel", "git branch --show-current", "git status --short" (empty) and "git rev-parse --short HEAD" (${d.end_commit}). A new worktree has no packages and no generated code: tools/check.sh makes them. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}sw4-tests (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT}.

${HIS}
The content-drafter moved the row on the sheet and regenerated its reading copy (its report is at the end). The application reads the list from a file that tools/check.sh generates from the sheet: no file of lib/ knows the order of the rows.

WHAT YOU DO:
1. Run tools/check.sh. If it exits 0, there is nothing to correct: go to 3.
2. Each failure is read before it is touched. A test that fails BECAUSE it holds the old place of R34 or the old neighbours of R33 (a row expected right after R33, a number of a step typed in a test, an order of blockers, a picture of the list) is corrected to what the sheet now says, in its wrong lines only: the expected order is read from the sheet or from the generated file wherever the test can read it, and typed only where it was typed before; never an assertion weakened or removed; each changed line listed with its reason. A test that quotes REQUIREMENTS.md keeps its quote: REQUIREMENTS.md, line 207, has NOT changed (a sentence is proposed to Arnaud as W12 of docs/step-7/questions-for-arnaud.md and waits for his yes); you do not change REQUIREMENTS.md, the sheet, nor any file of lib/. ONE TEST IS KNOWN TO FAIL, and the main session has decided what it becomes (decision D75 of docs/step-7/decisions.md on main; an implementer before you stopped on it, rightly): test/rules/sidewinder_places_test.dart, the test of PRE-44 for the part "the mouthpiece and mushroom valve check, among the assembly steps". It asked MORE than its sentence: that the step RIGHT AFTER the mushroom valve step be the next Protec assembly step. The sentence says "among the assembly steps"; Arnaud has now put the breathing hose test (a KISS step, with no Protec place) right after it, by his answer Q47. The test becomes, for that part: the step right before the mushroom valve step is the Protec step that comes before it on the Protec sheet (as today); the NEXT STEP THAT HAS A PROTEC PLACE after it is the Protec step that comes after it on the Protec sheet (so it is still between its two Protec neighbours); and every step that stands between the mushroom valve step and that next Protec step is a row whose place was MOVED there by an answer of Arnaud: read from the sheet docs/content/sidewinder.md that the block of that row has "Place: moved" with an origin "ANSWER Q<n>" (the test reads the sheet for the Protec places already: read how). The title of the test says what it now proves; its quote of line 207 stays word for word. Show, in a copy, that the rewritten test still FAILS on three faults: the mushroom valve step moved after the next Protec step; a row with no "Place: moved" put between them; the Protec step before it changed. If another test of line 207 fails for the same reason, treat it the same way and say so; anything else that quotes REQUIREMENTS.md and fails: stop on it and report. The first check of your instructions may say that main is not an ancestor of this branch: main gained two commits of documents since the branch was cut, which is expected: go on. A failure that has nothing to do with the order is reported, not corrected.
3. One test must HOLD the new place, so that it cannot move back unseen: if none does (search the tests of the rules on the shipped files, for example test/rules/sidewinder_places_test.dart, and tools/content/tests), add ONE test beside the tests of the places of the Sidewinder rows: on the shipped Sidewinder file, the row of the breathing hose test comes right after the row of the mouthpiece and mushroom valve check; it quotes his sentence from Q47 of the sheet as its source, and names NO requirement of REQUIREMENTS.md (none says it yet). Show that it fails on the order of main (in a copy).
4. tools/check.sh exits 0 on your last commit, with a clean tree. Commit on this branch only (new commits; never amend, never a merge, no git command that rewrites a file).

Final report: tools/check.sh before (exit code, each failing test with its first lines) and after (last lines, exit code); your commits; git status --short; each test line you changed, with its reason; the test that holds the new place and what it printed on the old order; "python3 -I tools/gate.py M5", M6, M7 (last lines); anything you stopped on; "Questions for Arnaud" (or "none"). In the structured answer, end_commit is your last commit (or the drafter's if you committed nothing), and "stopped" is true ONLY if you stopped on a point that needs the main session.

THE REPORT OF THE CONTENT-DRAFTER:
${d.report}`

const DOMAIN = (d, t) => `You are called as the domain-checker of this project.

To check: ONE change of the Sidewinder content sheet, asked by Arnaud, and nothing else changed. The commit is ${t.end_commit} on the branch ${d.branch}, whose worktree is ${d.worktree} (its authors have finished: you read it there, READ ONLY: start every Bash call with "cd ${d.worktree} &&" and check "git rev-parse --short HEAD" first; you change no file anywhere and run no git command that changes anything; do not run tools/check.sh: it ran, and its generated files are there). The change is "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${t.end_commit}". Your scratch folder: ${SP}dc-sw4 (create it); nothing else under /tmp.

${NO_ADVISOR}

${HIS}

WHAT TO CHECK, one by one, each with a status (confirmed, with its source; differs, both quoted; not sourced):
(1) HIS WORDS: the "Arnaud:" line of Q47 of docs/content/sidewinder.md against his message in docs/step-7/chat-2026-12-09-sidewinder.md: character for character, with the form that docs/content/FORMAT.md asks for a chat answer. Nothing on the sheet says more than his words: the question of Q47, the "Why" line of R34 and any sentence added about the place state no reason that is not his.
(2) THE READING OF "step 22" AND "step 25": count the steps and the reminders of list L1 in the order of the sheet AS IT WAS at ${args.main} ("git show ${args.main}:docs/content/sidewinder.md"): the 22nd is R33 and the 25th is R34; say the text of each, and whether his own description fits each ("mushroom valve check", "breathing hose negative check").
(3) THE NEW ORDER: on the sheet and in the generated assets/checklists/sidewinder.json: R34 right after R33 and before R30; the order of every OTHER row unchanged (compare the list of the row identifiers before and after: one move); the block of R34 identical line for line but for the lines about its place; no other block of the sheet changed (the diff of the sheet, hunk by hunk).
(4) THE READING COPY docs/step-7/views/sidewinder.view.md matches the sheet (generate it again into your scratch folder and compare).
(5) REQUIREMENTS.md: unchanged by this commit; quote line 207 on the order of the merged Sidewinder list ("When the two documents order things differently the KISS order leads ... Two more steps are at their Protec place ...") and say plainly whether the new place of R34 is covered by a sentence of it or is a place that no sentence gives yet (then it rests on his answer Q47 alone, and W12 of docs/step-7/questions-for-arnaud.md proposes the sentence: read W12: does it say no more than his words).
(6) THE TESTS that changed: each changed line against the sheet; the test that holds the new place quotes his sentence and names no requirement.
(7) What a diver now reads around these steps, in order, from R29 to R35 with the notes between them (R32, R36): the texts in the order of the generated file; does a note now sit under another step than before (R32 is a note: under which step is it shown before and after).

Report: the items, each with its status and its source; "Must be corrected", "Should be corrected", "Remarks"; "Questions for Arnaud" (a diving question that no file answers, or "none"); one line: your verdict, "merge" or "do not merge yet".

THE REPORT OF THE IMPLEMENTER (trust none of its claims):
${t.report}`

const PACKAGE = (d, t) => `You are called as the device-tester of this project.

THE SITUATION. Arnaud, the domain expert, is testing the first build of the application on his phone during a trip. He asked for one change of the Sidewinder checklist: ${HIS}
The sheet was changed, the tests follow, tools/check.sh passed on ${t.end_commit}, and a domain-checker compared the change with his words. YOUR TASK: BUILD THE NEW RELEASE PACKAGE FROM THAT COMMIT, INSTALL IT ON A CLOUD DEVICE, AND PHOTOGRAPH THE STEPS THAT MOVED, so that the main session can look at the pictures before the package is given to him. You run no test and correct nothing; you NEVER connect to a phone.

THE CHECKOUT TO BUILD, AS IT IS: ${d.worktree} (tools/check.sh passed in it on ${t.end_commit}: its generated files are the right ones). Start every Bash call with "cd ${d.worktree} &&"; check first "git rev-parse --short HEAD" (${t.end_commit}) and "git status --short" (empty): if either differs, STOP and report. You change no file of it. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH); the Android SDK is /home/arnaud/Android/Sdk (adb in platform-tools, aapt2 and apksigner in build-tools/<version>/).

${NO_ADVISOR}

THE DEVICE. Genymotion Cloud through the genymotion skill (gmsaas is on PATH): Android 16, "gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package-3 --max-run-duration 90", then "gmsaas instances adbconnect <uuid>". ONE instance, named trip-dt-package-3. An instance named "demo-android-16" may be listed: IT IS NOT OURS: never touch it. First "adb shell wm dismiss-keyguard" and "adb shell svc power stayon true". ALWAYS STOP THE INSTANCE YOU STARTED, also if something fails or you give up, then "gmsaas instances list", quoted in your report.

YOUR SCRATCH FOLDER, yours alone: ${SP}dt-trip-package-3 (create it): one log per command, the pictures named NN-what.png, and index.md updated after each picture (LOOK at each picture with your Read tool before you write its line). Helpers that parse a uiautomator dump and tap a text were left by earlier testers in ${SP}dt-trip-package-2/ (ui.py, find.py, d.sh, shot.sh and others): read them and copy what helps. Nothing else is written under /tmp. Every value you type is INVENTED and you say so.

WHAT TO DO:
1. BEFORE THE BUILD (decision D70 (a) of docs/step-7/decisions.md): generate the checklist files again into your scratch folder ("python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen") and "cmp" each with the file of the same name in assets/checklists/: if one differs, STOP: no build. Say where the row of R34 sits in the generated sidewinder.json (the identifiers of the rows around it).
2. THE BUILD: "flutter build apk --release". The exit code, the last lines, the size and the sha256 of build/app/outputs/flutter-apk/app-release.apk; "aapt2 dump badging" (identifier, version, minSdk, targetSdk, label); "aapt2 dump permissions": every permission, quoted: the same list as docs/step-7/trip-release-package-2.md and NO android.permission.INTERNET: any difference is said FIRST; "apksigner verify --print-certs" (the debug key of this machine, the same certificate digest as in that document). Copy the package to ${SP}dt-trip-package-3/universal-ccr-checklist-trip-${t.end_commit}.apk and say its sha256 again.
3. ON THE DEVICE, at the normal text size: install it, start it, accept the disclaimer, add a unit of the Sidewinder model (an invented name), enter its three galvanic cells (an invented installation date a few weeks before today), start the "Predive Checklist" from the screen of the unit (Metric). Scroll to the steps numbered 20 to 27 and photograph them, one picture per screenful with an overlap, so that the number and the whole text of each of these steps can be read: say, from the pictures, the number and the text of each step from 20 to 27 in order (the step of the mushroom valve check and the step of the breathing hose positive and negative pressure test must be two steps in a row: say their numbers). One picture of the top of the run and one of the worksheet of the readings in air with one reading typed (the value visible in its field), to see that nothing else moved. Cancel the run from the menu of the bar.
4. Stop the instance.

YOUR REPORT (it is saved as a document of the project): points 1 and 2 with their commands, exit codes and quoted output (the package: path of the copy, size, sha256, signer; the permissions); the steps 20 to 27 as the device shows them, numbered, texts quoted; the index of the pictures; anything that looks wrong; the instance stopped, with the output of "gmsaas instances list"; "git status --short" of the checkout at the end; "Questions for Arnaud": none expected.`

const D_SCHEMA = {
  type: 'object',
  properties: {
    worktree: { type: 'string' }, branch: { type: 'string' }, end_commit: { type: 'string' },
    sheet_check_exit_code: { type: 'integer' },
    report: { type: 'string', description: 'the whole final answer, in markdown' },
  },
  required: ['worktree', 'branch', 'end_commit', 'sheet_check_exit_code', 'report'],
}
const T_SCHEMA = {
  type: 'object',
  properties: {
    end_commit: { type: 'string' }, check_exit_code: { type: 'integer' },
    stopped: { type: 'boolean', description: 'true ONLY if you stopped on a point that needs the main session' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['end_commit', 'check_exit_code', 'stopped', 'report'],
}
const V_SCHEMA = {
  type: 'object',
  properties: {
    verdict: { type: 'string', enum: ['merge', 'do not merge yet'] },
    report: { type: 'string', description: 'the whole report, in markdown' },
  },
  required: ['verdict', 'report'],
}

phase('Sheet')
const d = await agent(DRAFT, { label: 'content-drafter: row R34 of the Sidewinder sheet right after R33', phase: 'Sheet', agentType: 'content-drafter', isolation: 'worktree', schema: D_SCHEMA })
if (!d || d.sheet_check_exit_code !== 0) return { draft: d, tests: null, domain: null, pkg: null }
phase('Tests')
const t = await agent(TESTS(d), { label: 'implementer: the whole check, and the tests that pin the old order', phase: 'Tests', agentType: 'implementer', schema: T_SCHEMA })
if (!t || t.stopped || t.check_exit_code !== 0) return { draft: d, tests: t, domain: null, pkg: null }
phase('Domain check')
const v = await agent(DOMAIN(d, t), { label: 'domain-checker: the sheet and the generated list against his words', phase: 'Domain check', agentType: 'domain-checker', schema: V_SCHEMA })
if (!v || v.verdict !== 'merge') return { draft: d, tests: t, domain: v, pkg: null }
phase('Package')
const pkg = await agent(PACKAGE(d, t), { label: 'device-tester: the new package, and the steps 20 to 27 photographed', phase: 'Package', agentType: 'device-tester' })
return { draft: d, tests: t, domain: v, pkg }
