#!/bin/bash
# Copyright 2026 Arnaud Dupuis
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# tools/check.sh: the only meaning of "it passes" (plan, "How step 7 is run").
# Prints PASS and exits 0, or prints "FAIL: <the command that failed>" and exits 1.
# It takes no option: nobody may skip a part of it.
#
# A requirement number written after a command, as in "# PLAT-06", says that this command is the proof
# of that requirement: tools/gate.py reads it there, and only there.
set -Eeuo pipefail
cd "$(dirname "$0")/.."

F=/home/arnaud/Local_Installs/flutter/bin/flutter
D=/home/arnaud/Local_Installs/flutter/bin/dart
APPLICATION_ID='io\.github\.arnauddupuis\.universalccrchecklist'   # REQUIREMENTS.md, "Name"; a regular expression
GRADLE=android/app/build.gradle.kts
MANIFEST=android/app/src/main/AndroidManifest.xml

DATA_HOME=""
trap 'echo "FAIL: $BASH_COMMAND"; exit 1' ERR
trap '[ -z "$DATA_HOME" ] || rm -rf "$DATA_HOME"' EXIT
step() { echo "== $*"; }

# only <file> <start of the line> <the whole line>: one line of the file, and only one, starts that
# way (after spaces), and it is exactly that line. Both are extended regular expressions.
only() {
  [ "$(grep -Ec "^[[:space:]]*$2" "$1")" = 1 ]
  grep -Eqx "[[:space:]]*$3" "$1"
}
# same_after <command...> -- <file...>: the command leaves these files exactly as they were. Used for
# files that a tool regenerates: a stale or hand-edited one fails here, whatever git knows of it.
same_after() {
  local cmd=() before
  while [ "$1" != "--" ]; do cmd+=("$1"); shift; done; shift
  before="$(sha256sum "$@")"
  "${cmd[@]}" > /dev/null
  [ "$before" = "$(sha256sum "$@")" ]
}
mkdir -p build

