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

// What a write of a screen of the cells says under the button that caused
// it (a refusal, a row gone, a failure: OutcomeNotice) is BROUGHT INTO VIEW
// when it appears, on a phone, at the normal text size and at 200%, and a
// screen reader announces it (its box is a live region).
//
// Why: on a device, "Delete the cell" on a cell that values of recorded
// checklists point to answered with its refusal drawn BELOW the button,
// below the navigation bar: after the diver confirmed, nothing visible
// changed (docs/step-7/trip-release-package-17.md, "Results to read first",
// 4: "its box starts at y 1142, the navigation bar at 1164"; the pictures
// docs/step-7/trip-device-run/pictures-4ee1902/f13-… and f14-…).
//
// Each case puts the button that writes at the very bottom of the visible
// part of the list (where the device had it), confirms, and reads where the
// box of what the write said is drawn: whole inside the visible part of the
// list. The sizes are those of the tests of the screens
// (test/ui/screen_cases/all_cases.dart, smallPhoneAt: 360 x 640) and the
// phone of the device runs (412 x 915), each at 100% and 200%.
//
// TEST FIXTURES, INVENTED: the units, the cells, the day, the refusals and
// the failure that the fake repository answers with.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/routes/units_routes.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_screen.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/home_fixtures.dart' show fixtureNothing;
import '../../support/units_fixtures.dart';
import '../screens_room_test.dart' show loadRoboto;

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// TEST FIXTURE: the moment of the clock, an invented day.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// TEST FIXTURES: the phone of the tests of the screens, and the phone of
/// the device runs (logical pixels).
const List<Size> _phones = [Size(360, 640), Size(412, 915)];

/// TEST FIXTURES: the normal text size and the largest one the tests of the
/// screens use.
const List<double> _scales = [1.0, 2.0];

void _phoneAt(WidgetTester tester, Size size, double scale) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Opens [open] on [units] from the home screen.
Future<void> _open(
  WidgetTester tester,
  RecordingUnits units,
  Future<void> Function(BuildContext context) open,
) async {
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: fixtureUnitsData(units: units),
    clock: _now,
  );
  unawaited(open(tester.element(find.byType(HomeScreen))));
  await tester.pumpAndSettle();
}

/// The list of the screen on top (each screen of the cells is one
/// ListView; a text field holds a Scrollable of its own).
Finder get _list => find
    .descendant(
      of: find.byType(ListView).last,
      matching: find.byType(Scrollable),
    )
    .first;

/// Scrolls the list so that the bottom of [button] is the bottom of the
/// visible part of the list, as far as the list goes; returns whether it
/// got there (a list too short to put it there has room below it).
Future<bool> _buttonAtTheBottom(WidgetTester tester, Finder button) async {
  await scrollTo(tester, button);
  final view = tester.getRect(_list);
  final position = tester.state<ScrollableState>(_list).position;
  final rect = tester.getRect(button);
  final wanted = position.pixels + rect.bottom - view.bottom;
  position.jumpTo(
    wanted.clamp(position.minScrollExtent, position.maxScrollExtent),
  );
  await tester.pumpAndSettle();
  return (tester.getRect(button).bottom - view.bottom).abs() < 0.5;
}

/// Touches the button [key] of the question asked first, scrolled into
/// view inside the question (at 200% its buttons may be below its text).
Future<void> _confirm(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
}

/// Says that the box under [key] is drawn whole inside the visible part of
/// the list, and that it is a live region (announced as it appears).
void _inView(WidgetTester tester, String key, String text) {
  final box = find.descendant(
    of: find.byKey(Key(key)),
    matching: find.byType(NoticeBox),
  );
  expect(tester.widget<NoticeBox>(box).text, text);
  final view = tester.getRect(_list);
  final rect = tester.getRect(box);
  expect(
    rect.top >= view.top - 0.5 && rect.bottom <= view.bottom + 0.5,
    isTrue,
    reason: 'the box $rect is not inside the visible list $view',
  );
  // One node, the box's own, announced as it appears (as the outcomes of
  // the screens of the units: test/ui/units/units_screen_reader_test.dart).
  expect(
    tester.getSemantics(find.descendant(of: box, matching: find.text(text))),
    isSemantics(label: text, isLiveRegion: true),
  );
}

