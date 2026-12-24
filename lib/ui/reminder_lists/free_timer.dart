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

import '../../core/time/clock.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/field_sizes.dart';

/// The timer offered with the reminders (REQUIREMENTS.md, line 100: "A timer
/// is offered with the reminders, as a general tool: the diver can start it
/// from the reminder screen, it is not tied to a step and nothing is
/// recorded."). The sentence gives it no duration and ties it to no step,
/// so nothing can say when it would end: it counts UP from zero, as a
/// stopwatch (decision D90 (a), a presentation choice of the main session):
/// "Start", then the time elapsed in minutes and seconds with "Stop", then
/// the time at the stop with "Reset". It has no end, so no alert and no
/// notification.
///
/// "Start" and "Stop" take one place; after "Stop" that place holds
/// NOTHING (an empty space of the size of "Stop": nothing drawn, no touch
/// taken, nothing heard), and "Reset" is drawn on the line under it, at the other
/// side: a double touch on "Stop", with gloves, never sets the time it
/// shows back to zero (decision D93, G2 (2); review of wave 2, task E,
/// "Should" 5). The empty space keeps what is under the timer where it was.
///
/// From the first "Stop" on, the line of "Reset" keeps its height, empty
/// (nothing drawn, no touch taken, nothing heard) when there is nothing to
/// reset, the same way the place of "Stop" is kept: nothing under the timer
/// moves at a "Reset", nor at the next "Start" and "Stop", so that a double
/// touch on "Reset" never lands on what was under it ("Done" on the screen
/// after a completion; decision D95 (b); review of task G2, S1). Before the
/// first "Stop" the line takes no room.
///
/// It lives in this widget only: it is gone when the screen is left, and it
/// writes nothing. The time shown is always the clock ([now], the clock the
/// screens use) minus the instant of "Start", never a count of ticks (rule
/// R6.5 of docs/step-5/research/uiux.md): while the application is in the
/// background, or a page covers it, nothing is drawn and no ticker runs;
/// back in front, it shows the time really elapsed since "Start". A clock
/// set back before "Start" shows zero.
///
/// Its buttons are of the size of the touch targets of the run screen
/// (gloves). A screen reader hears the time when it reaches it, never
/// every second: the line of the time is not a live region.
class FreeTimer extends StatefulWidget {
  /// A timer on the clock [now], [inset] from the sides of its parent.
  const FreeTimer({super.key, this.now = systemNow, this.inset = 16});

  /// The clock.
  final Now now;

  /// The room left on each side: none where the parent already leaves it
  /// (the screen after a completion).
  final double inset;

  /// How often a running timer draws its time again: only how soon a change
  /// of the second is seen, never what is counted.
  static const Duration redrawEvery = Duration(milliseconds: 200);

  @override
  State<FreeTimer> createState() => _FreeTimerState();
}

class _FreeTimerState extends State<FreeTimer> with WidgetsBindingObserver {
  /// The instant of "Start", while it runs or after a stop.
  DateTime? _startedAt;

  /// The time at "Stop"; null while it runs or before a start.
  Duration? _stopped;

  /// "Reset" was shown once: its line keeps its room from then on
  /// (decision D95 (b)).
  bool _resetShown = false;

  /// Draws the time again while it runs and is drawn.
  Timer? _ticker;

  bool _away = false;
  bool _covered = false;

