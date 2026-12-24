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
  name: 'm4-gate-review',
  description: 'Milestone M4 (units, cells, settings, the reminders of the age of the cells): the review of its gate on main (decision D99). Two reviewers that did not write the code, each with half of its 32 requirements and its own faults; one domain-checker on every value and text a diver reads on its screens; one device-tester that runs the device test of the gate (the reminder pending after a start and after a restart of the device) on the commit of the gate. Four agents on Opus 5.5; the three readers together, the device at the same time.',
  phases: [
    { title: 'Gate', detail: 'two reviewers and one domain-checker, each in its own checkout of main' },
    { title: 'Device', detail: 'the device test of the gate on Android 16' },
  ],
}

// args: { main, checkout }   main: the commit of main whose gate is read; checkout: the main session's own detached checkout of that commit, where tools/check.sh has just passed (for the device-tester)

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M4 = 'docs/step-7/reviews/m4/'
const PKG = 'io.github.arnauddupuis.universalccrchecklist'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const WHAT = `THE MILESTONE. M4, "Units, cells, settings" (docs/step-5/plan.md, "Milestones", row M4: "Settings (name, units, default unit, theme, measurement system, language), creating a unit with its number of cells and its hardware options, cells changed one by one, the cell-type editor, the age warnings on the home screen (an info one month before each of the three limits, a warning at the limit, an info for a missing manufacture date), one notification per cell and per limit, when the month before the limit starts (A16)"; gate: "Tests of each warning date, for today and for a run in the past. A device test asserts that the notification is pending after the application starts and after a restart of the device."). It was built in four waves between 2026-12-06 and 2026-12-08, then the trip build (M5 to M7) was built on it, and Arnaud, the domain expert and the only user so far, has been using the application on his phone since 2026-12-09 (a CCR diver's life depends on these screens being right: they tell him when an oxygen cell is too old). All its code is on main. THE GATE OF M4 WAS NEVER REVIEWED: the main session is about to declare it met and to add M4 to tools/gates-done.txt. docs/step-7/gates.md says when: "A milestone meets its gate when command 1 exits 0 on main, command 2 exits 0 for the milestone, each line of its row below is done, and a reviewer that did not write the code has read it." Its row: "Check. test/cells/warning_dates_test.dart, for today and for a run in the past. Device: integration_test/cell_notification_test.dart finds the notification pending after a start and after a restart of the device, with notifications allowed on the device (without them nothing is pending and the report of the scheduler asks for the permission: decisions D43 (w) and D59)." Nothing is to be merged after you: you say whether the gate is met, and what is not.

ITS HISTORY (read what your lens needs, not all of it): ${M4}README.md (the waves, what was done with every finding, "Kept for later milestones"); ${M4}map.md and wave-4-map.md; the specifications docs/step-7/database.md, docs/step-7/rules.md (rule R13 and section 2.9), docs/step-7/cell-reminders.md, docs/step-7/shell-settings.md; the decisions of the main session, which are NOT requirements and NOT for you to reopen: docs/step-7/decisions.md, D40 to D59, D62 (d) and (g), D76 to D79 (the permission of the notifications asked from the screen of a unit). The commit to read: ${args.main}.

RULES: Arnaud has asked for fewer questions (decision D20): an engineering or presentation point is a finding with the correction you recommend, never a question for him; only a diving question that no file answers goes under "Questions for Arnaud". NOTHING FROM MEMORY about rebreathers, cells, limits or procedures: a domain value is right only against the sentence of REQUIREMENTS.md or of a content sheet that you quote. A finding that an earlier review already raised and that a decision or the README keeps for later is not a finding of yours, unless it stops the gate or a diver can be told something wrong today. Keep your report short: tables, then the findings.`

const CHECKOUT = (name) => `YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${args.main}", then check "git rev-parse --show-toplevel" and "git rev-parse --short HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first (never two at the same time in one checkout); report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}${name} (create it). Every copy, probe and output goes there: a fault is planted ONLY in a copy of the checkout under it (at most one copy; delete the whole copy at the end, keep the logs). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. You start no device.`

