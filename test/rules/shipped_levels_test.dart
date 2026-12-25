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

// Gate 2 of the plan, third mechanical check: "a test that asserts each
// shipped value against the requirement that gives it"
// (docs/step-7/rules.md, section 5; docs/step-7/gates.md, M3).
//
// The generated cell types file of assets/checklists/ is decoded as shipped.
// Each level, each part of the worksheet definition and each general rule
// is claimed by exactly one group below, and checked against the sentences
// of REQUIREMENTS.md that give it:
//   (i) each sentence is quoted word for word, and found at its line;
//   (ii) the number, the unit, the level and the side that the file holds
//        are the ones the SENTENCE states: a pattern written for that
//        sentence reads them out of it at test time. No pattern holds a
//        digit, and no expected number is typed in this file or read from
//        the content sheet;
//   (iii) a source that the file gives for the value holds the same
//        sentence.
// A level that the draft sheet leaves undecided is asserted as undecided,
// with its question. A test of a requirement of another milestone quotes
// its sentence and names no requirement.
//
// The words of the sentences are turned into the words of the file format
// by the dictionaries below (English to the format: "below" is the low
// side, "a critical warning" the level critical...), never into numbers.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/rules/computed.dart';
import 'package:universal_ccr_checklist/rules/general_rules.dart'
    show RuleUsable;
import 'package:universal_ccr_checklist/rules/judge_run.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';
import 'package:universal_ccr_checklist/rules/redo_offer.dart';

import 'support/shipped.dart';
import 'support/trial.dart';

/// The quote of [sentence], `L<n>: "<quote>"`, after checking that line n
/// of REQUIREMENTS.md holds it word for word.
String _quote(String sentence) {
  expectQuoted(sentence);
  return RegExp(r'^L\d+: "(.*)"$').firstMatch(sentence)!.group(1)!;
}

/// The match of [pattern] in the quote of [sentence]. A pattern holds no
/// number of its own (a digit after a letter, as in "O2", is a name): what
/// it reads is in the sentence.
RegExpMatch _read(String sentence, String pattern) {
  expect(
    pattern.replaceAll(r'\d', ''),
    isNot(contains(RegExp('(?<![A-Za-z])[0-9]'))),
    reason: 'a pattern holds no digit: the number comes from the sentence',
  );
  final m = RegExp(pattern).firstMatch(_quote(sentence));
  expect(m, isNotNull, reason: '$pattern does not read $sentence');
  return m!;
}

/// Every match of [pattern] in the quote of [sentence].
List<RegExpMatch> _readAll(String sentence, String pattern) {
  _read(sentence, pattern);
  return RegExp(pattern).allMatches(_quote(sentence)).toList();
}

ExactDecimal _number(RegExpMatch m, [String group = 'n']) =>
    ExactDecimal.parse(m.namedGroup(group)!);

/// English to the units of the format.
const _units = {
  'mV': FormatUnit.millivolts,
  'month': FormatUnit.months,
  'months': FormatUnit.months,
  'year': FormatUnit.years,
  'years': FormatUnit.years,
  'seconds': FormatUnit.seconds,
  'minutes': FormatUnit.minutes,
  'hours': FormatUnit.hours,
  '%': FormatUnit.percent,
  'percentage': FormatUnit.percent,
};

/// English to the levels of the format.
const _levels = {
  'info': WarningLevel.info,
  'warning': WarningLevel.warning,
  'critical warning': WarningLevel.critical,
};

/// English to the side of a bound, and whether a value equal to the number
/// raises the level: "below 9" leaves 9 out; "past its limit" is the high
/// side of an age; "at the limit" raises at the limit itself.
const _below = (side: LimitSide.low, raises: false);

/// A number of the file and a number of a sentence are the same number,
/// whatever the zeros after the decimal mark.
Matcher _sameNumber(ExactDecimal n) =>
    predicate<ExactDecimal>((v) => v.compareTo(n) == 0, 'the number $n');

/// Whether a `requirements` source of [sources] names [sentence]: its
/// reference holds the whole quote.
void _sourced(List<SourceRef> sources, String sentence, {String? what}) {
  final quote = _quote(sentence);
  expect(
    sources.any(
      (s) =>
          s.kind == SourceKind.requirements &&
          (s.reference?.contains(quote) ?? false),
    ),
    isTrue,
    reason: '${what ?? 'the value'} gives no source naming $sentence',
  );
}

/// The bound of [level], every part of it decided.
BoundLimit _bound(CellLevel level) {
  expect(level.limit, isA<BoundLimit>(), reason: level.id);
  return level.limit as BoundLimit;
}

