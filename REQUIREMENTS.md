# Universal CCR Checklist

## Introduction

The goal of this project is to create a mobile application for Android as a primary target and iOS as a future secondary target.
The application is a universal digital Closed Circuit Rebreather checklist for technical scuba divers.
"Universal" means that we are going to ship the application with a couple of pre-configured checklists but the user can add its own (and even share it through an import/export mechanism).

**CRITICAL KNOWLEDGE:** CCR divers life are in danger if the checklist is not completed correctly. Nothing about the checklists, the cells or the thresholds may be left to memory or supposition: it comes from the input data, from reputable sources, or from asking Arnaud.

The application does not replace the manufacturer's procedures or proper rebreather training. It must say so in a disclaimer. I validate a proposal for its text. A build may go to the testers, or to my own phone, with a disclaimer text that I have not validated yet. It is shown when the application starts, with a "Do not show anymore" checkbox, and an "Accept" button blocks the application until it is accepted. It remains on until the diver clicks on "Accept". It is not shown again when the application loses focus and comes back from the background, even hours later. When the text of the disclaimer changes, it is shown again, also to a diver who ticked "Do not show anymore". When Android has stopped the application, or has closed only its screen, the application starts again from its first screen when the diver comes back: the disclaimer is then shown again if "Do not show anymore" was not ticked.

## Project steps

The project needs to follow the following steps:

1. In the input_data/checklists_templates directory, there are a couple of checklists for popular rebreathers (FX CCR, JJ, Optima CM, rEvo, Sidewinder and Symbios CM). They need to be analyzed for the AI agents to understand and document what a checklist for CCR divers is, what are the similitudes between all of them, the differences, as well as the type of data expected for each fields.
2. In the input_data/scanned_checklists directory, there are a list of my own Sidewinder checklist. They need to be analyzed to understand how they are actually filled. A feature of the application will be to scan a hand-filled form to add it to the list (using OCR).
3. Once the data are analyzed generate a report with the AI agent's conclusions. The agent need to ask any questions he may have, leave nothing to memory or supposition (see **CRITICAL KNOWLEDGE** above: the agent needs to **understand** the checklists and their usefulness), access reputable sources on the internet to complete its knowledge and ask me as an experienced technical and CCR diver for any information it may miss.
4. Validate the report with me (Arnaud).
5. Once the report is validated, create a plan for the development of the application features (see below). During that phase, research current UI/UX recommendations for mobile applications.
6. Validate the plan with me.
7. Develop the whole application for Android with Flutter, using Android Studio (/home/arnaud/Local_Installs/android-studio) and Genymotion (see `Tooling` below).
8. Report when the first version is available, fully functional and fully tested (see `Testing and definition of done` below).

Every report and plan is written into a document in the `docs` directory, with a summary given in the chat.

## Platform and distribution

- **Framework:** Flutter, one code base for Android now and iOS later.
- **Minimum Android version:** Android 14.0 (API 34).
- **Distribution:** Google Play Store, and an APK on GitHub if we can. I also want a version signed with a private key of ours, for people to install the application without using the Play Store if they so desire. Both versions have the same signature: we generate our own signing key and give a copy of it to Google when Play App Signing is set up. F-Droid is not a target, so Google Play SDKs can be used. Distribution should not be a blocker: if the only viable way is to distribute through the Play Store, we stick with it. The Play developer account is a personal one. The privacy policy is hosted on GitHub. The first version may ship without a unit whose checklists are not validated in time. A build goes to the testers with all the units we have, or else we will not be able to collect feedback. On a unit that I have not validated yet, the application shows a visible notice, for example "Draft, not validated: do not use it for a dive". The account was created in 2017 and deactivated for inactivity; its recovery is asked, and we assume that it will count as created after 2023-11-13.
- **Name:** the application is called "Universal CCR Checklist". The name under the icon is "CCR Checklist". The application ID is `io.github.arnauddupuis.universalccrchecklist`: the project is hosted at https://github.com/arnauddupuis/universal-ccr-checklist/ and its website will be at https://arnauddupuis.github.io/universal-ccr-checklist/ (GitHub Pages, branch `gh-pages`).
- **License:** Apache 2.0. The copyright owner is Arnaud Dupuis. The copyright notice appears on the "About" screen and in a NOTICE file, with the year starting at 2026. Every source file gets the Apache header.
- **Offline first:** offline is the main target. Only the Google Drive backup needs a network.
- **Field conditions:** the application is used at dive sites. It must be readable in sunlight, usable with wet hands (large touch targets) and keep the screen on while a checklist is running.
- **Units:** a setting, Metric or Imperial. In the first version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet and weights to pounds (lb). With the Imperial setting, the reminder "a bubble check before 3 m" is shown in feet. PO2 is always in bar, even for people using imperial units.
- **Languages:** English by default, with translations for French, Spanish, German and Polish. The application follows the language of the phone. All the pre-configured checklists are translated for the first version. I validate the English and the French; the other languages are reviewed by independent agents, and the application says in those languages that the translation was not checked by a human diver.
- **Dates:** YYYY-MM-DD. The time of a checklist is written on 24 hours, with no seconds, in every language, English included: for example "14:05".

