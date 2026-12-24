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
import '../../data/format/format_model.dart' show HeaderField;
import '../../data/repositories/runs_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../navigation/routes/run_routes.dart';
import '../../startup/application_data.dart';
import '../../theme/field_sizes.dart';
import '../../theme/warning_level_colours.dart';
import '../common/draft_notice.dart';
import '../common/localized_text.dart';
import '../common/notice_box.dart';
import '../common/reading_body.dart';
import '../common/reading_view_model.dart';
import '../common/screen_bar.dart';
import '../common/timer_alerts.dart';
import '../run/parts/m6_run_row_parts.dart';
import '../run/run_fields.dart';
import '../run/run_row_parts.dart';
import '../run/run_rows.dart';
import '../run/run_texts.dart' show listText;
import '../run/run_write_queue.dart';
import 'history_texts.dart';
import 'record_view_model.dart';

/// The record of one past checklist: the read-only representation of a
/// completed or aborted run (REQUIREMENTS.md, "Checklists": "List past
/// checklists: each element of the list is clickable and shows a read-only
/// representation of the checklist"; map of M7, E.7). The test of the trip
/// is Arnaud's comparison of what the application RECORDED with his paper
/// sheet: a record shows what was recorded, never what the rules would say
/// today.
///
/// - Its head: the outcome in words ("Aborted / Do not dive" for an aborted
///   run: text TX7, his answer to Q22 (a)), the reason of an abort as
///   typed, the date and the time, the unit, the diver, the location, the
///   buddy; the notice of a draft (TX8, Q22 (b)) when its frozen copies are
///   drafts; the check of its fingerprint (a notice when it does not match,
///   a neutral line when it cannot be checked, nothing when it matches).
/// - What its closing recorded about the run as a whole
///   ([RunView.unplaced]), at the top, never dropped.
/// - Every row of the run, in order, numbered as on the run, drawn by the
///   row widgets of the run screen in their read-only mode and by the parts
///   of the timers and of the worksheets with `readOnly` true and a NEW
///   holder of the "keep going" choices in every part (decision D64 (c)):
///   no control of any kind but the way back (REQUIREMENTS.md: "Once a
///   checklist is marked completed it is immutable"; "An aborted checklist
///   is kept in the history and is immutable like a completed one").
/// - It judges nothing and computes no level: every warning is one the
///   view of the record carries (`RunRecord`), where the view places it.
/// - A run still in progress has no record: the screen opens the run.
class RecordScreen extends StatefulWidget {
  /// The record of the run [runId]. [parts] draw the timers and the
  /// worksheets (the parts of M6 by default); [now] is their clock.
  const RecordScreen({
    super.key,
    required this.runId,
    this.parts,
    this.now = systemNow,
  });

  /// The run.
  final int runId;

  /// The parts of the timers and of the worksheets; null for the parts of
  /// M6, with no alert of the phone.
  final RunRowParts? parts;

