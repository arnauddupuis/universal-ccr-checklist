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
  name: 'after-trip-wave-2-f',
  description: 'Milestone M5, what the trip build left out, wave 2, task F (decision D91): the hours and minutes of row R22 of the Sidewinder list ("Note surface interval before this dive") can be entered, saved, shown in a record and counted by the completion; stored as a whole number of minutes. One implementer, then a reviewer and a domain-checker, on Opus 5.5.',
  phases: [
    { title: 'F', detail: 'the hours and minutes of a value: the save, the field, the record' },
    { title: 'Review', detail: 'one reviewer and one domain-checker' },
  ],
}

// args: { main }   the commit of main the task is cut from

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M4 = 'docs/step-7/reviews/m4/'
const M5 = 'docs/step-7/reviews/m5/'
const PKG = 'io.github.arnauddupuis.universalccrchecklist'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const MAP = 'docs/step-7/reviews/m5/after-trip-map.md'

const SITUATION = `THE SITUATION. REQUIREMENTS.md is the source of truth. Milestones M5 (running a checklist), M6 (timers, the linearity worksheet) and M7 (completion, abort, history) were built as a "trip build", cut to what a dive trip of Arnaud, the domain expert, needed (decisions D60 to D85 of docs/step-7/decisions.md; D61 (k) lists what was cut). He tests that build on his phone now (a Pixel 8a, Android 16, about 412 dp wide; the Sidewinder checklist). ${MAP} is the map of what those milestones still owe before their gates: 15 requirements that no test proves, each with its sentence and what it takes. Its first wave is on main (decisions D86 to D89: sub-steps that can be ticked, the offer to redo the positive check, the About screen of a list). Decision D90 cut its second wave; task E (the reminder lists) is being built in another worktree right now; decision D91 is the specification of task F: the hours and minutes of row R22 of the Sidewinder list. THE MAP IS ANOTHER AGENT'S READING: before you build on a statement of it, verify it in the code or in the file it names; if a premise of your task is false, STOP and say so first.`

const RULES = (scratch) => `You work in a NEW git worktree of your own, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel", "git branch --show-current" and that ${args.main} is an ancestor of your HEAD. A new worktree has no packages and no generated code: tools/check.sh makes them (run it once before any change, and report its exit code; never two at the same time). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}${scratch} (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most ONE copy of the project in it; delete its build and .dart_tool folders at the end.

${SITUATION}

RULES THAT HOLD: those of the rounds before, word for word: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (commits on your branch only, new commits, no git command that rewrites a file; COMMIT AS SOON AS A PART STANDS: a usage limit of the account may cut you, and only what is committed is kept; NOTHING FROM MEMORY: no limit, level, duration or sentence about rebreathers or cells comes from you; a sentence of yours that a diver reads says only what REQUIREMENTS.md or a decision says, quoted in its description; test data that is not from a source is INVENTED and named so; a point of presentation is a decision you take and list under "Decisions taken" (decision D20); "Questions for Arnaud" is "none" unless a diving question that no file answers comes up; the wall tests and the checks of the repository are never loosened; a text that a diver reads is a draft in the FIVE files of lib/l10n: a new key after the last key of its prefix, with the draft mark and, in de, es and pl, the note that the translation is to be reviewed, as test/l10n asks; an existing test that your change makes wrong is corrected in its wrong lines only, never an assertion weakened, each listed with its reason; a test that opens the run screen on a real database waits with settleOnData(tester, until: runScreenRead); test/ui/screens_room_test.dart must pass on what you add; every new screen or new state of a screen has its case in test/ui/screen_cases (the five languages, 100% and 200%); a test that proves a requirement names it as the other tests do, so that "python3 -I tools/gate.py <milestone>" counts it: say the line of the gate before and after; tools/check.sh must exit 0 on your last commit, with a clean tree, before you report). THE SEAMS of the trip build (lib/data/repositories/runs_repository.dart, run_view.dart, lib/ui/run/run_row_parts.dart, lib/ui/common/timer_alerts.dart, the route arguments, the constructors of CompleteButton and RunClosingMenu) are not changed in signature or meaning, except where your task says so below. The database schema is closed at version 2 and the checklist file format may only grow: your task needs neither; if you find that it does, STOP and say so.

THEN LOOK AT YOUR OWN WORK (a test in your scratch folder that pumps your screens on 412 x 915 with the Roboto of the Flutter SDK and writes PNG pictures: docs/step-7/reviews/m5/round-k5-report.md says how): at 100% and 200%, in English and in the longest of the five languages; LOOK at each with your Read tool (no text cut or squeezed, the touch targets whole and apart) and commit the four best into docs/step-7/trip-device-run/ under the names your task gives.

Final report: tools/check.sh (before any change; on your last commit: last lines, exit code); your worktree, your branch, your commits; git status --short; THE PREMISES of the map that you verified, each with the code line, and any that is false, FIRST; a seam that you changed, FIRST; each part of your task: done (commit, tests, the fault and what it printed) or not done and why; the line of tools/gate.py for your requirements before and after; the pictures and what you saw in them; existing tests you corrected, each with its reason; the new or changed texts in the five languages, each with the sentence of REQUIREMENTS.md or of a decision that it follows; "FOR THE DEVICE TESTER": what to do on a device to see each part, step by step; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (a diving question that no file answers, or "none"). In the structured answer, "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`



