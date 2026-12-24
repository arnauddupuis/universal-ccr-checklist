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

// The decoder and the encoder of the checklist file format, on the INVENTED
// fixtures of fixtures.dart: what a file can say, the requirements of M2
// that the format carries, the round trip, where a checklist comes from and
// the state of its sheet.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/format/cross_file_check.dart';
import 'package:universal_ccr_checklist/data/format/format_encoder.dart';
import 'package:universal_ccr_checklist/data/format/format_error.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_reader.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/format/model_decoder.dart';
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart';

import 'fixtures.dart';

ModelFile decodeModel(
  Map<String, Object?> json, {
  ChecklistOrigin origin = ChecklistOrigin.shipped,
}) {
  final result = decodeWithFiles(json, origin: origin);
  expect(result.errors, isEmpty);
  return result.file!.file;
}

ChecklistRow rowOf(ModelFile f, String id) => [
  for (final l in f.lists) ...l.headers,
  for (final l in f.lists)
    for (final s in l.sections) ...s.rows,
].singleWhere((r) => r.id == id);

RowValue valueOf(ModelFile f, String id) =>
    [
          for (final l in f.lists) ...l.headers,
          for (final l in f.lists)
            for (final s in l.sections) ...s.rows,
        ]
        .expand((r) => r.values?.valueOrNull ?? const <RowValue>[])
        .singleWhere((v) => v.id == id);

BoundLimit sealedLimit(ModelFile f) =>
    f
            .lists
            .single
            .sections
            .single
            .rows
            .single
            .values!
            .valueOrNull!
            .single
            .limits
            .single
        as BoundLimit;

