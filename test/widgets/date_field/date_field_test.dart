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

// Every date, label, message and size in this file is a test fixture, not a
// shipped value, except defaultDateFieldGap, the shipped default gap, which is
// asserted against its source in its own test (research uiux.md, R1.4). The
// labels and messages are placeholders: the field takes all its texts from
// its caller.
//
// PLAT-14. REQUIREMENTS.md, "Platform and distribution": "Dates: YYYY-MM-DD."
// REQUIREMENTS.md, "Checklists": "The date needs to be changeable by hand (it
// is a pre-filled editable field) in case the diver wants to add its past
// checklist manually."
// REQUIREMENTS.md, "Platform and distribution": "Languages: English by
// default, with translations for French, Spanish, German and Polish."
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/dates/parse_result.dart';
import 'package:universal_ccr_checklist/widgets/date_field/date_field.dart';

const languages = ['en', 'fr', 'es', 'de', 'pl'];
const fieldLabel = 'label-fixture';
const fieldHint = 'hint-fixture';
const calendarLabel = 'calendar-button-fixture';
const otherButtonLabel = 'other-button-fixture';

String errorFixture(DateFieldError e) => 'error-fixture-${e.name}';

/// What the field reported, and what its parent holds and gives it.
class Host {
  /// Every result the field reported, in order.
  final List<DateFieldResult> results = [];

  /// The date the parent holds.
  CalendarDate? value;

  /// When true, the parent keeps its date instead of a reported one.
  bool refuse = false;

  CalendarDate? earliest;
  CalendarDate? latest;
  late StateSetter setState;

  /// The dates the field reported, in order.
  List<CalendarDate?> get reported => [
    for (final r in results)
      if (r case Parsed(:final value)) value,
  ];
}