const MAPF = 'docs/step-7/reviews/m5/wave-2-map-f.md'

const STORED = `THE STORED FORM (decision D91 (a) to (c); it enters the hash of a closed run and can never be changed once a diver has closed a run with it: build exactly this, and if the code makes one line of it impossible, STOP and say so first):
(a) A DURATION: the table answer_values, the columns that hold a number: number_unscaled = the WHOLE NUMBER OF MINUTES (hours x 60 + minutes), number_scale = 0, text_value NULL. The screen has two fields, hours and minutes, each taking digits only. It is a duration when at least one of the two holds digits and the minutes, read as a whole number, are 59 or less; an EMPTY field beside one that holds digits counts as 0 ("2" and nothing: 120; nothing and "45": 45; "0" and "0": 0, which is a value); zeros in front change nothing ("01" and "05": 65).
(b) NOT A DURATION YET: the minutes field holds a whole number of 60 or more: number_unscaled and number_scale NULL, text_value = the hours as typed, a colon, the minutes as typed ("1:75"; hours empty: ":75"). It is judged as missing (decision D61 (b): "A number being typed that is not yet a number is stored as its text with no number, and judged as missing"), and it MUST be saved: otherwise a kill would bring back a duration that the diver no longer has on the screen.
(c) NOTHING: both fields empty: the value is cleared, as an emptied number field is cleared today (read how, and do the same).
(d) WHAT IS READ BACK, for a value of the type hours and minutes: a number with scale 0 that is 0 or more, and no text: that many minutes, shown as hours and minutes (90: "1 h 30 min"; the fields show "1" and "30"); a text of the form of (b) (digits, at most the digits the hours field takes; a colon; at most two digits) and no number: the two fields as typed, and the line that says it is not a duration yet; ANYTHING ELSE that the columns hold for such a value (a scale that is not 0, a negative number, another text, a number AND a text): the fields empty in a run in progress and ONE neutral line that says that the stored value cannot be read by this version of the application; NEVER a duration made up from it. In a record: the same line in place of the value.`

