# Requirements trace: a cold read of REQUIREMENTS.md for the step 5 plan

Read on 2026-12-02. REQUIREMENTS.md, the two analyses and the report are those of commit `6cd2e30`; `docs/HANDOFF.md` changed while this was written and its line numbers are those of commit `8c9f0c5`. Files read whole: `REQUIREMENTS.md` (232 lines), `docs/step-1/checklist-templates-analysis.md`, `docs/step-2/scanned-checklists-analysis.md`, `docs/step-3/report.md`, `docs/HANDOFF.md`. The transcriptions in `docs/step-1/templates/` were read for section 5 only. Nothing was taken from the web or from memory, and `docs/step-3/evidence/` was not opened.

Abbreviations for references:

- `REQ L95` = line 95 of `REQUIREMENTS.md`
- `REP L367` = line 367 of `docs/step-3/report.md`
- `S1 L139` = line 139 of `docs/step-1/checklist-templates-analysis.md`
- `S2 L98` = line 98 of `docs/step-2/scanned-checklists-analysis.md`
- `HO L16` = line 16 of `docs/HANDOFF.md`
- `fx-ccr S1.7` and the like = an item of a transcription in `docs/step-1/templates/`

Counts: 221 requirements, 6 contradictions or stale sentences and 7 tensions, 7 differences with the answers, 40 gaps, 38 questions for Arnaud.

## 1. Numbered requirements

One row per requirement, in the order of REQUIREMENTS.md. The wording follows the file, hedges included ("if we can", "probably", "for now"). Every non-empty line of the file from line 5 to line 232 is cited by at least one row, except the headings and lines 15 and 81, which only introduce a list. Text in brackets at the end of a row is the reason or the context the file gives, not a second requirement.

### Introduction (INT)

