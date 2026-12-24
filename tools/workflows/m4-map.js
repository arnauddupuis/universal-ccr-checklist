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
  name: 'm4-map',
  description: 'Milestone M4 (units, cells, settings): one read-only planner maps the facts that the main session needs before it cuts the milestone into tasks',
  phases: [
    { title: 'Map', detail: 'one read-only planning agent on Opus 5.5 reads the plan, the requirements of M4 and the code as it is' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'

const TASK = `You are a read-only planning agent for the project in ${ROOT}: "Universal CCR Checklist", a Flutter application (Android first), a digital pre-dive checklist for Closed Circuit Rebreather divers. You change NO file. Your final answer is a report in markdown, written for the main session, which will cut milestone M4 into tasks for implementers from it. Report FACTS with their file and line; where you give an opinion, say that it is one.

THE SAFETY RULE OF THIS PROJECT (it applies to you): a CCR diver's life depends on the checklist being right. Everything said about rebreathers, O2 cells, thresholds or procedures must be sourced: cite a file and location (REQUIREMENTS.md, a file of docs/, a file of input_data/) for every domain claim. Never fill a gap from memory or by supposition. If something is not sourced, it is an open question: list it under "Open points", never guess, never pick a default. You do not talk to Arnaud, the domain expert.

Read first: ${ROOT}/CLAUDE.md; ${ROOT}/REQUIREMENTS.md, whole (it is the source of truth); ${ROOT}/docs/HANDOFF.md, whole (it says where the project stands: milestones M0, M2 and M3 have met their gates; read with care "Kept for later from M2, by milestone" and "Kept for later from M3, by milestone", their lines for M4, and "Left by the review of the gate of M3"); ${ROOT}/docs/step-5/plan.md: "Technical choices", "Data model", the row of M4 in "Milestones", "Proposed defaults", "How step 7 is run", and the answers of Arnaud that concern units, cells and settings (A13, A15, A16, A17, A19, A20, A28); ${ROOT}/docs/step-7/gates.md (row M4, and "Requirements that two milestones must prove": CHK-19, CHK-31, CHK-32, and the sentence on PLAT-21); ${ROOT}/docs/step-7/decisions.md (D6, D20 to D39; these are decisions of the main session, not requirements); ${ROOT}/docs/step-7/questions-for-arnaud.md (which questions are still open: R2, R4, F14, U1 to U9 and others); ${ROOT}/docs/step-7/database.md and ${ROOT}/lib/data/db/schema.drift (schema version 1 is CLOSED: any change of it is a version 2 with a migration); ${ROOT}/docs/step-7/seeding.md; ${ROOT}/docs/step-7/rules.md, sections 2.9 and R7; ${ROOT}/docs/step-5/research/build-test.md, sections 3 and 7 (the notification plugin, its permissions, compileSdk 37) and ${ROOT}/docs/step-5/research/uiux.md where it gives rules for settings, forms and lists. Then the code as it is: ${ROOT}/lib (lib/data/db/local_database.dart is the interface of the database; lib/data/repositories; lib/data/settings; lib/startup; lib/ui; lib/navigation; lib/rules/cell_age.dart; lib/l10n), ${ROOT}/test (its layout), ${ROOT}/integration_test, ${ROOT}/tools/check.sh, ${ROOT}/pubspec.yaml.

The plan's row of M4: "Settings (name, units, default unit, theme, measurement system, language), creating a unit with its number of cells and its hardware options, cells changed one by one, the cell-type editor, the age warnings on the home screen (an info one month before each of the three limits, a warning at the limit, an info for a missing manufacture date), one notification per cell and per limit, when the month before the limit starts (A16)". Its gate: "Tests of each warning date, for today and for a run in the past. A device test asserts that the notification is pending after the application starts and after a restart of the device."

WHAT TO RETURN, in this order, each as a table or a short list:

1. THE REQUIREMENTS OF M4. Run "python3 -I tools/gate.py M4" from ${ROOT} (it only reads) and read the section of M4 in docs/step-5/requirements-coverage.md. For EACH requirement of M4 (and PLAT-21, CHK-19, CHK-31, CHK-32 as gates.md says): its number; its sentence in REQUIREMENTS.md, quoted word for word with its line; what exists today that serves it (file and symbol), or "nothing"; what M4 must add; whether it rests on a question that is still open in docs/step-7/questions-for-arnaud.md (name the label).
2. THE SCHEMA. For every thing that M4 must store or change, say whether schema version 1 can hold it AS IT IS, by table and column, quoting the lines of schema.drift: the settings (the diver's name, the default unit, the theme, the measurement system, the language, the settings of a timer's end if M4 owns them); a unit (name, model, number of cells, hardware options); a cell (type, position, manufacture date with or without a day, installation date that may be empty or approximate, removal date); the edit of a cell-type level by the user and dropping that edit; replacing a cell at a position in one transaction (is "one installed cell per position" held by the schema, by a trigger, or by nothing?); correcting a cell or a unit after it was created; what a notification needs to remember so that it is "sent once per cell and per limit". For each: "version 1 holds it" with the columns, or "needs version 2" with exactly what is missing. Then list every method that lib/data/db/local_database.dart has today for units, cells, cell types and settings, and every method that M4 needs and that is missing.
3. THE SETTINGS TODAY: where each setting lives (lib/data/settings, shared_preferences, decision D6 and D30), what moves in M4 and what a move costs (a migration of the stored choice "do not show anymore" of the disclaimer?).
4. THE RULES THAT M4 CALLS: what lib/rules gives today for the age warnings of a cell outside a run (judgeCellAge, runCellOf, CellRulesData, CurrentCellTypes) and what is missing for "one notification per cell and per limit, when the month before the limit starts" (the dates themselves); the leftovers listed in the handoff.
5. NOTIFICATIONS: what the research says must be added (the plugin and its version, the permissions and receivers in the Android manifest, compileSdk), which files change (pubspec.yaml, pubspec.lock, android/app/src/main/AndroidManifest.xml), whether the check of tools/check.sh on the permissions of the release manifest (decision D33, requirement PLAT-07 "Offline first") would still pass with those permissions, and how the gate's device test can assert "pending after a restart of the device".
6. THE SCREENS: what exists in lib/ui and lib/navigation today (the home screen, the disclaimer, the failure screen), how a screen is added (AppRoutes, AppNavigation.screens), how texts are added (lib/l10n/app_*.arb, five languages; which texts are drafts), and the list of screens that M4 needs, each with the requirements it serves. Which texts of M4 a diver reads that are on NO content sheet yet (docs/content/app-texts.md).
7. SHARED FILES: for each file that "How step 7 is run" of the plan gives one owner at a time (the dependency files, the translation files, the database schema, the navigation, tools/check.sh, the content sheets), which parts of M4 would need to change it.
8. OPEN POINTS: every decision that M4 cannot avoid and that no file decides, sorted in two lists: "engineering or presentation (the main session decides)" and "diving content (only Arnaud can answer; which label of questions-for-arnaud.md already asks it, or that none does)". For each, the sentence or the code that makes it unavoidable. Among them, say what the files give on: what an edit of a level does to a run in progress (D23); which rule holds the copies of the cells of one run together; a corrected installation date and a past record; the smallest number of cells a unit may go down to; the "language" setting against "The application follows the language of the phone."; whether the linearity limit (75%) is one value or a level the user edits (F14); the age of a cell in a checklist dated in the past (R4); the installation date of a cell created for a past checklist (R2).
9. In fifteen lines at most, your OPINION, marked as such: an order of work in waves, with the parts that can run in parallel without touching the same files.

Keep the whole report under 900 lines. No file is to be written: your final message IS the report.`

phase('Map')
const report = await agent(TASK, { label: 'planner: the facts of milestone M4', phase: 'Map', agentType: 'Plan', model: 'opus' })
return { report }
