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

import '../../../core/time/clock.dart';
import '../../../data/repositories/runs_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/field_sizes.dart';
import '../../common/decimal_mark.dart';
import '../../common/notice_box.dart';
import '../../common/timer_alerts.dart';
import '../../common/write_outcome.dart';
import '../run_row_parts.dart';
import 'part_texts.dart';

/// The timer of a timed step (REQUIREMENTS.md, "Timed steps": "the
/// application shows the duration of the test and offers a button to run a
/// timer if the user wants to").
///
/// What it is given: the row and its run ([part]), its timer as the view
/// carries it ([timed]: [RunTimedView.timer], built once by the repository
/// on the run's frozen row and cell types, and [RunTimedView.record], what
/// is stored), the clock ([now]), and the alerts of the phone ([alerts]). It
/// never derives a timer itself: it draws from [timed] with the functions of
/// the timer model (lib/rules/timer_model.dart, exported by the
/// repository's file without the functions that build or settle a timer
/// from a row of the file), keeps the diver's "keep going" in
/// [RunPartContext.keepGoing], never in a State of its own
/// (`chooseKeepGoing`, then `keepGoing.choose`; `keptGoingFor` on
/// `keepGoing.of`; `keepGoing.forget` at a new start), names its alert by
/// [RunRowView.number] of [RunPartContext.row] (`TimerAlert.slot`; a row
/// whose number is null gets no alert), saves
/// only through [RunPartContext.writes] (`saveTimer`), never ticks the
/// step, and draws [RunTimedView.judgements].
///
/// What it shows:
/// - always, the duration and its kind, in words, from the timer of the
///   view; a timer whose duration is not decided or that the model does not
///   support says so, with its question, and offers no button;
/// - before a start, "Start timer"; while it runs, "Stop", then the time
///   left (rounded up by the model: never 0 while time remains) and a bar
///   that fills, with no flashing; the buttons always come first, under the
///   duration, so that they keep their place when the timer starts, stops or
///   ends (decision D93 (4)); at its end, what the model says: a maximum stops
///   by itself, a duration with "keep going" offers it ONLY once its end is
///   recorded; "Run again" after an end or a stop (it overwrites, and resets
///   "keep going"); the time held as recorded;
/// - the line that says when the phone will NOT alert, from
///   [TimerAlerts.reach] (decision D63 (f)).
///
/// The buttons take no press for [noPressAfterChange] after the button
/// drawn at the first place becomes another button (decision D95 (a)):
/// every button of the timer is drawn at that place, so a second touch, or
/// a touch decided just before the end, would land on the button that took
/// the place of the first ("Stop" to "Run again" overwrote the time held).
/// The wait counts from the first frame that draws the new button able to
/// take a press (after "saving", so a slow write never eats it), on the
/// clock [now], and only for a change this part showed with the screen in
/// front: a part drawn for the first time (the run opened, the row scrolled
/// into view) has none; back in front after a change made in the
/// background, it has one. A clock that moved back ends it. During it the
/// buttons are drawn as usual and a press, by a touch, a screen reader or a
/// keyboard, does nothing; no frame is needed at its end (a press reads the
/// clock).
///
/// What it writes: the start, at the touch; the time held at a stop; the
/// end, AT ONCE when the model reports it ([settleTimer]); never a time held
/// for a timer that did not run, never the state of the step. An end whose
/// write failed is written again at the next view of the run, and "Run
/// again" is offered meanwhile. Until the
/// view carries the record it saved, it draws that record, and while a
/// write runs its button shows it and takes no second touch.
///
/// A closed run or a record ([RunPartContext.readOnly]): what is stored,
/// with no control, no clock and no write.
class TimedStepPart extends StatefulWidget {
  /// The timer of [timed], in the row of [part].
  const TimedStepPart({
    super.key,
    required this.part,
    required this.timed,
    required this.now,
    required this.alerts,
  });

  /// The row, its run, the saves and the number field.
  final RunPartContext part;