| ID | Requirement | Lines |
|---|---|---|
| INT-01 | The project creates a mobile application for Android as a primary target and iOS as a future secondary target. | REQ L5 |
| INT-02 | The application is a universal digital Closed Circuit Rebreather checklist for technical scuba divers. | REQ L6 |
| INT-03 | "Universal" means the application ships with a couple of pre-configured checklists and the user can add its own. | REQ L7 |
| INT-04 | The user can share its own checklist through an import/export mechanism. | REQ L7 |
| INT-05 | Nothing about the checklists, the cells or the thresholds may be left to memory or supposition: it comes from the input data, from reputable sources, or from asking Arnaud (CCR divers' lives are in danger if the checklist is not completed correctly). | REQ L9 |
| INT-06 | The application does not replace the manufacturer's procedures or proper rebreather training. | REQ L11 |
| INT-07 | The application must say so in a disclaimer. | REQ L11 |

### Project steps (STEP)

| ID | Requirement | Lines |
|---|---|---|
| STEP-01 | Step 1: analyse the checklists of `input_data/checklists_templates` (FX CCR, JJ, Optima CM, rEvo, Sidewinder, Symbios CM) to document what a CCR checklist is, the similitudes, the differences and the type of data expected for each field. | REQ L17 |
| STEP-02 | Step 2: analyse the Sidewinder checklists of `input_data/scanned_checklists` to understand how they are actually filled. | REQ L18 |
| STEP-03 | A feature of the application will be to scan a hand-filled form to add it to the list, using OCR. | REQ L18 |
| STEP-04 | Step 3: generate a report with the agents' conclusions; the agent asks any question it has, leaves nothing to memory or supposition, uses reputable sources on the internet and asks Arnaud for any information it may miss. | REQ L19 |
| STEP-05 | Step 4: validate the report with Arnaud. | REQ L20 |
| STEP-06 | Step 5: once the report is validated, create a plan for the development of the application features. | REQ L21 |
| STEP-07 | During step 5, research current UI/UX recommendations for mobile applications. | REQ L21 |
| STEP-08 | Step 6: validate the plan with Arnaud. | REQ L22 |
| STEP-09 | Step 7: develop the whole application for Android with Flutter, using Android Studio and Genymotion. | REQ L23 |
| STEP-10 | Step 8: report when the first version is available, fully functional and fully tested. | REQ L24 |
| STEP-11 | Every report and plan is written into a document in the `docs` directory, with a summary given in the chat. | REQ L26 |

### Platform and distribution (PLAT)

| ID | Requirement | Lines |
|---|---|---|
| PLAT-01 | Framework: Flutter, one code base for Android now and iOS later. | REQ L30 |
| PLAT-02 | Minimum Android version: Android 14.0 (API 34). | REQ L31 |
| PLAT-03 | Distribution: Google Play Store, and an APK on GitHub if we can. | REQ L32 |
| PLAT-04 | F-Droid is not a target, so Google Play SDKs can be used. | REQ L32 |
| PLAT-05 | Distribution should not be a blocker: if the only viable way is the Play Store, we stick with it. | REQ L32 |
| PLAT-06 | License: Apache 2.0. | REQ L33 |
| PLAT-07 | Offline first: offline is the main target; only the Google Drive backup needs a network. | REQ L34 |
| PLAT-08 | The application is used at dive sites and must be readable in sunlight. | REQ L35 |
| PLAT-09 | It must be usable with wet hands (large touch targets). | REQ L35 |
| PLAT-10 | It must keep the screen on while a checklist is running. | REQ L35 |
| PLAT-11 | Units are a setting: Metric or Imperial. | REQ L36 |
| PLAT-12 | PO2 is always in bar, even for people using imperial units. | REQ L36 |
| PLAT-13 | Languages: English by default, with translations for French, Spanish, German and Polish. | REQ L37 |
| PLAT-14 | Dates: YYYY-MM-DD. | REQ L38 |

### Tooling (TOOL)

| ID | Requirement | Lines |
|---|---|---|
| TOOL-01 | Flutter SDK: `/home/arnaud/Local_Installs/flutter/`. | REQ L42 |
| TOOL-02 | Android Studio: `/home/arnaud/Local_Installs/android-studio`. | REQ L43 |
| TOOL-03 | Genymotion Cloud account through the Genymotion Skill (`/home/arnaud/Code/Genymobile/genymotion-skills/`, branch `feat/agent-ready-skill`). | REQ L44 |
| TOOL-04 | Local Genymotion with gmtool (`/home/arnaud/Local_Installs/genymotion`) can be used instead if it is easier. | REQ L45 |
| TOOL-05 | The Genymotion Skill is available in the project as `.claude/skills/genymotion`, a symbolic link to that checkout. | REQ L46 |
| TOOL-06 | Genymotion Cloud is used with `gmsaas` (installed, in the PATH); for Android 16 use the recipe `dba512d7-021a-4f18-8fe5-38d4548dbcfb`. | REQ L47 |
| TOOL-07 | Up to 10 devices can be started; other recipes are available if another template is needed. | REQ L47 |
| TOOL-08 | A local Genymotion Desktop device, `universal-ccr-dev-device` (UUID `ffc119cc-3f09-460d-96af-9af60e69eacb`), is to be used when Google Play Services are needed. | REQ L48 |
| TOOL-09 | Genymotion usage cost is not a concern. | REQ L49 |

### Data (DATA)

| ID | Requirement | Lines |
|---|---|---|
| DATA-01 | The data of `input_data` are used to understand the functional requirements; they are committed to the repository. | REQ L53 |
| DATA-02 | The application must be flexible enough to create checklists for rebreathers currently unknown to us: each field needs to be configurable. | REQ L54 |
| DATA-03 | A creation wizard helps the user to create a new checklist. | REQ L54 |
| DATA-04 | The data in `input_data` and the `scanned_checklists` are used to determine the data type of each field (PO2 in bar is a floating number, millivolts and volts are floats, etc.). | REQ L55 |
| DATA-05 | The data is saved locally on the device as a sqlite or json database. | REQ L57 |
| DATA-06 | The history of the checklists is important (O2 cells millivolts, computer battery charge, etc. over time), so the data need to be exploitable for statistics. | REQ L59 |
| DATA-07 | Arnaud would like the data to be as open as possible (the reason for suggesting sqlite or json). | REQ L61 |

### Models, units and checklists (MOD)

| ID | Requirement | Lines |
|---|---|---|
| MOD-01a | A CCR model is a type of rebreather (Sidewinder, JJ, etc.). | REQ L65 |
| MOD-01b | Checklists are attached to a model. | REQ L65 |
| MOD-02a | A CCR unit is a rebreather owned by the user. | REQ L66 |
| MOD-02b | The O2 cells and the checklist history of a unit belong to it. | REQ L66 |
| MOD-03 | A model can have several checklists (Assembly, Pre-dive, Post-dive, etc.), for different moments in the lifecycle of a dive. | REQ L67 |
| MOD-04 | A checklist can be divided into sections ("Closed loop", "Open Loop", "Negative", etc.), and the sections must be representable. | REQ L68 |
| MOD-05 | Some models exist in many configurations; the rEvo will need several variations. | REQ L69 |

### Fields (FIELD)

| ID | Requirement | Lines |
|---|---|---|
| FIELD-01 | Every field has a label to identify it, a question / checklist item displayed to the user, and an answer, which has a type. | REQ L73-77 |
| FIELD-02 | The answer type is not necessarily a basic type: `O2Cell` can be a type that requires a cell ID, which lets the application know what a value means (which cell, which battery) for the statistics. | REQ L79 |
| FIELD-03 | Each field has a `mandatory` boolean; if a field is marked mandatory, a value is needed to move forward. | REQ L83 |
| FIELD-04 | Out of range or failed item: warn and record; the application does not block, the diver is ultimately responsible. | REQ L84 |
| FIELD-05 | There are three warning levels: info (in blue for example), warning (in orange) and critical warning (in red). | REQ L85 |
| FIELD-06 | A critical warning is recorded but does not prevent the checklist from finishing. | REQ L85 |
| FIELD-07 | When a checklist has a critical warning, the final confirmation says so and offers "Aborted / Do not dive" first. | REQ L85 |
| FIELD-08 | Items that only apply when the unit is equipped with specific hardware (the `**` and square brackets of the rEvo checklist) must be representable. | REQ L86 |
| FIELD-09 | Timed steps are in scope: the application shows the duration of the test and offers a button to run a timer if the user wants to. | REQ L87 |
| FIELD-10 | When a checklist does not have a duration for the negative or the positive check, the default is 3 minutes. | REQ L87 |
| FIELD-11 | The pre-breathe step and its timer are kept. | REQ L88 |
| FIELD-12 | The pre-breathe step can stay unticked when the checklist is completed (Arnaud frequently pre-breathes just before going in the water and may not have his phone at that time). | REQ L88 |
| FIELD-13 | The application does not describe the pre-breathe as a test of the scrubber. | REQ L88 |
| FIELD-14 | Scrubber time is in scope as an optional field. | REQ L89 |
| FIELD-15 | A checklist has a free notes field; no more than that is needed. | REQ L90 |
| FIELD-16 | Sub-steps printed under a step (the FX CCR does) are shown under their step. | REQ L91 |
| FIELD-17 | A checklist can carry notes that are not steps; the "If not diving now" blocks of the FX CCR and Symbios checklists are notes (it is very common to prepare the rebreather the night before the dive). | REQ L92 |
| FIELD-18 | Every step of a checklist becomes a tick in the application, also when the paper form prints no tick box (a wrongly ticked box is the diver's responsibility, as on paper). | REQ L93 |
| FIELD-19 | For the millivolts of the O2 sensors a tick is not enough: the value must be written. | REQ L94 |
| FIELD-20 | Steps that happen at or after entering the water are shown as a reminder only. | REQ L95 |
| FIELD-21 | All the pre-entry lists (O2ptima Preflight, rEvo pre-jump check, JJ 9.2, FX CCR pre-jump drill) are shown as a reminder too, not as checklists to run just before entering the water, in the first version (at that point divers are fully equipped, may not have their phone, and gloves can prevent the use of a touch screen). | REQ L95 |
| FIELD-22 | "Dive Location" and "Dive Buddy" are optional fields that any checklist can have. | REQ L96 |
| FIELD-23 | When a step has a limit to confirm and a value to record (the Sidewinder battery voltage, the Symbios "GF O2 Sensor" cell with its ">2.6v"), ticking is mandatory and writing the value is optional. | REQ L97 |
| FIELD-24 | When sources give different values for the same limit, the most conservative is chosen: the higher of the low ends and the lower of the high ends; it applies everywhere, also to durations. | REQ L98 |
| FIELD-25 | When a duration is a maximum, there is no general rule for which one is conservative: it is decided case by case. | REQ L98 |
| FIELD-26 | When a manufacturer's checklist and its manual disagree, the more conservative always wins. | REQ L99 |
| FIELD-27 | For the FX CCR pre-breathe the more conservative is the longer one: 5 minutes (checklist), not 2 to 3 minutes (manual). | REQ L99 |
| FIELD-28 | For the Symbios sensor battery it is 2.6 V (checklist), not 2.5 V (sensor manual). | REQ L99 |
| FIELD-29 | The spelling mistakes of the paper forms are corrected. | REQ L100 |

### Linearity worksheet (LIN)

| ID | Requirement | Lines |
|---|---|---|
| LIN-01 | The linearity worksheet is a specific field type, configured with the number of sensors (usually 3, but some units like the rEvo can have 5). | REQ L104 |
| LIN-02 | For each sensor the diver notes the millivolts of the O2 sensor in the air. | REQ L106-108 |
| LIN-03 | The application divides that number by 0.21, which gives the theoretical value in O2. | REQ L109 |
| LIN-04 | When doing the O2 flush, the diver notes the millivolts. | REQ L110 |
| LIN-05 | The application divides the actual millivolts by the theoretical value, which gives a coefficient. | REQ L111 |
| LIN-06 | The worksheet is shown at the relevant steps of the checklist: it cannot be filled in one go. | REQ L113-115 |
| LIN-07 | The coefficient is shown as a percentage with 2 decimals. | REQ L116 |
| LIN-08 | The application presents the result as the linearity of the cell up to 1.0 bar at the surface, not as a proof that the cell will read a setpoint of 1.2 or 1.3 correctly. | REQ L117 |
| LIN-09 | The cells are entered in the order of the dive computer, which is always the same. | REQ L118 |
| LIN-10 | A result below 75% is a critical warning. | REQ L119 |
| LIN-11 | There is no warning level above 75% and no rule for a result above 100%. | REQ L119 |
| LIN-12 | Context: on Arnaud's own sheets the results are around 90%, because there is still air in the loop during the O2 flush. | REQ L120 |
| LIN-13 | The FX CCR tables (a PO2 table, a tolerance of +/- 2 mV and +/- 0.05 instead of a percentage, a row after calibration) go in the same field type if possible; otherwise there can be 2 field types. | REQ L122 |
| LIN-14 | The FX CCR notes that the calculation must be adjusted when the oxygen is less than 100%: the application does not ask for the oxygen purity and does not adjust, the diver needs to know that. | REQ L122 |
| LIN-15 | A warning saying that the linearity worksheet assumes a correct calibration of the O2 sensors is enough. | REQ L122 |
| LIN-16 | A general formula editor is not wanted for now (this may be reconsidered later). | REQ L122 |
| LIN-17 | Two checklists of `input_data` contain a calculation: the Sidewinder, with the linearity worksheet, and the FX CCR, with two tables that compare expected and measured values. | REQ L122 |

### O2 cells (CELL)

| ID | Requirement | Lines |
|---|---|---|
| CELL-01 | Every cell has its own identity. | REQ L126 |
| CELL-02 | A cell records its manufacture date as well as its installation date. | REQ L127 |
| CELL-03 | A cell does not need to record which device reads it; the O2ptima CM case (3C and 3H) is kept in mind and changes nothing in the first version. | REQ L128 |
| CELL-04 | The number of cells is mostly defined by the model: most models have 3, some like the rEvo can have 5. | REQ L129 |
| CELL-05a | The O2ptima CM exists with 3 or 4 cells: both are supported, as both exist in the real world. | REQ L129 |
| CELL-05b | The user chooses 3 or 4 cells when creating the unit. | REQ L129 |
| CELL-05c | With 4 cells the checklist shows a fourth millivolt blank. | REQ L129 |
| CELL-06 | Some cells are galvanic, others are solid state sensors; the only model on our list that officially supports solid state sensors is the Halcyon Symbios, and mixing them on a rEvo is an unsupported modification. | REQ L130 |
| CELL-07a | The rules live in the cell type. | REQ L131 |
| CELL-07b | They are a configuration option that the user can edit. | REQ L131 |
| CELL-07c | They have 3 limiting factors: age, mV, and linearity health (optional). | REQ L131-134 |
| CELL-08 | When a checklist gives its own range for a value and the cell type has its own levels, the most conservative of the two applies (a cell at 8.8 mV on the FX CCR, which prints 8.5 to 13 mV, still raises the level of the cell type). | REQ L135 |
| CELL-09 | A value outside the range printed by a checklist is a warning. | REQ L135 |
| CELL-10 | Galvanic cells: the date of installation drives the end of life; no rule is made out of what the sealed bag contains. | REQ L136-137 |
| CELL-11a | Galvanic cells: a cell past its age limit is a warning (we start being careful around the 12 to 18 month period). | REQ L138 |
| CELL-11b | The limit is 12 months from the date of installation by default. | REQ L138 |
| CELL-11c | The limit is a configurable setting. | REQ L138 |
| CELL-12 | Galvanic cells: a second warning at 18 months from the date of manufacture, as one general setting for all models (Arnaud calls the point purely argumentative, because the checks tell if the cell behaves correctly). | REQ L139 |
| CELL-13 | Galvanic cells, mV in air: below 10 mV is an info, below 9.5 mV a warning, below 9 mV a critical warning, the same on all models (9 mV is the lower side of the KISS range for the K-22D sensor). | REQ L140 |
| CELL-14 | The cell type has no upper limit in air. | REQ L140 |
| CELL-15 | A cell inside a maker's published range that starts below 9 mV can be critical: this is wanted, particularly as the levels are configurable. | REQ L140 |
| CELL-16a | Galvanic cells, mV in O2: below 35 mV is a critical warning. | REQ L141 |
| CELL-16b | The cell type has no upper limit in O2. | REQ L141 |
| CELL-17 | Galvanic cells, linearity: below 75% is a critical warning. | REQ L142 |
| CELL-18 | Solid state sensors start with a 5 year limit, counted from the date of installation (no manufacturer gives a lifetime). | REQ L143 |

### Backup and sharing (BAK)

| ID | Requirement | Lines |
|---|---|---|
| BAK-01 | Google Drive: backup and import, not a two-way synchronization. | REQ L147 |
| BAK-02 | On import it replaces everything, so a very explicit warning is needed if the local database is not empty. | REQ L147 |
| BAK-03 | Google Drive is not mandatory for the first version. | REQ L147 |
| BAK-04 | Checklist import/export: an imported checklist needs to be validated before it is accepted. | REQ L148 |

### Features: checklists (CHK)

| ID | Requirement | Lines |
|---|---|---|
| CHK-01a | Settings hold the user's name. | REQ L156 |
| CHK-01b | Settings hold the CCR units the user owns. | REQ L156 |
| CHK-01c | Settings hold the default unit; if only one unit is owned it is the default one. | REQ L156 |
| CHK-01d | Settings offer dark, light or system mode. | REQ L156 |
| CHK-01e | Settings hold the units (Metric / Imperial). | REQ L156 |
| CHK-01f | Settings hold the language. | REQ L156 |
| CHK-02 | Create a checklist from scratch; a wizard helps the user with the fields to add and their type. | REQ L157 |
| CHK-03 | The checklist needs to be attached to a CCR model, and the number and type of O2 cells needs to be configurable. | REQ L157 |
| CHK-04 | "Execute" a checklist: the process can be started for any unit defined, and uses the default one by default. | REQ L158 |
| CHK-05 | The user data (name, date, time) are pre-filled. | REQ L158 |
| CHK-06 | No hand-holding (no slow animation, no fields that appear over time); a scrollable checklist is probably the best format. | REQ L158 |
| CHK-07 | Every time a field is changed, the current state of the checklist is saved (the user may leave the application, for example for its calculator). | REQ L158 |
| CHK-08 | The date is a pre-filled editable field, in case the diver wants to add its past checklist manually. | REQ L158 |
| CHK-09 | There is never more than one checklist in progress. | REQ L159 |
| CHK-10 | Before marking the checklist as complete, a big button forces the question "Are you certain that you correctly check everything (need I remind you that your life depend on it)?"; when the user clicks it, the checklist is marked completed. | REQ L160 |
| CHK-11 | When the checklist is validated, two lines are shown, for every CCR: "Always perform a bubble check" and "Always know your PO2". | REQ L161 |
| CHK-12 | A checklist can also end with an "Aborted / Do not dive" outcome. | REQ L162 |
| CHK-13 | When a checklist has a critical warning, the final confirmation says so and offers "Aborted / Do not dive" first; the application still never blocks. | REQ L163 |
| CHK-14 | Once a checklist is marked completed it is immutable: it can be neither modified nor deleted (in the first version at least). | REQ L164 |
| CHK-15 | Import a manual checklist by scanning a picture of a manually filled checklist. | REQ L165 |
| CHK-16 | List past checklists: each element is clickable and shows a read-only representation of the checklist. | REQ L166 |
| CHK-17 | The user can tell the application that it changed the O2 cells, which sets the change date to now. | REQ L167 |
| CHK-18 | If no information is available, the user can input an approximate date for the last change. | REQ L167 |
| CHK-19 | A warning is displayed when the galvanic cells are nearing their end of life, on the home screen, during the checklist and as a notification. | REQ L167 |
| CHK-20 | The features listed under "Features" need to be implemented for the first version of the application. | REQ L152 |

### Import of a manual checklist (IMP)

| ID | Requirement | Lines |
|---|---|---|
| IMP-01 | The feature discovers the field/value pairs in the picture and matches them to our own fields; it does not recognize a specific checklist. | REQ L171 |
| IMP-02 | The recognition runs on the device. | REQ L172 |
| IMP-03 | The scan pre-fills a new checklist; the user reviews the data before it is saved and completes the missing fields, including the mandatory ones. | REQ L173 |
| IMP-04 | This review is the only moment the data can be changed; once validated, the checklist is immutable like any other. | REQ L173 |
| IMP-05 | The picture does not need to be kept alongside the record. | REQ L174 |
| IMP-06 | Expect calculated columns left blank. | REQ L175-176 |
| IMP-07 | Expect the linearity written sometimes as a coefficient (0.91) and sometimes as a percentage (91). | REQ L177 |
| IMP-08 | Expect the computer battery voltage written in the margin. | REQ L178 |
| IMP-09a | Expect dates written in several formats. | REQ L179 |
| IMP-09b | A date that can be read two ways follows the regional setting of the phone, and stays editable until the checklist is validated. | REQ L179 |
| IMP-10 | Expect extra information written by hand. | REQ L180 |
| IMP-11 | The application computes the calculated values itself. | REQ L181 |
| IMP-12 | More hand-filled checklists will be added to `input_data/scanned_checklists`. | REQ L182 |

### Pre-configured checklists (PRE)

| ID | Requirement | Lines |
|---|---|---|
| PRE-01a | The application ships with checklists for the FX CCR, JJ, O2ptima CM, rEvo, Sidewinder and Symbios CM. | REQ L186 |
| PRE-01b | We have the rights to ship them. | REQ L186 |
| PRE-02 | The O2ptima CM ships with all 3 of its lists: the assembly checklist and the "Survival Checklist" as checklists, the "Preflight Checklist" as a reminder. | REQ L187 |
| PRE-03 | The Sidewinder checklist gets a real field for the computer battery voltage: ticking the box is mandatory, recording the voltage is optional. | REQ L188 |
| PRE-04 | The "v4" of the Sidewinder file name is the Protec versioning, not ours. | REQ L189 |
| PRE-05a | The Sidewinder pre-configured checklist merges the Protec sheet with the manufacturer's own "Predive Checklist" (KISS manual R.5). | REQ L190 |
| PRE-05b | The merged checklist needs Arnaud's validation. | REQ L190 |
| PRE-06 | When a checklist prints a limit but no blank to write the value (JJ intermediate pressures, rEvo and FX CCR battery voltages), the pre-configured checklist adds a field to record the value. | REQ L191 |
| PRE-07a | The rEvo can have a lot of configurations, so it will need multiple variations. | REQ L192 |
| PRE-07b | The rEvo variations use 3 to 5 galvanic cells, with no solid state sensors in the pre-configured variations. | REQ L192 |
| PRE-07c | In the rEvo variations the pre-jump check is shown as a reminder. | REQ L192 |
| PRE-07d | The value validation of the rEvo variations is taken from the 2 rEvo documents of `input_data`. | REQ L192 |
| PRE-08 | For the rEvo battery voltages the most conservative values are used: 1.4 V and 3.4 V. | REQ L193 |
| PRE-09a | Each titled checklist of a document is a separate checklist in the application (four for Symbios). | REQ L194 |
| PRE-09b | The pre-entry lists are the exception: they are shown as a reminder. | REQ L194 |
| PRE-10 | For the JJ, section 9.1 is the checklist; sections 9.2 and 9.3 are shown as a reminder. | REQ L195 |
| PRE-11a | The "O2ptima CMCL" of the assembly form is the same unit as the O2ptima CM. | REQ L196 |
| PRE-11b | In step 8 of that form, "EAC / Sorb" and "New / Used" are choices. | REQ L196 |
| PRE-11c | In step 8 of that form, the minutes are the time already used. | REQ L196 |
| PRE-12 | The JJ and FX CCR checklists keep the scrubber time field, with a warning saying that their manuals forbid any re-use of the absorbent (the reality: divers use the "stack timer" of their computer to measure the time remaining on the scrubber). | REQ L197 |
| PRE-13a | For the FX CCR leak test, the pressures are in bar. | REQ L198 |
| PRE-13b | For the FX CCR leak test, any drop is a warning (no source tolerates any loss). | REQ L198 |
| PRE-13c | The FX CCR leak-test warning is not blocking. | REQ L198 |
| PRE-14 | The FX CCR checklist adds three steps from the manufacturer's manual (iQsub, Edition 2025.1): both intermediate pressures within 9.5 ± 0.5 bar and stable, a bubble check before 3 m, and a PO2 check in the water. | REQ L199 |
| PRE-15 | The bubble check and the PO2 check happen in the water, so they are reminders; the intermediate pressure step comes in addition to the leak test. | REQ L199 |
| PRE-16a | For the FX CCR pressure tests the timer is 3 minutes, with the possibility for the diver to keep going (the 3 minutes are Arnaud's: the checklist prints "1 minute min" and the manual says "wait a few minutes"). | REQ L200 |
| PRE-16b | The 3 minutes are for the FX CCR: the other units keep the durations of their own documents. | REQ L200 |
| PRE-17a | For the Sidewinder, the durations of the loop tests are those of the KISS manual; for the negative test, "60 seconds is adequate". | REQ L201 |
| PRE-17b | The timer of the Sidewinder negative test stops at 60 seconds, with no possibility to keep going. | REQ L201 |
| PRE-17c | The application shows the sentence "(Longer is not necessary and will damage the diaphragm.)" with that test. | REQ L201 |
| PRE-18 | For the Sidewinder positive test the default is 3 minutes (the manual gives no number: the counterlungs must stay firm "for several minutes"). | REQ L201 |
| PRE-19 | For the Symbios the English version prevails, for the whole checklist: we translate the English checklist ourselves into every language, Spanish included. | REQ L202 |
| PRE-20 | For the JJ, the controller and solenoid battery voltages of step 20 are recorded without a limit. | REQ L203 |
| PRE-21 | Post-dive checklists are not in the first version; the O2ptima "Post Dive Checklist" is in `input_data` for later. | REQ L204 |
| PRE-22a | Versions are our own for every checklist: the manufacturer's versioning is not used. | REQ L205 |
| PRE-22b | The version is only shown in an "About" or "Info" tab of the checklist. | REQ L205 |
| PRE-23 | That tab also names the manufacturer's document and revision the checklist was made from. | REQ L205 |
| PRE-24 | The title of the Symbios checklist is "Symbios" for now. | REQ L206 |
| PRE-25 | For the O2ptima CM the real checklist is the assembly one; the pre-flight is just the final check before entering the water and might be of limited use in our context. | REQ L187 |

### Statistics (STAT)

| ID | Requirement | Lines |
|---|---|---|
| STAT-01 | O2 cells millivolt evolution over time, per cell. | REQ L210 |
| STAT-02 | Time since an O2 cell was changed, per cell. | REQ L211 |
| STAT-03 | Charge of the computer battery over time. | REQ L212 |
| STAT-04 | Everything else that can be measured. | REQ L213 |

### Testing and definition of done (TEST)

| ID | Requirement | Lines |
|---|---|---|
| TEST-01 | Both unit and functional tests. | REQ L217 |
| TEST-02 | Coverage expectation: 85%. | REQ L218 |
| TEST-03 | Tested on API 36 (Android 16.0); a generic Genymotion device is fine. | REQ L219 |
| TEST-04 | The OCR is tested with the media injection of Genymotion. | REQ L220 |

### Glossary (GLO)

| ID | Requirement | Lines |
|---|---|---|
| GLO-01 | GF: GreenFlash, Halcyon's proprietary solid-state optical oxygen sensor (Symbios checklist). | REQ L224 |
| GLO-02 | .18/.19: in the Sidewinder checklist, the PO2 during the negative check should hold around 0.18 or 0.19 bar. | REQ L225 |
| GLO-03 | Tower: on the Sidewinder, the part on top of each head where the loop hose attaches, as in the KISS manual (Arnaud sometimes says "tower" for the whole canister and head: a language abuse). | REQ L226 |
| GLO-04 | RCT: remaining cycle time; with the rEvo CO2 absorbent monitor, divers pre-breathe until RCT is over 45 minutes instead of 5 minutes. | REQ L227 |
| GLO-05 | `**` and square brackets: in the official rEvo checklists (v0.4), they mark items that only apply if the unit has specific hardware, such as a Shearwater controller (eCCR rather than mCCR) or the rMS. | REQ L228 |

### Open points (OPEN)

| ID | Requirement | Lines |
|---|---|---|
| OPEN-01 | There is no open point; the acceptable pressure loss of the FX CCR leak test is settled (any drop is a warning). | REQ L232 |

## 2. Contradictions inside REQUIREMENTS.md

### 2.1 Two places that cannot both be true, or a stale sentence

**C1. A linearity tolerance on the FX CCR against "no warning level above 75%".**

- REQ L119: "There is no warning level above 75% and no rule for a result above 100%."
- REQ L122: "The FX CCR tables add a PO2 table, a tolerance (+/- 2 mV, +/- 0.05) instead of a percentage, and a row after calibration."
- REQ L135: "A value outside the range printed by a checklist is a warning."

The FX CCR form prints the tolerance as a limit ("should be +/- 2mV of expected values above", S1 L143). Read with L135, a reading in oxygen more than 2 mV from the expected value is a warning on the FX CCR; read with L119, nothing is raised above 75%. The report notes that all 18 rows of Arnaud's sheets are more than 2 mV below the expected value (REP L161). Question 5.

**C2. The 3 minute default against the Sidewinder negative test.**

- REQ L87: "When a checklist does not have a duration for the negative or the positive check, the default is 3 minutes."
- REQ L201: "For the Sidewinder, the durations of the loop tests are those of the KISS manual."

The Protec sheet prints no duration (S1 L212), so L87 read alone gives 3 minutes for the negative test, where L201 stops the timer at 60 seconds because a longer test "will damage the diaphragm". L201 is the later and more specific sentence; L87 is too general. The reading that would settle it is not confirmed and not in REQUIREMENTS.md (REP L367). Question 1.

**C3. "The application does not describe the pre-breathe as a test of the scrubber" against the JJ text that ships.**

- REQ L88: "The application does not describe the pre-breathe as a test of the scrubber"
- REQ L195: "For the JJ, section 9.1 is the checklist."
- REQ L100: "the spelling mistakes of the paper forms are corrected."

Step 21 of JJ section 9.1 reads "Breathe for 2-3 minutes from the device, in order to check that the soda lime is functioning correctly." (`jj-ccr S1.21`, quoted at REP L82). Shipping 9.1 with only its spelling corrected makes the application describe the pre-breathe as a scrubber test. Question 19.

**C4. "Neither modified nor deleted" against a Drive import that replaces everything.**

- REQ L164: "Once a checklist is marked completed it is immutable: it can be neither modified nor deleted (in the first version at least)."
- REQ L147: "On import it replaces everything, so we need a very explicit warning if the local database is not empty."

A Google Drive import deletes completed checklists. The intent is probably that L164 is about the diver editing one record, but the two sentences conflict as written.

**C5. "Open points: None" against work that REQUIREMENTS.md itself leaves undecided.**

- REQ L232: "None."
- REQ L190: "The merged checklist needs my validation."
- REQ L192: "The rEvo can have a lot of configurations, so it will need multiple variations."

The content of the merged Sidewinder checklist is not decided (REP L334), and the rEvo variations are not listed anywhere. L232 is true only of the questions of the step 3 report.

**C6. "The 2 rEvo documents" is stale.**

- REQ L192: "taken from the 2 rEvo documents of `input_data`"
- REQ L193: "For the rEvo battery voltages, the two documents differ"

`input_data/checklists_templates` now holds three rEvo files: the v0.4 PDF, the web page and `revo-v6-card.jpg` (REP L336, HO L88). The report says the battery line "changed in each version" of the rEvo card (REP L241). See also D4 in section 3. Question 13.

### 2.2 Tensions: both sentences can stand, but only under a reading nobody has confirmed

**T1. "Needed to move forward" against "never blocks".**

- REQ L83: "If a field is marked mandatory, a value is needed to move forward."
- REQ L163: "The application still never blocks: the diver can complete the checklist."

They agree if "never blocks" is only about bad values and "mandatory" is about missing ones. Nothing says so. Gap G2.

**T2. "Ticking is mandatory" against a tick that can stay empty.**

- REQ L97: "ticking is mandatory and writing the value is optional."
- REQ L88: "The step can stay unticked when the checklist is completed"

L88 names one step that may stay unticked. Whether every other tick is mandatory is not said. Gap G1.

**T3. Every step is a tick against "failed item: warn and record".**

- REQ L93: "every step of a checklist becomes a tick in the application"
- REQ L84: "**Out of range or failed item:** warn and record."

A tick has two states, done and not done. There is no stated way to record that a step was done and failed. Gap G4.

**T4. A warning when a cell is past its limit against a warning when it is nearing it.**

- REQ L138: "A cell past its age limit is a warning."
- REQ L167: "We need to display a warning when the galvanic cells are nearing their end of life."

No lead time is given for "nearing". Gap G22.

**T5. The FX CCR pre-jump drill is called a list but is a step.**

- REQ L95: "All the pre-entry lists (O2ptima Preflight, rEvo pre-jump check, JJ 9.2, FX CCR pre-jump drill) are shown as a reminder too"
- REQ L194: "Each titled checklist of a document is a separate checklist in the application (four for Symbios). The pre-entry lists are the exception"

On the form the drill is step 20 of the titled list "Pre-Dive Checks:" (`fx-ccr S2.7`; S1 L51). So that checklist is a checklist whose last step is a reminder. Gap G7.

**T6. Where the number of cells is set.**

- REQ L129: "The number of cells is mostly defined by the model"
- REQ L129: "The user chooses 3 or 4 cells when creating the unit"
- REQ L157: "The checklist needs to be attached to a CCR model and the number and type of O2 cells needs to be configurable"
- REQ L104: "It is configured with the number of sensors"

The model, the unit, the checklist and the worksheet field each carry a number of cells. Gap G17.

**T7. "Charge" against "voltage".**

- REQ L212: "charge of the computer battery over time."
- REQ L188: "The Sidewinder checklist gets a real field for the computer battery voltage (for statistics purposes)."

The forms record volts on the Sidewinder and the O2ptima, and percentages on the Symbios (S1 L119-120). Gap G27.

## 3. Differences between REQUIREMENTS.md and "Answers from Arnaud"

Every answer of REP L321-L361 was compared with REQUIREMENTS.md. All are recorded except the following.

**D1. Mandatory millivolts cover air and oxygen.**

- REP L363: "that mandatory millivolts cover air and oxygen (11)"
- REQ L94: "for the millivolts of the O2 sensors, a tick is not enough, the value must be written."

REQUIREMENTS.md does not say "in air and in oxygen".

**D2. Printed upper limits still apply.**

- REP L363: "that printed upper limits still apply (2)"
- REQ L135: "A value outside the range printed by a checklist is a warning."
- REQ L140: "The cell type has no upper limit in air."

Recorded, but only by implication: L135 does not name the upper side.

**D3. Who writes the first draft of the merged Sidewinder checklist.**

- REP L334: "it is to be proposed to Arnaud in the plan and validated by him."
- REQ L190: "The merged checklist needs my validation."
- HO L42: "Do not draft it without him."
- HO L16: "The plan must contain a proposal for the merged Sidewinder checklist, with every step traced to the Protec sheet or to the KISS checklist, for Arnaud to validate."

The report and the newer line of the handoff (L16) say the plan proposes it; the older line of the handoff (L42) says not to draft it without him. L42 is stale. REQUIREMENTS.md only says he validates. The choices inside the merge stay his: question 17.

**D4. The rEvo v0.6 card.**

- REP L336: "He added the part of the rEvo v0.6 card he could get (`revo-v6-card.jpg`)"
- REQ L192: "taken from the 2 rEvo documents of `input_data`"

REQUIREMENTS.md does not mention the card. HO L43 asks to put the question to Arnaud in the plan. Question 13.

**D5. "Decided case by case" is not in the answer.**

- REP L354: "Whether a maximum is the conservative value is hard to say in general: it may depend on the actual value."
- REQ L98: "it can depend on the actual value, so it is decided case by case."

"So it is decided case by case" is a conclusion added when recording.

**D6. Two facts given by Arnaud that are only in the report.**

- REP L322: "Arnaud's Sidewinder has KISS K-22D sensors."
- REP L323: "Arnaud adds that his current cells have a calibration issue: they measure 0.23 in ambient air."

Neither is in REQUIREMENTS.md. They are facts about his unit, not requirements; the second matters to anyone who uses his sheets as reference data (`docs/step-2/scans-reference-readings.json`).

**D7. The unconfirmed reading.**

- REP L367: "the default of 3 minutes applies only when neither the checklist nor the manufacturer's manual gives a duration, and the option to keep going is not offered where a duration is a maximum."

It is not in REQUIREMENTS.md, by design (HO L18). It decides the timers of four units (section 5). Question 1.

**Stale sentences in the step 1 analysis** (not in REQUIREMENTS.md, but a plan writer will read them):

- S1 L167: "This supports the rule already in REQUIREMENTS.md that the checklist's own range wins."
  That rule is gone (REQ L135, HO L41).
- S1 L284: "The acceptable loss is not known: 10% for now, to revisit with feedback from divers, and not blocking."
  The 10% is replaced: any drop is a warning (REQ L198).
- S1 L300: "it is listed in the open points of REQUIREMENTS.md."
  It is no longer listed (REQ L232).

## 4. Gaps a development plan needs filled

Each gap gives the closest line. "Q" sends it to the questions for Arnaud (section 6). "Plan" means the plan can propose an answer for Arnaud to validate in step 6; it is still not decided.

### Running a checklist

| # | Gap | Closest line | To |
|---|---|---|---|
| G1 | Can a checklist be completed with unticked steps other than the pre-breathe? If yes, does the final confirmation list them? | REQ L88 names only the pre-breathe; REQ L83 makes "mandatory" a per-field boolean | Q2 |
| G2 | What does "mandatory" block: the completion of the checklist, or access to the following steps? In a scrollable checklist "move forward" has no obvious meaning. | REQ L83, REQ L158 | Q32 |
| G3 | Which fields of the pre-configured checklists are mandatory? Only two cases are decided: sensor millivolts (value mandatory) and a limit with a value (tick mandatory, value optional). The blanks printed with no limit are undecided: gas content, cylinder pressure, the four FX CCR leak-test pressures, the Symbios battery percentages. | REQ L94, REQ L97 | Q6 |
| G4 | How does the diver record that a step failed (a negative test that does not hold, a "no" to "Do I feel, healthy, well and calm?" in `jj-ccr S1.1`)? | REQ L84 "failed item: warn and record"; REQ L93 | Q3 |
| G5 | Which warning level a limit raises when it is not a cell limit: battery voltages, intermediate pressures, a pressure drop, a PO2 limit. Two of them are printed with "It is prohibited to dive" (`jj-ccr S1.9`; FX CCR manual, REQ L199). | REQ L135 says "a warning", in the section on cells; REQ L198 | Q4 |
| G6 | How a reminder list is displayed: text only or with ticks, where and when (after the confirmation, from the unit's page, at any time), and whether anything is recorded. | REQ L95 "shown as a reminder only" | Q9 |
| G7 | A reminder inside a checklist: the FX CCR pre-jump drill (step 20 of "Pre-Dive Checks:"), the two in-water steps added to the FX CCR, and `o2ptima-preflight S1.6` "Complete the Preflight Checklist before diving", a step of a checklist that points at a reminder. Are they shown in place without a tick? | REQ L95, REQ L199 | Q9 |
| G8 | Do reminders offer timers? The rEvo pre-breathe ("5 min [or RCT>0:45 ?]", `revo-v04 S3.15`) exists only in the pre-jump check, which is a reminder. | REQ L88 "the step and its timer are kept"; REQ L192 | Q10 |
| G9 | What happens to the checklist in progress when the diver starts another: refused, or the first can be discarded? Can a checklist in progress be deleted with no trace? Can it stay in progress overnight (REQ L92 says units are often prepared the night before)? | REQ L159 | Q31 |
| G10 | "Aborted / Do not dive": available at any moment or only at the end; is a reason asked; is the record immutable and listed like a completed one; do its values count in the statistics; are the two closing lines shown? | REQ L162, REQ L164 (only "completed" is immutable), REQ L161 | Q30 |
| G11 | Timers: several running at once (S1 L218: the rEvo negative test runs across six steps), behaviour when the application is left (REQ L158), sound or vibration at the end, whether the end of the timer ticks the step, whether the time held is recorded. | REQ L87 | Plan |
| G12 | Minimum, maximum or plain duration: only the FX CCR ("keep going") and the Sidewinder negative test (hard stop) are decided. Every other timer has no stated behaviour at its end. | REQ L200, REQ L201, REP L367 | Q1 |
| G13 | Nothing links a checklist to the next (O2ptima assembly to Preflight, FX CCR "Continue with “Pre-Dive Checks”", Symbios assembly step 1 "Calibrate O₂ sensors"). | REQ L67; S1 L255 | Plan |
| G14 | The disclaimer: its text, when it is shown and whether it must be accepted. | REQ L11 | Plan |
| G15 | Whether a step that has a mandatory value also needs a separate tick. | REQ L93, REQ L94 | Plan |
| G16 | Header: the time is pre-filled, but only the date is said to be editable. Which date drives the cell-age warnings of a checklist entered for a past date? | REQ L158 | Plan |

### Data model

| # | Gap | Closest line | To |
|---|---|---|---|
| G17 | Where the number and type of cells live: model, unit, checklist or worksheet (tension T6). | REQ L104, L129, L157 | Plan |
| G18 | What a rEvo "variation" is in the model (another model, another set of checklists, or options of the unit), and which variations ship. | REQ L69, REQ L192 | Q12 |
| G19 | Hardware-dependent items: what decides that an item applies. No list of hardware options exists for any model; the glossary names a Shearwater controller and the rMS for the rEvo. | REQ L86, REQ L228 | Plan, with Q12 |
| G20 | Changing cells: one cell or all of them at once, whether a replaced cell keeps its history under its own identity, and whether the manufacture date is asked. | REQ L126-127 against REQ L167 "it changed the O2 cells" | Q28 |
| G21 | A cell with no known manufacture date: REQ L167 allows an approximate change date, nothing covers the manufacture date that the 18 month warning needs. | REQ L139, REQ L167 | Q28 |
| G22 | "Nearing their end of life": how long before the limit, for which limits (12 months, 18 months, 5 years), and how often the notification repeats. | REQ L167 | Q27 |
| G23 | Solid state cell type: only an age is given. No warning level for the 5 year limit, no millivolt rule, no linearity rule. | REQ L143; REQ L140 is for "galvanic cells" | Q26 |
| G24 | Can the user edit a pre-configured checklist or its limits? Cell-type levels are editable; nothing is said for checklists. | REQ L131, REQ L7 | Q38 |
| G25 | When a cell-type level or a checklist is edited, do past records keep the warnings and the text they had? | REQ L164 | Plan |
| G26 | The rule "a printed limit with no blank gets a value field": how far it reaches. Its examples are pressures and voltages. PO2 limits (Sidewinder ".18/.19" and "above 1.00"; rEvo "0.21 – 0.22" and "> 0.7") are read on every cell. | REQ L191 | Q8 |
| G27 | Statistics: what the screens show, for which unit and period, what "charge" is (volts or percent), and what "everything else that can be measured" covers. | REQ L210-213 | Plan |
| G28 | Units whose checklist has no millivolt blank (JJ, Symbios) or only says "check mV readings" (O2ptima Survival), or records air only (rEvo v0.4): are millivolt fields added? Without them these units have no cell statistics. | REQ L94, REQ L210; S1 L225, S1 L90 | Q7 |
| G29 | Is a linearity computed where both readings are recorded but the form asks for no calculation (O2ptima, S1 L200)? | REQ L134 "linearity health (optional)" | Q7 |
| G30 | Limits that are not a range: the FX CCR "Yellow" and "Red" battery states, "~7 bar" on the Symbios, a limit that "depends on type of battery used" on the O2ptima. | S1 L170-171, S1 L168 | Q21, Q25 |
| G31 | Imperial: what the setting changes. Every printed pressure is in bar and no document uses psi (S1 L131); the limits fixed in REQUIREMENTS.md are in bar. | REQ L36, REQ L198-199 | Q33 |
| G32 | Scrubber time: time used or time left, in which unit, on every checklist or only where it is printed; the text of the JJ and FX CCR warning. | REQ L89, REQ L196-197 | Q34 |
| G33 | Number of decimals and decimal mark of the values entered (the sheets show one decimal for millivolts, S2 L98; other divers may use a comma, S2 L170). | REQ L116 covers only the percentage | Plan |

### Import, export, backup

| # | Gap | Closest line | To |
|---|---|---|---|
| G34 | Checklist import/export: the file format, and what "validated" means (checked by the application, or accepted by the user). | REQ L148 | Plan |
| G35 | Scan import: whether the diver first chooses the unit and the checklist, and which checklists it must work with in the first version (the six sheets are all Sidewinder, S2 L166). | REQ L171 | Plan |
| G36 | A sheet imported for a past date: which cells do its millivolts belong to, if the cells were changed since? | REQ L79, REQ L158 | Q29 |
| G37 | Google Drive: in the first version or not. | REQ L147 "Not mandatory for the first version" | Q37 |

### Languages, rights, tests

| # | Gap | Closest line | To |
|---|---|---|---|
| G38 | Translations of the pre-configured checklists: only the Symbios is said to be translated "into every language". Who validates safety text in languages Arnaud does not read? | REQ L37, REQ L202 | Q35 |
| G39 | Rights: "We have the rights to ship them" is said of the six checklists. The merged Sidewinder checklist takes text from the KISS manual and the FX CCR takes three steps from the iQsub manual. | REQ L186, REQ L190, REQ L199 | Q36 |
| G40 | Tests: the minimum version is API 34 and the tests run on API 36; what the 85% is measured on. Neither source document of the merged or added content is in the repository: the KISS manual and the iQsub manual were downloaded for step 3 and not kept (HO L82). The KISS checklist is being transcribed (HO L14); nothing equivalent is planned for the three FX CCR steps. | REQ L31, REQ L218-219 | Plan |

## 5. Per pre-configured unit

Three kinds of statement are kept apart:

- **Fixed**: decided in REQUIREMENTS.md or in an answer of Arnaud.
- **Printed**: on the form, as transcribed in step 1. For a cell value, a printed range applies under REQ L135 ("A value outside the range printed by a checklist is a warning"). That sentence sits in the section on O2 cells: whether it also sets the level of the other printed limits (voltages, pressures, PO2) is question 4.
- **Stated by a source, not decided**: in the body of the step 3 report. These are not limits of the application.

Cell rules common to all units with galvanic cells are not repeated: REQ L138-142.

### FX CCR

**Sources**

- `input_data/checklists_templates/FX-CCR Functionality Checklist v1.5-CAL KIT.pdf`, transcribed in `docs/step-1/templates/fx-ccr.md`. It is the form of SubGravity, the distributor (REP L238).
- Three added steps come from the manufacturer's manual, iQsub Edition 2025.1 (REQ L199). The manual is not in the repository (HO L82).

**Lists**

| List | Kind | Reference |
|---|---|---|
| Untitled, steps 1 to 13 (`fx-ccr S1.1` to `S1.13`) | Checklist | REQ L194 |
| "Pre-Dive Checks:", steps 14 to 19 (`S2.1` to `S2.6`) | Checklist | REQ L194 |
| Step 20, "CCR Pre-Jump Drill" (`S2.7`) | Reminder | REQ L95 |
| Bubble check before 3 m; PO2 check in the water (added) | Reminders | REQ L199 |
| "If Diving Immediately:" and "If NOT Diving Immediately:" | Notes | REQ L92 |

**Fixed**

- Pre-breathe: 5 minutes (REQ L99).
- Negative and positive pressure tests: timer of 3 minutes, the diver can keep going (REQ L200).
- Leak test: pressures in bar; any drop is a warning, not blocking (REQ L198).
- Added step: both intermediate pressures within 9.5 ± 0.5 bar and stable, in addition to the leak test (REQ L199).
- Millivolts in air: the printed range and the cell type both apply, the most conservative wins (REQ L135).
- Battery voltages get a field for the value (REQ L191); tick mandatory, value optional (REQ L97).
- The scrubber time field is kept, with a warning (REQ L197).
- The two tables go in the worksheet field type if possible (REQ L122). No oxygen purity is asked (REQ L122).
- Sub-steps are shown under their step (REQ L91).

**Printed**

- Millivolts in air "8.5 - 13" (S1 L139).
- Measured in oxygen "should be +/- 2mV of expected values above"; PO2 "should be +/- 0.05 of expected values above" (S1 L143-144).
- Leak test "30 seconds min" (`fx-ccr S1.10`; S1 L206).
- "B1 & B2: If less than 3.9v (~62%), change/recharge before continuing"; handsets "Yellow" and "Red" (S1 L155-156).

**Stated by a source, not decided**

- The manual has no 3.9 V battery limit (REP L238).

**Undecided**

- Whether a value outside ±2 mV or ±0.05 raises a warning (C1; Q5).
- The level raised when an intermediate pressure is out of range, given "It is prohibited to dive the unit" (Q4).
- Whether the four leak-test pressures are mandatory: a drop can only be seen if both readings are written (Q6).
- The timer of the leak test: the printed 30 seconds, or the 3 minutes of the pressure tests (Q23).
- Where the three added steps go and with which text (Q23).
- How "Yellow" and "Red" are answered (G30).
- The name of the untitled first list (`fx-ccr.md` line 486).
- Lines 5 to 7 of the drill ("Enter when ready", "Complete S-Drill", S1 L78).

### JJ

**Sources**

- `input_data/checklists_templates/jj_ccr_checklist.pdf`, transcribed in `docs/step-1/templates/jj-ccr.md`. It is chapter 9 of manual 2.00, Revision 08 (2018); the current manual 3.04 has the same 35 steps and limits (REP L239).

**Lists**

| List | Kind | Reference |
|---|---|---|
| "9.1 Preparations on land" (24 steps) | Checklist | REQ L195 |
| "9.2 Shortly prior to diving" (8 steps) | Reminder | REQ L195, REQ L95 |
| "9.3 Shortly after entering the water" (3 steps) | Reminder | REQ L195 |

**Fixed**

- Intermediate pressures get a field for the value (REQ L191); tick mandatory, value optional (REQ L97).
- Step 20: controller and solenoid battery voltages recorded without a limit (REQ L203).
- The scrubber time field is kept, with a warning (REQ L197).
- Negative test: the checklist prints no duration (S1 L207), so the default of 3 minutes applies (REQ L87), subject to question 1.

**Printed**

- Intermediate pressure: diluent "9.0 to 10.0 bar", oxygen "7.0 – 7.5 bar", with "It is prohibited to dive using the equipment if these values are not correct!" (`jj-ccr S1.9`; S1 L159, S1 L99).
- Positive test: "wait a few minutes", no number (`jj-ccr S1.13`).
- Pre-breathe: "2-3 minutes" (`jj-ccr S1.21`).
- In the reminders: "at least 2-3 minutes" (`S2.8`); bubble check "within the first 6 metres of descending" (`S3.1`).

**Undecided**

- The pre-breathe timer for "2-3 minutes": 2 or 3 (Q18).
- The positive test: "a few minutes" has no number. The Sidewinder got 3 minutes in the same situation (REQ L201); nothing says so for the JJ (Q18).
- Whether the timers can be exceeded (Q1).
- The text of step 21 against REQ L88 (C3; Q19).
- The level raised by an intermediate pressure out of range (Q4).
- The checklist names no sensor and has no millivolt step (S1 L225): millivolt fields or not (Q7).

### O2ptima CM

**Sources**

- `input_data/checklists_templates/O2ptima-CM-Assembly-Checklist.pdf`, transcribed in `docs/step-1/templates/o2ptima-cm.md`.
- `input_data/checklists_templates/O2ptima-Survival-Pre-Flight-Checklist.pdf`, transcribed in `docs/step-1/templates/o2ptima-preflight.md`.
- `input_data/checklists_templates/O2ptima-Post-Dive-Checklist.pdf`: not transcribed, not in the first version (REQ L204, REP L336).

**Lists**

| List | Kind | Reference |
|---|---|---|
| Assembly, untitled (30 steps) | Checklist | REQ L187 |
| "Survival Checklist" (6 steps) | Checklist | REQ L187 |
| "Preflight Checklist" (6 steps) | Reminder | REQ L187, REQ L95 |

**Fixed**

- 3 or 4 cells, chosen when the unit is created; with 4, a fourth millivolt blank (REQ L129).
- "O2ptima CMCL" is the O2ptima CM; in step 8 "EAC / Sorb" and "New / Used" are choices and the minutes are the time already used (REQ L196).
- "Dive Location" and "Dive Buddy" are optional fields (REQ L96).

**Printed** (assembly form)

- Millivolts in air "between 10 and 14 mV (for Analytical Industries Inc. sensors)" (`o2ptima-cm S1.4`; S1 L140).
- Millivolts in oxygen "between 50 and 62 mV (for Analytical Industries Inc. sensors)" (`S1.15`; S1 L142).
- Battery "Ext. … V (min 7.6V)"; "Int. … V (min depends on type of battery used)" (`S1.5`; S1 L150).
- Negative test "a minimum of 30 seconds" (`S1.24`); positive test "a minimum of 2 minutes" (`S1.25`); "5 minute pre-breath" with the setpoint at 0.5 (`S1.28`).
- The Survival and Preflight page prints no limit and no duration (S1 L209).

**Stated by a source, not decided**

- Dive Rite's specifications give 8 to 14 mV in air where the checklist gives 10 to 14 (REP L143). Under REQ L99 the checklist's 10 mV is the more conservative low end.
- The unit has four sensors, 1, 2, 3C and 3H (REP L240).

**Undecided**

- The durations of "conduct positive and negative checks" in the Survival Checklist (`o2ptima-preflight S1.3`): the 30 seconds and 2 minutes of the assembly form, or the default of 3 minutes (Q20).
- Whether "Check … mV readings in air" and "check mV readings" in the Survival Checklist (`S1.4`, `S1.5`) become mandatory values (Q7).
- The internal battery: no minimum is printed (Q21).
- Whether the printed millivolt ranges apply to a unit with another brand of sensor (Q22).
- "perform a leak down check" (`o2ptima-cm S1.27`) and "Check for stability" (`S1.15`): no criterion and no duration printed.
- Whether a linearity is computed from the two recorded readings (Q7).
- When the Survival Checklist is run: the page does not say (`o2ptima-preflight.md` line 203).

### rEvo

**Sources**

- `input_data/checklists_templates/rEvo_checklist_v04_031013.pdf`, transcribed in `docs/step-1/templates/revo-v04.md`. Identical to the file on rEvo's site (REP L241).
- `input_data/checklists_templates/rEvo Checklist - Technical Diving Training.html`, transcribed in `docs/step-1/templates/revo-web.md`. A third-party page (REP L16).
- `input_data/checklists_templates/revo-v6-card.jpg`: one face of the v0.6 card, not transcribed (REP L336, HO L88).

**Lists**

| List | Kind | Reference |
|---|---|---|
| v0.4 "build check" (17 items) | Checklist | REQ L194 |
| v0.4 "closed check" (23 items) | Checklist | REQ L194 |
| v0.4 "pre-jump check" (15 items) | Reminder | REQ L192, REQ L95 |
| Web page "Rebreather Build Checklist" (24 items) and "Closed Check" in three parts (26 items) | Not decided: see below | |

**Fixed**

- Several variations, with 3 to 5 galvanic cells and no solid state sensor (REQ L192).
- Battery voltages: 1.4 V and 3.4 V (REQ L193), with a field for the value (REQ L191).
- Value validation "taken from the 2 rEvo documents" (REQ L192).
- Hardware-dependent items are representable (REQ L86, REQ L228); RCT over 45 minutes replaces the 5 minute pre-breathe for units with the absorbent monitor (REQ L227).

**Printed**

- v0.4: "EXT Voltage > 6.5V" (`revo-v04 S1.6`); "(>1.25V/3.30V, >6.5V**)" (`S2.7`); "youngest sensor is < 7 months old?" (`S1.7`); "fire solenoid 10 seconds" (`S1.6`); "Flush dil : PPO2 0.21 – 0.22 ?" (`S2.14`); "PPO2 > 0.7" (`S3.13`); "Pre-breath 5 min [or RCT>0:45 ?]**" (`S3.15`). The negative test starts at `S2.16` and is checked at `S2.22`, with no duration (S1 L218).
- Web page: "EXT > 6.5V, INT > 1.4V or 3.4V on SAFT" (`revo-web S1.3`); cells 8.0 to 12.9, oxygen 94 to 100, cylinder pressure 50 to 300, all in the page's script (S1 L141, L161-162); "Overpressure test 1 min" (`S3.5`); "Start negative test for about 5 minutes" (`S3.10`).

**Stated by a source, not decided**

- The rEvo manual's negative test is 2 minutes (REP L89, REP L241).
- The rEvo manual replaces a cell when the youngest "reaches the age of 6 months" (REP L127).
- No rEvo manual gives any of the battery voltages printed on the checklists (REP L241, REP L268).
- Cards v0.5 and v0.6 exist: "The battery line changed in each version; the solenoid test became "(3x)"; a step was added" (REP L241).

**Undecided**

- Which document gives the steps: the v0.4 PDF, the third-party page, or both (Q11).
- Whether the ranges in the page's script are limits of the pre-configured checklist (Q11).
- Which variations ship (Q12).
- Whether the v0.6 card changes anything (Q13).
- Which battery 1.4 V and 3.4 V belong to: the PDF "does not say which voltage belongs to which battery" (S1 L169) (Q14).
- The duration of the negative test, and of the overpressure test (Q15).
- Sensor age: under 7 months on the checklist, 6 months in the manual; ticked by the diver or computed from the cell dates (Q16).
- The pre-breathe and its timer sit only in a reminder list (Q10).
- With five cells the page groups them by reading device (S1 L223); the application does not record the device (REQ L128).

### Sidewinder

**Sources**

- `input_data/checklists_templates/Sidewinder Checklist v4.pdf`, transcribed in `docs/step-1/templates/sidewinder.md`. A sheet of Protec, a third party (REP L16, REP L242).
- The "Predive Checklist" of the KISS manual R.5 (REQ L190). It is not in `input_data` and has no transcription in `docs/step-1/templates/`; the manual was not kept (HO L82). A transcription was started on 2026-12-02 for the plan (HO L14).
- Six hand-filled sheets in `input_data/scanned_checklists`, read in `docs/step-2/scans-reference-readings.json`.

**Lists**

| List | Kind | Reference |
|---|---|---|
| One merged checklist (Protec sheet and KISS "Predive Checklist") | Checklist; content not decided, to be validated by Arnaud | REQ L190, REP L334 |

**Fixed**

- Computer battery voltage: a real field; tick mandatory, value optional (REQ L188).
- Linearity worksheet with three rows, one per cell, shown at steps 1 and 12 of the Protec sheet (REQ L104-120; `sidewinder S1.1`, `S1.12`).
- Negative test: durations of the KISS manual; the timer stops at 60 seconds with no possibility to keep going, and the application shows "(Longer is not necessary and will damage the diaphragm.)" (REQ L201).
- Positive test: 3 minutes by default (REQ L201).
- ".18/.19" is a PO2 in bar during the negative check (REQ L225); "above 1.00" is a PO2 in bar (S1 L148).
- "v4" is not our version (REQ L189).

**Printed** (Protec sheet)

- "(>1.25V)" (`sidewinder S1.2`); "(should hold .18/.19)" (`S1.11`); "Check that cells maintain above 1.00" (`S1.13`). No duration.

**Stated by a source, not decided**

- The KISS checklist has none of the three Protec limits and no linearity worksheet (REP L242).
- It has steps the Protec sheet lacks: "sensor age, gas analysis, absorbent hours, a 5 minute pre-breathe" (REP L242).
- "It calibrates in oxygen first and verifies in air after" (REP L242), where the worksheet reads in air first.
- Each KISS step has a blank for the diver's initials, and the millivolts are blanks to fill (REP L220).

**Undecided**

- The whole content and order of the merged checklist. The plan proposes it, with every step traced to one of the two documents, and Arnaud validates (HO L16; Q17).
- Whether the three Protec limits stay (Q17).
- Whether ".18/.19" and "above 1.00" get value fields (Q8).

### Symbios CM

**Sources**

- `input_data/checklists_templates/Symbios-CM-Rebreather-Checklist-v1.2.pdf`, transcribed in `docs/step-1/templates/symbios-cm.md`. Identical to the file on Halcyon's site (REP L243). The English version prevails (REQ L202).

**Lists**

| List | Kind | Reference |
|---|---|---|
| "_Calibration Checklist" (14 items) | Checklist | REQ L194 |
| "_Assembly Checklist" (36 items) | Checklist | REQ L194 |
| "Onsite Checklist" (6 items) | Checklist | REQ L194 |
| "Pre-Dive Checklist" (5 rows: C, H, A, O, S) | Checklist ("four for Symbios") | REQ L194 |
| "If not diving now:" (`symbios-cm S2.36`) | Note | REQ L92 |

**Fixed**

- "GF O2 Sensor" battery: 2.6 V (REQ L99); tick mandatory, value optional (REQ L97).
- The Symbios is the only model on the list that officially supports solid state sensors (REQ L130); a solid state sensor has a 5 year limit from installation (REQ L143).
- Translated from English by us into every language (REQ L202).
- Title "Symbios" for now (REQ L206).
- Negative and positive checks: the checklist prints no duration (`symbios-cm S2.26`, `S2.27`), so the default of 3 minutes applies (REQ L87), subject to question 1.

**Printed**

- "Recent IP check (~7 bar)" (`S1.3`).
- Battery check: "Handset", "CCR Head", "HUD" in percent, "GF O₂ Sensor" with ">2.6v" (`S1.9`; S1 L119-120).
- "O₂ Sensors Manufacture Date", one per sensor (`S1.1`); "Sensor 3 (GF or Galvanic)" (S1 L224).
- "hold CCR button for 7 seconds" (`S1.10`); "SP 0.5 stability check for 4 mins" (`S4.5`).

**Stated by a source, not decided**

- Halcyon's manual gives 3 minutes for each loop test (REP L89-90), the same figure as the default.
- The manual gives a diluent intermediate pressure and a calibration window that the checklist does not print (REP L243).
- Halcyon: "Replace 1 year from manufacturing date" (REP L125). The application uses one general setting of 18 months for all models (REQ L139).

**Undecided**

- Whether the "Pre-Dive Checklist" is a pre-entry list: its row C asks to "check if unit is fastened to diver" (`symbios-cm S4.1`), so the diver wears the unit (Q24).
- "~7 bar": tick only or a value, and with which range (Q25).
- Whether the battery percentages are mandatory (Q6).
- The checklist has no millivolt step: millivolt fields or not (Q7).
- Rules of the solid state cell type beyond its age (Q26).
- Whether the timers of the loop tests can be exceeded (Q1).

## 6. Questions for Arnaud

None repeats one of the 21 questions of the step 3 report. Question 5 asks him to choose between two sentences of REQUIREMENTS.md (contradiction C1). Two ask him to confirm a literal reading that the cold read found doubtful, and say so: 18b and 24. Three are already listed in the handoff as questions nobody has asked him yet (HO L17): 13, 35 and 36. Safety and content first, then behaviour, then scope. Where a question has several parts they are lettered, so that each part can be answered.

**Rules that apply to several units**

1. Timers. Two readings are waiting for your word (report, "Open"). (a) The 3 minute default for the negative and positive checks applies only when neither the checklist nor the manufacturer's manual gives a duration: yes or no? (b) "Keep going" is not offered where a duration is a maximum: yes or no?
2. Unticked steps. (a) Can a checklist be completed with steps left unticked, other than the pre-breathe? (b) If yes, should the final confirmation list them?
3. Failed step. Every step is a tick. How does the diver record that a step failed, for example a negative test that does not hold: leave it unticked, or mark it "failed"?
4. Level of the other limits. REQUIREMENTS.md says, in the section on cells, that a value outside the range printed by a checklist is a warning (orange). (a) Does this also apply to limits that are not about cells: battery voltages, intermediate pressures, PO2? (b) For the intermediate pressures of the JJ and the FX CCR, where the manuals say "It is prohibited to dive", is it a warning (orange) or a critical warning (red)?
5. FX CCR tables. The form says the reading in oxygen "should be +/- 2mV" of the expected value, and the PO2 within 0.05. REQUIREMENTS.md says both that a value outside a printed range is a warning and that there is no warning level above 75%. On the FX CCR, does a reading outside the printed tolerance raise a warning, or nothing? For reference, all the readings on your own sheets are more than 2 mV below the expected value.
6. Values the paper asks for. (a) Gas percentages, cylinder pressures and the Symbios battery percentages: mandatory or optional? (b) The four pressures of the FX CCR leak test: mandatory or optional? A drop can only be detected if both readings are written.
7. Millivolts where the paper has no blank. The JJ and Symbios checklists have no millivolt step, the O2ptima Survival Checklist only says "check mV readings", and the rEvo v0.4 records them in air only. (a) Do we add millivolt fields in air and in oxygen to these checklists? (b) Where both readings exist (also on the O2ptima assembly form), do we compute the linearity?
8. PO2 limits. A printed limit with no blank gets a field for the value. (a) Does this also apply to PO2 limits (Sidewinder ".18/.19" and "above 1.00", rEvo "0.21 – 0.22" and "> 0.7")? (b) If yes, one value per cell?
9. Reminders. (a) Is a reminder list text only, or does it have ticks? (b) When is it shown: after the checklist is completed, or at any time from the unit? (c) Is anything recorded?
10. Timers in reminders. The rEvo pre-breathe (5 minutes, or RCT over 45 minutes) is only in the pre-jump check, which is a reminder. Should a reminder offer the timer?

**rEvo**

11. rEvo source. (a) Which document gives the steps of the rEvo checklists: the v0.4 PDF of rEvo, the third-party web page, or a merge of both? (b) Are the ranges coded in the web page (cells 8.0 to 12.9 mV in air, oxygen 94 to 100%, cylinders 50 to 300 bar) limits of our checklist?
12. rEvo variations. (a) Which variations ship? (b) What distinguishes them: number of cells (3, 4 or 5), Shearwater controller or not, rMS or not, something else?
13. Does the v0.6 card (`revo-v6-card.jpg`) change the rEvo checklists? The report says the battery line changed in each version of the card.
14. rEvo voltages 1.4 V and 3.4 V. (a) Which battery is each one for? (b) How does the application know which one applies to a unit?
15. rEvo durations. (a) Negative test: the v0.4 PDF gives no duration, the web page "about 5 minutes", the rEvo manual 2 minutes. Which one for the timer? (b) Is the overpressure test 1 minute, as on the web page?
16. rEvo sensor age. (a) The checklist says the youngest sensor is under 7 months old, the manual says 6 months: which one? (b) Does the diver tick it, or does the application compute it from the cell dates?

**Other units**

17. Sidewinder merge. (a) The KISS checklist has none of the three Protec limits (>1.25 V, .18/.19, above 1.00): do they stay in the merged checklist? (b) KISS calibrates in oxygen first and checks in air after; the Protec sheet reads the millivolts in air at step 1 and in oxygen at step 12. Which order? (c) Do the KISS steps that the Protec sheet lacks (sensor age, gas analysis, absorbent hours, 5 minute pre-breathe) all go in?
18. JJ durations. (a) Pre-breathe "2-3 minutes": is the timer 2 or 3 minutes? (b) Positive test "wait a few minutes" (to confirm): 3 minutes, as for the Sidewinder?
19. JJ step 21 says to breathe "in order to check that the soda lime is functioning correctly". Do we keep the manufacturer's sentence, or cut that part, since the application must not describe the pre-breathe as a scrubber test?
20. O2ptima Survival Checklist: "conduct positive and negative checks" has no duration. Do we use the 30 seconds and 2 minutes of the assembly checklist, or the 3 minute default?
21. O2ptima internal battery: the form says "min depends on type of battery used". Do we record the voltage without a limit, as for the JJ?
22. The O2ptima millivolt ranges (10 to 14 in air, 50 to 62 in oxygen) are printed "for Analytical Industries Inc. sensors". Do they apply to every O2ptima unit, whatever its sensors?
23. FX CCR. (a) Where do the three steps of the manual go in the checklist? (b) Do we use the manual's own words for them? (c) Is the leak test timer the printed 30 seconds, or 3 minutes like the pressure tests?
24. Symbios "Pre-Dive Checklist" (C, H, A, O, S) (to confirm). REQUIREMENTS.md counts it as one of four Symbios checklists. It asks to check that the unit is fastened to the diver, so the diver is equipped. Is it a checklist to tick in the application, or a pre-entry reminder like the others?
25. Symbios "Recent IP check (~7 bar)". (a) A tick only, or also a value? (b) If a value, which range counts as "about 7"?

**Cells**

26. Solid state sensors. (a) Past 5 years: is it a warning, like a galvanic cell past its age? (b) Is there any millivolt or linearity rule for them, or the age only?
27. "Nearing end of life". (a) How long before the limit should the warning start? (b) Does it apply to the 12 months, the 18 months and the 5 years?
28. Changing cells. (a) Are cells changed one by one in the application, or all at once? (b) When the manufacture date is not known, is the 18 month warning simply skipped?
29. A paper sheet imported for a past date: if the cells were changed since, which cells do its millivolts belong to?

**Behaviour**

30. "Aborted / Do not dive". (a) Can the diver abort at any moment, or only at the end? (b) Is an aborted checklist kept in the history and immutable, like a completed one?
31. One checklist at a time. When a checklist is in progress and the diver wants to start another, must the first be completed or aborted, or can it be thrown away with no trace?
32. Mandatory fields. Does an empty mandatory field block only the completion of the checklist, or also the steps after it?
33. Imperial. (a) What does the setting change: pressures in psi, depths in feet? (b) Are the limits in bar (9.5 ± 0.5 bar, 7.0 to 7.5 bar) converted?
34. Scrubber time. (a) Is it the time used or the time left? (b) Is the field on every checklist, or only where the paper has it? (c) What should the warning on the JJ and FX CCR checklists say?

**Scope**

35. Translations. (a) Are all the pre-configured checklists translated into French, Spanish, German and Polish? (b) Who validates the translated safety text?
36. Rights. Do the rights to ship also cover the text taken from the KISS manual (merged Sidewinder checklist) and from the iQsub manual (three FX CCR steps)?
37. Google Drive backup: in the first version, or after?
38. Can the user edit a pre-configured checklist and its limits, or only the cell-type levels and the checklists he creates?