### Tooling

- Flutter SDK: /home/arnaud/Local_Installs/flutter/
- Android Studio: /home/arnaud/Local_Installs/android-studio
- Genymotion Cloud account through the Genymotion Skill (/home/arnaud/Code/Genymobile/genymotion-skills/ using branch feat/agent-ready-skill).
- Local Genymotion with gmtool (/home/arnaud/Local_Installs/genymotion) can be used instead if it is easier.
- The Genymotion Skill is available in the project as `.claude/skills/genymotion`, a symbolic link to the checkout above.
- Genymotion Cloud is used with `gmsaas`, which is installed and in the PATH. For testing on Android 16, use the recipe with UUID `dba512d7-021a-4f18-8fe5-38d4548dbcfb` (`gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb test-device-01`). Up to 10 devices can be started. Other recipes are available if another template is needed.
- A local device was created for this project in Genymotion Desktop, to be used when Google Play Services are needed: `universal-ccr-dev-device` (UUID `ffc119cc-3f09-460d-96af-9af60e69eacb`, listed by `gmtool admin list`).
- Genymotion usage cost is not a concern.

## Data

The data available in the `input_data` directory are to be used to understand the functional requirements of the application. They are committed to the repository.
The application needs to be flexible enough to allow for the creation of checklists for rebreather that are currently unknown to us. This means that each field needs to be configurable (a feature of the application will be a creation wizard to help the user to create a new checklist).
The data in `input_data` and the `scanned_checklists` need to be used to determine the type of the data for each field (PO2 is in bar and bar is a floating number in that case, milliVolts and Volts are floats, etc.)

The data needs to be saved locally on the device as a sqlite or json database.

The history of the checklists is important as it allows to follow some important metrics over time (O2 cells millivolts, computer battery charge, etc.). Therefore the data need to be exploitable for statistics purposes (see `Features` below).

I would like the data to be as open as possible (that's why I'm suggestion sqlite or json).

### Models, units and checklists

- A **CCR model** is a type of rebreather (Sidewinder, JJ, etc.). Checklists are attached to a model.
- A **CCR unit** is a rebreather owned by the user. Its O2 cells and its checklist history belong to it.
- A model can have several checklists (Assembly, Pre-dive, Post-dive, etc.), because they address different moments in the lifecycle of a dive.
- A checklist can be divided into sections (like "Closed loop", "Open Loop", "Negative", etc.), we need to be able to represent these sections.
- Some models exist in many configurations. The rEvo will need several variations (see `Pre-configured checklists` below).

### Fields

Every field has:

- a **label** to identify it, The label is internal, for us to identify the field: the diver never sees it.
- a **question / checklist item** displayed to the user,
- an **answer**, which has a type. A number typed with something around it (a space, as in " 10.2", or a unit, as in "52 mV") is refused and a message is shown.

The answer type is not necessarily a basic type. For example `O2Cell` can be a type, and that type requires a cell ID. This is what lets the application know what a value means (which cell, which battery) for the statistics.

Rules that apply to fields:

