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

// Whether the texts and the fields of a screen have ROOM (decision D72 (c)):
// the tests of the screens checked that nothing overflows, that no text is
// cut, the contrast and the targets, but not that a text has room. On a
// phone the worksheet drew its number field in a column 72 dp wide, so that
// the value typed was not visible in it, and the box of a warning one letter
// per line (docs/step-7/trip-device-look-200-percent.md; the picture
// docs/step-7/trip-device-run/worksheet-100-percent.png). Both checks read
// what is laid out on the screen as it is drawn.
//
// - [expectTextsHaveRoom]: no text that takes more than two lines is
//   narrower than [wordEms] times the size of its letters, or than its own
//   longest word when that word is shorter. Four ems hold about eight
//   letters of Roboto (a letter is about half an em wide on average): a
//   whole common word, in every one of the five languages. Narrower than
//   that, the words of a text are cut in pieces of a few letters, down to
//   one letter per line (the failure seen on the device: the box of an info
//   was about ten pixels wide). A text whose longest word is shorter only
//   needs that word. A box as wide as four ems may still break a long word
//   once (a German or Polish word at 200% on a small phone): that is read,
//   and is let pass. Two lines are let pass too: a short label, a number
//   and its unit, may wrap once without being unreadable.
// - [expectFieldsHaveRoom]: every field that takes a number or a text shows
//   a value such as "10.35" (the shape of a reading of a cell; decision D72
//   (b)) in the style and at the text size it is drawn with, beside its unit:
//   the place where the typed text is drawn is at least as wide as that
//   value. The unit of a number field is drawn beside that place, outside
//   it, and is a text the first check reads.
import 'package:flutter/rendering.dart'
    show RenderEditable, RenderParagraph, kDefaultFontSize;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The value a field must have room for: the shape of a reading of a cell
/// in millivolts, with two decimals (decision D72 (b)). TEST FIXTURE: a
/// shape, not a value of the domain.
const String roomSampleValue = '10.35';

/// The width, in ems of the size of its letters, in which a word fits (the
/// head of this file says why four).
const double wordEms = 4;

/// The texts on the screen that take more than two lines in a box narrower
/// than [wordEms] times the size of their letters (or their longest word,
/// when it is shorter), each said with its width, its lines and the width
/// it needs.
List<String> textsWithoutRoom(WidgetTester tester) {
  final out = <String>[];
  for (final element in find.byType(RichText).evaluate()) {
    final paragraph = element.renderObject;
    if (paragraph is! RenderParagraph || !paragraph.hasSize) continue;
    final text = paragraph.text.toPlainText();
    if (text.trim().isEmpty) continue;
    final width = paragraph.size.width;
    final longest = paragraph.getMinIntrinsicWidth(double.infinity);
    final size = paragraph.textScaler.scale(
      paragraph.text.style?.fontSize ?? kDefaultFontSize,
    );
    final word = longest < size * wordEms ? longest : size * wordEms;
    if (width + 0.5 >= word) continue;
    final tops = <int>{
      for (final box in paragraph.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: text.length),
      ))
        box.top.round(),
    };
    if (tops.length > 2) {
      out.add(
        '"$text": ${tops.length} lines in ${width.toStringAsFixed(1)} px, '
        'it needs ${word.toStringAsFixed(1)} px for a word',
      );
    }
  }
  return out;
}

/// The fields on the screen whose place for the typed text is narrower than
/// [roomSampleValue] in their style, each said with both widths.
List<String> fieldsWithoutRoom(WidgetTester tester) {
  final out = <String>[];
  for (final element in find.byType(EditableText).evaluate()) {
    final state = (element as StatefulElement).state as EditableTextState;
    final RenderEditable editable = state.renderEditable;
    if (!editable.hasSize) continue;
    final widget = element.widget as EditableText;
    final painter = TextPainter(
      text: TextSpan(text: roomSampleValue, style: widget.style),
      textDirection: TextDirection.ltr,
      textScaler: editable.textScaler,
    )..layout();
    final needed = painter.width + editable.cursorWidth;
    painter.dispose();
    final width = editable.size.width;
    if (width + 0.5 < needed) {
      out.add(
        'a field holding "${widget.controller.text}" draws its text in '
        '${width.toStringAsFixed(1)} px, "$roomSampleValue" needs '
        '${needed.toStringAsFixed(1)} px',
      );
    }
  }
  return out;
}

/// Decision D72 (c), (1): no text of more than two lines is narrower than a
/// word of it.
void expectTextsHaveRoom(WidgetTester tester, {String where = ''}) {
  final without = textsWithoutRoom(tester);
  expect(
    without,
    isEmpty,
    reason: '$where: texts drawn one piece of a word per line',
  );
}

/// Decision D72 (c), (2): every field shows a value with its unit.
void expectFieldsHaveRoom(WidgetTester tester, {String where = ''}) {
  final without = fieldsWithoutRoom(tester);
  expect(without, isEmpty, reason: '$where: fields too narrow for a value');
}
