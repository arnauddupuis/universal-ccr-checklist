// "At least" its level in the view of a run and in its record (decision
// D37 (c); docs/step-7/rules.md, 2.4.4): a warning beside an entry not
// judged with `wouldRaise`, about the same thing judged, reads "at least"
// its level, with the question, and the entry is not drawn a second time;
// a recorded row of such a limit reads the same in the record. No shipped
// file has a limit decided in part today, so this runs on the INVENTED
// files "F" and "trial" of docs/step-7/rules.md, section 3, with row R5.7
// of its tables: V3's limit with its level undecided (trial.Q25), V3 = 6.0.
// TEST FIXTURES, INVENTED: every file, number, date and name here.
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/database_runs_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/seeding.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';

import '../../rules/support/trial.dart' as trial;
import '../db/support.dart' show openIn, testFolder;
import 'support.dart';

void main() {
  test('a warning whose level the sheet left open reads "at least" its '
      'level with the question, in the view of the run and in its record, '
      'and the entry not judged is not drawn twice (rules.md, R5.7)', () async {
    final files = trial.Trial()
      ..v3Limits = [
        BoundLimit(
          level: const Undecided('trial.Q25'),
          side: const Known(LimitSide.low),
          numberRaises: const Known(false),
          number: Known(trial.n('6.35')),
          unit: const Known(FormatUnit.volts),
          printed: '(>6.35V)',
          sources: trial.src(SourceKind.printed),
        ),
      ];
    final store = await openIn(testFolder());
    addTearDown(store.close);
    final content = decodeShippedFiles(trialFiles(files));
    await seedShippedContent(store, content);
    final model = (await store.models()).singleWhere(
      (m) => m.modelKey == 'trial',
    );
    final unit = await store.addUnit(
      db.NewUnit(modelId: model.id, name: 'Invented unit', cellCount: 4),
    );
    final type = (await store.cellTypes())
        .singleWhere((t) => t.typeKey == 'cell-types.CT21')
        .id;
    final day = CalendarDate(2024, 6, 15);
    for (var p = 1; p <= 4; p++) {
      await store.addCell(
        db.NewCell(
          unitId: unit,
          cellTypeId: type,
          position: p,
          installationDate: CalendarDate(2024, 6, 1),
        ),
      );
    }
    final list = (await store.definitionsOf(model.id))
        .singleWhere((d) => d.definitionKey == 'trial.L1')
        .id;
    final runs = DatabaseRunsRepository(database: store, content: content);
    final started = await runs.start(
      unitId: unit,
      definitionId: list,
      date: day,
      time: ClockTime(8, 0),
    );
    final id = (started as RunStarted).runId;
    RunValueSlot slot(RunView view) => view.rows
        .singleWhere((r) => r.key == 'trial.R3')
        .values
        .single
        .slots
        .single;
    var view = (await runs.run(id) as RunOpened).view;
    await runs.saveNumber(
      id,
      slot(view).target!,
      number: trial.n('6.0'),
      typedText: null,
      typedIn: const RunUnitOfFile(FormatUnit.volts),
    );
    view = (await runs.run(id) as RunOpened).view;
    final shown = slot(view).judgements;
    expect(shown, hasLength(1));
    final atLeast = shown.single as RunWarningAtLeast;
    expect(atLeast.warning.level, WarningLevel.info);
    expect(atLeast.warning.limit.key, 'trial.V3#limits[0]');
    expect(atLeast.mayBeHigher, [const WaitsFor('trial.Q25')]);
    expect(view.hasCriticalWarning, isFalse);
    for (final row in view.rows) {
      for (final j in row.judgements) {
        expect(
          j,
          isNot(
            isA<RunNotJudged>().having(
              (n) => n.entry.why,
              'why',
              const WaitsFor('trial.Q25'),
            ),
          ),
        );
      }
    }

    expect(await runs.abort(id), const RunAborted(reasonKept: true));
    final record = (await runs.record(id) as RecordOpened).record;
    expect(slot(record.view).judgements, [atLeast]);
  });
}