- **Mandatory:** each field has a `mandatory` boolean. If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing. A mandatory value of an optional step is needed only when the step is ticked. On the Sidewinder, while the millivolts in air are empty, the diver can tick the steps after them and fill the millivolts later.
- **Optional steps:** a checklist can be completed with a step left unanswered if and only if that step is marked optional.
- **Failed and skipped steps:** a step that failed gets a "failed" mark, which is recorded. A step can also be "skipped / not applicable", a state of its own, distinct from done. A step that is not optional cannot be skipped. A failed step is a warning if the step is optional and a critical warning if it is mandatory, which means every step that is not optional. An optional step left unanswered when the checklist is completed is recorded as skipped. The diver marks a step as passed in one touch, on the box of the row; "failed" and "skipped / not applicable" are behind a second, separate control on the same row.
- **Out of range or failed item:** warn and record. The application does not block: ultimately the diver is responsible for diving its unit or not.
- **Printed limits that are not about cells:** a value outside a range printed by a checklist is a warning also for battery voltages, intermediate pressures and PO2. If the manufacturer's manual says that diving is "prohibited" outside the limit, it is a critical warning (red).
- **Warning levels:** there are three levels, info (in blue for example), warning (in orange) and critical warning (in red). A critical warning is recorded but does not prevent the checklist from finishing. When a checklist has a critical warning, the final confirmation says so and offers "Aborted / Do not dive" first (see `Checklists` below).
- **Optional or configuration-dependent items:** some items only apply when the unit is equipped with specific hardware (the `**` and square brackets of the rEvo checklist). We need to be able to represent them. The marks of the paper forms (the `**` and square brackets of the rEvo form, the `***` of the O2ptima form, the bullets of the FX CCR) are not shown: the diver sees only the text without the marks.
- **Timed steps:** some items have a duration (pre-breathe for 5 minutes, negative check for 30 seconds, etc.). They are in scope: the application shows the duration of the test and offers a button to run a timer if the user wants to. When neither the checklist nor the manufacturer's manual gives a duration for the negative or the positive check, the default is 60 seconds for the negative check, as a maximum, and 3 minutes for the positive check. Where a duration is a maximum, the possibility to keep going is not offered.
- **End of a timer:** the application shows it, vibrates and plays a sound. In the settings the diver can turn off either the sound or the vibration; both cannot be off at the same time (both can be on). The phone also alerts when the application is in the background or the phone is locked. The time a test was really held is recorded. When a timer is left running, the application is left for a long time and "keep going" is chosen on the way back, the whole time since the start is the time held. A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe. For the positive and negative checks, if the time defined by the checklist is not reached, it is a critical warning.
- **Pre-breathe:** the step and its timer are kept. The step can stay unticked when the checklist is completed: I frequently pre-breathe my unit just before going in the water, to start the chemical reaction (I dive cold water and the scrubber works better when it is already hot), so I may not have my phone at that time. A pre-breathe left unticked appears in the record as skipped: we have no way of knowing if it has been done or not. The application does not describe the pre-breathe as a test of the scrubber: a pre-breathe cannot reliably detect a missing or failed scrubber (`docs/step-3/report.md`, 4.11). This is about the application's own words. A manufacturer's sentence is kept: step 21 of the JJ ("in order to check that the soda lime is functioning correctly") is a quick dry test during preparation, we actually all do it, and it is kept in every checklist that has that case. It is a normal step, not a pre-breathe: it must be ticked like the others. The pre-breathe is different: it is a full 5 minutes of breathing and monitoring just before entering the water (final ok check).
- **Scrubber time:** in scope as an optional field (we usually have our scrubber time on our computer).
- **Free notes:** a checklist has a free notes field, because divers sometimes write extra information by hand on their paper checklist. No more than that is needed.
- **Sub-steps:** some checklists print sub-steps under a step (the FX CCR does). They are shown under their step. On the FX CCR, the lettered sub-steps have no tick of their own: only the step has a tick, as on the form.
- **Printed notes:** a checklist can carry notes that are not steps. The "If not diving now" blocks of the FX CCR and Symbios checklists are notes: it is very common to prepare the rebreather the night before the dive, particularly when we dive early in the morning.
- **Every step is a tick:** every step of a checklist becomes a tick in the application, also when the paper form prints no tick box. No one checks if you wrongfully tick a box on a paper checklist either: that is the diver's responsibility. A step that prints a state to check and no number ("the cylinder is full", "it maintains full pressure", "stable") is only words to confirm with the tick, with no warning.
- **Sensor millivolts are mandatory values:** for the millivolts of the O2 sensors, in air and in oxygen, a tick is not enough, the value must be written.
- **Steps in the water:** steps that happen at or after entering the water are shown as a reminder only. All the pre-entry lists (O2ptima Preflight, rEvo pre-jump check, JJ 9.2, FX CCR pre-jump drill) are shown as a reminder too, not as checklists to run just before entering the water, in the first version. A reminder list is text only in the first version: it has no ticks and nothing is recorded for it. It is shown after the checklist is completed, and it can be shown at any time from the unit. A timer is offered with the reminders, as a general tool: the diver can start it from the reminder screen, it is not tied to a step and nothing is recorded. A reminder that is one step inside a checklist, such as the FX CCR pre-jump drill, is shown in place, without a tick. The reason is practical: at that point of the pre-dive routine divers are fully equipped and may not have their phone with them, and gloves can prevent the use of a touch screen.
- **Optional common fields:** "Dive Location" and "Dive Buddy" are optional fields that any checklist can have. Every pre-configured checklist gets both, as optional fields, also when its form prints neither.
- **A limit to confirm and a value to record:** when a step has a limit to confirm and a value to record (the Sidewinder battery voltage, the Symbios "GF O2 Sensor" cell with its ">2.6v"), ticking is mandatory and writing the value is optional.
- **Conflicting limits:** when sources give different values for the same limit, we always choose the most conservative: the higher of the low ends and the lower of the high ends. It applies everywhere, also to durations. When a duration is a maximum, there is no general rule for which one is the conservative one: it can depend on the actual value, so it is decided case by case.
- **A checklist against its own manual:** when a manufacturer's checklist and its manual disagree, the more conservative always wins. For the FX CCR pre-breathe this is the longer one: 5 minutes (checklist), not 2 to 3 minutes (manual). For the Symbios sensor battery it is 2.6 V (checklist), not 2.5 V (sensor manual).
- **Wording:** the spelling mistakes of the paper forms are corrected. A sentence always starts with a capital letter, in the whole application. The logos and the page numbers that the forms print are left out of the application, on every unit.