const F = `You are called as the implementer of this project, for TASK F of wave 2 (decision D91): THE HOURS AND MINUTES OF A VALUE. On the Sidewinder list, row R22 (docs/content/sidewinder.md, "#### R22": 'Text: "Note surface interval before this dive: {V15}"', "Step: optional", "Value V15: hours and minutes, none, optional"; Arnaud's answer Q19 of that sheet: "a) duration in hours and minutes.") cannot be answered today: the run screen says "This value cannot be entered in this version of the application: the free notes can hold it." (decision D61 (k) cut it for the trip build). He meets that row at every checklist.

${RULES('wave2-f')}

THE MAP OF THIS TASK: ${MAPF} (a read-only planning agent: how a run stores, hashes, shows and judges a value; READ IT WHOLE; it is another agent's reading: verify in the code each statement you build on). Its candidate A is the decision.

${STORED}

YOUR FIRST TEST, BEFORE ANYTHING ELSE (the premise of the whole task): on a real database, through the layer as it is today: a value of the type hours and minutes saved with the number 90 at scale 0 and no text reads back as 90 / 0 / NULL; the run is completed; verifyRunHash says that its hash holds. If the layer refuses a number for this type, or the hash does not verify, STOP: report, change nothing.

YOUR FILES: lib/data/repositories/runs_repository.dart, run_view.dart and database_runs_repository.dart FOR TWO ADDITIONS ONLY (below); test/support/fake_runs_repository.dart; lib/ui/run/run_rows.dart (the place that says "cannot be entered" for this type, and the place that writes a value into the sentence of its row); a new lib/ui/run/run_duration_field.dart (and lib/ui/run/run_fields.dart only for what the new field must share with the number field, without changing what the number field does: its tests pass unchanged; correct the comment of RunJudgements that docs/step-7/reviews/m5/round-k9-review.md, "Should" 5, names); the five files of lib/l10n, prefix "runDuration" (and the DESCRIPTION of runCannotBeTyped, which no longer covers a duration; its text stays: a choice and a date still use it); docs/step-7/database.md (the stored form, word for word as above, where it describes what a value holds), docs/step-7/checklist-format.md (its sentence "How it is typed and stored is milestone M5's" now points to database.md), docs/step-7/rules.md (its line that calls "a duration in hours and minutes (a number)" a proposal to milestone M5: now decided, with D91); the tests of test/data/repositories/**, test/ui/run/**, test/history/**, test/completion/** that follow, and test/ui/screen_cases/run_cases.dart for the new state of the row. NOT yours: lib/rules/** (the completion already counts a duration as present when it has a number: lib/rules/completion.dart, valuePresent: verify, and change nothing), the database schema (closed at version 2), the file format, lib/ui/run/run_screen.dart, the settings, and every file of task E, which another implementer is writing now: lib/ui/reminder_lists/**, lib/ui/units/unit_screen.dart, lib/ui/run_closing/completed_screen.dart, the catalogue repository, lib/navigation/**, test/ui/screen_cases/all_cases.dart.

WHAT YOU BUILD (decision D91).
(1) THE TWO ADDITIONS TO THE SEAMS, additive (no existing signature or meaning changes; every existing construction compiles unchanged): in runs_repository.dart ONE method that saves a duration in hours and minutes (the minutes as a whole number, or the text of (b), or nothing; a negative number of minutes is a programming error), with the same outcome type and the same refusals as the save of a number (a run that is closed, a row that is gone, a value that cannot be stored: read saveNumber and do as it does); in run_view.dart ONE new kind of entry for a duration that is complete (its whole number of minutes), so that no place can print it as a bare number: every switch on the kinds of entry that the compiler does not check (the map names them: verify) is read by you, one by one, and listed in your report with what it does for the new kind; the text of (b) and the unreadable case of (d): say which existing kind of entry carries each, or add what is needed and say why. The real repository and the fake implement the method; the fake records the call as it records the others.
(2) THE FIELD (lib/ui/run/run_duration_field.dart), in the row of a value of this type, in place of the note "cannot be entered": TWO fields on one line, hours then minutes, each with its unit beside it ("h", "min": the words the application already uses for these units if it has them: search lib/l10n; else new keys), each taking digits only with the numeric keyboard, the minutes at most two digits, the hours at most three (an engineering bound of the field, like the digits of a number field, decision D5: say so in its comment; it is not a value of the domain), each at least the height of the touch targets of the run screen; the action key of the hours field goes to the minutes field, that of the minutes field does what it does on a number field. IT SAVES AT EACH CHANGE through the queue of the screen, as the number field does (REQUIREMENTS.md line 169: "every time a field is changed, we need to save the current state"): what is saved is (a), (b) or (c) above, computed from the two fields as they are. A READ NEVER WRITES INTO EITHER FIELD WHILE EITHER OF THE TWO HAS THE FOCUS (the test below shows why). The line "not a duration yet" (one new text: it says that the minutes go from 0 to 59, nothing else) is shown under the fields once NEITHER field has the focus, and the requirement word ("Optional", "Required") follows the rule of the number field (shown only while the value is missing: decision D76 (b)). In the sentence of the row ("Note surface interval before this dive: ____") the blank is filled with the duration as "1 h 30 min" (one text with two placeholders; hours 0 are written: "0 h 45 min"; say what you chose and why) when it is a duration, and stays a blank otherwise. Read only (a closed run, a record): the label and the duration as a line, as the number field shows a value there; "nothing entered" in the application's words when there is none; the line of (d) when it cannot be read. A screen reader hears, for each field, the name of the row's value, "hours" or "minutes" in words, and the requirement; for the duration shown, hours and minutes in words with their plural forms in the five languages.
(3) TESTS. THE REPOSITORY, on a real database: 1 h 30 stores 90 / 0 / NULL; "1" and "75" stores NULL / NULL / "1:75"; both empty clears; each line of (a) with its example; a closed run refuses the save as it refuses a number; the record of a completed run gives the new entry with 90, and its hash verifies; a row put in the database by hand for each case of (d) (a scale of 1; a negative number; the text "soon"; a number with a text) reads as "cannot be read" and never as a duration; a negative number of minutes given to the method. THE SCREEN, on the real shipped Sidewinder list where the other tests of the run screen do so (test/ui/run/real_sidewinder_reads.dart), at 412 x 915: the row R22 shows two fields and no longer the note; "1" then "30" saves a duration of 90 minutes (the saves read on the fake, in order: say what each keystroke saved); THE TEST OF THE READ THAT COMES BETWEEN THE TWO FIELDS: type "1" in the hours, let the read that follows that save arrive (the repository's view with 60 minutes), move to the minutes with the action key, type "30": the run holds 90 (if a read had written "0" into the minutes field, a cap of two digits would have made "30" into "03": the test must fail on that fault); "75" in the minutes: saved as the text, the line shown only once neither field has the focus, the completion not stopped (the value is optional: quote the sheet) and, on an INVENTED list where such a value is mandatory, stopped until it is a duration; emptied: cleared, the blank back in the sentence, "Optional" back; killed and opened again (a new screen on the same data): the two fields as left, for a duration and for the text of (b); the row in a record: "1 h 30 min", no field; what a screen reader hears, by the semantics tree; the room at 100% and 200% in the five languages (the screen cases: the row empty, filled, not a duration yet); the guideline tests of the run screen (the touch targets, the contrast) cover the two fields: say which test and what it measures. test/ui/run/run_fields_test.dart asserts today that hours and minutes show the note "cannot be entered": that assertion moves to a type that still shows it (a choice or a date): say the lines you changed and why. FAULTS, each seen to fail: the minutes stored as hours x 100 + minutes; the text of (b) stored as a number; a read written into the minutes field while the hours field has the focus; the line "not a duration yet" shown while a field has the focus; a stored scale of 1 shown as a duration; the duration printed as a bare number in the sentence; the save not sent at a change of the minutes field.
PICTURES, on the real list: wave2-f-r22-empty.png, wave2-f-r22-filled.png, wave2-f-r22-not-a-duration.png, wave2-f-r22-200.png (and the record of a completed run with the value, if a picture can be made: wave2-f-r22-record.png).
FOR THE DEVICE TESTER, in your report: how to reach row R22 on a device, what to type, and what a record shows.`

