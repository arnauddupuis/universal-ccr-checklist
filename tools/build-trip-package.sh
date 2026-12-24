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

# tools/build-trip-package.sh <folder>: builds the release package of the commit it is run on, with a
# version code that grows along main, and copies it into <folder> (decision D92 (c), round K17).
#
# In this order, and it stops at the first refusal, before anything is built:
#
# 1. The tree must be clean: "git status --short" prints nothing (no change, no file that git does not
#    know), so that the package is the commit and nothing else.
# 2. The generated checklist files must be the generator's (decision D70 (a)): assets/checklists/ is not
#    committed (tools/check.sh writes it), so the generator is run again into a temporary folder and the
#    two folders must hold the same files with the same bytes (what the device-testers did by hand:
#    docs/step-7/trip-release-package-14.md, point 1).
# 3. The version code is the number of commits that are ancestors of HEAD, HEAD included
#    ("git rev-list --count HEAD"). It grows along main: a later commit of main has every earlier commit
#    of main among its ancestors, and itself, so its count is larger; the merge of a round into main has
#    the commits of the round among its ancestors, and itself, so it counts more than the tip of the
#    round. Two commits on two branches can count the same: they get the same version code, which then
#    does not order them. A count below 2 is refused: 1 is the version code of every package built
#    before this script, and of a build made without it.
# 4. "flutter build apk --release --build-number=<version code>". Flutter writes the build number as
#    flutter.versionCode in android/local.properties (flutter_tools of Flutter 3.50.1,
#    lib/src/android/gradle_utils.dart, lines 1228 to 1233; the file is not tracked: android/.gitignore),
#    and android/app/build.gradle.kts gives "versionCode = flutter.versionCode". The version name stays
#    the one of pubspec.yaml. pubspec.yaml is not changed: a build made WITHOUT this script
#    ("flutter build apk --release" alone) still takes the build number of pubspec.yaml,
#    "version: 1.0.0+1", so its version code is 1.
#    android/local.properties KEEPS the last version code this script wrote: a build made with Gradle
#    directly (android/gradlew, or Android Studio), not through "flutter build", reads
#    flutter.versionCode from that file (FlutterPlugin.kt of Flutter 3.50.1, flutter_tools/gradle/src/
#    main/kotlin/FlutterPlugin.kt, lines 146 to 154, "1" only when the file has none), so it takes the
#    version code of the last package built here, whatever its commit (the review of round K17,
#    "Should be corrected" 6). Build a package for a phone with this script only.
# 5. The tree must still be clean after the build: the script changes no tracked file.
# 6. The package is copied to <folder>/universal-ccr-checklist-trip-<short commit>.apk (never over a
#    file that exists), and the commit, the version code, the size and the sha256 are printed.
#
# Build only from main, or from the tip of a round that is then merged into main (docs/step-7/gates.md,
# "The packages for a phone"): a side branch can count more commits than a later commit of main, and
# Android would then refuse that main package over the side one (the review of round K17, "Should be
# corrected" 5). The script does not check the branch.
#
# Run tools/check.sh first: a new checkout has no packages and no generated code. The release is signed
# with the debug keys of this machine, as every trip package before it (android/app/build.gradle.kts).
# FLUTTER names the flutter command (its tests give a fake one).
set -Eeuo pipefail

FLUTTER="${FLUTTER:-/home/arnaud/Local_Installs/flutter/bin/flutter}"

refuse() {
  echo "REFUSED: $*" >&2
  exit 1
}

[ $# -eq 1 ] || { echo "usage: tools/build-trip-package.sh <folder where the package is copied>" >&2; exit 2; }
[ -d "$1" ] || refuse "the folder $1 does not exist"
DEST="$(cd "$1" && pwd)"
cd "$(dirname "$0")/.."

DIRTY="$(git status --short)"
[ -z "$DIRTY" ] || refuse "the tree is not clean (git status --short):
$DIRTY"

COMMIT="$(git rev-parse HEAD)"
SHORT="$(git rev-parse --short=7 HEAD)"
VERSION_CODE="$(git rev-list --count HEAD)"
[ "$VERSION_CODE" -ge 2 ] || refuse "the commit counts $VERSION_CODE ancestors: the version code must be 2 or more"
OUT="$DEST/universal-ccr-checklist-trip-$SHORT.apk"
[ ! -e "$OUT" ] || refuse "$OUT exists already"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
python3 -I -B tools/content/generate.py folder docs/content "$WORK/generated" > "$WORK/generator.log" 2>&1 \
  || { cat "$WORK/generator.log" >&2; refuse "the generator failed on docs/content"; }
[ -d assets/checklists ] || refuse "assets/checklists/ does not exist: run tools/check.sh first"
diff -r -q "$WORK/generated" assets/checklists > "$WORK/diff.txt" 2>&1 \
  || { cat "$WORK/diff.txt" >&2; refuse "assets/checklists/ differs from what the generator gives now (decision D70 (a))"; }

APK=build/app/outputs/flutter-apk/app-release.apk
rm -f "$APK"   # never a package of an earlier build
"$FLUTTER" build apk --release --build-number="$VERSION_CODE"
[ -f "$APK" ] || refuse "the build gave no $APK"

DIRTY="$(git status --short)"
[ -z "$DIRTY" ] || refuse "the build changed the tree (git status --short):
$DIRTY"

cp "$APK" "$OUT"
SHA="$(sha256sum "$OUT" | cut -d ' ' -f 1)"
[ "$SHA" = "$(sha256sum "$APK" | cut -d ' ' -f 1)" ] || refuse "the copy differs from $APK"
echo "commit: $COMMIT"
echo "version code: $VERSION_CODE"
echo "version name: the one of pubspec.yaml ($(grep -m 1 '^version:' pubspec.yaml))"
echo "package: $OUT"
echo "size: $(stat -c %s "$OUT") bytes"
echo "sha256: $SHA"