Widget harness(
  Host host, {
  String language = 'en',
  bool allowEmpty = false,
  double? minTouchTarget,
  double? gap,
  bool otherButton = false,
}) {
  return MaterialApp(
    locale: Locale(language),
    supportedLocales: [for (final l in languages) Locale(l)],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: StatefulBuilder(
          builder: (context, setState) {
            host.setState = setState;
            return Column(
              children: [
                CalendarDateField(
                  value: host.value,
                  onChanged: (r) {
                    host.results.add(r);
                    setState(() {
                      if (r case Parsed(:final value) when !host.refuse) {
                        host.value = value;
                      }
                    });
                  },
                  allowEmpty: allowEmpty,
                  label: fieldLabel,
                  hint: fieldHint,
                  errorMessage: errorFixture,
                  calendarButtonLabel: calendarLabel,
                  earliest: host.earliest,
                  latest: host.latest,
                  minTouchTarget: minTouchTarget ?? kMinInteractiveDimension,
                  gap: gap ?? defaultDateFieldGap,
                ),
                // Another control of the screen: a tap on it does not take
                // the focus from the field.
                if (otherButton)
                  ElevatedButton(
                    onPressed: () {},
                    child: const Text(otherButtonLabel),
                  ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

/// Fails if the field shows a text that is not the date its parent holds
/// while the last thing the parent heard is not a refusal.
void expectCallerKnows(WidgetTester tester, Host host) {
  final shown = fieldText(tester);
  if (shown == (host.value?.format() ?? '')) return;
  expect(
    host.results.isNotEmpty ? host.results.last : null,
    isA<Refused<CalendarDate?, DateFieldError>>(),
    reason: 'the field shows "$shown", the parent holds ${host.value}',
  );
}

Finder get textField => find.byType(TextField);

String fieldText(WidgetTester tester) =>
    tester.widget<TextField>(textField).controller!.text;

Future<void> leaveField(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump();
}

/// Fails unless [finder] sits in [language], with the Material texts of that
/// language and not the English fallback of MaterialApp.
void expectLanguage(WidgetTester tester, Finder finder, String language) {
  final element = tester.element(finder);
  expect(Localizations.localeOf(element).languageCode, language);
  expect(MaterialLocalizations.of(element), isA<GlobalMaterialLocalizations>());
}

Future<void> pressDone(WidgetTester tester) async {
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pump();
}

typedef Result = DateFieldResult;

Result accepted(CalendarDate? date) =>
    Parsed<CalendarDate?, DateFieldError>(date);

Result refused(DateFieldError error) =>
    Refused<CalendarDate?, DateFieldError>(error);

Finder get shownError => find.textContaining('error-fixture');

void main() {
  for (final language in languages) {
    group('in "$language"', () {
      testWidgets('shows the given date as YYYY-MM-DD', (tester) async {
        final host = Host()..value = CalendarDate(2026, 12, 2);
        await tester.pumpWidget(harness(host, language: language));
        expect(find.text('2026-12-02'), findsOneWidget);
        expect(find.text(fieldLabel), findsOneWidget);
        expectLanguage(tester, textField, language);
      });

      testWidgets('a typed date is reported and shown as typed', (
        tester,
      ) async {
        final host = Host()..value = CalendarDate(2026, 12, 2);
        await tester.pumpWidget(harness(host, language: language));
        await tester.enterText(textField, '2026-11-30');
        await tester.pump();
        expect(host.results, [accepted(CalendarDate(2026, 11, 30))]);
        await leaveField(tester);
        expect(find.text('2026-11-30'), findsOneWidget);
        expect(shownError, findsNothing);
        expectCallerKnows(tester, host);
      });

      testWidgets('a wrong date is reported as refused, and keeps the date', (
        tester,
      ) async {
        final host = Host()..value = CalendarDate(2026, 12, 2);
        await tester.pumpWidget(harness(host, language: language));
        await tester.enterText(textField, '2026-02-30');
        await tester.pump();
        // The caller knows at once; the diver reads the message when the
        // typing ends (research uiux.md, R3.18).
        expect(host.results, [refused(DateFieldError.dayOutOfRange)]);
        expect(shownError, findsNothing);
        await pressDone(tester);
        expect(find.text('error-fixture-dayOutOfRange'), findsOneWidget);
        expect(host.value, CalendarDate(2026, 12, 2));
        // The wrong text stays for the diver to correct; it is not replaced.
        expect(fieldText(tester), '2026-02-30');
        expectCallerKnows(tester, host);
      });

      testWidgets('a date picked in the calendar is shown as YYYY-MM-DD', (
        tester,
      ) async {
        final host = Host()..value = CalendarDate(2026, 12, 2);
        await tester.pumpWidget(harness(host, language: language));
        await tester.tap(find.byTooltip(calendarLabel));
        await tester.pumpAndSettle();
        final dialog = find.byType(Dialog);
        expect(dialog, findsOneWidget);
        // The calendar only: no typed entry inside the picker
        // (research build-test.md, 2.3).
        expect(
          find.descendant(of: dialog, matching: find.byType(TextField)),
          findsNothing,
        );
        expectLanguage(tester, dialog, language);
        final strings = MaterialLocalizations.of(tester.element(dialog));
        // What the doc comment of the field says Material writes itself: the
        // header shows the selected date in the regional medium format of
        // the language, not YYYY-MM-DD (review S1, a question for Arnaud).
        expect(
          find.descendant(
            of: dialog,
            matching: find.text(
              strings.formatMediumDate(CalendarDate(2026, 12, 2).toDateTime()),
            ),
          ),
          findsOneWidget,
        );
        await tester.tap(
          find.descendant(of: dialog, matching: find.text('15')),
        );
        await tester.pump();
        await tester.tap(find.text(strings.okButtonLabel));
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsNothing);
        expect(host.results, [accepted(CalendarDate(2026, 12, 15))]);
        expect(fieldText(tester), '2026-12-15');
        expect(find.text('2026-12-15'), findsOneWidget);
      });
    });
  }

  group('typing', () {
    testWidgets('asks for the date and time keyboard, with no corrections', (
      tester,
    ) async {
      await tester.pumpWidget(harness(Host()));
      final field = tester.widget<TextField>(textField);
      expect(field.keyboardType, TextInputType.datetime);
      expect(field.autocorrect, isFalse);
      expect(field.enableSuggestions, isFalse);
      expect(field.textInputAction, TextInputAction.done);
    });

    testWidgets('keeps digits and hyphens only, and adds nothing', (
      tester,
    ) async {
      final host = Host()..value = CalendarDate(2026, 6, 15);
      await tester.pumpWidget(harness(host));
      await tester.enterText(textField, '2026/12/05');
      await tester.pump();
      expect(fieldText(tester), '20261205');
      await tester.enterText(textField, '2026');
      await tester.pump();
      expect(fieldText(tester), '2026');
      await pressDone(tester);
      expect(find.text('error-fixture-wrongShape'), findsOneWidget);
      expect(host.reported, isEmpty);
    });

    testWidgets('each refusal shows the message the caller gave for it', (
      tester,
    ) async {
      final host = Host()
        ..value = CalendarDate(2026, 6, 15)
        ..earliest = CalendarDate(2026, 1, 1)
        ..latest = CalendarDate(2026, 12, 31);
      await tester.pumpWidget(harness(host));
      final cases = <String, DateFieldError>{
        '': DateFieldError.empty,
        '2026-6-15': DateFieldError.wrongShape,
        '0000-06-15': DateFieldError.yearOutOfRange,
        '2026-13-15': DateFieldError.monthOutOfRange,
        '2026-06-31': DateFieldError.dayOutOfRange,
        '2025-12-31': DateFieldError.beforeEarliest,
        '2027-01-01': DateFieldError.afterLatest,
      };
      for (final MapEntry(key: text, value: error) in cases.entries) {
        await tester.enterText(textField, text);
        expect(host.results.last, refused(error), reason: text);
        await leaveField(tester);
        expect(find.text(errorFixture(error)), findsOneWidget, reason: text);
        expectCallerKnows(tester, host);
      }
      expect(host.reported, isEmpty);
      expect(host.value, CalendarDate(2026, 6, 15));
    });

    testWidgets('the limits themselves are accepted', (tester) async {
      final host = Host()
        ..value = CalendarDate(2026, 6, 15)
        ..earliest = CalendarDate(2026, 1, 1)
        ..latest = CalendarDate(2026, 12, 31);
      await tester.pumpWidget(harness(host));
      await tester.enterText(textField, '2026-01-01');
      await tester.enterText(textField, '2026-12-31');
      await leaveField(tester);
      expect(host.reported, [
        CalendarDate(2026, 1, 1),
        CalendarDate(2026, 12, 31),
      ]);
      expect(shownError, findsNothing);
    });

    testWidgets('a keystroke does not change the message on screen', (
      tester,
    ) async {
      // Research uiux.md, R3.18: "A range check runs when the field loses
      // focus or the keyboard's "done" key is pressed, not at each
      // keystroke."
      final host = Host()..value = CalendarDate(2026, 6, 15);
      await tester.pumpWidget(harness(host));
      await tester.enterText(textField, '2026-02-30');
      await pressDone(tester);
      expect(find.text('error-fixture-dayOutOfRange'), findsOneWidget);
      await tester.enterText(textField, '2026-02-2');
      await tester.pump();
      expect(find.text('error-fixture-dayOutOfRange'), findsOneWidget);
      await pressDone(tester);
      expect(find.text('error-fixture-wrongShape'), findsOneWidget);
      await tester.enterText(textField, '2026-02-28');
      await tester.pump();
      expect(find.text('error-fixture-wrongShape'), findsOneWidget);
      // The caller already has the date.
      expect(host.value, CalendarDate(2026, 2, 28));
      await leaveField(tester);
      expect(shownError, findsNothing);
      expect(host.results, [
        refused(DateFieldError.dayOutOfRange),
        refused(DateFieldError.wrongShape),
        accepted(CalendarDate(2026, 2, 28)),
      ]);
    });

    testWidgets('typing the date the caller holds reports nothing', (
      tester,
    ) async {
      final host = Host()..value = CalendarDate(2026, 6, 15);
      await tester.pumpWidget(harness(host));
      await tester.enterText(textField, '2026-06-15');
      await tester.pump();
      expect(host.results, isEmpty);
    });

    testWidgets('going back to a date after a refusal is reported', (
      tester,
    ) async {
      final host = Host()..value = CalendarDate(2026, 6, 15);
      await tester.pumpWidget(harness(host));
      await tester.enterText(textField, '2026-06-1');
      await tester.enterText(textField, '2026-06-15');
      await tester.pump();
      expect(host.results, [
        refused(DateFieldError.wrongShape),
        accepted(CalendarDate(2026, 6, 15)),
      ]);
      expectCallerKnows(tester, host);
    });

    testWidgets('an empty field carries the hint and the label of the caller', (
      tester,
    ) async {
      await tester.pumpWidget(harness(Host(), allowEmpty: true));
      expect(fieldText(tester), '');
      final decoration = tester.widget<TextField>(textField).decoration!;
      // Widgets, not hintText and labelText, which are cut to one line.
      expect(
        find.descendant(
          of: find.byWidget(decoration.hint!),
          matching: find.text(fieldHint),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byWidget(decoration.label!),
          matching: find.text(fieldLabel),
        ),
        findsOneWidget,
      );
      await tester.tap(textField);
      await tester.pump();
      expect(find.text(fieldHint), findsOneWidget);
    });
  });

  // Review M1: the field never shows a text that is not the caller's date
  // unless the caller has been told that the text is refused.
  group('the caller always knows what the text stands for', () {
    testWidgets('when another control is tapped while the text is refused', (
      tester,
    ) async {
      final host = Host()..value = CalendarDate(2026, 12, 2);
      await tester.pumpWidget(harness(host, otherButton: true));
      await tester.enterText(textField, '2026-02-30');
      await tester.tap(find.text(otherButtonLabel));
      await tester.pump();
      // The tap does not take the focus, so no error is on screen yet...
      expect(tester.widget<TextField>(textField).focusNode!.hasFocus, isTrue);
      // ...but the caller knows the text is not a date.
      expect(host.results.last, refused(DateFieldError.dayOutOfRange));
      expect(host.value, CalendarDate(2026, 12, 2));
      expectCallerKnows(tester, host);
    }, variant: TargetPlatformVariant.mobile());

    testWidgets('when an edit passes through a valid date and leaves it', (
      tester,
    ) async {
      final host = Host()..value = CalendarDate(2026, 3, 28);
      await tester.pumpWidget(harness(host));
      await tester.enterText(textField, '2026-02-28');
      await tester.pump();
      expectCallerKnows(tester, host);
      await tester.enterText(textField, '2026-02-2');
      await tester.pump();
      expect(host.results, [
        accepted(CalendarDate(2026, 2, 28)),
        refused(DateFieldError.wrongShape),
      ]);
      expectCallerKnows(tester, host);
    });
  });

  group('two changes of the text in one frame', () {
    testWidgets('a date adopted by the caller does not replace newer text', (
      tester,
    ) async {
      final host = Host()..value = CalendarDate(2026, 3, 28);
      await tester.pumpWidget(harness(host));
      await tester.showKeyboard(textField);
      // No frame between the two edits: the caller adopts 2026-02-28 and
      // rebuilds only after the diver has typed on.
      tester.testTextInput.enterText('2026-02-28');
      tester.testTextInput.enterText('2026-02-2');
      await tester.pump();
      expect(fieldText(tester), '2026-02-2');
      expect(host.value, CalendarDate(2026, 2, 28));
      expect(host.results, [
        accepted(CalendarDate(2026, 2, 28)),
        refused(DateFieldError.wrongShape),
      ]);
      expectCallerKnows(tester, host);
    });

    testWidgets('a date refused by the caller is replaced by its own', (
      tester,
    ) async {
      final host = Host()
        ..value = CalendarDate(2026, 3, 28)
        ..refuse = true;
      await tester.pumpWidget(harness(host));
      await tester.showKeyboard(textField);
      tester.testTextInput.enterText('2026-02-28');
      tester.testTextInput.enterText('2026-02-27');
      await tester.pump();
      expect(fieldText(tester), '2026-03-28');
      expectCallerKnows(tester, host);
    });

    testWidgets('a new date of the caller replaces the text', (tester) async {
      final host = Host()..value = CalendarDate(2026, 3, 28);
      await tester.pumpWidget(harness(host));
      await tester.showKeyboard(textField);
      tester.testTextInput.enterText('2026-02-28');
      tester.testTextInput.enterText('2026-02-2');
      host.setState(() => host.value = CalendarDate(2025, 1, 1));
      await tester.pump();
      expect(fieldText(tester), '2025-01-01');
      expect(shownError, findsNothing);
    });
  });

  group('may be empty', () {
    testWidgets('a cleared field reports no date, with no error', (
      tester,
    ) async {
      final host = Host()..value = CalendarDate(2026, 6, 15);
      await tester.pumpWidget(harness(host, allowEmpty: true));
      await tester.enterText(textField, '');
      await pressDone(tester);
      expect(host.results, [accepted(null)]);
      expect(host.value, isNull);
      expect(shownError, findsNothing);
      expectCallerKnows(tester, host);
    });

    testWidgets('no date given shows an empty field with no error', (
      tester,
    ) async {
      final host = Host();
      await tester.pumpWidget(harness(host, allowEmpty: true));
      await tester.pump();
      expect(fieldText(tester), '');
      expect(shownError, findsNothing);
      expect(host.results, isEmpty);
    });
  });

  group('may not be empty', () {
    testWidgets('a cleared field is refused and keeps the date', (
      tester,
    ) async {
      final host = Host()..value = CalendarDate(2026, 6, 15);
      await tester.pumpWidget(harness(host));
      await tester.enterText(textField, '');
      await pressDone(tester);
      expect(host.results, [refused(DateFieldError.empty)]);
      expect(host.value, CalendarDate(2026, 6, 15));
      expect(find.text('error-fixture-empty'), findsOneWidget);
    });

    testWidgets('no date given is reported, and shown when left', (
      tester,
    ) async {
      final host = Host();
      await tester.pumpWidget(harness(host));
      await tester.pump();
      expect(host.results, [refused(DateFieldError.empty)]);
      // Not when the field is built (research uiux.md, R3.18).
      expect(shownError, findsNothing);
      await tester.showKeyboard(textField);
      await leaveField(tester);
      expect(find.text('error-fixture-empty'), findsOneWidget);
    });

    testWidgets('a caller that forbids the empty field gets it refused', (
      tester,
    ) async {
      final host = Host();
      var allowEmpty = true;
      late StateSetter outer;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            outer = setState;
            return harness(host, allowEmpty: allowEmpty);
          },
        ),
      );
      expect(host.results, isEmpty);
      outer(() => allowEmpty = false);
      await tester.pump();
      expect(host.results, [refused(DateFieldError.empty)]);
      expect(shownError, findsNothing);
    });
  });

  group('the caller', () {
    testWidgets('can replace the date, which replaces the text', (
      tester,
    ) async {
      final host = Host()..value = CalendarDate(2026, 6, 15);
      await tester.pumpWidget(harness(host, allowEmpty: true));
      await tester.enterText(textField, '2026-02-30');
      await pressDone(tester);
      host.setState(() => host.value = CalendarDate(2025, 1, 2));
      await tester.pump();
      expect(fieldText(tester), '2025-01-02');
      expect(shownError, findsNothing);
      host.setState(() => host.value = null);
      await tester.pump();
      expect(fieldText(tester), '');
      expect(shownError, findsNothing);
      await tester.pump();
      // Only the refusal the diver typed was reported.
      expect(host.results, [refused(DateFieldError.dayOutOfRange)]);
    });

    // Review S2.
    testWidgets('that keeps its date gets it shown again', (tester) async {
      final host = Host()
        ..value = CalendarDate(2026, 12, 2)
        ..refuse = true;
      await tester.pumpWidget(harness(host));
      await tester.enterText(textField, '2026-11-30');
      await tester.pump();
      expect(host.results, [accepted(CalendarDate(2026, 11, 30))]);
      expect(fieldText(tester), '2026-12-02');
      expectCallerKnows(tester, host);
    });

    testWidgets('that keeps its date over a picked one gets it shown again', (
      tester,
    ) async {
      final host = Host()
        ..value = CalendarDate(2026, 12, 2)
        ..refuse = true;
      await tester.pumpWidget(harness(host));
      await tester.tap(find.byTooltip(calendarLabel));
      await tester.pumpAndSettle();
      final dialog = find.byType(Dialog);
      final strings = MaterialLocalizations.of(tester.element(dialog));
      await tester.tap(find.descendant(of: dialog, matching: find.text('15')));
      await tester.pump();
      await tester.tap(find.text(strings.okButtonLabel));
      await tester.pumpAndSettle();
      expect(host.results, [accepted(CalendarDate(2026, 12, 15))]);
      expect(fieldText(tester), '2026-12-02');
      expectCallerKnows(tester, host);
    });

    // Review S5.
    testWidgets('that narrows the limits gets the refusal shown and told', (
      tester,
    ) async {
      final host = Host()..value = CalendarDate(2026, 12, 2);
      await tester.pumpWidget(harness(host));
      host.setState(() => host.latest = CalendarDate(2026, 6, 1));
      await tester.pump();
      expect(find.text('error-fixture-afterLatest'), findsOneWidget);
      expect(host.results, [refused(DateFieldError.afterLatest)]);
      host.setState(() => host.earliest = CalendarDate(2026, 12, 3));
      host.setState(() => host.latest = null);
      await tester.pump();
      expect(find.text('error-fixture-beforeEarliest'), findsOneWidget);
      expect(host.results.last, refused(DateFieldError.beforeEarliest));
      host.setState(() => host.earliest = null);
      await tester.pump();
      expect(shownError, findsNothing);
      expect(host.results.last, accepted(CalendarDate(2026, 12, 2)));
    });

    testWidgets('that gives a date outside its limits gets it refused', (
      tester,
    ) async {
      final host = Host()
        ..value = CalendarDate(2026, 12, 2)
        ..latest = CalendarDate(2026, 6, 1);
      await tester.pumpWidget(harness(host));
      expect(find.text('error-fixture-afterLatest'), findsOneWidget);
      await tester.pump();
      expect(host.results, [refused(DateFieldError.afterLatest)]);
      host.setState(() => host.value = CalendarDate(2026, 5, 1));
      await tester.pump();
      expect(shownError, findsNothing);
    });

    // The field alone, so that the error widget of a failed assertion has
    // the whole screen.
    Widget bare(CalendarDate? earliest, CalendarDate? latest) => MaterialApp(
      home: Material(
        child: CalendarDateField(
          value: null,
          onChanged: (_) {},
          allowEmpty: true,
          label: fieldLabel,
          hint: fieldHint,
          errorMessage: errorFixture,
          calendarButtonLabel: calendarLabel,
          earliest: earliest,
          latest: latest,
        ),
      ),
    );

    testWidgets('may not give an earliest date after the latest', (
      tester,
    ) async {
      await tester.pumpWidget(
        bare(CalendarDate(2026, 6, 2), CalendarDate(2026, 6, 1)),
      );
      expect(tester.takeException(), isA<AssertionError>());
    });

    testWidgets('may not change the limits so that they cross', (tester) async {
      await tester.pumpWidget(bare(null, CalendarDate(2026, 6, 1)));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        bare(CalendarDate(2026, 6, 2), CalendarDate(2026, 6, 1)),
      );
      expect(tester.takeException(), isA<AssertionError>());
    });
  });

  group('the calendar', () {
    testWidgets('cancelled, changes nothing', (tester) async {
      final host = Host()..value = CalendarDate(2026, 12, 2);
      await tester.pumpWidget(harness(host));
      await tester.tap(find.byTooltip(calendarLabel));
      await tester.pumpAndSettle();
      final strings = MaterialLocalizations.of(
        tester.element(find.byType(Dialog)),
      );
      await tester.tap(find.text(strings.cancelButtonLabel));
      await tester.pumpAndSettle();
      expect(host.results, isEmpty);
      expect(fieldText(tester), '2026-12-02');
    });

    testWidgets('opens on the latest date when the field has none after it', (
      tester,
    ) async {
      final host = Host()
        ..earliest = CalendarDate(2020, 3, 1)
        ..latest = CalendarDate(2020, 3, 20);
      await tester.pumpWidget(harness(host, allowEmpty: true));
      await tester.tap(find.byTooltip(calendarLabel));
      await tester.pumpAndSettle();
      final dialog = find.byType(Dialog);
      final strings = MaterialLocalizations.of(tester.element(dialog));
      // A day after the latest cannot be chosen.
      await tester.tap(find.descendant(of: dialog, matching: find.text('25')));
      await tester.pump();
      await tester.tap(find.text(strings.okButtonLabel));
      await tester.pumpAndSettle();
      expect(host.results, [accepted(CalendarDate(2020, 3, 20))]);
      expect(fieldText(tester), '2020-03-20');
    });

    testWidgets('opens on the earliest date when the date is before it', (
      tester,
    ) async {
      final host = Host()
        ..value = CalendarDate(2019, 1, 1)
        ..earliest = CalendarDate(2020, 3, 10)
        ..latest = CalendarDate(2020, 3, 20);
      await tester.pumpWidget(harness(host));
      await tester.pump();
      expect(host.results, [refused(DateFieldError.beforeEarliest)]);
      await tester.tap(find.byTooltip(calendarLabel));
      await tester.pumpAndSettle();
      final strings = MaterialLocalizations.of(
        tester.element(find.byType(Dialog)),
      );
      await tester.tap(find.text(strings.okButtonLabel));
      await tester.pumpAndSettle();
      expect(host.results.last, accepted(CalendarDate(2020, 3, 10)));
      expect(fieldText(tester), '2020-03-10');
      expect(shownError, findsNothing);
    });

    testWidgets('opens on the typed date, and a pick clears the message', (
      tester,
    ) async {
      final host = Host()..value = CalendarDate(2026, 6, 15);
      await tester.pumpWidget(harness(host));
      await tester.enterText(textField, '2026-07-04');
      await tester.enterText(textField, '2026-07-0');
      await pressDone(tester);
      expect(find.text('error-fixture-wrongShape'), findsOneWidget);
      // A refused text: the calendar opens on the caller's date.
      await tester.tap(find.byTooltip(calendarLabel));
      await tester.pumpAndSettle();
      final strings = MaterialLocalizations.of(
        tester.element(find.byType(Dialog)),
      );
      await tester.tap(find.text(strings.okButtonLabel));
      await tester.pumpAndSettle();
      expect(fieldText(tester), '2026-07-04');
      expect(shownError, findsNothing);
      expect(host.results.last, accepted(CalendarDate(2026, 7, 4)));
    });
  });

  group('layout', () {
    test('by default, the gap is the 8 dp of research uiux.md R1.4', () {
      // Research docs/step-5/research/uiux.md, R1.4: "Two adjacent touch
      // targets are separated by at least 8 dp."
      expect(defaultDateFieldGap, 8);
      final field = CalendarDateField(
        value: null,
        onChanged: (_) {},
        allowEmpty: true,
        label: fieldLabel,
        hint: fieldHint,
        errorMessage: errorFixture,
        calendarButtonLabel: calendarLabel,
      );
      expect(field.gap, defaultDateFieldGap);
    });

    for (final gap in [defaultDateFieldGap, 12.0]) {
      // 12 is a test fixture.
      testWidgets('the text box and the button are $gap apart', (tester) async {
        await tester.pumpWidget(harness(Host(), allowEmpty: true, gap: gap));
        final box = tester.getRect(textField);
        final button = tester.getRect(find.byType(IconButton));
        expect(button.left - box.right, gap);
      });
    }
  });

  group('accessibility', () {
    testWidgets('at twice the text size on a narrow phone, a long label, a '
        'long hint and a long error are never cut: each takes the lines it '
        'needs (decision D56 (b)); the error is neutral, with an icon, and '
        'read with the field (decision D56 (c))', (tester) async {
      // TEST FIXTURES: a narrow phone, twice the text size, long texts.
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final handle = tester.ensureSemantics();
      const long = 'long-fixture long-fixture long-fixture long-fixture';
      for (final text in ['', '2026-02-30']) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: CalendarDateField(
                  value: null,
                  onChanged: (_) {},
                  allowEmpty: true,
                  label: 'label $long',
                  hint: 'hint $long',
                  errorMessage: (e) => 'error $long ${e.name}',
                  calendarButtonLabel: calendarLabel,
                ),
              ),
            ),
          ),
        );
        await tester.enterText(textField, text);
        await pressDone(tester);
        if (text.isEmpty) {
          await tester.tap(textField);
          await tester.pumpAndSettle();
        }
        for (final element in find.byType(RichText).evaluate()) {
          final paragraph = element.renderObject! as RenderParagraph;
          final said = paragraph.text.toPlainText();
          if (!said.contains('long-fixture')) continue;
          expect(paragraph.didExceedMaxLines, isFalse, reason: said);
          expect(
            paragraph.size.height,
            greaterThanOrEqualTo(
              paragraph.getMinIntrinsicHeight(paragraph.size.width) - 0.5,
            ),
            reason: said,
          );
        }
        expect(tester.takeException(), isNull);
      }
      final error = find.byType(DateFieldMessage);
      expect(error, findsOneWidget);
      final scheme = Theme.of(tester.element(error)).colorScheme;
      expect(
        find.descendant(of: error, matching: find.byType(Icon)),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Text>(
              find.descendant(of: error, matching: find.byType(Text)),
            )
            .style
            ?.color,
        scheme.onSurface,
      );
      // Read with the field, in its node, after its label (decision D58
      // (c)).
      expect(
        tester.getSemantics(textField).label,
        'label $long\nerror $long ${DateFieldError.dayOutOfRange.name}',
      );
      handle.dispose();
    });

    testWidgets('meets the tap target, label and contrast guidelines', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final host = Host()..value = CalendarDate(2026, 12, 2);
      await tester.pumpWidget(harness(host));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await tester.enterText(textField, '2026-02-30');
      await pressDone(tester);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    testWidgets('a larger touch target asked by the caller is met', (
      tester,
    ) async {
      // Test fixture: a size above the 48 of androidTapTargetGuideline.
      const larger = 64.0;
      final handle = tester.ensureSemantics();
      final host = Host()..value = CalendarDate(2026, 12, 2);
      await tester.pumpWidget(harness(host, minTouchTarget: larger));
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(
            size: Size(larger, larger),
            link: 'test fixture',
          ),
        ),
      );
      final button = tester.getSize(find.byType(IconButton));
      expect(button.width, greaterThanOrEqualTo(larger));
      expect(button.height, greaterThanOrEqualTo(larger));
      handle.dispose();
    });
  });
}