  /// The clock of the parts (a record reads none: its parts draw what is
  /// stored).
  final Now now;

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> {
  late final RecordViewModel _model;

  /// The queue a row widget is built with. A record writes nothing: every
  /// control is read-only, and a write that reached it all the same would
  /// end as "could not be saved", with nothing sent to the repository.
  late final RunWriteQueue _noWrites;

  late final RunRowParts _parts =
      widget.parts ?? M6RunRowParts(now: widget.now, alerts: NoTimerAlerts());

  /// The run in progress this screen opened, once.
  bool _openedRun = false;

  @override
  void initState() {
    super.initState();
    final log = context.read<AppLog>();
    _model = RecordViewModel(
      diver: context.read<DiverData>(),
      runId: widget.runId,
      day: context.read<AppDay>(),
      log: log,
    )..addListener(_changed);
    _noWrites = RunWriteQueue(
      runs: () async => throw const RecordWritesNothing(),
      runId: widget.runId,
      log: log,
    );
    unawaited(_model.start());
  }

  void _changed() {
    setState(() {});
    if (_model.state case ScreenReady(data: RecordInProgress(:final head))) {
      _openRunOnce(head.runId);
    }
  }

  /// A run still in progress has no record: its screen is opened, once
  /// (back then comes here, which says so and offers to open it again).
  void _openRunOnce(int runId) {
    if (_openedRun) return;
    _openedRun = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(RunRoutes.openRun(context, runId));
    });
  }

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
    final head = switch (state) {
      ScreenReady(data: RecordOpened(:final record)) => record.view.head,
      ScreenReady(data: RecordUnreadable(:final head)) => head,
      _ => null,
    };
    return Scaffold(
      appBar: ScreenBar(
        title: switch (head?.listTitle) {
          final Decided<LocalizedText> title => listText(
            context,
            title,
            head?.listLanguage,
          ),
          null => texts.historyRecordTitle,
        },
        titleKey: const Key('recordTitle'),
      ),
      // The list ends above the navigation bar of the system (the
      // application is drawn edge to edge): its last element is whole above
      // it (decision D72 (d)).
      body: SafeArea(
        child: ReadingBody<RecordRead>(
          state: state,
          loading: texts.historyRecordLoading,
          readFailed: texts.historyRecordReadFailed,
          gone: texts.historyRecordGone,
          onRetry: () => unawaited(_model.retry()),
          ready: (context, read) => switch (read) {
            RecordOpened(:final record) => _record(context, record),
            RecordUnreadable() => _unreadable(context, read),
            RecordInProgress(:final head) => _inProgress(context, head),
            RunGone() => GoneView(text: texts.historyRecordGone),
          },
        ),
      ),
    );
  }

  /// The context of ONE row of a record: read-only, with a holder of the
  /// "keep going" choices of its own, never shared (decision D64 (c)).
  RunRowsContext _rowsOf(RunView view) => RunRowsContext(
    view: view,
    queue: _noWrites,
    readOnly: true,
    parts: _parts,
    keepGoing: RunKeepGoing(),
    changed: (_) {},
  );

  Widget _record(BuildContext context, RunRecord record) {
    final texts = AppLocalizations.of(context);
    final view = record.view;
    final style = runTextStyle(context);
    return SingleChildScrollView(
      key: const Key('recordList'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RecordHead(
            head: view.head,
            diverName: view.diverName,
            location: view.location,
            buddy: view.buddy,
            readable: true,
            inRows: {
              for (final header in view.headers)
                if (header.field case final HeaderField field) field,
            },
          ),
          if (record.showsDraftNotice)
            const DraftNotice(
              key: Key('recordDraftNotice'),
              margin: EdgeInsets.only(top: 8),
            ),
          RecordHashNotice(hash: record.hash),
          RecordJudgements(
            key: const Key('recordUnplaced'),
            judgements: view.unplaced,
            state: view.head.state,
          ),
          for (final header in view.headers)
            RunRow(
              key: ValueKey('recordRow.${header.key}'),
              rows: _rowsOf(view),
              row: header,
            ),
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
            for (final row in section.rows)
              RunRow(
                key: ValueKey('recordRow.${row.key}'),
                rows: _rowsOf(view),
                row: row,
              ),
          ],
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: MergeSemantics(
              child: Text(
                texts.runLabelledValue(
                  texts.runNotesLabel,
                  switch (view.notes) {
                    final String notes when notes.isNotEmpty => notes,
                    _ => texts.runNoValue,
                  },
                ),
                key: const Key('recordNotes'),
                style: style,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _unreadable(BuildContext context, RecordUnreadable read) {
    final texts = AppLocalizations.of(context);
    return SingleChildScrollView(
      key: const Key('recordList'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RecordHead(head: read.head, readable: false),
          NoticeBox(
            key: const Key('recordUnreadable'),
            text: texts.historyRecordUnreadable,
            margin: const EdgeInsets.only(top: 8),
          ),
          RecordHashNotice(hash: read.hash),
          RecordJudgements(
            key: const Key('recordRecorded'),
            judgements: read.recorded,
            state: read.head.state,
          ),
        ],
      ),
    );
  }

  Widget _inProgress(BuildContext context, RunHead head) {
    final texts = AppLocalizations.of(context);
    final target = Theme.of(context)
        .extension<FieldSizes>()!
        .runScreenTouchTarget;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(texts.historyRecordInProgress, style: runTextStyle(context)),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('recordOpenRun'),
            style: FilledButton.styleFrom(minimumSize: Size(target, target)),
            onPressed: () => unawaited(RunRoutes.openRun(context, head.runId)),
            child: Text(texts.historyOpenRun),
          ),
        ],
      ),
    );
  }
}

