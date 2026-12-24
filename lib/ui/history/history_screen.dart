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
import '../../data/format/format_model.dart' show WarningLevel;
import '../../data/repositories/runs_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../navigation/routes/history_routes.dart';
import '../../navigation/routes/run_routes.dart';
import '../../startup/application_data.dart';
import '../../theme/field_sizes.dart';
import '../common/draft_notice.dart';
import '../common/notice_box.dart';
import '../common/reading_body.dart';
import '../common/screen_bar.dart';
import '../run/run_fields.dart' show runTextStyle;
import '../run/run_texts.dart' show listText;
import 'history_texts.dart';
import 'history_view_model.dart';

/// The past checklists of a unit (REQUIREMENTS.md, "Checklists": "List past
/// checklists: each element of the list is clickable and shows a read-only
/// representation of the checklist"; map of M7, E.6).
///
/// - Every run of the unit, in the order the runs repository gives (newest
///   first), the one in progress among them; each a row as wide as the
///   screen, one target: its date (YYYY-MM-DD) and its time, the title of
///   its list, its outcome in words ("Aborted / Do not dive" for an aborted
///   one: text TX7, Arnaud's answer to Q6 (b)), and what its closing
///   recorded: the critical level by its word, its icon and its colour ONLY
///   when a critical warning is recorded, otherwise the number of warnings
///   recorded with no level (map of M7, O7: nothing is above critical, so it
///   cannot mislead). The counts are the repository's, one per recorded
///   warning.
/// - A touch on a closed run opens its record; on the run in progress, the
///   screen of the run (never a record: it has none yet).
/// - The notice of a draft (TX8) at the top when the unit is one that
///   Arnaud has not validated yet (his answer to Q7 (d)).
/// - Nothing on it writes.
class HistoryScreen extends StatefulWidget {
  /// The past checklists of the unit [unitId].
  const HistoryScreen({super.key, required this.unitId});

  /// The unit.
  final int unitId;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final HistoryViewModel _model;

  @override
  void initState() {
    super.initState();
    _model = HistoryViewModel(
      diver: context.read<DiverData>(),
      unitId: widget.unitId,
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
    return Scaffold(
      appBar: ScreenBar(
        title: texts.historyTitle,
        titleKey: const Key('historyTitle'),
      ),
      body: ReadingBody<HistoryList?>(
        state: _model.state,
        loading: texts.historyLoading,
        readFailed: texts.historyReadFailed,
        gone: texts.historyUnitGone,
        onRetry: () => unawaited(_model.retry()),
        ready: (context, list) => _list(context, list!),
      ),
    );
  }

  Widget _list(BuildContext context, HistoryList list) {
    final texts = AppLocalizations.of(context);
    return ListView(
      key: const Key('historyList'),
      padding: const EdgeInsets.only(top: 8, bottom: 32),
      children: [
        if (list.showsDraftNotice)
          const DraftNotice(key: Key('historyDraftNotice')),
        if (list.entries.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              texts.historyEmpty,
              key: const Key('historyEmpty'),
              style: runTextStyle(context),
            ),
          ),
        for (final entry in list.entries)
          HistoryRow(
            key: ValueKey('historyRow.${entry.head.runId}'),
            entry: entry,
          ),
      ],
    );
  }
}

/// One run of the list: one target as wide as the screen, read as one node
/// in the order drawn (the date and the time, the title, the outcome, what
/// was recorded).
class HistoryRow extends StatelessWidget {
  /// The row of [entry].
  const HistoryRow({super.key, required this.entry});

  /// The run.
  final RunHistoryEntry entry;

  /// The count of the warnings recorded, of every level: one per recorded
  /// warning, as the repository counts them.
  static int recordedCount(RunHistoryEntry entry) =>
      entry.recordedWarnings.values.fold(0, (sum, n) => sum + n);

  /// Whether a critical warning is recorded.
  static bool criticalRecorded(RunHistoryEntry entry) =>
      (entry.recordedWarnings[WarningLevel.critical] ?? 0) > 0;

  void _open(BuildContext context) {
    final head = entry.head;
    unawaited(
      head.state == RunState.inProgress
          ? RunRoutes.openRun(context, head.runId)
          : HistoryRoutes.openRecord(context, head.runId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final head = entry.head;
    final style = runTextStyle(context);
    final target = theme.extension<FieldSizes>()!.runScreenTouchTarget;
    final listTitle = head.listTitle;
    // The run's own copy of its list cannot be read: never another title. A
    // title its sheet has not decided names its question.
    final title = listTitle == null
        ? texts.historyListUnreadable
        : listText(context, listTitle, head.listLanguage);
    final closed = head.state != RunState.inProgress;
    final Widget? recorded = !closed
        ? null
        : criticalRecorded(entry)
        ? NoticeBox(
            key: const Key('historyCritical'),
            text: texts.historyCriticalRecorded(
              levelWord(texts, WarningLevel.critical),
            ),
            style: levelStyle(context, WarningLevel.critical),
            margin: const EdgeInsets.only(top: 8),
          )
        : Text(
            texts.historyWarningsRecorded(recordedCount(entry)),
            key: const Key('historyCount'),
            style: style,
          );
    // ONE node, which a screen reader reads in the order drawn and touches
    // as one target.
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: () => _open(context),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: target),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: theme.colorScheme.outline),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(dateTimeText(texts, head), style: style),
                          Text(
                            title,
                            style: style?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            outcomeText(texts, head.state),
                            key: const Key('historyOutcome'),
                            style: style,
                          ),
                          ?recorded,
                        ],
                      ),
                    ),
                    ExcludeSemantics(
                      child: Icon(
                        Icons.chevron_right,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
