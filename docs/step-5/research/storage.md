# Step 5 research: storage, data model and state management

Research done on 2026-12-02 for the plan of step 5. It gives findings and recommendations. It decides nothing: the plan and Arnaud do.

## How to read this document

- **Every quote was checked by script.** Each page was downloaded with `curl` on 2026-12-02 and each quotation below was searched in the downloaded text (`scripts/verify.py`: 186 quotes, 0 not found). A quote is followed by the name and address of its page. The table "Sources" at the end gives the fetch time and the SHA-256 of each page.
- **Package facts come from the pub.dev API**, read the same day: `https://pub.dev/api/packages/<name>` (version, date), `/score` (licence, platforms, likes), `/publisher` and `/options` (discontinued flag). The tables are generated from those files, not typed.
- **"Observed"** marks a result of a test run in a throwaway Flutter project in the scratch folder (`probe/storage_probe`, Flutter 3.50.1, Dart 3.14.0), not a quote. The commands and outputs are in "Checks run".
- **"Reasoning"** marks a conclusion of ours that no source states as such.
- **Nothing here is about rebreathers from memory.** Every value about cells, limits or procedures is taken from a line of this repository and is used only as test input or as a reference to a requirement.
- `REQUIREMENTS.md:57` means line 57 of that file. `report:255` means line 255 of `docs/step-3/report.md`. `step-1:114` means line 114 of `docs/step-1/checklist-templates-analysis.md`.

## What the requirements ask of the data layer

Checked against the files. Three points of the brief are not where the brief places them; they are marked.

| Requirement | Where |
|---|---|
| Local storage as SQLite or JSON | REQUIREMENTS.md:57 |
| "as open as possible" | REQUIREMENTS.md:61 |
| Every field is configurable; a wizard creates a checklist | REQUIREMENTS.md:54, 157 |
| Checklists are shared by import and export; an imported checklist is validated before it is accepted | REQUIREMENTS.md:7, 148 |
| Pre-configured checklists ship with the application, with our own version and the source document and revision in an "About" tab | REQUIREMENTS.md:186, 205 |
| The state is saved every time a field changes | REQUIREMENTS.md:158 |
| Never more than one checklist in progress | REQUIREMENTS.md:159 |
| A completed checklist can be neither modified nor deleted | REQUIREMENTS.md:164 |
| A checklist can end as "Aborted / Do not dive" | REQUIREMENTS.md:162 |
| Past checklists are listed and shown read-only | REQUIREMENTS.md:166 |
| History usable for statistics: millivolts per cell, time since a cell was changed, computer battery over time, "everything else that can be measured" | REQUIREMENTS.md:59, 210-213. **"Per battery" is not written as such**: line 212 says "charge of the computer battery over time" and line 79 says a type lets the application know "which cell, which battery". |
| A cell has an identity, a manufacture date and an installation date | REQUIREMENTS.md:126-127 |
| The rules live in the cell type and the user can edit them | REQUIREMENTS.md:131-134 |
| Three warning levels | REQUIREMENTS.md:85 |
| A limit can have two sides and needs a source | **report:255-256**, not REQUIREMENTS.md. REQUIREMENTS.md:98 ("the higher of the low ends and the lower of the high ends") and REQUIREMENTS.md:135 (a printed range) imply two sides. |
| A duration can be a minimum, a maximum or a range | **report:257** ("a minimum, a maximum or a range"). The default of 3 minutes is REQUIREMENTS.md:87. A maximum with no option to continue is REQUIREMENTS.md:201; "the possibility for the diver to keep going" is REQUIREMENTS.md:200. |
| The most conservative of the checklist's range and the cell type applies | REQUIREMENTS.md:135 |
| English, French, Spanish, German, Polish | REQUIREMENTS.md:37 |
| Metric or Imperial; PO2 always in bar | REQUIREMENTS.md:36 |
| Google Drive backup and import; import replaces everything, with an explicit warning; not mandatory for the first version | REQUIREMENTS.md:147 |
| Offline first; only the Drive backup needs a network | REQUIREMENTS.md:34 |
| Apache 2.0; Play Store and an APK on GitHub | REQUIREMENTS.md:32-33 |
| Unit and functional tests, 85% coverage | REQUIREMENTS.md:217-218 |

## Summary of recommendations

| Subject | Recommendation for the plan |
|---|---|
| 1. Database | `drift` on the SQLite library bundled by `package:sqlite3`. The file is a plain SQLite file. |
| 2. SQLite or JSON | Both: SQLite is the only store on the device; JSON is the exchange format of checklist definitions and of the open export. Each field change is one transaction, in WAL mode with `synchronous=FULL`. |
| 3. Immutability | Three layers: no update or delete in the repository interface, SQLite triggers that reject `UPDATE` and `DELETE` on a completed run, and a content hash. Each run keeps a frozen copy of the definition and of the limits that were applied. |
| 4. Definition format | Our own versioned JSON format with a published JSON Schema (draft 2020-12). At run time, a typed parser of ours validates structure and meaning; the schema is checked in the tests. Texts carry one entry per language. Limits are written as decimal strings. |
| 5. Export and backup | First version: export the whole database as one SQLite file made with `VACUUM INTO`, sent through the share sheet or saved with the system file picker (which also reaches Google Drive, without any Google sign-in). Drive API later, with the `drive.file` scope. Configure Android Auto Backup explicitly. |
| 6. State management | The architecture of the official Flutter guide: views, view models, repositories. The database is the state: view models listen to drift streams. `provider` for dependency injection. No persisted-state library. |
| 7. Charts | `fl_chart`. |
| 8. Decimal numbers | Never compare `double` values. Store values as scaled integers, compute with exact decimal arithmetic. |

---

## 1. Local database for Flutter today

### Package facts (pub.dev API, 2026-12-02)

