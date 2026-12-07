# Step 7: the shipped content in the database, and the data at start

Milestone M2, second wave, part b. Written by its implementer on 2026-12-06. How the files that the application ships become rows of the database at every start (the seeding), what a run freezes so that it can be read from its own row, how the application opens its data at start, and what the home screen reads. The database itself is [database.md](database.md); the file format is [checklist-format.md](checklist-format.md).

Nothing here is a domain value (gate 2 of the plan): the seeding copies what the shipped files say and holds no number, level or text of a sheet. The tests use the invented files of `test/data/format/fixtures.dart`.

## Where things are

| Path | What |
|---|---|
| `lib/data/seeding/shipped_content.dart` | `ShippedFileSource`, `decodeShippedFiles`: the shipped files decoded with the strict decoder, as shipped, or a `ShippedFilesException` that names the file and its first errors |
| `lib/data/seeding/asset_shipped_files.dart` | `AssetShippedFiles`: the files of `assets/checklists/`, listed by the asset manifest, read from the assets |
| `lib/data/seeding/seeding.dart` | `shippedRowsOf`: what each key of the files becomes in the database; `seedShippedContent` |
| `lib/data/seeding/frozen_copies.dart` | `appliedLevels` and `editApplies`: the levels as they apply now; `frozenCopiesOf`: the copies a run takes when it starts, decoded before they are given; `decodeFrozenRun`: a run read back from its own row, by the reader of the format version of its copies |
| `lib/data/repositories/run_starter.dart` | `RunStarter`: the one way the application starts a run |
| `lib/data/db/drift_local_database.dart` | `writeShippedContent`: the one transaction that writes the rows over what the database holds |
| `lib/data/repositories/catalogue_repository.dart` | `CatalogueRepository`: what the home screen lists, and what the screen that creates a unit needs |
| `lib/data/repositories/level_editor.dart` | `LevelEditor`: the number of a level edited, an edited level put back to its shipped value (milestone M4, decision D40 (i)) |
| `lib/startup/database_location.dart` | `DatabaseLocation`: the folders of the database, an interface of ours over path_provider |
| `lib/startup/application_data.dart` | `DatabaseApplicationData`: the data opened at start |
| `lib/ui/home/` | the home screen, its view model, the failure screen |

## What is read from the assets at every start, and never stored as such

At every start the application reads every `*.json` file of `assets/checklists/` (the asset manifest lists them; `tools/check.sh` writes them from the content sheets, decision D27), and decodes them as shipped: the cell types file (`cell-types.json`), the application texts file (`app-texts.json`), what the first names in the second (`checkCellTypesReferences`), and every other file as a model file through the one entry point (`decodeModelFileText(..., origin: shipped, cellTypes:, appTexts:)`). All of them are decoded **before** the database is touched: a file that the decoder refuses stops the start with a `ShippedFilesException` that names the file and keeps its first five errors, and nothing is written.

Read at every start, held in memory (`ShippedContent`), and **not stored** in a table of their own: the cell types file as a whole (the names of the cell types, the worksheet definitions and their parts, the general rules, the sources and questions of each level), the application texts file, and the model files as decoded objects. The database holds what it needs to list, to edit and to point to (below), and each run freezes the whole files it was run with ("What a run freezes"). The plan, "Data model": "The shipped checklists and the shipped cell-type levels always come from the installed application".

## Each key of each file, and what it becomes

The rows are written by `writeShippedContent`, in one transaction, over what the database holds of shipped content (next section).

