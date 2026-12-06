# M4 (units, cells, settings): what exists, what is missing, what is open

I read every file the brief names, plus the plugin's own sources in `~/.pub-cache` (version 23.0.4, the one the research built). No file was written. The paths below are relative to `/home/arnaud/Code/universal-ccr-checklist`. "REQ Lnn" means a line of REQUIREMENTS.md.

`python3 -I tools/gate.py M4` printed: **32 requirements, 32 not proven.** None of them is named by any test yet.

---

## 1. The requirements of M4

The sentences are quoted from REQUIREMENTS.md, not from the coverage table, whose rows paraphrase them ("Arnaud" in place of "I").

CHK-31 and CHK-32 belong to M5 in `docs/step-5/requirements-coverage.md` (lines 200-201). gates.md line 46 still asks M4 for a first proof of them: "the warning dates of a past run".

| ID | Sentence of REQUIREMENTS.md, word for word | What serves it today | What M4 must add | Open question |
|---|---|---|---|---|
| PLAT-21 | L32: "On a unit that I have not validated yet, the application shows a visible notice, for example "Draft, not validated: do not use it for a dive"." | The notice is shown per **model** on the home screen: `_DraftNotice` in `lib/ui/home/home_screen.dart`, driven by `CatalogueModel.showsDraftNotice` (decision D32). Its text is `homeDraftNotice` in `app_en.arb` (= TX8). No test names PLAT-21. | The notice on the screen of a unit. TX8 says "shown on the screen of the unit, on its reminders and on its past checklists" and "not at the top of a checklist of that unit while it runs". A widget test naming PLAT-21 (gates.md L51). | F8 (what a test build shows while the cell types or texts sheet is a draft). |
| PLAT-11 | L37: "**Units:** a setting, Metric or Imperial." | Nothing. | The setting, stored and shown. | none |
| PLAT-30 | L37: "In the first version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet." | Nothing. | A test that Imperial changes no pressure. | R3 (a depth inside a text) |
| PLAT-31 | L37, same sentence. | Nothing. The file format has no metre or foot unit (HANDOFF L150), so nothing shows a depth today. | Only the setting itself. Its effect waits for FORMAT.md and the sheets. | R3; F13 (Sidewinder sheet) |
| CELL-01 | L131: "Every cell has its own identity." | `cells.id` (schema.drift L135-136); `CellRow.id` (local_database.dart L728). | Screens that show cells as individual cells. | none |
| CELL-19 | L132: "Cells are changed one by one: we are not supposed to change all cells at the same time." | `addCell` (L1817) and `setCellRemovalDate` (L1823), each in its own transaction. | A replacement in one transaction. A screen that changes one cell. | none |
| CELL-20 | L133: "A cell does not change position and does not move to another unit, not in the first version (technically possible but highly unlikely)." | `cells_pointed_no_update` (schema L586-593) refuses another `unit_id` only when a value points to the cell. `position` is left open on purpose (comment, schema L551-552). | No screen offers a move. Decide whether position may be corrected (open point E6). | none |
| CELL-02 | L135: "A cell records its manufacture date as well as its installation date." | Columns `cells.manufacture_date` and `installation_date` (L140-154). `NewCell` (L679). | A form for both dates. | R2 |
| CELL-22 | L135: "On my cells the manufacture date is just a year and a month, with no day (for example `2026-08`)." | `manufacture_date` accepts `YYYY-MM` (L142-144). `ManufactureDate` lives in `lib/data/db/manufacture_date.dart`. | Entry of a month without a day. Our date field takes YYYY-MM-DD; whether it allows a day-less month was not checked. | none |
| CELL-24 | L135: "When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user that the cell is missing its manufacture date," | `judgeMissingDates` and `_missingDate` (cell_age.dart L131-167), cause `cellManufactureDateMissing`, rule GR7. | Shown on the home screen and on the unit's screen. | Q4 of the cell types sheet and F14 (b): does a solid state sensor get it? rules.md O2 applies it to every cell. |
| CELL-25 | L135: "and it stays as long as the date is empty." | The same function, evaluated from the dates of the cell. | The home screen re-judges after each change (it reads the database once today). | as CELL-24 |
| CELL-26 | L135: "It is an info (blue)." | GR7 = info in the draft sheet `docs/content/cell-types.md` L202-206. | Shown in the info colour. | as CELL-24 |
| CELL-03 | L136: "A cell does not need to record which device reads it (controller or backup). ... it does not change for the first version." | The schema has no such column. | Nothing to build. A test that proves the absence. | none |
| CELL-04 | L137: "The number of cells is mostly defined by the model: the vast majority of CCR models have 3 O2 cells, but some models like the rEvo *can* have 5." | `model_cell_counts` (L35-39) is seeded from `model.cellsAllowed`. `units.cell_count` has a foreign key to it (L54-56). `ModelRow` carries the counts; `CatalogueModel` does not (HANDOFF L65). | Unit creation offers the numbers the model allows. | none |
| CELL-05a | L137: "The O2ptima CM exists with 3 or 4 cells: we support both, as both exist in the real world." | The same. No O2ptima sheet exists yet (MC). | The same. | none |
| CELL-05b | L137: "The user chooses 3 or 4 cells when creating the unit, and with 4 the checklist shows a fourth millivolt blank." | `NewUnit.cellCount` (L440). `runs.unit_cell_count` is frozen at the start of a run. | The choice at creation. | Whether it can change afterwards: none asks (open point E9). |
| CELL-06 | L138: "Some cells are galvanic, others are solid state sensors. The only CCR model on our list that officially supports solid state sensors is the Halcyon Symbios. Mixing them on a rEvo (2 solid state sensors and 3 galvanic) is an unsupported modification of the rEvo." | `cell_types.technology` (L80); cell types CT1 (galvanic) and CT2 (solid state) on the draft sheet. | Choosing a type per cell. | Which types are offered on which model: none asks (C8). |
| CELL-07b | L139: "They are a configuration option that the user can edit, with 3 limiting factors:" | `editLevel` (L1811). `CurrentCellTypes.asTheyApplyNow()`. No screen, and no way to drop an edit. | The cell-type editor, and dropping an edit. | F14 (a) / Q1 (is the 75% editable?); F8 |
| CELL-11c | L146: "The limit is 12 months from the date of installation by default, and it is a configurable setting." | LV1, "warning when at or above 12 months" (cell-types.md L29-32). `editLevel`. | Editing LV1 in the editor. | none |
| CHK-01a | L165: "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language." | Nothing for the name. | Store the name; runs pre-fill `diver_name` from it (M5). | none |
| CHK-01b | L165 (same) | `addUnit`, `units()`. No screen. | A list of units and unit creation. | none |
| CHK-01c | L165 (same) | Nothing. `units` has no "default" column. | Store the default unit, with the rule "only one unit, so it is the default". | Two or more units with none chosen: none asks (E2). |
| CHK-01d | L165 (same) | `SettingKey.themeMode` is reserved and unused (settings_store.dart). `app.dart` hard-codes `themeMode: ThemeMode.system`. | The setting, wired into `MaterialApp`. uiux R8.5 asks a test for each of the three values. | none |
| CHK-01e | L165 (same) | Nothing. | = PLAT-11 | R3 |
| CHK-01f | L165 (same) | `SettingKey.language` is reserved. `UniversalCcrChecklistApp.locale` follows the device when null (D13). | A choice of language with "the phone's language" as the default; TX9. | U1, U12, Q8, Q17 and Q21 are answered. Two points in Part 3 of questions-for-arnaud.md carry no label and are listed "At the milestone of the settings (M4)" (C11). |
| CHK-17 | L179: "Utility: the user need to have the ability to tell the application that it changed the O2 cells (this sets the change date to now)." | `addCell` and `setCellRemovalDate`, two transactions. | "Change this cell": removal of the old cell and installation of the new one, both dated today, in one transaction. | none |
| CHK-18 | L179: "If no information are available, the user need to be able to input an approximate date for the last change date." | `installation_date` takes a full date only (L149-154). | Entry of a typed past date. | R2 (cells created for a past checklist). An "approximate" mark: none asks (E19). |
| CHK-19 | L179: "We need to display a warning when the galvanic cells are nearing their end of life. The warning is shown on the home screen, during the checklist and as a notification." | `judgeCellAge`; `CellRulesData`, provided in `app.dart`. No screen and no notification. | The home screen and the notification. M5 gives the second proof, during the checklist (gates.md L45). | W1 ("galvanic", while CHK-45 covers all three limits); R4 for a past run |
| CHK-43 | L179: "It starts 1 month before the limit, which seems sufficient to order new cells:" | GR4 = "1 months" in the draft (cell-types.md L180-182). Rule 4 of R7 in rules.md. | A public function that gives the date each time before starts (section 4). | F11 (are the general values validated on the cell types sheet?) |
| CHK-44 | L179: "an info (blue) during that month, then a warning (orange) at the limit." | GR5 = info. LV1, LV2 and LV7 are "warning ... at or above" (rules.md O13, settled). | The colours on the home screen. | U5 (the palette) |
| CHK-45 | L179: "It applies to the three age limits (installation, manufacture, solid state)." | LV1 (CT1, installation), LV2 (CT1, manufacture), LV7 (CT2, installation, 5 years). LV8 (CT2, manufacture) is `? (Q2)`: "not judged". | All three on the home screen and in notifications. | F14 (b) / Q2 |
| CHK-46 | L179: "The notification is sent once per cell and per limit, when the month before the limit starts." | Nothing: no plugin, and no record that a notification was sent. | The scheduling and the "once" memory (section 5). | none (the behaviours are listed in E12) |
| CHK-31 | L170: "A checklist dated in the past: its millivolts belong to the cells that were installed at that date." | Nothing finds the cell installed at a date. `RunCloser` judges at the date of the run (database.md L140). | M4's gate: "the warning dates of a past run". | **R4** (does a past checklist show an age warning?); **R2**. A gate test written now records today's behaviour (judged at the run's date) before R4 is answered. |
| CHK-32 | L170: "If no cell is recorded for that date, the value is recorded and the cells are created on demand (obviously the unit had cells at that time)." | Nothing creates cells on demand. `NewCell` has no removal date (L679-712), so a cell that is already removed takes two writes. | Mostly M5. | **R2** |

The cell-age rows that M3 proved (CELL-10, CELL-11a, CELL-12, CELL-23, CELL-27, CELL-33) need nothing new in M4. Only their display does.

---

## 2. The schema (version 1 is closed; any change is version 2)

### 2.1 What M4 must store, and whether version 1 holds it

| What | Verdict | Columns, or what is missing |
|---|---|---|
| The diver's name | **Needs version 2** to live in the database | There is no settings table: schema.drift defines 13 tables and one view, none of them for settings. The alternative is `shared_preferences`, behind `SettingsStore`. |
| The default unit | **Needs version 2** to live in the database | `units` (L50-57) has no default column and there is no settings table. In `shared_preferences` it would be a unit id with no foreign key behind it. |
| Theme, measurement system, language | **Needs version 2** to live in the database | As above. `SettingKey.themeMode` and `SettingKey.language` are reserved in `shared_preferences`. |
| What the end of a timer does | Not M4 | FIELD-43 ("The behaviour at the end of a timer can be modified in the settings.") belongs to M6 in requirements-coverage.md L210. |
| A unit: name, model, number of cells, hardware options | **Version 1 holds it** | `units.name` (L53, never empty), `model_id` (L52), `cell_count` (L54, foreign key to `model_cell_counts` at L56); `unit_hardware_options` (L60-67, options of the unit's own model only). |
| A cell: type, position | **Version 1 holds it** | `cells.cell_type_id` (L138), `position` (L139). Trigger `cells_position_on_insert` and `_on_update` (L352-362): the position is at most the unit's number of cells. |
| Manufacture date, with or without a day | **Version 1 holds it** | `manufacture_date`, `YYYY-MM` or `YYYY-MM-DD`, may be NULL (L140-148). |
| Installation date, possibly empty | **Version 1 holds it** | `installation_date` may be NULL (L149-154). |
| Installation date marked "approximate" | **Version 1 cannot** | The column takes a full `YYYY-MM-DD` only, and nothing marks a date as approximate. A flag, or a date that is only a month, would be version 2. |
| Removal date | **Version 1 holds it** | `removal_date` (L155-160), with CHECK `removal_date >= installation_date` (L161). |
| An edit of a level by the user | **Version 1 holds it** for a bound or a tolerance | `cell_type_levels` limit columns plus `edited` (L97-130). CHECK L129: `edited = 0 OR form IN ('bound','tolerance')`. |
| An edit of the 75% (LV9, form `part`, key WP4) | **Version 1 cannot** | CHECK L129 refuses `edited = 1` on a part. `editLevel` refuses "a level whose limit is that of a part of a worksheet definition" (local_database.dart L1802-1803). If F14 (a) says "editable", that is version 2 or a change of the format. |
| Dropping an edit | **Version 1 holds it**; no method exists | Write the shipped limit back and set `edited = 0`. The shipped limit is in `ShippedContent`, in memory; the seeding writes the shipped values over every level that is not edited, at every start (seeding.md, "The rules of the seeding"). |
| An edit made where a later version no longer ships the level | Open | HANDOFF L63: "the row of an edited level stays at the old place: a way to edit at the new place may need schema version 2". |
| Replacing the cell at a position in one transaction | The data fits version 1; **the rule "one installed cell per position" is held by nothing** | There is no unique partial index on `(unit_id, position) WHERE removal_date IS NULL`, and no trigger. Only "position ≤ number of cells" is held (L352-362). Options: hold it in the layer's transaction (code only, other connections not covered), or add the index (version 2, and a file that already holds two installed cells at one position would make that migration fail). |
| Correcting a unit or a cell after creation | **Version 1 holds it**; no methods | Open on purpose (database.md L168): `units.name`; `cell_count`, not below a position one of its cells holds (L367-378); options; `cells` dates, `cell_type_id`, `position`. Refused: a unit whose runs exist cannot change model (L567-572); a cell that values point to cannot change unit (L586-593). Runs keep their own copies: `unit_cell_count`, `unit_hardware_options_json`, and in `answer_values` the cell's position, type key and technology. The name of a unit and the dates of a cell are not frozen (database.md decision 17). |
| Removing a unit | Partly | `units_pointed_no_delete` (L555-559) refuses once a run points to the unit. `units` has no retired or hidden column, so hiding a unit that has runs is version 2. |
| "Sent once per cell and per limit" | **Version 1 cannot remember it** | No table. Options: a version 2 table, for example (cell id, level key, date of the time before, scheduled or shown); or a deterministic notification id plus scheduling only in the future, which needs no memory but leaves the cases of open point E12 undecided. `SettingsStore` says it holds "Only the shell's own choices ..., never a checklist, a run or a value of the domain" (settings_store.dart, header). |

What version 2 costs (database.md, "Adding a schema version", steps 1 to 5):

- `schemaVersion`, the kept schema `drift_schema_v2.json`, and a new fingerprint (two when the migrated SQL differs from the created SQL).
- `schema_versions.g.dart`, plus a new command in `tools/check.sh`.
- A migration step, then `recreateTriggersAndViews` when a trigger changes (for example, letting the number-of-cells trigger count installed cells only).
- A migration test that starts from `test/data/db/kept/closed_runs_v1.sqlite`.
- A new kept file `closed_runs_v2.sqlite`.

A new table, or an index on `cells`, rebuilds no run table.

### 2.2 Methods of `LocalDatabase` today (lib/data/db/local_database.dart)

| Area | Methods (line) |
|---|---|
| Models | `addModel` (1741), `model` (1744), `models` (1747). `ModelRow` carries the cell counts and options. |
| Units | `addUnit` (1755), `unit` (1758), `units` (1761); `runsOf(unitId)` (1869) |
| Cell types and levels | `addCellType` (1769), `cellTypes` (1779), `levelsOf` (1783), `levels` (1787), `currentLevels` (1796), `editLevel` (1811), `writeShippedContent` (2002) |
| Cells | `addCell` (1817), `setCellRemovalDate` (1823), `cellsOf(unitId)` (1826, by position then oldest first; removed cells included) |
| Settings | none. `SettingsRepository` (lib/data/settings) has only `disclaimerDoNotShowForVersion` and `setDisclaimerDoNotShowForVersion`. |

### 2.3 Methods M4 needs that are missing

The names are mine.

- `updateUnit` (name, number of cells, options), or one method each.
- `deleteUnit`, or a hidden/retired mark if E3 allows one. A retired mark is version 2.
- `cell(id)`.
- `updateCell` (manufacture date, installation date, type, position), and a way to clear a wrong removal date (`setCellRemovalDate` takes a non-null date).
- `replaceCell(unitId, position, NewCell, date)`: one transaction, refusing a second installed cell at the position.
- `addCell` with an optional removal date, for cells created for a past checklist (M5, R2).
- `resetLevel(levelId)`, or a `dropEdit` that is given the shipped limit.
- `cellsInstalledAt(unitId, date)`, for the warning dates of a past run (gate) and M5.
- A change signal or streams. The interface has no `Stream`; HANDOFF L65 says "The home screen reads the database once: it must listen to it."
- Settings reads and writes, if E1 chooses the database.

Every new method also changes:

- the pinned list of interface methods in `test/data/immutability_test.dart` (around L890-902);
- `drift_local_database.dart`;
- the error mapping, as `ConstraintKind`.

---

## 3. The settings today

**Where the code is** (`lib/data/settings`):

- `SettingsStore`, an interface, with `InMemorySettingsStore` for tests.
- `SharedPreferencesSettingsStore`: the only code that touches `shared_preferences`.
- `SettingsRepository`: typed methods, a timeout of 5 s (`defaultSettingsReadTimeLimit`, an engineering default), and every failure read as "show the disclaimer".

**What is stored.** `SettingKey`, each under a storage name that must never change:

| Key | Storage name | Use |
|---|---|---|
| `legacyDisclaimerDoNotShowAgain` | `disclaimer.doNotShowAgain` | Never read; kept so the name is never given again. |
| `disclaimerDoNotShowForVersion` | `disclaimer.doNotShowForVersion` | Used. Decision D10: the version of the disclaimer text is remembered. |
| `themeMode` | `appearance.themeMode` | Reserved for M4; nothing reads it. |
| `language` | `appearance.language` | Reserved for M4; nothing reads it. |

**Decisions:**

- D6: "Until the database of milestone M2, the few settings of the shell are kept with the `shared_preferences` plugin, behind an interface of ours."
- D30, last sentence: "The settings stay in `shared_preferences` until milestone M4 (decision D6)." So M4 decides where they go.

**What moving them would cost (facts):**

- **The disclaimer.** It never waits for the database. D9, and `app.dart`: the `DisclaimerViewModel` reads `SettingsRepository`; the `HomeViewModel` opens the database beside it. Moving "do not show anymore" into the database would:
  - make the disclaimer wait for a background opening that can fail (the failure screen);
  - need version 2;
  - need a one-time copy of `disclaimer.doNotShowForVersion` out of `shared_preferences`, keeping the key name reserved.
- **Theme and language** are needed by `MaterialApp` at the first frame (`app.dart`: `themeMode`, `locale`). If they live in the database, the first frame must wait or use defaults, then change.
- **Diver's name and default unit**:
  - In `shared_preferences` they are outside the database file, so outside the export and import of M11 (an SQLite copy, plan "Export").
  - The default unit would then be an id that nothing ties to `units`: it can point to a deleted unit.
  - In the database they need version 2.
- **The TX9 toast.** Its "once dismissed, never comes back" (Arnaud, Q21 a: "yes") needs one more stored flag, wherever settings go.

---

## 4. The rules that M4 calls

**What exists** (rules.md 2.6 and 2.9; lib/rules/cell_age.dart):

- `judgeCellAge(cell, typeKey, cellTypes, date, {hardwareOptions})` (L32-123). It returns the age warnings of one cell at one date:
  - `cellAgeNearing` at level GR5, `cellAge` at the level of the level itself;
  - the missing-date warnings (GR7, GR12) from `judgeMissingDates` (L131);
  - the "not judged" entries.
  - At most one warning per age quantity. Decision D37 applies to levels left open in part.
- `runCellOf(db.CellRow)` (lib/data/repositories/run_closer.dart L199): the one mapping from a cell row to the cell of the rules.
- `CellRulesData.currentCellTypes()` (lib/startup/application_data.dart): an interface, provided in `app.dart` when the data gives it.
- `CurrentCellTypes.asTheyApplyNow()` (lib/data/repositories/current_cell_types.dart): the cell types file a run started now would freeze, with the user's edits. It is built by the same `frozenCopiesOf`.
- The call rules.md 2.9 prescribes: `judgeCellAge(runCellOf(cell), typeKey, file, today)`, where `typeKey` comes from `cellTypes()` by `cellTypeId`.

**What is missing for CHK-46.** The two dates exist only as **local variables inside `_judgeLevel`**: `limitDate = addCount(startDate, count)` (L320) and `nearingStart = addCount(limitDate, -ahead)` (L357). They are not functions, and nothing public gives them.

M4 needs a pure function (no clock, no numeric literal: the gate 2 lint) that returns, for each cell and each age level that applies to it, its limit date and the start of its time before. Where that is impossible it must say why, with **no default**. Each reason maps to existing code:

- The number or unit is open: the question (`WaitsFor`).
- The count is not whole: `notWholeCalendarCount`.
- GR4 is unusable: `readCountRule(cellTypes, nearingTimeRule)` (L349), with its reason.
- A manufacture date without a day while GR6 is unusable (L209-215).
- The date is missing: no date at all.
- The side is low: no time before (rule 4: "Only for a bound high").
- The hardware, the cell type or the level is open: decision D37.
- LV8 today: undecided, `? (Q2)`, so no date.

Dates on a day that does not exist fall on the last day of the month (D35, decision E). The edge: the time before starts "on or after `limit date minus GR4`" (R7, rule 4), and the limit day raises when `numberRaises` is set.

**Leftovers that the gate review of M3 left for the first M4 task touching lib/rules** (HANDOFF L90-96):

- `lib/rules/events.dart`, about L187-192: a short check whose rule can be read and is critical records nothing when the other short role cannot be read. Record the top level with "not judged" beside it, and add a row.
- An entry "may be higher" is given where no answer of an open unit can raise.
- `test/rules/data_drives_warning_test.dart`: the probe of GR1 and GR2 stops at `resolveDuration`.
- `test/rules/shipped_levels_test.dart` L585 names LIN-18 beside the sentence of LIN-07.
- rules.md 2.9 must be corrected: it names `judgeCellAge` for the notifications, omits the hardware options in its call, does not say how the home screen shows a plain "not judged" (every solid state cell with a manufacture date gives "not judged LV8, Q2" every day), and does not say that the info for a solid state sensor's missing manufacture date follows O2 while Q4 is open.

**Kept from M2 for M4** (HANDOFF L61-65):

- No method to correct a cell or a unit, none to replace a cell in one transaction, none to drop an edit.
- Which rule holds the copies of the cells of one run together.
- A corrected installation date versus a past record.
- The smallest number of cells a unit may go down to.
- D23.
- The home screen must listen to the database.
- The catalogue carries no hardware options and no numbers of cells.

---

## 5. Notifications

**What the research and the plan say.** build-test.md 3.4 and Recommendation 3; plan, "Technical choices", row "Cell reminders":

- `flutter_local_notifications` 23.0.4, inexact (`inexactAllowWhileIdle`).
- Scheduled again at every start, at every change of a cell or a limit, and after a reboot through the plugin's boot receiver. No background service; no `workmanager`.
- Scheduling uses `zonedSchedule` with `timezone` 0.11.2; the README names `flutter_timezone` 5.1.1 for the device's time zone (research 3.4).
- The permission is asked in context, never at first launch (uiux R6.12). The application must be fully usable without it (R6.13).

**Files that change:**

| File | Change | Source |
|---|---|---|
| `pubspec.yaml`, `pubspec.lock` | `flutter_local_notifications`, `timezone`, `flutter_timezone` | research 3.4 |
| `android/app/src/main/AndroidManifest.xml` | `<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>`. Inside `<application>`: `ScheduledNotificationReceiver` and `ScheduledNotificationBootReceiver`, both `exported="false"`. The boot receiver's intent filter: `BOOT_COMPLETED`, `MY_PACKAGE_REPLACED`, `QUICKBOOT_POWERON`, `com.htc.intent.action.QUICKBOOT_POWERON`. | plugin README L388-402, in `~/.pub-cache/hosted/pub.dev/flutter_local_notifications-23.0.4` |
| What the plugin adds by itself | `VIBRATE` and `POST_NOTIFICATIONS` | the plugin's `android/src/main/AndroidManifest.xml` |
| `android/app/build.gradle.kts` | **Desugaring, absent today:** `isCoreLibraryDesugaringEnabled = true` and `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")`. `compileSdk = 37` is already there (L9) and is checked by `tools/check.sh` L44. | README L217-276; research 3.4, build B |

**Not needed** (research 3.2):

- `SCHEDULE_EXACT_ALARM` and `USE_EXACT_ALARM`.
- `workmanager`, which adds `ACCESS_NETWORK_STATE` among others (research 3.5).

**Not known from the files:**

- What permissions `flutter_timezone` adds.
- Which plugin brings `androidx.core` 1.19.0 (research 3.4: "not separated").
- Whether these plugins support iOS (plan L71: "Every plugin must support iOS"). Not checked for `flutter_timezone`.
- Whether they import `package:flutter/material.dart` (uiux "Not found", L1440; rule R8.2).

**The check of D33 (PLAT-07).** `tools/check.sh` L55 greps only `android.permission.INTERNET`, and only in the source manifest. With the permissions above it **still passes**. That line proves nothing about the merged release manifest: as D33 says, the device run of the gate must dump `aapt2 dump permissions` of an M4 release build again, as `docs/step-7/m2-release-package.txt` did for M2.

**Linux.** `tools/check.sh` L152 runs `flutter test integration_test -d linux` on **every** file of `integration_test/`. So the planned `integration_test/cell_notification_test.dart` would also run on Linux, where the research never called these plugins (research, "Not found", last line). `tools/test_report.py` refuses a skipped test whose name is not in `tools/skipped-tests-allowed.txt` (HANDOFF L206). The plugin must sit behind an interface of ours (plan L71), with a fake for unit, widget and Linux tests. Coverage fails on a `lib/` file that no test loads; only the main session edits `tools/coverage-exclusions.txt`.

**The device gate: "pending after a restart of the device".**

- A `flutter test` process cannot run through a reboot (my opinion). The test is then two phases, driven by the `device-tester`: start, assert, `adb reboot`, assert.
- **`pendingNotificationRequests()` does not prove that the alarm is armed again after the reboot.** On Android it reads the plugin's own SharedPreferences list (`FlutterLocalNotificationsPlugin.java` L1775-1789, through `loadScheduledNotifications`, L595-606), not the system's alarms. The boot receiver calls `rescheduleNotifications` (`ScheduledNotificationBootReceiver.java`).
- The second phase must also not be satisfied by the application scheduling again at its own start. It must read the system's alarm state before the application is launched. My unverified opinion: `adb shell dumpsys alarm`, filtered on the package.
- Research 3.3: "this only works if the app has already been launched by the user at least once".
- Whether a Genymotion Cloud instance survives `adb reboot` and reconnects through `gmsaas instances adbconnect` is in no file. Probe it first.

---

## 6. The screens

**What exists:**

- `lib/navigation/app_navigation.dart`: `AppRoutes.home = '/'` only. `AppNavigation.screens` maps names to builders, and the application always starts on home. To add a screen: a name in `AppRoutes` and a builder in `AppNavigation.screens` (file comment, L5-7; HANDOFF L194).
- `lib/ui/home/home_screen.dart` and `home_view_model.dart`: the shipped models, read once, each with its draft notice and its lists. Touching a list does nothing.
- `lib/ui/home/data_failure_view.dart`.
- `lib/ui/disclaimer/*`: the disclaimer sits above the navigator (`MaterialApp.builder`, D9).
- Providers in `lib/app.dart`: `AppLog`, `SettingsRepository`, `DisclaimerViewModel`, `ApplicationData`, `CellRulesData`, `HomeViewModel`.

**Tests** (test/navigation/app_navigation_test.dart, test/ui/screens_test.dart):

- The navigation test asserts "the home screen is the only screen of the shell" (L12), so it changes with the first new screen.
- `screens_test.dart` runs every screen in the four themes and at 200% text. Its `_screens` map must grow.

**Texts:**

- `lib/l10n/app_{en,fr,es,de,pl}.arb`. `tools/check.sh` L109-120 fails when a key is missing in any of the five languages.
- All 15 keys today are marked "Draft, not validated by Arnaud" in their `@description`.
- `test/l10n/translation_drafts_test.dart` checks French typography and the "to be reviewed by independent agents" note in German, Spanish and Polish.

**Screens M4 needs** (my list):

| Screen | Requirements |
|---|---|
| Home, reworked: the units, the cell age warnings, listening to the database, the TX9 toast in Spanish, German and Polish | CHK-01b, CHK-19, CHK-43 to CHK-45, CELL-24 to CELL-26, CELL-33 (display); TX9 (Q8, Q21) |
| Settings: name, default unit, theme, Metric/Imperial, language with the TX9 line, a notification section (uiux R6.14) | CHK-01a, CHK-01c to CHK-01f, PLAT-11, PLAT-30, PLAT-31 |
| Create a unit: model, name, number of cells, hardware options (their names read from the model body, seeding.md) | CHK-01b, CELL-04, CELL-05a, CELL-05b, FIELD-08 |
| A unit: its cells by position, warnings per cell, the draft notice (TX8), editing the unit | PLAT-21, CELL-01, CELL-20 |
| A cell, new or corrected: type, manufacture date with or without a day, installation date | CELL-02, CELL-06, CELL-22, CHK-18 |
| Change a cell (one transaction, today's date) | CHK-17, CELL-19 |
| The cell-type editor, and dropping an edit | CELL-07b, CELL-11c |
| An explanation before the notification permission; the target of a notification tap (uiux R6.12, R6.16) | CHK-19, CHK-46 |

**Texts a diver reads that are on no content sheet.** `docs/content/app-texts.md` has TX1 to TX19. Only TX8 (draft notice) and TX9 (translation notice) concern M4. F7: Arnaud validates every text ("Answer a, give them to me and I'll validate them"). Missing:

- **Every settings label:** the name, the default unit, dark/light/system, Metric/Imperial, the language choices including "the phone's language".
- **Unit and cell screens:** model, name, number of cells, hardware options heading, position, cell type, manufacture date and "no day", installation date, removal date, "change this cell", "approximate", empty states, refusals (a second installed cell, a number of cells below an existing position, a unit with runs that cannot be deleted).
- **The cell-type editor:** its labels; "edited by you"; "back to the shipped value"; what an undecided level (LV8, Q2) shows.
- **The warnings:** the time before (`cellAgeNearing`), the limit reached (`cellAge`), the missing manufacture date (`cellManufactureDateMissing`), the missing installation date (`cellInstallationDateMissing`; HANDOFF L104 already lists it), "at least this level", and "not judged" with its question.
- **Notifications:** title and body, the channel name and description in five languages (uiux R6.15), the explanation before the permission, a notice that notifications are refused.

---

## 7. Shared files (one owner at a time: plan, "How step 7 is run")

| Shared file | Parts of M4 that change it |
|---|---|
| `pubspec.yaml`, `pubspec.lock` | Notifications (3 packages). Anything else a screen needs. |
| `android/app/src/main/AndroidManifest.xml`, `android/app/build.gradle.kts` (dependency files in effect) | Notifications: permission, receivers, desugaring. The manifest and Gradle lines are also pinned by `tools/check.sh` L40-55. |
| `lib/l10n/app_*.arb` (five) | Every screen; notification texts; channel names. |
| Database schema: `lib/data/db/schema.drift`, `app_database.dart`, `drift_schemas/`, `test/data/db/kept/` | Only if version 2 (settings, one-cell-per-position index, notification memory, unit retired mark, approximate flag, editable 75%). |
| Database interface: `local_database.dart`, `drift_local_database.dart`, and the pinned list in `test/data/immutability_test.dart` | Every new method of section 2.3. Not in the plan's list, but in fact one owner. |
| `lib/navigation/app_navigation.dart`, plus `test/navigation/app_navigation_test.dart` and `test/ui/screens_test.dart` | Every new screen. |
| `lib/app.dart` (providers, `themeMode`, `locale`) | Settings wiring; new view models. Not in the plan's list; my opinion: treat it as shared. |
| `tools/check.sh` | Version 2 (the `schema steps` command); a changed manifest or Gradle check; integration tests that skip Linux, if chosen. |
| `tools/coverage-exclusions.txt`, `tools/skipped-tests-allowed.txt` (main session only) | The Android notification adapter, if it cannot be covered. A device-only test. |
| `docs/content/app-texts.md` (and `cell-types.md` if a level changes) | The texts of section 6. |
| `docs/step-7/rules.md` | Its 2.9 corrections and the new date function, with its table (`test/rules/table_sync_test.dart` ties them). |
| `docs/step-7/gates.md` | Renamed or split test files (its last line). |

---

## 8. Open points

### 8.1 Engineering or presentation (the main session decides, D20)

| # | Point | The sentence or code that makes it unavoidable |
|---|---|---|
| E1 | Where the five settings live: `shared_preferences`, or a version 2 table. | D30: "The settings stay in `shared_preferences` until milestone M4". Section 3 lists the costs. |
| E2 | The default unit when two or more units exist and none was chosen, and when the default unit is removed. | REQ L165: "default one (if only one unit is owned it is the default one)". |
| E3 | Whether a unit can be removed or hidden. | Trigger L555-559 refuses a delete once a run points to the unit; there is no retired column. |
| E4 | One installed cell per position: held by the layer only (version 1), or by a partial unique index (version 2). | Nothing holds it today (section 2.1). |
| E5 | The dates written by "change this cell": removal of the old cell equals installation of the new one, both today? | REQ L179: "this sets the change date to now". The CHECK at L161 refuses a removal before the installation. |
| E6 | Correction versus move: may position, type or dates be corrected after values point to the cell? | CELL-20 against the schema, which leaves `position` open (L551-552) and decision 17 of database.md ("corrections a diver must be able to make in milestone M4"). |
| E7 | **Which rule holds the copies of the cells of one run together**: the copy taken at the first write of a value, or every copy taken again at the closing. | database.md L108: "This layer does not decide it". `saveValue` writes the copies at each write, so after a correction two values of one run can disagree. |
| E8 | **D23: what an edit of a level does to a run in progress.** | D23: "What an edit of a level does to a run in progress is decided with the screens (M4, M5)". `runs.cell_types_json` has no trigger while the run is in progress (schema L448-450); default P26 keeps the checklist version for a run in progress, by analogy. |
| E9 | **The smallest number of cells**, and whether it can change after creation. | Trigger L367-378 compares with `max(position)` of **all** cells, removed ones included: an O2ptima unit that ever had a fourth cell can never go back to 3. The foreign key L56 limits it to the model's numbers. CELL-05b says "when creating the unit". |
| E10 | **A corrected installation date and a past record.** A correction can leave a past record's millivolts on a cell installed after the run's date. Refuse such a correction, warn, or allow it. | HANDOFF L64. database.md decision 17: the dates are not frozen, "a past record shows them as corrected". `RunCloser` uses the cells' dates as they are now. |
| E11 | How the home screen shows "not judged" (LV8, Q2 every day for a solid state cell with a manufacture date) and "at least" rows. | rules.md 2.9 and 2.4.4: "M4 shows ... as "at least" its level, never as a decided level". |
| E12 | **Notification behaviour.** (a) Where "sent once" is remembered: version 1 has nowhere. (b) A time before that has already started when the cell is entered, or when the application was not opened: send now or never? (c) After a correction of dates or an edit of a level, is the notification for the same cell and limit sent again? (d) The time of day and the time zone. (e) The language of a text scheduled before the language changes. (f) Channel importance and sound (uiux R6.15; U24/Q6.4 of uiux.md, never put on questions-for-arnaud.md). (g) When the permission is asked (R6.12). (h) Cancelled when the cell is changed; what a tap opens (R6.16, with the disclaimer above, D9). (i) A level that is open in part, or whose start is unknown. | CHK-46: "sent once per cell and per limit, when the month before the limit starts". |
| E13 | The language setting: its options, and a change at runtime. | U1 (Arnaud): "The application does follow the language of the phone." Q8: "A warning when the user select the language. If we use its phone language, a dismissible toast ...". So a selection exists, with the phone's language as the default. The rest is presentation, except C11. |
| E14 | The theme setting: three values driving `themeMode`; high contrast stays with the phone. | uiux R8.5; default P14 ("the theme follows the phone by default"). |
| E15 | What Metric/Imperial can show in M4, when no depth field or unit exists. | HANDOFF L150: "the list of units of FORMAT.md has no metre, foot, kg or lb". |
| E16 | **The scope of the cell-type editor.** Number only, or also level and side (`editLevel` takes a whole `BoundLevel`)? **May the user fill an undecided level (LV8, Q2)?** `editLevel` accepts it, and seeding.md L71 applies an edit while the shipped limit is "a bound, a tolerance or undecided". The user would then decide what Arnaud has not. Editing general rules (GR4, GR6) is not offered by anything today. | CELL-07b, CELL-11c; local_database.dart L1798-1811. |
| E17 | Dropping an edit: a new method (version 1 suffices). An edit stranded at an old place after an upgrade (HANDOFF L63). | |
| E18 | Whether a past or approximate installation date is marked as approximate, and whether a date with only a month is allowed. If the answer should change a warning, it becomes content. | CHK-18; schema L149-154 (full date only). |
| E19 | The home screen listens: a stream or change signal added to the interface. | HANDOFF L65. |
| E20 | The device test of the reboot (section 5); the Linux run of `integration_test/`. | gates.md L27; check.sh L152. |
| E21 | Unknowns to check before choosing packages: iOS support and material import of `flutter_timezone` and the plugin; the permissions they add. | plan L71; uiux R8.2 and "Not found" L1440. |

### 8.2 Diving content (only Arnaud can answer)

| # | Point | Label that asks it | What the files give today |
|---|---|---|---|
| C1 | **The installation date of a cell created for a past checklist.** | **R2** (open) | The column may be NULL; GR12 then gives an info (CELL-33, D39 (4)). HANDOFF L126: "nothing fills it. Do not ask him now." |
| C2 | **The age of a cell in a checklist dated in the past.** | **R4** (open) | The code judges at the run's date (`RunCloser`; database.md L140: "a run dated in the past judged at its own date"). The gate test "for a run in the past" would record that reading as the expected result. Flag it in the test. |
| C3 | **Is the 75% one value, or a level the user edits?** | **F14 (a)**, Q1 of the cell types sheet | LV9 is form `part` (WP4); the schema (L129) and `editLevel` (L1802) refuse an edit. Today it is one value. "Editable" means version 2 or a format change. |
| C4 | Does a solid state sensor have an age from manufacture (LV8)? Does it get the info for a missing manufacture date? | **F14 (b)** / Q2; **Q4** of the cell types sheet | LV8 `? (Q2)` is "not judged", so no notification date. GR7 applies to every cell (rules.md O2, the reading that warns more). This decides whether a solid state cell has one or two limits under CHK-45. |
| C5 | "galvanic" in CHK-19, while the warning covers all three limits. | **W1** | The code follows L179 (three limits). |
| C6 | A depth inside a text under Imperial. | **R3**; F13 (Sidewinder) | Not reachable in M4. |
| C7 | Which cell a checklist dated on the day of a cell change belongs to (the change day itself). | **none asks** | CHK-31 says "installed at that date"; the boundary is not said. |
| C8 | Whether a solid state type may be chosen on models other than the Symbios, and whether the application warns about it. | **none asks** | CELL-06 states facts only. HANDOFF L106: "A solid state sensor on a Sidewinder has no millivolt protection in the draft". |
| C9 | What a test build shows while the cell types sheet (levels, GR4 = 1 month, GR5) is a draft. | **F8**; F11 (the general values validated on that sheet) | Draft notice per D32, unless all three sheets are sealed. |
| C10 | The palette of the three warning colours on the home screen. | **U5**, **U6** | 4 skipped theme tests wait for them (HANDOFF L193). |
| C11 | The TX9 toast after the phone's language changes; whether the application changes language at once when the phone's language changes. | Part 3 of questions-for-arnaud.md, **no label**, "At the milestone of the settings (M4)" | Q21 a: "a) yes" (a dismissed toast never comes back). These two are about presentation; D20 would let the main session decide them, but the file assigns them to Arnaud. |
| C12 | The word for "rebreather" in French, Spanish, German and Polish (settings and unit texts). | **U8** | The drafts use "recycleur" in French and "rebreather" elsewhere. |

**On the points the brief named:**

- **D23:** undecided; open point E8.
- **Which rule holds the copies of the cells of one run together:** database.md L108 leaves it open; open point E7.
- **A corrected installation date and a past record:** undecided (E10). Decision 17 says the dates are not frozen.
- **The smallest number of cells:** trigger L367-378, removed cells included (E9).
- **The "language" setting against "The application follows the language of the phone.":** reconciled by U1 and Q8/Q17/Q21 (a selection with the phone as the default); C11 is left.
- **F14:** open; today the 75% is one value that cannot be edited.
- **R4:** open; the code judges at the run's date.
- **R2:** open; the column may stay NULL, with an info warning.

---

## 9. My opinion: an order of work in waves

1. **Wave 0, main session:** decide E1, E4, E12 (a, b, c), E7, E8, E9 and E16. Together they say whether M4 makes a schema version 2, which should be done once. Record them in decisions.md.
2. **Wave 1, in parallel, files kept apart:**
   - (A) The data layer: new methods, streams, version 2 if chosen. It owns `lib/data/db` and `immutability_test.dart`.
   - (B) `lib/rules`: the public date function with its table, the M3 leftovers, rules.md 2.9. It owns `lib/rules`, `test/rules` and rules.md.
   - (C) The notification spike: the packages, the manifest, Gradle, the adapter behind an interface of ours with a fake, and a device probe of reboot plus `dumpsys alarm`. It owns `pubspec.*` and `android/`.
3. **Wave 2:** settings, with `app.dart` theme and locale wiring and `lib/data/settings`. It can start in wave 1 if it does not touch the `.arb` files.
4. **Wave 3, the screens:** one implementer owns the navigation and the five `.arb` files, or two implementers split by folder with the main session merging the `.arb` files. Settings, units and cells, change a cell, the cell-type editor, the home screen with warnings.
5. **Wave 4:** wire the scheduler (rules + layer + adapter). Then `test/cells/warning_dates_test.dart` (today, and a past run flagged with R4 and R2), `integration_test/cell_notification_test.dart` in two phases, and an aapt2 permissions dump.
6. **Reviews:** two reviewers with different lenses (data and rules; screens and notifications), and one domain-checker on the warning dates and texts.

### Critical files for implementation
- /home/arnaud/Code/universal-ccr-checklist/lib/data/db/local_database.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/data/db/schema.drift
- /home/arnaud/Code/universal-ccr-checklist/lib/rules/cell_age.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/data/settings/settings_store.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/app.dart
