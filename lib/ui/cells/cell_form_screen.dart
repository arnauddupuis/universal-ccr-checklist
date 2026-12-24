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
import '../../startup/application_data.dart';
import '../common/draft_notice.dart';
import '../common/notice_box.dart';
import '../common/reading_body.dart';
import '../common/refusal_texts.dart';
import '../common/screen_bar.dart';
import '../../widgets/cell_age/unit_cell_notices.dart';
import '../units/units_parts.dart';
import 'cell_form_view_model.dart';
import 'cell_parts.dart';

/// The one form of a cell (decision D44 (ad)): a new cell at a position of a
/// unit (route `UnitsRoutes.newCell`), or the correction of a cell (route
/// `UnitsRoutes.cellEdit`), with its own [CellFormViewModel]. From top to
/// bottom:
///
/// 1. the position: given for a new cell; a choice among the positions of
///    the unit for a corrected one (decision D40 (f): refused once a
///    recorded value points to the cell). There is no choice of a unit: a
///    cell does not move to another unit (REQUIREMENTS.md, line 133);
/// 2. the cell type, each with its name and its kind (REQUIREMENTS.md,
///    line 138), none selected for a new cell (decision D44 (ab)); every
///    type is offered on every unit (Arnaud's answer R9 (a): "a) yes"), and
///    a solid state sensor chosen on a model that does not officially
///    support them shows a warning under the types ([SolidStateWarning];
///    R9 (b): "b) a warning"), which blocks nothing;
/// 3. the manufacture date, optional, a month with or without a day
///    (REQUIREMENTS.md, line 135);
/// 4. the installation date, optional, empty for a new cell (decision D44
///    (ab)); a past date is typed as a date, with no mark of an approximate
///    one (decision D40 (j)).
///
/// Neither date field offers a day after today (decision D43 (s)). On an
/// archived unit only the dates of a cell are corrected, and no cell is
/// entered (decision D44 (w)). "Save the cell" says in place what is
/// missing or refused; a corrected installation date first says how many
/// recorded checklists hold values of the cell before it, when that number
/// is not zero (decision D44 (y)). Back with input not saved asks first
/// (decision D44 (z)).
class CellFormScreen extends StatelessWidget {
  /// The form of a new cell at [position] of the unit [unitId].
  const CellFormScreen.newCell({
    super.key,
    required int this.unitId,
    required int this.position,
  }) : cellId = null;

  /// The correction of the cell [cellId].
  const CellFormScreen.correct({super.key, required int this.cellId})
    : unitId = null,
      position = null;

  /// The unit of a new cell.
  final int? unitId;

  /// The position of a new cell.
  final int? position;

  /// The cell corrected.
  final int? cellId;

  @override
  Widget build(BuildContext context) =>
      ChangeNotifierProvider<CellFormViewModel>(
        create: (context) {
          final cell = cellId;
          final model = cell == null
              ? CellFormViewModel.newCell(
                  diver: context.read<DiverData>(),
                  unitId: unitId!,
                  position: position!,
                  day: context.read<AppDay>(),
                  log: context.read<AppLog>(),
                )
              : CellFormViewModel.correct(
                  diver: context.read<DiverData>(),
                  cellId: cell,
                  day: context.read<AppDay>(),
                  log: context.read<AppLog>(),
                );
          unawaited(model.start());
          return model;
        },
        child: const _CellFormPage(),
      );
}

class _CellFormPage extends StatelessWidget {
  const _CellFormPage();

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final model = context.watch<CellFormViewModel>();
    return UnsavedFormGuard(
      dirty: model.dirty,
      busy: model.busy,
      child: Scaffold(
        appBar: ScreenBar(
          title: model.correcting ? texts.cellCorrect : texts.cellNewTitle,
          titleKey: const Key('cellFormTitle'),
        ),
        body: SafeArea(
          child: ReadingBody<CellFormData?>(
            state: model.state,
            loading: texts.unitLoading,
            readFailed: model.correcting
                ? texts.cellReadFailed
                : texts.unitReadFailed,
            gone: goneText(
              texts,
              model.correcting ? DiverRowKind.cell : DiverRowKind.unit,
            ),
            onRetry: () => unawaited(model.retry()),
            ready: (context, data) => _CellForm(data: data!),
          ),
        ),
      ),
    );
  }
}

class _CellForm extends StatelessWidget {
  const _CellForm({required this.data});

  final CellFormData data;

