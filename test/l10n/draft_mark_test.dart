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

// The draft mark of the English texts, held against the sheet where Arnaud
// validates them (decision D115 (c): one Text block of
// docs/content/app-texts.md per key of lib/l10n/app_en.arb, tied by its
// "Key" line; the review of the preparation of the texts wave,
// docs/step-7/reviews/app-texts-1/prep-review.md, S3, kept by decision
// D122 (f) for the assembly of the wave).
//
// The description "@key" of a key of app_en.arb begins with the mark
// "Draft, not validated by Arnaud" (then "." or ":") EXACTLY WHEN the block
// of its key has no "ok" on its "Arnaud:" line. An "ok" is the form that
// docs/content/FORMAT.md ("The `Arnaud:` line and `History:`") accepts and
// that check 37 of tools/content/sheet.py holds: "ok (<date>)" or
// "ok (chat, <date>)". Today no block has one, so every description but the
// exempt one below carries the mark.
//
// WHEN HE WRITES HIS FIRST "ok": this test fails for the key of that block
// until the description of the key in app_en.arb loses its mark. The "ok"
// copied on the sheet and the description without its mark go in the SAME
// commit. Likewise, a block whose "ok" is moved to a "History:" line (the
// block changed, FORMAT.md) makes its key a draft again, and its description
// takes the mark back in that commit. The test reads the English file only:
// the other four languages are drafts until their own validation (decision
// D115 (c) (5): the French after his "ok" on the English).
//
// THE EXEMPT KEY, today one: applicationName. Its description has never
// carried the mark: "The name of the application, the same in every language
// (REQUIREMENTS.md, "Name": ...)". Its text is the name that REQUIREMENTS.md
// gives ("the application is called "Universal CCR Checklist"."), not a text
// that an agent drafted; its block (TX20) gives that sentence as the origin
// of its text ("Origin: REQ"), which the test holds. No requirement of
// REQUIREMENTS.md is proven here.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The mark, as the descriptions of app_en.arb write it, followed by "." or
/// ":".
final _draftMark = RegExp(r'^Draft, not validated by Arnaud[.:]');

/// An "ok" of an "Arnaud:" line (FORMAT.md; sheet.py, `accepted`).
final _ok = RegExp(r'^ok \((chat, )?\d{4}-\d{2}-\d{2}\)$');

/// The keys whose description carries no mark whatever the sheet says, each
/// with the reason above.
const _exempt = {'applicationName'};

/// A Text block of the sheet: its key, its "Arnaud:" line and the origin of
/// its text.
typedef _Block = ({String id, String? arnaud, String? origin});

/// The Text blocks of [sheet] that have a "Key" line, by key, from the parts
/// "## Texts" and "## Interface texts". A key named twice is kept twice, so
/// that the test sees it.
Map<String, List<_Block>> _blocksByKey(String sheet) {
  final out = <String, List<_Block>>{};
  String? id, key, arnaud, origin;
  void close() {
    final (i, k) = (id, key);
    if (i != null && k != null) {
      (out[k] ??= []).add((id: i, arnaud: arnaud, origin: origin));
    }
    id = key = arnaud = origin = null;
  }

  var inText = false;
  for (final line in const LineSplitter().convert(sheet)) {
    if (line.startsWith('## ')) {
      close();
      inText = line == '## Texts' || line == '## Interface texts';
    } else if (line.startsWith('### ')) {
      close();
      if (inText && line.startsWith('### Text ')) {
        id = line.substring('### Text '.length);
      }
    } else if (id != null) {
      if (line.startsWith('- Key: ')) key = line.substring(7).trim();
      if (line.startsWith('- Arnaud:')) arnaud = line.substring(9).trim();
      if (line.startsWith('  - Origin: ') && origin == null) {
        origin = line.substring(12).trim();
      }
    }
  }
  close();
  return out;
}

/// The keys of [arb] whose draft mark disagrees with the "Arnaud:" line of
/// their block in [sheet], each with what is wrong; [exempt] keys must have
/// no mark and a text whose origin is REQUIREMENTS.md.
List<String> _mismatches(
  String sheet,
  Map<String, Object?> arb,
  Set<String> exempt,
) {
  final blocks = _blocksByKey(sheet);
  final out = <String>[];
  for (final key in arb.keys.where((k) => !k.startsWith('@'))) {
    final mine = blocks[key] ?? const [];
    if (mine.length != 1) {
      out.add('$key: ${mine.length} blocks name it, not one');
      continue;
    }
    final block = mine.single;
    final about = arb['@$key'];
    final description = about is Map<String, Object?>
        ? about['description'] as String? ?? ''
        : '';
    final marked = _draftMark.hasMatch(description);
    if (exempt.contains(key)) {
      if (marked) out.add('$key: exempt, but its description has the mark');
      if (!(block.origin ?? '').startsWith('REQ ')) {
        out.add(
          '$key: exempt, but ${block.id} does not take its text from '
          'REQUIREMENTS.md',
        );
      }
      continue;
    }
    final ok = _ok.hasMatch(block.arnaud ?? '');
    if (marked == ok) {
      out.add(
        ok
            ? '$key: ${block.id} has "${block.arnaud}", but its description '
                  'still has the draft mark'
            : '$key: ${block.id} has no "ok", but its description does not '
                  'begin with the draft mark',
      );
    }
  }
  return out;
}

