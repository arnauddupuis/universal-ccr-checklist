// The home screen: what the application ships, from the database through a
// repository (here the invented catalogue of test/support/app_fixtures.dart,
// INVENTED names and titles), the draft notice, and the failure screen.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/app.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show SheetStatus;
import 'package:universal_ccr_checklist/data/repositories/catalogue_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/ui/home/data_failure_view.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';

import '../../support/app_fixtures.dart';

/// Test fixture: data that is still being opened.
class _Opening implements ApplicationData {
  final Completer<Never> never = Completer<Never>();

  @override
  Future<Never> catalogue() => never.future;
}

final Finder _notice = find.byKey(const Key('draftNotice'));

Future<void> _startOnHome(
  WidgetTester tester, {
  ApplicationData? data,
  Locale? locale,
  RecordingLog? log,
}) async {
  if (data is _Opening) {
    // The indicator of the opening turns for ever: the frames are pumped,
    // never settled.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      UniversalCcrChecklistApp(
        settings: storeWithDisclaimerSkipped(),
        data: data,
        log: log ?? RecordingLog(),
        locale: locale,
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    return;
  }
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: data,
    locale: locale,
    log: log,
  );
}

/// The four themes, as the phone asks for them.
final Map<String, (Brightness, bool, ThemeData)> _themes = {
  'light': (Brightness.light, false, AppThemes.light),
  'dark': (Brightness.dark, false, AppThemes.dark),
  'light high contrast': (Brightness.light, true, AppThemes.lightHighContrast),
  'dark high contrast': (Brightness.dark, true, AppThemes.darkHighContrast),
};