const REPORT = `YOUR REPORT, in markdown: tools/check.sh (last lines, exit code); "python3 -I tools/gate.py M4" (its last line); a table with one row per requirement of yours (the sentence of REQUIREMENTS.md, the test you opened, "proven" or "named only", one line why); a table with one row per fault you planted (what, where, which test failed and what it printed, or NONE); the findings in two groups, "Stops the gate" and "Does not stop the gate" (each with where it is, what a diver would see, and the correction you recommend); "Questions for Arnaud" (or "none"); then ONE line: "The gate of M4 is met for my part" or "The gate of M4 is not met:" and what is missing. In the structured answer: met (true or false), stops (the number of findings that stop the gate), report (your whole report).`

const REVIEW_A = `You are called as the reviewer of this project.

${WHAT}

${CHECKOUT('gate-m4-a')}

YOUR PART: THE AGE OF THE CELLS, THE WARNING DATES, THE REMINDERS, AND WHAT IS STORED. Your requirements (12 of the 32): CELL-24, CELL-25, CELL-26, CELL-07b, CELL-11c, CHK-19, CHK-43, CHK-44, CHK-45, CHK-46, PLAT-30, PLAT-31.

1. Commands 1 and 2 (above; "python3 -I tools/gate.py M4": its output whole).
2. FOR EACH OF YOUR 12 REQUIREMENTS (the section of M4 in docs/step-5/requirements-coverage.md): open the tests that gate.py names, find the sentence of REQUIREMENTS.md each quotes (grep -F: word for word), and say whether a test PROVES the sentence as far as M4 can, or only names it. A requirement named and not proven means the gate is not met.
3. THE LINE OF THE GATE, "test/cells/warning_dates_test.dart, for today and for a run in the past", with faults tried against it in your copy (the review of the gate of M2 found a check that could never fail: a check counts only when a fault makes it fail): one at a time, in lib/rules or where the dates are computed: the month before a limit counted as 30 days instead of a calendar month; a limit counted from the installation date where the sentence says the manufacture date, and the reverse; "at the limit" one day late; the info of a missing manufacture date not given; the level of one age limit changed in a copy of the generated cell types file; the date of a PAST run ignored (today's date used); a cell removed before the date of the run still judged; a hardware option that changes a limit ignored. Each must fail a test of that file or of the files gate.py names: which, and what it printed.
4. THE HOME SCREEN AND THE SCREEN OF A CELL SAY WHAT THE RULES GIVE (test/startup/home_cells_test.dart, test/ui/cells/**): by a probe of your own on a real database seeded with the shipped files (the fixtures of those tests show how), cells whose dates you choose around each limit (the day before the month before, the first day of it, the day before the limit, the day of the limit, a manufacture date missing, an installation date missing, a date in the future): what each screen says, against the sentences of REQUIREMENTS.md ("Cell management") and the levels of docs/content/cell-types.md, quoted. A line that says more, less or something else than the sentence is a finding.
5. ONE NOTIFICATION PER CELL AND PER LIMIT, WHEN THE MONTH BEFORE THE LIMIT STARTS (lib/reminders/**, lib/platform/notifications/**, docs/step-7/cell-reminders.md; test/reminders/**, test/startup/cell_reminders_wiring_test.dart): by your own probe on FakeNotifications: a start schedules each reminder once; a second start schedules nothing twice; a cell changed, a date corrected (the day moves: decision D42), a unit archived or deleted, a level edited by the diver: what is cancelled and what is scheduled; a reminder whose day is already past at the first start; the permission refused, then given. Faults: the reminder scheduled at the limit instead of the month before; twice for one cell and limit; not cancelled when the cell is removed; a level that is not decided scheduling a reminder. Each must fail a test.
6. WHAT IS STORED: schema version 2 is CLOSED (docs/step-7/database.md): "GIT_OPTIONAL_LOCKS=0 git log --oneline -- lib/data/db/schema.drift" since the commit that closed it, and the kept files test/data/db/kept/closed_runs_v1.sqlite and closed_runs_v2.sqlite still verify (which test; its fault: one byte of a stored hash changed in a copy). PLAT-30 and PLAT-31 as the tests prove them.
7. "Requirements that two milestones must prove" (docs/step-7/gates.md): CHK-19, CHK-31 and CHK-32 have their FIRST proof in M4 (the warning dates of a run in the past): is it there?
8. Six faults of your own in what your part is meant to catch; for each, which test fails, or none.

${REPORT}`