| File | Key | In the database |
|---|---|---|
| model file | the file as a whole | its text, exactly as shipped, is the `body_json` of **each** of its lists (see "The body of a definition") |
| model file | `model.id` | `models.model_key`, origin `shipped` |
| model file | `model.name` | `models.name`: the text in the default language of the file; `NULL` when undecided. The other languages are read from the body. |
| model file | `model.cellsAllowed` | one `model_cell_counts` row per number; none when undecided (no unit of it can be created) |
| model file | `model.options[].id` | one `model_hardware_options` row each; their names are read from the body |
| model file | `model.cellsByDefault`, `model.batteries`, `model.questions`, `sources`, `worksheets` | not stored as rows: read from the body |
| model file | `lists[].id` | `checklist_definitions.definition_key`, one row per list and version |
| model file | `lists[].version` | `checklist_definitions.version`, the integer as text |
| model file | `lists[].kind` | `checklist_definitions.kind`: `checklist` or `reminder`; `NULL` when undecided (the schema then refuses to run it) |
| model file | `lists[].title` and everything else of a list | not stored as rows: read from the body |
| model file | `sheet` | not stored as a row: read from the body (`SheetStatus`); the home screen shows the draft notice from it |
| cell types file | `cellTypes[].id` | `cell_types.type_key` |
| cell types file | `cellTypes[].kind` | `cell_types.technology`: `galvanic` or `solidState`; `NULL` when undecided (the schema then refuses a value about a cell of that type) |
| cell types file | `cellTypes[].name`, `questions` | not stored: read from the file |
| cell types file | `levels[].id` | `cell_type_levels.level_key` |
| cell types file | `levels[].cellType` | `cell_type_levels.applies_to`: `type` with `cell_type_id`, `all` (the file says `"all"`), or `undecided` (no type) |
| cell types file | `levels[].quantity` | `cell_type_levels.quantity`, the word of the file |
| cell types file | `levels[].limit`, a bound decided in every part | `form` `bound`, `level`, `side`, `number_raises_level`, the number in `value_unscaled` and `value_scale`, `unit` |
| cell types file | `levels[].limit`, a tolerance decided in every part | `form` `tolerance`, `level`, the centre in `value_*`, the distance in `distance_*`, `distance_raises_level`, `unit` |
| cell types file | `levels[].limit`, `{"part": ...}` | `form` `part` and `part_key`: **no number is copied**, the part of the worksheet definition holds the limit (today the linearity limit lives in the part `cell-types.WP4`) |
| cell types file | `levels[].limit` undecided, or a bound or a tolerance of which any part is undecided | `form` `undecided`, and **no number at all** (today the level of the solid state sensor from its manufacture date is `? (Q2)`): a part of a limit is never stored alone, so nothing can judge with half a limit |
| cell types file | the sources and questions of a level | not stored: read from the file. The question behind an undecided level (`? (Q2)` today) is in the file, not in the table: the row says `undecided` and holds no reference (`UndecidedLevel`); a screen that names the question reads it from the file |
| cell types file | `version`, `worksheetDefinitions`, `generalRules`, `sheet` | not stored: read from the file, and frozen in each run |
| application texts file | everything | not stored: read from the file, and frozen in each run |

A `CHECK` of `cell_type_levels` holds, for each form, the columns it has and those it has not.

## The rules of the seeding

`writeShippedContent` (one `LocalDatabase` method, one transaction: all of it is written, or nothing):

