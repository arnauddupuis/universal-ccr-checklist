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
  name: 'm4-wave-3-map',
  description: 'Milestone M4, third wave (the screens): three read-only planning agents map it (the frame of the screens and the home screen; the settings and the editor of the levels; the units and the cells) so that the main session can decide presentation and cut the briefs',
  phases: [
    { title: 'Map', detail: 'three planning agents on Opus, read only' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/'
const REP = ROOT + '/docs/step-7/reviews/m4/'

const COMMON = (letter, title) => `You are a planning agent for the project in ${ROOT} (a Flutter application, Android first: a digital pre-dive checklist for divers of closed circuit rebreathers). You are READ ONLY: you change no file, you create no file in the repository, you run no build and no test (reading files, grep, git log, git show, git diff and "python3 -I tools/gate.py M4" are fine). You may write notes only under /tmp/claude-1000/s/255942815893/scratchpad/map-w3-${letter}/ and should not need to.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and the owner of the project has asked that sub-agents never use it. Decide by yourself and report.

THE SAFETY RULE OF THE PROJECT (you do not receive its CLAUDE.md, so it is here): a diver's life depends on the checklist being right. Everything said about rebreathers, oxygen cells, thresholds or procedures must be sourced: a file and a location in input_data/, a section of REQUIREMENTS.md, a validated document in docs/, or the URL of a reputable source. Never fill a gap from memory or by supposition. If something is not sourced, it is an open question. Only the main session can talk to Arnaud, the domain expert: you return an open question about DIVING CONTENT in a list titled "Questions for Arnaud"; you do not guess and you do not pick a default. A point of ENGINEERING or of PRESENTATION (where a button goes, what a screen is called, the order of fields, the wording of a label that states no diving fact) is not a question for Arnaud (decision D20 of docs/step-7/decisions.md: the main session decides them and Arnaud overrules on a build): you list it under "Open points for the main session", each with the options and the one you would take and why. Never modify input_data/.

WHERE THE PROJECT STANDS. Milestones M0, M2 and M3 have met their gates. Milestone M4, "Units, cells, settings": its first wave is on main (schema version 2 and the data layer, the dates of the age limits, the notification plumbing). Its SECOND wave is written and is being reviewed now; it is NOT on main yet, and its code may still change in small ways. Read it where it is, read only:
- task D, the settings of the shell (theme, language, the dismissed notice on translations) and their wiring: ${WT}wf_44d224c3-b5c-1 (lib/data/settings/**, lib/app.dart, docs/step-7/shell-settings.md); its report: ${REP}wave-2-report-d-shell-settings.md;
- task E, the repositories that the screens read and write (units, cells, the diver's settings of the database, the age of a cell as a screen shows it, typed refusals): ${WT}wf_44d224c3-b5c-2 (lib/data/repositories/**, lib/startup/application_data.dart, docs/step-7/database.md, section "The repositories of the screens"); its report: ${REP}wave-2-report-e-repositories.md (its section "API for the next waves");
- task F, the logic of the scheduler of the cell reminders: ${WT}wf_44d224c3-b5c-3 (lib/reminders/**, docs/step-7/cell-reminders.md); its report: ${REP}wave-2-report-f-reminder-scheduler.md.
Read first, whole, in the main checkout:
- ${ROOT}/docs/HANDOFF.md, the section "Milestone M4: where it stands";
- ${REP}README.md (what wave 1 gave; its lists "Kept for the next waves of M4", wave 3 above all);
- ${ROOT}/docs/step-7/decisions.md, the rows D40 to D43 (the last four rows of its table), and D20: they are the specification of M4 by the main session, letter by letter. They are choices of the main session, not requirements; do not reopen them, but say so when two of them cannot both hold or when one cannot be done as written. Read also the earlier rows that speak of screens (the sizes of touch targets, the date field, the draft notice, the disclaimer above the navigator, the colours of the warning levels): search the table;
- ${REP}map.md, section 6 (the screens M4 needs, and the texts that are on no content sheet) and section 7 (the shared files);
- ${ROOT}/REQUIREMENTS.md, whole. For every requirement that a screen of yours proves, quote its sentence exactly; the numbers and sentences are in ${ROOT}/docs/step-7/requirements-reading.md; "python3 -I tools/gate.py M4" lists the 32 requirements of M4 and which are named by a test today. D41 (m) and D43 (af) say which requirements the review of the gate wants named by a SCREEN test: PLAT-11, CHK-01a to CHK-01f, CHK-19, CHK-44, CHK-46, CELL-24, CELL-25; and E's report lists those it prepared for a screen (CELL-05b, CELL-06, CELL-07b, CELL-11c, CHK-17, CHK-18, PLAT-21);
- ${ROOT}/docs/step-5/research/uiux.md, whole (the interface research: its numbered rules R1 to R8 are the source of presentation; cite the rule for each choice), and the plan ${ROOT}/docs/step-5/plan.md ("Technical choices", "Proposed defaults" P1 to P27, "How step 7 is run");
- the screens that exist: ${ROOT}/lib/ui/**, lib/navigation/**, lib/widgets/**, lib/theme/**, lib/l10n/*.arb (how a text is a draft, how the five languages are held), and their tests: test/ui/screens_test.dart (every screen in the four themes and at 200% text), test/navigation/**, test/l10n/**, test/support/app_fixtures.dart; ${ROOT}/docs/content/app-texts.md (the sheet of the application's texts, TX1 to TX19, and how a text gets on it).

THE THIRD WAVE writes the screens of M4: the home screen with the units and the age warnings of their cells; the settings; creating a unit; the screen of a unit; a cell, new or corrected; changing a cell; the editor of the levels of the cell types. Three planning agents map it at the same time:
- G, the frame and the home screen: the navigation, the providers and the view models (how a screen reads a repository, listens to the change signal, knows the date of today and the change of day), the home screen, how the warnings of a cell are shown (the colours of the levels, "at least", "not decided yet", "cannot be judged"), the shared files of the wave and HOW THE WAVE IS CUT into tasks that several implementers can write at the same time with their files kept apart;
- H, the settings screen (the diver's name, the default unit, the theme, Metric or Imperial, the language with the notice on translations) and the editor of the levels (the number of a level, "edited", back to the shipped value, a level that is not decided, an edit set aside);
- I, the units and the cells: creating a unit (model, name, number of cells, hardware options), the screen of a unit (its cells by position, their warnings, the draft notice, correcting, archiving, deleting), a cell new or corrected (type, manufacture date with or without a day, installation date, the count of recorded checklists before a corrected date is saved), changing a cell, a removed cell, an archived unit.
YOUR PART IS ${letter}: ${title}. Say exactly what your part needs from the other two and what it leaves to them.

WHAT YOU RETURN (markdown, complete, precise, with file paths and line numbers; it will be saved in docs/ and the briefs of the implementers will be cut from it):
1. "What exists": the code and the tests of today that your screens build on, change or must keep true (quote the lines), and the API of wave 2 that each screen calls (read it in the worktrees above; say where an API seems to lack something a screen needs: that is a finding for the main session, which can still have wave 2 corrected).
2. "The requirements": each requirement that a screen of yours proves, with its exact sentence, and the screen test that would prove it.
3. "What the decisions already fix": each letter of D40 to D43 and each rule of the interface research that binds your screens, quoted.
4. "The screens": for each screen, its route, what it shows in each state (loading, empty, the data, a failure of the data, each refusal that a write can meet), its fields and their rules (which are mandatory, the date field of lib/widgets, what a field refuses), its actions and what follows each, what it listens to, what it never does. Be concrete enough that two implementers would build the same screen. Presentation choices that no decision and no research rule fixes go to section 8, with your recommendation, and the screen is described with it.
5. "The texts": every text a diver reads on your screens, as a table: a key, the English words you propose, where it is shown, and its kind: (a) a label or a sentence that states no diving fact (the main session decides the words); (b) a sentence that states something about cells, limits, warnings or what the diver should do: quote the source of every such statement (REQUIREMENTS.md with its line, a content sheet with its row), or mark it "no source: question for Arnaud". Every text is a draft until Arnaud validates it (the sheet of the application's texts); say which existing texts of the sheet (TX1 to TX19) your screens use. Never invent a value, a limit, a duration or an advice.
6. "The view models and the tests": the view models, what each holds and how it is tested without a device; the widget tests screen by screen (which state, which requirement it may name beside its sentence); what must be added to test/ui/screens_test.dart (four themes, 200% text, the five languages) and to the navigation test; the faults a reviewer should try.
7. "Shared files and the cut of the wave": every shared file your screens change (the five .arb files, lib/navigation/**, lib/app.dart, test/ui/screens_test.dart, test/support/app_fixtures.dart, tools/check.sh, docs/content/app-texts.md) and what you need from the other two parts.
8. "Open points for the main session": presentation and engineering, each with options and your recommendation.
9. "Questions for Arnaud": diving content only, each written so that a diver can answer it without reading code; or "none". Questions R2, R4, R8, R9, R10, F14, Q2, Q4 are already filed: do not ask them again, say where your screens meet them and what the screen shows meanwhile ("present behaviour, not decided").
10. "What I did not read or could not settle".
`

const G = COMMON('G', 'the frame of the screens and the home screen') + `
FOR PART G, in particular:
- the navigation of today (lib/navigation/app_navigation.dart: one route), the disclaimer above the navigator, the providers of lib/app.dart (as task D leaves them), and the provider of DiverData that wave 3 must add (D43 (p)); propose the routes of every screen of the wave (with the two other parts' screens named, their arguments, what "back" does, what a touch on a notification will open in wave 4: the payload "unit/<id>"), the pattern of a view model over a repository (loading, the change signal, a read that fails, a write refused, disposal), who owns the clock (the date of today is given to the repository by the caller: D43 (k)) and what happens at midnight or when the application comes back to the foreground on another day;
- the home screen: D40 (k) and D43 (o), (n): for each unit that is not archived, the warnings of its installed cells with the colour of their level, "at least" shown as such, "not decided yet" kept for the screen of a cell, "cannot be judged" shown neutral; the default unit; the empty state (no unit yet: what the diver is offered); the draft notice (D32) and the notice on translations (TX9, D40 (m), D43 (g): which languages show it, shown once, dismissed for ever); what the home screen of today shows (the shipped models and their checklists) and what becomes of it: starting a checklist is milestone M5, so say what the home screen offers before M5 without promising it; the way to the settings, to a unit, to the creation of a unit;
- one shared widget for the warnings of a cell (used by the home screen, the screen of a unit and the screen of a cell): its inputs are the types of task E (CellAgeToday, ShownWarning, the entries not decided and those that cannot be judged), its colours those of lib/theme/warning_level_colours.dart; the texts of the warnings state diving facts: source each one (section 5), and say which already exist in the generated files or the sheets;
- section 2.9 of docs/step-7/rules.md must be corrected with the home screen (D43 (o)): say exactly which sentences;
- THE CUT OF THE WAVE: how many implementers, which files each owns, who owns the five .arb files and the navigation (one owner, or each task adds its keys in a file of its own that the main session merges: say what the tools of the project allow, tools/check.sh checks the keys of the five languages), in which order the tasks can run (what must be merged first), where a content-drafter puts the new texts on the sheet of the application's texts (D40 (o)), and what the reviewers of the wave should be (lenses);
- PLAT-30 and PLAT-31 (D43 (j)): read their sentences and say which test can honestly prove each in M4, or why none can.
`

const H = COMMON('H', 'the settings screen and the editor of the levels') + `
FOR PART H, in particular:
- the settings screen: CHK-01a to CHK-01f with their sentence; the diver's name (D43 (q): blank is "no name"), the default unit (D40 (c): with one unit it is the default; the choice among the units that are not archived; what is shown when none is chosen), the theme (three values, D40 (m)), Metric or Imperial (D40 (n): stored and shown, changes nothing else yet; "not chosen" is a state: what the screen shows then; PLAT-30, PLAT-31, D43 (j)), the language ("the language of the phone" and the five languages, applied at once; the notice on translations TX9 as a line beside the languages that need it: which, from REQUIREMENTS.md), a choice that could not be kept (D43 (i)); the way to the units, to the editor of the levels, to the archived units; a section on the reminders of the cells (D43 (ad): no switch; a sentence and a way to the settings of Android: say what the interface research asks, R6.12 to R6.17, and what belongs to wave 4, which wires the scheduler and asks the permission after one sentence of explanation);
- which of the two stores each setting uses (ShellSettings of task D; DiverSettingsRepository of task E) and how one screen holds both;
- the editor of the levels (D40 (i), D41 (d), CELL-07b, CELL-11c with their sentences; LevelEditor: editNumber, backToShipped, shippedOf, level, levels, EditableLevel, LevelEdit notEdited / applies / setAside, the refusals levelNotDecided and notShipped): the list of the levels by cell type, what a level shows (its number, its unit, its side, its warning level, all read from the files: never typed in the code), which can be edited (D40 (i): the number only; a level that the sheet has not decided cannot be edited; the linearity limit is not editable while F14 (a) is open), "edited by you" and back to the shipped value, an edit that the sheet has set aside (what the diver is told), what an edit changes for a checklist in progress (D40 (h)), the rules of the field (a number: which decimals, which bounds? no bound comes from memory: say what the files give and what is an open question), and the point that the README keeps "not decided yet, before the editor of the levels": a level whose CELL TYPE the sheet left undecided still takes an edit that applies (database.md, decision 55) against D40 (i): read the code and the decision side by side and give the options;
- the names of the levels, of the cell types and of the general rules as a diver reads them: where they come from (the generated files, in which languages) and what the screen shows when a name is missing.
`

const I = COMMON('I', 'the units and the cells') + `
FOR PART I, in particular:
- creating a unit: the models offered (the catalogue: shipped, retired, draft), its name (D43 (q)), the number of cells within what the model allows (CELL-04, CELL-05a, CELL-05b with their sentences), the hardware options and their names (D43 (t)), what happens next (the diver enters the cells: at once, or later? R10 is open: what the screen shows for a unit whose cells are not entered, as present behaviour);
- the screen of a unit: its cells by position (an empty position, two cells at one position in an old file, a cell beyond the count), the warnings of each cell (the shared widget of part G), the draft notice (PLAT-21 with its sentence, D32), correcting its name, its number of cells and its options (D40 (f): what is refused while a checklist is in progress or while cells are installed beyond the new count), archiving and bringing back (D40 (d), D42 (a), (e): no screen offers a change of cell on an archived unit), deleting (only with no recorded checklist; the refusals; the confirmation, with the interface research's rule on destructive actions); the removed cells of the unit; the checklists of the unit are M5 and later;
- a cell, new or corrected: its position, its type (CELL-06 with its sentence; every type offered on every unit is present behaviour, R9), the manufacture date with or without a day (CELL-02, CELL-22, ManufactureDate), the installation date (CHK-18 with its sentence; D40 (j): no "approximate" mark; D43 (s): the date field offers no day after today: read lib/widgets/date_field and say whether it can), which fields can be corrected and when (D40 (f), D43 (r): the write is tried and the refusal shown), the count of recorded checklists said before a corrected installation date is saved (D40 (g): the sentence, the confirmation), the overlap refusal (D41 (b)), what the screen of a cell shows of its age: the warnings, "not decided yet" (D40 (k)), the days of its limits from CellDetail.dates (which days are given, which are "not decided"), a removed cell;
- changing a cell (CHK-17, CELL-19 with their sentences; D40 (e)): one action, today by default, another date possible, the type of the new cell (the same by default?), its manufacture date; what the diver sees after; the refusals (a checklist in progress: D41 (a));
- every refusal of DiverRefusal: on which screen it can appear and the sentence that explains it (section 5: these sentences say what the diver must do; none states a diving fact that is not sourced);
- what wave 4 must put around deleteUnit, changeCell and archiveUnit (the reminders): the screens of this wave must leave one place for it.
`

phase('Map')
const [g, h, i] = await parallel([
  () => agent(G, { label: 'map G: the frame of the screens and the home screen', phase: 'Map', agentType: 'Plan', model: 'opus' }),
  () => agent(H, { label: 'map H: the settings screen and the editor of the levels', phase: 'Map', agentType: 'Plan', model: 'opus' }),
  () => agent(I, { label: 'map I: the units and the cells', phase: 'Map', agentType: 'Plan', model: 'opus' }),
])
return { g, h, i }
