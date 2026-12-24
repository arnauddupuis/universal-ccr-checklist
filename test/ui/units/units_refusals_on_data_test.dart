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

// The refusals, the archive and the bringing back of a unit on a REAL
// database in a temporary folder of this machine (decision D56 (i); the
// review wave-3-review-i-units.md, 2): the database is seeded from the
// INVENTED files of test/data/repositories/support.dart (trialFiles: the
// model "trial", which allows two numbers of cells), a checklist is
// started and completed by the layer (RunStarter), and each refusal is the
// one the layer gives, said by the screen with the sentence that the diver
// reads, with nothing written.
//
// TEST FIXTURES, INVENTED: the files, the names of the units, the dates of
// the cells and of the checklist, and the day of the clock. No number of
// cells is typed: each is read from the catalogue.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/repositories/catalogue_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/run_starter.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/common/refusal_texts.dart';
import 'package:universal_ccr_checklist/ui/common/write_outcome.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_edit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_view_model.dart';

import '../../data/repositories/support.dart' show trialFiles;
import '../../startup/application_data_test.dart'
    show TemporaryDatabaseLocation;
import '../../startup/start_up_data_test.dart'
    show settleOnData, startOnData, temporaryFolder;
import '../../support/units_fixtures.dart' show scrollTo;

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// TEST FIXTURE: the moment the clock gives, invented.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// TEST FIXTURE: today, the day of [_now].
final CalendarDate _today = CalendarDate(2026, 12, 7);

/// Runs [f] in the real zone, frames pumped until it ends: the database
/// answers there.
Future<T> _run<T>(WidgetTester tester, Future<T> Function() f) async {
  var done = false;
  late T value;
  Object? error;
  unawaited(
    f().then(
      (v) {
        value = v;
        done = true;
      },
      onError: (Object e) {
        error = e;
        done = true;
      },
    ),
  );
  for (var i = 0; i < 3000 && !done; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump();
  }
  expect(done, isTrue, reason: 'the database did not answer');
  final failure = error;
  if (failure != null) throw failure;
  return value;
}

/// A unit of the invented model "trial" of [counts].last cells, with a
/// cell at its last position; the application started on its database.
typedef _Trial = ({
  DatabaseApplicationData data,
  OpenedData opened,
  UnitsRepository units,
  int unitId,
  List<int> counts,
  RunStarter starter,
  int definitionId,
});

Future<_Trial> _trial(WidgetTester tester) async {
  final data = await startOnData(
    tester,
    TemporaryDatabaseLocation(temporaryFolder()),
    trialFiles(),
    clock: _now,
  );
  addTearDown(() async {
    // The screens go first, so that no read runs on a closed database.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(data.close);
  });
  final opened = await _run(tester, data.open);
  final units = await _run(tester, data.units);
  final models = await _run(
    tester,
    () async => (await data.catalogue()).shippedModels(),
  );
  final CatalogueModel trial = models.singleWhere((m) => m.modelKey == 'trial');
  final counts = trial.cellsAllowed.toSet().toList()..sort();
  expect(counts.length, greaterThan(1), reason: 'the invented model');
  final unitId = await _run(
    tester,
    () => units.addUnit(
      modelId: trial.modelId!,
      name: 'Fixture unit',
      cellCount: counts.last,
    ),
  );
  final type = (await _run(tester, units.cellTypesOffered)).first;
  await _run(
    tester,
    () => units.addCell(
      NewCell(
        unitId: unitId,
        cellTypeId: type.id,
        position: counts.last,
        installationDate: CalendarDate(2026, 11, 1),
      ),
    ),
  );
  final definitions = await _run(
    tester,
    () => opened.database.definitionsOf(trial.modelId!),
  );
  return (
    data: data,
    opened: opened,
    units: units,
    unitId: unitId,
    counts: counts,
    starter: RunStarter(database: opened.database, content: opened.content),
    definitionId: definitions.first.id,
  );
}

/// Starts a checklist on the unit of [t]; its number.
Future<int> _startRun(WidgetTester tester, _Trial t) => _run(
  tester,
  () => t.starter.start(
    unitId: t.unitId,
    definitionId: t.definitionId,
    date: CalendarDate(2026, 12, 1),
    origin: db.RunOrigin.app,
  ),
);

bool _unitRead(WidgetTester tester) {
  final title = find.byKey(const Key('unitTitle'));
  if (title.evaluate().isEmpty) return false;
  return !tester.element(title).read<UnitViewModel>().reading &&
      find.byKey(const Key('unitName')).evaluate().isNotEmpty;
}

Future<void> _openUnit(WidgetTester tester, int unitId) async {
  unawaited(
    AppNavigation.openUnit(tester.element(find.byType(HomeScreen)), unitId),
  );
  await settleOnData(tester, until: () => _unitRead(tester));
}

/// Taps [finder], scrolled to first, and lets the database answer: until
/// [until] holds, when it is given.
Future<void> _tap(
  WidgetTester tester,
  Finder finder, {
  bool Function()? until,
}) async {
  await scrollTo(tester, finder);
  await tester.tap(finder);
  await settleOnData(tester, until: until);
}

