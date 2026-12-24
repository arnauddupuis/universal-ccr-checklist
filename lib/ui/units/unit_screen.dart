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
import '../../data/repositories/units_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../data/repositories/runs_repository.dart' show RunHead;
import '../../navigation/routes/run_routes.dart';
import '../../navigation/routes/units_routes.dart';
import '../../navigation/run_openings.dart';
import '../../startup/application_data.dart';
import '../../theme/warning_level_colours.dart';
import '../../widgets/cell_age/cell_age_warnings.dart';
import '../../widgets/cell_age/unit_cell_notices.dart';
import '../../widgets/cell_age/unit_positions.dart';
import '../common/cell_reminders.dart';
import '../common/diver_deletions.dart';
import '../common/draft_notice.dart';
import '../common/notice_box.dart';
import '../common/reading_body.dart';
import '../common/reading_view_model.dart';
import '../common/refusal_texts.dart';
import '../common/reminder_permission_asks.dart';
import '../common/screen_bar.dart';
import '../home/home_screen.dart'
    show RunEntryButton, RunStartRows, runListTitle;
import '../reminder_lists/reminder_list_entries.dart' show UnitReminderLists;
import 'unit_view_model.dart';
import 'units_parts.dart';

/// The screen of a unit (route `UnitsRoutes.unit`), with its own
/// [UnitViewModel]. From top to bottom:
///
/// 1. its name, its model, its number of cells and its hardware options;
/// 2. the draft notice when its model is not validated (REQUIREMENTS.md,
///    line 32; `UnitSummary.showsDraftNotice`, computed by the repository);
///    a neutral line when its model is no longer shipped, when it is
///    archived (with the day), and when a checklist is in progress on it;
///    then its checklists ([UnitChecklists]): start, continue, the past
///    ones; on a unit that is not archived, the notice of the permission
///    of the notifications while reminders wait for it
///    ([ReminderPermissionNotice]; decision D78 (a));
/// 3. its cells by position, as the home screen shows them (decision D44
///    (x)): a position with no cell is the neutral line of the home screen
///    ([UnitPositions]), with "Enter the cell"; a cell is a row that opens
///    its screen, with its dates, then its warnings ([CellAgeWarnings] in
///    the mode of the home screen: no level left open by a draft sheet,
///    which the screen of a cell shows), then the warning of a solid state
///    sensor on a model that does not officially support them
///    ([SolidStateWarning]; Arnaud's answer R9), then "Change the cell"; a
///    neutral line under a position that holds several cells, or that is
///    beyond the number of cells of the unit. A unit with NONE of its cells
///    entered, not archived, shows one critical warning under the heading of
///    the cells in place of the neutral lines of its positions
///    ([CellsNotEnteredWarning]; Arnaud's answer R10), and each button
///    "Enter the cell" then says its position ("Enter cell 2"), which no line
///    says any more;
/// 4. the cells removed from it, each opening its screen;
/// 5. the actions, each a row of full width (decision D44 (z)): correct,
///    archive or bring back, and, 24 dp apart (rule R1.5), delete, offered
///    only when no checklist is recorded on it (decision D40 (d)).
///
/// On an archived unit no cell is entered or changed (decisions D42 (e),
/// D44 (w)). On a unit with SOME of its positions entered, a position with
/// no cell carries no warning and no colour: its level is follow-up FU3, and
/// nothing changes for it in this round (decision D117 (b), T2). A refusal is said under
/// the button that caused it, in a neutral box (decision D44 (ad)). When
/// the unit is gone, the screen says so and reads nothing more (decision
/// D48 (d)).
class UnitScreen extends StatelessWidget {
  /// The screen of the unit [unitId].
  const UnitScreen({super.key, required this.unitId});

  /// The unit.
  final int unitId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider<UnitViewModel>(
    create: (context) {
      final model = UnitViewModel(
        diver: context.read<DiverData>(),
        deletions: context.read<DiverDeletions>(),
        unitId: unitId,
        day: context.read<AppDay>(),
        log: context.read<AppLog>(),
      );
      unawaited(model.start());
      return model;
    },
    child: const _UnitPage(),
  );
}

class _UnitPage extends StatelessWidget {
  const _UnitPage();

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final model = context.watch<UnitViewModel>();
    // While a write runs, back waits (decision D56 (e)), and no button
    // opens another screen (see `_UnitBody`): a deletion that ends leaves
    // this screen, never the one opened over it.
    return PopScope<Object?>(
      canPop: model.running == null,
      child: Scaffold(
        appBar: ScreenBar(
          title: texts.unitTitle,
          titleKey: const Key('unitTitle'),
        ),
        body: SafeArea(
          child: ReadingBody<UnitDetail?>(
            state: model.state,
            loading: texts.unitLoading,
            readFailed: texts.unitReadFailed,
            gone: goneText(texts, DiverRowKind.unit),
            onRetry: () => unawaited(model.retry()),
            ready: (context, detail) => _UnitBody(detail: detail!),
          ),
        ),
      ),
    );
  }
}