  /// The timer, as stored.
  final RunTimedView timed;

  /// The clock.
  final Now now;

  /// The alerts of the phone.
  final TimerAlerts alerts;

  /// How often a running timer draws its time again. The time is always
  /// computed from the start instant (rule R6.5 of
  /// docs/step-5/research/uiux.md), never counted: this is only how soon a
  /// change of the second is seen.
  static const Duration redrawEvery = Duration(milliseconds: 200);

  /// How long the buttons of the timer take no press after the button drawn
  /// at the first place becomes another button: ONE second (decision D95
  /// (a): longer than a double touch with gloves or a touch decided just
  /// before the end, shorter than what anyone needs to run a test again on
  /// purpose; a presentation choice that Arnaud can overrule on a build).
  static const Duration noPressAfterChange = Duration(seconds: 1);

  @override
  State<TimedStepPart> createState() => _TimedStepPartState();
}

class _TimedStepPartState extends State<TimedStepPart>
    with WidgetsBindingObserver {
  /// Draws the time again while the timer runs and the part is drawn.
  Timer? _ticker;

  /// While nothing of the part is drawn: ONE wake, at the end of the timer
  /// that runs, to write its end and, when no alert of the phone was set,
  /// to ask the phone to show it, as the ticker would have.
  Timer? _endWake;

  /// The application is in the background (hidden, paused or detached):
  /// nothing is drawn, so the ticker does not run, and the isolate wakes
  /// only at the end of the timer (docs/step-7/reviews/m5/
  /// wave-3-round-review-e.md, "Should" 4). The time is computed from the
  /// start instant again at the return to the front.
  bool _away = false;

  /// A page covers the part (its tickers are off, `TickerMode`): nothing of
  /// it is drawn, so the ticker does not run, and the part wakes only at the
  /// end of the timer.
  bool _covered = false;

  /// What this part saved and the view does not carry yet.
  TimerRecord? _pending;

  /// A write runs: the buttons show it and take no touch.
  bool _writing = false;

  /// The last write failed.
  bool _failed = false;

  /// The start whose end this part has written (or is writing).
  DateTime? _endWrittenFor;

  /// The start whose end could not be written (the save failed): no write
  /// of it is asked again at a redraw, but at the next view of the run (a
  /// new read), and "Run again" is offered meanwhile, so that the diver is
  /// never left with no control (docs/step-7/reviews/m5/wave-2-review-p.md,
  /// "Should" 2).
  DateTime? _endFailedFor;

  /// The start whose end the phone was asked to show now: once, also when
  /// the write of that end is asked again.
  DateTime? _endShownFor;

  /// The start this part saw running: its end is then seen with the screen
  /// in front.
  DateTime? _sawRunningFor;

  /// What the phone said when the alert of the start [_scheduledFor] was
  /// asked.
  TimerAlertScheduled? _scheduled;
  DateTime? _scheduledFor;

  /// The button drawn at the first place the last time it could take a
  /// press with the screen in front (its key); null before the first such
  /// frame of this part (decision D95 (a)).
  Key? _firstShown;

  /// The instant, on the clock of the part, from which the buttons take no
  /// press for [TimedStepPart.noPressAfterChange]: the first frame that drew
  /// a new button at the first place able to take a press; null when no
  /// wait runs (decision D95 (a)).
  DateTime? _noPressFrom;

  RunPartContext get _part => widget.part;
  String get _stepKey => _part.row.key;

  TimerRecord get _record => _pending ?? widget.timed.record;

  bool _keptGoing(TimerRecord record) =>
      keptGoingFor(_part.keepGoing.of(_stepKey), record);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _away = _isAway(WidgetsBinding.instance.lifecycleState);
    WidgetsBinding.instance.addPostFrameCallback((_) => _follow());
  }

  static bool _isAway(AppLifecycleState? state) => switch (state) {
    AppLifecycleState.hidden ||
    AppLifecycleState.paused ||
    AppLifecycleState.detached => true,
    AppLifecycleState.resumed || AppLifecycleState.inactive || null => false,
  };

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final away = _isAway(state);
    if (away == _away) return;
    _away = away;
    _stopTicker();
    if (away) {
      // Nothing is drawn: one wake at the end of a timer that runs.
      _follow();
    } else if (mounted) {
      // Back to the front: drawn again from the clock at once.
      setState(() {});
      _follow();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final covered = !TickerMode.valuesOf(context).enabled;
    if (covered == _covered) return;
    _covered = covered;
    _stopTicker();
    WidgetsBinding.instance.addPostFrameCallback((_) => _follow());
  }

  @override
  void didUpdateWidget(TimedStepPart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.timed.record != oldWidget.timed.record) _pending = null;
    // A new read of the run: an end whose write failed is written again.
    if (!identical(widget.timed, oldWidget.timed)) _endFailedFor = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => _follow());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopTicker();
    super.dispose();
  }

  /// Follows the timer at the instant of the clock: draws it again while it
  /// runs, and writes its end at once when the model reports it.
  void _follow() {
    if (!mounted) return;
    final timer = widget.timed.timer;
    if (_part.readOnly || timer is! TimedRow) {
      _stopTicker();
      return;
    }
    final record = _record;
    final phase = timerPhase(
      timer,
      record,
      widget.now(),
      keptGoing: _keptGoing(record),
    );
    switch (phase) {
      case TimerRunning(:final endsAt):
        _sawRunningFor = record.startedAt;
        _startTicker(endsAt);
      case TimerKeepingGoing():
        _startTicker(null);
      case TimerReached(recorded: false):
        _stopTicker();
        unawaited(_writeEnd(timer, record));
      case TimerReady() || TimerReached() || TimerStopped():
        _stopTicker();
    }
  }

  /// Starts the ticker. While nothing of the part is drawn (the application
  /// is in the background, or a page covers it), no ticker: one wake at
  /// [endsAt], the end of a timer that runs (none for a timer kept going,
  /// which has no end).
  void _startTicker(DateTime? endsAt) {
    if (_away || _covered) {
      _ticker?.cancel();
      _ticker = null;
      if (endsAt != null && _endWake == null) {
        final wait = endsAt.difference(widget.now());
        _endWake = Timer(wait.isNegative ? Duration.zero : wait, () {
          _endWake = null;
          _follow();
        });
      }
      return;
    }
    _endWake?.cancel();
    _endWake = null;
    _ticker ??= Timer.periodic(TimedStepPart.redrawEvery, (_) {
      if (!mounted) return;
      setState(() {});
      _follow();
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
    _endWake?.cancel();
    _endWake = null;
  }

  /// Writes the end of the timer started at [record]'s start, once: the
  /// duration exactly ([settleTimer]). When the end was seen with the screen
  /// in front and no alert of the phone was set for it, the phone is asked
  /// to show it now.
  Future<void> _writeEnd(TimedRow timer, TimerRecord record) async {
    final start = record.startedAt;
    if (start == null ||
        _endWrittenFor == start ||
        _endFailedFor == start ||
        _writing) {
      return;
    }
    final settled = settleTimer(timer, record, widget.now());
    if (settled == null) return;
    _endWrittenFor = start;
    if (_sawRunningFor == start &&
        _endShownFor != start &&
        !_alertWasSet(start)) {
      _endShownFor = start;
      final alert = _alertOf(timer, start);
      if (alert != null) unawaited(widget.alerts.showNow(alert));
    }
    final kept = await _save(settled);
    if (!kept && _failed && mounted) {
      // The database still holds the timer running: its end is written again
      // at the next view, and "Run again" is offered until then.
      setState(() {
        _endWrittenFor = null;
        _endFailedFor = start;
      });
    }
  }

  /// Whether an alert of the phone was set for the end of the start
  /// [start]: what the phone said when this part asked, or, when another
  /// part asked (the row was drawn again), what the phone can do.
  bool _alertWasSet(DateTime start) {
    if (_scheduledFor == start) {
      return _scheduled == TimerAlertScheduled.exact ||
          _scheduled == TimerAlertScheduled.inexact;
    }
    return widget.alerts.reach.value == TimerAlertReach.alertsWhenLocked;
  }

  /// The alert of the end of the timer started at [start]; null for a row
  /// with no number, which gets no alert.
  TimerAlert? _alertOf(TimedRow timer, DateTime start) {
    final number = _part.row.number;
    if (number == null) return null;
    final texts = AppLocalizations.of(context);
    final phase = timerPhase(timer, TimerRecord(startedAt: start), start);
    final endsAt = switch (phase) {
      TimerRunning(:final endsAt) => endsAt,
      _ => null,
    };
    if (endsAt == null) return null;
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

  /// Saves [record] through the run screen's queue; draws it until the view
  /// carries it. True when it was kept, also when the part is no longer
  /// drawn once the save ends (its row scrolled away): what follows a kept
  /// stop (the choice of "keep going" forgotten, the alert cancelled) is
  /// then still done.
  Future<bool> _save(TimerRecord record) async {
    setState(() {
      _pending = record;
      _writing = true;
      _failed = false;
    });
    final outcome = await _part.writes.saveTimer(
      _stepKey,
      startedAt: record.startedAt!,
      held: record.held,
    );
    final kept = switch (outcome) {
      WriteDone(value: Saved()) => true,
      _ => false,
    };
    if (!mounted) return kept;
    setState(() {
      _writing = false;
      if (!kept) {
        _pending = null;
        _failed = switch (outcome) {
          WriteDone(value: RunAlreadyClosed() || RunGone()) => false,
          _ => true,
        };
      }
    });
    _follow();
    return kept;
  }

  /// A frame draws [first] at the first place of the buttons; [pressable]
  /// when it takes a press. With the screen in front, a button that is not
  /// the one this part last drew there able to take a press starts the wait
  /// of decision D95 (a), from now; the first such frame of the part starts
  /// none.
  void _drawnFirst(Key? first, {required bool pressable}) {
    if (first == null || !pressable || _away || _covered) return;
    final shown = _firstShown;
    _firstShown = first;
    if (shown != null && shown != first) _noPressFrom = widget.now();
  }

  /// Whether the buttons take no press now (decision D95 (a)): within
  /// [TimedStepPart.noPressAfterChange] of [_noPressFrom] on the clock; a
  /// clock that moved back before it ends the wait.
  bool _noPressNow() {
    final from = _noPressFrom;
    if (from == null) return false;
    final now = widget.now();
    if (now.isBefore(from) ||
        !now.isBefore(from.add(TimedStepPart.noPressAfterChange))) {
      _noPressFrom = null;
      return false;
    }
    return true;
  }

  Future<void> _start(TimedRow timer) async {
    final record = _record;
    final started = startTimer(
      timer,
      record,
      widget.now(),
      keptGoing: _keptGoing(record),
    );
    if (started == null) return;
    _part.keepGoing.forget(_stepKey);
    final start = started.startedAt!;
    final alert = _alertOf(timer, start);
    if (!await _save(started) || alert == null || !mounted) return;
    final scheduled = await widget.alerts.scheduleEnd(alert);
    if (!mounted) return;
    _scheduledFor = start;
    _scheduled = scheduled;
  }

  Future<void> _stop(TimedRow timer) async {
    final record = _record;
    final stopped = stopTimer(
      timer,
      record,
      widget.now(),
      keptGoing: _keptGoing(record),
    );
    if (stopped == null) return;
    final number = _part.row.number;
    final keepGoing = _part.keepGoing;
    final stepKey = _stepKey;
    if (!await _save(stopped)) return;
    // A stopped timer no longer keeps going: the choice would otherwise make
    // a time held equal to the duration (a stop exactly at the end) read as
    // keeping going, and the closing would stop it again (the note of
    // `timerPhase`). Forgotten also when the part is no longer drawn.
    keepGoing.forget(stepKey);
    if (number != null) await widget.alerts.cancel(number);
  }

  void _keepGoing(TimedRow timer) {
    final choice = chooseKeepGoing(timer, _record, widget.now());
    if (choice == null) return;
    _part.keepGoing.choose(_stepKey, choice);
    setState(() {});
    _follow();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final timer = widget.timed.timer;
    final children = switch (timer) {
      TimedRow() => _timed(context, texts, timer),
      TimerNotDecided(:final why) => [
        NoticeBox(
          key: const Key('timerNotDecided'),
          text: switch (why) {
            WaitsFor(:final question) => texts.timerNotDecided(question),
            Because() => texts.timerCannotBeRead,
          },
          margin: EdgeInsets.zero,
        ),
      ],
      TimerNotSupported(:final reason) => [
        NoticeBox(
          key: const Key('timerNotSupported'),
          text: switch (reason) {
            TimerUnsupported.severalRoles => texts.timerNotSupportedRoles,
            TimerUnsupported.notWholeMilliseconds =>
              texts.timerNotSupportedPrecision,
            TimerUnsupported.tooLong => texts.timerNotSupportedTooLong,
          },
          margin: EdgeInsets.zero,
        ),
      ],
      // A view never carries it (RunTimedView refuses it).
      NoTimer() => const <Widget>[],
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) const SizedBox(height: 8),
            // Each line is read on its own, in the order it is drawn.
            Semantics(container: true, child: child),
          ],
        ],
      ),
    );
  }

  List<Widget> _timed(
    BuildContext context,
    AppLocalizations texts,
    TimedRow timer,
  ) {
    final theme = Theme.of(context);
    final mark = phoneDecimalMark(context);
    final duration = timer.duration;
    final durationText = durationWords(
      texts,
      duration.number,
      duration.unit,
      mark,
    );
    final record = _record;
    final readOnly = _part.readOnly;
    final phase = readOnly
        ? null
        : timerPhase(
            timer,
            record,
            widget.now(),
            keptGoing: _keptGoing(record),
          );
    final body = theme.textTheme.bodyLarge;
    final keepGoingQuestion = duration.keepGoing == KeepGoing.notDecided
        ? duration.keepGoingQuestion
        : null;
    return [
      Text(
        durationLine(texts, duration, mark),
        key: const Key('timerDuration'),
        style: body,
      ),
      if (duration.generalRule != null)
        Text(texts.timerDurationDefault, style: body),
      if (keepGoingQuestion != null)
        NoticeBox(
          text: texts.timerKeepGoingNotDecided(keepGoingQuestion),
          margin: EdgeInsets.zero,
        ),
      ...switch (phase) {
        null => _recorded(texts, record, durationText, body),
        final phase => _live(context, texts, timer, phase, durationText),
      },
      if (_failed)
        Semantics(
          container: true,
          liveRegion: true,
          child: NoticeBox(
            key: const Key('timerWriteFailed'),
            text: texts.commonWriteFailed,
            margin: EdgeInsets.zero,
          ),
        ),
      for (final judgement in widget.timed.judgements)
        TimerJudgementBox(judgement: judgement),
      if (!readOnly) _ReachLine(alerts: widget.alerts),
    ];
  }

  /// What a closed run or a record stores: never the clock.
  List<Widget> _recorded(
    AppLocalizations texts,
    TimerRecord record,
    String durationText,
    TextStyle? body,
  ) {
    final held = record.held;
    return [
      Text(
        held != null
            ? texts.timerHeldOf(clockText(wholeSecondsDown(held)), durationText)
            : record.startedAt == null
            ? texts.timerNotRun
            : texts.timerNoTimeHeld,
        key: const Key('timerStatus'),
        style: body,
      ),
    ];
  }

  List<Widget> _live(
    BuildContext context,
    AppLocalizations texts,
    TimedRow timer,
    TimerPhase phase,
    String durationText,
  ) {
    final theme = Theme.of(context);
    final sizes = theme.extension<FieldSizes>()!;
    final number = _part.row.number;
    final big = theme.textTheme.headlineMedium;
    final body = theme.textTheme.bodyLarge;

    Widget button(
      String label,
      String said,
      Key key,
      VoidCallback onPressed, {
      bool primary = true,
    }) {
      final child = Text(
        _writing ? texts.timerSaving : label,
        semanticsLabel: _writing ? texts.timerSaving : said,
      );
      final style = ButtonStyle(
        minimumSize: WidgetStatePropertyAll(
          Size(sizes.runScreenTouchTarget, sizes.runScreenTouchTarget),
        ),
      );
      // During the wait of decision D95 (a) the button is drawn as usual
      // (the same label, colours, place, and what a screen reader hears)
      // and a press, by any way, does nothing.
      final action = _writing
          ? null
          : () {
              if (_noPressNow()) return;
              onPressed();
            };
      return primary
          ? FilledButton(
              key: key,
              style: style,
              onPressed: action,
              child: child,
            )
          : OutlinedButton(
              key: key,
              style: style,
              onPressed: action,
              child: child,
            );
    }

    String of(String plain, String Function(int) numbered) =>
        number == null ? plain : numbered(number);

    final start = button(
      texts.timerStart,
      of(texts.timerStart, texts.timerStartOf),
      const Key('timerStart'),
      () => unawaited(_start(timer)),
    );
    final again = button(
      texts.timerRunAgain,
      of(texts.timerRunAgain, texts.timerRunAgainOf),
      const Key('timerRunAgain'),
      () => unawaited(_start(timer)),
      primary: false,
    );
    final stop = button(
      texts.timerStop,
      of(texts.timerStop, texts.timerStopOf),
      const Key('timerStop'),
      () => unawaited(_stop(timer)),
    );
    Widget buttons(List<Widget> all) => Wrap(
      spacing: sizes.touchTargetSpacing,
      runSpacing: sizes.touchTargetSpacing,
      children: all,
    );
    Widget status(String text, {bool live = false}) => Semantics(
      container: true,
      liveRegion: live,
      child: Text(text, key: const Key('timerStatus'), style: body),
    );

    // The buttons come FIRST, right under the lines that do not change with
    // the timer (its duration, its default, the question of "keep going"),
    // and the lines that change (the time left and its bar, the end, the
    // time held) come under them: the button of the timer keeps its place
    // when the timer starts, stops or ends, so that a second touch at the
    // same place lands on the button that took the place of the first
    // (decision D93 (4); D88 (d): "Run again" had become "Stop" 39 px lower,
    // the time left being taller than the line it replaces).
    // The button at the first place, and whether it takes a press (not
    // while a write runs): what the wait of decision D95 (a) follows.
    final pressable = !_writing;
    switch (phase) {
      case TimerReady():
        _drawnFirst(const Key('timerStart'), pressable: pressable);
        return [
          buttons([start]),
        ];
      case TimerRunning(:final elapsed, :final clockMovedBack):
        _drawnFirst(const Key('timerStop'), pressable: pressable);
        final left = phase.shownRemaining;
        final fraction = elapsed.inMicroseconds / timer.length.inMicroseconds;
        return [
          buttons([stop]),
          Text(
            texts.timerLeft(clockText(left)),
            key: const Key('timerStatus'),
            style: big,
          ),
          ExcludeSemantics(
            child: LinearProgressIndicator(
              key: const Key('timerBar'),
              value: fraction.clamp(0, 1).toDouble(),
              minHeight: sizes.touchTargetSpacing,
            ),
          ),
          if (clockMovedBack)
            NoticeBox(text: texts.timerClockMovedBack, margin: EdgeInsets.zero),
        ];
      case TimerKeepingGoing():
        _drawnFirst(const Key('timerStop'), pressable: pressable);
        return [
          buttons([stop]),
          Text(
            texts.timerKeepingGoing(clockText(phase.shownElapsed)),
            key: const Key('timerStatus'),
            style: big,
          ),
        ];
      case TimerReached(:final recorded):
        // "Keep going" only once the end is recorded: never while the write
        // of the end runs.
        final choice = recorded && !_writing
            ? chooseKeepGoing(timer, _record, widget.now())
            : null;
        final failedEnd =
            _endFailedFor != null &&
            _endFailedFor == _record.startedAt &&
            !_writing;
        _drawnFirst(
          recorded
              ? (choice != null
                    ? const Key('timerKeepGoing')
                    : const Key('timerRunAgain'))
              : failedEnd
              ? const Key('timerRunAgain')
              : null,
          pressable: pressable,
        );
        return [
          if (recorded)
            buttons([
              if (choice != null)
                button(
                  texts.timerKeepGoing,
                  of(texts.timerKeepGoing, texts.timerKeepGoingOf),
                  const Key('timerKeepGoing'),
                  () => _keepGoing(timer),
                ),
              again,
            ])
          // The write of the end failed: the end is written again at the
          // next view; until then the diver may run the test again.
          else if (failedEnd)
            buttons([again])
          // The end is being written: the button shows it and takes no
          // touch, in its place, so that the line of the end does not move
          // up for that moment and back down when it is written.
          else if (_writing)
            buttons([again]),
          status(texts.timerReached(clockText(timer.length)), live: true),
        ];
      case TimerStopped(:final held):
        _drawnFirst(const Key('timerRunAgain'), pressable: pressable);
        return [
          buttons([again]),
          status(
            texts.timerHeldOf(clockText(wholeSecondsDown(held)), durationText),
            live: true,
          ),
        ];
    }
  }
}

