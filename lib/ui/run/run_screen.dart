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

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates/app_day.dart';
import '../../core/log/app_log.dart';
import '../../core/time/clock.dart';
import '../../data/repositories/runs_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../platform/screen_awake/screen_awake.dart';
import '../../rules/redo_offer.dart' show RedoOffer, redoOfferAt;
import '../common/decimal_mark.dart';
import '../common/localized_text.dart';
import '../common/reading_body.dart';
import '../common/reading_view_model.dart';
import '../common/screen_bar.dart';
import '../common/timer_alerts.dart';
import '../run_closing/complete_button.dart';
import '../run_closing/run_closing_menu.dart';
import 'parts/part_texts.dart' show durationWords;
import 'redo_offer_box.dart';
import 'run_fields.dart';
import 'run_join.dart';
import 'run_places.dart';
import 'run_row_parts.dart';
import 'run_rows.dart';
import 'run_view_model.dart';
import 'run_write_queue.dart';

/// The screen of a run: the checklist as the diver runs it (REQUIREMENTS.md,
/// "Execute a checklist": "A scrollable checklist is probably the best
/// format", with no "fields that appears over time"; map of M5, C.2 and E).
///
/// - ONE scrolling list of every row of the run, in the order of the list:
///   the header, each section with its rows, the free notes at the end,
///   then the button that completes (task C); every row is built at once,
///   none appears later.
/// - Every change is saved at once, through ONE queue of writes that keeps
///   their order (decision D34); a read that comes back never replaces
///   what the diver is typing.
/// - The judgement is the view's, drawn where the view places it; the
///   screen computes none.
/// - It reopens at the row given by the route, else at the row the diver
///   changed last ([RunPlaces]), else at the first step not answered (map
///   of M5, C.2, item 9); a run in which nothing was answered or typed yet
///   opens at its very top, with its header in view (decision D73 (c)).
/// - It keeps the screen of the phone on while it shows a run in progress
///   and is drawn: the screen on top, or under a dialog, a sheet or a date
///   picker that the run opens (decision D65 (g)); it sets it again when
///   the application comes back to the foreground, and lets it sleep when
///   it is left, closed, or covered by a page (PLAT-10; D62 (e)).
/// - A screen put on top of it (a touch on a notification: decision D62
///   (e)) leaves it as it is: its state, its queue and the field that had
///   the focus stay under it.
/// - The draft notice is NOT shown at the top of a running checklist
///   (docs/HANDOFF.md, "The sheet of the application's texts"; plan of the
///   trip build, section 1, point 10).
/// - The timers (task G, [RunTimersJoin]): when the screen opens and when
///   the application comes back to the front, the timers whose end passed
///   while the screen was away are written at their end, and the alert of
///   each timer still running is asked of the phone again; a screen put on
///   top and taken off is not a return, and settles nothing. Before a
///   closing, the writes end and the timers still running are stopped
///   ([RunTimersJoin.beforeClosing]).
/// - The offer to redo the positive check (decision D86 (b); REQUIREMENTS.md,
///   line 169): when the screen opens on a run in progress, and when the
///   application comes back to the front with it shown, the rule
///   (`redoOfferAt`) is asked with the clock of the timers ([now]), never
///   while the screen simply stays open; an offer made is ONE box above the
///   list ([RedoOfferBox]), in view whatever the row the run reopens at. It
///   goes at "Not now" and at "Go to the positive check" (which brings the
///   row into view) until the screen of the run is opened again, and when a
///   change is made in the checklist: at once for a touch (a tick, a timer
///   started), and, for what the diver types in a field of the run, when
///   that field loses the focus, so that nothing moves under the fingers of
///   a diver who types (decision D87 (1)). Whatever makes it go, what is on
///   the screen stays where it is ([_dropOffer]), but at the top of the
///   list after one of its own buttons: there the rows move up into its
///   room, with no empty band left (decision D88 (b), round K10 (a)).
///   Neither it nor its buttons change anything.
/// - ONE screen per run: [ShownRunScreens] lets `RunRoutes.openRun` bring
///   this screen back on top, with the row asked in view, in place of a
///   second screen with a second queue (decision D65 (d)).
///
/// THE LIST IS NOT LAZY, and the join counts on it: every row and every
/// part is built and stays mounted while the screen is shown, so the part
/// of a timed row is always there to follow its timer, write its end the
/// moment it comes and show it (`TimedStepPart`). A lazy list (a
/// `ListView.builder`, slivers) would drop the part of a row scrolled out
/// of view: the join would then have to follow the running timers itself,
/// write their ends while their rows are off screen and show them with
/// `TimerAlerts.showNow` (docs/step-7/reviews/m5/wave-2-review-p.md, "FOR
/// THE NEXT WAVE").
class RunScreen extends StatefulWidget {
  /// The screen of the run [runId].
  const RunScreen({
    super.key,
    required this.runId,
    required this.runs,
    this.focusStepKey,
    this.parts = const PlainRunRowParts(),
    this.awake = const ChannelScreenAwake(),
    this.places,
    this.alerts,
    this.now = systemNow,
  });

