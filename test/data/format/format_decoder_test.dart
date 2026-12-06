// The decoder and the encoder of the checklist file format, on the INVENTED
// fixtures of fixtures.dart: what a file can say, the requirements of M2
// that the format carries, the round trip, and where a checklist comes from.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/format/cross_file_check.dart';
import 'package:universal_ccr_checklist/data/format/format_encoder.dart';
import 'package:universal_ccr_checklist/data/format/format_error.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/format/model_decoder.dart';
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart';

import 'fixtures.dart';

ModelFile decodeModel(
  Map<String, Object?> json, {
  ChecklistOrigin origin = ChecklistOrigin.shipped,
}) {
  final result = decodeModelFile(json, origin: origin);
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

void main() {
  group('the full invented fixtures', () {
    test('are accepted, with no notice', () {
      final model = decodeModelFile(
        fullModelJson(),
        origin: ChecklistOrigin.shipped,
      );
      expect(model.errors, isEmpty);
      expect(model.notices, isEmpty);
      expect(model.isAccepted, isTrue);
      expect(decodeCellTypesFile(cellTypesJson()).errors, isEmpty);
      expect(decodeAppTextsFile(appTextsJson()).errors, isEmpty);
      expect(
        decodeModelFile(
          sealedModelJson(),
          origin: ChecklistOrigin.shipped,
        ).errors,
        isEmpty,
      );
    });

    test('agree with each other across files', () {
      final model = decodeModel(fullModelJson());
      final cells = decodeCellTypesFile(cellTypesJson()).file!;
      final texts = decodeAppTextsFile(appTextsJson()).file!;
      expect(
        checkModelReferences(model, cellTypes: cells, appTexts: texts),
        isEmpty,
      );
      expect(checkCellTypesReferences(cells, appTexts: texts), isEmpty);
    });

    test('round trip: decode(encode(x)) equals x, and encode gives back '
        'the canonical JSON', () {
      for (final json in [fullModelJson(), sealedModelJson()]) {
        final x = decodeModel(json);
        final encoded = encodeModelFile(x);
        expect(deepEquals(copy(encoded), json), isTrue);
        final again = decodeModelFile(
          jsonDecode(formatJsonText(encoded)),
          origin: ChecklistOrigin.shipped,
        ).file!.file;
        expect(again, x);
        expect(again.hashCode, x.hashCode);
      }
      final cells = decodeCellTypesFile(cellTypesJson()).file!;
      expect(
        deepEquals(copy(encodeCellTypesFile(cells)), cellTypesJson()),
        isTrue,
      );
      expect(decodeCellTypesFile(copy(encodeCellTypesFile(cells))).file, cells);
      final texts = decodeAppTextsFile(appTextsJson()).file!;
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
      final f = decodeModel(sealedModelJson());
      final row = f.lists.single.sections.single.rows.single;
      final value = row.values!.valueOrNull!.single;
      final limit = value.limits.single as BoundLimit;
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
      expect(f.lists.map((l) => l.id), ['trial.L1', 'trial.L2', 'trial.L3']);
      expect(f.lists[0].kind, const Known(ListKind.checklist));
      expect(f.lists[1].kind, const Known(ListKind.reminder));
      expect(f.lists[1].shownAfter, Known<List<String>>(const ['trial.L1']));
      expect(f.lists[0].version, 2);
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
        'need several variations": carried by the numbers of cells a model '
        'allows and by its hardware options', () {
      final f = decodeModel(fullModelJson());
      expect(f.model.cellsAllowed, Known<List<int>>(const [2, 4]));
      expect(f.model.cellsByDefault, const Known(2));
      expect(f.model.options, hasLength(2));
    });
  });

  group('what a sheet leaves undecided', () {
    test('is an explicit marker that names its question, never a value', () {
      final f = decodeModel(fullModelJson());
      expect(f.isDraft, isTrue);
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

    test('a sealed file is not a draft, a file without sheet neither', () {
      expect(decodeModel(sealedModelJson()).isDraft, isFalse);
      expect(
        decodeModel(sealedModelJson()).sheet!.fingerprint,
        startsWith('sha256:'),
      );
      expect(
        decodeModel(userModelJson(), origin: ChecklistOrigin.created).isDraft,
        isFalse,
      );
    });
  });

  group('where a checklist comes from', () {
    test('is the caller\'s: an imported file stays imported, and its sheet '
        'is read and not kept', () {
      for (final origin in [
        ChecklistOrigin.imported,
        ChecklistOrigin.created,
      ]) {
        final result = decodeModelFile(sealedModelJson(), origin: origin);
        expect(result.errors, isEmpty);
        expect(result.file!.origin, origin);
        expect(result.file!.file.sheet, isNull);
        expect(result.notices.map((n) => (n.kind, n.path)), [
          (FormatErrorKind.ignoredSheet, r'$.sheet'),
          (FormatErrorKind.ignoredSources, r'$'),
        ]);
        final value = result
            .file!
            .file
            .lists
            .single
            .sections
            .single
            .rows
            .single
            .values!
            .valueOrNull!
            .single;
        expect(value.limits.single.sources, isEmpty);
      }
      final shipped = decodeModelFile(
        sealedModelJson(),
        origin: ChecklistOrigin.shipped,
      );
      expect(shipped.file!.origin, ChecklistOrigin.shipped);
      expect(shipped.file!.file.sheet!.state, SheetState.sealed);
    });

    test('an imported draft loses its markers: they are refused', () {
      final result = decodeModelFile(
        fullModelJson(),
        origin: ChecklistOrigin.imported,
      );
      expect(result.isAccepted, isFalse);
      expect(result.errors.map((e) => e.kind).toSet(), {
        FormatErrorKind.undecidedOutsideDraft,
      });
    });

    test('a file made by the user needs no source on its limits', () {
      final result = decodeModelFile(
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
      expect(
        const FormatError(r'$', FormatErrorKind.notJson, 'm').toString(),
        contains('notJson'),
      );
      expect(
        const FormatError(r'$', FormatErrorKind.notJson, 'm').hashCode,
        const FormatError(r'$', FormatErrorKind.notJson, 'm').hashCode,
      );
    });
  });
}
