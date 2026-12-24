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
import '../units/units_parts.dart';
import 'cell_parts.dart';
import 'remove_cell_view_model.dart';

/// The removal of a cell with no cell in its place, or the correction of
/// the removal date of a removed cell (route `UnitsRoutes.removeCell`), with
/// its own [RemoveCellViewModel]: one date, today for an installed cell, no
/// day after today (decision D43 (s)) and none before its installation, and
/// one button. This is how a unit goes back to fewer cells: remove the cell,
/// then correct the unit (map I, 4.6).
///
/// An installed cell of an archived unit is not removed (decision D44 (w)):
/// opened there anyway, the screen says so and offers nothing. The removal
/// date of a removed cell is a date of the cell: it can be corrected on an
/// archived unit too. Back with input not saved asks first (decision D44
/// (z)).
class RemoveCellScreen extends StatelessWidget {
  /// The removal of the cell [cellId].
  const RemoveCellScreen({super.key, required this.cellId});

  /// The cell.
  final int cellId;

  @override
  Widget build(BuildContext context) =>
      ChangeNotifierProvider<RemoveCellViewModel>(
        create: (context) {
          final model = RemoveCellViewModel(
            diver: context.read<DiverData>(),
            cellId: cellId,
            day: context.read<AppDay>(),
            log: context.read<AppLog>(),
          );
          unawaited(model.start());
          return model;
        },
        child: const _RemoveCellPage(),
      );
}

class _RemoveCellPage extends StatelessWidget {
  const _RemoveCellPage();

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final model = context.watch<RemoveCellViewModel>();
    final removed = !(model.detail?.cell.installed ?? true);
    return UnsavedFormGuard(
      dirty: model.dirty,
      busy: model.busy,
      child: Scaffold(
        appBar: ScreenBar(
          title: removed ? texts.cellCorrectRemoval : texts.cellRemove,
          titleKey: const Key('removeCellTitle'),
        ),
        body: SafeArea(
          child: ReadingBody<CellDetail?>(
            state: model.state,
            loading: texts.unitLoading,
            readFailed: texts.cellReadFailed,
            gone: goneText(texts, DiverRowKind.cell),
            onRetry: () => unawaited(model.retry()),
            ready: (context, detail) => _RemoveForm(detail: detail!),
          ),
        ),
      ),
    );
  }
}

class _RemoveForm extends StatelessWidget {
  const _RemoveForm({required this.detail});

  final CellDetail detail;

  Future<void> _save(BuildContext context) async {
    final model = context.read<RemoveCellViewModel>();
    final navigator = Navigator.of(context);
    FocusScope.of(context).unfocus();
    if (await model.save() && navigator.mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final model = context.watch<RemoveCellViewModel>();
    final today = context.watch<AppDay>().today;
    final cell = detail.cell;
    final unit = detail.unit;
    // An installed cell of an archived unit is not removed (decision D44
    // (w)).
    final offered = !(cell.installed && unit.archived);
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        CellLine(
          key: const Key('removeCellName'),
          text: texts.homeCellLine(
            cell.position,
            cellTypeName(context, texts, cell.typeName),
          ),
          style: theme.textTheme.titleMedium,
        ),
        CellLine(text: texts.cellOfUnit(unit.name)),
        // Computed by the repository, never by the screen (REQUIREMENTS.md,
        // line 32), as on the screen of the cell and its other forms.
        if (unit.showsDraftNotice)
          const DraftNotice(key: Key('removeDraftNotice')),
        if (unit.archived)
          NoticeBox(
            key: const Key('removeArchived'),
            text: texts.cellArchivedUnitNotice,
          ),
        if (offered) ...[
          if (cell.installed)
            CellLine(
              key: const Key('removeExplanation'),
              text: texts.cellRemoveExplanation,
            ),
          CellDateField(
            key: const Key('removalDate'),
            heading: texts.cellRemovalLabel,
            value: model.date,
            onChanged: model.typeDate,
            allowEmpty: false,
            latest: today,
            earliest: cell.installationDate,
          ),
          const SizedBox(height: 16),
          WideButton(
            key: const Key('saveRemoval'),
            label: cell.installed
                ? texts.cellRemove
                : texts.cellSaveRemovalDate,
            filled: true,
            onPressed: () => unawaited(_save(context)),
            running: model.busy,
            runningLabel: texts.unitSaving,
          ),
          SeenOutcomeNotice(
            key: const Key('removalOutcome'),
            outcome: model.outcome,
            text: outcomeText(texts, model.outcome),
          ),
        ],
        const SizedBox(height: 8),
      ],
    );
  }
}