  /// The run.
  final int runId;

  /// The runs repository.
  final RunsSource runs;

  /// The row to bring into view when the screen opens, or null.
  final String? focusStepKey;

  /// The parts of the timers and of the worksheets: the route gives the
  /// parts of milestone M6 (`M6RunRowParts`); [PlainRunRowParts], the
  /// fallback of every row, when none is given.
  final RunRowParts parts;

  /// The screen of the phone.
  final ScreenAwake awake;

  /// Where the run was left: the route gives the places kept in the
  /// settings of the phone ([SettingsRunPlaces]), found again after the
  /// application was stopped; a place in the memory of this screen only
  /// ([MemoryRunPlaces]) when null.
  final RunPlaces? places;

  /// The alerts of the phone at the end of a timer: the route gives those
  /// of the frame (`TimerAlerts`), the same as its parts; none
  /// ([NoTimerAlerts]) when null.
  final TimerAlerts? alerts;

  /// The clock of the timers: the clock of the phone, or a test's.
  final Now now;

  @override
  State<RunScreen> createState() => _RunScreenState();
}

/// The screens of runs that are shown, by run: what lets
/// `RunRoutes.openRun` bring the screen of a run back on top in place of
/// pushing a second one (decision D65 (d)). A screen is held from the
/// moment its route is known until it is disposed, or until it finds its
/// run gone: the identifier of a run is used again after a cancel (decision
/// D65 (d)), and the screen of a run gone never stands for the next run.
abstract final class ShownRunScreens {
  static final Map<int, _RunScreenState> _shown = {};

  /// When a screen of the run [runId] is in [navigator], removes every
  /// route above it, brings [focusStepKey] into view on it when given, and
  /// returns true: that SAME screen, with its state, its queue of writes
  /// and its holder of the "keep going" choices, is on top again. Returns
  /// false, changing nothing, when no screen of that run is there.
  static bool bringBack(
    NavigatorState navigator,
    int runId, {
    String? focusStepKey,
  }) {
    final state = _shown[runId];
    final route = state?._route;
    if (state == null ||
        !state.mounted ||
        route == null ||
        !route.isActive ||
        route.navigator != navigator) {
      return false;
    }
    if (!route.isCurrent) navigator.popUntil((r) => r == route);
    if (focusStepKey != null) state._bringIntoView(focusStepKey);
    return true;
  }
}

class _RunScreenState extends State<RunScreen> with WidgetsBindingObserver {
  late final RunViewModel _model;
  late final RunWriteQueue _queue;
  late final RunTimersJoin _join;
  late final TimerAlerts _alerts = widget.alerts ?? NoTimerAlerts();
  late final AppLog _log;

  /// The ONE holder of the "keep going" choices of this screen of a run,
  /// passed in the context of every part (decision D64 (c)).
  final RunKeepGoing _keepGoing = RunKeepGoing();
  final Map<String, GlobalKey> _rowKeys = {};
  final ScrollController _scroll = ScrollController();

  late final RunPlaces _places = widget.places ?? MemoryRunPlaces();

  bool _placed = false;
  String? _lastChanged;
  bool _placeRead = false;

  /// Whether the screen of the phone is asked to stay on.
  bool _keptOn = false;
  bool _foreground = true;
  bool _onTop = true;

  /// The route of this screen, once known.
  ModalRoute<Object?>? _route;

  /// Whether the timers were settled on the first read of the run.
  bool _settledOnOpen = false;

  /// Whether the application went to the background (hidden or paused)
  /// since the timers were last settled: its return to the front settles
  /// them again.
  bool _away = false;

  /// The offer to redo the positive check that is shown, or null.
  RedoOffer? _redo;

  /// When an offer is shown: the start of each timer in the view it was
  /// made on. A view whose timers started at other instants holds a timer
  /// started since: a change made in the checklist (a timer is saved by
  /// its part, not through [_changed]). A timer written at its end keeps
  /// its start, and is no change of the diver.
  Map<String, DateTime?> _redoTimers = const {};