  bool get _running => _startedAt != null && _stopped == null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _away = _isAway(WidgetsBinding.instance.lifecycleState);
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
    // Back in front: drawn again at once, from the clock.
    if (mounted) setState(() {});
    _follow();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final covered = !TickerMode.valuesOf(context).enabled;
    if (covered == _covered) return;
    _covered = covered;
    _follow();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  /// A ticker while it runs and is drawn; none otherwise.
  void _follow() {
    if (_running && !_away && !_covered) {
      _ticker ??= Timer.periodic(FreeTimer.redrawEvery, (_) {
        if (mounted) setState(() {});
      });
    } else {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  /// The time since [start] on the clock, in whole seconds, never below
  /// zero.
  Duration _since(DateTime start) {
    final elapsed = widget.now().difference(start);
    return elapsed.isNegative
        ? Duration.zero
        : Duration(seconds: elapsed.inSeconds);
  }

  void _start() {
    setState(() {
      _startedAt = widget.now();
      _stopped = null;
    });
    _follow();
  }

  void _stop() {
    final start = _startedAt;
    if (start == null) return;
    setState(() {
      _stopped = _since(start);
      _resetShown = true;
    });
    _follow();
  }

  void _reset() {
    setState(() {
      _startedAt = null;
      _stopped = null;
    });
    _follow();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final sizes = theme.extension<FieldSizes>()!;
    final start = _startedAt;
    final elapsed = switch ((start, _stopped)) {
      (_, final Duration stopped) => stopped,
      (final DateTime start, null) => _since(start),
      (null, null) => Duration.zero,
    };
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(sizes.runScreenTouchTarget, sizes.runScreenTouchTarget),
      ),
    );
    FilledButton stop({required bool hidden}) => FilledButton(
      key: hidden ? null : const Key('freeTimerStop'),
      style: style,
      onPressed: hidden ? null : _stop,
      child: Text(texts.reminderListTimerStop),
    );
    // The place of "Start" and "Stop".
    final Widget place = switch ((start, _stopped)) {
      (null, _) => FilledButton(
        key: const Key('freeTimerStart'),
        style: style,
        onPressed: _start,
        child: Text(texts.reminderListTimerStart),
      ),
      (_, null) => stop(hidden: false),
      // Stopped: nothing at the place of "Stop", of its size. An indexed
      // stack takes the size of its largest child and paints, hit-tests and
      // gives to a screen reader only the one it shows, here an empty box:
      // the button of "Stop" in it (with no action) only gives the size.
      _ => IndexedStack(
        key: const Key('freeTimerStopPlace'),
        index: 1,
        children: [stop(hidden: true), const SizedBox.shrink()],
      ),
    };
    final stopped = start != null && _stopped != null;
    OutlinedButton reset({required bool hidden}) => OutlinedButton(
      key: hidden ? null : const Key('freeTimerReset'),
      style: style,
      onPressed: hidden ? null : _reset,
      child: Text(texts.reminderListTimerReset),
    );
    return Padding(
      key: const Key('freeTimer'),
      padding: EdgeInsets.fromLTRB(widget.inset, 16, widget.inset, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            header: true,
            child: Text(
              texts.reminderListTimerHeader,
              style: theme.textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 4),
          Semantics(
            container: true,
            child: Text(
              texts.reminderListTimerNote,
              style: theme.textTheme.bodyLarge,
            ),
          ),
          const SizedBox(height: 8),
          // Read when the screen reader reaches it, never every second: not
          // a live region.
          Semantics(
            container: true,
            child: Text(
              texts.reminderListTimerElapsed(freeTimerClock(elapsed)),
              key: const Key('freeTimerElapsed'),
              style: theme.textTheme.headlineMedium,
            ),
          ),
          SizedBox(height: sizes.touchTargetSpacing),
          Align(alignment: AlignmentDirectional.centerStart, child: place),
          if (stopped || _resetShown) ...[
            SizedBox(height: sizes.touchTargetSpacing),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: stopped
                  ? reset(hidden: false)
                  // Nothing to reset since "Reset" was shown: its line keeps
                  // its room, empty, as the place of "Stop" does (decision
                  // D95 (b)); the button in the stack only gives the size.
                  : IndexedStack(
                      key: const Key('freeTimerResetPlace'),
                      index: 1,
                      children: [reset(hidden: true), const SizedBox.shrink()],
                    ),
            ),
          ],
        ],
      ),
    );
  }
}

/// [time] as a clock reads it: "m:ss", or "h:mm:ss" from one hour, as the
/// timers of the run screen write it (the parts of M6 are imported by the
/// route of a run alone: test/ui/run/parts_sources_test.dart). [time] is
/// in whole seconds.
String freeTimerClock(Duration time) {
  final seconds = time.inSeconds;
  final hours = seconds ~/ Duration.secondsPerHour;
  final minutes =
      (seconds % Duration.secondsPerHour) ~/ Duration.secondsPerMinute;
  final rest = seconds % Duration.secondsPerMinute;
  String two(int n) => n.toString().padLeft(2, '0');
  return hours > 0
      ? '$hours:${two(minutes)}:${two(rest)}'
      : '$minutes:${two(rest)}';
}