const REVIEW = (impl) => `You are called as the reviewer of this project.

You read TASK F of wave 2: the hours and minutes of a value (row R22 of the Sidewinder list). ${SITUATION}

The branch you read will be merged into main and become a package that Arnaud installs during his trip, over a phone that holds his units, a history of closed checklists and perhaps a checklist in progress. WHAT THIS TASK STORES ENTERS THE HASH OF A CLOSED RUN AND CAN NEVER BE CHANGED. Say "do not merge yet" for anything that stores another form than the decision gives, that could make a diver see or record something wrong, lose what he typed, or be unable to use a screen, or that changes what an existing run reads or verifies; everything else goes under "Should be corrected" (later).

Commit to read: ${impl.end_commit} (branch ${impl.branch}, cut from main at ${args.main}); the task is "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${impl.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${impl.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first (never two at the same time); report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-wave2-f (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete its build and .dart_tool folders at the end. You start no device. NOTHING FROM MEMORY about rebreathers, cells or limits. A point of engineering or of presentation is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${STORED}

READ: decision D91 of docs/step-7/decisions.md; ${MAPF}; docs/step-7/database.md, "What a closed run freezes" and "The hash of a closed run"; the brief of the implementer (tools/workflows/after-trip-wave-2-f.js, the constant F); its report, at the end of this brief (trust none of its claims); its pictures docs/step-7/trip-device-run/wave2-f-*.png (LOOK at each with your Read tool and say what you see).

YOUR LENS: (1) THE STORED FORM, by your own probes on a real database (a file of your own, read with sqlite3 or through the layer): for each line of (a), (b), (c): type it on the real run screen (the real repository under it) and read the three columns of the row: exactly what the decision says, to the character; the canonical form of the hash of a run completed with a duration (print its value entry) and that verifyRunHash holds; the kept files of closed runs of schema versions 1 and 2 (test/data/db/kept/) still verify, unchanged, and the schema and its fingerprints are untouched (search the diff). (2) (d): put by hand in a database each stored thing that the decision calls unreadable, and two more of your own: the screen and the record never show a duration for them. (3) NOTHING ELSE THAT A RUN STORES OR JUDGES CHANGED: a number, a text, a date, a step state, a timer save exactly as before (the diff of the repository: every hunk; the existing tests of the repository unchanged); lib/rules untouched; the completion: a duration counts as present, the text of (b) as missing, on the shipped Sidewinder (optional: never stops) and on an INVENTED mandatory value. (4) THE FIELD, by your own probes on the real shipped Sidewinder list (412 x 915, 100% and 200%): every keystroke saves; the read that arrives between the two fields (delay it, then let it arrive while the minutes field has the focus and holds one digit): nothing typed is overwritten, the run holds what the diver sees; a kill between two keystrokes (a new screen on the same data); the focus moved by the action key; ten fast keystrokes over the two fields land in order; the line "not a duration yet" and the requirement word, when they show; the sentence of the row. (5) THE SEAMS: two additions and nothing else; every switch on the kinds of entry in lib/ (list them all yourself, with grep, not from the report) handles the new kind and none can print a bare number of minutes; the fake does what the real repository does for this method. (6) THE RECORD AND THE HISTORY: a completed run with a duration: its record shows it; a record of a run completed BEFORE this task (no value at that row): unchanged. (7) THE TEXTS: each new sentence says no more than what it describes (no sentence about surface intervals, diving or what a duration should be); the five languages with their marks; the plural forms a screen reader hears. (8) NOTHING OF TASK E'S FILES TOUCHED; no assertion weakened (every changed line of an existing test, with its reason). (9) Eight faults of your own; for each, which test fails, or none.

Your report: tools/check.sh; your lens point by point, with the evidence and what you saw in each picture; "Must be corrected before the merge"; "Should be corrected" (later); "FOR THE DEVICE TESTER"; "Questions for Arnaud" (or "none"); your verdict. In the structured answer, verdict is "merge" or "do not merge yet", and report is your whole report.

THE REPORT OF THE IMPLEMENTER:
${impl.report}`