/// Asserts that [b] is a bound of [level], [side] with [raises], [number]
/// in [unit].
void _isBound(
  BoundLimit b, {
  required WarningLevel level,
  required LimitSide side,
  required bool raises,
  required ExactDecimal number,
  required FormatUnit unit,
}) {
  expect(b.level, Known(level));
  expect(b.side, Known(side));
  expect(b.numberRaises, Known(raises));
  expect(b.number.valueOrNull, _sameNumber(number));
  expect(b.unit, Known(unit));
  expect(b.hardware, anyOf(isNull, const Known<Hardware>(AlwaysHardware())));
}

// The sentences, each quoted once.
const lv1Number =
    'L146: "The limit is 12 months from the date of installation by default"';
const lv1Level = 'L146: "A cell past its age limit is a warning."';
const ageEdge =
    'L179: "an info (blue) during that month, then a warning (orange) at the '
    'limit."';
const ageThree =
    'L179: "It applies to the three age limits (installation, manufacture, '
    'solid state)."';
const installationDrives =
    'L145: "The date of installation drives the end of life"';
const lv2 =
    'L147: "Age from the date of manufacture: a second warning at 18 months '
    'from the date of manufacture."';
const air =
    'L148: "mV in air: below 10 mV is an info, below 9.5 mV is a warning and '
    'below 9 mV is a critical warning."';
const airNoUpper = 'L148: "The cell type has no upper limit in air."';
const airRanges =
    'L148: "Some makers publish ranges that start below 9 mV (Analytical '
    'Industries 8.5 to 14 mV, Dive Rite 8 to 14 mV), so a cell inside those '
    'ranges can be critical"';
const oxygen =
    'L149: "mV in O2: we don\'t want to dive with cells below 35 mV. This is '
    'a critical warning."';
const oxygenNoUpper = 'L149: "The cell type has no upper limit in O2."';
const linearity = 'L150: "Linearity: below 75% is a critical warning."';
const linearity124 =
    'L124: "I wouldn\'t dive with a number below 75%: it is a critical '
    'warning."';
const noOther =
    'L124: "There is no warning level above 75% and no rule for a result '
    'above 100%"';
const cutNotRounded =
    'L124: "That value is cut, not rounded: 74.996 is shown as 74.99 and '
    'raises the critical warning."';
const twoDecimals =
    'L121: "The coefficient is shown as a percentage with 2 decimals (more is '
    'useless)."';
const judgedShown =
    'L124: "The 75% is judged on the value shown with 2 decimals."';
const solidAge =
    'L151: "we start with a 5 year limit, counted from the date of '
    'installation. A solid state sensor past its limit is a warning."';
const solidSameWorksheet =
    'L151: "Solid state sensors can be tested with the same linearity '
    'worksheet as galvanic cells: there is no difference for the linearity '
    'check."';
const solidNotGalvanic =
    'L151: "So my own millivolt levels for galvanic cells, which come from no '
    'model\'s documentation, do not apply to a solid state sensor"';
const solidAlways =
    'L151: "the age limit and the 75% linearity limit always apply."';
const noteAir = 'L113: "Note the millivolts of the O2 sensor in the air."';
const divide = 'L114: "Divide that number by 0.21."';
const noteOxygen = 'L115: "When doing the O2 flush, note the millivolts."';
const divideActual =
    'L116: "Divide the actual millivolts by the theoretical value."';
const defaults =
    'L91: "the default is 60 seconds for the negative check, as a maximum, '
    'and 3 minutes for the positive check."';
const failedStep =
    'L86: "A failed step is a warning if the step is optional and a critical '
    'warning if it is mandatory, which means every step that is not '
    'optional."';
const noDay =
    'L135: "When the date has no day, the limit counts from the 28 of that '
    'month."';
const missingDate =
    'L135: "a warning tells the user that the cell is missing its manufacture '
    'date, and it stays as long as the date is empty. It is an info (blue)."';
const stoppedTest =
    'L92: "A timed test stopped before its duration is recorded and is a '
    'warning; this includes the pre-breathe."';
const stoppedCheck =
    'L92: "For the positive and negative checks, if the time defined by the '
    'checklist is not reached, it is a critical warning."';
const noInstallation =
    'L135: "A cell without an installation date gets a warning that says so. '
    'It is an info (blue): if the cell is too old, the linearity check will '
    'show it."';
const solidZero =
    'L151: "When a solid state sensor reads 0 mV in air, it is a critical '
    'warning: the potential causes are multiple (lack of power, faulty '
    'wiring, sensor failure, reversed polarity, etc.) but are all life '
    'threatening."';
const monthBefore = 'L179: "It starts 1 month before the limit"';
const redoAfter = 'L169: "The offer appears after 6 hours by default"';