- **Only what differs is written.** A row is inserted when it does not exist, and updated by `UPDATE` when one of its columns differs, never by `REPLACE`, an upsert or `INSERT OR IGNORE` (database.md, "What the seeding of the shipped rows may and may not do"). Rows are never deleted and inserted again, so their identifiers do not change. **A second start with the same files writes nothing:** a test compares every row of every table before and after, and the report counts no row.
- **One model row per model file,** found by `model_key`. A model of the user (created or imported) that holds the key of a shipped model stops the seeding with a `StateError`: milestone M8 must give the models of the user keys that a shipped model never takes.
- **One definition row per list and version,** found by its key and version among the shipped definitions. A **new version** of a list is a new row beside the old one. The **same version with another body** (a draft sheet changed without a new version) is written over in place: a run in progress keeps the copy it started with (default P26 of the plan; trigger `runs_keep_their_unit_and_definition`), and a closed run its own. A list whose kind changes without a new version, on a row that a run points to, is refused by the trigger `checklist_definitions_pointed_no_update`, and the whole seeding with it: the sheet must give the list a new version.
- **What the application no longer ships is kept, and marked `retired`:** a model, a list (an older version included), a cell type, a level. Units, cells, runs and copies of the user may point to them, and the plan says "Past runs keep their frozen copy". A retired row is not listed by the home screen. Shipped again, it is written over and is no longer retired, with the same identifier.
- **The numbers of cells and the hardware options of a model** follow the file, but one that a unit uses is kept (the foreign keys refuse its deletion, and the unit must stay valid); it is deleted when no unit uses it.
- **The cell types and their levels:** a shipped level is written over the stored one unless the user edited it; **an edited level keeps its edit** (its limit and its `edited` mark) **and the place it was made for**: what it applies to, its cell type and its quantity stay as they were when the user edited it, and only `retired` follows the file (the plan, "Upgrades": "The user's edits of levels are kept, as edits"; review of the correction round of part b, database B2). `REPLACE INTO cell_types` is never used (the triggers refuse it for a type that a cell or a value points to; no level is deleted in cascade with its type).
- **An edit applies only while it is valid for the level as shipped** (`editApplies`; review of part b, seeding S1). The edit stays in its row whatever the file says, but a run takes it into its frozen copy only while **the place of the edit is the place of the shipped level** (the same scope, `type`, `all` or `undecided`; the same cell type, named by its key through `cellTypes()`; the same quantity), while the shipped limit of the level is a bound, a tolerance or undecided, never the limit of a part of a worksheet definition, and while the unit of the edit is one of the shipped quantity of the level. A sheet that moves an edited level to another place (millivolts in air to millivolts in oxygen, the same unit; another cell type; all cell types; millivolts to an age), or makes it the limit of a part, leaves the edit aside in its row, and the run is judged with the shipped level; a sheet that ships the level again at the place of the edit makes the edit apply again (`test/data/seeding/run_starter_test.dart`). An edit made in millivolts for cells in air does not say anything about cells in oxygen or of another type, so it never follows the level there. **An edited level whose shipped value became undecided keeps the user's number** in the run (review of part b, seeding R4): the user gave a number where the sheet now gives none. An edit itself is made only in a unit of the quantity of its level, never on the limit of a part, and only with numbers that the checklist file format can write (no sign, no more characters than the format allows: `isFormatDecimal`; review of the correction round of part b, database B1); `editLevel` refuses the others, before anything is written. `frozenCopiesOf` reports any failure to write its copies as a `FrozenCopiesException` (`notWritten`), never as a raw error.
- **No run starts on a retired list, and no unit is added to a retired model** (triggers, `ConstraintKind.retired` in the layer; review of part b, database S3 and seeding S2). A run in progress on a list that the new application no longer ships is completed, aborted or cancelled as usual: it has its copies.
- **Seeding over a copy of the kept file of schema version 1** keeps every closed run matching its hash; the shipped model of the kept file, which the invented files do not ship, is kept and retired, and its run in progress can still be completed (`test/data/seeding/seeding_test.dart`).

## The body of a definition

The body of every list of a model file is the text of the whole file, exactly as shipped, and `definition_key` names the list in it. A file cut down to one list would not always decode: a reminder names the checklists it is shown after, a worksheet column may be filled by rows of two lists, a rule may compare a value of another list (checklist-format.md, "Rules between two answers": "`second` a value of the file"). The whole file always decodes, since it was decoded at start, and a copy is never transformed.

So the lists of one file share their body: a change of one list of a file, at the same version, writes the new text into every row of that file whose version did not change, in place. A row that is retired keeps the text it had.

## What a run freezes

The plan: "each run stores ... a frozen copy of the checklist and limits it was run with", because "A later edit of a checklist or of a cell-type level must not change what a past record shows." The body of a definition is a model file, which the strict decoder reads only with the cell types file and the application texts file it names. So a run row holds, from its start (`startRun`):

| Column | What | Taken from |
|---|---|---|
| `definition_json` | the body of its definition: the model file | the definition, by `startRun` (a trigger holds it) |
| `definition_key` | the key of its list in that file | the definition, by `startRun` (a trigger holds it) |
| `cell_types_json` | the cell types file **as it applies when the run starts**: the shipped file of the installed application, in which each level that the user edited (still shipped, and the edit valid for it) stands with the user's limit, marked as edited by its source `user` alone; the worksheet definitions and the general rules as shipped | `RunStarter`: `frozenCopiesOf(content, db.currentLevels(), db.cellTypes())`; held by a trigger while the run is in progress since schema version 2 (decision D40 (h): an edit of a level applies from the next run) |
| `app_texts_json` | the application texts file, as shipped | `RunStarter`: `frozenCopiesOf`, held by a trigger while the run is in progress |
| `definition_origin` | `shipped`, `created` or `imported`: the origin the body is decoded with | the definition (a trigger holds it) |

Both new columns are in the canonical form of the hash, version 1 (`run.definitionKey` after `run.definitionId`, `run.appTextsJson` after `run.cellTypesJson`), so the pinned bytes and hash of `test/data/db/run_hash_test.dart` changed with them, while version 1 was not closed.