/// What the box under [key] says, or null.
String? _said(WidgetTester tester, String key) {
  // Also when the box is just under the view: the section of the checklists
  // (task E) made the screen longer.
  final box = find.descendant(
    of: find.byKey(Key(key), skipOffstage: false),
    matching: find.byType(NoticeBox, skipOffstage: false),
    skipOffstage: false,
  );
  return box.evaluate().isEmpty ? null : tester.widget<NoticeBox>(box).text;
}

void main() {
  testWidgets('a checklist in progress: the archive and the deletion of its '
      'unit are refused, each said under its own button with the sentence '
      'of the refusal; the unit stays, not archived', (tester) async {
    final t = await _trial(tester);
    await _startRun(tester, t);
    await _openUnit(tester, t.unitId);
    await scrollTo(tester, find.byKey(const Key('inProgressNotice')));
    expect(find.text(_en.unitInProgressNotice), findsOneWidget);

    await _tap(tester, find.byKey(const Key('archiveUnit')));
    expect(_said(tester, 'archiveOutcome'), _en.refusalRunInProgress);
    expect(_said(tester, 'deleteOutcome'), isNull);

    await _tap(tester, find.byKey(const Key('deleteUnit')));
    await _tap(tester, find.byKey(const Key('confirmDeleteUnit')));
    expect(_said(tester, 'deleteOutcome'), _en.refusalRunInProgress);
    // Each outcome under its own button only.
    expect(_said(tester, 'archiveOutcome'), isNull);
    expect(find.byType(UnitScreen), findsOneWidget);

    final still = await _run(tester, () => t.units.unit(t.unitId, _today));
    expect(still, isNotNull);
    expect(still!.today.unit.archived, isFalse);
  });

  testWidgets('recorded checklists: "Delete the unit" is not offered, the '
      'screen says why, and a deletion asked anyway is refused by the layer '
      'with its sentence; the unit stays', (tester) async {
    final t = await _trial(tester);
    final run = await _startRun(tester, t);
    await _run(tester, () => t.opened.database.completeRun(run));
    await _openUnit(tester, t.unitId);
    await scrollTo(tester, find.byKey(const Key('deleteNotOffered')));
    expect(find.text(_en.unitDeleteNotOffered), findsOneWidget);
    expect(find.byKey(const Key('deleteUnit')), findsNothing);

    // Asked through the view model of the screen, as the button would.
    final model = tester
        .element(find.byKey(const Key('unitTitle')))
        .read<UnitViewModel>();
    expect(await _run(tester, model.delete), isFalse);
    final (action, outcome) = model.lastOutcome!;
    expect(action, UnitAction.delete);
    expect(
      outcome,
      isA<WriteRefused<void>>().having(
        (o) => o.refusal,
        'refusal',
        DiverRefusal.recordedRuns,
      ),
    );
    expect(
      refusalText(_en, DiverRefusal.recordedRuns),
      _en.refusalRecordedRuns,
    );
    expect(await _run(tester, () => t.units.unit(t.unitId, _today)), isNotNull);
  });

  testWidgets('a number of cells below an installed cell is refused, said '
      'under "Save the unit" in the words of a unit; the number stays', (
    tester,
  ) async {
    final t = await _trial(tester);
    await _openUnit(tester, t.unitId);
    await _tap(
      tester,
      find.byKey(const Key('correctUnit')),
      until: () => find.byKey(const Key('saveUnit')).evaluate().isNotEmpty,
    );
    expect(find.byType(UnitEditScreen), findsOneWidget);
    await _tap(tester, find.byKey(ValueKey('count:${t.counts.first}')));
    await _tap(tester, find.byKey(const Key('saveUnit')));
    expect(_said(tester, 'saveOutcome'), _en.unitCountBelowCell);
    expect(find.byType(UnitEditScreen), findsOneWidget);
    final unit = await _run(tester, () => t.units.unit(t.unitId, _today));
    expect(unit!.today.unit.cellCount, t.counts.last);
  });

  testWidgets('archive, then bring back: the day of today is stored and '
      'said; brought back, the unit offers its cells again', (tester) async {
    final t = await _trial(tester);
    await _openUnit(tester, t.unitId);
    await _tap(tester, find.byKey(const Key('archiveUnit')));
    final archived = await _run(tester, () => t.units.unit(t.unitId, _today));
    expect(archived!.today.unit.archivedOn, _today);
    await settleOnData(
      tester,
      until: () =>
          find.byKey(const Key('archivedNotice')).evaluate().isNotEmpty,
    );
    expect(_said(tester, 'archiveOutcome'), isNull);
    await scrollTo(tester, find.byKey(const Key('archivedNotice')));
    expect(find.text(_en.unitArchivedNotice(_today.format())), findsOneWidget);
    expect(find.byKey(ValueKey('changeCell:${t.counts.last}')), findsNothing);

    await _tap(tester, find.byKey(const Key('unarchiveUnit')));
    final back = await _run(tester, () => t.units.unit(t.unitId, _today));
    expect(back!.today.unit.archived, isFalse);
    await settleOnData(
      tester,
      until: () => find.byKey(const Key('archiveUnit')).evaluate().isNotEmpty,
    );
    expect(find.byKey(const Key('archivedNotice')), findsNothing);
    await scrollTo(tester, find.byKey(ValueKey('changeCell:${t.counts.last}')));
    expect(find.byKey(ValueKey('changeCell:${t.counts.last}')), findsOneWidget);
  });
}
