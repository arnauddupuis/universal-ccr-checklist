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
import '../../navigation/routes/units_routes.dart';
import '../../startup/application_data.dart';
import '../common/draft_notice.dart';
import '../common/notice_box.dart';
import '../common/reading_body.dart';
import '../common/refusal_texts.dart';
import '../common/screen_bar.dart';
import '../../widgets/cell_age/unit_cell_notices.dart';
import '../units/units_parts.dart';
import 'cell_parts.dart';
import 'change_cell_view_model.dart';

/// The change of the cell at a position of a unit (route
/// `UnitsRoutes.changeCell`), with its own [ChangeCellViewModel]: the cell
/// in place, what the change records, the date of the change (today, or
/// another past day that the diver types: REQUIREMENTS.md, line 179), the
/// type of the new cell (the type in place proposed: decision D44 (ab)),
/// with the warning of a solid state sensor chosen on a model that does not
/// officially support them ([SolidStateWarning]; Arnaud's answer R9), and
/// its manufacture date, optional. The form is the confirmation: it says
/// what is written, and its one button writes it. Once the change is kept,
/// the diver is back on the screen of the unit (decision D44 (ab)), which
/// shows the new cell at its position and the old one among the removed
/// cells.
///
/// Not offered on an archived unit (decision D42 (e)) or at a position with
/// no cell: opened there anyway, it says so and offers nothing. Back with
/// input not saved asks first (decision D44 (z)).
class ChangeCellScreen extends StatelessWidget {
  /// The change of the cell at [position] of the unit [unitId].
  const ChangeCellScreen({
    super.key,
    required this.unitId,
    required this.position,
  });

  /// The unit.
  final int unitId;

  /// The position, from 1.
  final int position;

  @override
  Widget build(BuildContext context) =>
      ChangeNotifierProvider<ChangeCellViewModel>(
        create: (context) {
          final model = ChangeCellViewModel(
            diver: context.read<DiverData>(),
            unitId: unitId,
            position: position,
            day: context.read<AppDay>(),
            log: context.read<AppLog>(),
          );
          unawaited(model.start());
          return model;
        },
        child: const _ChangeCellPage(),
      );
}

class _ChangeCellPage extends StatelessWidget {
  const _ChangeCellPage();

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final model = context.watch<ChangeCellViewModel>();
    return UnsavedFormGuard(
      dirty: model.dirty,
      busy: model.busy,
      child: Scaffold(
        appBar: ScreenBar(
          title: texts.cellChange,
          titleKey: const Key('changeCellTitle'),
        ),
        body: SafeArea(
          child: ReadingBody<CellChangeData?>(
            state: model.state,
            loading: texts.unitLoading,
            readFailed: texts.unitReadFailed,
            gone: goneText(texts, DiverRowKind.unit),
            onRetry: () => unawaited(model.retry()),
            ready: (context, data) => _ChangeForm(data: data!),
          ),
        ),
      ),
    );
  }
}

class _ChangeForm extends StatelessWidget {
  const _ChangeForm({required this.data});

  final CellChangeData data;

  Future<void> _change(BuildContext context) async {
    final model = context.read<ChangeCellViewModel>();
    final navigator = Navigator.of(context);
    FocusScope.of(context).unfocus();
    if (await model.change() && navigator.mounted) {
      // Back on the unit (decision D44 (ab)), also when the change was
      // opened from the screen of the cell that is now removed.
      navigator.popUntil(
        (route) => route.settings.name == UnitsRoutes.unit || route.isFirst,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final model = context.watch<ChangeCellViewModel>();
    final today = context.watch<AppDay>().today;
    final unit = data.unit.today.unit;
    final inPlace = model.cellsInPlace(data);
    final offered = !unit.archived && inPlace.isNotEmpty;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        CellLine(
          key: const Key('changeUnit'),
          text: texts.cellOfUnit(unit.name),
        ),
        if (unit.showsDraftNotice)
          const DraftNotice(key: Key('changeDraftNotice')),
        if (unit.archived)
          NoticeBox(
            key: const Key('changeArchived'),
            text: texts.cellArchivedUnitNotice,
          )
        else if (inPlace.isEmpty)
          NoticeBox(
            key: const Key('changeNoCell'),
            text: texts.cellChangeNoCell,
          ),
        if (offered) ...[
          UnitsHeader(text: texts.cellInPlace),
          for (final cell in inPlace) ...[
            CellLine(
              key: ValueKey('inPlace:${cell.id}'),
              text: texts.homeCellLine(
                cell.position,
                cellTypeName(context, texts, cell.typeName),
              ),
              style: theme.textTheme.titleSmall,
            ),
            CellLine(
              text: switch (cell.installationDate) {
                null => texts.cellInstalledUnknown,
                final CalendarDate d => texts.cellInstalledOn(d.format()),
              },
            ),
          ],
          const SizedBox(height: 8),
          CellLine(
            key: const Key('changeExplanation'),
            text: texts.cellChangeExplanation,
          ),
          CellDateField(
            key: const Key('changeDate'),
            heading: texts.cellChangeDateLabel,
            value: model.date,
            onChanged: model.typeDate,
            allowEmpty: false,
            latest: today,
            earliest: model.earliestOf(data),
          ),
          UnitsHeader(text: texts.cellNewTypeLabel),
          if (data.types.isEmpty) ...[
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
                label: texts.cellNewTypeLabel,
                message: model.typeMissing ? texts.cellChooseType : null,
                children: [
                  for (final type in data.types)
                    RadioListTile<int>(
                      key: ValueKey('type:${type.typeKey}'),
                      value: type.id,
                      title: Text(cellTypeName(context, texts, type.name)),
                      subtitle: switch (kindUnderName(
                        cellKindText(texts, type.kind),
                        cellTypeName(context, texts, type.name),
                      )) {
                        null => null,
                        final String kind => Text(kind),
                      },
                    ),
                ],
              ),
            ),
          // Arnaud's answer R9.
          if (solidStateSensorWarns(
            data.types.where((t) => t.id == model.typeId).firstOrNull?.kind,
            unit,
          ))
            const SolidStateWarning(key: Key('changeSolidState')),
          CellManufactureField(
            key: const Key('changeMade'),
            heading: texts.cellNewManufactureLabel,
            value: model.made,
            onChanged: model.typeMade,
            latest: today,
            message: model.madeAfterChange
                ? texts.cellManufactureAfterChange
                : null,
          ),
          const SizedBox(height: 16),
          WideButton(
            key: const Key('confirmChangeCell'),
            label: texts.cellChange,
            filled: true,
            onPressed: () => unawaited(_change(context)),
            running: model.busy,
            runningLabel: texts.unitSaving,
          ),
          SeenOutcomeNotice(
            key: const Key('changeOutcome'),
            outcome: model.outcome,
            text: outcomeText(texts, model.outcome),
          ),
        ],
        const SizedBox(height: 8),
      ],
    );
  }
}
