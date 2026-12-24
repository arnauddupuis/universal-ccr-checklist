// Copyright 2026 Arnaud Dupuis
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

// The text of the disclaimer as the content sheet of the application's texts
// gives it, read from the sheet at each run, never copied here.
import 'dart:io';

/// The sheet of the application's texts, relative to the root of the
/// project, where the tests run.
const String appTextsSheet = 'docs/content/app-texts.md';

/// The text of block TX1 of
/// docs/content/app-texts.md: the proposal for the text of the disclaimer
/// (REQUIREMENTS.md, line 11: "It must say so in a disclaimer. I validate a
/// proposal for its text."), its four statements kept by Arnaud (question Q1
/// of the sheet: "Keep all of them. I think it's enough."). A draft until
/// his "ok" on its `Arnaud:` line.
///
/// Read between the quotes of the one `- Text:` line of the block; throws
/// when the block or that line is not found.
String disclaimerTextOfTx1() {
  final lines = File(appTextsSheet).readAsLinesSync();
  final at = lines.indexOf('### Text TX1');
  if (at < 0) {
    throw StateError('$appTextsSheet: no block TX1');
  }
  final block = lines.skip(at + 1).takeWhile((l) => !l.startsWith('### '));
  final texts = [
    for (final line in block)
      if (line.startsWith('- Text: "') && line.endsWith('"'))
        line.substring('- Text: "'.length, line.length - 1),
  ];
  if (texts.length != 1 || texts.single.contains('"')) {
    throw StateError('$appTextsSheet: TX1 has not one quoted Text line');
  }
  return texts.single;
}