void main() {
  group('the full invented fixtures', () {
    test('are accepted, with no notice', () {
      final model = decodeWithFiles(fullModelJson());
      expect(model.errors, isEmpty);
      expect(model.notices, isEmpty);
      expect(model.isAccepted, isTrue);
      expect(decodeCellTypesFile(cellTypesJson()).errors, isEmpty);
      expect(decodeAppTextsFile(appTextsJson()).errors, isEmpty);
      expect(decodeWithFiles(sealedModelJson()).errors, isEmpty);
    });

    test('agree with each other across files', () {
      final model = decodeModel(fullModelJson());
      expect(
        checkModelReferences(
          model,
          cellTypes: cellTypesFile(),
          appTexts: appTextsFile(),
        ),
        isEmpty,
      );
      expect(
        checkCellTypesReferences(cellTypesFile(), appTexts: appTextsFile()),
        isEmpty,
      );
    });

    test('round trip: decode(encode(x)) equals x, and encode gives back '
        'the canonical JSON', () {
      for (final json in [fullModelJson(), sealedModelJson()]) {
        final x = decodeModel(json);
        final encoded = encodeModelFile(x);
        expect(deepEquals(copy(encoded), json), isTrue);
        final again = decodeModelFileAlone(
          jsonDecode(formatJsonText(encoded)),
          origin: ChecklistOrigin.shipped,
        ).file!.file;
        expect(again, x);
        expect(again.hashCode, x.hashCode);
      }
      final cells = cellTypesFile();
      expect(
        deepEquals(copy(encodeCellTypesFile(cells)), cellTypesJson()),
        isTrue,
      );
      expect(decodeCellTypesFile(copy(encodeCellTypesFile(cells))).file, cells);
      final texts = appTextsFile();
      expect(
        deepEquals(copy(encodeAppTextsFile(texts)), appTextsJson()),
        isTrue,
      );
      expect(decodeAppTextsFile(copy(encodeAppTextsFile(texts))).file, texts);
    });

    test('the text entry points read the same files', () {
      final model = decodeModelFileText(
        jsonEncode(fullModelJson()),
        origin: ChecklistOrigin.shipped,
        cellTypes: cellTypesFile(),
        appTexts: appTextsFile(),
      );
      expect(model.file!.file, decodeModel(fullModelJson()));
      expect(
        decodeCellTypesFileText(jsonEncode(cellTypesJson())).file,
        decodeCellTypesFile(cellTypesJson()).file,
      );
      expect(
        decodeAppTextsFileText(jsonEncode(appTextsJson())).file,
        decodeAppTextsFile(appTextsJson()).file,
      );
    });

    test('a model built in code with trailing zeros encodes canonical '
        'decimals', () {
      final limit = sealedLimit(decodeModel(sealedModelJson()));
      final widened = BoundLimit(
        level: limit.level,
        side: limit.side,
        numberRaises: limit.numberRaises,
        number: Known(ExactDecimal.parse('3.50')),
        unit: limit.unit,
        sources: limit.sources,
      );
      expect(widened, limit);
      expect(canonicalDecimal(ExactDecimal.parse('3.50')), '3.5');
      expect(canonicalDecimal(ExactDecimal.parse('12.000')), '12');
      expect(canonicalDecimal(ExactDecimal.parse('0.0')), '0');
      expect(
        () => canonicalDecimal(ExactDecimal.parse('-1')),
        throwsArgumentError,
      );
    });
  });

  group('the one entry point of a model file', () {
    test('checks what the file names in the two other files; the decoder '
        'that does not check them is named "alone"', () {
      final json = mutate(
        fullModelJson(),
        r'$.worksheets[0].shows[0]',
        'app-texts.TX999',
      );
      expect(
        decodeModelFileAlone(json, origin: ChecklistOrigin.shipped).isAccepted,
        isTrue,
      );
      final result = decodeWithFiles(json);
      expect(result.isAccepted, isFalse);
      expect(result.errors.single.path, r'$.worksheets[0].shows[0]');
      expect(result.errors.single.id, FormatMessage.textMissingAcross);
      final text = decodeModelFileText(
        jsonEncode(json),
        origin: ChecklistOrigin.shipped,
        cellTypes: cellTypesFile(),
        appTexts: appTextsFile(),
      );
      expect(text.errors.single.id, FormatMessage.textMissingAcross);
    });
  });

  group('the requirements of M2 as the format carries them', () {
    // REQUIREMENTS.md, "Fields", lines 74 to 78, joined.
    test('FIELD-01: "Every field has: a **label** to identify it, a '
        '**question / checklist item** displayed to the user, an **answer**, '
        'which has a type."', () {
      final f = decodeModel(fullModelJson());
      final row = rowOf(f, 'trial.R13');
      final value = valueOf(f, 'trial.V3');
      expect(row.text.single.valueOrNull!['en'], contains('{trial.V3.1}'));
      expect(
        value.label,
        Known<LocalizedText?>(LocalizedText.english('Invented label')),
      );
      expect(value.type, const Known(ValueType.cellMillivoltsInAir));
      // A value without a label of its own says so: a known null.
      expect(valueOf(f, 'trial.V5').label, const Known<LocalizedText?>(null));
    });

    test('FIELD-02: "The answer type is not necessarily a basic type. For '
        'example `O2Cell` can be a type, and that type requires a cell ID. '
        'This is what lets the application know what a value means (which '
        'cell, which battery) for the statistics."', () {
      final f = decodeModel(fullModelJson());
      final cell = valueOf(f, 'trial.V3');
      expect(cell.perCell, isTrue);
      expect(cell.unit, const Known<FormatUnit?>(FormatUnit.millivolts));
      final battery = valueOf(f, 'trial.V2');
      expect(battery.type, const Known(ValueType.battery));
      expect(battery.battery, 'trial.B1');
      expect(f.model.batteries.single.id, 'trial.B1');
      // A cell value of one cell is named in a text by its position in the
      // order of the dive computer.
      expect(
        rowOf(f, 'trial.R14').text.single.valueOrNull!['en'],
        contains('{trial.V3.4}'),
      );
    });

    test('FIELD-03: "each field has a `mandatory` boolean. If a field is '
        'marked mandatory, a value is needed to move forward"', () {
      final f = decodeModel(fullModelJson());
      expect(valueOf(f, 'trial.V3').required, const Known(true));
      expect(valueOf(f, 'trial.V2').required, const Known(false));
      // The tick and the value are two separate flags (plan, "Data model",
      // Step).
      expect(rowOf(f, 'trial.R6').tick, const Known(Tick.mandatory));
      expect(rowOf(f, 'trial.R8').tick, const Known(Tick.optional));
    });

    test('FIELD-08: "some items only apply when the unit is equipped with '
        'specific hardware (the `**` and square brackets of the rEvo '
        'checklist). We need to be able to represent them."', () {
      final f = decodeModel(fullModelJson());
      expect(f.model.options.map((o) => o.id), ['trial.O1', 'trial.O2']);
      expect(
        rowOf(f, 'trial.R6').hardware,
        const Known<Hardware>(AlwaysHardware()),
      );
      expect(
        rowOf(f, 'trial.R8').hardware,
        const Known<Hardware>(OptionHardware('trial.O1', present: false)),
      );
      expect(
        valueOf(f, 'trial.V6').hardware,
        const Known<Hardware>(OptionHardware('trial.O2', present: true)),
      );
      expect(
        valueOf(f, 'trial.V2').limits[1].hardware,
        const Known<Hardware>(OptionHardware('trial.O1', present: true)),
      );
    });

    // Not a proof of a requirement: the database proves it (other task).
    test('the lists of a model are attached to it. In the format, '
        'the lists live in the file of their model and their identifiers '
        'start with its identifier', () {
      final f = decodeModel(fullModelJson());
      expect(f.model.id, 'trial');
      expect(f.lists.every((l) => l.id.startsWith('trial.')), isTrue);
    });

    // Not a proof of a requirement: the database proves it (other task).
    test('a battery of the model is only a name, which battery values '
        'point to', () {
      final f = decodeModel(fullModelJson());
      final battery = f.model.batteries.single;
      expect(battery.props, [battery.id, battery.name]);
      expect(valueOf(f, 'trial.V2').battery, battery.id);
    });

    test('MOD-03: "A model can have several checklists (Assembly, '
        'Pre-dive, Post-dive, etc.), because they address different '
        'moments in the lifecycle of a dive."', () {
      final f = decodeModel(fullModelJson());
      final checklists = f.lists.where(
        (l) => l.kind == const Known(ListKind.checklist),
      );
      // Two lists of kind checklist in one model file, each with its own
      // version, sections and rows.
      expect(checklists.map((l) => l.id), ['trial.L1', 'trial.L4']);
      expect(checklists.map((l) => l.version), [2, 1]);
      expect(checklists.map((l) => l.sections.first.rows.first.id), [
        'trial.R6',
        'trial.R28',
      ]);
    });

    test('MOD-04: "A checklist can be divided into sections (like "Closed '
        'loop", "Open Loop", "Negative", etc.), we need to be able to '
        'represent these sections."', () {
      final f = decodeModel(fullModelJson());
      final sections = f.lists[0].sections;
      expect(sections.map((s) => s.id), ['trial.S1', 'trial.S2']);
      expect(sections[0].title.valueOrNull!['en'], 'Invented section');
      expect(sections[1].title, const Known<LocalizedText?>(null));
    });

    test('MOD-05: "Some models exist in many configurations. The rEvo will '
        'need several variations", as far as the format carries it: a model '
        'file gives the numbers of cells a unit may have and the hardware '
        'options a unit has or not; whether a variation is a model file of '
        'its own is decided on the rEvo sheet', () {
      final f = decodeModel(fullModelJson());
      expect(f.model.cellsAllowed, Known<List<int>>(const [2, 4]));
      expect(f.model.cellsByDefault, const Known(2));
      expect(f.model.options.map((o) => o.id), ['trial.O1', 'trial.O2']);
      // A row and a limit can follow one option.
      expect(
        rowOf(f, 'trial.R8').hardware,
        const Known<Hardware>(OptionHardware('trial.O1', present: false)),
      );
    });
  });

  group('what a sheet leaves undecided', () {
    test('is an explicit marker that names its question, never a value', () {
      final f = decodeModel(fullModelJson());
      expect(f.sheetStatus, SheetStatus.draft);
      expect(f.sources[1].document, const Undecided<LocalizedText>('trial.Q1'));
      expect(
        rowOf(f, 'trial.R9').values,
        const Undecided<List<RowValue>>('trial.Q5'),
      );
      expect(rowOf(f, 'trial.R16').tick, const Undecided<Tick>('trial.Q11'));
      expect(rowOf(f, 'trial.R17').kind, const Undecided<RowKind>('trial.Q13'));
      final v9 = valueOf(f, 'trial.V9');
      expect(v9.type, const Undecided<ValueType>('trial.Q12'));
      expect(v9.unit.isKnown, isFalse);
      expect(v9.unit.valueOrNull, isNull);
      final limit = valueOf(f, 'trial.V6').limits.single as BoundLimit;
      expect(limit.side, const Undecided<LimitSide>('trial.Q9'));
      expect(limit.numberRaises, const Undecided<bool>('trial.Q9'));
      expect(limit.number.valueOrNull, ExactDecimal.parse('8.25'));
    });

    test('a question that is not in a value is named on the model, a list, '
        'a section or a row, in a draft', () {
      final f = decodeModel(fullModelJson());
      expect(f.model.questions, ['trial.Q23']);
      expect(rowOf(f, 'trial.R6').questions, ['trial.Q24', 'trial.Q25']);
      expect(f.lists[0].sections[0].questions, ['trial.Q26']);
      expect(f.lists[0].questions, ['trial.Q27']);
      expect(rowOf(f, 'trial.R7').questions, isEmpty);
    });
  });

  group('the state of the sheet behind a file: sealed, draft or none', () {
    test('a sealed file is sealed, with its fingerprint', () {
      final f = decodeModel(sealedModelJson());
      expect(f.sheetStatus, SheetStatus.sealed);
      expect(f.sheet!.fingerprint, startsWith('sha256:'));
    });

    test('a draft file is a draft', () {
      expect(decodeModel(fullModelJson()).sheetStatus, SheetStatus.draft);
      expect(appTextsFile().sheetStatus, SheetStatus.draft);
      expect(cellTypesFile().sheetStatus, SheetStatus.draft);
    });

    test('a created or an imported file has none, by design', () {
      for (final origin in [
        ChecklistOrigin.created,
        ChecklistOrigin.imported,
      ]) {
        final loaded = decodeWithFiles(userModelJson(), origin: origin).file!;
        expect(loaded.sheetStatus, SheetStatus.none);
        expect(loaded.droppedSheet, isNull);
      }
    });

    test('a file read as shipped without a sheet is refused: it never '
        'counts as validated', () {
      final result = decodeWithFiles(sealedModelJson()..remove('sheet'));
      expect(result.isAccepted, isFalse);
      expect(result.errors.single.id, FormatMessage.sheetMissing);
      expect(result.errors.single.path, r'$');
      // Without its sheet the file is no draft either, so its undecided
      // values are refused too.
      expect(
        decodeAppTextsFile(appTextsJson()..remove('sheet')).errors
            .map((e) => (e.path, e.id)),
        contains((r'$', FormatMessage.sheetMissing)),
      );
      expect(
        decodeCellTypesFile(cellTypesJson()..remove('sheet')).errors
            .map((e) => (e.path, e.id)),
        contains((r'$', FormatMessage.sheetMissing)),
      );
    });

    test('the three states are the only ones', () {
      expect(SheetStatus.values.map((s) => s.wire), [
        'sealed',
        'draft',
        'none',
      ]);
    });
  });

  group('where a checklist comes from', () {
    test('is the caller\'s: an imported file stays imported, its sheet and '
        'its sources are read and not kept, and the notice names the state '
        'dropped', () {
      final result = decodeWithFiles(
        sealedModelJson(),
        origin: ChecklistOrigin.imported,
      );
      expect(result.errors, isEmpty);
      expect(result.file!.origin, ChecklistOrigin.imported);
      expect(result.file!.file.sheet, isNull);
      expect(result.file!.droppedSheet, SheetState.sealed);
      expect(result.notices.map((n) => (n.id, n.path)), [
        (FormatMessage.ignoredSheet, r'$.sheet'),
        (FormatMessage.ignoredSources, r'$'),
      ]);
      expect(result.notices.first.message, contains('"sealed"'));
      expect(sealedLimit(result.file!.file).sources, isEmpty);
      final shipped = decodeWithFiles(sealedModelJson());
      expect(shipped.file!.origin, ChecklistOrigin.shipped);
      expect(shipped.file!.file.sheet!.state, SheetState.sealed);
    });

    test('an imported or created file that said "draft" keeps that mark in '
        'the result', () {
      final json = userModelJson()..['sheet'] = draftSheet('mini.md');
      for (final origin in [
        ChecklistOrigin.created,
        ChecklistOrigin.imported,
      ]) {
        final result = decodeWithFiles(json, origin: origin);
        expect(result.file!.droppedSheet, SheetState.draft);
        expect(result.file!.sheetStatus, SheetStatus.none);
        expect(result.notices.first.id, FormatMessage.ignoredSheet);
        expect(result.notices.first.message, contains('"draft"'));
      }
    });

    test('a created file keeps its sources; its sheet is not kept', () {
      final result = decodeWithFiles(
        sealedModelJson(),
        origin: ChecklistOrigin.created,
      );
      expect(result.errors, isEmpty);
      expect(result.file!.file.sheet, isNull);
      expect(result.notices.map((n) => n.id), [FormatMessage.ignoredSheet]);
      expect(sealedLimit(result.file!.file).sources, [
        const SourceRef(SourceKind.printed, 'invented for the tests'),
      ]);
    });

    test('a source of kind "user" says that the user wrote or changed a '
        'limit, whatever the origin of the checklist', () {
      final json = mutate(
        sealedModelJson(),
        r'$.lists[0].sections[0].rows[0].values[0].limits[0].sources',
        [
          {'kind': 'user'},
        ],
      );
      for (final origin in [ChecklistOrigin.shipped, ChecklistOrigin.created]) {
        final result = decodeWithFiles(json, origin: origin);
        expect(result.errors, isEmpty);
        expect(sealedLimit(result.file!.file).sources, [
          const SourceRef(SourceKind.user),
        ]);
      }
      final imported = decodeWithFiles(json, origin: ChecklistOrigin.imported);
      expect(sealedLimit(imported.file!.file).sources, isEmpty);
      expect(
        valueOf(
          decodeModel(fullModelJson()),
          'trial.V10',
        ).limits.single.sources.single.kind,
        SourceKind.user,
      );
    });

    test('an imported draft loses its markers: they are refused', () {
      final result = decodeWithFiles(
        fullModelJson(),
        origin: ChecklistOrigin.imported,
      );
      expect(result.isAccepted, isFalse);
      expect(result.errors.map((e) => e.kind).toSet(), {
        FormatErrorKind.undecidedOutsideDraft,
      });
    });

    test('a file made by the user needs no source on its limits', () {
      final result = decodeWithFiles(
        userModelJson(),
        origin: ChecklistOrigin.imported,
      );
      expect(result.errors, isEmpty);
      expect(result.notices, isEmpty);
    });
  });

  group('decimals of a typed value (decision D21)', () {
    test('a value carries an optional largest number of decimals', () {
      final f = decodeModel(fullModelJson());
      expect(valueOf(f, 'trial.V2').maxDecimals, 2);
      expect(valueOf(f, 'trial.V10').maxDecimals, 1);
      expect(valueOf(f, 'trial.V3').maxDecimals, isNull);
    });
  });

  group('equal models are encoded to the same bytes', () {
    test('whatever the order of the languages of a text in the file', () {
      final swapped = mutate(fullModelJson(), r'$.model.name', {
        'fr': 'Recycleur inventé',
        'en': 'Invented rebreather',
      });
      final x = decodeModel(swapped);
      final y = decodeModel(fullModelJson());
      expect(x, y);
      expect(
        formatJsonText(encodeModelFile(x)),
        formatJsonText(encodeModelFile(y)),
      );
      expect(
        (encodeModelFile(x)['model']! as Map)['name'],
        isA<Map<String, Object?>>().having((m) => m.keys, 'keys', ['en', 'fr']),
      );
    });

    test('whatever the order of the placeholders of an application '
        'text', () {
      final a = AppTextsFile(
        defaultLanguage: 'en',
        sheet: SheetLink(file: 'app-texts.md', state: SheetState.draft),
        version: 1,
        texts: [
          AppText(
            id: 'app-texts.TX1',
            text: Known(LocalizedText.english('Invented {b} {a}')),
            placeholders: const {'b': 'invented b', 'a': 'invented a'},
          ),
        ],
      );
      final b = AppTextsFile(
        defaultLanguage: 'en',
        sheet: SheetLink(file: 'app-texts.md', state: SheetState.draft),
        version: 1,
        texts: [
          AppText(
            id: 'app-texts.TX1',
            text: Known(LocalizedText.english('Invented {b} {a}')),
            placeholders: const {'a': 'invented a', 'b': 'invented b'},
          ),
        ],
      );
      expect(a, b);
      expect(
        formatJsonText(encodeAppTextsFile(a)),
        formatJsonText(encodeAppTextsFile(b)),
      );
    });
  });

  group('the model is deeply immutable', () {
    test('no list of a decoded model can be changed', () {
      final f = decodeModel(fullModelJson());
      final formula = f.worksheets[1].columns[2].own!.formula!.valueOrNull!;
      expect(
        () => formula.sources.add(const SourceRef(SourceKind.manual)),
        throwsUnsupportedError,
      );
      expect(() => f.model.cellsAllowed.valueOrNull!.add(9), throwsA(anything));
      expect(
        () => rowOf(f, 'trial.R6').values!.valueOrNull!.clear(),
        throwsUnsupportedError,
      );
      expect(
        () => f.lists[1].shownAfter!.valueOrNull!.add('trial.L9'),
        throwsUnsupportedError,
      );
      expect(() => f.model.questions.add('x'), throwsUnsupportedError);
    });

    test('a list given to a constructor is copied', () {
      final counts = [2, 3];
      final after = ['built.L1'];
      final head = ModelHead(
        id: 'built',
        name: Known(LocalizedText.english('Invented')),
        cellsAllowed: Known(counts),
        cellsByDefault: const Known(2),
        options: const [],
        batteries: const [],
      );
      final list = ChecklistList(
        id: 'built.L2',
        title: Known(LocalizedText.english('Invented')),
        kind: const Known(ListKind.reminder),
        version: 1,
        madeFrom: const [],
        shownAfter: Known(after),
        headers: const [],
        sections: const [],
      );
      final hash = head.hashCode;
      counts.add(4);
      after.add('built.L3');
      expect(head.cellsAllowed.valueOrNull, [2, 3]);
      expect(head.hashCode, hash);
      expect(list.shownAfter!.valueOrNull, ['built.L1']);
    });
  });

  group('the classes refuse what the format cannot write', () {
    ExactDecimal d(String s) => ExactDecimal.parse(s);

    test('a formula has exactly one divisor, which is not zero', () {
      expect(() => Formula(dividend: 'x.C1'), throwsArgumentError);
      expect(
        () => Formula(
          dividend: 'x.C1',
          divisorPart: 'x.C2',
          divisorNumber: d('2'),
        ),
        throwsArgumentError,
      );
      expect(
        () => Formula(dividend: 'x.C1', divisorNumber: d('0')),
        throwsArgumentError,
      );
      expect(
        Formula(dividend: 'x.C1', divisorPart: 'x.C2').divisorNumber,
        isNull,
      );
    });

    test('no negative number, and no number past the bounds of a decimal of '
        'the format', () {
      for (final bad in ['-1', '1${'0' * 19}', '0.${'0' * 40}1']) {
        expect(
          () => BoundLimit(
            level: const Known(WarningLevel.info),
            side: const Known(LimitSide.low),
            numberRaises: const Known(false),
            number: Known(d(bad)),
            unit: const Known(FormatUnit.volts),
          ),
          throwsArgumentError,
          reason: bad,
        );
      }
      expect(
        () => ToleranceLimit(
          level: const Known(WarningLevel.info),
          centre: Known(d('-2')),
          distance: Known(d('1')),
          distanceRaises: const Known(false),
          unit: const Known(FormatUnit.volts),
        ),
        throwsArgumentError,
      );
      expect(
        () => ToleranceRule(
          level: const Known(WarningLevel.info),
          first: const Known('x.V1'),
          second: const Known('x.V2'),
          distance: Known(d('-0.5')),
          distanceRaises: const Known(false),
          unit: const Known(FormatUnit.volts),
        ),
        throwsArgumentError,
      );
      expect(
        () => TimedDuration(
          number: Known(d('0')),
          unit: const Known(DurationUnit.seconds),
          kind: const Known(DurationKind.minimum),
          keepGoing: const Known(true),
        ),
        throwsArgumentError,
      );
      expect(() => NumberRuleValue(d('-3')), throwsArgumentError);
      // The largest decimal that fits is accepted.
      expect(
        NumberRuleValue(d('9223372036854775807')).number,
        d('9223372036854775807'),
      );
    });

    test('a fingerprint and a date exactly when the sheet is sealed', () {
      expect(
        () => SheetLink(file: 'x.md', state: SheetState.sealed),
        throwsArgumentError,
      );
      expect(
        () => SheetLink(
          file: 'x.md',
          state: SheetState.draft,
          fingerprint: 'sha256:${'0' * 64}',
          validatedOn: '2026-01-01',
        ),
        throwsArgumentError,
      );
    });

    test('a column has a part or its own keys, never both, never none', () {
      final body = PartBody(filled: const Known(FilledBy.printed));
      expect(
        () => WorksheetColumn(
          id: 'x.C1',
          label: const Known(null),
          part: const Known('cell-types.WP1'),
          own: body,
        ),
        throwsArgumentError,
      );
      expect(
        () => WorksheetColumn(id: 'x.C1', label: const Known(null)),
        throwsArgumentError,
      );
    });

    test('a text only in the languages of the format, with entries that '
        'show something', () {
      expect(() => LocalizedText({'it': 'x'}), throwsArgumentError);
      expect(() => LocalizedText({'en': '\u200B'}), throwsArgumentError);
      expect(() => LocalizedText({'en': '\u202Ex'}), throwsArgumentError);
    });

    test('a text has at least one entry', () {
      expect(() => LocalizedText({}), throwsArgumentError);
    });

    // An invented model file whose texts are all in French but [deep], the
    // label of a value of a row.
    ModelFile frenchFile(String language, Map<String, String> deep) =>
        ModelFile(
          defaultLanguage: language,
          model: ModelHead(
            id: 'x',
            name: Known(LocalizedText({'fr': 'Invent\u00E9'})),
            cellsAllowed: const Known([2]),
            cellsByDefault: const Known(2),
            options: const [],
            batteries: const [],
          ),
          sources: const [],
          worksheets: const [],
          lists: [
            ChecklistList(
              id: 'x.L1',
              title: Known(LocalizedText({'fr': 'Liste invent\u00E9e'})),
              kind: const Known(ListKind.checklist),
              version: 1,
              madeFrom: const [],
              headers: const [],
              sections: [
                Section(
                  id: 'x.S1',
                  title: const Known(null),
                  rows: [
                    ChecklistRow(
                      id: 'x.R1',
                      kind: const Known(RowKind.step),
                      text: [
                        Known(LocalizedText({'fr': 'Invent\u00E9 {x.V1}'})),
                      ],
                      tick: const Known(Tick.optional),
                      values: Known([
                        RowValue(
                          id: 'x.V1',
                          type: const Known(ValueType.text),
                          unit: const Known(null),
                          required: const Known(false),
                          label: Known(LocalizedText(deep)),
                        ),
                      ]),
                      hardware: const Known(AlwaysHardware()),
                    ),
                  ],
                ),
              ],
            ),
          ],
        );

    test('a file has a default language of the format, and every text of it, '
        'however deep, holds that language', () {
      expect(frenchFile('fr', {'fr': '\u00C9tiquette'}).defaultLanguage, 'fr');
      expect(
        () => frenchFile('fr', {'en': 'Invented label'}),
        throwsArgumentError,
      );
      expect(
        () => frenchFile('xx', {'fr': '\u00C9tiquette'}),
        throwsArgumentError,
      );
      expect(
        () => AppTextsFile(defaultLanguage: 'xx', version: 1, texts: const []),
        throwsArgumentError,
      );
    });

    test('a question is named once in each list of questions', () {
      expect(
        () => Section(
          id: 'x.S1',
          title: const Known(null),
          rows: const [],
          questions: ['x.Q1', 'x.Q1'],
        ),
        throwsArgumentError,
      );
      expect(
        () => ModelHead(
          id: 'x',
          name: const Undecided('x.Q1'),
          cellsAllowed: const Undecided('x.Q1'),
          cellsByDefault: const Undecided('x.Q1'),
          options: const [],
          batteries: const [],
          questions: ['x.Q2', 'x.Q1', 'x.Q2'],
        ),
        throwsArgumentError,
      );
      expect(
        Section(
          id: 'x.S1',
          title: const Known(null),
          rows: const [],
          questions: ['x.Q1', 'x.Q2'],
        ).questions,
        ['x.Q1', 'x.Q2'],
      );
      // The blocks of the cell types and texts files (check of the generated
      // files, finding 2).
      const twice = ['cell-types.Q1', 'cell-types.Q1'];
      final makers = <String, Object Function()>{
        'cell type': () => CellType(
          id: 'cell-types.CT1',
          name: const Undecided('cell-types.Q1'),
          kind: const Undecided('cell-types.Q1'),
          questions: twice,
        ),
        'level': () => CellLevel(
          id: 'cell-types.LV1',
          cellType: const Known(null),
          quantity: Quantity.linearity,
          limit: const PartLimit('cell-types.WP1'),
          questions: twice,
        ),
        'definition': () => WorksheetDefinition(
          id: 'cell-types.WD1',
          what: 'x',
          parts: const [],
          questions: twice,
        ),
        // The review of the correction round (generator, "Does not block the
        // merge", 2): the part had no case.
        'part': () => WorksheetPart(
          id: 'cell-types.WP1',
          body: PartBody(filled: const Undecided('cell-types.Q1')),
          questions: twice,
        ),
        'general rule': () => GeneralRule(
          id: 'cell-types.GR1',
          what: 'x',
          value: const Undecided('cell-types.Q1'),
          questions: twice,
        ),
        'application text': () => AppText(
          id: 'app-texts.TX1',
          text: const Undecided('app-texts.Q1'),
          questions: const ['app-texts.Q1', 'app-texts.Q1'],
        ),
      };
      for (final MapEntry(:key, :value) in makers.entries) {
        expect(value, throwsArgumentError, reason: key);
      }
    });

    test('only a file read as shipped keeps its sheet, so nothing else can '
        'say "sealed"', () {
      final sealed = decodeModel(sealedModelJson());
      expect(
        LoadedModelFile(sealed, ChecklistOrigin.shipped).sheetStatus,
        SheetStatus.sealed,
      );
      for (final origin in [
        ChecklistOrigin.imported,
        ChecklistOrigin.created,
      ]) {
        expect(() => LoadedModelFile(sealed, origin), throwsArgumentError);
        final user = decodeWithFiles(userModelJson(), origin: origin).file!;
        expect(
          LoadedModelFile(user.file, origin).sheetStatus,
          SheetStatus.none,
        );
      }
    });
  });

  // Each case below is accepted because no check of FORMAT.md and no line of
  // tools/content/sheet.py refuses it on a sheet (checklist-format.md,
  // "Accepted today, to decide"). Refusing one changes this test and that
  // table together.
  group('accepted today, to decide', () {
    const row15 = r'$.lists[0].sections[0].rows[9]';
    const v2 = r'$.lists[0].sections[0].rows[0].values[0]';
    const w2 = r'$.worksheets[1]';
    final huge = 9223372036854775807;
    final cases = <String, Map<String, Object?>>{
      'a rule of a row whose second is its first': mutate(
        fullModelJson(),
        '$row15.rules[0].second',
        'trial.V5',
      ),
      'a rule of a row whose second is a value of another list': mutate(
        mutate(fullModelJson(), r'$.lists[3].sections[0].rows[0].values', [
          {
            'id': 'trial.V11',
            'type': 'number',
            'unit': 'bar',
            'required': true,
            'label': null,
          },
        ]),
        '$row15.rules[0].second',
        'trial.V11',
      ),
      'a rule of a row whose second is the value of a header': mutate(
        fullModelJson(),
        '$row15.rules[0].second',
        'trial.V1',
      ),
      'a rule of a row between two values of different units': mutate(
        fullModelJson(),
        '$row15.rules[0].second',
        'trial.V2',
      ),
      'a tolerance of a row in another unit than its values': mutate(
        fullModelJson(),
        '$row15.rules[1].unit',
        'V',
      ),
      'a rule of a worksheet between two columns of different units': mutate(
        mutate(fullModelJson(), '$w2.columns[2].holds.unit', 'V'),
        '$w2.columns[2].limits[0].unit',
        'V',
      ),
      'a tolerance of a worksheet in another unit than its columns': mutate(
        fullModelJson(),
        '$w2.rules[1].unit',
        'V',
      ),
      'a rule of a worksheet that compares a column with itself': mutate(
        fullModelJson(),
        '$w2.rules[0].second',
        'trial.C6',
      ),
      'a rule of a worksheet on a column printed already filled': mutate(
        fullModelJson(),
        '$w2.rules[0].second',
        'trial.C5',
      ),
      'a formula whose dividend is its own column': mutate(
        fullModelJson(),
        r'$.worksheets[1].columns[2].formula.dividend',
        'trial.C7',
      ),
      'a formula of a column printed as text': mutate(
        fullModelJson(),
        r'$.worksheets[1].columns[2].formula.dividend',
        'trial.C5',
      ),
      'a column named twice in one fill': mutate(
        fullModelJson(),
        r'$.lists[0].sections[0].rows[7].fills[0].columns',
        ['trial.C1', 'trial.C1', 'trial.C2'],
      ),
      'a key twice in madeFrom': mutate(
        fullModelJson(),
        r'$.lists[0].madeFrom',
        ['KEYA', 'KEYA', 'KEYB', 'KEYC'],
      ),
      'a list twice in shownAfter': mutate(
        fullModelJson(),
        r'$.lists[1].shownAfter',
        ['trial.L1', 'trial.L1'],
      ),
      'two columns of one worksheet on one part': mutate(
        fullModelJson(),
        r'$.worksheets[0].columns[1].part',
        'cell-types.WP1',
      ),
      'hardware on the value of a header row': mutate(
        fullModelJson(),
        r'$.lists[0].headers[4].values[0].hardware',
        'always',
      ),
      'whole numbers without an upper bound': mutate(
        mutate(
          mutate(fullModelJson(), r'$.lists[0].version', huge),
          '$v2.maxDecimals',
          huge,
        ),
        r'$.worksheets[1].columns[2].shown.decimals',
        huge,
      ),
      'a low bound above a high bound of the same level': mutate(
        fullModelJson(),
        '$v2.limits[2]',
        {
          'level': 'warning',
          'side': 'high',
          'numberRaises': false,
          'number': '1',
          'unit': 'V',
          'sources': src(),
        },
      ),
      'two identical limits': mutate(
        fullModelJson(),
        '$v2.limits[2]',
        (fullModelJson()['lists']! as List)
            .cast<Map<String, Object?>>()
            .first
            .let((l) => at(l, r'$.sections[0].rows[0].values[0].limits[0]')),
      ),
      'a brace that opens no placeholder': mutate(
        fullModelJson(),
        r'$.lists[0].sections[0].rows[0].text',
        {'en': 'Check invented battery: {trial.V2} (>1.5V) {'},
      ),
    };
    for (final MapEntry(:key, :value) in cases.entries) {
      test(key, () => expect(decodeWithFiles(value).errors, isEmpty));
    }
  });

  group('the values of the format', () {
    test('compare by value', () {
      expect(LocalizedText({'en': 'a'}), LocalizedText.english('a'));
      expect(LocalizedText({'en': 'a'})['fr'], isNull);
      expect(const Known<int>(1), isNot(const Undecided<int>('x.Q1')));
      expect(deepEquals({'a': 1}, {'b': 1}), isFalse);
      expect(deepEquals([1], [1, 2]), isFalse);
      expect(const Known(3).toString(), contains('3'));
      expect(enumByWire(FileKind.values, 'nothing'), isNull);
      expect(
        Quantity.values.map((q) => q.units).every((u) => u.isNotEmpty),
        isTrue,
      );
      const e = FormatError(r'$', FormatMessage.notJson, 'm');
      expect(e, const FormatError(r'$', FormatMessage.notJson, 'm'));
      expect(const Undecided<int>('x.Q1').toString(), contains('x.Q1'));
      final loaded = decodeWithFiles(sealedModelJson()).file!;
      expect(loaded, decodeWithFiles(sealedModelJson()).file);
      expect(e.toString(), contains('notJson'));
      expect(e.kind, FormatErrorKind.notJson);
      expect(
        e.hashCode,
        const FormatError(r'$', FormatMessage.notJson, 'm').hashCode,
      );
    });

    test('a character of two code units is kept whole, also where a '
        'message cuts a string', () {
      expect(isFormatText('Invented \u{1F642}'), isTrue);
      final cut = cutText('${'x' * 39}\u{1F642}');
      expect(cut, '${'x' * 39}…');
      expect(cutText('\u{1F642}'), '\u{1F642}');
      expect(cutText('a\uDC00'), 'aU+DC00');
    });

    test('a text keeps a joiner, a zero-width space and a direction mark '
        'inside it', () {
      for (final text in ['a\u200Db', 'a\u200Bb', 'a\u200Fb', 'a\nb']) {
        expect(isFormatText(text), isTrue, reason: text);
      }
      for (final text in ['', ' ', '\u200B', '\u200F\u00AD', '\uFEFF']) {
        expect(isFormatText(text), isFalse, reason: text);
      }
    });
  });

  // Decision D47 of docs/step-7/decisions.md: the forms that the answers of
  // Arnaud on the Sidewinder sheet need. Version 1 only grows (D31): the
  // kept files of test/data/format/kept decode and encode as before.
  group('the growth of decision D47', () {
    test('a unit that follows the Metric or Imperial setting is a key of a '
        'number without unit', () {
      final f = decodeModel(fullModelJson());
      final depth = valueOf(f, 'trial.V41');
      expect(depth.type, const Known(ValueType.number));
      expect(depth.unit, const Known<FormatUnit?>(null));
      expect(depth.unitBySetting, UnitBySetting.depth);
      expect(valueOf(f, 'trial.V43').unitBySetting, UnitBySetting.weight);
      // A value without the key has none.
      expect(valueOf(f, 'trial.V5').unitBySetting, isNull);
      expect(UnitBySetting.values.map((u) => u.wire), ['depth', 'weight']);
    });

    test('a duration in hours and minutes is a type with no unit and no '
        'number judged by limits', () {
      final v = valueOf(decodeModel(fullModelJson()), 'trial.V42');
      expect(v.type, const Known(ValueType.hoursAndMinutes));
      expect(v.unit, const Known<FormatUnit?>(null));
      expect(v.perCell, isFalse);
      expect(ValueType.hoursAndMinutes.wire, 'hoursAndMinutes');
      expect(ValueType.hoursAndMinutes.isNumeric, isFalse);
    });

    test('FIELD-02: "The answer type is not necessarily a basic type. For '
        'example `O2Cell` can be a type, and that type requires a cell ID. '
        'This is what lets the application know what a value means (which '
        'cell, which battery) for the statistics." The age of each cell from '
        'its installation is one value per cell, shown by the application, '
        'never required', () {
      final v = valueOf(decodeModel(fullModelJson()), 'trial.V44');
      expect(v.type, const Known(ValueType.cellAgeFromInstallation));
      expect(v.perCell, isTrue);
      expect(v.required, const Known(false));
      expect(v.unit, const Known<FormatUnit?>(FormatUnit.months));
      final years = decodeWithFiles(
        mutate(
          fullModelJson(),
          r'$.lists[0].sections[1].rows[2].values[0].unit',
          'years',
        ),
      );
      expect(years.errors, isEmpty);
      expect(ValueType.cellAgeFromInstallation.wire, 'cellAgeFromInstallation');
      expect(ValueType.cellAgeFromInstallation.isNumeric, isFalse);
    });

    test('a placeholder of a step may name a value of a header of the same '
        'list, also from a sub-step', () {
      final f = decodeModel(fullModelJson());
      expect(
        rowOf(f, 'trial.R42').text.single.valueOrNull!['en'],
        contains('{trial.V41}'),
      );
      final subStep = decodeWithFiles(
        mutate(
          fullModelJson(),
          r'$.lists[0].sections[0].rows[1].text.en',
          'Invented line under it: {trial.V41}',
        ),
      );
      expect(subStep.errors, isEmpty);
    });

    test('a column with a part carries limits of its own', () {
      final f = decodeModel(fullModelJson());
      final c1 = f.worksheets.first.columns.first;
      expect(c1.part, const Known('cell-types.WP1'));
      expect(c1.limits, hasLength(2));
      final bound = c1.limits.first as BoundLimit;
      expect(bound.side, const Known(LimitSide.high));
      expect(bound.numberRaises, const Undecided<bool>('trial.Q41'));
      expect(bound.unit, const Known(FormatUnit.millivolts));
      expect(c1.limits.last, isA<NoLimit>());
      // The other columns have none.
      expect(f.worksheets.first.columns[1].limits, isEmpty);
    });

    test('the encoder writes the new keys in this order, and never a key '
        'that a value or a column does not have', () {
      final json = encodeModelFile(decodeModel(fullModelJson()));
      Map<String, Object?> at0(String path) =>
          at(json, path) as Map<String, Object?>;
      expect(at0(r'$.lists[0].headers[5].values[0]').keys, [
        'id',
        'type',
        'unit',
        'unitBySetting',
        'required',
      ]);
      expect(at0(r'$.lists[0].sections[1].rows[2].values[0]').keys, [
        'id',
        'type',
        'unit',
        'required',
        'perCell',
        'label',
      ]);
      expect(at0(r'$.worksheets[0].columns[0]').keys, [
        'id',
        'label',
        'part',
        'limits',
      ]);
      expect(at0(r'$.worksheets[0].columns[1]').keys, ['id', 'label', 'part']);
      expect(at0(r'$.lists[0].sections[0].rows[0].values[0]').keys, [
        'id',
        'type',
        'battery',
        'unit',
        'required',
        'label',
        'maxDecimals',
        'limits',
      ]);
    });

    test('two columns that differ by their limits only are not equal', () {
      final c1 = decodeModel(fullModelJson()).worksheets.first.columns.first;
      final without = WorksheetColumn(
        id: c1.id,
        label: c1.label,
        part: c1.part,
      );
      expect(without, isNot(c1));
      expect(
        WorksheetColumn(
          id: c1.id,
          label: c1.label,
          part: c1.part,
          limits: c1.limits,
        ),
        c1,
      );
    });

    test('two values that differ by their unit by the setting only are not '
        'equal', () {
      final v = valueOf(decodeModel(fullModelJson()), 'trial.V41');
      final other = RowValue(
        id: v.id,
        type: v.type,
        unit: v.unit,
        unitBySetting: UnitBySetting.weight,
        required: v.required,
      );
      expect(other, isNot(v));
    });

    test('the classes refuse a unit by the setting beside a unit, and limits '
        'of a column on a printed table', () {
      expect(
        () => RowValue(
          id: 'x.V1',
          type: const Known(ValueType.number),
          unit: const Known(FormatUnit.bar),
          unitBySetting: UnitBySetting.depth,
          required: const Known(true),
        ),
        throwsArgumentError,
      );
      expect(
        () => RowValue(
          id: 'x.V1',
          type: const Known(ValueType.number),
          unit: const Undecided('x.Q1'),
          unitBySetting: UnitBySetting.depth,
          required: const Known(true),
        ),
        throwsArgumentError,
      );
      expect(
        () => WorksheetColumn(
          id: 'x.C1',
          label: const Known(null),
          own: PartBody(filled: const Known(FilledBy.printed)),
          limits: [NoLimit(printed: 'x')],
        ),
        throwsArgumentError,
      );
    });

    test('a list given to a column is copied and cannot be changed', () {
      final limits = <Limit>[NoLimit(printed: 'x')];
      final c = WorksheetColumn(
        id: 'x.C1',
        label: const Known(null),
        part: const Known('cell-types.WP1'),
        limits: limits,
      );
      limits.clear();
      expect(c.limits, hasLength(1));
      expect(() => c.limits.add(NoLimit(printed: 'y')), throwsUnsupportedError);
    });
  });
}

extension<T> on T {
  R let<R>(R Function(T) f) => f(this);
}