### Linearity worksheet

The linearity worksheet is a specific field type. It is configured with the number of sensors (usually 3, but some units like the rEvo can have 5).

For each sensor:

1. Note the millivolts of the O2 sensor in the air.
2. Divide that number by 0.21. This gives the theoretical value in O2. (Computed by the application.)
3. When doing the O2 flush, note the millivolts.
4. Divide the actual millivolts by the theoretical value. This gives a coefficient that tells us how close to the theoretical value we are. (Computed by the application.) Printed words that tell the diver to fill a column that the application computes itself are changed so that they no longer ask the diver to compute.

Rules:

- The worksheet needs to be shown at the relevant steps of the checklist: it cannot be filled in one go.
- The coefficient is shown as a percentage with 2 decimals (more is useless). The other values that the application computes, for example the "/ .21" column of the worksheet, are shown the same way: 2 decimals, cut.
- The application presents the result as the linearity of the cell up to 1.0 bar at the surface. It is not a proof that the cell will read a setpoint of 1.2 or 1.3 correctly during the dive: current limiting cannot be checked before the dive (`docs/step-3/report.md`, 4.6).
- The cells are entered in the order of the dive computer. That order is always the same (and as far as I know everyone does it this way).
- I wouldn't dive with a number below 75%: it is a critical warning. It is more of a reminder than anything else: any CCR diver would know not to dive. There is no warning level above 75% and no rule for a result above 100% (the FX CCR tables have their own printed tolerance, see below). The 75% is judged on the value shown with 2 decimals. That value is cut, not rounded: 74.996 is shown as 74.99 and raises the critical warning.
- On my own sheets the results are around 90%: there is still air in the loop during the O2 flush.

Two checklists of `input_data` contain a calculation: the Sidewinder, with this linearity worksheet, and the FX CCR, with two tables that compare expected and measured values (see `docs/step-1/checklist-templates-analysis.md`). The FX CCR tables add a PO2 table, a tolerance (+/- 2 mV, +/- 0.05) instead of a percentage, and a row after calibration. If it is possible to have both in the same field type, let's do it. Otherwise we can have 2 different field types. The FX CCR notes that the calculation must be adjusted when the oxygen is less than 100%: the application does not ask for the oxygen purity and does not adjust, the diver needs to know that. A warning saying that the linearity worksheet assumes a correct calibration of the O2 sensors is enough. On the FX CCR tables, a reading outside the printed tolerance is a warning, and a value exactly on the tolerance is inside it. A printed limit is read as it is written: ">" or "<" leaves the number itself outside the limit, and "between", "min", "max" or "x to y" keep it inside. A general formula editor is not wanted for now (this may be reconsidered later).

### O2 cells