class _UnitBody extends StatelessWidget {
  const _UnitBody({required this.detail});

  final UnitDetail detail;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final model = context.watch<UnitViewModel>();
    final unit = detail.today.unit;
    final archivedOn = unit.archivedOn;
    String? said(UnitAction action) => switch (model.lastOutcome) {
      (final a, final outcome) when a == action => outcomeText(texts, outcome),
      _ => null,
    };
    final running = model.running;
    // While a write runs, nothing opens another screen: the screen that a
    // deletion closes when it ends is this one, never a form opened over it
    // with what the diver typed in it (decision D58 (b)).
    final busy = running != null;
    final noneEntered = UnitPositions.showsNoneEntered(
      detail.today.positions,
      unit,
    );
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        // Each line is a node of its own, read in the order drawn: the name
        // first (decision D56 (a)).
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                container: true,
                header: true,
                child: Text(
                  unit.name,
                  key: const Key('unitName'),
                  style: theme.textTheme.titleLarge,
                ),
              ),
              HeadLine(
                text: unitModelName(context, texts, unit),
                textKey: const Key('unitModel'),
              ),
              HeadLine(
                text: texts.unitCellCount(unit.cellCount),
                textKey: const Key('unitCellCount'),
              ),
              if (unit.options.isNotEmpty)
                HeadLine(
                  text: texts.unitOptionsLine(
                    [
                      for (final o in unit.options)
                        optionName(context, texts, o.key, o.name),
                    ].join(', '),
                  ),
                  textKey: const Key('unitOptions'),
                ),
            ],
          ),
        ),
        // Computed by the repository, never by the screen.
        if (unit.showsDraftNotice)
          const DraftNotice(key: Key('unitDraftNotice')),
        if (detail.modelRetired)
          NoticeBox(
            key: const Key('modelRetired'),
            text: texts.unitModelRetired,
          ),
        if (archivedOn != null)
          NoticeBox(
            key: const Key('archivedNotice'),
            text: texts.unitArchivedNotice(archivedOn.format()),
          ),
        if (detail.checklistInProgress)
          NoticeBox(
            key: const Key('inProgressNotice'),
            text: texts.unitInProgressNotice,
          ),
        // Its checklists: start, continue, the past ones (task E).
        UnitChecklists(unitId: unit.id, unitName: unit.name, busy: busy),
        // Its reminder lists, under its checklists, at any time
        // (REQUIREMENTS.md, line 100); nothing when its model has none.
        UnitReminderLists(unitId: unit.id, busy: busy),
        // Above the heading of the cells, never on an archived unit
        // (decision D78 (a)).
        if (!unit.archived) const ReminderPermissionNotice(),
        UnitsHeader(text: texts.unitCellsHeader),
        // Arnaud's answer R10: one critical warning in place of the neutral
        // lines of the positions, by the rule of the home screen.
        if (noneEntered)
          const CellsNotEnteredWarning(key: Key('cellsNotEntered')),
        for (final position in detail.today.positions)
          _Position(
            key: ValueKey('position:${position.position}'),
            unit: unit,
            position: position,
            busy: busy,
            noneEntered: noneEntered,
          ),
        if (detail.removedCells.isNotEmpty) ...[
          UnitsHeader(text: texts.unitRemovedHeader),
          for (final cell in detail.removedCells)
            _CellRow(
              key: ValueKey('removedCell:${cell.id}'),
              cell: cell,
              busy: busy,
            ),
        ],
        const SizedBox(height: 16),
        WideButton(
          key: const Key('correctUnit'),
          label: texts.unitCorrect,
          onPressed: busy
              ? null
              : () => unawaited(UnitsRoutes.openUnitEdit(context, unit.id)),
        ),
        if (unit.archived) ...[
          WideButton(
            key: const Key('unarchiveUnit'),
            label: texts.unitUnarchive,
            onPressed: busy ? null : () => unawaited(model.unarchive()),
            running: running == UnitAction.unarchive,
            runningLabel: texts.unitSaving,
          ),
          OutcomeNotice(
            key: const Key('unarchiveOutcome'),
            text: said(UnitAction.unarchive),
          ),
        ] else ...[
          WideButton(
            key: const Key('archiveUnit'),
            label: texts.unitArchive,
            onPressed: busy ? null : () => unawaited(model.archive()),
            running: running == UnitAction.archive,
            runningLabel: texts.unitSaving,
          ),
          OutcomeNotice(
            key: const Key('archiveOutcome'),
            text: said(UnitAction.archive),
          ),
        ],
        // Rule R1.5: an action that discards data stands 24 dp apart.
        const SizedBox(height: 16),
        if (detail.hasRecordedChecklists)
          Padding(
            key: const Key('deleteNotOffered'),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              texts.unitDeleteNotOffered,
              style: theme.textTheme.bodyLarge,
            ),
          )
        else ...[
          WideButton(
            key: const Key('deleteUnit'),
            label: texts.unitDelete,
            onPressed: busy
                ? null
                : () => unawaited(_delete(context, unit.name)),
            running: running == UnitAction.delete,
            runningLabel: texts.unitDeleting,
          ),
          OutcomeNotice(
            key: const Key('deleteOutcome'),
            text: said(UnitAction.delete),
          ),
        ],
        const SizedBox(height: 8),
      ],
    );
  }

  /// Asks first; deletes through the seam; leaves the screen once the
  /// deletion is kept.
  Future<void> _delete(BuildContext context, String name) async {
    final model = context.read<UnitViewModel>();
    final navigator = Navigator.of(context);
    if (model.running != null) return;
    if (!await confirmUnitDeletion(context, name)) return;
    if (await model.delete() && navigator.mounted) navigator.pop();
  }
}