const REVIEW_B = `You are called as the reviewer of this project.

${WHAT}

${CHECKOUT('gate-m4-b')}

YOUR PART: THE UNITS, THE CELLS CHANGED ONE BY ONE, THE SETTINGS, THE EDITOR OF THE LEVELS, AS A DIVER USES THEM. Your requirements (20 of the 32): PLAT-21, PLAT-11, CELL-01, CELL-19, CELL-20, CELL-02, CELL-22, CELL-03, CELL-04, CELL-05a, CELL-05b, CELL-06, CHK-01a, CHK-01b, CHK-01c, CHK-01d, CHK-01e, CHK-01f, CHK-17, CHK-18.

1. Commands 1 and 2 (above; "python3 -I tools/gate.py M4": its last line).
2. FOR EACH OF YOUR 20 REQUIREMENTS (the section of M4 in docs/step-5/requirements-coverage.md): open the tests that gate.py names, find the sentence of REQUIREMENTS.md each quotes (grep -F: word for word), and say whether a test PROVES the sentence as far as M4 can, or only names it. A requirement named and not proven means the gate is not met.
3. THE SCREENS, BY PROBES OF YOUR OWN on a real database seeded with the shipped files (the fixtures of test/ui/units/units_on_data_test.dart, test/ui/cells/cells_on_data_test.dart and test/ui/settings/settings_on_data_test.dart show how; 412 x 915, at 100% and 200%), each followed by a new read of the database (what is stored, not what is drawn): a unit created with each number of cells the model allows and each hardware option; its name emptied, very long, the same as another unit's; a cell entered with every date, with none, with a date in the future, with a manufacture date after its installation date; A CELL CHANGED (CHK-17, CHK-18): the old cell keeps its dates and its removal date, the new one takes the position, the history of the past checklists of the unit still names the old cell at its date; a cell corrected (a date, a type) against a cell changed; two cells at one position refused; a unit archived and brought back; the default unit; EVERY SETTING (name, units, default unit, theme, measurement system, language): changed, the application started again (a new start on the same database), still there, and what the next run of a checklist takes from it; THE EDITOR OF THE LEVELS (test/ui/levels/**; decision D40: the number only): a level edited, shown as edited everywhere it is judged (the home screen, the screen of a cell), put back to the shipped value; an edit that the sheet no longer matches. For each: what you did, what was stored, right or wrong against the sentence quoted.
4. THE DRAFT NOTICE (PLAT-21: "Draft, not validated: do not use it for a dive" on a unit whose sheets are not sealed): on every screen of M4 where a diver could take a draft for validated content; the fault (the notice dropped from one screen) fails a test: which.
5. THE PERMISSION OF THE NOTIFICATIONS ASKED FROM THE SCREEN OF A UNIT (decisions D59 (f), D62 (d), D76 to D79; lib/ui/units/unit_screen.dart, ReminderPermissionNotice): shown when a reminder waits for the permission and only then; "Not now" remembered as the decision says; nothing asked at the start of the application.
6. NOTHING OF M4 CAN CHANGE A CLOSED RUN: a cell corrected or changed, a unit renamed or archived, a level edited after a run was completed: the record of that run reads the same (its frozen copy; which test proves it; its fault).
7. Six faults of your own in what your part is meant to catch (a save that drops a field; a setting read from the wrong place; a cell change that overwrites the old cell; a refusal not shown to the diver; a screen that reads the database once and does not follow it; the wrong unit opened from the home screen); for each, which test fails, or none.

${REPORT}`