  /// Whether the rule was asked on the first read of the run.
  bool _redoAsked = false;

  /// Whether the diver answered the offer ("Not now", or "Go to the
  /// positive check"): no offer until the screen of the run is opened
  /// again.
  bool _redoAnswered = false;

  /// The field of the run in which the diver typed a change while the offer
  /// was shown: the offer goes when that field loses the focus (decision
  /// D87 (1) (ii)); null when no change waits.
  FocusNode? _typedIn;

  /// The pointers on the screen of the run, and those just lifted (until
  /// the end of the events of their lift): a change made while one is
  /// there was made by a touch (a tick, a button), not by typing.
  final Set<int> _touches = {};

  /// The part of the height of a box of the offer gone that the list could
  /// not give back by scrolling (the list was too near its top): an empty
  /// band at the top of the list, so that nothing on the screen moved
  /// (decision D87 (1) (iii)). It is taken back as the scrolls of the diver
  /// end, by what they scrolled and never more, so that nothing moves then
  /// either ([_takeBackTheBand]).
  double _band = 0;

  @override
  void initState() {
    super.initState();
    _log = context.read<AppLog>();
    _model = RunViewModel(
      runs: widget.runs,
      runId: widget.runId,
      day: context.read<AppDay>(),
      log: _log,
    )..addListener(_modelChanged);
    _queue = RunWriteQueue(runs: widget.runs, runId: widget.runId, log: _log);
    _join = RunTimersJoin(
      runs: widget.runs,
      runId: widget.runId,
      queue: _queue,
      keepGoing: _keepGoing,
      alerts: _alerts,
      now: widget.now,
    );
    WidgetsBinding.instance.addObserver(this);
    FocusManager.instance.addListener(_focusMoved);
    unawaited(_model.start());
    unawaited(_readPlace());
  }

  Future<void> _readPlace() async {
    final place = await _places.lastChanged(widget.runId);
    if (!mounted) return;
    setState(() {
      _lastChanged = place;
      _placeRead = true;
    });
  }

  void _modelChanged() {
    setState(() {});
    _applyAwake();
    switch (_model.state) {
      case ScreenReady(data: RunOpened(:final view)):
        if (!_redoAsked) {
          // The opening: asked BEFORE the timers are settled, on the run as
          // it was left.
          _redoAsked = true;
          _redo = _offerOn(view);
          _redoTimers = _timerStarts(view);
        } else if (_redo != null &&
            (view.head.state != RunState.inProgress ||
                !_sameStarts(_timerStarts(view), _redoTimers))) {
          // A timer started (a touch), or the run closed: at once.
          _dropOffer();
        }
        if (!_settledOnOpen) {
          _settledOnOpen = true;
          unawaited(_settle(view));
        }
      case ScreenGone() || ScreenReady(data: RunGone()):
        // The run is gone: its identifier may be given to the next run.
        _forget();
        _forgetPlace();
      case _:
    }
    if (_closed(_model.state)) _forgetPlace();
  }

  /// The rule of the offer to redo the positive check asked on [view], at
  /// the instant of the clock of the timers (decision D86 (b)): at the
  /// opening and at each return of the application to the front, never
  /// otherwise. No offer once the diver answered one on this screen.
  RedoOffer? _offerOn(RunView view) => _redoAnswered
      ? null
      : redoOfferAt(
          inProgress: view.head.state == RunState.inProgress,
          lastChangedAt: view.head.lastChangedAt,
          checks: view.positiveChecks,
          now: widget.now(),
        );

  /// The start of each timer of [view], by step.
  static Map<String, DateTime?> _timerStarts(RunView view) => {
    for (final timer in view.stepTimers)
      timer.stepKey: timer.record.startedAt?.toUtc(),
  };

  static bool _sameStarts(Map<String, DateTime?> a, Map<String, DateTime?> b) =>
      a.length == b.length &&
      a.entries.every((e) => b.containsKey(e.key) && b[e.key] == e.value);

  /// THE ONE WAY the box of the offer goes, whatever makes it go: "Not
  /// now" and "Go to the positive check" ([answered]: no offer until the
  /// screen of the run is opened again), a change made in the checklist, a
  /// return to the front that makes no offer, the run closed. What is on
  /// the screen stays where it is ([_keepPlaceWithoutTheOffer], measured
  /// before the frame that draws the screen without the box). When it goes
  /// by one of its own two buttons ([answered]), the diver touched the box,
  /// not a row: no empty band is left at the top of the list
  /// ([_giveBackTheRoomOfTheOffer]; decision D88 (b), round K10 (a)).
  void _dropOffer({bool answered = false}) {
    _typedIn = null;
    if (!mounted) return;
    if (_redo != null) {
      if (answered) {
        _giveBackTheRoomOfTheOffer();
      } else {
        _keepPlaceWithoutTheOffer();
      }
    }
    setState(() {
      _redo = null;
      if (answered) _redoAnswered = true;
    });
  }

