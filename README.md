# Universal CCR Checklist

**In development: no version is released, and the checklists are drafts that Arnaud Dupuis has not validated yet. Do not use it for a dive.**

A digital pre-dive checklist for Closed Circuit Rebreather (CCR) divers, as a mobile application: Android first, iOS later.

In the words of [REQUIREMENTS.md](REQUIREMENTS.md) (lines 6 and 7): "The application is a universal digital Closed Circuit Rebreather checklist for technical scuba divers." and ""Universal" means that we are going to ship the application with a couple of pre-configured checklists but the user can add its own (and even share it through an import/export mechanism)."

> The application does not replace the manufacturer's procedures or proper rebreather training.

(REQUIREMENTS.md, line 11. The application shows this sentence in a disclaimer when it starts, and on its About screen.)

## State of the project

- **In development.** No version is released.
- **The checklists and the texts are drafts** until Arnaud Dupuis validates them, line by line. On a unit that is not validated, the application says so on its screens: "Draft, not validated: do not use it for a dive" (REQUIREMENTS.md, line 32, gives that notice as its example).
- **One unit is drafted today: the Sidewinder**, in the content sheet [docs/content/sidewinder.md](docs/content/sidewinder.md). It is not validated yet. The cell types ([docs/content/cell-types.md](docs/content/cell-types.md)) and the texts that the application writes itself ([docs/content/app-texts.md](docs/content/app-texts.md)) are drafts too.
- The other units that REQUIREMENTS.md names (line 203: the FX CCR, JJ, O2ptima CM, rEvo and Symbios CM) have no content sheet yet.

## What the application does today

Only what the code does now; everything runs on the phone, with no account and no network.

- **Disclaimer:** shown at start with "Do not show anymore" and "Accept" (REQUIREMENTS.md, line 11).
- **Units:** create a unit of a shipped model with its number of cells, edit it, choose the default one, archive it.
- **Cells:** enter the cells of a unit one by one with their dates, change a cell, remove one.
- **Cell age warnings:** on the home screen, during the checklist and as a notification (REQUIREMENTS.md, line 179).
- **Run a checklist** of the drafted unit: a header with the date and the time that can be edited, one scrollable list, each step passed in one touch or marked failed or skipped, values typed with their warnings in place, saved at every change, one checklist in progress at a time.
- **Timers** for the timed steps, with an alert at the end, also when the application is in the background or the phone is locked.
- **The linearity worksheet,** filled at the steps where it belongs, its values computed by the application.
- **Closing a checklist:** the final confirmation, completing, aborting with a reason, cancelling; the reminder lists after a completion and from the unit, with a general timer.
- **Reopening after a pause:** the offer to redo the positive check.
- **History:** the past checklists of a unit, each shown read-only.
- **Settings:** the name of the diver, the units and the default one, the theme, Metric or Imperial, the language, the levels of the cell types, the notifications of the cell reminders, what the phone does at the end of a timer, and the delay of the offer to redo the positive check.
- **About:** the "About" tab of each list (its version and the documents it was made from), and the About screen of the application (its name, its version, the copyright notice and the licence), the last row of the settings.

## Planned

What is not built yet, among it: the creation of a checklist with a wizard, the export and import of a checklist file, the import of a paper checklist from a photo, the statistics, the export and import of the whole database, the other units, and the release on Google Play. The milestones and their order are in the plan, [docs/step-5/plan.md](docs/step-5/plan.md) ("Milestones").

## How the project is organised

- [REQUIREMENTS.md](REQUIREMENTS.md) is the source of truth: what the application must do.
- [docs/content/](docs/content/) holds the content sheets, one per unit, one for the cell types and one for the texts of the application. [docs/content/FORMAT.md](docs/content/FORMAT.md) says how a sheet is written. The checklist files that the application ships are generated from the sheets, never written by hand.
- [docs/step-5/plan.md](docs/step-5/plan.md) is the development plan; [docs/step-7/decisions.md](docs/step-7/decisions.md) records the decisions taken during development, with where each comes from.
- `tools/check.sh` is the one command that says whether the code passes: it prints `PASS` and exits 0, or names the command that failed.

## Building and checking on a developer's machine

- **Flutter 3.50.1 with Dart 3.14.0**, the versions that the plan names ([docs/step-5/plan.md](docs/step-5/plan.md), "Technical choices") and that `tools/check.sh` checks. The script calls Flutter at the path written at its top (`F` and `D`): change those two lines to the path of your own Flutter.
- **Android first:** minimum Android 14.0 (API 34), REQUIREMENTS.md line 31. The integration tests run on the Linux target of Flutter, under `xvfb-run`; `tools/check.sh` also needs `python3` and `jq`.
- **A fresh checkout must run `tools/check.sh` before any analysis, test or build.** Some files are generated and not committed: the checklist files of `assets/checklists/` (generated from the content sheets of `docs/content/` by `tools/content/generate.py`), the translation code of `lib/l10n/` (`flutter gen-l10n`) and the database code (`lib/data/db/*.g.dart`, `test/data/db/generated/`, by drift_dev). Without them the code does not compile, and the application has no checklist.
- Then `flutter build apk --release` builds a package. Its release signing is not set up yet: it is signed with the debug key of the machine.

## Languages

English, French, Spanish, German and Polish. REQUIREMENTS.md, line 38: "English by default, with translations for French, Spanish, German and Polish. The application follows the language of the phone. All the pre-configured checklists are translated for the first version. I validate the English and the French; the other languages are reviewed by independent agents, and the application says in those languages that the translation was not checked by a human diver."

Today every translation is a draft: Arnaud has not validated the English or the French texts yet, and the reviews of the Spanish, German and Polish texts are still to come. In Spanish, German and Polish the application already says that the translation was not checked by a human diver.

## Privacy

REQUIREMENTS.md, line 35: "**Offline first:** offline is the main target. Only the Google Drive backup needs a network." The data is kept on the phone (line 58: "The data needs to be saved locally on the device as a sqlite or json database.").

The manifest of the release build, [android/app/src/main/AndroidManifest.xml](android/app/src/main/AndroidManifest.xml), asks for no INTERNET permission; `tools/check.sh` fails if it does. It declares two permissions itself: to set the cell reminders again after the phone restarts (`RECEIVE_BOOT_COMPLETED`) and to ring the end of a timer at an exact time (`SCHEDULE_EXACT_ALARM`). The notification library adds two to the package that is built: to show notifications (`POST_NOTIFICATIONS`) and to vibrate (`VIBRATE`). The device report of the last package lists all four, and no INTERNET permission ([docs/step-7/trip-release-package-19.md](docs/step-7/trip-release-package-19.md), "the build by the script"). The debug and profile manifests keep the INTERNET permission that the Flutter development tools need.

## Licence and copyright

Licence: Apache 2.0, see [LICENSE](LICENSE). Copyright Arnaud Dupuis.

The copyright notice, "Copyright 2026 Arnaud Dupuis", is in [NOTICE](NOTICE), on the About screen of the application, and at the top of the source files with the Apache License header (`tools/license_headers.py` writes it and says which kinds of files it covers; `tools/check.sh` fails on a covered file without it).
