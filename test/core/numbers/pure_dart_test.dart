// lib/core/numbers must stay pure Dart, so that a command-line tool, for
// example a checker of the decimal strings of the data files, can use it
// with `dart run`. The review of wave 1 found an import of Flutter there.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('no file of lib/core/numbers imports Flutter or dart:ui', () {
    final files = Directory('lib/core/numbers')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();
    expect(files, isNotEmpty);
    final forbidden = RegExp(
      r'''^\s*(import|export)\s+['"](package:flutter|dart:ui)''',
      multiLine: true,
    );
    for (final file in files) {
      expect(
        forbidden.hasMatch(file.readAsStringSync()),
        isFalse,
        reason: file.path,
      );
    }
  });
}