**A run starts the one way, and only with copies that decode** (review of part b, seeding S1 and database S2). `RunStarter.start(unitId, definitionId, ...)` builds the copies with `frozenCopiesOf`, which decodes what it built (the cell types file with the edits that apply, the application texts file, and what one names in the other) and throws a `FrozenCopiesException` when they do not decode; then it starts the run with a check that `startRun` runs on the row as the database holds it, before its transaction ends: `decodeFrozenRun` of that row, so that a run whose row would not decode (its body, its list) is never kept. No other code of the application calls `startRun` (a test reads the sources of `lib/`).

**A run is read from its own row** by `decodeFrozenRun(run)`: its cell types file and its application texts file are decoded, then its body through the one entry point, with them and with its own origin, and its list is found by its key. Nothing of what the database holds today is read. A row that cannot be read back is a `FrozenRunException` with its `FrozenRunProblem` (refused, its list missing, an unknown format version), never a run read otherwise.

**The format version of the copies** (decision D31 of the main session). Within version 1 of the checklist file format the decoder may come to accept more, never less: anything that refuses, or reads differently, a text that a build already froze is format version 2, the reader of version 1 is kept, and a run is decoded by the reader of the version written in its own copies. `decodeFrozenRun` reads the `formatVersion` of each of its three copies and chooses its reader from it: today the one of version 1; a copy of another version is a `FrozenRunException` of `unknownFormatVersion`, never a crash.

### Which read judges a value

A value of a run is judged with the cell types file frozen in its run (`decodeFrozenRun(run).cellTypes`), never with the table `cell_type_levels`: that is what the plan asks ("A later edit of a checklist or of a cell-type level must not change what a past record shows"). The levels **as they would judge a run started now** are `appliedLevels(content, await db.currentLevels(), await db.cellTypes())`, the same function that builds the frozen copy. `currentLevels()` is the table without its retired rows (review of part b, seeding S3): the levels that the installed application ships, each with the user's edit when there is one, also an edit that does not apply (above); `levels()` keeps the retired rows, with their edits. In all of these reads (`levels()`, `currentLevels()`, `cellTypes()`, `levelsOf()`), an edited level stands at the place the edit was made for, which may no longer be the place of the shipped level (above, "An edit applies only while it is valid for the level as shipped"); `appliedLevels` is the read that says whether it applies. A screen that lists the levels for the user to edit (milestone M4) reads `currentLevels()`; one that shows what judges a value reads the frozen file or `appliedLevels`.

**The test that decides** (`seeding_test.dart`, the test of CHK-37): seed, edit a level as a user, create a unit, start a run through `RunStarter`, answer, complete it (and a second one, aborted); then change every shipped file (another body for the same list, then a new version of it, other levels, another general rule, another version of the cell types and the texts files, other application texts), seed again; then ship the file without the list of the runs, then without their model, then with another worksheet definition (review of part b, seeding R1), seed each time, and edit another level; then each closed run decodes from its own row to the model, the list, the cell types file (with the first edit, marked `user`) and the application texts it started with, its row is unchanged, and it matches its hash. `test/data/seeding/run_starter_test.dart` adds the cases of an edit that no longer applies.

## The data at start

`startApplication` (`lib/startup/start_up.dart`), after the log and the error handlers, builds the application with a `DatabaseApplicationData`. Its `HomeViewModel` is created at once, beside the disclaimer, which never waits for it nor fails because of it (decision D9). The data opens once:

1. the folders come from a `DatabaseLocation`: on the phone the application support directory for the file `universal_ccr_checklist.sqlite`, and the cache directory as the temporary folder of SQLite (`ApplicationSupportDatabaseLocation`, given by `lib/main.dart` only). **Every test gives temporary folders**: no test of this machine opens the database that `flutter run` uses;
2. the shipped files are read and decoded (above);
3. the database is opened (`openLocalDatabase`), which first refuses a file it must not open, on a connection opened read-only before the connection of the application opens the file, so that a refused file keeps its bytes and its `-wal` (`checkTheFileReadOnly`, then `checkTheFile`, `DatabaseFileRefusedException`; [database.md](database.md), "The file and its connection"): a file that SQLite reads as no database or a damaged one, a database that is not empty and does not carry the identifier of this application, a database of a schema version it does not know, a database of a known version whose schema is not the kept one. Without that check, opening a file of a later version, or of another application, in rollback journal mode changed its header (the journal mode is set first). A file that is locked, or whose folder cannot be written, is not refused: it is a failure of the database (`DatabaseFailureException`), and the next start tries again;
4. the shipped content is written (`seedShippedContent`), in one transaction.

