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
  name: 'trip-round-k13',
  description: 'What the review of the gate of M4 leaves (decision D100 (c)): the words "Nearing its end of life" are said of age limits that no source calls an end of life (the limit from the manufacture date; a solid state sensor): they take the neutral words of the notification, "Nearing an age limit"; and the tests that the reviews found missing. One implementer; then one reviewer and one domain-checker together; then one device-tester that builds the package, installs it over the package Arnaud has and photographs the warnings of a cell. Four agents on Opus 5.5.',
  phases: [
    { title: 'Round', detail: 'the words of a cell that nears an age limit; the missing tests' },
    { title: 'Review', detail: 'one reviewer and one domain-checker on the branch' },
    { title: 'Package', detail: 'the new release package, installed over his, the warnings of a cell photographed' },
  ],
}

// args: { main, before, has }   main: the commit of main the round is cut from; before: the document of the package before (docs/step-7/trip-release-package-11.md); has: the path of the package Arnaud has

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const PKG = 'io.github.arnauddupuis.universalccrchecklist'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, is on a dive trip and tests the application on his own phone, a Pixel 8a on Android 16 (a screen about 412 dp wide): the Sidewinder checklist, with galvanic cells. He has the package ${args.has} (the code of main). The gate of milestone M4 (units, cells, settings, the reminders of the age of the cells) was reviewed today and is met (decision D100 of docs/step-7/decisions.md: READ IT WHOLE; the reports are docs/step-7/reviews/m4-gate/review-a.md, review-b.md, domain-check.md). The review leaves one text that says more than its sources and a few missing tests: this round, K13, does them (D100 (c)), with what the review of the round K12 kept (decision D98 (b)).`

const SPEC = `WHAT IS BUILT (decision D100 (c) and D98 (b)):
(a) THE WORDS OF A CELL THAT NEARS AN AGE LIMIT. Today every such line starts with "Nearing its end of life" (lib/l10n/app_en.arb: cellAgeNearingInstallation, cellAgeNearingManufacture, cellAgeNearingInstallationNoDate, cellAgeNearingManufactureNoDate, cellAgeNearingNoLimit; chosen in lib/widgets/cell_age/cell_age_warnings.dart: verify where each is used, also by the run screen and by a record). THE SOURCES (quote them in the code comment and in the descriptions of the keys; NOTHING FROM MEMORY): REQUIREMENTS.md line 145: "The date of installation drives the end of life"; line 179: "We need to display a warning when the galvanic cells are nearing their end of life."; line 147 calls the limit from the manufacture date of a galvanic cell "purely argumentative"; line 151 gives a solid state sensor "a 5 year limit" and says nothing of an end of life. (Check each quote with grep -F: if one is not word for word in REQUIREMENTS.md, say it FIRST and quote the sentence that is there.) THE RULE NOW: the words "Nearing its end of life" are kept ONLY for a GALVANIC cell and its limit counted from the INSTALLATION date; every other limit that is neared (the limit from the manufacture date; any limit of a solid state sensor; a limit whose cell type or origin is not known to the line) says "Nearing an age limit" in their place, the rest of the sentence unchanged: "Nearing an age limit: on {date} it reaches {limit} from its manufacture.", "Nearing an age limit: on {date} it reaches {limit} from its installation." (a solid state sensor), "Nearing an age limit: it nears {limit} from its …" (no day), "Nearing an age limit." (no limit to name). These are the words that decision D62 (c) gave the title of the notification for the same reason ("{unit}: cell {position} nears an age limit"): the notification texts do not change. The lines of a limit REACHED ("Age limit reached: …") do not change. HOW THE CHOICE IS MADE is yours, with two conditions: no domain value is written in the code (the kind of a cell type, galvanic or solid state, and the date a limit counts from are already data of the generated cell types file and of what the rules return: the choice reads them, it never names a cell type by its identifier nor a limit by its number); and the seams and what the rules return do not change in meaning (if the line needs a fact that the rules do not hand it today, say which and how you pass it, FIRST in your report). New keys in the five .arb files (en, fr, de, es, pl), each with its description: "Draft, not validated by Arnaud: new wording", where it is shown, and its sources; the French, German, Spanish and Polish texts are drafts that follow the existing sentence of each language, with the same placeholders. TESTS: on the real shipped cell types (the fixtures of test/startup/home_cells_test.dart and of test/ui/cells/**), cells whose dates you choose inside the month before each limit: a galvanic cell from its installation: "Nearing its end of life: …" on the home screen, the screen of the unit and of the cell (and in a checklist, where the run screen shows it); the same galvanic cell from its manufacture date: "Nearing an age limit: … from its manufacture."; a solid state sensor from its installation: "Nearing an age limit: … from its installation."; each in the five languages for its placeholders; the notification texts unchanged (their tests pass unchanged). FAULTS (each must fail a test; quote what it printed): the old words for the manufacture limit; the old words for a solid state sensor; the neutral words for a galvanic cell from its installation.
(b) THE DRAFT NOTICE ON TWO SCREENS (review-b.md, finding 1; PLAT-21): one widget test per screen, the screen of a cell change (lib/ui/cells/change_cell_screen.dart) and the form of a cell, new or corrected (lib/ui/cells/cell_form_screen.dart): a unit whose sheets are not sealed shows the notice, a sealed one does not (as test/ui/cells/change_and_remove_test.dart does for the removal, about line 296), naming PLAT-21 beside its sentence of REQUIREMENTS.md. The faults 7a and 7b of that review must now fail.
(c) CELL-06 (review-b.md, finding 2): the two tests that hold its present behaviour ("present behaviour, not decided (R9)": test/ui/cells/cell_form_test.dart about line 208, test/data/repositories/units_repository_test.dart about line 689) name CELL-06 beside its sentence, without claiming more than they prove.
(d) A LEVEL EDITED AFTER A RUN IS CLOSED LEAVES ITS RECORD UNCHANGED (review-b.md, finding 3): that case in test/history/history_real_test.dart, next to the cell changed and corrected after the closing; its fault (the record judged with the levels of today) in a scratch copy: what it printed.
(e) PLAT-30 (review-a.md, finding 2): a repository test that loops over EVERY value whose unit is a pressure in every shipped checklist file, under the Imperial setting: each is stored and shown in bar; and one widget assertion on the run screen under Imperial that a pressure reads in bar.
(f) THE LENGTH OF THE WAIT OF A TIMER BUTTON (decision D98 (b) (1); docs/step-7/reviews/m5/round-k12-review.md, "Should be corrected" 1): in test/ui/run/parts/timer_no_press_test.dart, in the test of the wait after a failed write of the end: a press at TimedStepPart.noPressAfterChange minus one redraw (still inside the second) does nothing; a press at exactly noPressAfterChange is taken. A wait of half a second in a scratch copy must fail it.
(g) SMALL THINGS (D98 (b) (2) to (4)): the stale comment of lib/reminders/cell_reminder_facts.dart about line 70 ("the probe of the integration test": say what is true today); the About test sees a change of the lower margin of the draft notice (round-k12-review.md, "Should" 3); the six lines "This database has already been closed" printed by test/ui/run/run_join_on_data_test.dart and test/ui/run/sub_steps_test.dart: find their cause; if it is a test that closes its database before a pending read ends, correct the test; if it is a defect of lib/, STOP on that point and report it FIRST (do not hide the lines).
NOT IN THIS ROUND: the texts of a limit reached; the notification texts; a level, a number, a date rule; a content sheet; the order or the look of a screen; a version code.`

const FIX = `You are called as the implementer of this project, for ONE SMALL ROUND, K13 (decision D100 (c) of docs/step-7/decisions.md: read D100 whole, with D62 (c) and D98 (b)).

You work in a NEW git worktree of your own, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel", "git branch --show-current" and that ${args.main} is an ancestor of your HEAD. A new worktree has no packages and no generated code: tools/check.sh makes them (run it once before any change, and report its exit code; never two at the same time, and change no file while one runs). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-k13 (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most ONE copy of the project in it; delete the whole copy at the end.

${SITUATION}

RULES THAT HOLD: those of the rounds before, word for word: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (commits on your branch only, new commits, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS: an agent cut by the usage limit keeps only its commits; nothing from memory; THE SEAMS are not changed in signature or meaning; the wall tests never loosened; an existing test corrected in its wrong lines only, each listed with its reason; test/ui/screens_room_test.dart must pass; tools/check.sh at exit 0 on your last commit with a clean tree). You change no content sheet, no rule, no level, no value that a run records. BEFORE YOU BUILD ON A SENTENCE OF THIS BRIEF ABOUT WHAT THE CODE DOES, VERIFY IT IN THE CODE; if one is false, say it FIRST and build what the letter wants.

YOUR FILES: lib/l10n/app_*.arb (the keys of letter (a) only); lib/widgets/cell_age/** and the one place that hands it what it needs, if letter (a) asks for it (say which); the comment of lib/reminders/cell_reminder_facts.dart; the tests of test/** that the letters name and those that follow the new words (each changed line listed with its reason). If a letter needs another file of lib/, say which and why FIRST in your report.

${SPEC}

THEN LOOK AT YOUR OWN WORK (a test in your scratch folder that pumps the real screens on 412 x 915 with the Roboto of the Flutter SDK and writes PNG pictures: docs/step-7/reviews/m5/round-k5-report.md says how): the home screen with a unit whose three cells are: a galvanic cell inside the month before its limit from installation; a galvanic cell inside the month before its limit from manufacture; a solid state sensor inside the month before its limit from installation (if the shipped model lets a unit carry one: say what you found); at 100% and at 200%. LOOK at each with your Read tool and commit them into docs/step-7/trip-device-run/ as k13-home-100.png and k13-home-200.png.

Final report: tools/check.sh (before any change; on your last commit: last lines, exit code); your worktree, your branch, your commits; git status --short; a seam that you changed, FIRST (none is expected); a sentence of the brief that the code proved false, FIRST; each letter (a) to (g): done (commit, tests, each fault and what it printed) or not done and why; for letter (a): how the choice is made, the new keys with their five texts, every place that shows such a line; the pictures and what you saw in them; existing tests you corrected, each with its reason; "FOR THE DEVICE TESTER" (the dates to enter, counted from today, for each of the three cells to be inside its month); "Decisions taken"; "What I did not do"; "Questions for Arnaud" (a diving question that no file answers, or "none"). In the structured answer, end_commit is the SHORT hash (7 characters) of your last commit, and "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const REVIEW = (fix) => `You are called as the reviewer of this project.

You read ONE SMALL ROUND, K13. ${SITUATION}

If you say "merge", this commit becomes the next package that Arnaud installs on his phone during his trip. Say "do not merge yet" only for what makes a diver see or record something wrong, lose what he typed, or be unable to use a screen; everything else goes under "Should be corrected" (later).

Commit to read: ${fix.end_commit} (branch ${fix.branch}, cut from main at ${args.main}); the round is "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${fix.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first (never two at the same time); report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-k13 (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete the whole copy at the end. You start no device. NOTHING FROM MEMORY about rebreathers, cells or limits. A point of engineering or of presentation is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SPEC}

READ: decision D100; the report of the implementer, at the end of this brief (trust none of its claims); the pictures docs/step-7/trip-device-run/k13-*.png (LOOK at each with your Read tool and say what you see).

YOUR LENS: (1) EACH LETTER (a) to (g): done as the decision says; a test fails without it (plant the faults the letters name in your copy). (2) LETTER (a), EVERY PLACE A DIVER READS THAT A CELL NEARS A LIMIT, by your own probes on a real database seeded with the shipped files: the home screen, the screen of a unit, the screen of a cell, a checklist in progress, the record of a closed run, at 100% and 200%, in the five languages: for a galvanic cell from its installation, from its manufacture date, for both at once, for a solid state sensor, for a cell whose limit was edited by the diver, for a limit whose day is not decided: the exact line, against the rule of the letter; NOTHING ELSE of those lines moved (the level word, the date, the limit, "(edited)", the colour, what a screen reader hears, the order of the lines of a cell); the notification (title and text) unchanged. (3) NO DOMAIN VALUE IN THE CODE: how the choice is made: it reads the kind of the cell type and the origin of the limit from the data, names no cell type and no limit; the lint and the mechanical checks of gate 2 still pass; with an invented cell types file (a third kind of cell; a galvanic type with another limit) the choice still follows the rule. (4) A RECORD OF A RUN CLOSED BEFORE THIS ROUND: does a line that it shows change words? Say what is frozen and what is drawn with today's texts, and whether that is right. (5) NOTHING ELSE CHANGED: every hunk belongs to a letter; no seam; no rule; every changed line of an existing test, with its reason; none weakened. (6) Six faults of your own in what the round changed; for each, which test fails, or none.

Your report: tools/check.sh; your lens point by point, with the evidence and what you saw in each picture; "Must be corrected before the merge"; "Should be corrected" (later); "FOR THE DEVICE TESTER"; "Questions for Arnaud" (or "none"); your verdict. In the structured answer, verdict is "merge" or "do not merge yet", and report is your whole report.

THE REPORT OF THE IMPLEMENTER:
${fix.report}`

const DOMAIN = (fix) => `You are called as the domain-checker of this project.

${SITUATION}

The round K13 changed the words of a cell that nears an age limit. Commit to read: ${fix.end_commit} (branch ${fix.branch}). YOUR CHECKOUT: you are given a NEW git worktree of your own; read that commit there ("git checkout --detach ${fix.end_commit}" if your rules allow it; if they do not, read the files of that commit with "git show ${fix.end_commit}:<path>" and say so). You change no file and run no build.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}dc-trip-k13 (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. You start no device.

YOUR TASK, value by value, each with a status and its source; NOTHING FROM MEMORY: (1) every key of the five files lib/l10n/app_*.arb that the round added or changed ("GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${fix.end_commit} -- lib/l10n"): the English text against the sentences of REQUIREMENTS.md that its description quotes (grep -F each quote: word for word, with its line number) and against the rule of decision D100 (c) (1): "end of life" only for a galvanic cell and its limit from the installation date; then the French, German, Spanish and Polish texts: the same placeholders, no number and no unit added, the same meaning as far as you can tell (say which you cannot judge), and the same opening words as the neutral or the "end of life" form of that language elsewhere in its file. (2) the choice in the code (lib/widgets/cell_age/**): for each limit of each cell type of the generated cell types file (generate it into your scratch folder: "python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen"), which words a diver reads when the limit is neared: a table (cell type, limit, counted from, the words); is there a limit that gets "end of life" and is not the galvanic limit from installation, or the reverse? (3) every other text of the application that still says "end of life" (grep the five .arb files and docs/content/app-texts.md): where it is shown and whether its source says so.

YOUR REPORT, in markdown: the tables; "Differences" (each: where, what a diver reads, what the source says); "Questions for Arnaud" (a diving question that no file answers, or "none"). In the structured answer: differences (their number), report (your whole report).

THE REPORT OF THE IMPLEMENTER (trust none of its claims):
${fix.report}`

const PACKAGE = (fix, rv, dc) => `You are called as the device-tester of this project.

${SITUATION}

The round K13 is finished and reviewed: the commit ${fix.end_commit} of the branch ${fix.branch} becomes the next package that Arnaud installs. What a diver sees of it: the line of a cell that nears an age limit says "Nearing its end of life" only for a galvanic cell and its installation date, and "Nearing an age limit" for the other limits (decision D100 (c) of docs/step-7/decisions.md). YOUR TASK: BUILD THE RELEASE PACKAGE FROM THAT COMMIT, INSTALL IT ON A CLOUD DEVICE OVER THE PACKAGE HE HAS, AND PHOTOGRAPH THE POINTS BELOW, so that the main session can look at each picture before the package is given. You run no test and correct nothing; you NEVER connect to a phone. Every value you type is INVENTED and you say so; you state nothing about what a real cell reads.

THE CHECKOUT TO BUILD, AS IT IS: ${fix.worktree} (the worktree of the round; its implementer has finished; tools/check.sh passed on ${fix.end_commit} in it: its generated files are the right ones). Start every Bash call with "cd ${fix.worktree} &&"; check first "git rev-parse --short HEAD" (${fix.end_commit}) and "git status --short" (empty): if either differs, STOP and report. You change no file of it. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH); the Android SDK is /home/arnaud/Android/Sdk (adb in platform-tools, aapt2 and apksigner in build-tools/<version>/).

${NO_ADVISOR}

THE DEVICE. Genymotion Cloud through the genymotion skill (gmsaas is on PATH): Android 16, "gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package-12 --max-run-duration 90", then "gmsaas instances adbconnect <uuid>". ONE instance, named trip-dt-package-12. An instance named "demo-android-16" may be listed: IT IS NOT OURS: never touch it. First "adb shell wm dismiss-keyguard" and "adb shell svc power stayon true". ALWAYS STOP THE INSTANCE YOU STARTED, also if something fails or you give up, then "gmsaas instances list", quoted in your report.

YOUR SCRATCH FOLDER, yours alone: ${SP}dt-trip-package-12 (create it): one log per command, the pictures named NN-what.png, and index.md updated after each picture (LOOK at each picture with your Read tool before you write its line). The tester of the package before left its helpers and its notes in ${SP}dt-trip-package-11/ (if they are still there): read them and copy what helps (you change nothing there); READ ${args.before} (its report: how it made a unit, its cells and a run in the old package, and installed over). Nothing else is written under /tmp.

WHAT TO DO:
1. BEFORE THE BUILD (decision D70 (a)): generate the checklist files again into your scratch folder ("python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen") and "cmp" each with the file of the same name in assets/checklists/: if one differs, STOP: no build.
2. THE BUILD: "flutter build apk --release". The exit code, the last lines, the size and the sha256 of build/app/outputs/flutter-apk/app-release.apk; "aapt2 dump badging" (identifier, version, minSdk, targetSdk, label); "aapt2 dump permissions": every permission, quoted: the same list as ${args.before} and NO android.permission.INTERNET: any difference is said FIRST; "apksigner verify --print-certs" (the same certificate digest as in that document). Copy the package to ${SP}dt-trip-package-12/universal-ccr-checklist-trip-${fix.end_commit}.apk and say its sha256 again.
3. FIRST THE PACKAGE HE HAS, THEN THE NEW ONE OVER IT: install ${args.has} (a file of the main checkout: you read it, you change nothing there; say its sha256: e966f2a510bde7ca735885939dbeacd660f4029aa674f4880909ee760c79ea57 is expected); in it: the disclaimer; a unit of the Sidewinder model (an invented name); its THREE CELLS with INVENTED dates counted from today so that each is INSIDE THE MONTH BEFORE one limit (the report of the implementer, at the end of this brief, section "FOR THE DEVICE TESTER", gives the dates to enter; the limits are those the application shows on the screen of a cell, "Age limits": read them there, state none from memory): cell 1 a galvanic cell that nears its limit from the INSTALLATION date only; cell 2 a galvanic cell that nears its limit from the MANUFACTURE date only; cell 3 a solid state sensor that nears its limit from the installation date, if the form offers that kind (if not, a third galvanic cell with no date, and say so); a picture of the home screen, of the screen of the unit and of the screen of each cell IN THE OLD PACKAGE (every such line reads "Nearing its end of life: …" there); the "Predive Checklist" started (Metric), an invented location, left in progress (the home key). THEN "adb install -r" of the NEW package (quote "Success"; if Android refuses, SAY IT FIRST): the unit, its cells and the run in progress are still there.
4. THE WORDS, IN THE NEW PACKAGE (a picture of each, the line quoted whole from "uiautomator dump"): the home screen; the screen of the unit; the screen of each cell; the run in progress where it shows the ages of the cells: cell 1 reads "…Nearing its end of life: on <date> it reaches <limit> from its installation."; cell 2 reads "…Nearing an age limit: on <date> it reaches <limit> from its manufacture."; cell 3 (a solid state sensor) reads "…Nearing an age limit: on <date> it reaches <limit> from its installation.". Each: right, or wrong (what). The level word before it (Info), the date and the limit are the same as in the old package (compare with your pictures of point 3).
5. AT 200% ("adb shell settings put system font_scale 2.0", read back; back to 1.0 at the end, read back): the home screen and the screen of the unit: the lines whole, nothing cut. THEN IN FRENCH at 100% (the language in the settings of the application; back to the setting before at the end): the same three lines on the screen of the unit, quoted.
6. A TIMER STILL ALERTS: in the run in progress, the notifications allowed from a timed step and "adb shell appops set ${PKG} SCHEDULE_EXACT_ALARM allow" (leave the application and come back), the timer of the shortest timed step started, the home key, its end: the notification in the shade (a picture) and "adb shell dumpsys notification --noredact | grep -A 12 ${PKG}" quoted. IF NO NOTIFICATION IS POSTED, SAY IT FIRST.
7. Stop the instance.

YOUR REPORT (it is saved as a document of the project by the main session, so write it whole in your final answer, in markdown): "Results to read first"; the checkout; points 1 and 2 with their commands, exit codes and quoted output (the package: path of the copy, size, sha256, signer; the permissions); point 3 (the dates you entered and why; the install over: quoted; what was kept); the INDEX of the pictures whole; for EACH point of 4 to 6: what the screen shows, with the texts quoted, and one word: right, or wrong (what); "WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND"; what you could not do and why (this device draws no on-screen keyboard: say so); the instance stopped, with the output of "gmsaas instances list"; "git status --short" of the checkout at the end; "Questions for Arnaud": none expected.

WHAT THE REVIEWER OF THE ROUND SAID (for your information):
${rv.report}

WHAT THE DOMAIN-CHECKER SAID (for your information):
${dc ? dc.report : 'its report is missing'}

THE REPORT OF THE IMPLEMENTER:
${fix.report}`

const IMPL_SCHEMA = {
  type: 'object',
  properties: {
    worktree: { type: 'string' }, branch: { type: 'string' }, end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of your last commit' },
    check_exit_code: { type: 'integer' }, seam_changed: { type: 'boolean' },
    stopped: { type: 'boolean', description: 'true ONLY if you stopped before the end on a point that needs the main session' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['worktree', 'branch', 'end_commit', 'check_exit_code', 'stopped', 'report'],
}
const REVIEW_SCHEMA = {
  type: 'object',
  properties: {
    verdict: { type: 'string', enum: ['merge', 'do not merge yet'] },
    report: { type: 'string', description: 'the whole report, in markdown' },
  },
  required: ['verdict', 'report'],
}
const DOMAIN_SCHEMA = {
  type: 'object',
  properties: {
    differences: { type: 'integer' },
    report: { type: 'string', description: 'the whole report, in markdown' },
  },
  required: ['differences', 'report'],
}

phase('Round')
const fix = await agent(FIX, { label: 'implementer K13: the words of a cell that nears an age limit; the missing tests', phase: 'Round', agentType: 'implementer', isolation: 'worktree', schema: IMPL_SCHEMA })
if (!fix || fix.stopped || fix.check_exit_code !== 0) return { fix, review: null, domain: null, pkg: null }
phase('Review')
const [rv, dc] = await parallel([
  () => agent(REVIEW(fix), { label: 'reviewer: the round K13', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA }),
  () => agent(DOMAIN(fix), { label: 'domain-checker: the words of the round K13 against their sources', phase: 'Review', agentType: 'domain-checker', isolation: 'worktree', schema: DOMAIN_SCHEMA }),
])
if (!rv || rv.verdict !== 'merge' || !dc || dc.differences !== 0) return { fix, review: rv, domain: dc, pkg: null }
phase('Package')
const pkg = await agent(PACKAGE(fix, rv, dc), { label: 'device-tester: the package of the round K13, installed over his, the warnings of a cell photographed', phase: 'Package', agentType: 'device-tester' })
return { fix, review: rv, domain: dc, pkg }