Future<void> _meetsTheGuidelines(WidgetTester tester) async {
  // Rule R8.9 of docs/step-5/research/uiux.md: the four guidelines of
  // flutter_test on every screen; default P14 of the plan: "contrast of at
  // least 4.5:1 everywhere" (rule R8.10).
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
  await expectLater(
    tester,
    meetsGuideline(
      CustomMinimumContrastGuideline(
        finder: find.byType(Text),
        minimumRatio: 4.5,
      ),
    ),
  );
}

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  testWidgets('each model, and under it its lists by their titles, in the '
      'order of its file, with their kind', (tester) async {
    await _startOnHome(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    final names = [
      'Invented draft rebreather',
      'Invented checklist',
      'Invented reminder',
      en.homeTitleNotDecided,
      en.homeNameNotDecided,
      'Invented sealed checklist',
    ];
    var last = double.negativeInfinity;
    for (final name in names) {
      expect(find.text(name), findsOneWidget, reason: name);
      final top = tester.getTopLeft(find.text(name)).dy;
      expect(top, greaterThan(last), reason: name);
      last = top;
    }
    expect(find.text(en.homeKindChecklist), findsNWidgets(2));
    expect(find.text(en.homeKindReminder), findsOneWidget);
    expect(find.text(en.homeKindNotDecided), findsOneWidget);
  });

  testWidgets('an undecided name, title or kind is shown as not decided, '
      'never as an empty line', (tester) async {
    await _startOnHome(tester);
    for (final text in tester.widgetList<Text>(find.byType(Text))) {
      expect(text.data, isNotNull);
      expect(text.data!.trim(), isNotEmpty);
    }
    expect(find.text(en.homeTitleNotDecided), findsOneWidget);
    expect(find.text(en.homeNameNotDecided), findsOneWidget);
  });

  testWidgets('the notice of a draft: under a model whose sheet is not '
      'sealed, and under no other; its English words are those of the '
      'example of REQUIREMENTS.md: "Draft, not validated: do not use it for '
      'a dive"', (tester) async {
    await _startOnHome(tester);
    expect(
      en.homeDraftNotice,
      'Draft, not validated: do not use it for a dive',
    );
    expect(_notice, findsOneWidget);
    expect(
      find.descendant(of: _notice, matching: find.text(en.homeDraftNotice)),
      findsOneWidget,
    );
    final notice = tester.getRect(_notice);
    // Under the name of the draft model, above its lists and the sealed model.
    expect(
      notice.top,
      greaterThan(
        tester.getRect(find.text('Invented draft rebreather')).bottom,
      ),
    );
    expect(
      notice.bottom,
      lessThan(tester.getRect(find.text('Invented checklist')).top),
    );
    expect(
      notice.bottom,
      lessThan(tester.getRect(find.text(en.homeNameNotDecided)).top),
    );
  });

  testWidgets('the screen shows the notice exactly where the repository '
      'says that a model needs it, whatever the state of its own sheet: the '
      'screen computes nothing', (tester) async {
    for (final (sheet, needed) in [
      (SheetStatus.sealed, true),
      (SheetStatus.sealed, false),
      (SheetStatus.draft, true),
      (SheetStatus.none, true),
    ]) {
      final model = inventedCatalogue().last;
      await _startOnHome(
        tester,
        data: FixedApplicationData(
          catalogue: FixedCatalogue([
            CatalogueModel(
              modelKey: model.modelKey,
              name: model.name,
              defaultLanguage: model.defaultLanguage,
              sheet: sheet,
              showsDraftNotice: needed,
              lists: model.lists,
            ),
          ]),
        ),
      );
      expect(
        _notice,
        findsNWidgets(needed ? 1 : 0),
        reason: '${sheet.name} $needed',
      );
    }
  });

  testWidgets('a title in the language of the application when the file '
      'holds it, else in the default language of the file', (tester) async {
    await _startOnHome(tester, locale: const Locale('fr'));
    final fr = lookupAppLocalizations(const Locale('fr'));
    expect(find.text('Liste inventée'), findsOneWidget);
    expect(find.text('Invented reminder'), findsOneWidget);
    expect(find.text(fr.homeDraftNotice), findsOneWidget);
  });

  testWidgets('touching a list does nothing yet', (tester) async {
    await _startOnHome(tester);
    await tester.tap(find.text('Invented checklist'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('while the data is opened, the screen says so; the disclaimer '
      'does not wait for it', (tester) async {
    await startApp(tester, InMemorySettingsStore(), data: _Opening());
    // The disclaimer is shown, the data still opening behind it.
    expect(find.text(en.disclaimerAccept), findsOneWidget);
    await tester.tap(find.text(en.disclaimerAccept));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text(en.homeLoading), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('data that cannot be opened: the failure screen stands in '
      'place of the home screen, and the disclaimer is shown as always', (
    tester,
  ) async {
    final log = RecordingLog();
    await startApp(
      tester,
      InMemorySettingsStore(),
      log: log,
      data: FixedApplicationData(
        failure: const ApplicationDataException(
          DataStage.database,
          'DatabaseFileRefusedException',
        ),
      ),
    );
    expect(find.text(en.disclaimerAccept), findsOneWidget);
    await tapAccept(tester);
    expect(find.byType(DataFailureView), findsOneWidget);
    expect(find.text(en.dataFailureTitle), findsOneWidget);
    expect(find.text(en.dataFailureText), findsOneWidget);
    expect(_notice, findsNothing);
    // Logged where it happened, not twice.
    expect(log.errors, isEmpty);
  });

  testWidgets('a catalogue that cannot be read is the failure screen too, '
      'and it is logged with its type', (tester) async {
    final log = RecordingLog();
    await _startOnHome(
      tester,
      log: log,
      data: FixedApplicationData(failure: StateError('fixture: invented')),
    );
    expect(find.byType(DataFailureView), findsOneWidget);
    expect(log.errors.single.error, isA<StateError>());
  });

  testWidgets('no model shipped: the screen says so', (tester) async {
    await _startOnHome(
      tester,
      data: FixedApplicationData(catalogue: FixedCatalogue(const [])),
    );
    expect(find.text(en.homeEmpty), findsOneWidget);
  });

  for (final MapEntry(key: name, value: (brightness, contrast, theme))
      in _themes.entries) {
    for (final MapEntry(key: state, value: data)
        in <String, ApplicationData Function()>{
          'the list with the notice': FixedApplicationData.new,
          'the opening': _Opening.new,
          'the failure': () => FixedApplicationData(
            failure: const ApplicationDataException(
              DataStage.seeding,
              'StateError',
            ),
          ),
        }.entries) {
      testWidgets('$name theme, $state: the accessibility guidelines are met', (
        tester,
      ) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(highContrast: contrast);
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        final semantics = tester.ensureSemantics();
        await _startOnHome(tester, data: data());
        expect(
          Theme.of(tester.element(find.byType(HomeScreen))).colorScheme,
          theme.colorScheme,
        );
        await _meetsTheGuidelines(tester);
        semantics.dispose();
      });
    }
  }

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('${locale.languageCode}: at 200% text size on a small phone, '
        'the list, the notice and the failure screen do not overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final texts = lookupAppLocalizations(locale);
      await _startOnHome(tester, locale: locale);
      expect(tester.takeException(), isNull);
      expect(find.text(texts.homeDraftNotice), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Invented sealed checklist'),
        100,
      );
      expect(tester.takeException(), isNull);
      await _startOnHome(
        tester,
        locale: locale,
        data: FixedApplicationData(
          failure: const ApplicationDataException(
            DataStage.database,
            'DatabaseFileRefusedException',
          ),
        ),
      );
      expect(find.text(texts.dataFailureText), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