### When the data cannot be opened

A database that cannot be opened, upgraded or seeded is **never deleted, renamed or created again**: the application shows a failure screen in place of the home screen ("The checklists cannot be opened", a draft in the five languages), the log gets one line with the stage (`location`, `shippedFiles`, `database`, `seeding`), the kind of the refusal of a file (`problem`, the word of `DatabaseFileProblem`) and the type of the error, never its text (decision D7), and the file stays as it is. Tests: a file that is not a database, a file of a schema version that the application does not know (in WAL and in rollback journal mode), a SQLite file of another application at version 0 and at version 1, the schema of this application with a table dropped, a file locked by another connection, a shipped file that the decoder refuses, a seeding that the database refuses, folders that the platform cannot give; in each case the files are byte for byte what they were.

The text of the failure screen says "Nothing was deleted", not "Nothing was deleted or changed" (review of part b, start-up 2): it is true in every case that shows the screen, since nothing of the application ever deletes the file. It means that the diver's units and records are not deleted: a start that seeded the shipped content before the lists could not be read may have deleted a number of cells or a hardware option of a shipped model that no unit uses (review of the correction round of part b, start-up C). The text is a draft for the sheet of the application's texts (`docs/content/app-texts.md`), and its description in the translation files says so. "Changed" was not true, since the screen also shows when the data opened and was seeded but its lists could not be read, and when a first start created the file before its seeding failed.

## What the home screen reads

`DatabaseCatalogueRepository.shippedModels()`: every shipped model that is not retired, by `model_key`; under each, its shipped lists that are not retired, in the order of its file (default P22), each with its title and kind, read from its body through the one entry point with the shipped cell types and application texts files; the state of the sheet of the file. The home screen shows:

- the name of each model, and under it its lists by their titles, each with the word of its kind (checklist or reminder);
- an undecided name, title or kind as "not decided yet", never as an empty line;
- under a model, the notice of REQUIREMENTS.md unless its model file, the cell types file and the application texts file are all sealed (its checklists show levels of the second and texts of the third; review of part b, start-up 1): computed by the repository (`CatalogueModel.showsDraftNotice`), never by a widget. Its English words are those of the example of REQUIREMENTS.md, "Draft, not validated: do not use it for a dive", and a test holds them equal to the text TX8 of the shipped application texts file (the four other languages are drafts). Only `sealed` counts as validated (decision D24);
- touching a list does nothing yet.

**For the screen that creates a unit** (milestone M4; the handoff: "The catalogue carries no hardware options and no numbers of cells allowed"), each `CatalogueModel` also carries `modelId` (the stored model, the `modelId` of a new unit), `cellsAllowed` (the numbers of cells of `model.cellsAllowed`, in the order of the file; empty when the sheet leaves them undecided, and then no unit of the model can be created), `cellsByDefault` (null when undecided) and `hardwareOptions` (each option with its identifier and its name, read from the body, in the order of the file; an undecided name stays undecided). A unit created from them is accepted by the database (`test/data/repositories/catalogue_repository_test.dart`).

## The editor of the levels (milestone M4)

`LevelEditor` (decision D40 (i)) is what a screen calls: `editNumber(levelId, number)` gives a bound a new number, with its warning level, side, edge and unit unchanged (`editLevel` itself refuses a limit that differs from the stored one in anything but its numbers, an undecided level and the limit of a part); `backToShipped(levelId)` puts the level back to the shipped value of the installed application, at its shipped place, not edited (`resetLevel`): the next seeding writes the next shipped value over it, as over a level never edited. A level the installed application no longer ships has nothing to go back to (`Refusal.notShipped`). An edit made while a run is in progress changes nothing of that run, which keeps its frozen copy; it applies from the next run (D40 (h)).

## Decisions taken