/// Says that [button] is drawn whole inside the visible part of the list:
/// the diver still sees what he touched (the review of the round K19
/// continued, L3).
void _buttonInView(WidgetTester tester, Finder button) {
  final view = tester.getRect(_list);
  final rect = tester.getRect(button);
  expect(
    rect.top >= view.top - 0.5 && rect.bottom <= view.bottom + 0.5,
    isTrue,
    reason: 'the button $rect is not inside the visible list $view',
  );
}

/// Says that the box under [key] holds [text] and is drawn whole BELOW the
/// visible part of the list: the diver would not see it.
void _hidden(WidgetTester tester, String key, String text) {
  // Built below the visible part (the list builds a little beyond its
  // view): a finder that skips what is offstage would not find it.
  final box = find.descendant(
    of: find.byKey(Key(key), skipOffstage: false),
    matching: find.byType(NoticeBox, skipOffstage: false),
    skipOffstage: false,
  );
  expect(tester.widget<NoticeBox>(box).text, text);
  final view = tester.getRect(_list);
  final rect = tester.getRect(box);
  expect(
    rect.top >= view.bottom - 0.5,
    isTrue,
    reason: 'the box $rect is not below the visible list $view',
  );
}

/// Where the box of the first refusal stands once the button is as low in
/// the visible part as the list lets it go.
enum _Room {
  /// Whole below the visible part.
  hidden,

  /// Partly below it.
  cut,

  /// Whole inside it: the list is shorter than the view.
  whole,
}

/// Says that the box under [key] holds [text] and is CUT by the bottom of
/// the visible part of the list: its bottom is below it.
void _cut(WidgetTester tester, String key, String text) {
  final box = find.descendant(
    of: find.byKey(Key(key), skipOffstage: false),
    matching: find.byType(NoticeBox, skipOffstage: false),
    skipOffstage: false,
  );
  expect(tester.widget<NoticeBox>(box).text, text);
  final view = tester.getRect(_list);
  final rect = tester.getRect(box);
  expect(
    rect.top < view.bottom && rect.bottom > view.bottom + 0.5,
    isTrue,
    reason: 'the box $rect is not cut by the bottom of the list $view',
  );
}

/// One screen of the cells whose write is refused a second time with the
/// same words: what it opens on, how it is opened, what is done before the
/// button, the button, the question it asks first (or null), the key of
/// what the write says, its words, and where its box stands on each phone.
typedef _RepeatCase = ({
  String name,
  RecordingUnits Function() units,
  Future<void> Function(BuildContext context) open,
  Future<void> Function(WidgetTester tester)? before,
  String button,
  String? confirm,
  String outcome,
  String text,
  Map<(Size, double), _Room> roomAt,
});