/// The notice of the permission of the notifications for the reminders of
/// the age of the cells (decisions D40 (l), D59 (f), D78 (a)): while the
/// reminders say that some of them wait for the permission
/// ([ReminderStatus.wantsPermission]), and the diver has neither said "Not
/// now" nor been asked during this run with no permission given
/// ([ReminderPermissionAsks.noticeHidden]), one box in the information
/// style, with its one sentence and two buttons:
///
/// - "Allow notifications" asks the phone through its own dialog, from that
///   touch only (uiux R6.12), once: the buttons are disabled, and the first
///   says that it runs, from the touch until the call completes;
/// - "Not now" hides the notice of every unit until the next start, and
///   never opens the dialog of the phone.
///
/// It goes by itself once the status says "permitted" (allowed from a timed
/// step, or in the settings of Android). Nothing while the status is not
/// known. The screen of a unit puts it above the heading of the cells, on a
/// unit that is not archived.
class ReminderPermissionNotice extends StatelessWidget {
  /// The notice.
  const ReminderPermissionNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final reminders = context.read<CellReminders>();
    final asks = context.watch<ReminderPermissionAsks>();
    return ValueListenableBuilder<ReminderStatus>(
      valueListenable: reminders.status,
      builder: (context, status, _) {
        if (!status.wantsPermission || asks.noticeHidden) {
          return const SizedBox.shrink();
        }
        final texts = AppLocalizations.of(context);
        final asking = asks.asking;
        return NoticeBox(
          key: const Key('reminderPermissionNotice'),
          text: texts.reminderPermissionText,
          style: Theme.of(context).extension<WarningLevelColours>()!.info,
          action: Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              TextButton(
                key: const Key('reminderPermissionAllow'),
                onPressed: asking ? null : () => unawaited(asks.ask(reminders)),
                child: Text(
                  asking
                      ? texts.reminderPermissionAsking
                      : texts.reminderPermissionAllow,
                ),
              ),
              TextButton(
                key: const Key('reminderPermissionNotNow'),
                onPressed: asking ? null : asks.sayNotNow,
                child: Text(texts.reminderPermissionNotNow),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Asks whether to delete the unit [name] and its cells: two buttons named
/// after their outcomes, on two rows 24 dp apart (rule R1.5), neither the
/// default one and neither red (rule R5.28; findings F4.5 and F5.50 of
/// docs/step-5/research/uiux.md); a touch outside the question, or back,
/// keeps the unit. True to delete.
Future<bool> confirmUnitDeletion(BuildContext context, String name) async {
  final texts = AppLocalizations.of(context);
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(texts.unitDeleteQuestion),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(texts.unitDeleteIrreversible(name)),
            const SizedBox(height: 16),
            OutlinedButton(
              key: const Key('keepUnit'),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(texts.unitDeleteKeep, textAlign: TextAlign.center),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              key: const Key('confirmDeleteUnit'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(texts.unitDelete, textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    ),
  );
  return answer ?? false;
}

/// One position of the unit: its cells, or the neutral line of a position
/// with no cell, and what can be done there; nothing opens while a write of
/// the screen runs ([busy]). On a unit with none of its cells entered
/// ([noneEntered]), the position has no line: the critical warning above
/// stands in place of the lines, and its button says its position.
class _Position extends StatelessWidget {
  const _Position({
    super.key,
    required this.unit,
    required this.position,
    required this.busy,
    required this.noneEntered,
  });

  final UnitSummary unit;
  final PositionToday position;
  final bool busy;
  final bool noneEntered;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final p = position.position;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (position.cells.isEmpty) ...[
          // The line of the home screen: neutral, no warning, on a unit with
          // some of its positions entered (follow-up FU3; decision D44 (f)).
          if (!noneEntered)
            UnitPositions(positions: [position], unit: unit, wholeUnit: false),
          if (!unit.archived)
            WideButton(
              key: ValueKey('enterCell:$p'),
              // With no line above it, the button says its position.
              label: noneEntered
                  ? texts.unitEnterCellAt(p)
                  : texts.unitEnterCell,
              // The button is repeated at each position (decision D56 (g)).
              semanticsLabel: texts.unitEnterCellAt(p),
              onPressed: busy
                  ? null
                  : () =>
                        unawaited(UnitsRoutes.openNewCell(context, unit.id, p)),
            ),
        ] else ...[
          for (final cell in position.cells) ...[
            _CellRow(
              key: ValueKey('cell:${cell.cell.id}'),
              cell: cell.cell,
              busy: busy,
            ),
            // What the home screen shows under the cell (decision D44 (x)).
            if (CellAgeWarnings.showsAnything(cell.age, CellAgeMode.home))
              CellAgeWarnings(
                age: cell.age,
                dates: cell.dates,
                mode: CellAgeMode.home,
                kind: cell.cell.kind,
              ),
            // Arnaud's answer R9.
            if (solidStateSensorWarns(cell.cell.kind, unit))
              SolidStateWarning(key: ValueKey('solidState:${cell.cell.id}')),
          ],
          if (position.cells.length > 1)
            NoticeBox(
              key: ValueKey('severalCells:$p'),
              text: texts.unitPositionSeveralCells,
            ),
          if (p > unit.cellCount)
            NoticeBox(
              key: ValueKey('beyondCount:$p'),
              text: texts.unitPositionBeyondCount,
            ),
          if (!unit.archived)
            WideButton(
              key: ValueKey('changeCell:$p'),
              label: texts.cellChange,
              // The button is repeated at each position (decision D56 (g)).
              semanticsLabel: texts.cellChangeAt(p),
              onPressed: busy
                  ? null
                  : () => unawaited(
                      UnitsRoutes.openChangeCell(context, unit.id, p),
                    ),
            ),
        ],
      ],
    );
  }
}

/// A cell: its position and type, its dates; a touch opens its screen,
/// except while a write of the screen runs ([busy]).
class _CellRow extends StatelessWidget {
  const _CellRow({super.key, required this.cell, required this.busy});

  final CellView cell;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final manufacture = cell.manufactureDate;
    final installation = cell.installationDate;
    final removal = cell.removalDate;
    final lines = [
      cellMadeText(texts, manufacture),
      installation == null
          ? texts.cellInstalledUnknown
          : texts.cellInstalledOn(installation.format()),
      // A removed cell is told by `installed`, never by a null of its age.
      if (!cell.installed && removal != null)
        texts.cellRemovedOn(removal.format()),
    ];
    return Semantics(
      onTapHint: texts.unitOpenCell,
      child: ListTile(
        title: Text(
          texts.homeCellLine(
            cell.position,
            cellTypeName(context, texts, cell.typeName),
          ),
        ),
        subtitle: Text(lines.join('\n')),
        trailing: const ExcludeSemantics(child: Icon(Icons.chevron_right)),
        enabled: !busy,
        onTap: () => unawaited(UnitsRoutes.openCell(context, cell.id)),
      ),
    );
  }
}

/// The section "Checklists" of the screen of a unit (task E of the trip
/// build), with its own [UnitRunsViewModel]: a widget of its own, so that
/// what other tasks add to the screen of a unit stays apart from it.
///
/// - While no checklist is in progress: one row "Start" per list that the
///   runs repository says can be started on this unit (decision D44 (z)),
///   each starting the checklist and opening it at once
///   ([RunStartRows]); a refusal is said under its row, with what to do
///   (the refusal for the cells brings the cells of the unit into view,
///   where "Enter the cell" is). An archived unit or a model no longer
///   shipped offers no start (the repository gives no list).
/// - While a checklist is in progress on this unit: "Continue the
///   checklist" in place of the rows "Start"; on another unit: one sentence
///   that says so, and that it must be completed, aborted or cancelled
///   before another starts (REQUIREMENTS.md, line 168), with the control
///   that opens it.
/// - Then the row "Past checklists", which opens the history of the unit
///   ([EntryRoutes.openUnitHistory]).
///
/// Nothing opens or starts while a write of the screen runs ([busy]).
class UnitChecklists extends StatelessWidget {
  /// The checklists of the unit [unitId], named [unitName].
  const UnitChecklists({
    super.key,
    required this.unitId,
    required this.unitName,
    required this.busy,
  });

  /// The unit.
  final int unitId;

  /// Its name.
  final String unitName;

  /// Whether a write of the screen of the unit runs.
  final bool busy;

  @override
  Widget build(BuildContext context) =>
      ChangeNotifierProvider<UnitRunsViewModel>(
        create: (context) {
          final model = UnitRunsViewModel(
            diver: context.read<DiverData>(),
            unitId: unitId,
            day: context.read<AppDay>(),
            log: context.read<AppLog>(),
          );
          unawaited(model.start());
          return model;
        },
        child: _UnitChecklistsBody(
          unitId: unitId,
          unitName: unitName,
          busy: busy,
        ),
      );
}

class _UnitChecklistsBody extends StatefulWidget {
  const _UnitChecklistsBody({
    required this.unitId,
    required this.unitName,
    required this.busy,
  });

  final int unitId;
  final String unitName;
  final bool busy;

  @override
  State<_UnitChecklistsBody> createState() => _UnitChecklistsBodyState();
}

class _UnitChecklistsBodyState extends State<_UnitChecklistsBody> {
  /// The end of the section: the cells of the unit come right after it.
  final GlobalKey _end = GlobalKey(debugLabel: 'the end of the checklists');

  /// Brings the cells of the unit into view: the end of this section at the
  /// top of the screen, at once (no slow animation: REQUIREMENTS.md, line
  /// 167).
  void _showCells(BuildContext _) {
    final end = _end.currentContext;
    if (end == null) return;
    unawaited(Scrollable.ensureVisible(end));
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final model = context.watch<UnitRunsViewModel>();
    final busy = widget.busy;
    Widget line(String text, Key key) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Semantics(
        container: true,
        child: Text(text, key: key, style: theme.textTheme.bodyLarge),
      ),
    );
    final List<Widget> rows = switch (model.state) {
      ScreenLoading() || ScreenGone() => const [],
      ScreenOpenFailed() || ScreenReadFailed() => [
        NoticeBox(
          key: const Key('unitRunsReadFailed'),
          text: texts.runStartReadFailed,
        ),
        RunEntryButton(
          key: const Key('unitRunsRetry'),
          label: texts.commonTryAgain,
          onPressed: () => unawaited(model.retry()),
        ),
      ],
      ScreenReady(data: UnitRuns(:final running, :final startable)) =>
        switch (running) {
          final RunHead head when head.unitId == widget.unitId => [
            line(
              texts.runStartInProgressHere(
                runListTitle(context, head),
                head.date.format(),
              ),
              const Key('runInProgressHere'),
            ),
            RunEntryButton(
              key: const Key('continueRun'),
              label: texts.runStartContinue,
              filled: true,
              onPressed: busy
                  ? null
                  : () => unawaited(RunRoutes.openRun(context, head.runId)),
            ),
          ],
          final RunHead head => [
            line(
              texts.runStartInProgressElsewhere(
                head.unitName,
                runListTitle(context, head),
                head.date.format(),
              ),
              const Key('runInProgressElsewhere'),
            ),
            RunEntryButton(
              key: const Key('openRunInProgress'),
              label: texts.runStartOpenInProgress,
              onPressed: busy
                  ? null
                  : () => unawaited(RunRoutes.openRun(context, head.runId)),
            ),
          ],
          null when startable.isEmpty => [
            line(texts.runStartNone, const Key('noStart')),
          ],
          null => [
            RunStartRows(
              key: const Key('unitStarts'),
              model: model,
              unitId: widget.unitId,
              unitName: widget.unitName,
              lists: startable,
              busy: busy,
              showCells: _showCells,
              showCellsLabel: texts.runStartShowCells,
            ),
          ],
        },
    };
    return Column(
      key: const Key('unitChecklists'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UnitsHeader(text: texts.runStartHeader),
        ...rows,
        RunEntryButton(
          key: const Key('pastChecklists'),
          label: texts.runStartPastChecklists,
          onPressed: busy
              ? null
              : () => unawaited(
                  EntryRoutes.openUnitHistory(context, widget.unitId),
                ),
        ),
        SizedBox(key: _end, height: 0),
      ],
    );
  }
}