| # | Decision | Why |
|---|---|---|
| 1 | The body of each list is the whole model file, and the run freezes the key of its list (`runs.definition_key`). | A file cut to one list does not always decode (reminders, worksheets, rules between lists); the whole file always does, and a copy is never transformed. The key makes the run readable from its row alone. |
| 2 | A run freezes the whole cell types file and the whole application texts file. | The decoder reads a model file only with both; the worksheet definitions, the general rules and the texts a run shows (also the texts of the application around it) are then those it was run with. |
| 3 | An edited level is written in the frozen file with the user's limit and the one source `user`, without reference. | The format's own mark of "written or changed by the user" (checklist-format.md, "Where a checklist comes from"); the decoder accepts it, and no text is invented for the reference. |
| 4 | A bound or a tolerance of which one part is undecided is stored as wholly undecided, with no number. | A part of a limit stored alone could be read as a limit; the file keeps every part, and the run freezes the file. |
| 5 | What is no longer shipped is kept and marked `retired`, never deleted; numbers of cells and options that a unit uses are kept. | Rows that runs, units and cells point to cannot go, and a uniform rule is simpler than deleting what nothing points to. |
| 6 | `retired`, `models.name`, `cell_types.technology` and `checklist_definitions.kind` were added or made nullable, and `cell_type_levels` was rebuilt, in schema version 1 before it was closed. | The table could not hold what the file says: a level of every type or of an undecided type, a tolerance, the limit of a part, an undecided limit; nor an undecided name or kind. |
| 7 | `retired` has a default of 0. | A row written by another tool, or by a test in raw SQL, is current unless the seeding says otherwise. |
| 8 | The shipped files are found by name: `cell-types.json`, `app-texts.json`, the others are model files. | The generator names each file after its sheet; one model in two files is refused. |
| 9 | A file the application must not open is refused by reading `user_version`, the application identifier, the number of schema objects and the fingerprint of the schema on the connection, before any pragma is set (the identifier and the fingerprint since the corrections of part b, database decision 36). | The journal mode written first would change the header of a file of a later version kept in rollback mode (a probe showed it); reading writes nothing. |
| 10 | The draft notice uses the colours and the icon of the warning level (orange), with a band on its side. | It is a caution about content not yet validated, not the result of a check; red stays for the critical warnings of a run. Rule R2.4: shown by a shape and words, not by a tint alone. |
| 11 | The home screen lists the models by their identifier, each list with the word of its kind under its title; a spinner and a line of text while the data opens. | Stable order whatever the language; the kind tells a reminder from a checklist before any screen of a unit exists. |
| 12 | Corrections. An edit of a level applies to a run while the shipped limit is a bound, a tolerance or undecided and the unit of the edit is one of the shipped quantity; it stays in its row otherwise. | Review of part b, seeding S1: an edit in a unit the quantity no longer allows, or over the limit of a part, made the frozen copy undecodable. Keeping the row keeps "The user's edits of levels are kept, as edits"; applying only what is valid keeps every run readable. |
| 13 | Corrections. `RunStarter`, in `lib/data/repositories`, is the one way to start a run; `LocalDatabase.startRun` without a check stays for the tests of the layer. | The layer of the database does not read the file format; the check of the row comes from the caller and runs inside the transaction of the start. |
| 14 | Corrections. The draft notice is shown unless the model, the cell types and the application texts files are all sealed. | Review of part b, start-up 1: a sealed model over a draft cell types file would have shown draft levels as validated. |
| 15 | Corrections. The failure screen says "Nothing was deleted." in the five languages. | It is true in every case that shows it; "or changed" was not. |
| 16 | Second correction round. An edited level keeps the place it was made for (scope, cell type, quantity); its edit applies only while that place is the shipped one, and the frozen copies take the cell types of the database to name the cell type of the edit. The rule of the form is kept (a bound, a tolerance or undecided as shipped). | Review of the correction round, database B2. Passing the cell types to `appliedLevels` and `frozenCopiesOf` changes no stored row and no schema; a key carried on each stored level would have changed the equality of `CellTypeLevel` read by many tests. A stricter rule of the form (the shipped form equal to the form of the edit) would have dropped the edit whose shipped value became undecided, which R4 keeps. |
| 17 | M4. The catalogue carries the stored identifier, the numbers of cells, the number of a new unit and the named hardware options of each model, read from the model file. | The screen that creates a unit needs them; the names live in the body (above), the rows only hold the keys. |
| 18 | M4. The editor of the levels edits the number of a bound only. | D40 (i). No shipped level is a tolerance today; `editLevel` still accepts a tolerance of the same form, for a later sheet. |
