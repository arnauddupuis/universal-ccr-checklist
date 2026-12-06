# Step 7: the shipped content in the database, and the data at start

Milestone M2, second wave, part b. Written by its implementer on 2026-12-06. How the files that the application ships become rows of the database at every start (the seeding), what a run freezes so that it can be read from its own row, how the application opens its data at start, and what the home screen reads. The database itself is [database.md](database.md); the file format is [checklist-format.md](checklist-format.md).

Nothing here is a domain value (gate 2 of the plan): the seeding copies what the shipped files say and holds no number, level or text of a sheet. The tests use the invented files of `test/data/format/fixtures.dart`.

## Where things are

| Path | What |
|---|---|
| `lib/data/seeding/shipped_content.dart` | `ShippedFileSource`, `decodeShippedFiles`: the shipped files decoded with the strict decoder, as shipped, or a `ShippedFilesException` that names the file and its first errors |
| `lib/data/seeding/asset_shipped_files.dart` | `AssetShippedFiles`: the files of `assets/checklists/`, listed by the asset manifest, read from the assets |
| `lib/data/seeding/seeding.dart` | `shippedRowsOf`: what each key of the files becomes in the database; `seedShippedContent` |
| `lib/data/seeding/frozen_copies.dart` | `frozenCopiesOf`: the copies a run takes when it starts; `decodeFrozenRun`: a run read back from its own row |
| `lib/data/db/drift_local_database.dart` | `writeShippedContent`: the one transaction that writes the rows over what the database holds |
| `lib/data/repositories/catalogue_repository.dart` | `CatalogueRepository`: what the home screen lists |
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
| cell types file | the sources and questions of a level | not stored: read from the file |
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
- **The cell types and their levels:** a shipped level is written over the stored one unless the user edited it; **an edited level keeps its edit** (its limit and its `edited` mark), and only what it applies to, its quantity and `retired` follow the file (the plan, "Upgrades": "The user's edits of levels are kept, as edits"). `REPLACE INTO cell_types` is never used: with the foreign keys on it would delete in cascade the levels of the type, the edited ones included.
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
| `cell_types_json` | the cell types file **as it applies when the run starts**: the shipped file of the installed application, in which each level that the user edited (and that is still shipped) stands with the user's limit, marked as edited by its source `user` alone; the worksheet definitions and the general rules as shipped | the caller: `frozenCopiesOf(content, db.levels())` (decision D23 leaves it open while the run is in progress) |
| `app_texts_json` | the application texts file, as shipped | the caller: `frozenCopiesOf`, held by a trigger while the run is in progress |
| `definition_origin` | `shipped`, `created` or `imported`: the origin the body is decoded with | the definition (a trigger holds it) |

Both new columns are in the canonical form of the hash, version 1 (`run.definitionKey` after `run.definitionId`, `run.appTextsJson` after `run.cellTypesJson`), so the pinned bytes and hash of `test/data/db/run_hash_test.dart` changed with them, while version 1 was not closed.

**A run is read from its own row** by `decodeFrozenRun(run)`: its cell types file and its application texts file are decoded, then its body through the one entry point, with them and with its own origin, and its list is found by its key. Nothing of what the database holds today is read. A row that cannot be read back is a `FrozenRunException`, never a run read otherwise.

**The test that decides** (`seeding_test.dart`, the test of CHK-37): seed, edit a level as a user, create a unit, start a run with its frozen copies, answer, complete it (and a second one, aborted); then change every shipped file (another body for the same list, then a new version of it, other levels, another general rule, another version of the cell types and the texts files, other application texts), seed again, and edit another level; then each closed run decodes from its own row to the model, the list, the cell types file (with the first edit, marked `user`) and the application texts it started with, its row is unchanged, and it matches its hash.

## The data at start

`startApplication` (`lib/startup/start_up.dart`), after the log and the error handlers, builds the application with a `DatabaseApplicationData`. Its `HomeViewModel` is created at once, beside the disclaimer, which never waits for it nor fails because of it (decision D9). The data opens once:

1. the folders come from a `DatabaseLocation`: on the phone the application support directory for the file `universal_ccr_checklist.sqlite`, and the cache directory as the temporary folder of SQLite (`ApplicationSupportDatabaseLocation`, given by `lib/main.dart` only). **Every test gives temporary folders**: no test of this machine opens the database that `flutter run` uses;
2. the shipped files are read and decoded (above);
3. the database is opened (`openLocalDatabase`), which first refuses a file it must not open, before anything is written: a file that is not a SQLite database, a SQLite database that this application did not write (no schema version, and tables), a database of a schema version it does not know (`checkTheFile`, `DatabaseFileRefusedException`). Without that check, opening a file of a later version in rollback journal mode changed its header (the journal mode is set first);
4. the shipped content is written (`seedShippedContent`), in one transaction.

### When the data cannot be opened

A database that cannot be opened, upgraded or seeded is **never deleted, renamed or created again**: the application shows a failure screen in place of the home screen ("The checklists cannot be opened", a draft in the five languages), the log gets one line with the stage (`location`, `shippedFiles`, `database`, `seeding`) and the type of the error, never its text (decision D7), and the file stays as it is. Tests: a file that is not a database, a file of a schema version that the application does not know (in WAL and in rollback journal mode), a SQLite file of another application, a shipped file that the decoder refuses, a seeding that the database refuses, folders that the platform cannot give; in each case the files are byte for byte what they were.

## What the home screen reads

`DatabaseCatalogueRepository.shippedModels()`: every shipped model that is not retired, by `model_key`; under each, its shipped lists that are not retired, in the order of its file (default P22), each with its title and kind, read from its body through the one entry point with the shipped cell types and application texts files; the state of the sheet of the file. The home screen shows:

- the name of each model, and under it its lists by their titles, each with the word of its kind (checklist or reminder);
- an undecided name, title or kind as "not decided yet", never as an empty line;
- under a model whose sheet is not sealed, the notice of REQUIREMENTS.md, whose English words are those of its example: "Draft, not validated: do not use it for a dive" (the four other languages are drafts). Only `sealed` counts as validated (decision D24);
- touching a list does nothing yet.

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
| 9 | A file the application must not open is refused by reading `user_version` and the number of schema objects on the connection, before any pragma is set. | The journal mode written first would change the header of a file of a later version kept in rollback mode (a probe showed it); reading writes nothing. |
| 10 | The draft notice uses the colours and the icon of the warning level (orange), with a band on its side. | It is a caution about content not yet validated, not the result of a check; red stays for the critical warnings of a run. Rule R2.4: shown by a shape and words, not by a tint alone. |
| 11 | The home screen lists the models by their identifier, each list with the word of its kind under its title; a spinner and a line of text while the data opens. | Stable order whatever the language; the kind tells a reminder from a checklist before any screen of a unit exists. |