const DOMAIN = `You are called as the domain-checker of this project.

${WHAT}

YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${args.main}", then check "git rev-parse --short HEAD". You need the generated checklist files: generate them into your scratch folder ("python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen"), never into the checkout. You change no file of the checkout and run no build.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}gate-m4-domain (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. You start no device.

YOUR TASK: EVERY DOMAIN VALUE AND EVERY TEXT A DIVER READS ON THE SCREENS OF M4, one by one, each with a status and its source. NOTHING FROM MEMORY: a value is right only against a sentence of REQUIREMENTS.md ("Cell management" and the sentences it points to) or a row of docs/content/cell-types.md and docs/content/app-texts.md (say for each whether Arnaud validated the row: its "Arnaud:" line; a row he has not validated is a DRAFT and must be shown as one).
1. THE AGE LIMITS OF A CELL: each limit of the generated cell types file (the months, the date it counts from, its level at the limit, the info one month before, the info of a missing manufacture date, what a hardware option or a cell type changes): the row of the sheet, the sentence of REQUIREMENTS.md, and what lib/rules computes for cells whose dates you choose around each limit (test/cells/warning_dates_test.dart shows how to call the rules; write your own probe in your scratch folder against a copy of the checkout if you need to run it: at most one copy, deleted at the end).
2. THE WORDS: every text of lib/l10n/app_en.arb that a screen of M4 shows about a cell, its age, a limit, a reminder, a notification, a level, a draft (the home screen, the screens of a unit and of a cell, the form of a cell, the editor of the levels, the settings of the reminders, the notification itself): the key, the text, where it is shown, its source (a sentence of REQUIREMENTS.md, a row of a sheet, or "new wording, draft": then is it marked so in its description?), and a status: MATCHES its source; DIFFERS (how); SAYS MORE THAN ITS SOURCE (a number, a unit, an advice, a consequence that no source gives); NO SOURCE. Then the numbers and units inside the French, German, Spanish and Polish texts of the same keys: the same numbers, the same units, the same placeholders as the English.
3. THE DAY AND THE WORDS OF A REMINDER (docs/step-7/cell-reminders.md; lib/reminders/**): "The notification is sent once per cell and per limit, when the month before the limit starts.": the day computed for each limit of each cell type, the hour of decision D40 (09:00 local time: a decision of the main session, say it is one), and the title and the text of the notification against their source.
4. THE EDITOR OF THE LEVELS: what a diver may edit and what he may not, against REQUIREMENTS.md; the shipped value shown beside an edited one.

YOUR REPORT, in markdown: one table per point, one row per value or text, with its status and its source quoted; then "Differences" (each: where, what a diver reads, what the source says); "No source"; "Questions for Arnaud" (a diving question that no file answers; none is asked about wording that a decision already covers; or "none"). In the structured answer: differences (their number), report (your whole report).`

