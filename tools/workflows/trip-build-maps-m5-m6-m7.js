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
  name: 'trip-build-maps-m5-m6-m7',
  description: 'Arnaud wants to run the Sidewinder checklist on his phone on a dive trip that starts Sunday 2026-12-13: four read-only planning agents on Opus 5.5 map milestones M5, M6 and M7 and list what is still open in the content, then one more cuts a field-test build out of the three maps',
  phases: [
    { title: 'Map', detail: 'M5 running a checklist; M6 timers and worksheet; M7 completion and history; the open content of a Sidewinder run' },
    { title: 'Cut', detail: 'one plan of waves and tasks for a build on Saturday, and what waits until after the trip' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const CO = ROOT + '/.claude/worktrees/review-m4w2-d'
const GIVE = '/tmp/claude-1000/s/999080772659/scratchpad/sw3/give/'

const COMMON = `You are a read-only planning agent for the project "Universal CCR Checklist", a Flutter application (Android first): a digital pre-dive checklist for Closed Circuit Rebreather divers. You write NO file and change nothing: your final answer IS the document (markdown), which the main session saves under docs/step-7/reviews/m5/.

SAFETY RULE OF THE PROJECT (you do not receive its CLAUDE.md, so it is given here): a diver's life depends on the checklist being right. Everything said about rebreathers, O2 cells, thresholds, durations or procedures must be sourced: a file and location in the repository (REQUIREMENTS.md with its line, a validated document under docs/, a content sheet under docs/content/). Never fill a gap from memory or by supposition: what is not sourced is an open question, listed at the end under "Questions for Arnaud" (Arnaud is the domain expert and the only user so far; only DIVING questions go there, each short, answerable by a letter or by yes or no, proposing no answer; engineering and presentation are never questions for him: you decide or leave them as "Points for the main session"). Do NOT call the "advisor" tool, at any moment, even if your instructions suggest it.

WHERE TO READ: the checkout ${CO}, a detached checkout of main (commit 0cc8de6). Start every shell command with "cd ${CO} &&". Read only; run no build, no test, no tools/check.sh (the checkout has no generated code; Flutter is not on PATH and you do not need it). "python3 -I tools/gate.py M5" (or M6, M7) only reads files and is safe: it lists the requirements of a milestone that no test names yet. Do not read or write the other folders under .claude/worktrees.

THE SITUATION (2026-12-07, a Monday). Milestones M0, M2 and M3 have met their gates. M4 (units, cells, settings) has three of its four waves on main: the data layer, the rules, the screens of the home, the settings, the units and the cells, on a frame of screens (docs/step-7/reviews/m4/wave-3-for-h-and-i.md, and the section "The third wave" of docs/step-7/reviews/m4/README.md). Its last wave is being written now in another worktree: it wires the cell reminders (lib/startup, lib/app.dart, lib/navigation/app_navigation.dart, lib/ui/common/cell_reminders*.dart; docs/step-7/reviews/m4/wave-4-map.md and decision D59 say how), and a small task after it adds a time limit to a write of a form. NO SCREEN RUNS A CHECKLIST YET. Arnaud said today: he leaves on a dive trip on SUNDAY 2026-12-13 and wants to TEST the application there, on his own Android phone, by actually running the Sidewinder checklist before his dives; the measurement of the paper import (milestone M1) is pushed to later. So the next work is M5 (running a checklist), M6 (timers and the linearity worksheet) and M7 (completion, abort, history), in that order of need, and a build that can be installed on his phone on SATURDAY 2026-12-12. It is a test build: every content sheet is still a draft, the application says so on screen, and he keeps his paper checklist; but what the application shows and records must be RIGHT, and what it cannot yet judge must be said as such, never guessed.

READ, in this order:
1. REQUIREMENTS.md, whole: it is the source of truth and wins over every other file.
2. docs/step-5/plan.md: "Milestones" (rows M5, M6, M7 and their gates), the data model, "How step 7 is run", its "Proposed defaults" P1 to P31 and the "Answers from Arnaud" that concern a run; docs/step-7/gates.md (rows M5 to M7); docs/step-5/research/uiux.md for every rule of the interface you cite (cite the rule number).
3. docs/step-7/requirements-reading.md: the rows of your milestone (the gate tool lists their identifiers), each with its sentence.
4. docs/HANDOFF.md: "Kept for later from M2, by milestone" and "Kept for later from M3, by milestone" (the lines for M5, M6 and M7), and "Left by the review of the gate of M3"; docs/step-7/reviews/m4/README.md: "Kept for later milestones" and the lines for M5 of "The third wave".
5. docs/step-7/decisions.md: read the whole table once, fast, and keep what concerns a run (among them D21, D23, D28, D30 to D32, D34 to D39, D44, D45, D51, D53, D56, D58): they are choices of the main session, not requirements.
6. The code that a run screen stands on: lib/data/db/local_database.dart (the methods of a run: start, save a value, a step, a note, the warnings, close, abort; what is one transaction), lib/data/repositories/** (RunStarter, RunCloser, the catalogue, the units and the cells), lib/data/format/** (the model of a checklist file: rows, steps, values, worksheets, limits, durations, notes, hardware options, texts), lib/rules/** with docs/step-7/rules.md (judgeRun and its parts, what each warning carries, "not judged"), docs/step-7/database.md and docs/step-7/checklist-format.md, lib/core/** (numbers, dates), lib/widgets/**, lib/ui/common/** (the frame: the bar, the base of a view model, write outcomes, notices, the screen cases of test/ui/screen_cases and test/ui/screens_test.dart), lib/navigation/**, lib/ui/home/**, lib/theme/** (the three warning levels), lib/l10n/app_en.arb (which texts exist).
7. The content that the screen will show first: the Sidewinder sheet as it will be on main tomorrow, ${GIVE}sidewinder.md (read only; its reading copy is ${GIVE}sidewinder.view.md, the fastest way to see the checklist as a diver reads it), the cell types sheet docs/content/cell-types.md, the sheet of the application's texts docs/content/app-texts.md, and docs/content/FORMAT.md for what each line means.

Be exact and brief: the reader is the main session, who knows the project; it wants file paths, method names, line numbers, requirement identifiers and the list of tests, not explanations.
`

const MAP = (m, title, focus) => COMMON + `
YOUR TASK: THE MAP OF MILESTONE ${m}, "${title}", so that the main session can cut it into tasks for implementers (each in its own git worktree, in parallel where their files do not overlap) and write their briefs. Two other agents map the two neighbouring milestones at the same time and a fourth lists what is open in the content: do not do their work, but say at each border what you need from them.
${focus}

WHAT THE MAP MUST HOLD (tables where they help; every claim with its file and line):
A. The requirements of ${m}: each identifier with its sentence (quoted from REQUIREMENTS.md with its line), and a mark: TRIP (the Sidewinder checklist cannot be run, or what it records would be wrong or misleading, without it) or LATER (it can wait until after the trip without a diver being told something wrong), with one line of reason. Be strict: a week is short. Anything about another unit than the Sidewinder, about creating, sharing or importing, about statistics, is LATER unless the Sidewinder list needs it.
B. What exists today that this milestone stands on, precisely: the methods of the layer and of the repositories with what each reads, writes and refuses; what the rules give and need as input; what the frame gives a screen; what is MISSING in the layer, the rules or the format for this milestone (a method, a signal, a column: say whether it needs schema version 3, which is expensive: database.md, "Adding a schema version").
C. What must be built, as work items, each with: the requirements and decisions behind it (quoted), the files it creates or changes, the tests it needs (name the test that the gate asks; the faults worth planting), what can go wrong, and its mark TRIP or LATER.
D. A proposed cut into tasks for implementers: the set of files of each (no file in two tasks at the same time, or say who owns the shared file and the order of the merges), what each needs from the others and from the two neighbouring milestones, what can run in parallel and what must be sequential. Prefer few tasks with clean borders.
E. The screens: for each, its route, its states (loading, empty, each error), what it shows for the Sidewinder list row by row KIND (a header field, a step with a tick, a step with a value, a value per cell, a note, a worksheet, a timed step), how a warning is shown in place at each of the three levels and how "not judged" and "at least this level" are shown (decision D37; docs/HANDOFF.md, "Kept for later from M3": a recorded row whose limit was open means "at least"), with the rule of uiux.md behind each choice. The diver is standing at the water with wet hands and gloves: large targets, one touch to pass a step, nothing lost if the phone sleeps or the application is killed (every change is saved at once: decision D34).
F. "Open points": each with the decision you recommend to the main session and why (engineering and presentation). "Questions for Arnaud": diving content only, or "none"; before writing one, search REQUIREMENTS.md, docs/step-7/questions-for-arnaud.md, the plan's "Answers from Arnaud" and the "Arnaud:" lines of the sheets: he has asked for fewer questions, and a question that he already answered is the worst finding.
`

const M5 = MAP('M5', 'Running a checklist', `YOUR FOCUS: starting a checklist for a unit from the home screen or the screen of the unit; the header pre-filled, with the date and the time editable; the scrollable list of the steps; the states of a step (pass in one touch, fail and skip behind a second control) and which steps may be skipped; typed values with their mandatory rule, their units (the Metric or Imperial setting for a depth), the decimal mark of the phone's region (lib/ui/common/decimal_mark.dart), values per cell in the order of the dive computer; the warnings shown in place as soon as a value is typed, without recording a half-typed number as a warning (docs/HANDOFF.md: "Before M3 records its first warning": replaceWarnings or the closing transaction; what the screen keeps of a half-typed number); printed notes, free notes, location and buddy; the steps and values that depend on a hardware option of the unit; the draft notice (where it is and is not shown: the handoff records Arnaud's answer: not at the top of a running checklist); a checklist left and found again in progress (one run at a time: say what M5 needs of it and what is M7's); the cells of the unit as the run freezes them. The timers of a timed step and the worksheet are M6: say what a timed step and the worksheet rows show in M5 WITHOUT M6, so that the list is usable if M6 slips (for example a tick with its printed duration shown, and the worksheet's values typed with no computed result), and the exact seam where M6 plugs in.`)

const M6 = MAP('M6', 'Timers and worksheet', `YOUR FOCUS: the timers of each kind of duration that the format and the rules know (a minimum to hold, a maximum, a duration with a default: read lib/data/format and rules.md for the kinds; the Sidewinder's pre-breathe, its positive and negative checks and its oxygen flush as the sheet writes them), how a timer ends (display, vibration, sound, an alert when the application is in the background or the phone sleeps: which Android permission and which plugin, with what is already in the manifest and in lib/platform/notifications; a timer must survive the application being killed: it is a recorded start time, not a ticking counter), the time held as the rules need it (docs/HANDOFF.md, "Kept for later from M3": no timer run means no time held, never 0; a timer that runs to its end records a time equal to the duration; a timer asks a row only for its own decided role), and the linearity worksheet of the Sidewinder filled over several steps (the millivolts in air, the oxygen flush, the millivolts in oxygen, the computed values and the linearity per cell, cut and never rounded: REQUIREMENTS.md and decision D21; the readings are the reference, real linearities go above 100%), its result and its warning texts (TX10, TX11 and the others of docs/content/app-texts.md), the worksheet definition WD1 of the cell types sheet with its parts. Say exactly what M6 needs from the run screen of M5 (the seam: a widget per row kind, a view model, a clock that tests control) so that the two can be written at the same time by different implementers.`)

const M7 = MAP('M7', 'Completion, history, reminders', `YOUR FOCUS: one checklist at a time; the big button and the final confirmation (Arnaud's yes to Q24 of the sheet of the application's texts: the first touch opens the confirmation with the list of warnings, failed and skipped steps, the second completes; "Aborted / Do not dive" first on a critical warning; line 171 of REQUIREMENTS.md still says one click, and question W8 asks him for a new sentence: build what his answer to Q24 says, and say it); what stops a completion (a mandatory value missing, a mandatory step unanswered: a required value belongs to its step, decision D46 (a) as FORMAT.md now says it: asked when the step is passed; today NOTHING in lib/ reads the "required" flag outside lib/data/format: say where the check goes, the rules or the screen, and what the closing transaction must refuse); aborting at any moment with a second confirmation and an optional reason (an abort is never stopped by its reason nor by the rules: decision D36 and the handoff's lines for M5 and M7); cancelling; the two closing lines after a completion only; the list of past checklists of a unit and the screen of one past checklist read from its own frozen row (decodeFrozenRun; a light read of the runs for the list: the handoff says each run comes with about 50 KB today), with "at least this level" and "could not be judged" shown as such; the hash of a closed run verified. The offer to redo the positive check after a long pause, the reminders of the name of the milestone and anything about several units are LATER unless a sentence of REQUIREMENTS.md makes a Sidewinder run wrong without them: say which.`)

const CONTENT = COMMON + `
YOUR TASK: THE INVENTORY OF WHAT IS STILL OPEN IN THE CONTENT THAT A RUN OF THE SIDEWINDER CHECKLIST SHOWS, so that the main session can put to Arnaud, ONCE, the shortest possible list of diving questions before Saturday, and knows what the screen must show as "not decided" if he does not answer. Three other agents map the code of milestones M5, M6 and M7: you do not.
Read with care: ${GIVE}sidewinder.md whole (and its reading copy), docs/content/cell-types.md whole, docs/content/app-texts.md whole, docs/content/FORMAT.md for what a "? (Qn)" is, docs/step-7/questions-for-arnaud.md whole (which labels are answered: the "Arnaud:" line under each; which were sent to him and which are filed and not sent: docs/HANDOFF.md says it, and docs/step-7/last-message-to-arnaud.md with the chat files docs/step-7/chat-*.md), docs/step-7/rules.md for what the rules do with an open limit, level or role (decision D37: judged by what every possible answer shares; "not judged"; "at least"), and lib/rules only as far as needed to say what a diver would be shown.
WHAT YOUR ANSWER HOLDS:
A. A table of EVERY mark "? (Qn)" and every open question that the generated Sidewinder file, the cell types file or the application's texts file still carries for a diver who runs the Sidewinder list with galvanic cells (and, apart, with a solid state sensor): where it is (sheet, block, line), what it leaves undecided (a level, an edge, a unit, a text, a role, a duration), which question decides it and whether that question was SENT to Arnaud, is filed and NOT sent, or waits for a general question (F2, F14, F19, W9 and so on: quote each question's own words), and WHAT THE DIVER SEES TODAY because of it (a warning missing, a "not judged", an "at least", a field without a unit, a text marked draft).
B. From that table, the list that matters for the trip, in order of what it costs a diver: first whatever makes a reading that the sources call dangerous go unjudged or be judged lower than every possible answer; then what shows "not judged" on a common, healthy reading (noise that teaches the diver to ignore the line); then units and texts. For each: the ONE short question that would close it, in the words already filed where they exist (give the label), never a new wording when a filed one exists, and never a proposed answer.
C. What does NOT need him: open points that are decided by a sentence of REQUIREMENTS.md, by one of his answers, or by a decision already taken, but not yet written on a sheet (quote the source): these are work for a content-drafter, not questions.
D. The texts of the application that a run needs and that do not exist yet on docs/content/app-texts.md nor in lib/l10n/app_en.arb (the docs/HANDOFF.md lists some: the three new warnings of M3, "at least", "could not be judged", the failure screen): a list of what must be drafted, each with the sentence of REQUIREMENTS.md or the general rule of the cell types sheet it must say. You draft nothing.
E. "Questions for Arnaud": the final batch, as short as it can be, each with its label; and "Points for the main session".
`

const CUT = (m5, m6, m7, content) => COMMON + `
YOUR TASK: ONE PLAN FOR THE TRIP BUILD, cut out of three maps that three planning agents wrote at the same time without seeing each other, and of an inventory of the open content. You read the four documents below critically (they may overlap, contradict each other or the code: check in the checkout where they disagree, and say who is right), then you write the plan that the main session will run from tonight (Monday 2026-12-07) to a build installed on Arnaud's phone on SATURDAY 2026-12-12.
HOW THE WORK IS RUN (docs/step-5/plan.md, "How step 7 is run"; docs/HANDOFF.md): implementers on Opus, each in its own git worktree, in parallel when their files do not overlap; each task is then read by reviewers who did not write it (two lenses, plus a domain-checker when domain values or texts are shown), corrected once, read again, merged by the main session, one branch at a time, with tools/check.sh at exit 0 after each merge. A task of the size of one screen with its view model and tests has taken about two to four hours from brief to merge, reviews included; three or four can run at the same time. A device test on an Android 16 cloud device ends each milestone. Today the last wave of M4 is still running and touches lib/startup, lib/app.dart, lib/navigation/app_navigation.dart and lib/ui/common/cell_reminders*.dart: a task that needs those files starts after it is merged (expected tonight) or says exactly which lines it needs.
WHAT THE PLAN HOLDS:
1. THE TRIP BUILD, stated in ten lines: what Arnaud can do with it at the water (start the Sidewinder list for his unit, each row kind, the timers, the worksheet, complete or abort, see it in the history), what it does not do yet, and what it shows as "draft" or "not decided".
2. The waves, day by day from tonight to Saturday: for each wave, its tasks (two to four in parallel), for each task its name, the work items it takes from the maps (by their identifiers there), its files (no file in two tasks of the same wave; shared files named with their owner and the order of the merges: the five .arb files, the routes, test/ui/screens_test.dart and its cases, test/support), what it needs merged before it starts, its tests and the test of the gate it carries, and the reviewers' lenses. The first wave must be startable TONIGHT on main as it is (commit 0cc8de6), beside the last wave of M4: say exactly which tasks can.
3. The seams that let the waves run in parallel: the interfaces to write FIRST (a row widget per kind, the view model of a run, a clock for the timers, the route of a run), who writes them, and in which file, so that later tasks only fill them.
4. What is cut from M5, M6 and M7 for the trip and comes back after it (by requirement identifier), with the reason each cut tells no diver anything wrong; and the order in which to cut MORE if a wave slips (what is dropped first on Thursday, what on Friday), ending with the smallest build that is still worth installing.
5. The risks, each with what decides it early: schema version 3 (needed or not: say it with the evidence of the maps and the code; if needed, it is one task done first, alone, with its migration and kept file); the alert of a timer in the background; the size of the closing transaction; the tests of every screen at 200% in five languages for long lists; the device.
6. The gates: what of the gates of M5, M6 and M7 (docs/step-7/gates.md) is met by the trip build and what is left for after the trip; which device test runs before the build is handed over, in which order, on what.
7. The batch of diving questions for Arnaud, final and minimal: from the inventory and the three maps, deduplicated, each with its label and the sheet it lives on, in the order of what it costs a diver; and what the build does for each if he does not answer before Saturday.
8. "Points for the main session": decisions to take before the first brief is written, each with your recommendation.

THE MAP OF M5:
${m5}

THE MAP OF M6:
${m6}

THE MAP OF M7:
${m7}

THE INVENTORY OF THE OPEN CONTENT:
${content}
`

phase('Map')
const [m5, m6, m7, content] = await parallel([
  () => agent(M5, { label: 'map M5: running a checklist', phase: 'Map', agentType: 'Plan', model: 'opus' }),
  () => agent(M6, { label: 'map M6: timers and worksheet', phase: 'Map', agentType: 'Plan', model: 'opus' }),
  () => agent(M7, { label: 'map M7: completion, abort, history', phase: 'Map', agentType: 'Plan', model: 'opus' }),
  () => agent(CONTENT, { label: 'inventory: what is open in the content of a Sidewinder run', phase: 'Map', agentType: 'Plan', model: 'opus' }),
])
if (!m5 || !m6 || !m7) {
  log('a map is missing: the cut is not run')
  return { m5, m6, m7, content, cut: null }
}

phase('Cut')
const cut = await agent(CUT(m5, m6, m7, content || '(the inventory did not come back)'), { label: 'the plan of the trip build', phase: 'Cut', agentType: 'Plan', model: 'opus' })
return { m5, m6, m7, content, cut }
