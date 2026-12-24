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

// The shared widget of the warnings of the age of a cell
// (lib/widgets/cell_age/cell_age_warnings.dart), on INVENTED warnings and
// dates (test/support/home_fixtures.dart): what each box says and how it is
// drawn. It judges nothing: what it shows is what the repository gives. The
// requirements are named by the tests of the home screen, on the shipped
// files (test/startup/home_cells_test.dart); this file proves the decisions
// of the presentation (D40 (k), D43 (n) and (o), D44 (f), (h) and (x), D45
// (j)).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/app.dart'
    show applicationLocalizationsDelegates;
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show CellKind, FormatUnit, Quantity, WarningLevel;
import 'package:universal_ccr_checklist/data/format/format_values.dart'
    show Decided, Known, Undecided;
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/theme/warning_level_colours.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/widgets/cell_age/cell_age_warnings.dart';

import '../../support/home_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final WarningLevelColours _colours = AppThemes.light
    .extension<WarningLevelColours>()!;

/// The kinds a cell type file may give (the enum of the format, no type).
const Decided<CellKind> _galvanic = Known(CellKind.galvanic);
const Decided<CellKind> _solidState = Known(CellKind.solidState);

Future<void> _show(
  WidgetTester tester,
  CellAgeToday age,
  CellDatesToday? dates, {
  CellAgeMode mode = CellAgeMode.home,
  Decided<CellKind>? kind,
}) => tester.pumpWidget(
  MaterialApp(
    theme: AppThemes.light,
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: applicationLocalizationsDelegates,
    home: Scaffold(
      body: SingleChildScrollView(
        child: CellAgeWarnings(age: age, dates: dates, mode: mode, kind: kind),
      ),
    ),
  ),
);

List<NoticeBox> _boxes(WidgetTester tester) =>
    tester.widgetList<NoticeBox>(find.byType(NoticeBox)).toList();

CellAgeJudged _one(JudgedWarning warning, {List<Why> mayBeHigher = const []}) =>
    CellAgeJudged(warnings: [ShownWarning(warning, mayBeHigher: mayBeHigher)]);