const DEVICE = `You are called as the device-tester of this project.

${WHAT}

YOUR TASK: THE DEVICE LINE OF THE GATE OF M4, on the commit of the gate: "integration_test/cell_notification_test.dart finds the notification pending after a start and after a restart of the device, with notifications allowed on the device (without them nothing is pending and the report of the scheduler asks for the permission)". You change no code and correct nothing; you NEVER connect to a phone.

THE CHECKOUT TO TEST, AS IT IS: ${args.checkout} (the main session's own detached checkout of ${args.main}; tools/check.sh has just passed in it: its generated files are the right ones). Start every Bash call with "cd ${args.checkout} &&"; check first "git rev-parse --short HEAD" (${args.main}) and "git status --short" (empty): if either differs, STOP and report. You change no file of it. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH); the Android SDK is /home/arnaud/Android/Sdk.

${NO_ADVISOR}

THE DEVICE. Genymotion Cloud through the genymotion skill (gmsaas is on PATH): Android 16, "gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb gate-m4-device --max-run-duration 90", then "gmsaas instances adbconnect <uuid>". ONE instance, named gate-m4-device. An instance named "demo-android-16" may be listed: IT IS NOT OURS: never touch it. First "adb shell wm dismiss-keyguard" and "adb shell svc power stayon true". ALWAYS STOP THE INSTANCE YOU STARTED, also if something fails or you give up, then "gmsaas instances list", quoted in your report.

YOUR SCRATCH FOLDER, yours alone: ${SP}gate-m4-device (create it): one log per command. Nothing else is written under /tmp.

READ FIRST: the header of integration_test/cell_notification_test.dart (its phases, chosen by --dart-define=CELL_REMINDER_PHASE=<phase>, each printing ONE line that starts with "CELL REMINDER GATE:"); ${M4}wave-4-map.md, sections D.2 and D.3 (the sequence of a device run); docs/step-7/trip-device-run.md, the rows "7" of its table and its point 7 (how the tester of 2026-12-09 ran these phases, the manual steps around the reboot, the serial that changes after "adb reboot": "gmsaas instances adbconnect" again).

WHAT TO DO, in order, each with its command, its exit code and its "CELL REMINDER GATE:" line quoted:
1. BEFORE ANY TEST (decision D70 (a)): generate the checklist files again into your scratch folder ("python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen") and "cmp" each with the file of the same name in assets/checklists/: if one differs, STOP.
2. The phase without-permission (a fresh install: nothing pending, nothing scheduled, the report waits for the permission).
3. "adb shell pm grant ${PKG} android.permission.POST_NOTIFICATIONS", then the phase start with --no-uninstall: the reminder pending under the number of its row, on the day the rules give.
4. BEFORE THE REBOOT: the application launched once and sent home; "adb shell dumpsys alarm" filtered on the package: the alarm of the reminder, quoted. THEN "adb reboot"; connect again; wait for sys.boot_completed and one minute more; "dumpsys alarm" again BEFORE any launch of the application: the alarm is there, or not: SAY IT FIRST if it is not.
5. The phase after-restart with --no-uninstall (the pending list read before the application starts holds the number; the application schedules it again under the same number; the unit deleted, the number leaves the phone).
6. The phase soon with --no-uninstall (a reminder for tomorrow at the time of the reminders).
7. The phase observe, last.
8. Stop the instance.

YOUR REPORT (it is saved as a document of the project, so write it whole in your final answer, in markdown): "Results to read first"; the checkout; the device (the recipe, Android's version, the serials); a table with one row per step (the command, the exit code, pass or fail); each "CELL REMINDER GATE:" line whole; what failed, with the lines of the log that say why (you correct nothing); the instance stopped, with the output of "gmsaas instances list"; "git status --short" of the checkout at the end; ONE line: "The device line of the gate of M4 passed on ${args.main}" or "did not pass:" and what; "Questions for Arnaud": none expected.`

const GATE_SCHEMA = {
  type: 'object',
  properties: {
    met: { type: 'boolean', description: 'true if the gate of M4 is met for your part' },
    stops: { type: 'integer', description: 'the number of findings that stop the gate' },
    report: { type: 'string', description: 'the whole report, in markdown' },
  },
  required: ['met', 'stops', 'report'],
}
const DOMAIN_SCHEMA = {
  type: 'object',
  properties: {
    differences: { type: 'integer' },
    report: { type: 'string', description: 'the whole report, in markdown' },
  },
  required: ['differences', 'report'],
}

const [a, b, domain, device] = await parallel([
  () => agent(REVIEW_A, { label: 'reviewer A: the gate of M4, the age of the cells, the warning dates, the reminders', phase: 'Gate', agentType: 'reviewer', isolation: 'worktree', schema: GATE_SCHEMA }),
  () => agent(REVIEW_B, { label: 'reviewer B: the gate of M4, units, cells, settings, the editor of the levels', phase: 'Gate', agentType: 'reviewer', isolation: 'worktree', schema: GATE_SCHEMA }),
  () => agent(DOMAIN, { label: 'domain-checker: every value and text a diver reads on the screens of M4', phase: 'Gate', agentType: 'domain-checker', isolation: 'worktree', schema: DOMAIN_SCHEMA }),
  () => agent(DEVICE, { label: 'device-tester: the device test of the gate of M4', phase: 'Device', agentType: 'device-tester' }),
])
return { a, b, domain, device }
