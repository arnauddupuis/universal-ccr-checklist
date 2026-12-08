import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates/app_day.dart';
import '../../core/log/app_log.dart';
import '../../data/repositories/runs_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../navigation/routes/run_closing_routes.dart';
import '../common/reading_body.dart';
import '../common/reading_view_model.dart';
import '../common/screen_bar.dart';
import '../run/run_write_queue.dart' show RunsSource;
import 'closing_texts.dart';
import 'closing_view_model.dart';

/// The screen after a completion (map of M7, E.5; rule R5.22 of
/// docs/step-5/research/uiux.md: "after confirmation a distinct
/// "completed" screen is shown"): the two closing lines, TX5 and TX6,
/// large, in the normal colour of the text (REQUIREMENTS.md, line 172:
/// "When the checklist is validated, we show these 2 lines, for every
/// CCR"), then "Done", which goes to the screen of the unit. It is alone
/// above the home screen: back never returns to the run.
///
/// The lines are shown only for a run that its read says COMPLETED: never
/// after an abort (REQUIREMENTS.md, line 173: "The two lines above are not
/// shown after an abort."). Every run of this build is run in the
/// application (map of M7, O10), so they are shown after each completion.
class RunCompletedScreen extends StatefulWidget {
  /// The screen after the completion of the run [runId].
  const RunCompletedScreen({
    super.key,
    required this.runId,
    required this.runs,
  });

  /// The run.
  final int runId;

  /// The runs repository.
  final RunsSource runs;

  @override
  State<RunCompletedScreen> createState() => _RunCompletedScreenState();
}

class _RunCompletedScreenState extends State<RunCompletedScreen> {
  late final ClosingRunViewModel _model;

  @override
  void initState() {
    super.initState();
    _model = ClosingRunViewModel(
      runs: widget.runs,
      runId: widget.runId,
      day: context.read<AppDay>(),
      log: context.read<AppLog>(),
    )..addListener(_changed);
    unawaited(_model.start());
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _model
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final state = _model.state;
    return Scaffold(
      appBar: ScreenBar(
        title: texts.closingCompletedTitle,
        titleKey: const Key('closingCompletedTitle'),
      ),
      body: switch (state) {
        ScreenGone() => _NotCompleted(text: texts.closingGone, unitId: null),
        _ => ReadingBody<RunRead>(
          state: state,
          loading: texts.closingLoading,
          readFailed: texts.closingReadFailed,
          onRetry: () => unawaited(_model.retry()),
          ready: (context, read) {
            final head = switch (read) {
              RunOpened(:final view) => view.head,
              RunUnreadable(:final head) => head,
              RunGone() => null,
            };
            if (head == null) {
              return _NotCompleted(text: texts.closingGone, unitId: null);
            }
            return head.state == RunState.completed
                ? ClosingLines(runId: widget.runId, unitId: head.unitId)
                : _NotCompleted(
                    text: texts.closingNotCompleted,
                    unitId: head.unitId,
                  );
          },
        ),
      },
    );
  }
}

/// The two closing lines, TX5 and TX6, large, in the normal colour of the
/// text, then "Done", which goes to the screen of the unit [unitId] (the
/// home screen when it is not known).
class ClosingLines extends StatelessWidget {
  /// The lines after the completion of the run [runId] of [unitId].
  const ClosingLines({super.key, required this.runId, required this.unitId});

  /// The run.
  final int runId;

  /// Its unit, or null when it is not known.
  final int? unitId;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final sizes = closingSizes(context);
    final large = theme.textTheme.headlineMedium?.copyWith(
      color: theme.colorScheme.onSurface,
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            texts.closingBubbleCheck,
            key: const Key('closingBubbleCheck'),
            style: large,
          ),
          const SizedBox(height: 24),
          Text(
            texts.closingKnowYourPo2,
            key: const Key('closingKnowYourPo2'),
            style: large,
          ),
          const SizedBox(height: 48),
          _DoneButton(unitId: unitId, height: sizes.runScreenTouchTarget),
        ],
      ),
    );
  }
}

/// "Done": the screen of the unit, or the home screen.
class _DoneButton extends StatelessWidget {
  const _DoneButton({required this.unitId, required this.height});

  final int? unitId;
  final double height;

  @override
  Widget build(BuildContext context) => ClosingButton(
    key: const Key('closingDone'),
    text: AppLocalizations.of(context).closingDone,
    onPressed: () {
      final navigator = Navigator.of(context);
      final unit = unitId;
      if (unit == null) {
        RunClosingRoutes.toHome(navigator);
      } else {
        unawaited(RunClosingRoutes.toUnit(navigator, unit));
      }
    },
    prominent: true,
    height: height,
  );
}

/// A run that is not completed: said, with no closing line, and "Done".
class _NotCompleted extends StatelessWidget {
  const _NotCompleted({required this.text, required this.unitId});

  final String text;
  final int? unitId;

  @override
  Widget build(BuildContext context) {
    final sizes = closingSizes(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClosingLine(text),
          SizedBox(height: sizes.opposedActionSpacing),
          _DoneButton(unitId: unitId, height: sizes.runScreenTouchTarget),
        ],
      ),
    );
  }
}