const DOMAIN = (impl) => `You are called as the domain-checker of this project.

${SITUATION}

YOU CHECK TASK F of wave 2: the hours and minutes of row R22 of the Sidewinder list. Commit ${impl.end_commit} (branch ${impl.branch}, cut from main at ${args.main}). Read it WITHOUT a checkout of your own: "GIT_OPTIONAL_LOCKS=0 git -C ${ROOT} show ${impl.end_commit}:<path>" and "git -C ${ROOT} diff ${args.main} ${impl.end_commit}"; you change nothing anywhere and run no test suite. ${NO_ADVISOR}

ONE BY ONE, each with its status (agrees, differs, not sourced) and its source quoted: (1) THE ROW: docs/content/sidewinder.md, "#### R22" (its text, "Step: optional", "Value V15: hours and minutes, none, optional", "Limit V15: none") and Arnaud's answers on that sheet (Q19 a: "duration in hours and minutes"; the answers that make the step and the value optional: quote them), against the generated file at that commit (the row, its value, its type, its unit, required or not) and against what the run screen now shows for it (from the code and the tests of the task: the sentence of the row, the two fields, the word "Optional"). (2) NOTHING IS JUDGED ON IT: no limit, no level, no warning can come from this value (the sheet: "Limit V15: none"; the rules untouched by the task: verify in the diff); the completion is never stopped by it on the Sidewinder. (3) WHAT IS STORED IS WHAT WAS TYPED: hours and minutes to whole minutes and back, for five INVENTED durations of your own worked by hand (among them 0 h 0 min, 0 h 59 min, 24 h 0 min, 100 h 5 min): the number stored and what is shown back, from the code. (4) EVERY SENTENCE THAT A DIVER READS in this task (the keys "runDuration*" of the five files of lib/l10n at that commit, and any other text the diff changes): none states anything about a surface interval, about diving, or about what a duration should be; "h" and "min" as units; the four translations say the same and no more (as remarks where you cannot judge a language). (5) THE OTHER VALUE OF THE KIND ON THE SHEETS: is any other value of docs/content of the type hours and minutes, and does anything of the task assume there is only one. (6) Anything the task states about rebreathers, cells, dives or procedures that no source gives.

Your report: each point with its status and its sources; "Differences"; "Questions for Arnaud" (a diving question that no file answers, or "none"). In the structured answer, verdict is "merge" when nothing differs and "do not merge yet" otherwise, and report is your whole report.

THE REPORT OF THE IMPLEMENTER:
${impl.report}`

const IMPL_SCHEMA = {
  type: 'object',
  properties: {
    worktree: { type: 'string' }, branch: { type: 'string' }, end_commit: { type: 'string' },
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



const i = await agent(F, { label: 'implementer F: the hours and minutes of a value (row R22)', phase: 'F', agentType: 'implementer', isolation: 'worktree', schema: IMPL_SCHEMA })
if (!i || i.stopped || i.check_exit_code !== 0) return { impl: i, reviews: null }
const reviews = await parallel([
  () => agent(REVIEW(i), { label: 'reviewer: task F, the stored form and the field', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA }),
  () => agent(DOMAIN(i), { label: 'domain-checker: row R22 against its sheet', phase: 'Review', agentType: 'domain-checker', schema: REVIEW_SCHEMA }),
])
return { impl: i, reviews }