/// TEST FIXTURES: the four screens of the cells that draw a refusal under
/// their button (the brief of the round K19 after its review, M1). Each
/// names the phones ([roomAt]) on which its list, measured with these
/// fixtures, is too short to put its button at the very bottom of the view:
/// there the box of the first refusal is only cut, or stays whole in view
/// (a list shorter than the view), and the case says which; on the other
/// phones it is hidden.
final List<_RepeatCase> _repeatCases = [
  (
    name: 'the screen of a cell, "Delete the cell" confirmed',
    units: () => fixtureCellUnits(cells: [fixtureFullCellDetail()])
      ..writeFailure = const DiverRefusedException(
        DiverRefusal.valuesPointToCell,
      ),
    open: (c) => UnitsRoutes.openCell(c, 71),
    before: null,
    button: 'deleteCell',
    confirm: 'confirmDeleteCell',
    outcome: 'deleteCellOutcome',
    text: _en.refusalValuesPointToCellDelete,
    roomAt: <(Size, double), _Room>{},
  ),
  // The review of the round K19 continued, L2: "Put the cell back" refused
  // a second time.
  (
    name: 'the screen of a cell, "Put the cell back" confirmed',
    units: () => fixtureCellUnits(cells: [fixtureRemovedCellDetail()])
      ..writeFailure = const DiverRefusedException(DiverRefusal.runInProgress),
    open: (c) => UnitsRoutes.openCell(c, 77),
    before: null,
    button: 'putBackCell',
    confirm: 'confirmPutBack',
    outcome: 'putBackOutcome',
    text: _en.refusalRunInProgress,
    roomAt: {(const Size(412, 915), 1.0): _Room.whole},
  ),
  (
    name: 'the removal of a cell',
    units: () => fixtureCellUnits(cells: [fixtureFullCellDetail()])
      ..writeFailure = const DiverRefusedException(DiverRefusal.runInProgress),
    open: (c) => UnitsRoutes.openRemoveCell(c, 71),
    before: null,
    button: 'saveRemoval',
    confirm: null,
    outcome: 'removalOutcome',
    text: _en.refusalRunInProgress,
    roomAt: {
      (const Size(360, 640), 1.0): _Room.cut,
      (const Size(412, 915), 1.0): _Room.whole,
    },
  ),
  (
    name: 'the change of a cell',
    units: () => fixtureCellUnits(units: [_unit5()])
      ..writeFailure = const DiverRefusedException(DiverRefusal.runInProgress),
    open: (c) => UnitsRoutes.openChangeCell(c, 5, 2),
    before: null,
    button: 'confirmChangeCell',
    confirm: null,
    outcome: 'changeOutcome',
    text: _en.refusalRunInProgress,
    roomAt: {(const Size(412, 915), 1.0): _Room.cut},
  ),
  (
    name: 'the form of a new cell',
    units: () =>
        fixtureCellUnits(units: [fixtureUnitDetail(fixtureUnitWith(id: 5))])
          ..writeFailure = const DiverRefusedException(
            DiverRefusal.secondInstalledCell,
          ),
    open: (c) => UnitsRoutes.openNewCell(c, 5, 1),
    before: (tester) =>
        tapScrolled(tester, find.byKey(const ValueKey('type:fixture.CT'))),
    button: 'saveCell',
    confirm: null,
    outcome: 'saveCellOutcome',
    text: _en.refusalSecondInstalledCell,
    roomAt: {(const Size(412, 915), 1.0): _Room.whole},
  ),
];

/// Touches [button] of [c], and the question it asks first when it asks
/// one; the write starts with the last touch. Nothing is pumped after it.
Future<void> _write(WidgetTester tester, _RepeatCase c, Finder button) async {
  await tester.tap(button);
  final confirm = c.confirm;
  if (confirm != null) {
    await tester.pumpAndSettle();
    await _confirm(tester, confirm);
  }
}

/// TEST FIXTURE: the unit 5 of 3 cells installed on invented days.
UnitDetail _unit5() {
  final unit = fixtureUnitWith(id: 5, name: 'Fixture unit five');
  return fixtureUnitDetail(
    unit,
    positions: [
      for (var p = 1; p <= 3; p++)
        PositionToday(p, [
          CellToday(
            fixtureCellWith(
              id: 50 + p,
              unitId: 5,
              position: p,
              installationDate: CalendarDate(2025, 1, p),
            ),
            fixtureNothing(),
            null,
          ),
        ]),
    ],
  );
}