  Future<void> _save(BuildContext context) async {
    final model = context.read<CellFormViewModel>();
    final texts = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    // Leaving the field shows the error of its text (rule R3.18).
    FocusScope.of(context).unfocus();
    var step = await model.save();
    if (step case CellAsks(:final count, :final date)) {
      if (!context.mounted) return;
      final go = await askBefore(
        context,
        question: texts.cellRecordedBefore(count, date.format()),
        text: texts.cellRecordsUnchanged,
        keep: texts.unitFormStay,
        keepKey: const Key('backToCellForm'),
        confirm: texts.cellSaveNewDate,
        confirmKey: const Key('saveNewDate'),
      );
      if (!go) return;
      step = await model.confirmSave();
    }
    // Saved: the change signal brings the read of the screen below.
    if (step is CellSaved && navigator.mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final model = context.watch<CellFormViewModel>();
    final today = context.watch<AppDay>().today;
    final unit = data.unit;
    final cell = data.cell;
    final datesOnly = model.datesOnly;
    // No cell is entered on an archived unit (decision D44 (w)).
    final closed = !model.correcting && unit.archived;
    final current = cell == null
        ? null
        : data.types.where((t) => t.id == cell.cellTypeId).firstOrNull;
    // The kind of the type chosen: the cell's own when its type is not
    // changed here, or no longer offered.
    final chosenKind = datesOnly
        ? cell?.kind
        : data.types.where((t) => t.id == model.typeId).firstOrNull?.kind ??
              (cell != null && cell.cellTypeId == model.typeId
                  ? cell.kind
                  : null);
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        CellLine(
          key: const Key('cellFormUnit'),
          text: texts.cellOfUnit(unit.name),
        ),
        if (unit.showsDraftNotice)
          const DraftNotice(key: Key('cellFormDraftNotice')),
        if (unit.archived)
          NoticeBox(
            key: const Key('cellFormArchived'),
            text: texts.cellArchivedUnitNotice,
          ),
        if (!closed) ...[
          if (!model.correcting || datesOnly)
            CellLine(
              key: const Key('cellFormPosition'),
              text: texts.cellPositionLine(model.position),
              style: theme.textTheme.titleMedium,
            )
          else ...[
            UnitsHeader(text: texts.cellPositionLabel),
            RadioGroup<int>(
              groupValue: model.position,
              onChanged: model.choosePosition,
              child: ChoiceGroup(
                label: texts.cellPositionLabel,
                children: [
                  for (final p in CellFormViewModel.positionsOf(data))
                    RadioListTile<int>(
                      key: ValueKey('position:$p'),
                      value: p,
                      title: Text(texts.cellPositionLine(p)),
                    ),
                ],
              ),
            ),
          ],
          UnitsHeader(text: texts.cellTypeLabel),
          if (datesOnly && cell != null)
            _TypeText(
              key: const Key('cellFormType'),
              name: cellTypeName(context, texts, cell.typeName),
              kind: cellKindText(texts, cell.kind),
            )
          else if (data.types.isEmpty && cell == null) ...[
            CellLine(
              key: const Key('noTypeOffered'),
              text: texts.cellNoTypeOffered,
            ),
            if (model.typeMissing) FieldMessage(text: texts.cellChooseType),
          ] else
            RadioGroup<int>(
              groupValue: model.typeId,
              onChanged: model.chooseType,
              child: ChoiceGroup(
                label: texts.cellTypeLabel,
                message: model.typeMissing ? texts.cellChooseType : null,
                children: [
                  for (final type in data.types)
                    _TypeTile(
                      key: ValueKey('type:${type.typeKey}'),
                      id: type.id,
                      name: cellTypeName(context, texts, type.name),
                      kind: cellKindText(texts, type.kind),
                    ),
                  // Its own type, no longer offered: kept as it is.
                  if (cell != null && current == null)
                    _TypeTile(
                      key: ValueKey('type:${cell.typeKey}'),
                      id: cell.cellTypeId,
                      name: cellTypeName(context, texts, cell.typeName),
                      kind: cellKindText(texts, cell.kind),
                    ),
                ],
              ),
            ),
          // Arnaud's answer R9.
          if (solidStateSensorWarns(chosenKind, unit))
            const SolidStateWarning(key: Key('cellFormSolidState')),
          CellManufactureField(
            key: const Key('cellMade'),
            heading: texts.cellManufactureLabel,
            value: model.made,
            onChanged: model.typeMade,
            latest: today,
            message: model.madeAfterInstalled
                ? texts.cellManufactureAfterInstallation
                : null,
          ),
          CellDateField(
            key: const Key('cellInstalled'),
            heading: texts.cellInstallationLabel,
            value: model.installed,
            onChanged: model.typeInstalled,
            allowEmpty: true,
            latest: today,
          ),
          const SizedBox(height: 16),
          WideButton(
            key: const Key('saveCell'),
            label: texts.cellSave,
            filled: true,
            onPressed: () => unawaited(_save(context)),
            running: model.busy,
            runningLabel: texts.unitSaving,
          ),
          SeenOutcomeNotice(
            key: const Key('saveCellOutcome'),
            outcome: model.outcome,
            text: outcomeText(texts, model.outcome),
          ),
        ],
        const SizedBox(height: 8),
      ],
    );
  }
}

/// A cell type to choose: its name, and its kind under it.
class _TypeTile extends StatelessWidget {
  const _TypeTile({
    super.key,
    required this.id,
    required this.name,
    required this.kind,
  });

  final int id;
  final String name;
  final String? kind;

  @override
  Widget build(BuildContext context) {
    final kind = kindUnderName(this.kind, name);
    return RadioListTile<int>(
      value: id,
      title: Text(name),
      subtitle: kind == null ? null : Text(kind),
    );
  }
}

/// The cell type that cannot be changed here, with its kind.
class _TypeText extends StatelessWidget {
  const _TypeText({super.key, required this.name, required this.kind});

  final String name;
  final String? kind;

  @override
  Widget build(BuildContext context) {
    final kind = kindUnderName(this.kind, name);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CellLine(text: name),
        if (kind != null) CellLine(text: kind),
      ],
    );
  }
}