/// The line that says when the phone will NOT alert at the end of a timer,
/// from what the phone permits now (decision D63 (f)), with the button that
/// asks for what is missing; when the phone alerts also locked, the line
/// that says that it will (decision D76 (e)). Drawn only for a timer that
/// the application runs, in a run in progress (never in a record).
class _ReachLine extends StatelessWidget {
  const _ReachLine({required this.alerts});

  final TimerAlerts alerts;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final sizes = Theme.of(context).extension<FieldSizes>()!;
    Widget action(String label, Future<void> Function() onPressed) =>
        TextButton(
          style: ButtonStyle(
            minimumSize: WidgetStatePropertyAll(
              Size(sizes.runScreenTouchTarget, sizes.runScreenTouchTarget),
            ),
          ),
          onPressed: () => unawaited(onPressed()),
          child: Text(label),
        );
    return ValueListenableBuilder<TimerAlertReach>(
      valueListenable: alerts.reach,
      builder: (context, reach, _) => switch (reach) {
        // Said too when the phone WILL alert, in the same place, as a plain
        // line in the style of the text of the part (decision D76 (e);
        // REQUIREMENTS.md, line 92: "The phone also alerts when the
        // application is in the background or the phone is locked."). Not a
        // box: the neutral box carries the icon of what cannot be judged
        // (`neutralIcon`), and nothing here waits for the diver.
        TimerAlertReach.alertsWhenLocked => Text(
          texts.timerReachAlertsWhenLocked,
          key: const Key('timerReach'),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        TimerAlertReach.notAvailable => NoticeBox(
          key: const Key('timerReach'),
          text: texts.timerReachNotAvailable,
          margin: EdgeInsets.zero,
        ),
        TimerAlertReach.notificationsRefused => NoticeBox(
          key: const Key('timerReach'),
          text: texts.timerReachNotificationsRefused,
          margin: EdgeInsets.zero,
          action: action(
            texts.timerAllowNotifications,
            alerts.askNotifications,
          ),
        ),
        TimerAlertReach.exactAlarmsRefused => NoticeBox(
          key: const Key('timerReach'),
          text: texts.timerReachExactAlarmsRefused,
          margin: EdgeInsets.zero,
          action: action(
            texts.timerAllowExactAlarms,
            alerts.openExactAlarmSettings,
          ),
        ),
      },
    );
  }
}