void main() {
  // The Roboto of the Flutter SDK, as the test of every screen measures
  // texts (test/ui/screens_room_test.dart): the font of flutter_test draws
  // every letter one em wide, about twice as wide as the phone, and makes a
  // two-line refusal taller than the whole screen at 200%.
  setUpAll(loadRoboto);
  for (final size in _phones) {
    for (final scale in _scales) {
      final where =
          '${size.width.toInt()} x ${size.height.toInt()} at '
          '${(scale * 100).toInt()}%';
      group('on a phone of $where', () {
        for (final c in _repeatCases) {
          for (final held in [false, true]) {
            final how = held
                ? 'with the write held over several frames'
                : 'with the write answered at once, inside one frame';
            testWidgets('${c.name}: the same refusal a SECOND time, $how, '
                'while its box from the first time is scrolled below the '
                'visible part: brought into view again, whole, and '
                'announced (the review of the round K19, M1)', (tester) async {
              _phoneAt(tester, size, scale);
              final semantics = tester.ensureSemantics();
              final units = c.units();
              await _open(tester, units, c.open);
              await c.before?.call(tester);
              final button = find.byKey(Key(c.button));
              await scrollTo(tester, button);
              await _write(tester, c, button);
              await tester.pumpAndSettle();
              _inView(tester, c.outcome, c.text);
              // The button back as low in the visible part as the list
              // lets it go: the box of the first refusal, under it, is
              // hidden, or cut, or (a list shorter than the view) whole.
              final room = c.roomAt[(size, scale)] ?? _Room.hidden;
              expect(
                await _buttonAtTheBottom(tester, button),
                room == _Room.hidden,
              );
              switch (room) {
                case _Room.hidden:
                  _hidden(tester, c.outcome, c.text);
                case _Room.cut:
                  _cut(tester, c.outcome, c.text);
                case _Room.whole:
                  final position = tester
                      .state<ScrollableState>(_list)
                      .position;
                  expect(position.maxScrollExtent, 0);
                  _inView(tester, c.outcome, c.text);
              }
              final asked = units.writesAsked;
              if (held) {
                units.holdWrites = Completer<void>();
                await _write(tester, c, button);
                await tester.pump();
                await tester.pump(const Duration(milliseconds: 500));
                // The write runs: it was asked, and the box is gone.
                expect(units.writesAsked, asked + 1);
                expect(
                  find.descendant(
                    of: find.byKey(Key(c.outcome), skipOffstage: false),
                    matching: find.byType(NoticeBox, skipOffstage: false),
                    skipOffstage: false,
                  ),
                  findsNothing,
                );
                units.holdWrites!.complete();
                units.holdWrites = null;
              } else {
                await _write(tester, c, button);
                // One frame: the write was asked and already answered, so
                // that no build saw the box empty (the case of M1).
                await tester.pump();
                expect(units.writesAsked, asked + 1);
                expect(
                  tester
                      .widget<NoticeBox>(
                        find.descendant(
                          of: find.byKey(Key(c.outcome), skipOffstage: false),
                          matching: find.byType(NoticeBox, skipOffstage: false),
                          skipOffstage: false,
                        ),
                      )
                      .text,
                  c.text,
                );
              }
              await tester.pumpAndSettle();
              _inView(tester, c.outcome, c.text);
              _buttonInView(tester, button);
              semantics.dispose();
            });
          }

          // The review of the round K19 continued, L1: a rebuild that is not
          // the end of a write (the data changed under the screen, and the
          // screen read it again) does not bring the box into view again.
          testWidgets('${c.name}: refused, then the box scrolled out of the '
              'way and the data changed under the screen (read again): the '
              'list does not move (the review of the round K19 continued, '
              'L1)', (tester) async {
            _phoneAt(tester, size, scale);
            final units = c.units();
            await _open(tester, units, c.open);
            await c.before?.call(tester);
            final button = find.byKey(Key(c.button));
            await scrollTo(tester, button);
            await _write(tester, c, button);
            await tester.pumpAndSettle();
            _inView(tester, c.outcome, c.text);
            await _buttonAtTheBottom(tester, button);
            final position = tester.state<ScrollableState>(_list).position;
            final before = position.pixels;
            for (var i = 0; i < 2; i++) {
              units.emit(
                DataChange({DataArea.cells, DataArea.units}, unitId: 5),
              );
              await tester.pumpAndSettle();
            }
            expect(
              tester.state<ScrollableState>(_list).position.pixels,
              before,
            );
            expect(
              tester
                  .widget<NoticeBox>(
                    find.descendant(
                      of: find.byKey(Key(c.outcome), skipOffstage: false),
                      matching: find.byType(NoticeBox, skipOffstage: false),
                      skipOffstage: false,
                    ),
                  )
                  .text,
              c.text,
            );
          });
        }

        // The review of the round K19 continued, L4: once the box is gone
        // (the diver types again), nothing is brought into view. The case
        // where a scroll to the emptied box would show: the box just below
        // the visible part and still built (within the part the list builds
        // beyond its view), the end of the list further down than the box
        // is tall, and the field the diver types in, just above the button,
        // in view. Not on the phone of the device runs at 100%: the list of
        // this screen is too short there to put the box below the view.
        if (!(size == const Size(412, 915) && scale == 1.0)) {
          testWidgets('the change of a cell refused, the box scrolled just '
              'below the visible part, then the diver types in the date of '
              'manufacture above the button: the box goes, and the list does '
              'not move to where it was (the review of the round K19 continued, '
              'L4)', (tester) async {
            _phoneAt(tester, size, scale);
            final units = fixtureCellUnits(units: [_unit5()])
              ..writeFailure = const DiverRefusedException(
                DiverRefusal.runInProgress,
              );
            await _open(
              tester,
              units,
              (c) => UnitsRoutes.openChangeCell(c, 5, 2),
            );
            final button = find.byKey(const Key('confirmChangeCell'));
            await scrollTo(tester, button);
            await tester.tap(button);
            await tester.pumpAndSettle();
            _inView(tester, 'changeOutcome', _en.refusalRunInProgress);
            final box = find.descendant(
              of: find.byKey(const Key('changeOutcome'), skipOffstage: false),
              matching: find.byType(NoticeBox, skipOffstage: false),
              skipOffstage: false,
            );
            final view = tester.getRect(_list);
            final position = tester.state<ScrollableState>(_list).position;
            // INVENTED: the top of the box 60 px below the visible part.
            position.jumpTo(
              position.pixels - (view.bottom - tester.getRect(box).top) - 60,
            );
            await tester.pumpAndSettle();
            final field = find.descendant(
              of: find.byKey(const Key('changeMade')),
              matching: find.byType(EditableText),
            );
            expect(field, findsOneWidget);
            await tester.showKeyboard(field);
            await tester.pumpAndSettle();
            final before = position.pixels;
            // The box is still built, below the visible part, and the end of
            // the list is further down than the box is tall: a scroll to the
            // emptied box would move the list.
            expect(box, findsOneWidget);
            expect(tester.getRect(box).top, greaterThan(view.bottom));
            expect(
              position.maxScrollExtent - before,
              greaterThan(tester.getRect(box).height),
            );
            await tester.enterText(field, '1');
            await tester.pumpAndSettle();
            expect(box, findsNothing, reason: 'typing takes the box away');
            expect(
              tester.state<ScrollableState>(_list).position.pixels,
              before,
            );
          });
        }

        for (final (refusal, text) in [
          (
            const DiverRefusedException(DiverRefusal.valuesPointToCell),
            _en.refusalValuesPointToCellDelete,
          ),
          (
            const DiverRefusedException(DiverRefusal.runInProgress),
            _en.refusalRunInProgress,
          ),
          (StateError('fixture failure'), _en.commonWriteFailed),
        ]) {
          testWidgets('the screen of a cell: "Delete the cell" confirmed and '
              'answered "$text": the box is brought into view, whole, and '
              'announced; the cell stays (the device run of package 17, '
              'result 4)', (tester) async {
            _phoneAt(tester, size, scale);
            final semantics = tester.ensureSemantics();
            final units = fixtureCellUnits(cells: [fixtureFullCellDetail()])
              ..writeFailure = refusal;
            await _open(tester, units, (c) => UnitsRoutes.openCell(c, 71));
            final button = find.byKey(const Key('deleteCell'));
            expect(await _buttonAtTheBottom(tester, button), isTrue);
            await tester.tap(button);
            await tester.pumpAndSettle();
            await _confirm(tester, 'confirmDeleteCell');
            await tester.pumpAndSettle();
            _inView(tester, 'deleteCellOutcome', text);
            expect(find.byType(CellScreen), findsOneWidget);
            semantics.dispose();
          });
        }

        testWidgets('the screen of a cell: "Put the cell back" confirmed and '
            'refused: the box is brought into view, whole, and announced', (
          tester,
        ) async {
          _phoneAt(tester, size, scale);
          final semantics = tester.ensureSemantics();
          final units = fixtureCellUnits(cells: [fixtureRemovedCellDetail()])
            ..writeFailure = const DiverRefusedException(
              DiverRefusal.runInProgress,
            );
          await _open(tester, units, (c) => UnitsRoutes.openCell(c, 77));
          final button = find.byKey(const Key('putBackCell'));
          expect(
            await _buttonAtTheBottom(tester, button),
            // At 100% the list of this screen may be shorter than the
            // phone: the button then stands as low as the list goes, with
            // room under it. At 200% it is always taller.
            scale == 1.0 ? anything : isTrue,
          );
          await tester.tap(button);
          await tester.pumpAndSettle();
          await _confirm(tester, 'confirmPutBack');
          await tester.pumpAndSettle();
          _inView(tester, 'putBackOutcome', _en.refusalRunInProgress);
          semantics.dispose();
        });

        testWidgets('the removal of a cell refused: the box is brought into '
            'view, whole, and announced', (tester) async {
          _phoneAt(tester, size, scale);
          final semantics = tester.ensureSemantics();
          final units = fixtureCellUnits(cells: [fixtureFullCellDetail()])
            ..writeFailure = const DiverRefusedException(
              DiverRefusal.runInProgress,
            );
          await _open(tester, units, (c) => UnitsRoutes.openRemoveCell(c, 71));
          final button = find.byKey(const Key('saveRemoval'));
          expect(
            await _buttonAtTheBottom(tester, button),
            // At 100% the list of this screen may be shorter than the
            // phone: the button then stands as low as the list goes, with
            // room under it. At 200% it is always taller.
            scale == 1.0 ? anything : isTrue,
          );
          await tester.tap(button);
          await tester.pumpAndSettle();
          // A removal asks first when it asks.
          final confirm = find.byKey(const Key('confirmRemoveCell'));
          if (confirm.evaluate().isNotEmpty) {
            await tester.tap(confirm);
            await tester.pumpAndSettle();
          }
          _inView(tester, 'removalOutcome', _en.refusalRunInProgress);
          semantics.dispose();
        });

        testWidgets('the change of a cell refused: the box is brought into '
            'view, whole, and announced', (tester) async {
          _phoneAt(tester, size, scale);
          final semantics = tester.ensureSemantics();
          final units = fixtureCellUnits(units: [_unit5()])
            ..writeFailure = const DiverRefusedException(
              DiverRefusal.runInProgress,
            );
          await _open(
            tester,
            units,
            (c) => UnitsRoutes.openChangeCell(c, 5, 2),
          );
          final button = find.byKey(const Key('confirmChangeCell'));
          expect(
            await _buttonAtTheBottom(tester, button),
            // At 100% the list of this screen may be shorter than the
            // phone: the button then stands as low as the list goes, with
            // room under it. At 200% it is always taller.
            scale == 1.0 ? anything : isTrue,
          );
          await tester.tap(button);
          await tester.pumpAndSettle();
          _inView(tester, 'changeOutcome', _en.refusalRunInProgress);
          semantics.dispose();
        });

        testWidgets('the form of a new cell refused: the box is brought into '
            'view, whole, and announced', (tester) async {
          _phoneAt(tester, size, scale);
          final semantics = tester.ensureSemantics();
          final units =
              fixtureCellUnits(
                  units: [fixtureUnitDetail(fixtureUnitWith(id: 5))],
                )
                ..writeFailure = const DiverRefusedException(
                  DiverRefusal.secondInstalledCell,
                );
          await _open(tester, units, (c) => UnitsRoutes.openNewCell(c, 5, 1));
          await tapScrolled(
            tester,
            find.byKey(const ValueKey('type:fixture.CT')),
          );
          final button = find.byKey(const Key('saveCell'));
          expect(
            await _buttonAtTheBottom(tester, button),
            // At 100% the list of this screen may be shorter than the
            // phone: the button then stands as low as the list goes, with
            // room under it. At 200% it is always taller.
            scale == 1.0 ? anything : isTrue,
          );
          await tester.tap(button);
          await tester.pumpAndSettle();
          _inView(tester, 'saveCellOutcome', _en.refusalSecondInstalledCell);
          semantics.dispose();
        });
      });
    }
  }

  // Round K21 (the report of round K20, "A sentence the code proved false"):
  // a box that leaves the built part of the list and is built again by a
  // scroll was brought into view again, as at the end of a write, and the
  // list jumped to it under the diver's finger. The box is brought into view
  // at the end of a write only, never because the list built it again.
  group('on the phone of the device runs, 412 x 915 at 200%', () {
    // TEST FIXTURES: the screens whose list, measured with these fixtures,
    // is too short there for the box to leave the built part of the list
    // (the list builds a little beyond its view): their box stays built,
    // and the list must not move either.
    const tooShort = {'the removal of a cell'};
    for (final c in _repeatCases) {
      final stillBuilt = tooShort.contains(c.name);
      testWidgets('${c.name}: refused (the box brought into view), then the '
          'list scrolled to its top, where the box is ${stillBuilt ? 'still built (a list too short)' : 'no longer built'}, then '
          'scrolled back down slowly past it: the list goes where the finger '
          'takes it and never jumps to the box (round K21)', (tester) async {
        _phoneAt(tester, const Size(412, 915), 2.0);
        final units = c.units();
        await _open(tester, units, c.open);
        await c.before?.call(tester);
        final button = find.byKey(Key(c.button));
        await scrollTo(tester, button);
        await _write(tester, c, button);
        await tester.pumpAndSettle();
        _inView(tester, c.outcome, c.text);
        final position = tester.state<ScrollableState>(_list).position;
        final end = position.pixels;
        position.jumpTo(0);
        await tester.pumpAndSettle();
        expect(
          find.byKey(Key(c.outcome), skipOffstage: false),
          stillBuilt ? findsOneWidget : findsNothing,
          reason: 'whether the box is still built at the top of the list',
        );
        // INVENTED: steps of 20 px, one frame and its post-frame work each.
        var at = 0.0;
        var builtAgain = false;
        while (at < end) {
          at = (at + 20).clamp(0, end);
          position.jumpTo(at);
          await tester.pump();
          await tester.pump();
          builtAgain |= find
              .byKey(Key(c.outcome), skipOffstage: false)
              .evaluate()
              .isNotEmpty;
          expect(position.pixels, at, reason: 'the list jumped');
        }
        expect(builtAgain, isTrue, reason: 'the box was built at the end');
        await tester.pumpAndSettle();
        expect(position.pixels, end);
        _inView(tester, c.outcome, c.text);
      });
    }
  });

  // The review of round K21, S4: a box built for the FIRST time with an
  // outcome not yet brought into view (the write ended while the list was
  // scrolled away, so the box was not built) is brought into view as it is
  // built (`_SeenOutcomeNoticeState.initState`), once; built again later by
  // a scroll, it is not brought into view again (round K21).
  group('on the phone of the device runs, 412 x 915 at 200%, the write ending '
      'while its box is not built (the review of round K21, S4)', () {
    // TEST FIXTURES: the screens whose list is too short there for the box
    // to leave the built part of the list (as in the group above).
    const tooShort = {'the removal of a cell'};
    for (final c in _repeatCases) {
      if (tooShort.contains(c.name)) continue;
      testWidgets('${c.name}: the write held, the list scrolled to its top '
          '(the box not built), the write answered there: the list does not '
          'move; scrolled down slowly, the box is brought into view ONCE as '
          'it is first built; scrolled away and back down slowly, the list '
          'never jumps to it again', (tester) async {
        _phoneAt(tester, const Size(412, 915), 2.0);
        final units = c.units();
        await _open(tester, units, c.open);
        await c.before?.call(tester);
        final button = find.byKey(Key(c.button));
        await scrollTo(tester, button);
        final asked = units.writesAsked;
        units.holdWrites = Completer<void>();
        await _write(tester, c, button);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(units.writesAsked, asked + 1, reason: 'the write runs');
        final position = tester.state<ScrollableState>(_list).position;
        position.jumpTo(0);
        await tester.pumpAndSettle();
        final box = find.byKey(Key(c.outcome), skipOffstage: false);
        expect(box, findsNothing, reason: 'the box is not built at the top');
        // The write is answered while the box is not built.
        units.holdWrites!.complete();
        units.holdWrites = null;
        await tester.pumpAndSettle();
        expect(position.pixels, 0, reason: 'nothing built moved the list');
        expect(box, findsNothing);
        // INVENTED: steps of 20 px, one frame and its post-frame work each.
        // At the step where the box is first built, the list moves to it
        // (it is brought into view); never at another step.
        var at = 0.0;
        var jumps = 0;
        while (box.evaluate().isEmpty) {
          expect(at, lessThan(position.maxScrollExtent), reason: 'never built');
          at = (at + 20).clamp(0, position.maxScrollExtent);
          position.jumpTo(at);
          await tester.pump();
          await tester.pump();
          if (position.pixels != at) jumps++;
        }
        expect(jumps, 1, reason: 'brought into view once, as it was built');
        await tester.pumpAndSettle();
        _inView(tester, c.outcome, c.text);
        // Away and back: built again by the scroll, never brought into view
        // again.
        final end = position.pixels;
        position.jumpTo(0);
        await tester.pumpAndSettle();
        expect(box, findsNothing);
        at = 0.0;
        while (at < end) {
          at = (at + 20).clamp(0, end);
          position.jumpTo(at);
          await tester.pump();
          await tester.pump();
          expect(position.pixels, at, reason: 'the list jumped');
        }
        await tester.pumpAndSettle();
        expect(position.pixels, end);
        _inView(tester, c.outcome, c.text);
      });
    }
  });
}