void main() {
  final sheet = File('docs/content/app-texts.md').readAsStringSync();
  final arb = jsonDecode(
    File('lib/l10n/app_en.arb').readAsStringSync(),
  ) as Map<String, Object?>;

  test('every English text carries the draft mark exactly when the block of '
      'its key on the application texts sheet has no "ok"', () {
    expect(arb.keys.where((k) => !k.startsWith('@')), isNotEmpty);
    expect(_mismatches(sheet, arb, _exempt), isEmpty);
  });

  test('every exempt key is a key of app_en.arb', () {
    expect(_exempt.difference(arb.keys.toSet()), isEmpty);
  });

  group('the check can fail', () {
    // TEST FIXTURE, invented for these tests, never a text of the
    // application: a small sheet with one block in each part and the
    // descriptions of their two keys.
    const fixtureSheet = '''
# Content sheet: Sample application texts, invented for the tests

## Texts

### Text TX1
- Key: sampleOne
- Text: "Sample text one, invented for the tests"
  - Origin: PROPOSED
- Arnaud:

## Interface texts

### Text TX2
- Key: sampleTwo
- Text: "Sample text two, invented for the tests"
  - Origin: REQ "a sample sentence, invented for the tests"
- Arnaud: ok (2026-12-08)

## Questions for Arnaud
''';
    Map<String, Object?> fixtureArb(String one, String two) => {
      '@@locale': 'en',
      'sampleOne': 'Sample text one, invented for the tests',
      '@sampleOne': {'description': one},
      'sampleTwo': 'Sample text two, invented for the tests',
      '@sampleTwo': {'description': two},
    };
    const marked = 'Draft, not validated by Arnaud. Invented for the tests.';
    const plain = 'Invented for the tests.';

    test('a draft without "ok" and a validated text without mark pass', () {
      expect(_mismatches(fixtureSheet, fixtureArb(marked, plain), {}), isEmpty);
    });

    test('a block without "ok" whose description has no mark fails', () {
      expect(
        _mismatches(fixtureSheet, fixtureArb(plain, plain), {}),
        hasLength(1),
      );
    });

    test('a block with "ok" whose description keeps the mark fails', () {
      expect(
        _mismatches(fixtureSheet, fixtureArb(marked, marked), {}),
        hasLength(1),
      );
    });

    test('an "ok" in the chat form counts as an "ok"', () {
      final chat = fixtureSheet.replaceFirst(
        '- Arnaud:\n',
        '- Arnaud: ok (chat, 2026-12-08)\n',
      );
      expect(_mismatches(chat, fixtureArb(plain, plain), {}), isEmpty);
    });

    test('a line that is not an "ok" leaves the text a draft', () {
      final other = fixtureSheet.replaceFirst(
        '- Arnaud: ok (2026-12-08)',
        '- Arnaud: change the second word',
      );
      expect(_mismatches(other, fixtureArb(marked, plain), {}), hasLength(1));
      expect(_mismatches(other, fixtureArb(marked, marked), {}), isEmpty);
    });

    test('a key that no block names, or two blocks name, fails', () {
      final none = fixtureSheet.replaceFirst('- Key: sampleTwo\n', '');
      expect(_mismatches(none, fixtureArb(marked, plain), {}), hasLength(1));
      final two = fixtureSheet.replaceFirst(
        '- Key: sampleTwo',
        '- Key: sampleOne',
      );
      expect(_mismatches(two, fixtureArb(marked, plain), {}), isNotEmpty);
    });

    test('an exempt key passes without mark and fails with it, or with a text '
        'that is not from REQUIREMENTS.md', () {
      expect(
        _mismatches(fixtureSheet, fixtureArb(marked, plain), {'sampleTwo'}),
        isEmpty,
      );
      expect(
        _mismatches(fixtureSheet, fixtureArb(marked, marked), {'sampleTwo'}),
        hasLength(1),
      );
      expect(
        _mismatches(fixtureSheet, fixtureArb(plain, plain), {'sampleOne'}),
        hasLength(1),
      );
    });
  });
}