- Every cell has its own identity.
- Cells are changed one by one: we are not supposed to change all cells at the same time.
- A cell does not change position and does not move to another unit, not in the first version (technically possible but highly unlikely).
- A battery has no identity: a series of voltages per battery of the unit is enough.
- A cell records its manufacture date as well as its installation date. On my cells the manufacture date is just a year and a month, with no day (for example `2026-08`). When the date has no day, the limit counts from the 28 of that month. When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user that the cell is missing its manufacture date, and it stays as long as the date is empty. It is an info (blue). A cell without an installation date gets a warning that says so. It is an info (blue): if the cell is too old, the linearity check will show it.
- A cell does not need to record which device reads it (controller or backup). On the O2ptima CM the controller and the HUD do not read the same third sensor (3C and 3H): we keep that in mind, but it does not change for the first version.
- The number of cells is mostly defined by the model: the vast majority of CCR models have 3 O2 cells, but some models like the rEvo *can* have 5. The O2ptima CM exists with 3 or 4 cells: we support both, as both exist in the real world. The user chooses 3 or 4 cells when creating the unit, and with 4 the checklist shows a fourth millivolt blank. When none of the cells of a unit are entered, the application warns that cells of the unit are not entered: it is a critical warning (red).
- Some cells are galvanic, others are solid state sensors. The only CCR model on our list that officially supports solid state sensors is the Halcyon Symbios. Mixing them on a rEvo (2 solid state sensors and 3 galvanic) is an unsupported modification of the rEvo.
- The rules live in the **cell type**. They are a configuration option that the user can edit, with 3 limiting factors:
  - **age**,
  - **mV**,
  - **linearity health** (optional). A diver may not set the levels of one reading out of order, for example a warning below 8 mV while the critical level is below 9 mV. The age limits are counted in whole months or whole years.
- When a checklist gives its own range for a value and the cell type has its own levels, the most conservative of the two applies. For example the FX CCR checklist prints 8.5 to 13 mV in air: a cell at 8.8 mV is inside that range, and it still raises the level of the cell type. A value outside the range printed by a checklist is a warning.
- Galvanic cells:
  - The date of installation drives the end of life: most divers count from when the bag is opened. The chemical reactions inside the sealed bag are minimal, but they do happen, at a very slow rate. What the bag contains depends on the manufacturer, so we cannot make a rule out of it.
  - Age: we start being careful around the 12 to 18 month period. A cell past its age limit is a warning. The limit is 12 months from the date of installation by default, and it is a configurable setting.
  - Age from the date of manufacture: a second warning at 18 months from the date of manufacture. It is one general setting for all models. The point is purely argumentative, because the checks tell if the cell behaves correctly and outputs the right voltage.
  - mV in air: below 10 mV is an info, below 9.5 mV is a warning and below 9 mV is a critical warning. The same levels apply to galvanic cells on all models: different levels per model make no sense. The 9 mV is the lower side of the KISS range for the K-22D sensor ("safe to dive if the millivolt reading is between 9 and 13"). The cell type has no upper limit in air. Some makers publish ranges that start below 9 mV (Analytical Industries 8.5 to 14 mV, Dive Rite 8 to 14 mV), so a cell inside those ranges can be critical: this is wanted, particularly as the levels are configurable.
  - mV in O2: we don't want to dive with cells below 35 mV. This is a critical warning. The cell type has no upper limit in O2.
  - Linearity: below 75% is a critical warning.
- Solid state sensors can last many years. No manufacturer gives a lifetime (`docs/step-3/report.md`, 4.7). People are talking about 15 years, that is ridiculous: we start with a 5 year limit, counted from the date of installation. A solid state sensor past its limit is a warning. Solid state sensors can be tested with the same linearity worksheet as galvanic cells: there is no difference for the linearity check. For the millivolts I have no answer, so we use this default: if the documentation of the CCR model gives values for the galvanic cells, we use the same values for the solid state cells; if it does not, we use the 75% threshold by default. So my own millivolt levels for galvanic cells, which come from no model's documentation, do not apply to a solid state sensor; a millivolt range printed by the model's checklist or manual does; the age limit and the 75% linearity limit always apply. When a solid state sensor reads 0 mV in air, it is a critical warning: the potential causes are multiple (lack of power, faulty wiring, sensor failure, reversed polarity, etc.) but are all life threatening.

### Backup and sharing

- **Google Drive:** backup and import, not a two-way synchronization. On import it replaces everything, so we need a very explicit warning if the local database is not empty. Not mandatory for the first version.
- **First version:** an export file sent through the share sheet, which reaches Google Drive, and no Google Drive sign-in. An import replaces everything, completed checklists included: it is the one accepted exception to "neither modified nor deleted".
- **Checklist import/export:** an imported checklist needs to be validated before it is accepted.

## Features

Here is a list of the features that needs to be implemented for the first version of the application.

### Checklists

- Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language.
- Create a checklist from scratch (a wizard helps the user with the fields to add and their type). The checklist needs to be attached to a CCR model and the number and type of O2 cells needs to be configurable (see `O2 cells` above).
- "Execute" a checklist: start a checklist process (process can be started for any units defined, but uses the `default` one by default), pre-fill user data (name, date, time) and help the user run the checklist. Technical scuba divers are "no non-sense" divers so we don't need to hold their hands, have slow moving animation, fields that appears over time, etc. A scrollable checklist is probably the best format. The user may have to leave the application to use its calculator for example, so every time a field is changed, we need to save the current state of the checklist. The date needs to be changeable by hand (it is a pre-filled editable field) in case the diver wants to add its past checklist manually.
- One checklist at a time: a diver should be focused on the current checklist, so there is never more than one checklist in progress. A checklist in progress must be completed, aborted or cancelled before another one is started. It can simply be cancelled, for example when it was started by mistake: a cancelled checklist is not recorded, and so it is not in the statistics. Cancelling asks for a confirmation and is possible at any moment before the checklist is completed.
- When a checklist is reopened after a long pause, the earlier ticks stay as they are, and it reopens where it was left. We can offer to redo the positive check (the negative one is going to be false, because the unit is still full of oxygen). The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site), on every checklist that has a positive check. The delay is a setting: the diver can set it up to 24 hours, and can turn the offer off altogether (it is his or her responsibility).
- A checklist dated in the past: its millivolts belong to the cells that were installed at that date. If no cell is recorded for that date, the value is recorded and the cells are created on demand (obviously the unit had cells at that time).
- When the diver is done, before marking the checklist as complete, we need to have a big button that forces the question "Are you certain that you correctly checked everything (need I remind you that your life depends on it)?". A first touch on it opens the final confirmation; a second touch marks the checklist as completed.
- When the checklist is validated, we show these 2 lines, for every CCR: "Always perform a bubble check." and "Always know your PO2!". They are fundamentally important advice that everyone should keep in mind. They are not shown when a scanned sheet or a past checklist typed by hand is validated: it is a past sheet. The exception is a scanned paper list dated the same day as the scan. The date that is compared is the one written on the paper: it has priority.
- A checklist can also end with an "Aborted / Do not dive" outcome. The diver can abort at any moment. A second confirmation is a must have, to avoid aborting by mistake, and a reason can be given (optional). An aborted checklist is kept in the history and is immutable like a completed one. Its values count in the statistics (maybe with a filter to exclude the aborted ones). The two lines above are not shown after an abort. A checklist aborted before any reading is typed still records the warning for the age of a cell that the screen showed.
- When a checklist has a critical warning, the final confirmation says so and offers "Aborted / Do not dive" first. The application still never blocks: the diver can complete the checklist.
- Once a checklist is marked completed it is immutable: it can be neither modified nor deleted (in the first version at least).
- Import a manual checklist: import a checklist by scanning a picture of a manually filled checklist (see `Import of a manual checklist` below).
- A pre-configured checklist can be edited by the user (a copy is preferred). Its metadata record that it has been altered by the user, and its records are marked as modified from the original.
- List past checklists: each element of the list is clickable and shows a read-only representation of the checklist.
- Utility: the user need to have the ability to tell the application that it changed the O2 cells (this sets the change date to now). If no information are available, the user need to be able to input an approximate date for the last change date. We need to display a warning when the cells are nearing their end of life. The warning is shown on the home screen, during the checklist and as a notification. It starts 1 month before the limit, which seems sufficient to order new cells: an info (blue) during that month, then a warning (orange) at the limit. It applies to the three age limits (installation, manufacture, solid state). The notification is sent once per cell and per limit, when the month before the limit starts.

### Import of a manual checklist

- The goal is for the feature to be sufficiently intelligent to discover the fields/values pairs in the picture and match them to our own fields (not to recognize a specific checklist).
- The recognition runs on the device.
- A mandatory value that cannot be read on the picture is left empty, and the user must fill it before the checklist can be saved.
- The scan basically pre-fills a new checklist that needs to be validated by the user. The user reviews the data before it is saved and completes the fields that are missing, including the mandatory ones. This is the only moment the data can be changed: the OCR may not be accurate enough. Once validated, the checklist is immutable like any other.
- The picture does not need to be kept alongside the record.
- The picture is taken in the application or picked from the gallery: both.
- At the end of the measurement of the recognition engines (milestone M1 of the plan), a build is made that I test on a real phone.
- A false value is worse than an empty field.
- An import that needs Google Play Services is acceptable. So is Google ML Kit, which sends usage metrics to Google while the images stay on the phone.
- Paper checklists are filled by humans. The scans in `input_data/scanned_checklists` show what to expect:
  - calculated columns are sometimes left blank,
  - the linearity is written sometimes as a coefficient (0.91) and sometimes as a percentage (91),
  - the computer battery voltage is written in the margin because the paper form has no field for it,
  - dates are written in several formats (a date that can be read two ways follows the regional setting of the phone, and stays editable until the checklist is validated),
  - extra information is sometimes written by hand.