void main() {
  final file = shippedCellTypes();
  final galvanic = typeOfKind(file, CellKind.galvanic);
  final solid = typeOfKind(file, CellKind.solidState);
  final parts = ShippedParts(file);

  /// The one level of [type] (named, not "all") and [quantity].
  CellLevel levelOf(String type, Quantity quantity) => file.levels.singleWhere(
    (l) => l.cellType == Known<String?>(type) && l.quantity == quantity,
  );

  GeneralRule ruleFor(StepRole role) =>
      file.generalRules.singleWhere((g) => g.defaultFor == role);
  GeneralRule ruleById(String id) =>
      file.generalRules.singleWhere((g) => g.id == id);

  // What each group claims, by identifier; the last test holds them equal
  // to the whole file.
  final claimedLevels = <String>[];
  final claimedParts = <String>[];
  final claimedRules = <String>[];

  /// The edge of an age level: "at the limit" raises it (O13 of
  /// docs/step-7/rules.md, settled by this sentence).
  bool ageEdgeRaises() =>
      _read(
        ageEdge,
        r'then an? warning \(orange\) (?<at>at) the limit',
      ).namedGroup('at') ==
      'at';

  group('the age of a galvanic cell from its installation', () {
    claimedLevels.add(levelOf(galvanic, Quantity.ageFromInstallation).id);

    test('CELL-11b $lv1Number CELL-11a $lv1Level CELL-10 $installationDrives '
        'one level of the galvanic type, of the age from installation, a '
        'warning on the high side at the number and unit of the sentence, '
        'reached at the limit itself ($ageEdge)', () {
      final from = _read(
        installationDrives,
        r'The date of (?<from>installation) drives the end of life',
      );
      expect(from.namedGroup('from'), 'installation');
      final level = levelOf(galvanic, Quantity.ageFromInstallation);
      final m = _read(
        lv1Number,
        r'The limit is (?<n>\d+) (?<unit>months) from the date of '
        r'installation by default',
      );
      final l = _read(
        lv1Level,
        r'A cell (?<side>past) its age limit is an? '
        r'(?<level>warning)\.',
      );
      expect(l.namedGroup('side'), 'past');
      _isBound(
        _bound(level),
        level: _levels[l.namedGroup('level')]!,
        side: LimitSide.high,
        raises: ageEdgeRaises(),
        number: _number(m),
        unit: _units[m.namedGroup('unit')]!,
      );
      _sourced(level.limit.sources, lv1Number);
      _sourced(level.limit.sources, lv1Level);
      _sourced(level.limit.sources, ageEdge);
      _sourced(level.limit.sources, ageThree);
    });
  });

  group('the age of a galvanic cell from its manufacture', () {
    claimedLevels.add(levelOf(galvanic, Quantity.ageFromManufacture).id);

    test('CELL-12 $lv2 one level of the galvanic type, of the age from '
        'manufacture, a warning on the high side at the number and unit of '
        'the sentence, reached at the limit itself', () {
      final level = levelOf(galvanic, Quantity.ageFromManufacture);
      final m = _read(
        lv2,
        r'a second (?<level>warning) at (?<n>\d+) (?<unit>months) from the '
        r'date of manufacture\.',
      );
      _isBound(
        _bound(level),
        level: _levels[m.namedGroup('level')]!,
        side: LimitSide.high,
        raises: ageEdgeRaises(),
        number: _number(m),
        unit: _units[m.namedGroup('unit')]!,
      );
      _sourced(level.limit.sources, lv2);
      _sourced(level.limit.sources, ageEdge);
      _sourced(level.limit.sources, ageThree);
    });
  });

  group('the millivolts of a galvanic cell in air', () {
    List<CellLevel> inAir(String type) => [
      for (final l in file.levels)
        if (appliesTo(l, type) && l.quantity == Quantity.millivoltsInAir) l,
    ];
    claimedLevels.addAll(inAir(galvanic).map((l) => l.id));

    test('CELL-13 $air exactly three levels of the galvanic type in air, '
        'each "below" its number, with the levels and numbers of the '
        'sentence', () {
      final read = _readAll(
        air,
        r'(?<side>below) (?<n>\d+(?:\.\d+)?) (?<unit>mV) is an? '
        r'(?<level>info|warning|critical warning)',
      );
      expect(read, hasLength(3), reason: 'the sentence gives three levels');
      final levels = inAir(galvanic);
      expect(levels, hasLength(read.length));
      for (final m in read) {
        expect(m.namedGroup('side'), 'below');
        final level = levels.singleWhere(
          (l) => _bound(l).level == Known(_levels[m.namedGroup('level')]!),
        );
        _isBound(
          _bound(level),
          level: _levels[m.namedGroup('level')]!,
          side: _below.side,
          raises: _below.raises,
          number: _number(m),
          unit: _units[m.namedGroup('unit')]!,
        );
        _sourced(level.limit.sources, air, what: level.id);
      }
    });

    test('CELL-14 $airNoUpper no level of the galvanic type in air has a '
        'high side, a tolerance, or a part left undecided', () {
      _read(airNoUpper, r'The cell type has (?<no>no) upper limit in air\.');
      for (final l in inAir(galvanic)) {
        expect(_bound(l).side, const Known(LimitSide.low), reason: l.id);
      }
    });

    test('CELL-15 $airRanges a galvanic cell read at the lower end of each '
        'range of the sentence raises a critical warning of its cell type', () {
      final ranges = _readAll(
        airRanges,
        r'(?<n>\d+(?:\.\d+)?) to (?<high>\d+) (?<unit>mV)',
      );
      expect(ranges, hasLength(2));
      final critical = inAir(galvanic).singleWhere(
        (l) => _bound(l).level == const Known(WarningLevel.critical),
      );
      for (final m in ranges) {
        final t = probeTrial(file);
        final r = Run()
          ..typeOfCell = {1: galvanic, 2: solid}
          ..value('R1', 'V1', m.namedGroup('n'), cell: 1);
        final judged = judgeRun(inputWith(r, t, file));
        expect(judged.warnings.map(summary), [
          'critical/valueLimit/${critical.id} @R1.V1 c1',
        ], reason: 'a reading of ${m.namedGroup('n')} mV');
      }
    });
  });

  group('the millivolts of a galvanic cell in oxygen', () {
    List<CellLevel> inOxygen(String type) => [
      for (final l in file.levels)
        if (appliesTo(l, type) && l.quantity == Quantity.millivoltsInOxygen) l,
    ];
    claimedLevels.addAll(inOxygen(galvanic).map((l) => l.id));

    test('CELL-16a $oxygen one level of the galvanic type in oxygen, '
        'critical, "below" the number of the sentence', () {
      final m = _read(
        oxygen,
        r'with cells (?<side>below) (?<n>\d+) (?<unit>mV)\. This is an? '
        r'(?<level>critical warning)\.',
      );
      final level = inOxygen(galvanic).single;
      _isBound(
        _bound(level),
        level: _levels[m.namedGroup('level')]!,
        side: _below.side,
        raises: _below.raises,
        number: _number(m),
        unit: _units[m.namedGroup('unit')]!,
      );
      _sourced(level.limit.sources, oxygen);
    });

    test('CELL-16b $oxygenNoUpper no level of the galvanic type in oxygen '
        'has a high side, a tolerance, or a part left undecided', () {
      _read(oxygenNoUpper, r'The cell type has (?<no>no) upper limit in O2\.');
      for (final l in inOxygen(galvanic)) {
        expect(_bound(l).side, const Known(LimitSide.low), reason: l.id);
      }
    });
  });

  group('the solid state sensor', () {
    claimedLevels.add(levelOf(solid, Quantity.ageFromInstallation).id);
    claimedLevels.add(levelOf(solid, Quantity.ageFromManufacture).id);

    test('CELL-18 CELL-27 $solidAge one level of the solid state type, of the '
        'age from installation, a warning on the high side at the number and '
        'unit of the sentence, reached at the limit itself', () {
      final m = _read(
        solidAge,
        r'a (?<n>\d+) (?<unit>year) limit, counted from the date of '
        r'installation\. A solid state sensor (?<side>past) its limit is an? '
        r'(?<level>warning)\.',
      );
      expect(m.namedGroup('side'), 'past');
      final level = levelOf(solid, Quantity.ageFromInstallation);
      _isBound(
        _bound(level),
        level: _levels[m.namedGroup('level')]!,
        side: LimitSide.high,
        raises: ageEdgeRaises(),
        number: _number(m),
        unit: _units[m.namedGroup('unit')]!,
      );
      _sourced(level.limit.sources, solidAge);
      _sourced(level.limit.sources, ageEdge);
      _sourced(level.limit.sources, ageThree);
    });

    test('its age from manufacture is left undecided by the draft sheet, '
        'with its question ($ageThree, $solidAlways)', () {
      _quote(ageThree);
      _quote(solidAlways);
      final level = levelOf(solid, Quantity.ageFromManufacture);
      expect(level.limit, const UndecidedLimit('cell-types.Q2'));
    });

    test('CELL-30 $solidNotGalvanic no level of millivolts names the solid '
        'state type or every type', () {
      _read(solidNotGalvanic, r'(?<who>do not apply) to a solid state sensor');
      for (final l in file.levels) {
        if (l.quantity == Quantity.millivoltsInAir ||
            l.quantity == Quantity.millivoltsInOxygen) {
          expect(appliesTo(l, solid), isFalse, reason: l.id);
          expect(l.cellType.valueOrNull, isNotNull, reason: l.id);
        }
      }
    });
  });

  group('the linearity', () {
    final levels = [
      for (final l in file.levels)
        if (l.quantity == Quantity.linearity) l,
    ];
    claimedLevels.addAll(levels.map((l) => l.id));

    test('CELL-17 $linearity LIN-10 $linearity124 CELL-28 $solidSameWorksheet '
        'CELL-32 $solidAlways one linearity level, for every type, whose '
        'part has one limit: critical, "below" the number of the sentences, '
        'in %', () {
      final m = _read(
        linearity,
        r'Linearity: (?<side>below) (?<n>\d+)(?<unit>%) is an? '
        r'(?<level>critical warning)\.',
      );
      final m124 = _read(
        linearity124,
        r'a number (?<side>below) (?<n>\d+)(?<unit>%): it is an? '
        r'(?<level>critical warning)\.',
      );
      final always = _read(
        solidAlways,
        r'the (?<n>\d+)(?<unit>%) linearity limit always apply',
      );
      _read(solidSameWorksheet, r'the (?<same>same) linearity worksheet');
      expect(_number(m124), _sameNumber(_number(m)));
      expect(_number(always), _sameNumber(_number(m)));
      expect(levels, hasLength(1));
      final level = levels.single;
      expect(appliesTo(level, galvanic), isTrue);
      expect(appliesTo(level, solid), isTrue);
      expect(level.limit, PartLimit(parts.linearity.id));
      final limits = parts.linearity.body.limits;
      expect(limits, hasLength(1));
      expect(limits.single, isA<BoundLimit>());
      _isBound(
        limits.single as BoundLimit,
        level: _levels[m.namedGroup('level')]!,
        side: _below.side,
        raises: _below.raises,
        number: _number(m),
        unit: _units[m.namedGroup('unit')]!,
      );
      _sourced(limits.single.sources, linearity);
      _sourced(limits.single.sources, linearity124);
    });

    test('LIN-11 $noOther no other limit judges a linearity, and none on its '
        'high side', () {
      _read(noOther, r'There is (?<no>no) warning level above');
      for (final part in parts.definition.parts) {
        if (part.body.holds?.valueOrNull?.type.valueOrNull ==
            PartType.linearity) {
          expect(part.body.limits, hasLength(1), reason: part.id);
          for (final limit in part.body.limits) {
            expect(limit, isA<BoundLimit>());
            expect((limit as BoundLimit).side, const Known(LimitSide.low));
          }
        }
      }
    });
  });

  group('the worksheet definition', () {
    claimedParts.addAll([
      parts.air.id,
      parts.theoretical.id,
      parts.oxygen.id,
      parts.linearity.id,
    ]);

    test('LIN-02 $noteAir LIN-04 $noteOxygen the two parts filled by the '
        'diver hold the millivolts in air and in oxygen', () {
      final a = _read(
        noteAir,
        r'Note the (?<what>millivolts) of the O2 sensor '
        r'in the (?<where>air)\.',
      );
      final o = _read(
        noteOxygen,
        r'When doing the O2 (?<where>flush), note '
        r'the (?<what>millivolts)\.',
      );
      expect(
        [a.namedGroup('what'), o.namedGroup('what')],
        ['millivolts', 'millivolts'],
      );
      expect(parts.air.body.filled, const Known(FilledBy.diver));
      expect(parts.oxygen.body.filled, const Known(FilledBy.diver));
      expect(
        parts.air.body.holds?.valueOrNull?.unit,
        Known<FormatUnit?>(_units['mV']),
      );
      expect(
        parts.oxygen.body.holds?.valueOrNull?.unit,
        Known<FormatUnit?>(_units['mV']),
      );
    });

    // How the theoretical value is shown is not a sentence of REQUIREMENTS.md:
    // it is Arnaud's answer F19 of docs/step-7/questions-for-arnaud.md (line
    // 372), "same => 2 decimals cut", to "The linearity is shown with 2
    // decimals, cut. With how many decimals, cut or rounded, are the other
    // values that the application computes shown, for example the "/ .21"
    // column of the worksheet?" (line 370). "same" is the display of the
    // linearity, which the sentences of L121 and L124 give: so the number and
    // the rounding are read out of those sentences, never typed here.
    test('LIN-03 $divide the theoretical value is the reading in air divided '
        'by the number of the sentence, shown as the linearity is, with the '
        'decimals of $twoDecimals, $cutNotRounded (answer F19: "same => 2 '
        'decimals cut")', () {
      final m = _read(divide, r'Divide that number by (?<n>\d+\.\d+)\.');
      final d = _read(twoDecimals, r'with (?<n>\d+) decimals');
      final c = _read(cutNotRounded, r'That value is (?<rounding>cut), not');
      final body = parts.theoretical.body;
      expect(body.filled, const Known(FilledBy.application));
      final formula = body.formula!.valueOrNull!;
      expect(formula.dividend, parts.air.id);
      expect(formula.divisorPart, isNull);
      expect(formula.divisorNumber, _sameNumber(_number(m)));
      _sourced(formula.sources, divide, what: 'the formula');
      final shown = Known(
        Shown(
          decimals: Known(int.parse(d.namedGroup('n')!)),
          rounding: Known(
            Rounding.values.singleWhere(
              (r) => r.wire == c.namedGroup('rounding'),
            ),
          ),
        ),
      );
      expect(body.shown, shown);
      // "same": the display of the linearity.
      expect(body.shown, parts.linearity.body.shown);
      expect(body.limits, isEmpty);
    });

    // The sentence of L121 is of milestone M6, and quoted without its
    // number; LIN-18 is the sentence of L124 (review of the gate of M3,
    // finding 4).
    test('LIN-05 $divideActual LIN-18 $judgedShown LIN-19 $cutNotRounded the '
        'linearity is the reading in oxygen divided by the theoretical '
        'value, shown as a percentage with the decimals of the sentences '
        '($twoDecimals), cut', () {
      _read(
        divideActual,
        r'Divide the actual millivolts by the '
        r'(?<by>theoretical value)\.',
      );
      final d = _read(
        twoDecimals,
        r'shown as a (?<unit>percentage) with '
        r'(?<n>\d+) decimals',
      );
      final judged = _read(
        judgedShown,
        r'is judged on the value (?<shown>shown) with (?<n>\d+) decimals\.',
      );
      expect(judged.namedGroup('n'), d.namedGroup('n'));
      final c = _read(
        cutNotRounded,
        r'That value is (?<rounding>cut), not '
        r'rounded',
      );
      final body = parts.linearity.body;
      expect(body.filled, const Known(FilledBy.application));
      final formula = body.formula!.valueOrNull!;
      expect(formula.dividend, parts.oxygen.id);
      expect(formula.divisorPart, parts.theoretical.id);
      _sourced(formula.sources, divideActual, what: 'the formula');
      expect(
        body.holds?.valueOrNull,
        Holds(
          type: const Known(PartType.linearity),
          unit: Known<FormatUnit?>(_units[d.namedGroup('unit')]),
        ),
      );
      expect(
        body.shown,
        Known(
          Shown(
            decimals: Known(int.parse(d.namedGroup('n')!)),
            rounding: Known(
              Rounding.values.singleWhere(
                (r) => r.wire == c.namedGroup('rounding'),
              ),
            ),
          ),
        ),
      );
    });

    test('LIN-19 $cutNotRounded with readings that give exactly the number '
        'of the sentence, the value shown is the one of the sentence, and '
        'the critical warning is raised', () {
      final m = _read(
        cutNotRounded,
        r'(?<exact>\d+\.\d+) is shown as (?<shown>\d+\.\d+) and raises the '
        r'(?<level>critical warning)\.',
      );
      // Fixture: the reading in air whose theoretical value is a hundred
      // (the divisor of the sentence of LIN-03 times a hundred), and the
      // reading in oxygen equal to the exact value of the sentence, so that
      // the linearity is exactly that value, in per cent.
      final divisor = _number(_read(divide, r'by (?<n>\d+\.\d+)\.'));
      final hundred = ExactDecimal.parse('100');
      final airReading = divisor * hundred;
      final t = probeTrial(file);
      final r = Run()
        ..typeOfCell = {1: galvanic, 2: solid}
        ..value('R8', 'C1', '$airReading', cell: 1)
        ..value('R9', 'C3', m.namedGroup('exact'), cell: 1);
      final computed = computePart(
        parts.linearity.id,
        {for (final p in parts.definition.parts) p.id: p.body},
        {parts.air.id: r.values[0], parts.oxygen.id: r.values[1]},
      );
      expect(computed, isA<Computed>());
      final c = computed as Computed;
      expect(
        (c.numerator * hundred).compareTo(
          ExactDecimal.parse(m.namedGroup('exact')!) * c.denominator,
        ),
        0,
        reason: 'the readings give exactly the number of the sentence',
      );
      final shown = shownForLimits(c, parts.linearity.body);
      expect((shown as ShownNumber).value.toString(), m.namedGroup('shown'));
      final judged = judgeRun(inputWith(r, t, file));
      expect(judged.warnings, hasLength(1));
      final w = judged.warnings.single;
      expect(w.level, _levels[m.namedGroup('level')]);
      expect(w.cause, WarningCause.computedLimit);
      expect(w.limit.key, '${parts.linearity.id}#limits[0]');
    });
  });

  group('the general rules', () {
    claimedRules.addAll([
      ruleFor(StepRole.negativeCheck).id,
      ruleFor(StepRole.positiveCheck).id,
    ]);

    test('FIELD-10 $defaults the default of the negative check is the number '
        'and unit of the sentence, as a maximum; that of the positive check '
        'the number and unit of the sentence, not a maximum', () {
      final neg = _read(
        defaults,
        r'the default is (?<n>\d+) (?<unit>seconds) for the negative check, '
        r'as an? (?<kind>maximum)',
      );
      final pos = _read(
        defaults,
        r'and (?<n>\d+) (?<unit>minutes) for the positive check\.',
      );
      final negative = ruleFor(StepRole.negativeCheck);
      final positive = ruleFor(StepRole.positiveCheck);
      expect(
        negative.value,
        Known<RuleValue>(
          NumberRuleValue(_number(neg), _units[neg.namedGroup('unit')]),
        ),
      );
      expect(
        negative.kind,
        Known(
          DurationKind.values.singleWhere(
            (k) => k.wire == neg.namedGroup('kind'),
          ),
        ),
      );
      expect(
        positive.value,
        Known<RuleValue>(
          NumberRuleValue(_number(pos), _units[pos.namedGroup('unit')]),
        ),
      );
      expect(positive.kind, isA<Known<DurationKind>>());
      expect(positive.kind, isNot(const Known(DurationKind.maximum)));
      _sourced(negative.sources, defaults);
      _sourced(positive.sources, defaults);
    });

    claimedRules.addAll(['cell-types.GR8', 'cell-types.GR9']);
    test('FIELD-35 $failedStep the level of a failed optional step and of a '
        'failed mandatory step are those of the sentence', () {
      final m = _read(
        failedStep,
        r'A failed step is an? (?<optional>warning) if the step is optional '
        r'and an? (?<mandatory>critical warning) if it is mandatory',
      );
      final optional = ruleById('cell-types.GR8');
      final mandatory = ruleById('cell-types.GR9');
      expect(
        optional.value,
        Known<RuleValue>(LevelRuleValue(_levels[m.namedGroup('optional')]!)),
      );
      expect(
        mandatory.value,
        Known<RuleValue>(LevelRuleValue(_levels[m.namedGroup('mandatory')]!)),
      );
      _sourced(optional.sources, failedStep);
      _sourced(mandatory.sources, failedStep);
    });

    // The four levels of decision D39 (5), each read out of its sentence.
    for (final (id, requirement, sentence, pattern) in [
      (
        'cell-types.GR10',
        'FIELD-57',
        stoppedTest,
        r'stopped before its duration is recorded and is an? (?<level>warning);',
      ),
      (
        'cell-types.GR11',
        'FIELD-58',
        stoppedCheck,
        r'is not reached, it is an? (?<level>critical warning)\.',
      ),
      (
        'cell-types.GR12',
        'CELL-33',
        noInstallation,
        r'warning that says so\. It is an? (?<level>info) \(blue\)',
      ),
      (
        'cell-types.GR13',
        'CELL-34',
        solidZero,
        r'reads \d+ mV in air, it is an? (?<level>critical warning):',
      ),
    ]) {
      claimedRules.add(id);
      test('$requirement $sentence the level of $id is the level of the '
          'sentence', () {
        final m = _read(sentence, pattern);
        final rule = ruleById(id);
        expect(
          rule.value,
          Known<RuleValue>(LevelRuleValue(_levels[m.namedGroup('level')]!)),
        );
        _sourced(rule.sources, sentence);
      });
    }

    claimedRules.add('cell-types.GR6');
    test('CELL-23 $noDay the day from which a manufacture date without day '
        'counts is the number of the sentence, without unit', () {
      final m = _read(
        noDay,
        r'the limit counts from the (?<n>\d+) of that '
        r'month\.',
      );
      final rule = ruleById('cell-types.GR6');
      expect(rule.value, Known<RuleValue>(NumberRuleValue(_number(m))));
      _sourced(rule.sources, noDay);
    });

    // The general rules of other milestones: asserted against their
    // sentences, under titles that name no requirement.
    claimedRules.addAll([
      'cell-types.GR3',
      'cell-types.GR4',
      'cell-types.GR5',
      'cell-types.GR7',
    ]);
    test('$monthBefore the time before an age limit is the number and unit '
        'of the sentence', () {
      final m = _read(
        monthBefore,
        r'It starts (?<n>\d+) (?<unit>month) '
        r'before the limit',
      );
      final rule = ruleById('cell-types.GR4');
      expect(
        rule.value,
        Known<RuleValue>(
          NumberRuleValue(_number(m), _units[m.namedGroup('unit')]),
        ),
      );
      _sourced(rule.sources, monthBefore);
    });

    test('$ageEdge the level during the time before an age limit is the '
        'level of the sentence', () {
      final m = _read(
        ageEdge,
        r'an? (?<level>info) \(blue\) during that '
        r'month',
      );
      final rule = ruleById('cell-types.GR5');
      expect(
        rule.value,
        Known<RuleValue>(LevelRuleValue(_levels[m.namedGroup('level')]!)),
      );
      _sourced(rule.sources, ageEdge);
    });

    test('$missingDate the level of a missing manufacture date is the level '
        'of the sentence', () {
      final m = _read(missingDate, r'It is an? (?<level>info) \(blue\)\.');
      final rule = ruleById('cell-types.GR7');
      expect(
        rule.value,
        Known<RuleValue>(LevelRuleValue(_levels[m.namedGroup('level')]!)),
      );
      _sourced(rule.sources, missingDate);
    });

    test('$redoAfter the delay before the offer to redo the positive check is '
        'the number and unit of the sentence', () {
      final m = _read(
        redoAfter,
        r'after (?<n>\d+) (?<unit>hours) by '
        r'default',
      );
      final rule = ruleById('cell-types.GR3');
      expect(
        rule.value,
        Known<RuleValue>(
          NumberRuleValue(_number(m), _units[m.namedGroup('unit')]),
        ),
      );
      _sourced(rule.sources, redoAfter);
    });

    // The largest delay that a diver may set for the offer to redo the
    // positive check is not a sentence of REQUIREMENTS.md: it is Arnaud's
    // answer to R18 (a) of docs/step-7/questions-for-arnaud.md (question on
    // line 39, his answer on line 41: "a) Yes (up to 24h). b) Yes (it's
    // his/her responsibility)"), put on the cell types sheet as the general
    // rule GR14 (decision D117 (c)). The number and the unit are read out
    // of his answer and out of the block of the sheet at test time, never
    // typed here, and the shipped file must hold the same, with his answer
    // as its source. Its question names no requirement.
    claimedRules.add(redoOfferLargestDelayRule);
    test('R18 (a), "Yes (up to ...h)": the largest delay a diver may set for '
        'the offer to redo the positive check is, in the shipped file, the '
        'number and unit of his answer (questions-for-arnaud.md, line 41) '
        'and of the block GR14 of docs/content/cell-types.md, read by the '
        'one reader of the application', () {
      // A pattern holds no number of its own: digits after letters are names
      // (GR3, R18), and what it reads is in the files.
      bool holdsNoNumber(String pattern) => !pattern
          .replaceAll(r'\d', '')
          .replaceAll(RegExp('[A-Za-z]+[0-9]+'), '')
          .contains(RegExp('[0-9]'));
      final questions = File('docs/step-7/questions-for-arnaud.md')
          .readAsLinesSync();
      expect(
        questions[38],
        startsWith(
          '**R18. The delay of the offer to redo the positive check, as a '
          'setting.**',
        ),
        reason: 'line 39 is the question R18',
      );
      expect(
        questions[38],
        contains('(a) Is there a largest delay that a diver may set?'),
      );
      const answerPattern =
          r'^- Arnaud: a\) Yes \(up to (?<n>\d+)(?<unit>h)\)\. b\) Yes';
      expect(holdsNoNumber(answerPattern), isTrue);
      final answer = RegExp(answerPattern).firstMatch(questions[40]);
      expect(answer, isNotNull, reason: 'line 41 is his answer to R18');
      final sheet = File('docs/content/cell-types.md').readAsStringSync();
      const blockPattern =
          r'\n### General rule GR14\n- What: largest delay that a diver may '
          r'set, in the settings, for the offer to redo the positive check, '
          r'whose delay by default is GR3\n- Value: (?<n>\d+) (?<unit>h)\n'
          r'  - Origin: ANSWER GENERAL R18\n';
      expect(holdsNoNumber(blockPattern), isTrue);
      final block = RegExp(blockPattern).firstMatch(sheet);
      expect(block, isNotNull, reason: 'the block GR14 of the sheet');
      expect(block!.namedGroup('n'), answer!.namedGroup('n'));
      expect(block.namedGroup('unit'), answer.namedGroup('unit'));
      final rule = ruleById(redoOfferLargestDelayRule);
      final unit = FormatUnit.values.singleWhere(
        (u) => u.wire == answer.namedGroup('unit'),
      );
      expect(unit, _units['hours']);
      expect(
        rule.value,
        Known<RuleValue>(NumberRuleValue(_number(answer), unit)),
      );
      expect(
        rule.sources.any(
          (s) => s.kind == SourceKind.arnaud && s.reference == 'GENERAL R18',
        ),
        isTrue,
        reason: 'the shipped rule gives his answer R18 as its source',
      );
      // The application reads that number, in whole hours.
      expect(
        readRedoOfferLargestHours(file),
        RuleUsable(int.parse(answer.namedGroup('n')!), rule),
      );
    });
  });

  test('each level, each part of the worksheet definition and each general '
      'rule of the shipped file is claimed by exactly one group above', () {
    expect(claimedLevels, unorderedEquals(file.levels.map((l) => l.id)));
    expect(claimedLevels.toSet(), hasLength(claimedLevels.length));
    expect(
      claimedParts,
      unorderedEquals(parts.definition.parts.map((p) => p.id)),
    );
    expect(file.definitions, hasLength(1));
    expect(claimedRules, unorderedEquals(file.generalRules.map((g) => g.id)));
    expect(claimedRules.toSet(), hasLength(claimedRules.length));
  });
}
