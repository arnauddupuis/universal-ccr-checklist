import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates/app_day.dart';
import '../../core/log/app_log.dart';
import '../../data/repositories/runs_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../platform/screen_awake/screen_awake.dart';
import '../common/localized_text.dart';
import '../common/reading_body.dart';
import '../common/reading_view_model.dart';
import '../common/screen_bar.dart';
import '../run_closing/complete_button.dart';
import '../run_closing/run_closing_menu.dart';
import 'run_access.dart';
import 'run_fields.dart';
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
///   of M5, C.2, item 9).
/// - It keeps the screen of the phone on while it shows a run in progress
///   and is the screen on top, sets it again when the application comes
///   back to the foreground, and lets it sleep when it is left (PLAT-10).
/// - A screen put on top of it (a touch on a notification: decision D62
///   (e)) leaves it as it is: its state, its queue and the field that had
///   the focus stay under it.
/// - The draft notice is NOT shown at the top of a running checklist
///   (docs/HANDOFF.md, "The sheet of the application's texts"; plan of the
///   trip build, section 1, point 10).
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
  });

  /// The run.
  final int runId;

  /// The runs repository.
  final RunsSource runs;

  /// The row to bring into view when the screen opens, or null.
  final String? focusStepKey;

  /// The parts of the timers and of the worksheets ([PlainRunRowParts]
  /// until task G changes the route).
  final RunRowParts parts;

  /// The screen of the phone.
  final ScreenAwake awake;

  /// Where the run was left; the memory of the process when null.
  final RunPlaces? places;

  @override
  State<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends State<RunScreen> with WidgetsBindingObserver {
  late final RunViewModel _model;
  late final RunWriteQueue _queue;

  /// The ONE holder of the "keep going" choices of this screen of a run,
  /// passed in the context of every part (decision D64 (c)).
  final RunKeepGoing _keepGoing = RunKeepGoing();
  final Map<String, GlobalKey> _rowKeys = {};
  final ScrollController _scroll = ScrollController();

  RunPlaces get _places => widget.places ?? MemoryRunPlaces.ofProcess;

  bool _placed = false;
  String? _lastChanged;
  bool _placeRead = false;

  /// Whether the screen of the phone is asked to stay on.
  bool _keptOn = false;
  bool _foreground = true;
  bool _onTop = true;

  @override
  void initState() {
    super.initState();
    final log = context.read<AppLog>();
    _model = RunViewModel(
      runs: widget.runs,
      runId: widget.runId,
      day: context.read<AppDay>(),
      log: log,
    )..addListener(_modelChanged);
    _queue = RunWriteQueue(runs: widget.runs, runId: widget.runId, log: log);
    WidgetsBinding.instance.addObserver(this);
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
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A screen put on top of this one, or taken off: the route tells its
    // dependents (`ModalRoute.isCurrentOf`).
    _onTop = ModalRoute.isCurrentOf(context) ?? true;
    _applyAwake();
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
  }

  /// Keeps the screen on only while a run in progress is the screen on top
  /// and the application is in the foreground (PLAT-10); asks again when it
  /// comes back to the foreground (rule R6.3).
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

  void _changed(String rowKey) => unawaited(_places.keep(widget.runId, rowKey));

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_keptOn) unawaited(widget.awake.release());
    _model
      ..removeListener(_modelChanged)
      ..dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// The row the screen opens at: the row of the route, else the row
  /// changed last, else the first step not answered.
  String? _openingRow(RunView view) {
    final asked = widget.focusStepKey ?? _lastChanged;
    if (asked != null && view.rows.any((row) => row.key == asked)) {
      return asked;
    }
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
    final view = switch (read) {
      RunOpened(:final view) => view,
      _ => null,
    };
    return Scaffold(
      appBar: ScreenBar(
        title: switch (title) {
          Known(:final value) => inLanguage(context, value, head?.listLanguage),
          _ => texts.runTitle,
        },
        titleKey: const Key('runTitle'),
        actions: [
          if (view != null) RunProgress(view: view),
          if (inProgress)
            RunClosingMenu(runId: widget.runId, beforeClosing: _beforeClosing),
        ],
      ),
      body: ReadingBody<RunRead>(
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
    );
  }

  /// What the screen does before a closing: the writes asked so far end
  /// first. Task G adds the timers (`stepTimersAtClosing`).
  Future<void> _beforeClosing() => _queue.drained;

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
    return SingleChildScrollView(
      key: const Key('runList'),
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
  }
}

/// The place of the free notes among the rows, for the place the screen
/// reopens at: no row of a list has this key (the keys of a list are
/// `<model>.<id>`).
const String runNotesKey = 'run.notes';

/// The progress of a run in the bar: the steps answered (passed, failed or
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