- The application computes the calculated values itself.
- More hand-filled checklists will be added to `input_data/scanned_checklists`. Two were added on 2026-12-04 as test material: a Sidewinder checklist with a box left unticked, and an O2ptima checklist filled by hand, with boxes left unticked and decimals written with a comma and with a dot.

### Pre-configured checklists

- The application ships with checklists for the FX CCR, JJ, O2ptima CM, rEvo, Sidewinder and Symbios CM. We have the rights to ship them. This also covers the text taken from the KISS manual and from the iQsub manual; it can be reformulated, just to be sure.
- The O2ptima CM has 4 checklists in `input_data`: the assembly checklist, the "Survival Checklist" and the "Preflight Checklist". The real checklist is the assembly one. The pre-flight is just the final check before entering the water, and it might be of limited use in our context. All 3 ship with the O2ptima CM: the assembly checklist and the "Survival Checklist" as checklists, and the "Preflight Checklist" shown as a reminder.
- The Sidewinder checklist gets a real field for the computer battery voltage (for statistics purposes). Ticking the box is mandatory and recording the measured voltage is optional.
- The "v4" in the name of the Sidewinder file is the Protec versioning, not ours.
- The Sidewinder pre-configured checklist merges the Protec sheet with the manufacturer's own "Predive Checklist" (KISS manual R.5). The merged checklist needs my validation. It is one merged list. When the two documents order things differently the KISS order leads, except for the gases, where the Protec order makes more sense: the millivolts in air first, then the oxygen flush. Two more steps are at their Protec place: the positive check, right after the oxygen flush, and the mouthpiece and mushroom valve check, among the assembly steps. On the Sidewinder, the breathing hose positive and negative pressure test comes right after the mouthpiece and mushroom valve check. The Protec assembly steps go between the two sheets of the KISS checklist, whose second sheet is done on the assembled unit. The style is that of Protec, and when both documents have the same step the Protec words are kept. The KISS text, written for all KISS units, is adapted to the Sidewinder if it is cheap. The millivolt steps of the Sidewinder show the ranges of the KISS manual: 9 to 13 mV in air, 35 to 60 mV in oxygen. A reading above 13 mV in air is a critical warning (red): the manual says "DO NOT DIVE" outside that range. A reading above 60 mV in oxygen is a warning (orange). A reading of exactly 13 mV or exactly 60 mV raises nothing.
- More generally, when a checklist prints a limit but no blank to write the value (JJ intermediate pressures, rEvo and FX CCR battery voltages), the pre-configured checklist adds a field to record the value. The negative and the positive check of the Sidewinder are a tick only: no field is added to record their PO2.
- The checklists that have no blank for the millivolts of the O2 sensors get millivolt fields in air and in oxygen: the JJ and the Symbios, which have no millivolt step, the O2ptima "Survival Checklist", which only says to check the readings, and the rEvo, which records them in air only. Where both readings exist, the linearity is computed. These added fields are mandatory, like all sensor millivolts: we do it this way for the first version and see the users' feedback.
- The rEvo can have a lot of configurations, so it will need multiple variations. They use 3 to 5 galvanic cells (no solid state sensors in the pre-configured variations), the pre-jump check shown as a reminder, and the value validation, taken from the 3 rEvo documents of `input_data`. rEvo units differ by their size, frame material, canister size, counterlung size, manual (mCCR) or hybrid (hCCR), the rEvo Monitoring System (rMS) for real-time scrubber tracking, and the computer (with or without a Shearwater Petrel). The number of O2 sensors is 3 minimum for a mCCR, 4 minimum for a hCCR, and 5 by default (count taken from the rEvo official website). The first version ships the default variation, with 5 cells.
- For the rEvo battery voltages, the two documents differ (">1.25V/3.30V" and "INT > 1.4V or 3.4V"). The most conservative values are used: 1.4 V and 3.4 V.
- Each titled checklist of a document is a separate checklist in the application (four for Symbios). The pre-entry lists are the exception: they are shown as a reminder (see `Fields`).
- For the JJ, section 9.1 is the checklist. Sections 9.2 and 9.3 are shown as a reminder.
- The "O2ptima CMCL" of the assembly form is the same unit as the O2ptima CM. In its step 8, "EAC / Sorb" and "New / Used" are choices, and the minutes are the time already used.
- The JJ and FX CCR manuals forbid any re-use of the absorbent (JJ: "Soda lime that has already been used must never be used for another dive."). Their checklists keep the scrubber time field, with a warning saying so. The reality is that we all have a "stack timer" on our computer and we use it to measure the time remaining on the scrubber.
- For the FX CCR leak test, the pressures are in bar. No source tolerates any loss (`docs/step-3/report.md`, 4.8): any drop is a warning. It is not blocking.
- The FX CCR checklist adds three steps that the manufacturer's manual (iQsub, Edition 2025.1) has and that the SubGravity form lacks: both intermediate pressures within 9.5 ± 0.5 bar and stable ("It is prohibited to dive the unit" otherwise), a bubble check before 3 m, and a PO2 check in the water. The last two happen in the water, so they are reminders (see `Fields`). The intermediate pressure step comes in addition to the leak test, not in its place.
- For the FX CCR pressure tests, the timer is 3 minutes, with the possibility for the diver to keep going. The checklist prints "1 minute min" and the manual says "wait a few minutes": the 3 minutes are mine. They are for the FX CCR: the other units keep the durations of their own documents.
- For the Sidewinder, the durations of the loop tests are those of the KISS manual. For the negative test: "60 seconds is adequate", and "(Longer is not necessary and will damage the diaphragm.)". Its timer stops at 60 seconds, with no possibility to keep going, and the application shows that sentence. For the positive test the manual gives no number (the counterlungs must stay firm "for several minutes"): we default to 3 minutes.
- For the Symbios, Halcyon's French, German and Polish checklists differ from the English one. The English version prevails, for the whole checklist: we translate the English checklist ourselves into every language, Spanish included.
- For the JJ, step 20 asks to check the controller and solenoid battery voltages and no JJ-CCR manual gives a minimum: the voltages are recorded without a limit.
- Post-dive checklists are not in the first version. The O2ptima "Post Dive Checklist" is in `input_data` for later.
- Versions are our own for every checklist: we do not use the manufacturer's versioning. The version is only shown in an "About" or "Info" tab of the checklist. That tab also names the manufacturer's document and revision the checklist was made from. A version is a whole number (1, 2, 3…) that goes up by one each time a validated checklist changes, a corrected word included.
- The title of the Symbios checklist is "Symbios" for now.

