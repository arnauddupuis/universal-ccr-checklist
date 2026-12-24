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
  name: 'm4-wave-2-map',
  description: 'Milestone M4, second wave: three read-only planning agents map its three tasks (the settings of the shell and their wiring, the repository of units and cells for the screens, the logic of the scheduler of the cell reminders) so that the main session can cut the briefs',
  phases: [
    { title: 'Map', detail: 'three planning agents on Opus, read only, one task each' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'

const COMMON = (letter, title) => `You are a planning agent for the project in ${ROOT} (a Flutter application, Android first: a digital pre-dive checklist for divers of closed circuit rebreathers). You are READ ONLY: you change no file, you create no file in the repository, you run no build and no test (reading files, grep, git log, git show and "python3 -I tools/gate.py M4" are fine). You may write notes only under /tmp/claude-1000/s/255942815893/scratchpad/map-w2-${letter}/ and should not need to.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and the owner of the project has asked that sub-agents never use it. Decide by yourself and report.

THE SAFETY RULE OF THE PROJECT (you do not receive its CLAUDE.md, so it is here): a diver's life depends on the checklist being right. Everything said about rebreathers, oxygen cells, thresholds or procedures must be sourced: a file and a location in input_data/, a section of REQUIREMENTS.md, a validated document in docs/, or the URL of a reputable source. Never fill a gap from memory or by supposition. If something is not sourced, it is an open question. Only the main session can talk to Arnaud, the domain expert: you return an open question about DIVING CONTENT in a list titled "Questions for Arnaud"; you do not guess and you do not pick a default. A point of ENGINEERING or of PRESENTATION is not a question for Arnaud (decision D20 of docs/step-7/decisions.md: the main session decides them): you list it under "Open points for the main session", each with the options and the one you would take and why. Never modify input_data/.

WHERE THE PROJECT STANDS. Milestones M0, M2 and M3 have met their gates. Milestone M4, "Units, cells, settings", has its first wave on main (commit 38af50e): schema version 2 and the methods of the data layer, the dates of the age limits of a cell in the rules, the notification plumbing behind an interface of ours. Read first, whole:
- ${ROOT}/docs/HANDOFF.md, the section "Milestone M4: where it stands";
- ${ROOT}/docs/step-7/reviews/m4/README.md (what wave 1 gave, and its lists "Kept for the next waves of M4" and "Kept for later milestones");
- ${ROOT}/docs/step-7/decisions.md, the rows D40, D41 and D42 (the last three rows of its table; D20 too): they are the specification of M4 by the main session, letter by letter. They are choices of the main session, not requirements; do not reopen them, but say so when two of them cannot both hold, or when one cannot be done as written;
- ${ROOT}/docs/step-7/reviews/m4/map.md (the map of the whole milestone, written before wave 1: sections 3, 5, 6, 7 and 9 matter most to you; it is older than the code, so check what it says against the code of today);
- ${ROOT}/REQUIREMENTS.md, for every requirement your task touches: quote its sentence exactly. The requirement numbers and their sentences are in ${ROOT}/docs/step-7/requirements-reading.md; "python3 -I tools/gate.py M4" lists the 32 requirements of M4 and which are named by a test today (13 are not).
The plan is ${ROOT}/docs/step-5/plan.md (its "Technical choices", "Proposed defaults" P1 to P27, and "How step 7 is run"); the interface research is ${ROOT}/docs/step-5/research/uiux.md.

THE SECOND WAVE has three tasks that three implementers will write AT THE SAME TIME, each in its own git worktree, WITH THEIR FILES KEPT APART (no file is written by two tasks; lib/l10n/**, the five .arb files, lib/navigation/** and every screen under lib/ui/** belong to the THIRD wave, the screens, and no task of this wave touches them, except where your task says so):
- D, the settings of the shell and their wiring: lib/data/settings/**, lib/app.dart (the theme, the language, what the application reads before its first frame);
- E, what the screens will read and write of the diver's data: a repository of units and cells (and of the diver's settings kept in the database) under lib/data/repositories/**, with lib/startup/application_data.dart, so that the screens of wave 3 never hold the whole data layer;
- F, the logic of the scheduler of the cell reminders: new files of its own (for instance lib/reminders/**), over the rules (lib/rules: ageLimitDates), the data layer (the table of the remembered notifications) and our notification interface (lib/platform/notifications, with its fake), with the texts given to it from outside (the .arb files are not written in this wave) and NOT yet wired into the start of the application nor into any screen (wave 4 does that, with the device test of the gate).
YOUR TASK IS ${letter}: ${title}. The other two are mapped by two other agents at the same time; say exactly what your task needs from each of the other two and what it must leave to them, so that the three briefs fit.

WHAT YOU RETURN (markdown, complete, precise, with file paths and line numbers; it will be saved in docs/ and the brief of the implementer will be cut from it):
1. "What exists": the code of today that the task builds on or changes, file by file, with the classes, the methods and their signatures as they are (read them; quote the lines), and the tests that hold them today.
2. "The requirements": each requirement of M4 that the task proves or prepares, with its exact sentence, whether a test names it today, and what in this task would prove it (a requirement that only a screen or a device can prove is said so, and left to wave 3 or 4).
3. "What the decisions already fix": each letter of D40, D41 and D42 (and other decisions, and the "Kept for the next waves" list of the README) that binds the task, quoted, with what it means for the code.
4. "What to build": the files to create and to change, the public API you propose (names, signatures, what each returns, how failures and refusals reach the caller), what stays private, and the order of work. Keep to what the screens of wave 3 and the wiring of wave 4 are known to need; name what you leave out and why.
5. "The tests": test by test, what each must hold, which requirement it may name (a test names a requirement only beside its exact sentence), which are "present behaviour, not decided" because they rest on an open question, and the one-line faults that a reviewer should try against the code.
6. "Shared files and the other two tasks": every file that is not the task's own and that it would need to change (tools/check.sh, pubspec.*, test files that pin lists, docs/step-7/*.md), and what it needs from D, E or F.
7. "Open points for the main session": engineering and presentation, each with options and your recommendation.
8. "Questions for Arnaud": diving content only, each written so that a diver can answer it without reading code; or "none".
9. "What I did not read or could not settle".
`

const D = COMMON('D', 'the settings of the shell and their wiring') + `
FOR TASK D, look in particular at:
- lib/data/settings/** (SettingsStore, SettingsRepository, the keys whose storage names must never change), lib/app.dart, lib/main.dart, lib/startup/**, lib/theme/**, lib/ui/disclaimer/** and their tests;
- D40 (b), (m), (n): the theme, the language and the choices of the shell stay in shared_preferences; the language setting offers "the language of the phone" (the default) and the five languages, a change applies at once, also when the phone changes its language while the application runs; the theme has three values (the phone, light, dark) and high contrast follows the phone; a dismissed notice on translations does not come back, also after a change of language;
- D41 (e): the settings of later milestones (the end of a timer, the delay of P27, the brightness of P14) live in shared_preferences: say what, if anything, this wave should prepare for them, and what it must not invent;
- the requirements PLAT-30, PLAT-31, CHK-01d, CHK-01e, CHK-01f and any other of M4 about the theme, the language and the measurement system; the diver's name, the default unit and Metric or Imperial are in the DATABASE (D40 (b)) and belong to task E, not to D: say where the line passes;
- what a settings SCREEN of wave 3 will need from D (a view model? a ChangeNotifier that MaterialApp listens to?), without writing the screen: the task may add no text a diver reads;
- how the tests of today run the application (test/ui/screens_test.dart, the four themes, 200% text) and what the wiring must keep true.
`

const E = COMMON('E', 'the repository of units and cells for the screens') + `
FOR TASK E, look in particular at:
- lib/data/db/local_database.dart (the interface: every method of units, cells, diver settings, levels, the stream changes(), the Refusal values), lib/startup/application_data.dart (DiverData, data.database(), data.levelEditor()), lib/data/repositories/** (catalogue_repository.dart, current_cell_types.dart, level_editor.dart, run_starter.dart, run_closer.dart), lib/data/seeding/**, lib/ui/home/** (what the home screen reads today), and their tests; docs/step-7/database.md and docs/step-7/seeding.md;
- docs/step-7/reviews/m4/review-a-what-comes-next.md, finding S2 (what a screen cannot get from the layer today: the type key and the name of each cell, where runCellOf lives, the names of the hardware options of a retired model) and correction-review-a-edits-and-overlap.md, S1 (editLevel trusts the shipped level its caller gives it);
- D42 (d): the screens reach the edit of a level only through LevelEditor, never through the layer's editLevel; wave 2 holds this with a test of the imports or by no longer handing the whole layer to the screens: say which, and what DiverData should hand out instead;
- D40 (c), (d), (e), (f), (g), (k): the default unit, removing a unit, changing a cell, correcting a cell or a unit, the count of recorded checklists before a corrected installation date is saved, the home screen (for each unit that is not archived, the warnings of its installed cells, listening to the database); D41 (a), (b), (c), (n), (o) and D42 (a), (b), (e);
- docs/step-7/rules.md, section 2.9: how the home screen and the screen of a cell call judgeCellAge and ageLimitDates (with runCellOf, the type key, the cell types "as they apply now", the hardware options of the unit); say what the repository gives to a screen so that the screen calls the rules rightly and cannot call them wrongly (the judgement itself may be given by the repository: say which is better and why), and how "at least this level" and "not decided" reach the screen;
- every screen of the table of section 6 of the map (home, settings for the three settings of the database, create a unit, a unit, a cell new or corrected, change a cell, the cell-type editor): for each, the reads and the writes it needs, and which exist. The repository adds no text a diver reads: refusals reach the screen as typed values;
- the requirements of M4 that a test of the repository could prove or prepare (CELL-05b, CELL-06, CELL-07b, CELL-11c, CHK-17, CHK-18, PLAT-21 and others: check each sentence), and those that only a screen proves;
- the first reviewer of this wave will run again the faults of the last small round of wave 1 (the README says which): nothing for you to do, but do not plan to move the code they touch without saying so.
`

const F = COMMON('F', 'the logic of the scheduler of the cell reminders') + `
FOR TASK F, look in particular at:
- lib/platform/notifications/** (notifications.dart: the interface, NotificationKey and its two ranges, ScheduledNotification, NotificationContent, NotificationChannel, ScheduleOutcome, ShowOutcome, pending(), cancel, touches; fake_notifications.dart; plugin_notifications.dart) and test/platform/notifications/**; integration_test/cell_notification_test.dart;
- lib/rules/cell_age.dart: ageLimitDates and its result (AgeDated with from, limitDate, limitDateRaises, reachedFrom, reachedLevel, nearingFrom, nearingLevel, editedByUser; AgeNotDated; AgeNoDate; AgeDayGiven and AgeDayNotDecided; AgeWarningLevel and AgeLevelNotDecided), judgeCellAge; docs/step-7/rules.md, rule R13 and section 2.9 (what the scheduler reads, and the rules that the implementer of wave 1 wrote there for the scheduler: an unreadable GR5 schedules nothing; "shown at once" compares today with limitDate when the edge is open); test/cells/warning_dates_test.dart;
- lib/data/db/local_database.dart: the table of the remembered cell notifications and its methods (rememberCellNotification, cellNotificationsOf, cellNotifications, forgetScheduledCellNotifications, the Refusal shownAlready), units, cells, the stream changes(); docs/step-7/database.md on that table;
- D40 (l), word for word, and D41 (f) to (l) and (i), D42 (f): one notification for each installed cell and each age limit, on the day the time before the limit starts, at 09:00 local time; the same cell, limit and day never notify twice; a corrected date or an edited level that moves the day is a new notification if the new day is not past; shown at once when the time before has already started, the limit is not reached and nothing was shown for it; past the limit, none; a limit left open or that cannot be judged schedules nothing (D41 (h) narrows this); a cell that is changed loses its pending notifications; everything is scheduled again at each start, in the language of that moment; at each start and after an import the pending numbers of the range of the rows that the table does not hold are cancelled, then everything is scheduled from the table; the default importance; the time zone read at each scheduling; "shown" recorded only when the permission allowed it; the permission asked when the first notification would be scheduled, after one sentence of explanation (the explanation is a screen: wave 3 or 4; say what the scheduler offers so that a screen can do it), and the application is whole without it; a touch opens the unit of the cell (the "opens" value of the content; the navigation is wave 3 or 4);
- the requirements CHK-19, CHK-44, CHK-46, CELL-24, CELL-25, PLAT-11 and any other of M4 about the notifications: exact sentences, and D41 (m) (which tests the gate review asks for by name);
- correction-review-b-rules.md (S1, R1, R5) and correction-review-c-notifications.md (R2, R3, R4): one test for each open part of a schedule through the scheduler's own reading of ageLimitDates (open edge, GR4, GR5 absent, a level of 0 months, the low side); nearingFrom given is never without a day; what ShowOutcome.shown means; the fake has no zone;
- write out the DECISION TABLE of the scheduler: for one cell and one age limit, every combination of (the shape of the schedule: dated and decided, dated with an undecided part, not dated, no date) x (today before the day the time before starts, on it, between it and the limit, on or past the limit) x (what the table remembers: nothing, scheduled for the same day, scheduled for another day, shown for the same day, shown for another day) x (the permission: allowed, not allowed, not asked yet) gives which action (schedule, show at once, cancel and schedule, cancel, nothing) and what is remembered. Mark every row that no decision fixes: those are open points for the main session. Say also what happens to a notification of a cell that was removed, of a unit that was archived or deleted, of a cell whose position or type was corrected, and what the scheduler does when the table and the pending list of the phone disagree;
- the texts: the scheduler writes no text a diver reads. Propose the interface through which the title, the body, the name and the description of the channel are given to it (wave 3 or 4 fills it from the .arb files, in the language of the moment), and what the tests use;
- when the scheduler runs: at each start, after an import, and on which changes of the data (the stream changes()); propose it, without wiring it into lib/app.dart or lib/startup (wave 4), and say what wave 4 will have to call;
- a device probe is running now on Android 16 (does the alarm of a scheduled notification come back after "adb reboot" before the application is launched): its result is not known to you; say what in your design depends on it, if anything.
`

phase('Map')
const [d, e, f] = await parallel([
  () => agent(D, { label: 'map D: the settings of the shell and their wiring', phase: 'Map', agentType: 'Plan', model: 'opus' }),
  () => agent(E, { label: 'map E: the repository of units and cells for the screens', phase: 'Map', agentType: 'Plan', model: 'opus' }),
  () => agent(F, { label: 'map F: the logic of the scheduler of the cell reminders', phase: 'Map', agentType: 'Plan', model: 'opus' }),
])
return { d, e, f }
