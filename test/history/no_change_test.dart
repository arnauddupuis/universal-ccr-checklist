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

// THE GATE TEST OF THE HISTORY (map of M7, W7): a past checklist can be
// neither modified nor deleted from its record.
//
// - On the record of a completed run and of an aborted run: no tick box
//   that can be touched, no field that takes text, no button but the way
//   back; read by the widgets AND by what a screen reader is given (a
//   control that a screen reader could touch counts).
// - A source test: no file of lib/ui/history names a write of the runs
//   repository or of the queue of writes of the run screen (a save, a
//   completion, an abort, a cancel, a start), read by the analyzer so that
//   a write by any name is seen, and by its words so that no such name
//   appears at all.
//
// The records are TEST FIXTURES, INVENTED (test/history/history_fixtures.dart);
// test/history/history_real_test.dart holds the same check on the records of
// the real repository.
import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart'
    show ExecutableElement, InterfaceElement;
import 'package:analyzer/file_system/overlay_file_system.dart';
import 'package:analyzer/file_system/physical_file_system.dart';
import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter/semantics.dart' show SemanticsAction, SemanticsFlag;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/ui/history/record_screen.dart';

import '../data/repositories/runs_repository_support.dart' show expectQuoted;
import '../data/repositories/wall.dart' show dartSdkPath;
import '../support/app_fixtures.dart';
import '../support/fake_runs_repository.dart';
import 'history_fixtures.dart';

// CHK-14, REQUIREMENTS.md line 175 (the screen half; the layer half is
// proven by test/data/immutability_test.dart and the runs repository).
const chk14 =
    'Once a checklist is marked completed it is immutable: it can be neither '
    'modified nor deleted';
// CHK-37, REQUIREMENTS.md line 173.
const chk37 =
    'An aborted checklist is kept in the history and is immutable like a '
    'completed one.';

/// The writes of the runs repository and of the run screen's queue: what a
/// file of the history never names.
const Set<String> writes = {
  'start',
  'saveRunText',
  'saveDateTime',
  'saveStepState',
  'saveNumber',
  'saveText',
  'saveChoice',
  'saveTimer',
  'complete',
  'abort',
  'cancel',
  'save',
};

/// The classes whose members [writes] are writes of a run.
const Set<String> writers = {
  'RunsRepository',
  'RunRowWrites',
  'RunWriteQueue',
  'RunRowsContext',
};

/// Every control of the screen that a diver or a screen reader can act on,
/// the way back excepted: what is found is a way to change a record.
List<String> controls(WidgetTester tester) {
  final out = <String>[];
  final body = find.descendant(
    of: find.byType(RecordScreen),
    matching: find.byWidgetPredicate((w) => true),
  );
  final bar = find.byType(BackButton);
  bool inBar(Element e) => find
      .descendant(of: bar, matching: find.byElementPredicate((x) => x == e))
      .evaluate()
      .isNotEmpty;
  for (final element in body.evaluate()) {
    if (inBar(element)) continue;
    final w = element.widget;
    switch (w) {
      case EditableText():
        out.add('a field that takes text');
      case Checkbox() || Switch() || Radio<Object?>():
        out.add('a box: ${w.runtimeType}');
      case ButtonStyleButton(:final onPressed?):
        out.add('a button: $onPressed');
      case IconButton(:final onPressed?):
        out.add('an icon button: $onPressed');
      case InkWell(:final onTap?):
        out.add('a touch target: $onTap');
      case GestureDetector(:final onTap?):
        out.add('a touch target: $onTap');
      default:
        break;
    }
  }
  return out;
}