### Statistics

- O2 cells millivolt evolution over time (per cell)
- time since an O2 cell was changed (per cell)
- charge of the computer battery over time.
- everything else that can be measured.

## Testing and definition of done

- Both unit and functional tests.
- Coverage expectation: 85%.
- Tested on API 36 (Android 16.0). A generic Genymotion device is fine.
- The OCR is tested with the media injection of Genymotion. Media can be given through the media folder (`$HOME/.Genymobile/Genymotion/media`, see https://docs.genymotion.com/features/media_injection/#media-inputs); it is not ideal, and one manual step in the import tests is acceptable.

## Glossary

- **GF:** GreenFlash, Halcyon's proprietary solid-state optical oxygen sensor (Symbios checklist).
- **.18/.19:** in the Sidewinder checklist, the PO2 during the negative check should hold around 0.18 or 0.19 bar.
- **Tower:** on the Sidewinder, the part on top of each head where the loop hose attaches, as in the KISS manual. I sometimes say "tower" for the whole canister and head: it is a language abuse.
- **RCT:** remaining cycle time. The rEvo can be equipped with a CO2 absorbent monitor. Instead of pre-breathing their unit for 5 minutes, these divers pre-breathe until RCT is over 45 minutes.
- **`**` and square brackets:** in the official rEvo checklists (v0.4), they mark optional or configuration-dependent items that only apply if the unit is equipped with specific hardware, such as a Shearwater controller (for eCCR units rather than manual mCCR units) or the rMS (rEvo Monitoring System).

## Open points

The questions of the step 3 report are all answered. The acceptable pressure loss of the FX CCR leak test is settled: no source tolerates any loss, so any drop is a warning (see `Pre-configured checklists`).

I validated the plan, `docs/step-5/plan.md`, on 2026-12-04. Its proposed defaults P1 to P31 stand, P19 with the signed version above. They are not copied into this file: the table "Proposed defaults" of the plan holds them.

What is still open:

1. The content of each pre-configured checklist, the merged Sidewinder checklist first. I validate each content sheet line by line before it ships (gate 1 of the plan). For the rEvo this includes the variations and the source documents: there are now three rEvo documents in `input_data`, although this file still says two.
2. The limits and the scope of the import of paper sheets, which I set after the measurement on a device (gate 3 of the plan).