void main() {
  final months = _en.ageMonths(fixtureMonths);
  final years = _en.ageYears(fixtureYears);
  final day = fixtureReachedDay.format();

  testWidgets('the time before a limit counted from the installation of a '
      'galvanic cell: the word of its level first, the limit, and the day it '
      'is reached, in the colours and with the icon of its level', (
    tester,
  ) async {
    await _show(
      tester,
      _one(
        fixtureWarning(
          level: WarningLevel.info,
          cause: WarningCause.cellAgeNearing,
        ),
      ),
      fixtureBothDates(),
      kind: _galvanic,
    );
    final box = _boxes(tester).single;
    expect(
      box.text,
      _en.warningLine(
        _en.warningLevelInfo,
        _en.cellAgeNearingInstallation(months, day),
      ),
    );
    expect(box.text, startsWith('Info: '));
    expect(box.style, same(_colours.info));
    expect(
      find.descendant(
        of: find.byType(NoticeBox),
        matching: find.byIcon(_colours.info.icon),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the limit is found by its key among the dates: a limit of '
      'the manufacture says so, never the installation', (tester) async {
    await _show(
      tester,
      _one(
        fixtureWarning(
          level: WarningLevel.info,
          cause: WarningCause.cellAgeNearing,
          key: fixtureManufactureKey,
        ),
      ),
      fixtureBothDates(),
      kind: _galvanic,
    );
    expect(
      _boxes(tester).single.text,
      _en.warningLine(
        _en.warningLevelInfo,
        _en.cellAgeNearingLimitManufacture(months, day),
      ),
    );
    // And the limit of the installation, with the same number, says the
    // installation: the two are told apart by the dates, not by the number.
    await _show(
      tester,
      _one(
        fixtureWarning(
          level: WarningLevel.warning,
          cause: WarningCause.cellAge,
        ),
      ),
      fixtureBothDates(),
    );
    expect(
      _boxes(tester).single.text,
      _en.warningLine(
        _en.warningLevelWarning,
        _en.cellAgeReachedInstallation(months),
      ),
    );
    expect(_boxes(tester).single.style, same(_colours.warning));
  });

  testWidgets('a limit reached, counted in years, edited by the diver, whose '
      'level may be higher: "or higher: not decided yet" and "(edited)" '
      'beside the number (decision D44 (h))', (tester) async {
    await _show(
      tester,
      _one(
        fixtureWarning(
          level: WarningLevel.warning,
          cause: WarningCause.cellAge,
          key: fixtureManufactureKey,
          number: fixtureYears,
          unit: FormatUnit.years,
          edited: true,
        ),
        mayBeHigher: const [WaitsFor('fixture.Q1')],
      ),
      fixtureBothDates(),
    );
    expect(
      _boxes(tester).single.text,
      _en.warningAtLeastLine(
        _en.warningLevelWarning,
        _en.cellAgeReachedManufacture('$years ${_en.cellEditedLevel}'),
      ),
    );
  });

  testWidgets('the time before a limit edited by the diver: "(edited)" right '
      'after the number, the day first (decisions D44 (h), D51 (i))', (
    tester,
  ) async {
    await _show(
      tester,
      _one(
        fixtureWarning(
          level: WarningLevel.info,
          cause: WarningCause.cellAgeNearing,
          edited: true,
        ),
      ),
      fixtureBothDates(),
      kind: _galvanic,
    );
    final text = _boxes(tester).single.text;
    expect(
      text,
      _en.warningLine(
        _en.warningLevelInfo,
        _en.cellAgeNearingInstallation('$months ${_en.cellEditedLevel}', day),
      ),
    );
    expect(text, contains('$months ${_en.cellEditedLevel} '));
    expect(text.indexOf(day), lessThan(text.indexOf(months)));
  });

  testWidgets('an edited limit whose number cannot be told: "(edited)" after '
      'the sentence, the only place left', (tester) async {
    await _show(
      tester,
      _one(
        fixtureWarning(
          level: WarningLevel.warning,
          cause: WarningCause.cellAge,
          number: null,
          unit: null,
          edited: true,
        ),
      ),
      fixtureBothDates(),
    );
    expect(
      _boxes(tester).single.text,
      _en.warningLine(
        _en.warningLevelWarning,
        '${_en.cellAgeReachedNoLimit} ${_en.cellEditedLevel}',
      ),
    );
  });

  for (final locale in AppLocalizations.supportedLocales) {
    test('${locale.languageCode}: the sentence of a limit that is near puts '
        'the day before the limit, so that the day is never read as the day '
        'of the installation or of the manufacture (decision D51 (i))', () {
      final texts = lookupAppLocalizations(locale);
      // TEST FIXTURES: markers in place of the limit and of the day.
      for (final sentence in [
        texts.cellAgeNearingInstallation('LIMIT', 'DAY'),
        texts.cellAgeNearingLimitInstallation('LIMIT', 'DAY'),
        texts.cellAgeNearingLimitManufacture('LIMIT', 'DAY'),
      ]) {
        expect(
          sentence.indexOf('DAY'),
          lessThan(sentence.indexOf('LIMIT')),
          reason: sentence,
        );
        expect(sentence.indexOf('DAY'), isNonNegative, reason: sentence);
      }
    });
  }

  testWidgets('a day that the sheet leaves open: the limit without the day', (
    tester,
  ) async {
    await _show(
      tester,
      _one(
        fixtureWarning(
          level: WarningLevel.info,
          cause: WarningCause.cellAgeNearing,
        ),
      ),
      fixtureDates([
        (fixtureInstallationKey, Quantity.ageFromInstallation, null),
      ]),
      kind: _galvanic,
    );
    expect(
      _boxes(tester).single.text,
      _en.warningLine(
        _en.warningLevelInfo,
        _en.cellAgeNearingInstallationNoDate(months),
      ),
    );
  });

  for (final (name, dates) in <(String, CellDatesToday?)>[
    ('no dates', null),
    ('dates that could not be read', const CellDatesNotRead()),
    (
      'dates of other limits only',
      fixtureDates([('fixture.other', Quantity.ageFromInstallation, null)]),
    ),
  ]) {
    testWidgets('$name: the warning is shown, without the name of its limit, '
        'in the neutral words even for a galvanic cell: which limit raised '
        'it cannot be told (decision D100 (c))', (tester) async {
      await _show(
        tester,
        CellAgeJudged(
          warnings: [
            ShownWarning(
              fixtureWarning(
                level: WarningLevel.info,
                cause: WarningCause.cellAgeNearing,
              ),
            ),
            ShownWarning(
              fixtureWarning(
                level: WarningLevel.warning,
                cause: WarningCause.cellAge,
              ),
            ),
          ],
        ),
        dates,
        kind: _galvanic,
      );
      expect(
        [for (final b in _boxes(tester)) b.text],
        [
          _en.warningLine(_en.warningLevelInfo, _en.cellAgeNearingLimitNoLimit),
          _en.warningLine(_en.warningLevelWarning, _en.cellAgeReachedNoLimit),
        ],
      );
    });
  }

  testWidgets('a limit that is not a whole number of months or years is '
      'shown without its number: "end of life" for the limit from the '
      'installation of a galvanic cell, the neutral words when the kind is '
      'not given (decision D100 (c))', (tester) async {
    final age = _one(
      fixtureWarning(
        level: WarningLevel.info,
        cause: WarningCause.cellAgeNearing,
        unit: FormatUnit.hours,
      ),
    );
    await _show(tester, age, fixtureBothDates(), kind: _galvanic);
    expect(
      _boxes(tester).single.text,
      _en.warningLine(_en.warningLevelInfo, _en.cellAgeNearingNoLimit),
    );
    await _show(tester, age, fixtureBothDates());
    expect(
      _boxes(tester).single.text,
      _en.warningLine(_en.warningLevelInfo, _en.cellAgeNearingLimitNoLimit),
    );
  });

  // Decision D100 (c): "end of life" only for a galvanic cell and its limit
  // from the installation date. REQUIREMENTS.md, line 145: "The date of
  // installation drives the end of life"; line
  // 147 calls the limit from the manufacture date "purely argumentative";
  // line 151 gives a solid state sensor "a 5 year limit".
  for (final (name, kind, installationText, manufactureText)
      in <(String, Decided<CellKind>?, String, String)>[
        (
          'a galvanic cell',
          _galvanic,
          _en.cellAgeNearingInstallation(
            _en.ageMonths(fixtureMonths),
            fixtureReachedDay.format(),
          ),
          _en.cellAgeNearingLimitManufacture(
            _en.ageMonths(fixtureMonths),
            fixtureReachedDay.format(),
          ),
        ),
        for (final (other, otherKind) in <(String, Decided<CellKind>?)>[
          ('a solid state sensor', _solidState),
          (
            'a kind that its sheet leaves open',
            const Undecided<CellKind>('fixture.Q9'),
          ),
          ('a kind not given to the line (the run screen)', null),
        ])
          (
            other,
            otherKind,
            _en.cellAgeNearingLimitInstallation(
              _en.ageMonths(fixtureMonths),
              fixtureReachedDay.format(),
            ),
            _en.cellAgeNearingLimitManufacture(
              _en.ageMonths(fixtureMonths),
              fixtureReachedDay.format(),
            ),
          ),
      ]) {
    testWidgets('$name: the time before its limit from the installation and '
        'before its limit from the manufacture, each in its words (decision '
        'D100 (c))', (tester) async {
      for (final (key, expected) in [
        (fixtureInstallationKey, installationText),
        (fixtureManufactureKey, manufactureText),
      ]) {
        await _show(
          tester,
          _one(
            fixtureWarning(
              level: WarningLevel.info,
              cause: WarningCause.cellAgeNearing,
              key: key,
            ),
          ),
          fixtureBothDates(),
          kind: kind,
        );
        expect(
          _boxes(tester).single.text,
          _en.warningLine(_en.warningLevelInfo, expected),
        );
      }
    });
  }

  testWidgets('the missing dates have their sentences; a cause with no '
      'sentence of its own is shown, never dropped', (tester) async {
    await _show(
      tester,
      CellAgeJudged(
        warnings: [
          for (final cause in [
            WarningCause.cellManufactureDateMissing,
            WarningCause.cellInstallationDateMissing,
            WarningCause.valueLimit,
          ])
            ShownWarning(
              fixtureWarning(
                level: WarningLevel.critical,
                cause: cause,
                number: null,
                unit: null,
              ),
            ),
        ],
      ),
      null,
    );
    expect(
      [for (final b in _boxes(tester)) b.text],
      [
        _en.warningLine(
          _en.warningLevelCritical,
          _en.cellManufactureDateMissing,
        ),
        _en.warningLine(
          _en.warningLevelCritical,
          _en.cellInstallationDateMissing,
        ),
        _en.warningLine(_en.warningLevelCritical, _en.cellWarningOther),
      ],
    );
    for (final b in _boxes(tester)) {
      expect(b.style, same(_colours.critical));
    }
  });

  testWidgets('what cannot be judged is a neutral box, with no colour of a '
      'level and the icon of none, each reason with its sentence', (
    tester,
  ) async {
    final reasons = {
      NotJudgedReason.cellTypeUnknown: _en.cannotJudgeCellTypeUnknown,
      NotJudgedReason.manufactureDateNotADate:
          _en.cannotJudgeManufactureDateNotADate,
      NotJudgedReason.ageNotABound: _en.cannotJudgeAgeLimit,
      NotJudgedReason.notWholeCalendarCount: _en.cannotJudgeAgeLimit,
      NotJudgedReason.generalRuleMissing: _en.cannotJudgeGeneralRule,
      NotJudgedReason.generalRuleForm: _en.cannotJudgeGeneralRule,
      NotJudgedReason.zeroDivisor: _en.cannotJudgeOther,
    };
    await _show(
      tester,
      CellAgeJudged(
        cannotJudge: [
          for (final r in reasons.keys)
            NotJudged(
              place: const RunPlace(cellId: 1),
              what: null,
              why: Because(r),
            ),
        ],
      ),
      null,
    );
    expect(
      [for (final b in _boxes(tester)) b.text],
      [for (final t in reasons.values) _en.cellAgeCannotBeJudged(t)],
    );
    for (final b in _boxes(tester)) {
      expect(b.style, isNull);
    }
    expect(find.byIcon(neutralIcon), findsNWidgets(reasons.length));
    for (final style in [_colours.info, _colours.warning, _colours.critical]) {
      expect(find.byIcon(style.icon), findsNothing);
      expect(style.icon, isNot(neutralIcon));
    }
  });

  testWidgets('cell types that cannot be built: one neutral box, never "no '
      'warning" (decision D43 (n))', (tester) async {
    await _show(tester, const CellAgeNotJudged(), const CellDatesNotRead());
    final box = _boxes(tester).single;
    expect(box.text, _en.cellAgeCannotBeJudgedAll);
    expect(box.style, isNull);
  });

  testWidgets('a level left open by a draft sheet: not on the home screen, '
      'on the screen of the cell as "not decided yet" with its question', (
    tester,
  ) async {
    final age = CellAgeJudged(
      notDecided: const [
        NotJudged(
          place: RunPlace(cellId: 1),
          what: 'fixture.LV-open',
          why: WaitsFor('fixture.Q7'),
        ),
      ],
    );
    expect(CellAgeWarnings.showsAnything(age, CellAgeMode.home), isFalse);
    expect(CellAgeWarnings.showsAnything(age, CellAgeMode.cell), isTrue);
    await _show(tester, age, null);
    expect(find.byType(NoticeBox), findsNothing);
    await _show(tester, age, null, mode: CellAgeMode.cell);
    final box = _boxes(tester).single;
    expect(box.text, _en.cellNotDecidedYet('fixture.Q7'));
    expect(box.style, isNull);
  });

  testWidgets('a cell with nothing to say draws nothing: no sentence says '
      'that all is well (decision D44 (f))', (tester) async {
    final nothing = CellAgeJudged();
    expect(CellAgeWarnings.showsAnything(nothing, CellAgeMode.home), isFalse);
    expect(CellAgeWarnings.showsAnything(nothing, CellAgeMode.cell), isFalse);
    await _show(tester, nothing, fixtureBothDates(), mode: CellAgeMode.cell);
    expect(find.byType(NoticeBox), findsNothing);
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('the screen reader reads each box as one node whose label '
      'holds the word of its level (rule R3.21)', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(
      tester,
      _one(
        fixtureWarning(
          level: WarningLevel.warning,
          cause: WarningCause.cellAge,
        ),
      ),
      fixtureBothDates(),
    );
    final text = _en.warningLine(
      _en.warningLevelWarning,
      _en.cellAgeReachedInstallation(months),
    );
    expect(find.bySemanticsLabel(text), findsOneWidget);
    semantics.dispose();
  });
}
