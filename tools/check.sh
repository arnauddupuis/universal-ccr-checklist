#!/bin/bash
# tools/check.sh: the only meaning of "it passes" (plan, "How step 7 is run").
# Prints PASS and exits 0, or prints "FAIL: <the command that failed>" and exits 1.
# It takes no option: nobody may skip a part of it.
set -euo pipefail
cd "$(dirname "$0")/.."

F=/home/arnaud/Local_Installs/flutter/bin/flutter
D=/home/arnaud/Local_Installs/flutter/bin/dart
APPLICATION_ID=io.github.arnauddupuis.universalccrchecklist   # REQUIREMENTS.md, "Name"

trap 'echo "FAIL: $BASH_COMMAND"' ERR
step() { echo "== $*"; }

step "the application ID, permanent after the first upload to Play"
# Facts of the project that no test of the code can prove: PLAT-26 (the application ID), PLAT-02 (the
# minimum Android version), PLAT-25 (the name under the icon), PLAT-06 (the licence), PLAT-29 (the
# copyright owner; where the notice must appear is question U11) and PLAT-01 (a Flutter project, with
# no ios folder until the port starts).
grep -q "applicationId = \"$APPLICATION_ID\"" android/app/build.gradle.kts
grep -q "namespace = \"$APPLICATION_ID\"" android/app/build.gradle.kts
grep -q "minSdk = 34" android/app/build.gradle.kts
grep -q "targetSdk = 36" android/app/build.gradle.kts
grep -q "compileSdk = 37" android/app/build.gradle.kts
grep -q 'android:label="CCR Checklist"' android/app/src/main/AndroidManifest.xml          # REQUIREMENTS.md, "Name"
grep -q 'android:enableOnBackInvokedCallback="true"' android/app/src/main/AndroidManifest.xml
grep -q "Apache License" LICENSE                                                           # REQUIREMENTS.md, "License"
grep -q "Copyright Arnaud Dupuis" README.md                                               # REQUIREMENTS.md, "License"
test ! -e ios

step "the tools the plan names: Flutter 3.50.1 and Dart 3.14.0"
"$F" --version --machine | python3 -I -c 'import json,sys; d=json.load(sys.stdin); v=(d["frameworkVersion"], d["dartSdkVersion"]); print(*v); sys.exit(0 if v==("3.50.1", "3.14.0") else 1)'

step "the reading of REQUIREMENTS.md follows the file, and the documents generated from it are current"
python3 -I tools/requirements-reading/reading.py check docs/step-7/requirements-reading.json > /dev/null
python3 -I tools/requirements-reading/reading.py render docs/step-7/requirements-reading.json docs/step-7/requirements-reading.md > /dev/null
python3 -I tools/step5-plan/generate.py > /dev/null
git diff --quiet -- docs/step-7/requirements-reading.md docs/step-5/requirements-coverage.md docs/step-5/question-map.md docs/step-5/sidewinder-merge-worksheet.md

step "content sheets (gate 1): the tests of the script, then every sheet of docs/content"
python3 -I -B -m unittest discover -s tools/content/tests
# Every sheet is checked, also after one fails, so that one run lists the failures of all of them.
sheets_ok=0
for sheet in docs/content/*.md; do
  [ -e "$sheet" ] || continue
  case "$(basename "$sheet")" in FORMAT.md | VALIDATIONS.md) continue ;; esac
  python3 -I tools/content/sheet.py check "$sheet" || sheets_ok=1
done
test "$sheets_ok" = 0

step "the gates already met still hold: every requirement of those milestones has its proof"
DONE="$({ grep -v '^#' tools/gates-done.txt || true; } | tr '\n' ' ')"   # grep exits 1 when the list is empty
if [ -n "${DONE// /}" ]; then
  # shellcheck disable=SC2086
  python3 -I tools/gate.py $DONE > /dev/null
fi

step "packages, exactly the versions of pubspec.lock"
"$F" pub get --enforce-lockfile > /dev/null

if [ -f l10n.yaml ]; then
  step "translations: generated, and every text exists in the five languages"
  mkdir -p build
  "$F" gen-l10n > /dev/null
  test "$(jq 'length' build/untranslated.json)" = "0"
fi

DIRS="lib test"
if [ -d integration_test ]; then DIRS="$DIRS integration_test"; fi

step "format"
# shellcheck disable=SC2086
"$D" format --output=none --set-exit-if-changed $DIRS

step "analysis, infos and warnings are fatal"
"$F" analyze

step "unit and widget tests"
mkdir -p build
"$F" test --coverage --file-reporter json:build/test-report.json

step "coverage"
python3 -I tools/coverage.py 85 coverage/lcov.info

if [ -d integration_test ]; then
  step "integration tests on the Linux target"
  # The Linux plugins keep their files under XDG_DATA_HOME: a folder per run, so that two checkouts
  # running this script at the same time cannot touch each other's files, nor the files of an
  # application installed on this machine.
  DATA_HOME="$(mktemp -d)"
  XDG_DATA_HOME="$DATA_HOME" xvfb-run -a "$F" test integration_test -d linux
  rm -rf "$DATA_HOME"
fi

echo PASS