| Package | Latest stable version | Published | Publisher | Licence (pub.dev tag) | Platforms (pub.dev tags) | Discontinued flag | Likes |
|---|---|---|---|---|---|---|---|
| [drift](https://pub.dev/packages/drift) (Flutter Favorite) | 2.35.4 | 2026-11-08 | simonbinder.eu | mit | android, ios, windows, linux, macos, web | no | 2498 |
| [drift_dev](https://pub.dev/packages/drift_dev) | 2.35.3 | 2026-11-08 | simonbinder.eu | mit | none listed | no | 72 |
| [drift_flutter](https://pub.dev/packages/drift_flutter) | 0.3.1 | 2026-07-11 | simonbinder.eu | mit | android, ios, windows, linux, macos, web | no | 71 |
| [sqlite3](https://pub.dev/packages/sqlite3) | 3.9.2 | 2026-11-22 | simonbinder.eu | mit | android, ios, windows, linux, macos, web | no | 467 |
| [sqlite3_flutter_libs](https://pub.dev/packages/sqlite3_flutter_libs) | 0.6.0+eol | 2026-02-15 | simonbinder.eu | mit | android, ios, windows, linux, macos, web | no | 177 |
| [sqflite](https://pub.dev/packages/sqflite) (Flutter Favorite) | 2.4.6 | 2026-11-10 | tekartik.com | bsd-2-clause | android, ios, macos | no | 5582 |
| [sqflite_common_ffi](https://pub.dev/packages/sqflite_common_ffi) | 2.4.7 | 2026-11-11 | tekartik.com | bsd-2-clause | android, ios, windows, linux, macos, web | no | 321 |
| [sqlite_async](https://pub.dev/packages/sqlite_async) | 0.14.8 | 2026-11-06 | powersync.com | mit | android, ios, windows, linux, macos, web | no | 85 |
| [floor](https://pub.dev/packages/floor) | 1.5.0 | 2024-05-08 | pinch.nl | apache-2.0 | none listed | no | 1003 |
| [sembast](https://pub.dev/packages/sembast) | 3.10.1 | 2026-11-09 | tekartik.com | bsd-3-clause | android, ios, windows, linux, macos, web | no | 1198 |
| [hive](https://pub.dev/packages/hive) | 2.2.3 | 2022-06-30 | isar.dev | unknown | android, ios, windows, linux, macos, web | no | 6264 |
| [hive_ce](https://pub.dev/packages/hive_ce) | 2.24.0 | 2026-11-19 | iodesignteam.com | apache-2.0, bsd-3-clause | android, ios, windows, linux, macos, web | no | 577 |
| [isar](https://pub.dev/packages/isar) | 3.1.0+1 | 2023-04-25 | isar.dev | apache-2.0 | android, ios, windows, linux, macos, web | no | 2447 |
| [isar_community](https://pub.dev/packages/isar_community) | 3.4.1 | 2026-10-13 | isar-community.dev | apache-2.0 | android, ios, windows, linux, macos | no | 163 |
| [objectbox](https://pub.dev/packages/objectbox) | 5.3.2 | 2026-05-20 | objectbox.io | apache-2.0 | android, ios, windows, linux, macos | no | 1581 |
| [realm](https://pub.dev/packages/realm) | 20.2.0 | 2025-09-24 | realm.io | apache-2.0 | android, ios, windows, linux, macos | no | 719 |

"Latest stable version" and "Published" are the field `latest` of the API; pre-releases are not counted. Where the text below gives a first or a last date, it is the earliest or the latest `published` over all the versions the API lists. "Discontinued flag" is the field `isDiscontinued` of `https://pub.dev/api/packages/<name>/options`. No package of this table has it set.

### Findings

**drift**

- What it is: "Drift is a reactive persistence library for Flutter and Dart, built on top of SQLite." ([pub_drift](https://pub.dev/packages/drift))
- Migrations: "Drift has builtin support for transactions, schema migrations, complex filters and expressions, batched updates and joins." ([pub_drift](https://pub.dev/packages/drift)) Its tool keeps a copy of each schema version and writes migration tests: "Drift will generate multiple schema files, one for each version of your database schema." ([drift_migrations](https://drift.simonbinder.eu/migrations/)) "Drift will also generate a test file for your migrations." ([drift_migrations](https://drift.simonbinder.eu/migrations/)) It can also compare the real schema with the expected one when the application starts: "Ideally, your actual schema at runtime should be identical to the fresh one even though it grew through different versions of your app." ([drift_migr_tests](https://drift.simonbinder.eu/migrations/tests/))
- Reactive queries: "Turn any SQL query into an auto-updating stream!" ([pub_drift](https://pub.dev/packages/drift))
- Code generation is required: "it uses a builder and command-line tooling that runs at compile-time" ([drift_setup](https://drift.simonbinder.eu/setup/)) In return: "If you make a mistake in your queries, drift will find it at compile time" ([pub_drift](https://pub.dev/packages/drift)) The documented setup is `drift`, `drift_flutter`, `path_provider`, and `drift_dev` and `build_runner` as development dependencies.
- SQLite library: it does not use the SQLite of Android. "On native platforms, depending on the sqlite3 package in its default configuration will include a custom build of sqlite instead of using the one from the system." ([drift_platforms_vm](https://drift.simonbinder.eu/platforms/vm/)) "Starting from drift version 2.32.0, all native Dart and Flutter platforms are supported without any further setup or dependencies." ([drift_platforms_vm](https://drift.simonbinder.eu/platforms/vm/))
- Tests without a device: "Those tests can be run and debugged on your computer without additional setup, you don't need a physical device to run them." ([drift_testing](https://drift.simonbinder.eu/testing/)) "We can create an in-memory version of the database by using a NativeDatabase.memory()" ([drift_testing](https://drift.simonbinder.eu/testing/))
- Open file: "Drift stores its data in a sqlite3 database file that can be extracted from the device and inspected locally." ([drift_faq](https://drift.simonbinder.eu/faq/)) `drift_flutter` puts it here: "driftDatabase uses getApplicationDocumentsDirectory() from package:path_provider as the folder to store databases. Inside that folder, a $name.sqlite file is used for the database." ([pub_drift_flutter](https://pub.dev/packages/drift_flutter))
- Triggers can be declared: "You can put CREATE TABLE, CREATE VIEW, CREATE INDEX and CREATE TRIGGER statements into drift files." ([drift_triggers](https://drift.simonbinder.eu/sql_api/drift_files/))
- Threads: "this blocking nature means that the database should not be accessed on the UI isolate directly, as this can cause dropped frames or other UI issues" ([drift_platforms_vm](https://drift.simonbinder.eu/platforms/vm/)) Drift offers `NativeDatabase.createInBackground` for this (same page).
- **Observed:** on Flutter 3.50.1, `drift 2.35.4`, `drift_dev 2.35.3` and `build_runner 2.17.1` resolved, the code generator ran, and two tests on `NativeDatabase.memory()` passed in `flutter test` on Linux, with no device.

**sqlite3 (the binding drift uses)**

- "Because this library uses hooks, it bundles SQLite with your application and doesn't require any external dependencies or build configuration." ([pub_sqlite3](https://pub.dev/packages/sqlite3))
- It is a low-level, synchronous interface: "This package provides direct and synchronous access to SQLite. For most apps, running SQLite in a background isolate or web worker is a much better option" ([pub_sqlite3](https://pub.dev/packages/sqlite3))
- The old companion package is at end of life: "Starting from version 0.6.0, this package no longer does anything." ([pub_sqlite3_flutter_libs](https://pub.dev/packages/sqlite3_flutter_libs)) Its version is `0.6.0+eol`. It is still pulled in by `drift_flutter` as an empty package.
- Bundled SQLite version: the changelog of the package says "Update SQLite to 3.54.0." ([gh_sqlite3_changelog](https://raw.githubusercontent.com/simolus3/sqlite3.dart/main/sqlite3/CHANGELOG.md)) **Observed:** `select sqlite_version()` returned `3.54.1` in `flutter test` on Linux with `sqlite3 3.9.2`. A debug APK built from the probe contains `lib/arm64-v8a/libsqlite3.so`; that file holds the string `3.54.1` and the same SQLite source identifier as the Linux library (`2026-10-16 14:45:20 555e07ef...`). So the phone and the tests run the same SQLite source. This was read in the APK; it was not run on a device.
- **Observed, against the drift page:** the drift page "Used compile options on Android" lists `SQLITE_THREADSAFE=0` and `SQLITE_ENABLE_JSON1`. The library actually bundled reports `THREADSAFE=1` and no `ENABLE_JSON1` in `PRAGMA compile_options`. The JSON functions work all the same, because they are built in by default since SQLite 3.38.0 (subject 2). That page is not a reliable description of the current build.

**sqflite**

- "SQLite plugin for Flutter: a SQL database in a file, on Android, iOS and macOS." ([pub_sqflite](https://pub.dev/packages/sqflite))
- It uses the SQLite of the phone: "`sqflite` uses the SQLite available on the platform. It does not ship/bundle any additional SQLite library." ([gh_sqflite_version](https://raw.githubusercontent.com/tekartik/sqflite/master/sqflite/doc/version.md)) In its platform table, the SQLite library for Android is "the one of the OS (version depends on the OS version)" ([pub_sqflite](https://pub.dev/packages/sqflite))
- Migrations: "Automatic schema version management when opening (onCreate, onUpgrade)" ([pub_sqflite](https://pub.dev/packages/sqflite)) The developer writes the SQL of each upgrade by hand.
- No code generation.
- Tests: "The `sqflite` plugin needs a real Android, iOS or macOS device or simulator: it does not run in `flutter test`" ([gh_sqflite_testing](https://raw.githubusercontent.com/tekartik/sqflite/master/sqflite/doc/testing.md)) The tests then use another package and another SQLite: "It allows also mocking sqflite during regular flutter unit test (i.e. not using the emulator/simulator)." ([pub_sqflite_common_ffi](https://pub.dev/packages/sqflite_common_ffi)) "Be aware that the sqlite version used could be different (and likely more recent) than the one of the device." ([gh_sqflite_testing](https://raw.githubusercontent.com/tekartik/sqflite/master/sqflite/doc/testing.md))
- `sqflite_common_ffi` itself now sits on the same binding as drift: "Since 2.4.0, sqflite_common_ffi uses sqlite3 3.x, which bundles SQLite with your application using build hooks on every platform" ([pub_sqflite_common_ffi](https://pub.dev/packages/sqflite_common_ffi))

**sqlite_async**

- Published by powersync.com. "Uses WAL mode for fast writes and running read transactions concurrently with a write transaction." ([pub_sqlite_async](https://pub.dev/packages/sqlite_async)) "Direct SQL queries - no wrapper classes or code generation required." ([pub_sqlite_async](https://pub.dev/packages/sqlite_async)) "Watch a query to automatically re-run on changes to the underlying data." ([pub_sqlite_async](https://pub.dev/packages/sqlite_async)) It has a small migration helper (`SqliteMigrations`, shown in its README).

**floor**

- "Floor provides a neat SQLite abstraction for your Flutter applications inspired by the Room persistence library." ([pub_floor](https://pub.dev/packages/floor)) Last release 1.5.0 on 2024-05-08. It depends on sqflite (its `pubspec`).

**Document and object stores**

- **sembast:** "Yet another NoSQL persistent store database solution for single process io applications." ([pub_sembast](https://pub.dev/packages/sembast)) "The whole document based database resides in a single file and is loaded in memory when opened." ([pub_sembast](https://pub.dev/packages/sembast)) The file is readable: "Data is stored in a text file where each line is (json format) either" ([gh_sembast_storage](https://raw.githubusercontent.com/tekartik/sembast.dart/master/sembast/doc/storage_format.md)) but its author warns: "Application should not rely on the file format that could evolve in the future." ([gh_sembast_storage](https://raw.githubusercontent.com/tekartik/sembast.dart/master/sembast/doc/storage_format.md)) **Reasoning:** without SQL, statistics would be computed in Dart.
- **hive:** last stable release 2.2.3 on 2022-06-30; the newest upload of any kind is the pre-release 4.0.0-dev.2 of 2023-08-25. Its page sends users elsewhere: "If you need queries, multi-isolate support or links between objects check out Isar Database." ([pub_hive](https://pub.dev/packages/hive)) It is not flagged discontinued.
- **hive_ce:** "Hive CE is a spiritual continuation of Hive v2" ([pub_hive_ce](https://pub.dev/packages/hive_ce)) It is a key-value store: "Hive is a lightweight and blazing fast key-value database written in pure Dart." ([pub_hive_ce](https://pub.dev/packages/hive_ce)) No statement was found on its page that another tool can read its files.
- **isar:** last stable release 3.1.0+1 on 2023-04-25; the newest upload is the pre-release 4.0.0-dev.14 of 2023-08-21. Not flagged discontinued. **isar_community:** "This repository is a fork of the original project, focusing primarily on bug fixes and small updates for version 3." ([pub_isar_community](https://pub.dev/packages/isar_community))
- **objectbox:** last stable release 5.3.2 on 2026-05-20; a pre-release 6.0.0-rc.1 dates from 2026-11-24. "Flutter database for super-fast NoSQL ACID compliant object persistence." ([pub_objectbox](https://pub.dev/packages/objectbox)) The Dart binding is Apache-2.0, with a caveat: "Note that this license applies to the code in this repository only." ([pub_objectbox](https://pub.dev/packages/objectbox))
- **realm:** "We announced the deprecation of Atlas Device Sync + Realm SDKs in September 2024." ([pub_realm](https://pub.dev/packages/realm)) Latest version 20.2.0 on 2025-09-24.

### Comparison

| | drift | sqflite | sqlite_async | sembast | hive_ce / isar_community / objectbox |
|---|---|---|---|---|---|
| File a user can open with any SQLite tool | yes | yes | yes | no: JSON lines in a format "that could evolve" | no |
| SQL for statistics | yes | yes | yes | no | no |
| SQLite version | bundled: 3.54.1 in the tests and in the Android library of the APK (observed) | the phone's (3.39 to 3.50 on API 34 and above, see subject 2) | bundled | n/a | n/a |
| Migrations | versioned, with generated schema copies and tests | `onUpgrade`, hand-written | hand-written list | `onVersionChanged` | each its own |
| Tests in `flutter test` without a device | yes, in memory (observed) | only through `sqflite_common_ffi`, with a different SQLite | yes (same binding) | yes, in memory | varies |
| Code generation | yes (`build_runner`) | no | no | no | yes for typed objects |
| Typed queries, compile-time check of SQL | yes | no | no | no | n/a |
| Streams that update the UI when data changes | yes | no | yes (`watch`) | yes | varies |
| Licence | MIT | BSD-2-Clause | MIT | BSD-3-Clause | Apache-2.0 / BSD-3-Clause |

Licences against an Apache 2.0 application (REQUIREMENTS.md:33): the Apache Software Foundation lists MIT and BSD among the licences it treats like its own: "we consider the following licenses to be similar in terms to the Apache License 2.0" ([apache_resolved](https://www.apache.org/legal/resolved.html)), with "BSD 2-clause BSD 3-clause" ([apache_resolved](https://www.apache.org/legal/resolved.html)) and "MIT/X11" ([apache_resolved](https://www.apache.org/legal/resolved.html)) in that list. **Reasoning:** this is the ASF's policy for its own projects, used here as a reference; it is not legal advice for this project.

### Recommendation

**drift, on the bundled SQLite of `package:sqlite3`, opened with `drift_flutter`.**

- It meets "sqlite" and "open" (REQUIREMENTS.md:57, 61): the result is one SQLite file.
- The same SQLite runs on every phone and in the tests, so a test on Linux exercises the SQL the phone will run. With sqflite the version depends on the phone.
- Its migration tooling answers the long life of an immutable history: each schema version is kept and each migration is tested.
- Its streams give the "save on every change" screen for free (subject 6).
- Cost: code generation. It ran without trouble on the installed toolchain.
- If the plan wants no code generation, **sqflite** is the fallback. drift's own FAQ says: "Still, for most apps that don't need these features, sqflite can be a very fitting persistence library." ([drift_faq](https://drift.simonbinder.eu/faq/)) Flutter's SQL design pattern page is written with it: "This example uses sqflite with the sqflite_common_ffi plugin" ([flutter_arch_sql](https://docs.flutter.dev/app-architecture/design-patterns/sql)) The price is hand-written SQL, hand-written migrations and tests on a different SQLite.

---

## 2. SQLite, JSON, or both

### What each is good at for these requirements

| Need | SQLite tables | JSON documents |
|---|---|---|
| Statistics per cell over time (REQUIREMENTS.md:210-213) | Good: one row per measurement, queried with SQL | Poor: every file must be read and scanned |
| Save one field change safely (REQUIREMENTS.md:158) | Good: one small transaction | Poor: the whole file is rewritten |
| A checklist definition with nested sections, steps, sub-steps, tables, notes (REQUIREMENTS.md:68, 91, 92, 104-122) | Possible but many tables | Good: one nested document |
| Import and export of a checklist (REQUIREMENTS.md:7, 148) | Not a sharing format | Good: one text file, readable, easy to validate |
| Checklists shipped in the application (REQUIREMENTS.md:186) | Needs a seed step | Good: asset files, reviewed in git, with their version |
| Open data (REQUIREMENTS.md:61) | Good: see below | Good |

Both formats are recognised as open, long-lived formats: "SQLite is a Recommended Storage Format for datasets according to the US Library of Congress." ([sqlite_locrsf](https://www.sqlite.org/locrsf.html)) and "the only other recommended storage formats for datasets are XML, JSON, and CSV" ([sqlite_locrsf](https://www.sqlite.org/locrsf.html)) About the SQLite file: "Furthermore, the file format is well documented and stable." ([sqlite_lts](https://www.sqlite.org/lts.html)) "SQLite database files are bit-for-bit identical on 32-bit, 64-bit, big-endian, and little-endian platforms." ([sqlite_lts](https://www.sqlite.org/lts.html))

**Reasoning:** the split named in the brief fits. SQLite is the single store on the device. JSON is the format of a checklist definition when it is outside the database (asset, import, export), and a definition is also kept as a JSON text inside the database. Runs and measured values are rows.

### JSON inside SQLite

- "The JSON functions and operators are built into SQLite by default, as of SQLite version 3.38.0 (2022-02-22)." ([sqlite_json1](https://www.sqlite.org/json1.html))
- "SQLite stores JSON as ordinary text." ([sqlite_json1](https://www.sqlite.org/json1.html)) So a definition stored as JSON stays readable with any SQLite tool.
- The binary form is recent: "Beginning with version 3.45.0 (2024-01-15), SQLite allows its internal "parse tree" representation of JSON to be stored on disk, as a BLOB" ([sqlite_json1](https://www.sqlite.org/json1.html))
- **With the SQLite of Android:** the reference table gives "API 37 3.50 API 36.1 3.50 API 35 3.44 API 34 3.42 API 34 3.39 API 33 3.32" ([android_sqlite_pkg](https://developer.android.com/reference/android/database/sqlite/package-summary)), with "more recently SQLite may be upgraded within an API level (as with API 34)" ([android_sqlite_pkg](https://developer.android.com/reference/android/database/sqlite/package-summary)) and "If an Android release is not in the table, it uses the version of SQLite from the next-lower Android release that is listed." ([android_sqlite_pkg](https://developer.android.com/reference/android/database/sqlite/package-summary)) API 36 is not in the table, so by that rule it has 3.44. All are at or above 3.38.0. Two cautions: "Some device manufacturers include different versions of SQLite on their devices." ([android_sqlite_pkg](https://developer.android.com/reference/android/database/sqlite/package-summary)) and the page does not say with which compile options Android builds SQLite (see "Not found"). The binary JSONB form (3.45.0) is therefore not in the SQLite of API 34, 35 and 36.
- **With the bundled SQLite (drift):** "In most cases, the sqlite3 package bundles a recent version of sqlite3 along with your app that has json1 and fts5 extensions enabled." ([drift_json](https://drift.simonbinder.eu/sql_api/extensions/)) **Observed:** `json_extract` and `json_valid` worked in the test, on SQLite 3.54.1, which is above 3.38.0. (The drift page on compile options also says "SQLITE_ENABLE_JSON1: Enable the json1 extension for json support in sql query." ([drift_platforms_vm](https://drift.simonbinder.eu/platforms/vm/)), but see the note in subject 1: that page does not match the current build.)
- **Reasoning:** the application does not need to query inside the JSON for statistics if measured values are rows. JSON functions are then a convenience, not a dependency.

### Schema migrations

- SQLite gives an integer for this: "The user-version is an integer that is available to applications to use however they want." ([sqlite_pragma](https://www.sqlite.org/pragma.html)) drift (`schemaVersion`) and sqflite (`version`) each keep a schema version number and run the migration code when it rises (subject 1).
- drift: see subject 1 (schema copies, generated tests, runtime check).
- Strict column types exist and are worth using for measured values: "SQLite supports a strict typing mode, as of version 3.37.0 (2021-11-27), that is enabled separately for each table." ([sqlite_strict](https://www.sqlite.org/stricttables.html))
- Foreign keys must be switched on at each connection: "Foreign key constraints are disabled by default (for backwards compatibility), so must be enabled separately for each database connection." ([sqlite_fk](https://www.sqlite.org/foreignkeys.html))
- **Reasoning:** there are two version numbers that must not be confused: the version of the database schema (migrations) and the format version of a checklist definition (subject 4).

### Durability when saving at every field change

- A transaction is all or nothing: "All changes within a single transaction in SQLite either occur completely or not at all, even if the act of writing the change out to the disk is interrupted by a program crash, an operating system crash, or a power failure." ([sqlite_transactional](https://www.sqlite.org/transactional.html))
- **Application killed** (the case of REQUIREMENTS.md:158, the diver leaves the application): "Transactions are durable across application crashes regardless of the synchronous setting or journal mode." ([sqlite_pragma](https://www.sqlite.org/pragma.html))
- **Phone crash or power loss:** it depends on two settings. "A transaction committed in WAL mode with synchronous=NORMAL might roll back following a power loss or system crash." ([sqlite_pragma](https://www.sqlite.org/pragma.html)) "Writers sync the WAL on every transaction commit if PRAGMA synchronous is set to FULL but omit this sync if PRAGMA synchronous is set to NORMAL." ([sqlite_wal](https://www.sqlite.org/wal.html)) The SQLite documentation gives a matrix whose columns are rollback mode and WAL mode: "FULL Maybe not durable ACID NORMAL Maybe not consistent Maybe not durable" ([sqlite_pragma](https://www.sqlite.org/pragma.html)) So WAL with `FULL` is fully durable, and WAL with `NORMAL` or rollback mode with `FULL` may lose the last transaction.
- **Observed:** the SQLite bundled by `package:sqlite3` is built with `DEFAULT_SYNCHRONOUS=2` and `DEFAULT_WAL_SYNCHRONOUS=2` (`PRAGMA compile_options`, read on Linux), that is `FULL`. The plan should set both pragmas explicitly in any case. `drift_flutter 0.3.1` contains no `journal_mode` setting (searched in its `lib/`), so WAL has to be asked for in the `setup` callback, as the drift documentation shows: "database.execute('pragma journal_mode = WAL;');" ([drift_platforms_vm](https://drift.simonbinder.eu/platforms/vm/))
- For comparison, the SQLite of Android: "Compatibility WAL is enabled by default and doesn't require any additional implementation." ([android_wal](https://source.android.com/docs/core/perf/compatibility-wal))
- Android's own advice goes the same way as REQUIREMENTS.md:158: "To save persistent data, such as user preferences or data for a database, take appropriate opportunities when your activity is in the foreground." ([android_lifecycle](https://developer.android.com/guide/components/activities/activity-lifecycle))
- A consequence of WAL for exports: "The WAL file is part of the persistent state of the database and should be kept with the database if the database is copied or moved." ([sqlite_wal](https://www.sqlite.org/wal.html)) An export must therefore not copy the `.sqlite` file alone (subject 5).

### Recommendation

- **Both, with SQLite as the only store.** Definitions: JSON text, one row per version of a definition. Runs, answers, measured values, cells, cell types: typed tables.
- **One transaction per field change**, in **WAL mode with `synchronous=FULL`**. The writes are tiny (a tick, a number), so the cost of a sync per change is not a concern, and a value typed just before the phone dies is kept.
- **`STRICT` tables and `PRAGMA foreign_keys=ON`.**

---

## 3. Immutability of completed runs

### Findings

- **Triggers can reject a change.** "When one of RAISE(ROLLBACK,...), RAISE(ABORT,...) or RAISE(FAIL,...) is called during trigger-program execution, the specified ON CONFLICT processing is performed and the current query terminates." ([sqlite_trigger](https://www.sqlite.org/lang_createtrigger.html)) "An error code of SQLITE_CONSTRAINT is returned to the application, along with the specified error message." ([sqlite_trigger](https://www.sqlite.org/lang_createtrigger.html))
- **A trap, documented and observed.** "When the REPLACE conflict resolution strategy deletes rows in order to satisfy a constraint, delete triggers fire if and only if recursive triggers are enabled." ([sqlite_conflict](https://www.sqlite.org/lang_conflict.html)) **Observed:** with a `BEFORE DELETE` trigger and the default setting, `INSERT OR REPLACE` with the key of a completed run replaced the row without any error. After `PRAGMA recursive_triggers = ON`, the same statement failed with "completed run is immutable". Direct `UPDATE` and `DELETE` were rejected in both cases (`SqliteException(1811)`).
- **The child tables need their own triggers. Observed:** a trigger on the run table does not stop a new answer row from being inserted for a completed run. With `BEFORE INSERT`, `BEFORE UPDATE` and `BEFORE DELETE` triggers on the child table that look up the status of the parent run, and `recursive_triggers = ON`, the four attempts (insert, update, delete, `INSERT OR REPLACE`) on an answer of a completed run all failed, and the stored value was unchanged. The same statements passed while the run was in progress.
- **The file is open, so it is not tamper-proof, and that is consistent with the requirement.** While it is inside the application, "Other apps cannot access files stored within internal storage." ([android_appspecific](https://developer.android.com/training/data-storage/app-specific)) Once exported, anyone can edit it with a SQLite tool, and can also drop the triggers. SQLite's own security page says: "Even if the application does not deliberately accept database files from untrusted sources, beware of attacks in which a local database file is altered." ([sqlite_security](https://www.sqlite.org/security.html))
- **A hash needs one fixed way to write the data.** "Cryptographic operations like hashing and signing need the data to be expressed in an invariant format so that the operations are reliably repeatable." ([rfc8785](https://www.rfc-editor.org/rfc/rfc8785.txt)) That RFC defines a canonical form of JSON. SHA-256 is in the Dart team's package: "The following hashing algorithms are supported: SHA-1 SHA-224 SHA-256" ([pub_crypto](https://pub.dev/packages/crypto)) (`crypto 3.0.8`, 2026-10-26, dart.dev, BSD-3-Clause). Packages for canonical JSON exist: `canonical_json 1.1.3` (2026-02-24, google.dev, Apache-2.0; not checked whether it follows RFC 8785), `jcs 1.0.0` (2026-11-11, first release) and `json_canonicalizer 1.1.0` (2026-08-27, no verified publisher).
- **One run in progress can be enforced by the database.** "A partial index definition may include the UNIQUE keyword." ([sqlite_partialindex](https://www.sqlite.org/partialindex.html)) A unique index on a constant, limited to the rows whose status is "in progress", makes a second one impossible.

### What each mechanism guarantees

| Mechanism | Protects against | Does not protect against |
|---|---|---|
| The repository has no method to change or delete a completed run | A screen or a feature that would modify one | A bug below the repository; direct SQL |
| Triggers on the run and on each of its child tables (insert, update, delete), with `recursive_triggers=ON` | Any statement of the application outside a migration: a bug, a forgotten code path, raw SQL | A migration, which may drop the triggers (point 4 below); someone who edits an exported file; replacing the whole file |
| A SHA-256 of the canonical content of the run, stored when it is completed | Silent corruption and accidental change: the application can detect and show it | Someone who edits the file and recomputes the hash |
| A frozen copy of the definition in the run | The read-only view of a past run changing when a checklist is edited or upgraded | - |

**Reasoning:** the requirement (REQUIREMENTS.md:164) is about what the application lets the diver do, not about forensic proof. The first two layers answer it. The hash is cheap and adds detection.

### Four places where immutability meets another requirement

1. **Drive import "replaces everything" (REQUIREMENTS.md:147).** It removes completed runs, which REQUIREMENTS.md:164 forbids. **Reasoning:** restore by replacing the whole database file, after validation, not by deleting rows. The triggers then need no bypass, and the only way a completed run disappears is the restore the diver confirmed. To be confirmed by Arnaud (question 7).
2. **A definition changes after a run (REQUIREMENTS.md:166, 205).** The user can edit a checklist; a new version of the application ships a new version of a pre-configured one. **Reasoning:** a run stores the identifier and version of its definition and a full copy of it (JSON). Definitions are themselves never updated in place: an edit creates a new version.
3. **Cell-type rules are editable (REQUIREMENTS.md:131) and warnings are recorded (REQUIREMENTS.md:84).** If a past run were re-evaluated with today's rules, its warnings would change. **Reasoning:** each recorded warning stores its level, the limit that was applied and where that limit came from (the checklist or the cell type, REQUIREMENTS.md:135; the source, report:255).
4. **Schema migrations.** A later version of the application may have to rewrite the run tables. **Reasoning:** migrations are the one place allowed to drop and recreate the triggers; each migration gets a test that the content hash of every completed run is unchanged afterwards. drift's migration tests give the frame for it.

Also: a run imported from a scan is editable until the diver validates it, then immutable (REQUIREMENTS.md:173). The same status change, from draft to completed, covers it.

### Recommendation

The three layers of the table, the frozen copy of the definition, and the recorded limits. Triggers on the run table and on every child table, for insert, update and delete. Set `PRAGMA recursive_triggers = ON` on every connection and keep the tests of the probe (`INSERT OR REPLACE` included).

---

## 4. A JSON format for checklist definitions

### Findings

**JSON Schema**

- "The current version is 2020-12 !" ([jsonschema_spec](https://json-schema.org/specification)) A schema says which version it follows: "The $schema keyword is used to declare which dialect of JSON Schema the schema was written for." ([jsonschema_schema_kw](https://json-schema.org/understanding-json-schema/reference/schema))
- Dart packages:

| Package | Latest stable version | Published | Publisher | Licence (pub.dev tag) | Platforms (pub.dev tags) | Discontinued flag | Likes |
|---|---|---|---|---|---|---|---|
| [json_schema](https://pub.dev/packages/json_schema) | 5.2.2 | 2025-10-08 | workiva.com | unknown | android, ios, windows, linux, macos, web | no | 45 |
| [json_schema_builder](https://pub.dev/packages/json_schema_builder) | 0.1.7 | 2026-09-01 | labs.flutter.dev | bsd-3-clause | android, ios, windows, linux, macos, web | no | 34 |
| [ack](https://pub.dev/packages/ack) | 1.7.1 | 2026-11-05 | leoafarias.com | bsd-3-clause | android, ios, windows, linux, macos, web | no | 58 |
| [schemantic](https://pub.dev/packages/schemantic) | 1.0.0 | 2026-10-07 | genkit.dev | apache-2.0 | android, ios, windows, linux, macos, web | no | 12 |
| [json_schema2](https://pub.dev/packages/json_schema2) | 5.1.3 | 2023-09-09 | peifferinnovations.com | unknown | android, ios, windows, linux, macos, web | yes, replaced by json_schema | 15 |

- `json_schema` (Workiva): "multi-version support with latest of Draft 7" ([pub_json_schema](https://pub.dev/packages/json_schema)) Its licence file says "Licensed under the Boost Software License" ([gh_json_schema_license](https://raw.githubusercontent.com/Workiva/json_schema/master/LICENSE)) (pub.dev shows "unknown"). The ASF list of subject 1 includes "Boost Software License" ([apache_resolved](https://www.apache.org/legal/resolved.html)). Last release 2025-10-08.
- `json_schema_builder` (labs.flutter.dev): "This package is compliant with the JSON Schema Draft 2020-12 specification" ([pub_json_schema_builder](https://pub.dev/packages/json_schema_builder)) It is at version 0.1.7, first uploaded on 2025-10-08. **Observed:** it resolved as a development dependency with the rest of the set.
- `ack`: "Ack is a schema validation library for Dart and Flutter that helps you validate data with a simple, fluent API." ([pub_ack](https://pub.dev/packages/ack)) Schemas are written in Dart, not as a JSON Schema file.
- `json_schema2` is flagged discontinued on pub.dev, replaced by `json_schema`.

**Validating an imported file safely** (OWASP Input Validation Cheat Sheet)

- Before parsing: "Apply request size limits before buffering or parsing input, and configure parser limits such as maximum nesting depth." ([owasp_input](https://cheatsheetseries.owasp.org/cheatsheets/Input_Validation_Cheat_Sheet.html))
- Structure: "For JSON, explicitly configure required and additional properties; listing a property alone neither requires it nor rejects unknown fields." ([owasp_input](https://cheatsheetseries.owasp.org/cheatsheets/Input_Validation_Cheat_Sheet.html))
- Meaning: "Validate both syntax (the expected type and format) and semantics (whether the value makes sense for the operation)." ([owasp_input](https://cheatsheetseries.owasp.org/cheatsheets/Input_Validation_Cheat_Sheet.html)) "Keep business checks, such as date ordering, alongside these structural checks. Reject invalid requests with a clear error; do not continue with partially validated data." ([owasp_input](https://cheatsheetseries.owasp.org/cheatsheets/Input_Validation_Cheat_Sheet.html))
- Dart's parser: "Parses the string and returns the resulting Json object." ([dart_jsondecode](https://api.dart.dev/dart-convert/jsonDecode.html)) No option to limit depth or size is described on that page. **Reasoning:** the size must be checked before the call, and a parsing error must be caught and shown as "not a valid file".

**Format versioning**

- Semantic versioning gives the vocabulary: "MAJOR version when you make incompatible API changes" ([semver](https://semver.org/))
- **Reasoning:** three different versions exist and need three names: the version of the format (ours, changes when the structure of the JSON changes), the version of a checklist (ours, REQUIREMENTS.md:205), and the revision of the manufacturer's document it was made from (REQUIREMENTS.md:205).

**Translations**

- Flutter's own mechanism is for the texts of the application: "By default, Flutter only provides US English localizations." ([flutter_i18n](https://docs.flutter.dev/ui/internationalization)) "The .arb provide localization resources for your app." ([flutter_i18n](https://docs.flutter.dev/ui/internationalization)) These files are compiled into the application.
- **Reasoning:** a checklist is data. A user-created or imported checklist cannot add entries to compiled files. So a definition has to carry its own texts.

**Numbers in JSON**

- "good interoperability can be achieved by implementations that expect no more precision or range than these provide" ([rfc8259](https://www.rfc-editor.org/rfc/rfc8259.txt)) That is the same binary format as a Dart `double`, with the same rounding (subject 8). Only integers are exact: "numbers that are integers and are in the range [-(2**53)+1, (2**53)-1] are interoperable in the sense that implementations will agree exactly on their numeric values" ([rfc8259](https://www.rfc-editor.org/rfc/rfc8259.txt))

**Serialisation code**

- The Flutter documentation: "Use code generation for medium to large projects" ([flutter_json](https://docs.flutter.dev/data-and-backend/serialization/json)) `json_serializable 6.15.2` (2026-10-20, google.dev, BSD-3-Clause) resolved with the rest of the set.

### Options for run-time validation

| Option | For | Against |
|---|---|---|
| JSON Schema file validated by `json_schema` | Old package (first upload 2013-08-30) | "latest of Draft 7"; last release 2025-10-08; Boost licence shown as "unknown" on pub.dev |
| JSON Schema file validated by `json_schema_builder` | Draft 2020-12; Flutter team | Version 0.1.7 |
| A typed parser of ours that rejects unknown fields, then checks meaning | No dependency at run time; error messages we control and translate; the checks of meaning are needed in any case | The schema file and the parser can drift apart unless a test ties them |

### Recommendation

- **A format of ours, with `formatVersion` at the top.** The application refuses a file whose major format version it does not know, with a clear message.
- **A JSON Schema (draft 2020-12) published in the repository** as the public description of the open format, with `"additionalProperties": false`.
- **Validation in four steps:** size limit on the file, then `jsonDecode`, then structure (typed parser, unknown fields rejected), then meaning: unique identifiers, every reference resolves, low limit below high limit, known answer types, known units, known languages, durations positive, cell count matches the worksheet. Then the diver sees a summary before accepting (REQUIREMENTS.md:148). An accepted import becomes a new definition and never overwrites one.
- **The schema is tied to the parser in the tests:** every shipped definition and a set of invalid files are validated by both, with a JSON Schema package used as a development dependency only.
- **A definition is declarative only.** No formula language (REQUIREMENTS.md:122 does not want one), so an imported file cannot carry code.
- **Texts:** each text is a map from language code to string, with a `defaultLanguage` in the definition used as fallback. Pre-configured checklists carry the five languages (REQUIREMENTS.md:37, 202). A checklist written by a user has one language.
- **Limits and tolerances are written as decimal strings** (`"8.5"`, the printed range of REQUIREMENTS.md:135), not as JSON numbers, so that the value read is exactly the value written (subject 8).
- **Each limit carries its level, its two optional sides and its source; each duration carries its kind** (minimum, maximum, default) and whether the diver may keep going (report:255-257; REQUIREMENTS.md:85, 87, 200, 201).

---

## 5. Export and backup

### Exporting the whole database in an open form

- The live file cannot be reached by the user: "Other apps cannot access files stored within internal storage." ([android_appspecific](https://developer.android.com/training/data-storage/app-specific)) And "When the user uninstalls your app, the files saved in app-specific storage are removed." ([android_appspecific](https://developer.android.com/training/data-storage/app-specific)) **Reasoning:** "open" (REQUIREMENTS.md:61) therefore needs an export function; the format alone is not enough.
- A consistent copy while the database is in use: "The VACUUM command with an INTO clause is an alternative to the backup API for generating backup copies of a live database." ([sqlite_vacuum](https://www.sqlite.org/lang_vacuum.html)) The result is one file, without the WAL file.
- Any SQLite tool then reads it; the command-line tool can turn it into text: ".dump ?OBJECTS? Render database content as SQL" ([sqlite_cli](https://www.sqlite.org/cli.html))
- Importing a database file means opening a file from outside. "Applications that read or write SQLite database files of uncertain provenance should take precautions enumerated below." ([sqlite_security](https://www.sqlite.org/security.html)) SQLite offers a check: "This pragma does a low-level formatting and consistency check of the database." ([sqlite_pragma](https://www.sqlite.org/pragma.html)) and an identifier to recognise our files: "Applications that use SQLite as their application file-format should set the Application ID integer to a unique integer" ([sqlite_pragma](https://www.sqlite.org/pragma.html))

### Getting the file out of the phone

| Package | Latest stable version | Published | Publisher | Licence (pub.dev tag) | Platforms (pub.dev tags) | Discontinued flag | Likes |
|---|---|---|---|---|---|---|---|
| [share_plus](https://pub.dev/packages/share_plus) (Flutter Favorite) | 13.3.1 | 2026-10-01 | fluttercommunity.dev | bsd-3-clause | android, ios, windows, linux, macos, web | no | 4039 |
| [file_picker](https://pub.dev/packages/file_picker) | 13.4.1 | 2026-11-21 | victorcarreras.dev | mit | android, ios, windows, linux, macos, web | no | 4956 |
| [file_selector](https://pub.dev/packages/file_selector) | 1.1.0 | 2025-11-21 | flutter.dev | bsd-3-clause | android, ios, windows, linux, macos, web | no | 442 |
| [path_provider](https://pub.dev/packages/path_provider) (Flutter Favorite) | 2.1.6 | 2026-06-15 | flutter.dev | bsd-3-clause | android, ios, windows, linux, macos | no | 5577 |

- **Share sheet:** `share_plus`: "Wraps the ACTION_SEND Intent on Android, UIActivityViewController on iOS, or equivalent platform content sharing methods." ([pub_share_plus](https://pub.dev/packages/share_plus)) Files are supported on Android (its platform table).
- **Save with the system file picker:** `file_picker` can "Open a save-file / save-as dialog (a dialog that lets the user specify the drive, directory, and name of a file to save)" ([pub_file_picker](https://pub.dev/packages/file_picker)), on Android too (its compatibility table, `saveFile()`). **Observed in its source:** its Android part as resolved in the probe, `android_file_picker 2.2.2`, starts `Intent(Intent.ACTION_CREATE_DOCUMENT)` to save (`FileUtils.kt`, line 354) and `Intent(Intent.ACTION_OPEN_DOCUMENT)` to open (line 222): the system picker described below. `file_selector` cannot on Android: its feature table gives a cross for Android on the line "Choose a save location Pick a directory to save a file in" ([pub_file_selector](https://pub.dev/packages/file_selector)).
- **The system picker reaches cloud storage without any Google API.** "your app can interact with a documents provider, including external storage volumes and cloud-based storage, using the Storage Access Framework" ([android_saf](https://developer.android.com/training/data-storage/shared/documents-files)) "The ACTION_CREATE_DOCUMENT intent action allows users to save a file in a specific location." ([android_saf](https://developer.android.com/training/data-storage/shared/documents-files)) "this mechanism doesn't require any system permissions" ([android_saf](https://developer.android.com/training/data-storage/shared/documents-files)) Google Drive is one such provider: "Document provider: a content provider that lets a storage service, such as Google Drive, reveal the files it manages." ([android_saf_guide](https://developer.android.com/guide/topics/providers/document-provider))
- **Reasoning:** "save the backup file to a place I choose, Drive included" and "open a backup file from a place I choose" are available with no Google Cloud project, no sign-in and no network code in the application. It is a manual backup, which is what REQUIREMENTS.md:147 describes ("backup and import, not a two-way synchronization").

### Google Drive API from Flutter

| Package | Latest stable version | Published | Publisher | Licence (pub.dev tag) | Platforms (pub.dev tags) | Discontinued flag | Likes |
|---|---|---|---|---|---|---|---|
| [google_sign_in](https://pub.dev/packages/google_sign_in) | 7.2.0 | 2025-09-17 | flutter.dev | bsd-3-clause | android, ios, macos, web | no | 3615 |
| [google_sign_in_android](https://pub.dev/packages/google_sign_in_android) | 7.2.20 | 2026-11-30 | flutter.dev | bsd-3-clause | android | no | 23 |
| [extension_google_sign_in_as_googleapis_auth](https://pub.dev/packages/extension_google_sign_in_as_googleapis_auth) | 3.0.0 | 2025-06-26 | flutter.dev | bsd-3-clause | android, ios, macos, web | no | 110 |
| [googleapis](https://pub.dev/packages/googleapis) (Flutter Favorite) | 19.0.0 | 2026-11-12 | google.dev | bsd-3-clause | android, ios, windows, linux, macos, web | no | 1149 |
| [googleapis_auth](https://pub.dev/packages/googleapis_auth) | 2.4.0 | 2026-12-02 | google.dev | bsd-3-clause | android, ios, windows, linux, macos, web | no | 244 |

- The documented path: "flutter pub add google_sign_in extension_google_sign_in_as_googleapis_auth" ([flutter_google_apis](https://docs.flutter.dev/data-and-backend/google-apis)) with "A bridge package between Flutter's google_sign_in plugin and Dart's googleapis package" ([pub_ext_gsi](https://pub.dev/packages/extension_google_sign_in_as_googleapis_auth)) and the Drive library: "Google Drive API - drive/v3" ([pub_googleapis](https://pub.dev/packages/googleapis))
- `google_sign_in` 7 separates sign-in from authorisation: "If an app determines that the user hasn't granted the scopes it requires, it should initiate an Authorization request." ([pub_google_sign_in](https://pub.dev/packages/google_sign_in)) Google recommends the same on Android: "For authorizing actions that need access to user data stored by Google, we recommend using AuthorizationClient." ([android_authz](https://developer.android.com/identity/authorization))
- **Setup:** "To use Google Sign-In, you'll need to register your application, either using Firebase, or directly with Google Cloud Platform." ([pub_google_sign_in_android](https://pub.dev/packages/google_sign_in_android)) A common error listed on the same page: "Missing or incorrect signing SHA for one or more build configurations." ([pub_google_sign_in_android](https://pub.dev/packages/google_sign_in_android)) **Reasoning:** the Play Store build and the GitHub APK (REQUIREMENTS.md:32) are signed with different keys unless we arrange otherwise, so each signing certificate has to be registered.
- **Play Services:** the Android implementation declares "implementation("com.google.android.gms:play-services-auth:22.0.0")" ([gh_gsi_android_gradle](https://raw.githubusercontent.com/flutter/packages/main/packages/google_sign_in/google_sign_in_android/android/build.gradle.kts)). **Reasoning:** this is the Google Play services library; whether sign-in fails cleanly on a phone without Play services was not tested. The project has a local Genymotion device with Play Services for this (REQUIREMENTS.md:48).
- **Scopes.** "The following Drive API scopes are recommended for most use cases" ([drive_scopes](https://developers.google.com/workspace/drive/api/guides/api-specific-auth)) They are `drive.appdata`, `drive.install` and `drive.file`. `drive.file`: "Create new Drive files, or modify existing files, that you open with an app or that the user shares with an app while using the Google Picker API or the app's file picker." ([drive_scopes](https://developers.google.com/workspace/drive/api/guides/api-specific-auth)) Full access is another class: "Restricted: These scopes provide wide access to Google user data and require restricted scope OAuth App Verification." ([drive_scopes](https://developers.google.com/workspace/drive/api/guides/api-specific-auth))
- **Verification.** "Non-sensitive: These scopes provide the smallest scope of authorization and only require basic OAuth App Verification." ([drive_scopes](https://developers.google.com/workspace/drive/api/guides/api-specific-auth)) And: "If your app utilizes only non-sensitive scopes, it is not mandatory for your app to complete the app verification process." ([gsupport_13463073](https://support.google.com/cloud/answer/13463073)) But: "if you want your app to display an app name and logo on the OAuth consent screen, you will need to complete a lighter-weight verification process known as "brand-verification"" ([gsupport_13463073](https://support.google.com/cloud/answer/13463073)) Brand verification asks for a web site: "The homepage must be hosted on a verified domain you own" ([gsupport_13464321](https://support.google.com/cloud/answer/13464321)) and "The Privacy Policy must be linked from the OAuth consent screen on the Google API Console" ([gsupport_13464321](https://support.google.com/cloud/answer/13464321)) Without publishing, the project stays in testing: "Projects configured with a publishing status of Testing are limited to up to 100 test users listed in the OAuth consent screen." ([gsupport_15549945](https://support.google.com/cloud/answer/15549945))
- **`appDataFolder` against `drive.file`.** "This folder is only accessible by your app and its contents are hidden from the user and from other Google Drive apps." ([drive_appdata](https://developers.google.com/workspace/drive/api/guides/appdata)) "you must request access to the https://www.googleapis.com/auth/drive.appdata non-sensitive scope" ([drive_appdata](https://developers.google.com/workspace/drive/api/guides/appdata)) "The application data folder is deleted when a user uninstalls your app from their My Drive." ([drive_appdata](https://developers.google.com/workspace/drive/api/guides/appdata)) **Reasoning:** a hidden folder that the user cannot see or download from goes against "as open as possible" (REQUIREMENTS.md:61). With `drive.file` the backup is an ordinary file in the diver's Drive.

### Android Auto Backup

- It is on by default: "Apps that target Android 6.0 (API level 23) or higher automatically participate in Auto Backup." ([android_autobackup](https://developer.android.com/identity/data/autobackup)) "The default value is true, but we recommend explicitly setting the attribute in your manifest" ([android_autobackup](https://developer.android.com/identity/data/autobackup))
- **Observed:** the `AndroidManifest.xml` written by `flutter create` (Flutter 3.50.1) has no `android:allowBackup` and no backup rules. So a Flutter application takes part in Auto Backup unless we configure it.
- What it saves: "By default, Auto Backup includes files in most of the directories that are assigned to your app by the system" ([android_autobackup](https://developer.android.com/identity/data/autobackup)), among them "Files saved to your app's internal storage and accessed by getFilesDir() or getDir(String, int)" ([android_autobackup](https://developer.android.com/identity/data/autobackup)) The database of `drift_flutter` is in the directory of `getApplicationDocumentsDirectory()`, which on Android is "The Flutter engine's PathUtils.getDataDirectory API on Android." ([api_getappdocs](https://pub.dev/documentation/path_provider/latest/path_provider/getApplicationDocumentsDirectory.html)), and that method is "File flutterDir = applicationContext.getDir(name, Context.MODE_PRIVATE);" ([gh_flutter_pathutils](https://raw.githubusercontent.com/flutter/flutter/master/engine/src/flutter/shell/platform/android/io/flutter/util/PathUtils.java)) **Reasoning:** the database is therefore inside what Auto Backup saves by default.
- Limits: "Every app can allocate up to 25 MB of backup data per app user." ([android_autobackup](https://developer.android.com/identity/data/autobackup)) "Only the most recent backup is stored." ([android_autobackup](https://developer.android.com/identity/data/autobackup)) "The backup data can't be read by the user or other apps on the device." ([android_autobackup](https://developer.android.com/identity/data/autobackup))
- When: "In practice, these conditions occur roughly every night, but a device might never back up" ([android_autobackup](https://developer.android.com/identity/data/autobackup)) "During Auto Backup, the system shuts down the app to make sure it is no longer writing to the file system." ([android_autobackup](https://developer.android.com/identity/data/autobackup))
- Restore: "Data is restored whenever the app is installed, whether from the Play Store, during device setup (when the system installs previously installed apps), or by running adb install." ([android_autobackup](https://developer.android.com/identity/data/autobackup))
- Configuration on API 31 and above: "apps targeting API level 31+ use the data-extraction-rules format" ([android_autobackup](https://developer.android.com/identity/data/autobackup)) Switching it off is not complete everywhere: "specifying android:allowBackup="false" disables cloud-based backup and restore (such as Google Drive backups) but doesn't disable device-to-device transfers for the app" ([android_autobackup](https://developer.android.com/identity/data/autobackup))
- **Reasoning:** Auto Backup is not the backup of REQUIREMENTS.md:147: the diver cannot see the file, cannot choose when it runs, and it restores silently when the application is reinstalled. It is a free safety net that must be a choice, not an accident: either keep it and say so in the application, or switch it off. Either way, set `android:allowBackup` and the data-extraction rules explicitly.

### Comparison

| | Share sheet (`share_plus`) | System file picker (`file_picker`) | Drive API, scope `drive.file` | Drive API, `appDataFolder` | Android Auto Backup |
|---|---|---|---|---|---|
| Who starts it | the diver | the diver | the diver, or the application | the diver, or the application | Android, about once a day |
| The diver can see and copy the file | yes | yes | yes, it is a file in the Drive | no, hidden | no |
| Reaches Google Drive | not checked (depends on the applications installed) | yes, as a documents provider | yes | yes | yes, a private area of at most 25 MB |
| Import back into the application | no, sending only | yes | yes | yes | only when the application is reinstalled or the phone replaced |
| Google Cloud project, OAuth client, signing certificates registered | no | no | yes | yes | no |
| Verification by Google | no | no | not mandatory (non-sensitive scope); brand verification to show the name and logo | same | no |
| Google Play services on the phone | no | no | the plugin depends on the Play services library | same | not stated in the page read |
| Network code in the application | none | none | yes | yes | none |
| Meets "open" (REQUIREMENTS.md:61) | yes | yes | yes | no | no |

### Recommendation

- **First version:** "Export all data" makes one SQLite file with `VACUUM INTO` and offers the share sheet (`share_plus`) and "Save to..." (`file_picker`). "Import all data" opens a file with the system picker, checks it (our `application_id`, a schema version we know, `integrity_check`, the content hashes of subject 3), shows the explicit warning of REQUIREMENTS.md:147, then replaces the database file. This already reaches Google Drive through the system picker.
- **Later, if a one-tap Drive backup is wanted:** `google_sign_in` + `extension_google_sign_in_as_googleapis_auth` + `googleapis`, scope `drive.file`. It needs a Google Cloud project, a privacy policy, and a home page on a verified domain for brand verification.
- **Auto Backup:** a decision for Arnaud (question 8), then explicit configuration.
- A second, human-readable export (one JSON file per run, or CSV of the measured values) is cheap to add on top of the tables and would serve "open" further. Not required by the text.

---

## 6. State management and architecture

### What the official Flutter documentation recommends

From "Architecture recommendations" on docs.flutter.dev ("the documentation on this site reflects Flutter 3.50" ([flutter_arch_reco](https://docs.flutter.dev/app-architecture/recommendations))):

- The status of the advice: "You should treat these recommendations as recommendations, and not steadfast rules, and you should adapt them to your app's unique requirements." ([flutter_arch_reco](https://docs.flutter.dev/app-architecture/recommendations))
- "You should separate your app into a UI layer and a data layer." ([flutter_arch_reco](https://docs.flutter.dev/app-architecture/recommendations))
- "Use the repository pattern in the data layer. Strongly recommend" ([flutter_arch_reco](https://docs.flutter.dev/app-architecture/recommendations))
- "Use ViewModels and Views in the UI layer. (MVVM) Strongly recommend" ([flutter_arch_reco](https://docs.flutter.dev/app-architecture/recommendations))
- "Data updates should only flow from the data layer to the UI layer." ([flutter_arch_reco](https://docs.flutter.dev/app-architecture/recommendations))
- "Use immutable data models. Strongly recommend" ([flutter_arch_reco](https://docs.flutter.dev/app-architecture/recommendations)) "Use freezed or built_value to generate immutable data models. Recommend" ([flutter_arch_reco](https://docs.flutter.dev/app-architecture/recommendations))
- "Use abstract repository classes Strongly recommend" ([flutter_arch_reco](https://docs.flutter.dev/app-architecture/recommendations)) "Make fakes for testing (and write code that takes advantage of fakes.) Strongly recommend" ([flutter_arch_reco](https://docs.flutter.dev/app-architecture/recommendations))
- Dependency injection: "We recommend you use the provider package to handle dependency injection." ([flutter_arch_reco](https://docs.flutter.dev/app-architecture/recommendations)) The case study says: "Based on their experience building Flutter apps, teams at Google recommend using package:provider to implement dependency injection." ([flutter_arch_case_di](https://docs.flutter.dev/app-architecture/case-study/dependency-injection))
- State management library: no winner is named. "There are many options to handle state-management, and ultimately the decision comes down to personal preference." ([flutter_arch_reco](https://docs.flutter.dev/app-architecture/recommendations)) The page on approaches says: "The best choice for your app often depends on the app's complexity, your team's preferences, and the specific problems you need to solve." ([flutter_state_options](https://docs.flutter.dev/data-and-backend/state-mgmt/options)) It names no package any more: "To begin exploring the available options, check out the #state-management topic on the pub.dev site" ([flutter_state_options](https://docs.flutter.dev/data-and-backend/state-mgmt/options))
- Where the truth lives: "repositories act as the single source of truth" ([flutter_arch_offline](https://docs.flutter.dev/app-architecture/design-patterns/offline-first))
- The storage package is replaceable behind a service: "You can implement the same DatabaseService using other storage packages like sqlite3, drift or even cloud storage solutions like firebase_database." ([flutter_arch_sql](https://docs.flutter.dev/app-architecture/design-patterns/sql))

### The main packages (pub.dev API, 2026-12-02)

| Package | Latest stable version | Published | Publisher | Licence (pub.dev tag) | Platforms (pub.dev tags) | Discontinued flag | Likes |
|---|---|---|---|---|---|---|---|
| [provider](https://pub.dev/packages/provider) (Flutter Favorite) | 6.1.5+1 | 2025-08-19 | dash-overflow.net | mit | android, ios, windows, linux, macos, web | no | 11015 |
| [riverpod](https://pub.dev/packages/riverpod) (Flutter Favorite) | 3.5.0 | 2026-11-06 | dash-overflow.net | mit | android, ios, windows, linux, macos, web | no | 4046 |
| [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) | 3.5.0 | 2026-11-06 | dash-overflow.net | mit | android, ios, windows, linux, macos | no | 2923 |
| [bloc](https://pub.dev/packages/bloc) (Flutter Favorite) | 9.2.2 | 2026-11-24 | bloclibrary.dev | mit | android, ios, windows, linux, macos, web | no | 3229 |
| [flutter_bloc](https://pub.dev/packages/flutter_bloc) (Flutter Favorite) | 9.1.2 | 2026-11-25 | bloclibrary.dev | mit | android, ios, windows, linux, macos, web | no | 8089 |
| [hydrated_bloc](https://pub.dev/packages/hydrated_bloc) | 11.0.1 | 2026-11-30 | bloclibrary.dev | mit | android, ios, windows, linux, macos, web | no | 974 |
| [freezed](https://pub.dev/packages/freezed) (Flutter Favorite) | 4.0.3 | 2026-10-17 | dash-overflow.net | mit | android, ios, windows, linux, macos | no | 4534 |
| [json_serializable](https://pub.dev/packages/json_serializable) (Flutter Favorite) | 6.15.2 | 2026-10-20 | google.dev | bsd-3-clause | android, ios, windows, linux, macos | no | 3959 |

- provider: "A wrapper around InheritedWidget to make them easier to use and more reusable." ([pub_provider](https://pub.dev/packages/provider)) Last release 2025-08-19.
- riverpod: "A reactive caching and data-binding framework." ([pub_riverpod](https://pub.dev/packages/riverpod)) Its persistence feature is titled "Offline persistence (experimental)" ([riverpod_offline](https://riverpod.dev/docs/concepts2/offline)) and its page warns: "It is not designed to fully replace code for interacting with a database." ([riverpod_offline](https://riverpod.dev/docs/concepts2/offline))
- bloc: "A predictable state management library that helps implement the BLoC (Business Logic Component) design pattern." ([pub_bloc](https://pub.dev/packages/bloc)) Its persistence add-on stores state in a second database: "HydratedStorage is built on top of hive for a platform-agnostic, performant storage layer." ([pub_hydrated_bloc](https://pub.dev/packages/hydrated_bloc))

### Which fits "save at every field change, restore after the app is killed"

- Flutter's state restoration is for small interface state: "On Android, this is limited to 1 MB and, if the app exceeds this, it crashes with a TransactionTooLargeException error in the native code." ([flutter_restore](https://docs.flutter.dev/platform-integration/android/restore-state-android)) Without saving, "unless you've set up a way to save the state of the app before it was killed, you've lost the state and the app starts from scratch" ([flutter_restore](https://docs.flutter.dev/platform-integration/android/restore-state-android))
- **Reasoning:** none of the three libraries is the mechanism for this requirement. The mechanism is the database: each change of a field is written at once, in a transaction (subject 2), through the repository. The screen shows what the database holds. When the application starts, it asks the repository for the run in progress (there is at most one, REQUIREMENTS.md:159) and opens it. Nothing has to be "restored": the state was never only in memory.
- A persisted-state add-on (`hydrated_bloc`, Riverpod's offline persistence) would create a second copy of the run outside the tables that statistics and immutability rely on. It should be avoided here.
- drift's query streams fit this shape: the view model of the run screen subscribes to the run and its answers; a write makes the stream emit; the screen redraws.

### Comparison

| | Official guide: view models as `ChangeNotifier`, `provider` for injection | riverpod 3 | bloc 9 |
|---|---|---|---|
| Named in the Flutter architecture guide | yes, with a full case study | no; among the first results of the pub.dev topic `state-management` | no; among the first results of the same topic |
| Extra code generation | none | a generator exists (`riverpod_generator 4.0.10`) | none |
| Latest release | provider 6.1.5+1, 2025-08-19 | 3.5.0, 2026-11-06 | bloc 9.2.2, 2026-11-24 |
| Licence | MIT | MIT | MIT |
| Persistence add-on | none | "Offline persistence (experimental)" | `hydrated_bloc`, on hive |

### Recommendation

**Follow the official guide as written:** views, view models (`ChangeNotifier` or plain `Listenable`), repositories as the single source of truth over drift, abstract repository classes with fakes for the tests, immutable models, `provider` for dependency injection.

- It is the documented path, with a complete example to copy, which matters when several agents write the code.
- It adds the fewest dependencies.
- The hard part of this application's state is in the data layer, where the choice of library changes nothing.
- riverpod 3 is a sound alternative if the plan prefers it; the Flutter documentation itself calls the choice a matter of preference.

---

## 7. Statistics: charting packages

| Package | Latest stable version | Published | Publisher | Licence (pub.dev tag) | Platforms (pub.dev tags) | Discontinued flag | Likes |
|---|---|---|---|---|---|---|---|
| [fl_chart](https://pub.dev/packages/fl_chart) | 1.3.2 | 2026-11-27 | flchart.dev | mit | android, ios, windows, linux, macos, web | no | 7215 |
| [syncfusion_flutter_charts](https://pub.dev/packages/syncfusion_flutter_charts) | 35.2.15 | 2026-12-01 | syncfusion.com | unknown | android, ios, windows, linux, macos, web | no | 3643 |
| [graphic](https://pub.dev/packages/graphic) | 2.7.0 | 2026-02-25 | none (unverified uploader) | mit | android, ios, windows, linux, macos, web | no | 904 |
| [community_charts_flutter](https://pub.dev/packages/community_charts_flutter) | 1.0.4 | 2024-05-15 | steenbakker.dev | apache-2.0 | android, ios, windows, linux, macos, web | no | 223 |
| [charts_flutter](https://pub.dev/packages/charts_flutter) | 0.12.0 | 2021-11-03 | none (unverified uploader) | apache-2.0 | none listed | yes | 1329 |
| [cristalyse](https://pub.dev/packages/cristalyse) | 1.17.7 | 2026-11-23 | cristalyse.com | mit | android, ios, windows, linux, macos, web | no | 69 |
| [d_chart](https://pub.dev/packages/d_chart) | 3.0.0 | 2025-04-26 | indratrisnar.com | apache-2.0 | android, ios, windows, linux, macos, web | no | 205 |

- **fl_chart:** "FL Chart is a highly customizable Flutter chart library that supports Line Chart, Bar Chart, Pie Chart, Scatter Chart, and Radar Chart." ([pub_fl_chart](https://pub.dev/packages/fl_chart)) "I've been building and maintaining fl_chart for free since 2019, in my spare time." ([pub_fl_chart](https://pub.dev/packages/fl_chart)) Released 2026-11-27, MIT, the most liked of the list.
- **syncfusion_flutter_charts:** "This is a commercial package." ([pub_syncfusion_charts](https://pub.dev/packages/syncfusion_flutter_charts)) Its licence file: "you must have a gross revenue of less than one (1) million U.S. dollars ($1,000,000.00 USD) per year and have less than five (5) developers in your organization" ([pub_syncfusion_license](https://pub.dev/packages/syncfusion_flutter_charts/license)) For open source: "The Community License can be used in open source projects, but we require that you first contact us to register." ([syncfusion_community](https://www.syncfusion.com/products/communitylicense)) pub.dev shows its licence as "unknown".
- **graphic:** "Graphic is a grammar of data visualization and Flutter charting library." ([pub_graphic](https://pub.dev/packages/graphic)) MIT, last release 2026-02-25, no verified publisher.
- **community_charts_flutter:** its description on pub.dev is "Material Design charting library for flutter. Forked from google/charts." (`https://pub.dev/api/packages/community_charts_flutter`, field `description`). Last release 2024-05-15. Its page still carries the original notice: "This project is developed internally at Google and published for external consumption, external contributions unfortunately cannot be taken at this time." ([pub_community_charts](https://pub.dev/packages/community_charts_flutter))
- **charts_flutter:** flagged discontinued on pub.dev; last release 2021-11-03.
- **cristalyse:** "The grammar of graphics visualization library that Flutter developers have been waiting for." ([pub_cristalyse](https://pub.dev/packages/cristalyse)) MIT, active (2026-11-23), first published 2025-06-08.

### Recommendation

**fl_chart.** MIT, maintained, and line charts with points cover the three statistics of REQUIREMENTS.md:210-212. Syncfusion is excluded for an Apache 2.0 application distributed in the open: its licence is commercial with a registered free tier. Keep the chart code behind a small widget of ours so that the package can be replaced.

**Reasoning:** the statistics themselves are SQL queries on the measurement rows; the chart package only draws.

---

## 8. Decimal numbers

### Findings

- "Dart doubles are 64-bit floating-point numbers as specified in the IEEE 754 standard." ([dart_double](https://api.dart.dev/dart-core/double-class.html))
- SQLite says it plainly: "If you need an exact answer, you should not use binary-64 floating-point values, in SQLite or in any other product." ([sqlite_float](https://www.sqlite.org/floatingpoint.html)) and "Integers within this range are exact." ([sqlite_float](https://www.sqlite.org/floatingpoint.html))
- Formatting: `toStringAsFixed` gives "Otherwise the result is the closest string representation with exactly fractionDigits digits after the decimal point." ([dart_num_fixed](https://api.dart.dev/dart-core/num/toStringAsFixed.html)), the closest to the binary value, which is not always the decimal value one expects (observed below).
- `decimal 3.2.7` (2026-11-23, Apache-2.0, no verified publisher): "This project enable to make computations on decimal numbers without losing precision like double operations." ([pub_decimal](https://pub.dev/packages/decimal)) **Observed:** a division returns an exact fraction (`12.3 / 0.21` gave `410/7`).
- `fixed 6.3.0` (2026-10-26, onepub.dev, MIT): "All amounts are stored as BigInts to allow precision math to be performed." ([pub_fixed](https://pub.dev/packages/fixed))

| Package | Latest stable version | Published | Publisher | Licence (pub.dev tag) | Platforms (pub.dev tags) | Discontinued flag | Likes |
|---|---|---|---|---|---|---|---|
| [decimal](https://pub.dev/packages/decimal) | 3.2.7 | 2026-11-23 | none (unverified uploader) | apache-2.0 | android, ios, windows, linux, macos, web | no | 434 |
| [rational](https://pub.dev/packages/rational) | 2.2.3 | 2024-06-02 | none (unverified uploader) | apache-2.0 | android, ios, windows, linux, macos, web | no | 24 |
| [fixed](https://pub.dev/packages/fixed) | 6.3.0 | 2026-10-26 | onepub.dev | mit | android, ios, windows, linux, macos, web | no | 12 |
| [big_decimal](https://pub.dev/packages/big_decimal) | 0.7.0 | 2026-01-28 | bugless.dev | mit | android, ios, windows, linux, macos, web | no | 18 |

### Observed with Dart 3.14.0

The inputs are the limits and formulas of REQUIREMENTS.md; the other numbers are test values, not statements about any cell.

1. **A typed value against a limit typed the same way is safe.** `double.parse('8.5') == double.parse('8.5')` is true, and the same holds for 9.5, 9, 10, 2.6, 1.4, 3.4 (limits of REQUIREMENTS.md:99, 135, 140, 193). 8.5 is exact in binary; 2.6 is not (it is stored as 2.60000000000000008882), but both sides round the same way. So the example of the brief does not show the problem.
2. **A tolerance does.** The FX CCR rule "+/- 0.05" (REQUIREMENTS.md:122): expected 1.00, typed 1.05. In `double`, `(1.05 - 1.0).abs()` is `0.050000000000000044`, so `<= 0.05` is **false**: a value exactly on the tolerance is reported outside it. The same happens for 0.95.
3. **So does the linearity limit.** With the formula of REQUIREMENTS.md:108-111 and the limit of REQUIREMENTS.md:119 ("below 75%"): 9.8 mV in air and 35.0 mV in oxygen give exactly 75%. In `double` the result is `74.99999999999999`: **below 75, a critical warning, while the screen shows "75.00 %"** (two decimals, REQUIREMENTS.md:116). Over 27,511 pairs of one-decimal readings, 2 pairs disagree with exact arithmetic.
4. **Rounding for display.** `1.005.toStringAsFixed(2)` gives `1.00`.
5. **Exact alternatives give the right answers.** With `decimal`: `|1.05 - 0.21/0.21| = 0.05`, within tolerance. With integers: the linearity test "35.0 / (9.8 / 0.21) < 0.75" becomes "350 x 21 < 75 x 98", that is 7350 < 7350, false.

### Options

| Option | Exact comparisons | Storage in SQLite | Statistics in SQL | Cost |
|---|---|---|---|---|
| `double` everywhere | no (cases 2 and 3) | `REAL` | easy | none, but wrong at the limits |
| `decimal` package everywhere, stored as text | yes | `TEXT` | poor: text does not sort or average | one dependency |
| Scaled integers (a value and a fixed scale per quantity) | yes | `INTEGER`, exact | easy: sort, min, max, average | conversion at input and display |
| Scaled integers in storage, `decimal` for the arithmetic | yes | `INTEGER` | easy | one dependency |

### Recommendation

- **Store every measured value and every limit as a scaled integer** with its unit, in `INTEGER` columns. Keep the unit the value was typed in.
- **Compute with exact arithmetic** (the `decimal` package, or integer cross-multiplication as in case 5). Never compare two `double` values to raise a warning.
- **One rounding rule for display, written once and tested**, and a decision on whether a limit is compared before or after rounding, and whether a value exactly on a tolerance passes (questions 4 and 5).
- **Parse what the diver types as text**, not through `double`.
- **Decimal strings in the JSON definitions** (subject 4).
- **Charts may use `double`**: drawing does not need exactness.
- The scale per quantity depends on how many decimals a diver can enter (question 6). The forms show one decimal for millivolts in air and two for PO2 and voltages, and nothing for several others (step-1:114-126).

---

## First sketch of the entities

Names and relations only. Each line is traced to the text that implies it. This is an input for the plan, not a schema.

| Entity | Relations | Traced to |
|---|---|---|
| **Settings** | one; points to the default unit | REQUIREMENTS.md:156 |
| **CcrModel** | has many ChecklistDefinition, many CcrUnit; may exist in variations | REQUIREMENTS.md:65, 67, 69, 192 |
| **CcrUnit** | belongs to a CcrModel; has many Cell, many ChecklistRun; number of cells chosen at creation; the hardware it is equipped with, which the applicability condition of a Step tests | REQUIREMENTS.md:66, 86, 129, 156, 192, 228 |
| **CellType** | has many Cell; holds the editable rules (age, mV, linearity) and their levels | REQUIREMENTS.md:130-143 |
| **Cell** | belongs to a CcrUnit and a CellType; has an identity, a manufacture date, an installation date, a position in the order of the dive computer | REQUIREMENTS.md:118, 126-127 |
| **CellChange** | belongs to a CcrUnit; replaces Cells at a date that may be approximate | REQUIREMENTS.md:167 |
| **Battery** | open: see question 3 | REQUIREMENTS.md:79, 188, 212 |
| **ChecklistDefinition** | belongs to a CcrModel; has an origin (shipped, created, imported), our version, the manufacturer's document and revision, a kind (checklist or reminder), texts per language; has many Section, many Note | REQUIREMENTS.md:7, 37, 54, 67, 92, 95, 186, 194, 205 |
| **Section** | belongs to a ChecklistDefinition; has many Step, in order | REQUIREMENTS.md:68 |
| **Step** (field) | belongs to a Section; has a label, a question, an answer type, a mandatory flag, an applicability condition, sub-steps, a reminder flag; has many Limit; may have a Duration | REQUIREMENTS.md:73-79, 83, 86, 91, 93, 95, 97 |
| **AnswerType** | tick; number with a unit; choice; text; date; cell value (needs a cell); battery value; worksheet | REQUIREMENTS.md:55, 79, 94, 96, 196 |
| **Worksheet** | a Step type with a number of sensors, filled over several Steps; rows computed by the application | REQUIREMENTS.md:104-122 |
| **Limit** | belongs to a Step or a CellType; low side, high side, level, source | REQUIREMENTS.md:85, 98, 135; report:255-256 |
| **Duration** | belongs to a Step; value, kind (minimum, maximum, default), whether the diver may keep going | REQUIREMENTS.md:87, 200-201; report:257 |
| **ChecklistRun** | belongs to a CcrUnit; points to one version of a ChecklistDefinition and keeps a copy of it; has a status (in progress, completed, aborted), the diver's name, an editable date and time, an origin (run, entered by hand, scanned), free notes, optional location and buddy, a content hash; has many Answer | REQUIREMENTS.md:90, 96, 158-166, 173 |
| **Answer** | belongs to a ChecklistRun and to a Step of the copied definition; ticked or not; optional value with unit; optional Cell or Battery it is about | REQUIREMENTS.md:79, 94, 97, 158 |
| **RecordedWarning** | belongs to an Answer; level, the limit applied and its origin | REQUIREMENTS.md:84-85, 135 |
| **Measurement** (may be a view over Answer) | value over time for a Cell or a Battery, for the statistics | REQUIREMENTS.md:59, 210-213 |

Points the plan has to settle on this sketch:

- **A measured value must point to the cell's identity, not to its position.** Cells are replaced (REQUIREMENTS.md:167) and entered by position (REQUIREMENTS.md:118). The run screen maps position to the cell installed at the date of the run.
- **The date of a run can be in the past** (REQUIREMENTS.md:158), so "the cell installed at that date" and "the age of the cell at that date" are computed from the run's date, not from today.
- **Reminders** (REQUIREMENTS.md:95) are definitions that are shown and never run: no ChecklistRun.

---

## Checks run in the throwaway project

Folder: `probe/storage_probe` next to this file. Nothing was written in the repository.

1. `flutter create --platforms=android` then reading `android/app/src/main/AndroidManifest.xml`: no `android:allowBackup`, no `dataExtractionRules`, no `fullBackupContent`.
2. `flutter pub add drift drift_flutter path_provider sqlite3 flutter_riverpod provider flutter_bloc fl_chart decimal json_schema share_plus file_picker google_sign_in googleapis extension_google_sign_in_as_googleapis_auth json_annotation crypto dev:drift_dev dev:build_runner dev:json_serializable`: resolved together ("Changed 117 dependencies!"). Resolved versions: drift 2.35.4, drift_flutter 0.3.1, drift_dev 2.35.3, build_runner 2.17.1, sqlite3 3.9.2, provider 6.1.5+1, flutter_riverpod 3.5.0, flutter_bloc 9.1.2, fl_chart 1.3.2, decimal 3.2.7, json_schema 5.2.2, share_plus 13.3.1, file_picker 13.4.1, google_sign_in 7.2.0, googleapis 19.0.0, json_serializable 6.15.2, crypto 3.0.8.
3. `dart run build_runner build` on a two-table drift database: "Built with build_runner/aot in 70s; wrote 8 outputs."
4. `flutter test` (`test/drift_probe_test.dart`, in-memory database), output:
   - `sqlite_version (host, flutter test) = 3.54.1`
   - `json_extract = 8.5 json_valid(bad) = 0`
   - `defaults: synchronous=2 journal_mode(memory db)=memory recursive_triggers=0`
   - `update error: SqliteException(1811): ... completed run is immutable, constraint failed`
   - `delete error: SqliteException(1811): ... completed run is immutable, constraint failed`
   - `insert-or-replace (recursive_triggers off): error=null row.definitionJson={"x":3}`
   - `insert-or-replace (recursive_triggers on): error=SqliteException(1811): ... completed run is immutable`
   - "All tests passed!"
5. `dart run tool/double_probe.dart` and `tool/double_probe2.dart`: the results of subject 8.

6. `flutter test test/child_probe_test.dart`: triggers on the child table. Output: `child insert error`, `child update error`, `child delete error`, `child insert-or-replace error`, each `SqliteException(1811): ... completed run is immutable`; `child value after attempts: 86`; "All tests passed!".
7. `flutter build apk --debug --target-platform android-arm64`: "Built build/app/outputs/flutter-apk/app-debug.apk". `unzip` and `strings` on `lib/arm64-v8a/libsqlite3.so`: `3.54.1`, `2026-10-16 14:45:20 555e07ef33f69a0957d24d8e555b702464a131d6f1607f4c3c1e4551e8e6ca76`, `THREADSAFE=1`, `ENABLE_FTS5`. `select sqlite_source_id()` in `flutter test` on Linux returned the same identifier.
8. `flutter pub add dev:json_schema_builder`: resolved (`json_schema_builder 0.1.7`).

**Side effect to know about:** the APK build made Gradle install "CMake 3.22.1" into the Android SDK of the machine (`/home/arnaud/Android/Sdk/cmake/3.22.1`), outside the scratch folder. A first attempt failed with "Gradle build daemon has been stopped: stop command received" (possibly another build running at the same time); the second succeeded.

Not done: nothing was run on an Android device. The behaviour of the triggers, the pragmas and the JSON functions was observed on Linux only; the Android library was inspected, not executed.

---

## Not found

- **The compile options of the SQLite that ships in Android** (whether any build omits the JSON functions). Read: the `android.database.sqlite` package summary. It gives versions only.
- **A row for API 36** in Android's version table. The table has API 35 (3.44) and API 36.1 (3.50); the page's rule gives 3.44 for API 36.
- **The SQLite version bundled by `sqlite3 3.9.2`**, stated on its pub.dev page. Its changelog says "Update SQLite to 3.54.0."; 3.54.1 was observed on Linux and read in the Android library of the APK. Not run on a device.
- **A statement by the hive or isar authors that the packages are unmaintained.** pub.dev does not flag them as discontinued. Their last stable releases are 2022-06-30 and 2023-04-25, and their last pre-releases 2023-08-25 and 2023-08-21.
- **Whether the files of hive_ce, isar_community and objectbox can be read by other tools.** Searched their pub.dev pages for "file format", "MDBX", "LMDB": nothing.
- **Whether `json_schema` (Workiva) supports drafts 2019-09 or 2020-12.** Its page says "latest of Draft 7". Not tested.
- **Whether `canonical_json` follows RFC 8785.** Not read.
- **How long Google's brand verification takes.** Not searched further than the four help pages listed in the sources.
- **Behaviour of `google_sign_in` on a phone without Google Play services.** The dependency is declared; the failure mode was not tested.
- **A limit on input size or nesting depth in Dart's `jsonDecode`.** Its API page describes none.
- **How the application's limits and values should behave in Imperial units.** No form prints psi (step-1:131). It is question 11.

---

## Questions for Arnaud

One line each. The references say where the question comes from.

1. Is an "Aborted / Do not dive" checklist immutable and undeletable like a completed one? (REQUIREMENTS.md:162, 164)
2. Can a checklist in progress be discarded without a trace, or must it end as completed or aborted? (REQUIREMENTS.md:159)
3. Does a battery need an identity and a replacement date like a cell, or is a series of voltages per battery of the unit enough? The forms name several batteries per unit. (REQUIREMENTS.md:79, 203, 212; step-1:119-120)
4. Is "below 75%" judged on the linearity as shown with two decimals, or on the unrounded value? (REQUIREMENTS.md:116, 119)
5. For the FX CCR tolerances of +/- 2 mV and +/- 0.05, is a value exactly on the tolerance accepted? (REQUIREMENTS.md:122)
6. How many decimals can a diver type for millivolts, volts, bar and percent? (step-1:114-126)
7. An import replaces everything, completed checklists included: is it the one accepted exception to "neither modified nor deleted"? (REQUIREMENTS.md:147, 164)
8. Android backs up the application's data to the user's Google account by default (hidden, at most 25 MB, restored on reinstall): keep it or switch it off?
9. Can a cell change position, or move to another unit, during its life? (REQUIREMENTS.md:118, 127)
10. Does a scanned sheet under review count as the one checklist in progress? (REQUIREMENTS.md:159, 173)
11. In Imperial mode, which values are converted, and are limits printed in bar shown in psi? (REQUIREMENTS.md:36; step-1:131)
12. For the Drive API only (later): do you have a domain with a home page and a privacy policy for this project?

---

## Sources

Pages downloaded on 2026-12-02 and used for the quotations. The files are in `dl/pages` next to this document (`<name>.raw` as received, `<name>.txt` as text). The pub.dev API answers are in `dl/pub`.

| Name | URL | Fetched (UTC) | SHA-256 of the downloaded page |
|---|---|---|---|
| android_appspecific | https://developer.android.com/training/data-storage/app-specific | 2026-12-03T03:58:30+00:00 | `01f1035035d3ea68…` |
| android_authz | https://developer.android.com/identity/authorization | 2026-12-03T03:50:14+00:00 | `2c187bb397aefb67…` |
| android_autobackup | https://developer.android.com/identity/data/autobackup | 2026-12-03T03:50:14+00:00 | `10d252d0927f3d7a…` |
| android_lifecycle | https://developer.android.com/guide/components/activities/activity-lifecycle | 2026-12-03T03:55:50+00:00 | `718584b7053c53f9…` |
| android_saf | https://developer.android.com/training/data-storage/shared/documents-files | 2026-12-03T03:50:14+00:00 | `c71b0cff66314c4b…` |
| android_saf_guide | https://developer.android.com/guide/topics/providers/document-provider | 2026-12-03T03:51:50+00:00 | `db70e1ffd33880d4…` |
| android_sqlite_pkg | https://developer.android.com/reference/android/database/sqlite/package-summary | 2026-12-03T03:50:15+00:00 | `92ae5b7922cfda20…` |
| android_wal | https://source.android.com/docs/core/perf/compatibility-wal | 2026-12-03T03:50:15+00:00 | `ac0f0be648e3029e…` |
| apache_resolved | https://www.apache.org/legal/resolved.html | 2026-12-03T04:01:54+00:00 | `45ea99a7685ea70f…` |
| api_getappdocs | https://pub.dev/documentation/path_provider/latest/path_provider/getApplicationDocumentsDirectory.html | 2026-12-03T03:56:47+00:00 | `4006df8f0d3d7e0d…` |
| dart_double | https://api.dart.dev/dart-core/double-class.html | 2026-12-03T03:55:51+00:00 | `8b45f691a97e2d49…` |
| dart_jsondecode | https://api.dart.dev/dart-convert/jsonDecode.html | 2026-12-03T03:51:14+00:00 | `b477ab63eb4e0338…` |
| dart_num_fixed | https://api.dart.dev/dart-core/num/toStringAsFixed.html | 2026-12-03T03:55:51+00:00 | `00a1843696fc857a…` |
| drift_faq | https://drift.simonbinder.eu/faq/ | 2026-12-03T03:49:19+00:00 | `85c0e9ce967b307c…` |
| drift_json | https://drift.simonbinder.eu/sql_api/extensions/ | 2026-12-03T03:49:19+00:00 | `7bd87806957bb5a0…` |
| drift_migr_tests | https://drift.simonbinder.eu/migrations/tests/ | 2026-12-03T03:49:19+00:00 | `8abbfc5b3cf95f37…` |
| drift_migrations | https://drift.simonbinder.eu/migrations/ | 2026-12-03T03:49:19+00:00 | `45694d2629084958…` |
| drift_platforms_vm | https://drift.simonbinder.eu/platforms/vm/ | 2026-12-03T03:49:19+00:00 | `865ad41957d8b69a…` |
| drift_setup | https://drift.simonbinder.eu/setup/ | 2026-12-03T03:49:19+00:00 | `ed7ff199df8c22f7…` |
| drift_testing | https://drift.simonbinder.eu/testing/ | 2026-12-03T03:49:19+00:00 | `1ab56b6015aed577…` |
| drift_triggers | https://drift.simonbinder.eu/sql_api/drift_files/ | 2026-12-03T03:49:20+00:00 | `d56cc1bf954eccf3…` |
| drive_appdata | https://developers.google.com/workspace/drive/api/guides/appdata | 2026-12-03T03:51:15+00:00 | `42a5adb37c6657db…` |
| drive_scopes | https://developers.google.com/workspace/drive/api/guides/api-specific-auth | 2026-12-03T03:51:15+00:00 | `72191b5861478aa5…` |
| flutter_arch_case_di | https://docs.flutter.dev/app-architecture/case-study/dependency-injection | 2026-12-03T03:55:48+00:00 | `aa868ee2f9584698…` |
| flutter_arch_offline | https://docs.flutter.dev/app-architecture/design-patterns/offline-first | 2026-12-03T03:55:48+00:00 | `c2cc5c1a022ecb14…` |
| flutter_arch_reco | https://docs.flutter.dev/app-architecture/recommendations | 2026-12-03T03:55:48+00:00 | `64c3b90f87454f97…` |
| flutter_arch_sql | https://docs.flutter.dev/app-architecture/design-patterns/sql | 2026-12-03T03:55:49+00:00 | `fe7aee4f5c17a669…` |
| flutter_google_apis | https://docs.flutter.dev/data-and-backend/google-apis | 2026-12-03T03:51:50+00:00 | `f480613684d70dee…` |
| flutter_i18n | https://docs.flutter.dev/ui/internationalization | 2026-12-03T03:51:14+00:00 | `72c559316d956dc8…` |
| flutter_json | https://docs.flutter.dev/data-and-backend/serialization/json | 2026-12-03T03:51:14+00:00 | `26b05d2b69a2a42e…` |
| flutter_restore | https://docs.flutter.dev/platform-integration/android/restore-state-android | 2026-12-03T03:55:49+00:00 | `4e7ce5a41d2991b3…` |
| flutter_state_options | https://docs.flutter.dev/data-and-backend/state-mgmt/options | 2026-12-03T03:55:49+00:00 | `4e628680668cc4c3…` |
| gh_flutter_pathutils | https://raw.githubusercontent.com/flutter/flutter/master/engine/src/flutter/shell/platform/android/io/flutter/util/PathUtils.java | 2026-12-03T03:56:57+00:00 | `18a4151766741d81…` |
| gh_gsi_android_gradle | https://raw.githubusercontent.com/flutter/packages/main/packages/google_sign_in/google_sign_in_android/android/build.gradle.kts | 2026-12-03T03:51:50+00:00 | `9584bfa8183c992c…` |
| gh_json_schema_license | https://raw.githubusercontent.com/Workiva/json_schema/master/LICENSE | 2026-12-03T03:51:14+00:00 | `46ab357ce7a4b9cf…` |
| gh_sembast_storage | https://raw.githubusercontent.com/tekartik/sembast.dart/master/sembast/doc/storage_format.md | 2026-12-03T03:56:47+00:00 | `1ba30bb24cd6b635…` |
| gh_sqflite_testing | https://raw.githubusercontent.com/tekartik/sqflite/master/sqflite/doc/testing.md | 2026-12-03T03:49:19+00:00 | `f0a2c325a8d2acad…` |
| gh_sqflite_version | https://raw.githubusercontent.com/tekartik/sqflite/master/sqflite/doc/version.md | 2026-12-03T03:49:19+00:00 | `a78d7a570f60601e…` |
| gh_sqlite3_changelog | https://raw.githubusercontent.com/simolus3/sqlite3.dart/main/sqlite3/CHANGELOG.md | 2026-12-03T03:49:18+00:00 | `54c7c0ec85a85573…` |
| gsupport_13463073 | https://support.google.com/cloud/answer/13463073 | 2026-12-03T03:51:18+00:00 | `f4db79d5d7407d0e…` |
| gsupport_13464321 | https://support.google.com/cloud/answer/13464321 | 2026-12-03T03:51:18+00:00 | `c27ae3c4dbcad9ca…` |
| gsupport_15549945 | https://support.google.com/cloud/answer/15549945 | 2026-12-03T03:51:18+00:00 | `cd5aaf221c322027…` |
| jsonschema_schema_kw | https://json-schema.org/understanding-json-schema/reference/schema | 2026-12-03T03:51:14+00:00 | `a652a6d596de49c1…` |
| jsonschema_spec | https://json-schema.org/specification | 2026-12-03T03:51:14+00:00 | `68d232ba9c2ae571…` |
| owasp_input | https://cheatsheetseries.owasp.org/cheatsheets/Input_Validation_Cheat_Sheet.html | 2026-12-03T03:51:14+00:00 | `31a431df6647ac66…` |
| pub_ack | https://pub.dev/packages/ack | 2026-12-03T03:51:14+00:00 | `a62b7d67c1fae3b3…` |
| pub_bloc | https://pub.dev/packages/bloc | 2026-12-03T03:55:50+00:00 | `daae4f5d07f691ba…` |
| pub_community_charts | https://pub.dev/packages/community_charts_flutter | 2026-12-03T03:55:50+00:00 | `9f7e491164562c7c…` |
| pub_cristalyse | https://pub.dev/packages/cristalyse | 2026-12-03T03:55:51+00:00 | `7e04e44a54ddf746…` |
| pub_crypto | https://pub.dev/packages/crypto | 2026-12-03T03:55:51+00:00 | `98f28218cfab2f4d…` |
| pub_decimal | https://pub.dev/packages/decimal | 2026-12-03T03:55:50+00:00 | `775394e5bdc6ff0f…` |
| pub_drift | https://pub.dev/packages/drift | 2026-12-03T03:49:17+00:00 | `0996f7c3102ff9c3…` |
| pub_drift_flutter | https://pub.dev/packages/drift_flutter | 2026-12-03T03:49:17+00:00 | `3a3fcd34b497c6df…` |
| pub_ext_gsi | https://pub.dev/packages/extension_google_sign_in_as_googleapis_auth | 2026-12-03T03:51:18+00:00 | `b567c784e97762b2…` |
| pub_file_picker | https://pub.dev/packages/file_picker | 2026-12-03T03:51:18+00:00 | `cb1029a124ce003b…` |
| pub_file_selector | https://pub.dev/packages/file_selector | 2026-12-03T03:51:18+00:00 | `14582e90751a0771…` |
| pub_fixed | https://pub.dev/packages/fixed | 2026-12-03T03:55:50+00:00 | `8d86b61d5addda2c…` |
| pub_fl_chart | https://pub.dev/packages/fl_chart | 2026-12-03T03:55:50+00:00 | `4098d87524387433…` |
| pub_floor | https://pub.dev/packages/floor | 2026-12-03T03:49:17+00:00 | `edb2f25aedbd1e10…` |
| pub_google_sign_in | https://pub.dev/packages/google_sign_in | 2026-12-03T03:51:15+00:00 | `962cb2c49b7c5c84…` |
| pub_google_sign_in_android | https://pub.dev/packages/google_sign_in_android | 2026-12-03T03:51:18+00:00 | `7dfdf804608b10b8…` |
| pub_googleapis | https://pub.dev/packages/googleapis | 2026-12-03T03:51:18+00:00 | `bb277751bfe9c12b…` |
| pub_graphic | https://pub.dev/packages/graphic | 2026-12-03T03:55:50+00:00 | `352431af7bbf22aa…` |
| pub_hive | https://pub.dev/packages/hive | 2026-12-03T03:49:17+00:00 | `9c832d9d624916c1…` |
| pub_hive_ce | https://pub.dev/packages/hive_ce | 2026-12-03T03:49:17+00:00 | `e871d9c947cbb0ed…` |
| pub_hydrated_bloc | https://pub.dev/packages/hydrated_bloc | 2026-12-03T03:55:50+00:00 | `a98893c198b68478…` |
| pub_isar_community | https://pub.dev/packages/isar_community | 2026-12-03T03:49:17+00:00 | `04e74407c7b02815…` |
| pub_json_schema | https://pub.dev/packages/json_schema | 2026-12-03T03:51:14+00:00 | `a387e524d05c01fb…` |
| pub_json_schema_builder | https://pub.dev/packages/json_schema_builder | 2026-12-03T03:51:14+00:00 | `2a694b5a68dedaec…` |
| pub_objectbox | https://pub.dev/packages/objectbox | 2026-12-03T03:49:17+00:00 | `6732417657bf3df4…` |
| pub_provider | https://pub.dev/packages/provider | 2026-12-03T03:55:50+00:00 | `311cf99d1e6c6172…` |
| pub_realm | https://pub.dev/packages/realm | 2026-12-03T03:49:17+00:00 | `8d0c8772a0c38b35…` |
| pub_riverpod | https://pub.dev/packages/riverpod | 2026-12-03T03:55:49+00:00 | `5233c0699be7a9a7…` |
| pub_sembast | https://pub.dev/packages/sembast | 2026-12-03T03:49:17+00:00 | `5d9e73f7e101f05a…` |
| pub_share_plus | https://pub.dev/packages/share_plus | 2026-12-03T03:51:18+00:00 | `d7bed3271dd8e8d6…` |
| pub_sqflite | https://pub.dev/packages/sqflite | 2026-12-03T03:49:17+00:00 | `e7437ac0b2e4705a…` |
| pub_sqflite_common_ffi | https://pub.dev/packages/sqflite_common_ffi | 2026-12-03T03:49:17+00:00 | `79bb619a66a6eae9…` |
| pub_sqlite3 | https://pub.dev/packages/sqlite3 | 2026-12-03T03:49:17+00:00 | `1550eecf01c65917…` |
| pub_sqlite3_flutter_libs | https://pub.dev/packages/sqlite3_flutter_libs | 2026-12-03T03:49:17+00:00 | `fc31c590d164a14d…` |
| pub_sqlite_async | https://pub.dev/packages/sqlite_async | 2026-12-03T03:49:17+00:00 | `540bec8fadaf9c9a…` |
| pub_syncfusion_charts | https://pub.dev/packages/syncfusion_flutter_charts | 2026-12-03T03:55:50+00:00 | `2b4b1e7d4c74ce60…` |
| pub_syncfusion_license | https://pub.dev/packages/syncfusion_flutter_charts/license | 2026-12-03T03:55:50+00:00 | `5dc7341c656a528f…` |
| rfc8259 | https://www.rfc-editor.org/rfc/rfc8259.txt | 2026-12-03T03:51:14+00:00 | `61a5378f4255c720…` |
| rfc8785 | https://www.rfc-editor.org/rfc/rfc8785.txt | 2026-12-03T03:51:14+00:00 | `63d52294eb0e3f00…` |
| riverpod_offline | https://riverpod.dev/docs/concepts2/offline | 2026-12-03T03:55:50+00:00 | `2ee28d24317bf1ec…` |
| semver | https://semver.org/ | 2026-12-03T03:51:14+00:00 | `1d282f7eb59a4e4d…` |
| sqlite_cli | https://www.sqlite.org/cli.html | 2026-12-03T03:50:16+00:00 | `9d0381b9fd03f4db…` |
| sqlite_conflict | https://www.sqlite.org/lang_conflict.html | 2026-12-03T03:50:15+00:00 | `85cd3841677272e4…` |
| sqlite_fk | https://www.sqlite.org/foreignkeys.html | 2026-12-03T03:50:15+00:00 | `cf9c6701a2bcc3b6…` |
| sqlite_float | https://www.sqlite.org/floatingpoint.html | 2026-12-03T03:50:15+00:00 | `913f9ae141b1b043…` |
| sqlite_json1 | https://www.sqlite.org/json1.html | 2026-12-03T03:50:14+00:00 | `ed4c29cd9b47087c…` |
| sqlite_locrsf | https://www.sqlite.org/locrsf.html | 2026-12-03T03:50:15+00:00 | `17845a23939f6a12…` |
| sqlite_lts | https://www.sqlite.org/lts.html | 2026-12-03T03:56:47+00:00 | `1c8bc5dfbfca0f3c…` |
| sqlite_partialindex | https://www.sqlite.org/partialindex.html | 2026-12-03T03:50:16+00:00 | `7fb393e3454552aa…` |
| sqlite_pragma | https://www.sqlite.org/pragma.html | 2026-12-03T03:50:15+00:00 | `77525dbbe1a645b6…` |
| sqlite_security | https://www.sqlite.org/security.html | 2026-12-03T03:50:16+00:00 | `b9034bba326f3984…` |
| sqlite_strict | https://www.sqlite.org/stricttables.html | 2026-12-03T03:50:15+00:00 | `841b25cc7d557734…` |
| sqlite_transactional | https://www.sqlite.org/transactional.html | 2026-12-03T03:50:16+00:00 | `3d6a66c925d32e66…` |
| sqlite_trigger | https://www.sqlite.org/lang_createtrigger.html | 2026-12-03T03:50:15+00:00 | `e9fee81d281f5bb8…` |
| sqlite_vacuum | https://www.sqlite.org/lang_vacuum.html | 2026-12-03T03:50:15+00:00 | `740f02ade00626f5…` |
| sqlite_wal | https://www.sqlite.org/wal.html | 2026-12-03T03:50:14+00:00 | `f3467b530b883d4a…` |
| syncfusion_community | https://www.syncfusion.com/products/communitylicense | 2026-12-03T03:55:51+00:00 | `9b13a00aefeff582…` |