step "facts of the project that no test of the code can prove"
only "$GRADLE" 'applicationId[[:space:]]*=' "applicationId = \"$APPLICATION_ID\""          # PLAT-26
only "$GRADLE" 'namespace[[:space:]]*=' "namespace = \"$APPLICATION_ID\""                  # PLAT-26
only "$GRADLE" 'minSdk[[:space:]]*=' 'minSdk = 34'                                           # PLAT-02
only "$GRADLE" 'targetSdk[[:space:]]*=' 'targetSdk = 36'
only "$GRADLE" 'compileSdk[[:space:]]*=' 'compileSdk = 37'
only "$MANIFEST" 'android:label=' 'android:label="CCR Checklist"'                            # PLAT-25
only "$MANIFEST" 'android:enableOnBackInvokedCallback=' 'android:enableOnBackInvokedCallback="true"'
grep -q "Apache License" LICENSE                                                             # PLAT-06
grep -q "Copyright Arnaud Dupuis" README.md              # PLAT-29
# Where the notice appears, with which year: Arnaud's answer to question U11 (docs/step-7/questions-for-arnaud.md,
# 2026-12-23), "both, starting 2026, yes for the Apache header": the NOTICE file, whose copyright line the
# About screen of the application shows (test/ui/about/application_about_screen_test.dart) and the header of
# every source file repeats (the step below).
only NOTICE 'Copyright ' 'Copyright 2026 Arnaud Dupuis'                                      # PLAT-29
test ! -e ios                                             # PLAT-01: no ios folder until the port starts
# PLAT-07, offline first ("Only the Google Drive backup needs a network", and the first version has no Drive
# sign-in): the manifest of the release asks for no network permission. The debug and profile manifests
# keep the one that the Flutter tools need. The merged manifest of a release build, with what the plugins
# add, is read on a built package by the device run of each gate that has one (docs/step-7/gates.md).
# Written as an "if": bash does not stop on a command that is negated with "!", whatever its result.
if grep -q 'android.permission.INTERNET' "$MANIFEST"; then echo "the manifest of the release asks for a network permission"; false; fi   # PLAT-07
# The cell reminders (decision D41; docs/step-7/reviews/m4/review-c-notifications.md) and the timer alerts
# (decision D63 (f)): the manifest of the release asks for two permissions, the one that sets the reminders
# again after a restart of the phone and the one of the alarms at an exact time that the diver grants
# (SCHEDULE_EXACT_ALARM, never USE_EXACT_ALARM: docs/step-5/research/uiux.md, F6.12), in that order, and
# for no other; it declares the two receivers of the notification plugin and no other, neither exported;
# and the only exported component is the activity of the launcher. A line added to the manifest fails here
# until this script says why it is there.
[ "$(grep -c 'uses-permission' "$MANIFEST")" = 2 ]
[ "$(grep -o '<uses-permission[^>]*>' "$MANIFEST" | tr -d ' ' | tr '\n' ' ')" = '<uses-permissionandroid:name="android.permission.RECEIVE_BOOT_COMPLETED"/> <uses-permissionandroid:name="android.permission.SCHEDULE_EXACT_ALARM"/> ' ]
[ "$(grep -c '<receiver' "$MANIFEST")" = 2 ]
[ "$(grep '<receiver' "$MANIFEST" | grep -c 'android:exported="false"')" = 2 ]
[ "$(grep -c 'com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"' "$MANIFEST")" = 1 ]
[ "$(grep -c 'com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver"' "$MANIFEST")" = 1 ]
if grep -q '<service\|<provider\|<activity-alias' "$MANIFEST"; then echo "the manifest of the release declares a component that this script does not know"; false; fi
[ "$(grep -c 'android:exported="true"' "$MANIFEST")" = 1 ]

step "the Apache header in every source file (question U11: \"yes for the Apache header\")"
# The part of PLAT-29 that Arnaud's answer to U11 settles: every source file carries the notice of the
# appendix of LICENSE with the copyright line of NOTICE. The tests of the script, then its "check" mode, which
# lists every covered file without the header (the kinds covered and left out are in the script) and fails.
# Run before the tests, which plant files of their own under lib/ for a while.
python3 -I -B -m unittest discover -s tools/tests
python3 -I -B tools/license_headers.py check                                                # PLAT-29

step "the tools the plan names: Flutter 3.50.1 and Dart 3.14.0"
"$F" --version --machine | python3 -I -c 'import json,sys; d=json.load(sys.stdin); v=(d["frameworkVersion"], d["dartSdkVersion"]); print(*v); sys.exit(0 if v==("3.50.1", "3.14.0") else 1)'   # PLAT-01

step "the reading of REQUIREMENTS.md follows the file, and the documents generated from it are current"
python3 -I tools/requirements-reading/reading.py check docs/step-7/requirements-reading.json
same_after python3 -I tools/requirements-reading/reading.py render docs/step-7/requirements-reading.json docs/step-7/requirements-reading.md -- docs/step-7/requirements-reading.md
same_after python3 -I tools/step5-plan/generate.py -- docs/step-5/requirements-coverage.md docs/step-5/question-map.md docs/step-5/sidewinder-merge-worksheet.md

step "content sheets (gate 1): the tests of the script, then every sheet of docs/content"
python3 -I -B -m unittest discover -s tools/content/tests
# Every sheet is checked, also after one fails, so that one run lists the failures of all of them.
sheets_ok=0
for sheet in docs/content/*.md; do
  [ -e "$sheet" ] || continue
  case "$(basename "$sheet")" in FORMAT.md | VALIDATIONS.md) continue ;; esac
  python3 -I -B tools/content/sheet.py check "$sheet" || sheets_ok=1
  # The reading copy that Arnaud reads, when one is kept, must be the one the sheet gives today.
  view="docs/step-7/views/$(basename "$sheet" .md).view.md"
  if [ -f "$view" ]; then
    same_after python3 -I -B tools/content/sheet.py view "$sheet" "$view" -- "$view" || { echo "stale reading copy: $view"; sheets_ok=1; }
  fi
done
test "$sheets_ok" = 0

step "checklist files (gate 1): generated from every sheet of docs/content, never written by hand"
# One file per sheet in assets/checklists/ (not committed: docs/step-7/checklist-format.md, "The generator"),
# so a shipped file can never differ from its sheet. The folder is emptied first; every sheet is tried, and a
# sheet that cannot be generated fails this step. test/data/format/draft_sheets_test.dart decodes the files.
python3 -I -B tools/content/generate.py folder docs/content assets/checklists

step "gate 2: no numeric literal in the folder that holds the rules (docs/step-7/rules.md, 2.7)"
# The lint itself, then its tests; its exceptions are written in the script, each with its reason. A
# command that fails stops this script: neither is negated.
python3 -I -B tools/lint/no_numeric_literals.py lib/rules
python3 -I -B -m unittest discover -s tools/lint/tests

step "the script that builds a trip package (decision D92 (c)): its tests, on throwaway repositories"
# Its refusals (a tree that is not clean, generated checklist files that differ from the generator's) and
# the version code it computes; the real build is run by the device-tester, never here.
python3 -I -B -m unittest discover -s tools/trip-package/tests

step "the gates already met still hold: every requirement of those milestones has its proof"
test -f tools/gates-done.txt
DONE="$({ grep -v '^#' tools/gates-done.txt || [ $? -eq 1 ]; } | tr '\n' ' ')"   # grep exits 1 when the list is empty
if [ -n "${DONE// /}" ]; then
  # shellcheck disable=SC2086
  python3 -I tools/gate.py $DONE > build/gate.txt || { cat build/gate.txt; false; }
fi

step "packages, exactly the versions of pubspec.lock"
same_after "$F" pub get --enforce-lockfile -- pubspec.lock

step "the database: its generated code, and the schema of each version kept in drift_schemas/"
# The steps of the migrations, from the schema of each version kept in drift_schemas/ (not committed:
# "Adding a schema version" in docs/step-7/database.md); app_database.dart imports them.
"$D" run drift_dev schema steps drift_schemas/app_database/ lib/data/db/schema_versions.g.dart > /dev/null
# The code of lib/data/db/schema.drift (docs/step-7/database.md). Its log is shown only when it fails.
"$D" run build_runner build > build/build_runner.log 2>&1 || { cat build/build_runner.log; false; }
# The schema of the current version must be the one kept for it: a change of the schema is a new
# version, kept with its migration and its test ("Adding a schema version" in docs/step-7/database.md).
rm -rf build/schema-dump
"$D" run drift_dev schema dump lib/data/db/app_database.dart build/schema-dump/ > /dev/null
for dumped in build/schema-dump/*.json; do
  cmp "$dumped" "drift_schemas/app_database/$(basename "$dumped")" || { echo "the schema changed: add a version, see docs/step-7/database.md"; false; }
done
# The helpers of the migration tests, one per kept version.
rm -rf test/data/db/generated && mkdir -p test/data/db/generated
"$D" run drift_dev schema generate drift_schemas/app_database/ test/data/db/generated/ > /dev/null

step "translations: generated, and every text exists in the five languages"
"$F" gen-l10n > /dev/null
test "$(jq 'length' build/untranslated.json)" = "0"
python3 -I -c '
import json, pathlib, sys
keys = {p.name: {k for k in json.loads(p.read_text(encoding="utf-8")) if not k.startswith("@")} for p in sorted(pathlib.Path("lib/l10n").glob("app_*.arb"))}
assert len(keys) == 5, sorted(keys)
bad = {n: sorted(k ^ keys["app_en.arb"]) for n, k in keys.items() if k != keys["app_en.arb"]}
print("texts that are not in every language:", bad) if bad else None
sys.exit(1 if bad else 0)'                                                                  # PLAT-13

step "format"
# shellcheck disable=SC2046
"$D" format --output=none --set-exit-if-changed lib test integration_test $(git ls-files '*.dart' ':!lib' ':!test' ':!integration_test')

step "analysis, infos and warnings are fatal"
"$F" analyze

step "unit and widget tests, none skipped or left out without its name in tools/skipped-tests-allowed.txt"
"$F" test --coverage --file-reporter json:build/test-report.json
python3 -I tools/test_report.py build/test-report.json

step "coverage, with nothing hidden from it inside a source file"
if grep -rn "coverage:ignore" lib --include='*.dart' --exclude='app_localizations*.dart'; then false; fi
python3 -I tools/coverage.py 85 coverage/lcov.info

step "integration tests on the Linux target"
# The Linux plugins keep their files under XDG_DATA_HOME: a folder per run, removed when the script
# ends, so that two checkouts running this script at the same time cannot touch each other's files,
# nor the files of an application installed on this machine. A run that hangs is stopped.
DATA_HOME="$(mktemp -d)"
# The window of the application must open on the virtual display of xvfb-run and nowhere else. In a
# Wayland session GTK connects to the compositor of the desktop first, whatever DISPLAY says, and the
# window then appears on the screen of whoever is working: so the Wayland display is hidden from the
# test and GTK is told to use X11.
XDG_DATA_HOME="$DATA_HOME" timeout 900 env -u WAYLAND_DISPLAY GDK_BACKEND=x11 xvfb-run -a "$F" test integration_test -d linux

echo PASS