  /// The box of the offer, to measure it before it goes.
  final GlobalKey _redoBox = GlobalKey(debugLabel: 'redoOffer');

  /// The box of the offer is about to go, and the list to grow upwards by
  /// its height ([_redoBox], as the last frame laid it out): in the same
  /// frame, the list is scrolled back by that height, so that what the
  /// diver looks at (the row he touched, the field he typed in) stays where
  /// it is on the screen. Near the top of the list, the list cannot scroll
  /// back that far: what it cannot give back becomes an empty band at its
  /// top ([_band]), so that nothing moves there either.
  void _keepPlaceWithoutTheOffer() {
    final height = _redoBox.currentContext?.size?.height;
    if (height == null || !_scroll.hasClients) return;
    final position = _scroll.position;
    final back = position.pixels - height;
    if (back >= position.minScrollExtent) {
      _scroll.jumpTo(back);
      return;
    }
    _band += position.minScrollExtent - back;
    if (position.pixels != position.minScrollExtent) {
      _scroll.jumpTo(position.minScrollExtent);
    }
  }

  /// The box of the offer is about to go by one of its own buttons ("Not
  /// now", "Go to the positive check"): the list is scrolled back by the
  /// height of the box, and of a band left by an earlier box ([_band]), so
  /// that what is under the box stays where it is, as far as the list can
  /// scroll back; what it cannot give back is NOT kept as a band: the list
  /// is then at its top, its first row right under the progress, as when
  /// no offer was made (decision D88 (b), round K10 (a): an empty band
  /// there reads as a broken screen, and the diver's finger was on the box,
  /// not on a row).
  void _giveBackTheRoomOfTheOffer() {
    final height = _redoBox.currentContext?.size?.height;
    if (height == null || !_scroll.hasClients) return;
    final position = _scroll.position;
    final back = position.pixels - height - _band;
    _band = 0;
    final to = back >= position.minScrollExtent
        ? back
        : position.minScrollExtent;
    if (to != position.pixels) _scroll.jumpTo(to);
  }