/// What a record writes when a control reached its queue all the same: it
/// never does (every control of a record is read-only); a write ends as
/// "could not be saved", with nothing sent.
final class RecordWritesNothing implements Exception {
  /// Refused.
  const RecordWritesNothing();

  @override
  String toString() => 'RecordWritesNothing';
}

/// The head of a record: its outcome, the reason of an abort as typed, the
/// date and the time, the unit, and, when its rows can be read, the diver,
/// the location and the buddy. Read by a screen reader in the order drawn,
/// one node per line.
class RecordHead extends StatelessWidget {
  /// The head of [head].
  const RecordHead({
    super.key,
    required this.head,
    required this.readable,
    this.diverName,
    this.location,
    this.buddy,
    this.inRows = const {},
  });

  /// The run.
  final RunHead head;

  /// Whether the rows of the run can be read (the diver, the location and
  /// the buddy are then shown).
  final bool readable;

  /// The diver's name, the location, the buddy, as recorded.
  final String? diverName, location, buddy;

  /// The fields that the header rows of a readable record show: the head
  /// leaves them out, so that each is shown once (the review of task H,
  /// "Should" 4: the diver, the date, the location and the buddy were shown
  /// twice). A field that no header row shows stays in the head.
  final Set<HeaderField> inRows;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final style = runTextStyle(context);
    final aborted = head.state == RunState.aborted;
    Widget line(String label, String? value, {Key? key}) => MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          texts.runLabelledValue(
            label,
            value == null || value.isEmpty ? texts.runNoValue : value,
          ),
          key: key,
          style: style,
        ),
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8, top: 2),
                    child: Icon(
                      aborted
                          ? Icons.do_not_disturb_on_outlined
                          : Icons.task_alt,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    outcomeText(texts, head.state),
                    key: const Key('recordOutcome'),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (aborted)
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  switch (head.abortReason) {
                    final String reason when reason.isNotEmpty =>
                      texts.historyAbortReason(reason),
                    _ => texts.historyNoAbortReason,
                  },
                  key: const Key('recordAbortReason'),
                  style: style,
                ),
              ),
            ),
          if (!inRows.contains(HeaderField.date))
            line(
              texts.historyDateLabel,
              dateTimeText(texts, head),
              key: const Key('recordDate'),
            ),
          line(texts.historyUnitLabel, head.unitName),
          if (readable) ...[
            if (!inRows.contains(HeaderField.diver))
              line(
                texts.historyDiverLabel,
                diverName,
                key: const Key('recordDiver'),
              ),
            if (!inRows.contains(HeaderField.location))
              line(
                texts.historyLocationLabel,
                location,
                key: const Key('recordLocation'),
              ),
            if (!inRows.contains(HeaderField.buddy))
              line(
                texts.historyBuddyLabel,
                buddy,
                key: const Key('recordBuddy'),
              ),
          ],
        ],
      ),
    );
  }
}

/// The check of the fingerprint of a record (plan, "Technical choices";
/// decision D28; map of M7, W8): when the record does not match it, a
/// notice in the colours of a warning that it was changed outside the
/// application, the rest still shown; when it cannot be checked, a neutral
/// line that says so, NEVER read as "matches"; nothing when it matches.
class RecordHashNotice extends StatelessWidget {
  /// The notice of [hash].
  const RecordHashNotice({super.key, required this.hash});

  /// The check.
  final RunHashCheck hash;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return switch (hash) {
      RunHashCheck.matches => const SizedBox.shrink(),
      RunHashCheck.differs => NoticeBox(
        key: const Key('recordHashDiffers'),
        text: texts.historyHashDiffers,
        style: Theme.of(context).extension<WarningLevelColours>()!.warning,
        margin: const EdgeInsets.only(top: 8),
      ),
      RunHashCheck.cannotBeChecked => NoticeBox(
        key: const Key('recordHashNotChecked'),
        text: texts.historyHashNotChecked,
        margin: const EdgeInsets.only(top: 8),
      ),
    };
  }
}
