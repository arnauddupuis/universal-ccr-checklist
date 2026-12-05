// Every date, label, message and size in this file is a test fixture, not a
// shipped value. The labels and messages are placeholders: the field takes all
// its texts from its caller.
//
// REQUIREMENTS.md, "Platform and distribution": "Dates: YYYY-MM-DD."
// REQUIREMENTS.md, "Checklists": "The date needs to be changeable by hand (it
// is a pre-filled editable field) in case the diver wants to add its past
// checklist manually."
// REQUIREMENTS.md, "Platform and distribution": "Languages: English by
// default, with translations for French, Spanish, German and Polish."
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/widgets/date_field/date_field.dart';

const languages = ['en', 'fr', 'es', 'de', 'pl'];
const fieldLabel = 'label-fixture';
const fieldHint = 'hint-fixture';
const calendarLabel = 'calendar-button-fixture';

String errorFixture(DateFieldError e) => 'error-fixture-${e.name}';

/// The values the field reported, and the value its parent holds.
class Host {
  final List<CalendarDate> reported = [];
  CalendarDate? value;
  late StateSetter setState;
}

Widget harness(
  Host host, {
  String language = 'en',
  CalendarDate? earliest,
  CalendarDate? latest,
  double? minTouchTarget,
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
            return CalendarDateField(
              value: host.value,
              onChanged: (v) {
                host.reported.add(v);
                setState(() => host.value = v);
              },
              label: fieldLabel,
              hint: fieldHint,
              errorMessage: errorFixture,
              calendarButtonLabel: calendarLabel,
              earliest: earliest,
              latest: latest,
              minTouchTarget: minTouchTarget ?? kMinInteractiveDimension,
            );
          },
        ),
      ),
    ),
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
        expect(host.reported, [CalendarDate(2026, 11, 30)]);
        await leaveField(tester);
        expect(find.text('2026-11-30'), findsOneWidget);
        expect(find.textContaining('error-fixture'), findsNothing);
      });

      testWidgets('a wrong date shows its message and keeps the last date', (
        tester,
      ) async {
        final host = Host()..value = CalendarDate(2026, 12, 2);
        await tester.pumpWidget(harness(host, language: language));
        await tester.enterText(textField, '2026-02-30');
        await tester.pump();
        // Not while typing (research uiux.md, R3.18).
        expect(find.textContaining('error-fixture'), findsNothing);
        await pressDone(tester);
        expect(find.text('error-fixture-dayOutOfRange'), findsOneWidget);
        expect(host.reported, isEmpty);
        expect(host.value, CalendarDate(2026, 12, 2));
        // The wrong text stays for the diver to correct; it is not replaced.
        expect(fieldText(tester), '2026-02-30');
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
        await tester.tap(
          find.descendant(of: dialog, matching: find.text('15')),
        );
        await tester.pump();
        await tester.tap(find.text(strings.okButtonLabel));
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsNothing);
        expect(host.reported, [CalendarDate(2026, 12, 15)]);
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
      final host = Host();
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
      final host = Host()..value = CalendarDate(2026, 6, 15);
      await tester.pumpWidget(
        harness(
          host,
          earliest: CalendarDate(2026, 1, 1),
          latest: CalendarDate(2026, 12, 31),
        ),
      );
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
        await leaveField(tester);
        expect(find.text(errorFixture(error)), findsOneWidget, reason: text);
      }
      expect(host.reported, isEmpty);
      expect(host.value, CalendarDate(2026, 6, 15));
    });

    testWidgets('the limits themselves are accepted', (tester) async {
      final host = Host();
      await tester.pumpWidget(
        harness(
          host,
          earliest: CalendarDate(2026, 1, 1),
          latest: CalendarDate(2026, 12, 31),
        ),
      );
      await tester.enterText(textField, '2026-01-01');
      await tester.enterText(textField, '2026-12-31');
      await leaveField(tester);
      expect(host.reported, [
        CalendarDate(2026, 1, 1),
        CalendarDate(2026, 12, 31),
      ]);
      expect(find.textContaining('error-fixture'), findsNothing);
    });

    testWidgets('once shown, the message follows the text and goes when valid', (
      tester,
    ) async {
      final host = Host()..value = CalendarDate(2026, 6, 15);
      await tester.pumpWidget(harness(host));
      await tester.enterText(textField, '2026-02-30');
      await pressDone(tester);
      expect(find.text('error-fixture-dayOutOfRange'), findsOneWidget);
      await tester.enterText(textField, '2026-02-2');
      await tester.pump();
      expect(find.text('error-fixture-wrongShape'), findsOneWidget);
      await tester.enterText(textField, '2026-02-28');
      await tester.pump();
      expect(find.textContaining('error-fixture'), findsNothing);
      expect(host.reported, [CalendarDate(2026, 2, 28)]);
      // After a valid date, a new error waits for the end of the typing again.
      await tester.enterText(textField, '2026-02-2');
      await tester.pump();
      expect(find.textContaining('error-fixture'), findsNothing);
    });

    testWidgets('typing the same date again reports nothing new', (
      tester,
    ) async {
      final host = Host()..value = CalendarDate(2026, 6, 15);
      await tester.pumpWidget(harness(host));
      await tester.enterText(textField, '2026-06-1');
      await tester.enterText(textField, '2026-06-15');
      await tester.pump();
      expect(host.reported, isEmpty);
    });

    testWidgets('an empty field carries the hint and the label of the caller', (
      tester,
    ) async {
      await tester.pumpWidget(harness(Host()));
      expect(fieldText(tester), '');
      final decoration = tester.widget<TextField>(textField).decoration!;
      expect(decoration.hintText, fieldHint);
      expect(decoration.labelText, fieldLabel);
      await tester.tap(textField);
      await tester.pump();
      expect(find.text(fieldHint), findsOneWidget);
    });
  });

  group('the caller', () {
    testWidgets('can replace the date, which replaces the text', (
      tester,
    ) async {
      final host = Host()..value = CalendarDate(2026, 6, 15);
      await tester.pumpWidget(harness(host));
      await tester.enterText(textField, '2026-02-30');
      await pressDone(tester);
      host.setState(() => host.value = CalendarDate(2025, 1, 2));
      await tester.pump();
      expect(fieldText(tester), '2025-01-02');
      expect(find.textContaining('error-fixture'), findsNothing);
      host.setState(() => host.value = null);
      await tester.pump();
      expect(fieldText(tester), '');
      expect(host.reported, isEmpty);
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
      expect(host.reported, isEmpty);
      expect(fieldText(tester), '2026-12-02');
    });

    testWidgets('opens on the latest date when the field has none after it', (
      tester,
    ) async {
      final host = Host();
      await tester.pumpWidget(
        harness(
          host,
          earliest: CalendarDate(2020, 3, 1),
          latest: CalendarDate(2020, 3, 20),
        ),
      );
      await tester.tap(find.byTooltip(calendarLabel));
      await tester.pumpAndSettle();
      final dialog = find.byType(Dialog);
      final strings = MaterialLocalizations.of(tester.element(dialog));
      // A day after the latest cannot be chosen.
      await tester.tap(find.descendant(of: dialog, matching: find.text('25')));
      await tester.pump();
      await tester.tap(find.text(strings.okButtonLabel));
      await tester.pumpAndSettle();
      expect(host.reported, [CalendarDate(2020, 3, 20)]);
      expect(fieldText(tester), '2020-03-20');
    });

    testWidgets('opens on the earliest date when the date is before it', (
      tester,
    ) async {
      final host = Host()..value = CalendarDate(2019, 1, 1);
      await tester.pumpWidget(
        harness(
          host,
          earliest: CalendarDate(2020, 3, 10),
          latest: CalendarDate(2020, 3, 20),
        ),
      );
      await tester.tap(find.byTooltip(calendarLabel));
      await tester.pumpAndSettle();
      final strings = MaterialLocalizations.of(
        tester.element(find.byType(Dialog)),
      );
      await tester.tap(find.text(strings.okButtonLabel));
      await tester.pumpAndSettle();
      expect(host.reported, [CalendarDate(2020, 3, 10)]);
      expect(fieldText(tester), '2020-03-10');
    });
  });

  group('accessibility', () {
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