  /// A scroll of the list ended: the band left by a box of the offer
  /// ([_band]) is taken back by what the list is scrolled down, never more,
  /// and the list scrolled back by as much in the same frame, so that
  /// nothing on the screen moves; once the list was scrolled down by the
  /// whole band, the band is gone. After the frame, and only when the list
  /// is still: a scroll of the diver is never interrupted.
  void _takeBackTheBand() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _band <= 0 || !_scroll.hasClients) return;
      final position = _scroll.position;
      if (position.isScrollingNotifier.value) return;
      final below = position.pixels - position.minScrollExtent;
      final taken = below < _band ? below : _band;
      if (taken <= 0) return;
      _scroll.jumpTo(position.pixels - taken);
      setState(() => _band -= taken);
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// The field of the run that has the focus, or null.
  FocusNode? _fieldWithFocus() {
    final focused = FocusManager.instance.primaryFocus;
    final context = focused?.context;
    if (focused == null || context == null || !context.mounted) return null;
    final inThisScreen =
        context.findAncestorStateOfType<_RunScreenState>() == this;
    final takesText =
        context.findAncestorStateOfType<EditableTextState>() != null;
    return inThisScreen && takesText ? focused : null;
  }

  /// The focus moved: the field in which a change was typed while the offer
  /// was shown lost it, and the offer goes ([_typedIn]).
  void _focusMoved() {
    final field = _typedIn;
    if (field == null || field.hasFocus) return;
    _dropOffer();
  }

  /// "Go to the positive check": the offer goes until the screen is opened
  /// again, and the row [stepKey] is brought into view as the final
  /// confirmation brings a row ([_bringIntoView]): the whole row when the
  /// list shows it whole, else its top at the top of the list. Nothing is
  /// saved.
  void _redoGo(String stepKey) {
    _dropOffer(answered: true);
    _bringIntoView(stepKey);
  }

  /// Whether [state] shows the run closed (completed or aborted).
  static bool _closed(ScreenState<RunRead> state) => switch (state) {
    ScreenReady(data: RunOpened(:final view)) =>
      view.head.state != RunState.inProgress,
    ScreenReady(data: RunUnreadable(:final head)) =>
      head.state != RunState.inProgress,
    _ => false,
  };

  /// Forgets the place where the run was left, once: the run is closed or
  /// gone, and the next run may take its identifier (decision D65 (d)).
  void _forgetPlace() {
    if (_placeForgotten) return;
    _placeForgotten = true;
    unawaited(_places.forget(widget.runId));
  }

  /// Whether [_forgetPlace] ran.
  bool _placeForgotten = false;

  /// When the screen is left: the run is read once more, and its place is
  /// forgotten when it is closed or gone (a closing, then the screen left,
  /// before any read of the screen saw the closing). Nobody waits for it.
  static Future<void> _forgetPlaceIfClosed(
    RunsSource runs,
    RunPlaces places,
    int runId,
  ) async {
    try {
      final read = await (await runs()).run(runId);
      final closed = switch (read) {
        RunOpened(:final view) => view.head.state != RunState.inProgress,
        RunUnreadable(:final head) => head.state != RunState.inProgress,
        RunGone() => true,
      };
      if (closed) await places.forget(runId);
    } on Object {
      // The data could not be read: the place stays. A place is only where
      // the screen opens; the run screen forgets it at its next read of the
      // run closed or gone.
    }
  }

  /// Settles the timers of [view], the view just read (on open).
  Future<void> _settle(RunView view) async {
    try {
      await _join.settle(view, _alertOf);
    } on Object catch (error, stackTrace) {
      _log.log(
        LogLevel.error,
        _settleFailure,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Back to the front: the writes asked end, the run is read again, and
  /// its timers are settled on that read.
  Future<void> _settleAgain() async {
    try {
      await _queue.drained;
      final read = await (await widget.runs()).run(widget.runId);
      if (!mounted) return;
      if (read case RunOpened(:final view)) {
        await _join.settle(view, _alertOf);
      }
    } on Object catch (error, stackTrace) {
      _log.log(
        LogLevel.error,
        _settleFailure,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// The fixed sentence that the log gets when the timers could not be
  /// settled (the alerts of the phone, or the read of the run, failed).
  static const String _settleFailure =
      'The timers of a checklist could not be settled';

  /// The alert of the end of the timer [timer] of [row], at [endsAt]: with
  /// the texts that the part of the row schedules with (decision D65 (j):
  /// `timerEndTitle`, `timerEndBody` with `durationWords`), so that one end
  /// never has two wordings; null once the screen is gone. The slot is the
  /// number of the row, given by the view (`TimerAlert.slot`).
  TimerAlert? _alertOf(RunRowView row, TimedRow timer, DateTime endsAt) {
    final number = row.number;
    if (!mounted || number == null) return null;
    final texts = AppLocalizations.of(context);
    return TimerAlert(
      slot: number,
      endsAt: endsAt,
      title: texts.timerEndTitle,
      body: texts.timerEndBody(
        number,
        durationWords(
          texts,
          timer.duration.number,
          timer.duration.unit,
          phoneDecimalMark(context),
        ),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A route put on top of this one, or taken off. Taken off, it is NOT a
    // return of the application to the front: nothing is settled.
    //
    // What the run opens above itself (the sheet of the other answers, the
    // date picker, the dialogs of the closing) leaves the screen of the run
    // drawn under it, and the phone keeps it on (decision D65 (g)); a page
    // put on top COVERS it, once its transition has ended, and the phone
    // may sleep (decision D62 (e)). The overlay of the navigator says which:
    // a route covered by a page is offstage, and its tickers are off
    // (`TickerMode`); under a dialog or a sheet it is still drawn, and they
    // are on.
    final route = ModalRoute.of(context);
    _onTop = TickerMode.valuesOf(context).enabled && (route?.isActive ?? true);
    if (route != _route) {
      _route = route;
      if (route != null && _model.state is! ScreenGone) {
        ShownRunScreens._shown[widget.runId] = this;
      }
    }
    _applyAwake();
  }

  /// This screen no longer stands for its run in [ShownRunScreens].
  void _forget() {
    if (ShownRunScreens._shown[widget.runId] == this) {
      ShownRunScreens._shown.remove(widget.runId);
    }
  }

  /// The row asked by an opening of the run while this screen had not
  /// placed itself yet (no read shown): the place it opens at, in place of
  /// the row of its route.
  String? _askedRow;

  /// Brings the row [key] into view, after the next frame; before the first
  /// read is shown, the screen opens at it.
  ///
  /// The row asked wins over the field that had the focus (decision D73
  /// (b)): a field of this screen that had the focus when a page was put
  /// on top takes it back when the screen is on top again, and a field that
  /// takes the focus brings ITSELF into view after the frame, over the row
  /// asked (on a device, the card of step 9 on the final confirmation
  /// brought the run back at the free notes, at the end of the list:
  /// docs/step-7/trip-device-pictures.md, "WHAT LOOKS WRONG", point 3). So
  /// that field lets the focus go first; what it holds is already saved
  /// (every change is saved at once).
  void _bringIntoView(String key) {
    if (!_placed) {
      _askedRow = key;
      return;
    }
    FocusScope.of(context).focusedChild?.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = _rowKeys[key]?.currentContext;
      if (row == null || !row.mounted) return;
      unawaited(Scrollable.ensureVisible(row));
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Inactive is still on the screen (the shade of the notifications
    // pulled over it); hidden, paused and detached are not. No frame is
    // drawn in the background, so the phone is asked here, not after a
    // frame.
    _foreground =
        state == AppLifecycleState.resumed ||
        state == AppLifecycleState.inactive;
    _applyAwake();
    switch (state) {
      case AppLifecycleState.hidden ||
          AppLifecycleState.paused ||
          AppLifecycleState.detached:
        _away = true;
      case AppLifecycleState.resumed when _away:
        // The return of the application to the front: once per return.
        _away = false;
        // The offer to redo the positive check is asked again, on the run
        // as the screen shows it, before its timers are settled.
        if (_redoAsked) {
          if (_model.state case ScreenReady(data: RunOpened(:final view))) {
            final offer = _offerOn(view);
            if (offer == null) {
              if (_redo != null) _dropOffer();
            } else {
              setState(() {
                // A new offer: a change typed under the box before is no
                // answer to it (docs/step-7/reviews/m5/
                // wave-1b-correction-review-b.md, "Should be corrected" 5).
                _typedIn = null;
                _redo = offer;
                _redoTimers = _timerStarts(view);
              });
            }
          }
        }
        if (_settledOnOpen) unawaited(_settleAgain());
      case AppLifecycleState.resumed || AppLifecycleState.inactive:
    }
  }

  /// Keeps the screen on only while a run in progress is drawn, as the
  /// screen on top or under a dialog, a sheet or a date picker (decision
  /// D65 (g)), never under a page, and the application is in the foreground
  /// (PLAT-10); asks again when it comes back to the foreground (rule
  /// R6.3).
  void _applyAwake() {
    final head = switch (_model.state) {
      ScreenReady(data: RunOpened(:final view)) => view.head,
      ScreenReady(data: RunUnreadable(:final head)) => head,
      _ => null,
    };
    _keepOn(head?.state == RunState.inProgress && _onTop && _foreground);
  }

  /// Asks the phone to keep the screen on, or to let it sleep, as [wanted]
  /// says, once per change.
  void _keepOn(bool wanted) {
    if (wanted == _keptOn) return;
    _keptOn = wanted;
    unawaited(wanted ? widget.awake.keepOn() : widget.awake.release());
  }

  /// The diver changed the row [rowKey]: it is where the run was left, and
  /// a box of the offer goes (a change made in the checklist): at once
  /// for a touch (a tick, a button), and when the field loses the focus
  /// for what is typed in a field of the run, so that nothing moves while
  /// the diver types (decision D87 (1) (ii)).
  void _changed(String rowKey) {
    if (_redo != null) {
      final field = _touches.isEmpty ? _fieldWithFocus() : null;
      if (field == null) {
        _dropOffer();
      } else {
        _typedIn = field;
      }
    }
    unawaited(_places.keep(widget.runId, rowKey));
  }

  void _pointerDown(PointerDownEvent event) => _touches.add(event.pointer);

  /// A pointer lifted: still a touch for the events of its lift (the tap
  /// that it ends), then no longer.
  void _pointerUp(PointerEvent event) =>
      scheduleMicrotask(() => _touches.remove(event.pointer));

  @override
  void dispose() {
    _forget();
    if (!_placeForgotten) {
      unawaited(_forgetPlaceIfClosed(widget.runs, _places, widget.runId));
    }
    WidgetsBinding.instance.removeObserver(this);
    FocusManager.instance.removeListener(_focusMoved);
    if (_keptOn) unawaited(widget.awake.release());
    _model
      ..removeListener(_modelChanged)
      ..dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// The row the screen opens at: the row of the route, else the row
  /// changed last, else the first step not answered; NULL, the very top of
  /// the list, for a run in which nothing was answered or typed yet
  /// (decision D73 (c)).
  ///
  /// A new run opened at its first step left the header above it (the
  /// diver, the date and the time, the location, the planned depth...) out
  /// of view, with nothing on the screen to say that it is there
  /// (docs/step-7/trip-device-pictures.md, "WHAT LOOKS WRONG", point 5). A
  /// run is new here when no step is answered and no row was changed by the
  /// diver: every change keeps its row as the place where the run was left
  /// ([RunPlaces]), so a value typed gives a place, and the screen opens
  /// where it was left (REQUIREMENTS.md, line 169: "it reopens where it was
  /// left").
  String? _openingRow(RunView view) {
    final asked = _askedRow ?? widget.focusStepKey ?? _lastChanged;
    // The free notes are not a row of the list, and are a place too
    // ([runNotesKey]): before decision D73 (c) a run left at its notes
    // reopened at its first step not answered.
    if (asked != null &&
        (asked == runNotesKey || view.rows.any((row) => row.key == asked))) {
      return asked;
    }
    final answered = view.rows.any(
      (row) => row.step != null && row.step!.state != AnswerState.notAnswered,
    );
    if (!answered) return null;
    for (final row in view.rows) {
      if (row.step?.state == AnswerState.notAnswered) return row.key;
    }
    return null;
  }

  void _placeOnce(RunView view) {
    if (_placed || !_placeRead) return;
    _placed = true;
    final key = _openingRow(view);
    if (key == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = _rowKeys[key]?.currentContext;
      if (row == null || !row.mounted) return;
      unawaited(Scrollable.ensureVisible(row));
    });
  }

  GlobalKey _keyOf(String rowKey) =>
      _rowKeys.putIfAbsent(rowKey, () => GlobalKey(debugLabel: rowKey));

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final state = _model.state;
    final read = switch (state) {
      ScreenReady(:final data) => data,
      _ => null,
    };
    final head = switch (read) {
      RunOpened(:final view) => view.head,
      RunUnreadable(:final head) => head,
      RunGone() || null => null,
    };
    final inProgress = head?.state == RunState.inProgress;
    final title = head?.listTitle;
    return Scaffold(
      appBar: ScreenBar(
        title: switch (title) {
          Known(:final value) => inLanguage(context, value, head?.listLanguage),
          _ => texts.runTitle,
        },
        titleKey: const Key('runTitle'),
        // The progress is drawn under the bar, not in it: at the largest
        // text size, beside the back button and the menu of the closing,
        // it left the title of a real list a few letters per line (task G
        // of the trip build, the screen cases of the shipped Sidewinder).
        actions: [
          if (inProgress)
            RunClosingMenu(
              runId: widget.runId,
              beforeClosing: _beforeClosing,
              // The same stop, saying which timers the abort stopped
              // (follow-up FU11: no warning for those in its record).
              beforeAbort: _join.beforeClosing,
            ),
        ],
      ),
      // The application is drawn edge to edge (Android 16): the list ends
      // above the navigation bar of the system, as the home screen and the
      // screen of a unit do, so that its last element is whole above it and
      // a field brought into view by the focus is above it (decision D72
      // (d)).
      body: SafeArea(
        child: ReadingBody<RunRead>(
          state: state,
          loading: texts.runLoading,
          readFailed: texts.runReadFailed,
          gone: texts.runGone,
          onRetry: () => unawaited(_model.retry()),
          ready: (context, read) => switch (read) {
            RunOpened(:final view) => _list(context, view),
            RunUnreadable(:final head) => _unreadable(context, head),
            RunGone() => Center(child: Text(texts.runGone)),
          },
        ),
      ),
    );
  }

  /// What the screen does before a closing ([RunTimersJoin.beforeClosing]):
  /// the writes asked so far end first, then every timer still running is
  /// stopped with the "keep going" choices of this screen and saved; it
  /// completes with an error when one of those saves is not kept.
  Future<void> _beforeClosing() => _join.beforeClosing();

  Widget _unreadable(BuildContext context, RunHead head) {
    final texts = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Text(
        head.state == RunState.inProgress
            ? texts.runUnreadableInProgress
            : texts.runUnreadableClosed,
        style: runTextStyle(context),
      ),
    );
  }

  Widget _list(BuildContext context, RunView view) {
    final texts = AppLocalizations.of(context);
    final inProgress = view.head.state == RunState.inProgress;
    final rows = RunRowsContext(
      view: view,
      queue: _queue,
      readOnly: !inProgress,
      parts: widget.parts,
      keepGoing: _keepGoing,
      changed: _changed,
    );
    _placeOnce(view);
    final style = runTextStyle(context);
    Widget row(RunRowView row) => KeyedSubtree(
      key: _keyOf(row.key),
      child: RunRow(rows: rows, row: row),
    );
    final list = SingleChildScrollView(
      key: const Key('runList'),
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // What a box of the offer gone left and the list could not give
          // back by scrolling ([_keepPlaceWithoutTheOffer]).
          if (_band > 0)
            SizedBox(key: const Key('runOfferBand'), height: _band),
          if (!inProgress)
            Text(
              view.head.state == RunState.completed
                  ? texts.runClosedCompleted
                  : texts.runClosedAborted,
              style: style,
            ),
          RunJudgements(judgements: view.unplaced),
          for (final header in view.headers) row(header),
          for (final section in view.sections) ...[
            switch (section.title) {
              Known(value: final LocalizedText text) => Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 8),
                child: Semantics(
                  header: true,
                  child: Text(
                    inLanguage(context, text, view.head.listLanguage),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
              Known() => const SizedBox(height: 8),
              Undecided(:final question) => RunMessage(
                texts.runSectionTitleNotDecided(question),
              ),
            },
            for (final r in section.rows) row(r),
          ],
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: KeyedSubtree(
              key: _keyOf(runNotesKey),
              child: RunTextField(
                stored: view.notes,
                label: texts.runNotesLabel,
                spokenName: texts.runNotesLabel,
                readOnly: !inProgress,
                multiline: true,
                save: (text) => rows.save(
                  runNotesKey,
                  (runs, runId) => runs.saveRunText(runId, RunText.notes, text),
                ),
              ),
            ),
          ),
          if (inProgress)
            CompleteButton(runId: widget.runId, beforeClosing: _beforeClosing),
        ],
      ),
    );
    final redo = inProgress ? _redo : null;
    return Listener(
      onPointerDown: _pointerDown,
      onPointerUp: _pointerUp,
      onPointerCancel: _pointerUp,
      child: LayoutBuilder(
        builder: (context, constraints) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 0),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: RunProgress(view: view),
              ),
            ),
            // Above the list, not in it: in view whatever the row the run
            // reopens at (it reopens where it was left, line 169). At most
            // two thirds of the height, so that the list keeps a third; at
            // the largest text sizes (200% on a phone 412 dp wide) its
            // sentence scrolls inside it, with its scroll bar shown, and its
            // two buttons stay whole in view.
            if (redo != null)
              ConstrainedBox(
                key: _redoBox,
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * 2 / 3,
                ),
                child: RedoOfferBox(
                  offer: redo,
                  onGo: () => _redoGo(redo.stepKey),
                  onNotNow: () => _dropOffer(answered: true),
                ),
              ),
            Expanded(
              child: NotificationListener<ScrollEndNotification>(
                onNotification: (end) {
                  if (end.depth == 0 && _band > 0) _takeBackTheBand();
                  return false;
                },
                child: list,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The place of the free notes among the rows, for the place the screen
/// reopens at: no row of a list has this key (the keys of a list are
/// `<model>.<id>`).
const String runNotesKey = 'run.notes';

/// The progress of a run, under the bar: the steps answered (passed, failed or
/// skipped) of the steps of the run, "n / N" (rule R3.4 of
/// docs/step-5/research/uiux.md). The view holds only the rows that apply
/// to the unit (decision D61 (g)), so the steps counted are those that
/// apply; a reminder and a note have no tick and are not counted.
class RunProgress extends StatelessWidget {
  /// The progress of [view].
  const RunProgress({super.key, required this.view});

  /// The run.
  final RunView view;

  /// The steps answered and the steps of [view].
  static (int, int) countOf(RunView view) {
    var answered = 0;
    var steps = 0;
    for (final row in view.rows) {
      final step = row.step;
      if (step == null) continue;
      steps++;
      if (step.state != AnswerState.notAnswered) answered++;
    }
    return (answered, steps);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final (answered, steps) = countOf(view);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Semantics(
        label: texts.runProgressSpoken(answered, steps),
        excludeSemantics: true,
        child: Text(
          texts.runProgress(answered.toString(), steps.toString()),
          key: const Key('runProgress'),
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: Theme.of(context).colorScheme.onSurface),
        ),
      ),
    );
  }
}
