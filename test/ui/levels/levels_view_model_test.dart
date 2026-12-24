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

// The view models of the editor of the levels (lib/ui/levels): the list,
// grouped by the shipped place of each level, read again on a change of the
// levels only; the view model of ONE level, which stops for good once the
// level is gone (decisions D48 (d), D53 (h)), and turns a number equal to
// the shipped one into "back to the shipped value" (decision D44 (n)).
// Every value is a TEST FIXTURE.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/app_day.dart';
import 'package:universal_ccr_checklist/data/repositories/level_editor.dart';
import 'package:universal_ccr_checklist/ui/common/reading_view_model.dart';
import 'package:universal_ccr_checklist/ui/common/write_outcome.dart';
import 'package:universal_ccr_checklist/ui/levels/levels_view_model.dart';

import '../../support/app_fixtures.dart';
import 'level_fixtures.dart';

/// TEST FIXTURE: an invented day.
DateTime _now() => DateTime(2026, 12, 7, 10);

void main() {
  late AppDay day;

  setUp(() => day = AppDay(now: _now)..start());
  tearDown(() => day.dispose());

  group('the list', () {
    testWidgets('groups by the SHIPPED place, in the order of the file, with '
        'the names that the units offer; the limits of a part are read for '
        'the limit of a part only', (tester) async {
      final data = fixtureLevelsData();
      final model = LevelsViewModel(diver: data, day: day, log: RecordingLog());
      unawaited(model.start());
      await tester.pump();
      final view = (model.state as ScreenReady<LevelsView>).data;
      expect(
        [
          for (final g in view.groups)
            '${g.kind.name} ${g.cellTypeKey} ${[for (final r in g.levels) r.id]}',
        ],
        [
          'cellType $fixtureTypeA [1, 2, 3, 4, 5]',
          'cellType $fixtureTypeB [6, 7]',
          'all null [8]',
          'typeNotDecided null [9]',
        ],
      );
      expect(view.groups.first.cellType?.id, 1);
      expect(
        [
          for (final g in view.groups)
            for (final r in g.levels)
              if (r.partLimits != null) r.id,
        ],
        [8],
      );
      expect(view.groups[2].levels.single.partLimits, fixturePartLimits());
      model.dispose();
    });

    testWidgets('reads again on a change of the levels, never on another '
        'area', (tester) async {
      final model = LevelsViewModel(
        diver: fixtureLevelsData(),
        day: day,
        log: RecordingLog(),
      );
      expect(model.concerns(DataChange({DataArea.levels})), isTrue);
      for (final area in DataArea.values.where((a) => a != DataArea.levels)) {
        expect(model.concerns(DataChange({area})), isFalse, reason: '$area');
      }
      model.dispose();
    });

    testWidgets('a level that the application no longer ships is grouped '
        'apart (a guard)', (tester) async {
      final data = fixtureLevelsData();
      final level = fixtureLevels().first;
      data.levelEditor_.all = [
        EditableLevel(stored: level.stored, shipped: null, edit: level.edit),
      ];
      final model = LevelsViewModel(diver: data, day: day, log: RecordingLog());
      unawaited(model.start());
      await tester.pump();
      final view = (model.state as ScreenReady<LevelsView>).data;
      expect(view.groups.single.kind, LevelGroupKind.notShipped);
      model.dispose();
    });
  });

  group('one level', () {
    testWidgets('after "gone", a signal and a new level that takes the same '
        'number show nothing new (decisions D48 (d), D53 (h))', (tester) async {
      final data = fixtureLevelsData();
      final editor = data.levelEditor_;
      final model = LevelViewModel(
        diver: data,
        levelId: 1,
        day: day,
        log: RecordingLog(),
      );
      unawaited(model.start());
      await tester.pump();
      expect(
        (model.state as ScreenReady<LevelReading>).data,
        isA<LevelFound>(),
      );

      editor.all = [
        for (final l in fixtureLevels())
          if (l.stored.id != 1) l,
      ];
      editor.emit(DataChange({DataArea.levels}));
      await tester.pump();
      expect(model.state, isA<ScreenGone<LevelReading>>());
      expect(editor.hasListener, isFalse);

      // A new level takes the number 1, and the database says so.
      final reads = editor.reads;
      editor.all = fixtureLevels();
      editor.emit(DataChange({DataArea.levels}));
      await tester.pump();
      unawaited(model.retry());
      unawaited(model.reload());
      await tester.pump();
      expect(editor.reads, reads);
      expect(model.state, isA<ScreenGone<LevelReading>>());
      model.dispose();
    });

    testWidgets('a number equal to the shipped one, as a value, puts the '
        'level back; another number is the diver\'s', (tester) async {
      final data = fixtureLevelsData();
      final model = LevelViewModel(
        diver: data,
        levelId: 1,
        day: day,
        log: RecordingLog(),
      );
      unawaited(model.start());
      await tester.pump();
      expect(await model.save(fx('7.00')), isA<WriteDone<void>>());
      expect(await model.save(fx('6')), isA<WriteDone<void>>());
      expect(data.levelEditor_.calls, ['backToShipped(1)', 'editNumber(1, 6)']);
      model.dispose();
    });

    testWidgets('a refusal and a level gone are outcomes, never thrown', (
      tester,
    ) async {
      final data = fixtureLevelsData();
      final model = LevelViewModel(
        diver: data,
        levelId: 2,
        day: day,
        log: RecordingLog(),
      );
      unawaited(model.start());
      await tester.pump();
      data.levelEditor_.writeFailure = const DiverRefusedException(
        DiverRefusal.notWholeCount,
      );
      expect(
        await model.save(fx('9')),
        isA<WriteRefused<void>>().having(
          (r) => r.refusal,
          'refusal',
          DiverRefusal.notWholeCount,
        ),
      );
      data.levelEditor_.writeFailure = const DiverRowGoneException(
        DiverRowKind.level,
        2,
      );
      expect(await model.save(fx('9')), isA<WriteGone<void>>());
      model.dispose();
    });

    testWidgets('a read that finds another row gone (another kind, or '
        'another level) is a failed read, never "this level is gone": the '
        'view model does not stop, and reads again (review of task H, fault '
        'M13)', (tester) async {
      for (final other in const [
        DiverRowGoneException(DiverRowKind.unit, 1),
        DiverRowGoneException(DiverRowKind.level, 2),
      ]) {
        final editor = _GoneEditor()
          ..all = fixtureLevels()
          ..gone = other;
        final model = LevelViewModel(
          diver: FixedApplicationData(levelEditor: editor),
          levelId: 1,
          day: day,
          log: RecordingLog(),
        );
        unawaited(model.start());
        await tester.pump();
        expect(
          model.state,
          isA<ScreenReadFailed<LevelReading>>(),
          reason: '$other',
        );
        editor.gone = null;
        unawaited(model.retry());
        await tester.pump();
        expect(
          (model.state as ScreenReady<LevelReading>).data,
          isA<LevelFound>(),
          reason: '$other',
        );
        model.dispose();
      }
    });
  });
}

/// TEST FIXTURE: an editor whose read of a level throws [gone] while it is
/// set, as a layer that finds another row gone would.
class _GoneEditor extends FakeLevelEditor {
  DiverRowGoneException? gone;

  @override
  Future<EditableLevel> level(int levelId) async {
    final error = gone;
    if (error != null) throw error;
    return super.level(levelId);
  }
}