/// What a screen reader could act on, or reads as a field or a box that
/// can be changed, the way back and the scrolling excepted.
List<String> spokenControls(WidgetTester tester) {
  final out = <String>[];
  final back = tester.getSemantics(find.byType(BackButton));
  void visit(SemanticsNode node) {
    if (node.id != back.id) {
      final data = node.getSemanticsData();
      for (final action in [
        SemanticsAction.tap,
        SemanticsAction.longPress,
        SemanticsAction.setText,
        SemanticsAction.increase,
        SemanticsAction.decrease,
      ]) {
        if (data.hasAction(action)) out.add('${node.label}: $action');
      }
      // ignore: deprecated_member_use
      if (data.hasFlag(SemanticsFlag.isTextField)) {
        out.add('${node.label}: a field');
      }
      // ignore: deprecated_member_use
      if (data.hasFlag(SemanticsFlag.hasEnabledState) &&
          // ignore: deprecated_member_use
          data.hasFlag(SemanticsFlag.isEnabled) &&
          // ignore: deprecated_member_use
          data.hasFlag(SemanticsFlag.hasCheckedState)) {
        out.add('${node.label}: an enabled tick box');
      }
    }
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(tester.getSemantics(find.byType(RecordScreen)));
  return out;
}

/// What the files of lib/ui/history name that is a write: by the analyzer
/// (a member of [writers] named in [writes]) and by their words (an
/// identifier that is a write of the repository, whatever it belongs to).
Future<List<String>> writesNamed({
  Map<String, String> overlay = const {},
}) async {
  final root = Directory.current.path;
  final provider = OverlayResourceProvider(PhysicalResourceProvider.INSTANCE);
  for (final MapEntry(key: path, value: text) in overlay.entries) {
    provider.setOverlay('$root/$path', content: text, modificationStamp: 0);
  }
  final collection = AnalysisContextCollection(
    includedPaths: ['$root/lib'],
    resourceProvider: provider,
    sdkPath: dartSdkPath(),
  );
  final files = <String>{
    for (final f in Directory('lib/ui/history').listSync(recursive: true))
      if (f is File && f.path.endsWith('.dart')) f.path,
    ...overlay.keys,
  };
  expect(files, isNotEmpty);
  final found = <String>[];
  try {
    for (final path in files) {
      final session = collection.contextFor('$root/$path').currentSession;
      final result = await session.getResolvedUnit('$root/$path');
      if (result is! ResolvedUnitResult) {
        throw StateError('$path is not read by the analyzer: $result');
      }
      final visitor = _Writes(path);
      result.unit.accept(visitor);
      found.addAll(visitor.found);
      // The words: every identifier of the code (comments are not code).
      for (
        Token? t = result.unit.beginToken;
        t != null && t.type != TokenType.EOF;
        t = t.next
      ) {
        final word = t.lexeme;
        if (t.type == TokenType.IDENTIFIER &&
            word != 'start' &&
            (writes.contains(word) || word.startsWith('save'))) {
          found.add('$path: the word $word');
        }
      }
    }
  } finally {
    await collection.dispose();
  }
  return found;
}

class _Writes extends RecursiveAstVisitor<void> {
  _Writes(this.path);

  final String path;
  final List<String> found = [];

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    final element = node.element;
    if (element is ExecutableElement && writes.contains(element.name)) {
      final owner = element.enclosingElement;
      if (owner is InterfaceElement &&
          [
            owner.name,
            for (final s in owner.allSupertypes) s.element.name,
          ].any(writers.contains)) {
        found.add('$path: ${owner.name}.${element.name}');
      }
    }
    super.visitSimpleIdentifier(node);
  }
}

void main() {
  for (final (state, quote, id) in [
    (RunState.completed, chk14, 'CHK-14'),
    (RunState.aborted, chk37, 'CHK-37'),
  ]) {
    testWidgets('$id "$quote" (the screen half): the record of a run '
        '${state.name} offers no tick box that can be touched, no field that '
        'takes text, no button but the way back, to a finger or to a screen '
        'reader', (tester) async {
      expectQuoted(quote);
      final semantics = tester.ensureSemantics();
      final runs = FakeRunsRepository()
        ..records[fixtureRunId] = RecordOpened(
          fixtureRecord(
            state: state,
            abortReason: state == RunState.aborted ? fixtureAbortReason : null,
            hash: RunHashCheck.differs,
          ),
        );
      await startApp(
        tester,
        storeWithDisclaimerSkipped(),
        data: historyData(runs),
      );
      await openRecord(tester, fixtureRunId);
      // Every row is built (one list that is not lazy): the whole record is
      // read here.
      expect(find.byType(RecordHead), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);
      expect(controls(tester), isEmpty);
      expect(spokenControls(tester), isEmpty);
      // Nothing was asked of the repository but reads.
      expect(runs.calls, isEmpty);
      semantics.dispose();
    });
  }

  test('CHK-14 and CHK-37 (the screen half): no file of lib/ui/history names '
      'a write of a run: a save, a completion, an abort, a cancel or a '
      'start', () async {
    expectQuoted(chk14);
    expectQuoted(chk37);
    expect(await writesNamed(), isEmpty);
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('the source test can fail: a file of the history that completes a '
      'run, or names a save, is found', () async {
    // TEST FIXTURE: a file that is never written on disk.
    const probe = 'lib/ui/history/probe_writes.dart';
    final found = await writesNamed(
      overlay: {
        probe: '''
import '../../data/repositories/runs_repository.dart';
Future<void> probe(RunsRepository runs) async {
  await runs.complete(1);
  final f = runs.start;
}
void saveSomething() {}
''',
      },
    );
    expect(found, contains('$probe: RunsRepository.complete'));
    expect(found, contains('$probe: RunsRepository.start'));
    expect(found, contains('$probe: the word complete'));
    expect(found, contains('$probe: the word saveSomething'));
  }, timeout: const Timeout(Duration(minutes: 3)));
}
