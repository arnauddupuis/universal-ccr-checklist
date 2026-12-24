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
import '../../data/format/format_model.dart' show Quantity;
import '../../data/repositories/units_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../navigation/routes/units_routes.dart';
import '../../startup/application_data.dart';
import '../../widgets/cell_age/cell_age_warnings.dart';
import '../../widgets/cell_age/unit_cell_notices.dart';
import '../common/diver_deletions.dart';
import '../common/draft_notice.dart';
import '../common/notice_box.dart';
import '../common/reading_body.dart';
import '../common/refusal_texts.dart';
import '../common/screen_bar.dart';
import '../common/write_outcome.dart';
import '../units/units_parts.dart';
import 'cell_parts.dart';
import 'cell_view_model.dart';

/// The screen of a cell (route `UnitsRoutes.cell`), with its own
/// [CellViewModel]. From top to bottom:
///
/// 1. its position and type, the kind of its type, its unit;
/// 2. the draft notice when its unit is not validated (REQUIREMENTS.md,
///    line 32; decision D44 (u)); a neutral line when its unit is archived,
///    and when the cell is removed;
/// 3. its dates: manufacture (YYYY-MM or YYYY-MM-DD, as entered),
///    installation, removal;
/// 4. for an installed cell only, the warning of a solid state sensor on a
///    model that does not officially support them ([SolidStateWarning];
///    Arnaud's answer R9), then its warnings of today with the shared
///    widget in the mode of the screen of a cell, which also shows each
///    level left open as "not decided yet" (decisions D40 (k), D44 (x)),
///    then the days of its age limits as the rules give them (decision D45
///    (j)), each with the word of its level, never a colour alone. A removed
///    cell has no age and no dates: it is told by `CellView.installed`,
///    never by a null;
/// 5. the actions, each a row of full width: correct; change and remove
///    (installed, not on an archived unit); correct the removal date and put
///    back (removed); and, 24 dp apart (rule R1.5), delete a cell entered by
///    mistake (decision D44 (ac)), through the seam of the deletions only.
///
/// On an archived unit only the dates are corrected (decision D44 (w)). A
/// refusal is said under the button that caused it, in a neutral box
/// (decision D44 (ad)), brought into view as it appears
/// ([SeenOutcomeNotice]). When the cell is gone, the screen says so and reads
/// nothing more (decision D48 (d)).
class CellScreen extends StatelessWidget {
  /// The screen of the cell [cellId].
  const CellScreen({super.key, required this.cellId});

  /// The cell.
  final int cellId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider<CellViewModel>(
    create: (context) {
      final model = CellViewModel(
        diver: context.read<DiverData>(),
        deletions: context.read<DiverDeletions>(),
        cellId: cellId,
        day: context.read<AppDay>(),
        log: context.read<AppLog>(),
      );
      unawaited(model.start());
      return model;
    },
    child: const _CellPage(),
  );
}

class _CellPage extends StatelessWidget {
  const _CellPage();

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final model = context.watch<CellViewModel>();
    // While a write runs, back waits (decision D56 (e)), and no button
    // opens another screen (see `_CellBody`): a deletion that ends leaves
    // this screen, never the one opened over it.
    return PopScope<Object?>(
      canPop: model.running == null,
      child: Scaffold(
        appBar: ScreenBar(
          title: texts.cellTitle,
          titleKey: const Key('cellTitle'),
        ),
        body: SafeArea(
          child: ReadingBody<CellDetail?>(
            state: model.state,
            loading: texts.unitLoading,
            readFailed: texts.cellReadFailed,
            gone: goneText(texts, DiverRowKind.cell),
            onRetry: () => unawaited(model.retry()),
            ready: (context, detail) => _CellBody(detail: detail!),
          ),
        ),
      ),
    );
  }
}

class _CellBody extends StatelessWidget {
  const _CellBody({required this.detail});

  final CellDetail detail;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final model = context.watch<CellViewModel>();
    final cell = detail.cell;
    final unit = detail.unit;
    final archived = unit.archived;
    final typeName = cellTypeName(context, texts, cell.typeName);
    final kind = kindUnderName(cellKindText(texts, cell.kind), typeName);
    final manufacture = cell.manufactureDate;
    final installation = cell.installationDate;
    final removal = cell.removalDate;
    final age = detail.age;
    final dates = detail.dates;
    WriteOutcome<void>? outcomeOf(CellAction action) =>
        switch (model.lastOutcome) {
          (final a, final outcome) when a == action => outcome,
          _ => null,
        };
    String? said(CellAction action) => switch (model.lastOutcome) {
      (final a, final outcome) when a == action => outcomeText(
        texts,
        outcome,
        refusal: action == CellAction.delete
            ? (r) => refusalText(texts, r, deletingACell: true)
            : null,
      ),
      _ => null,
    };
    final running = model.running;
    // While a write runs, nothing opens another screen: the screen that a
    // deletion closes when it ends is this one, never a form opened over it
    // with what the diver typed in it (decision D58 (b)).
    final busy = running != null;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        // Each line is a node of its own, read in the order drawn: the cell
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
                  texts.homeCellLine(cell.position, typeName),
                  key: const Key('cellName'),
                  style: theme.textTheme.titleLarge,
                ),
              ),
              if (kind != null)
                HeadLine(text: kind, textKey: const Key('cellKind')),
              HeadLine(
                text: texts.cellOfUnit(unit.name),
                textKey: const Key('cellUnit'),
              ),
            ],
          ),
        ),
        // Computed by the repository, never by the screen.
        if (unit.showsDraftNotice)
          const DraftNotice(key: Key('cellDraftNotice')),
        if (archived)
          NoticeBox(
            key: const Key('cellArchivedUnit'),
            text: texts.cellArchivedUnitNotice,
          ),
        if (!cell.installed && removal != null)
          NoticeBox(
            key: const Key('cellRemovedNotice'),
            text: texts.cellRemovedNotice(removal.format()),
          ),
        CellLine(
          key: const Key('cellMade'),
          text: cellMadeText(texts, manufacture),
        ),
        CellLine(
          key: const Key('cellInstalled'),
          text: installation == null
              ? texts.cellInstalledUnknown
              : texts.cellInstalledOn(installation.format()),
        ),
        if (removal != null)
          CellLine(
            key: const Key('cellRemoved'),
            text: texts.cellRemovedOn(removal.format()),
          ),
        // Arnaud's answer R9: on the unit it is installed on.
        if (cell.installed && solidStateSensorWarns(cell.kind, unit))
          const SolidStateWarning(key: Key('cellSolidState')),
        // A removed cell has no age: told by `installed`, never by a null.
        if (cell.installed && age != null) ...[
          if (CellAgeWarnings.showsAnything(age, CellAgeMode.cell)) ...[
            UnitsHeader(text: texts.cellAgeHeader),
            CellAgeWarnings(
              key: const Key('cellWarnings'),
              age: age,
              dates: dates,
              mode: CellAgeMode.cell,
              kind: cell.kind,
            ),
          ],
          if (dates != null) _AgeLimits(dates: dates),
        ],
        const SizedBox(height: 16),
        WideButton(
          key: const Key('correctCell'),
          label: texts.cellCorrect,
          onPressed: busy
              ? null
              : () => unawaited(UnitsRoutes.openCellEdit(context, cell.id)),
        ),
        if (cell.installed && !archived) ...[
          WideButton(
            key: const Key('changeCell'),
            label: texts.cellChange,
            onPressed: busy
                ? null
                : () => unawaited(
                    UnitsRoutes.openChangeCell(context, unit.id, cell.position),
                  ),
          ),
          WideButton(
            key: const Key('removeCell'),
            label: texts.cellRemove,
            onPressed: busy
                ? null
                : () => unawaited(UnitsRoutes.openRemoveCell(context, cell.id)),
          ),
        ],
        if (!cell.installed) ...[
          // A date: corrected on an archived unit too (decision D44 (w)).
          WideButton(
            key: const Key('correctRemoval'),
            label: texts.cellCorrectRemoval,
            onPressed: busy
                ? null
                : () => unawaited(UnitsRoutes.openRemoveCell(context, cell.id)),
          ),
          if (!archived) ...[
            WideButton(
              key: const Key('putBackCell'),
              label: texts.cellNotRemoved,
              onPressed: busy ? null : () => unawaited(_putBack(context)),
              running: running == CellAction.putBack,
              runningLabel: texts.unitSaving,
            ),
            SeenOutcomeNotice(
              key: const Key('putBackOutcome'),
              outcome: outcomeOf(CellAction.putBack),
              text: said(CellAction.putBack),
            ),
          ],
        ],
        if (!archived) ...[
          // Rule R1.5: an action that discards data stands 24 dp apart.
          const SizedBox(height: 16),
          CellLine(text: texts.cellDeleteOnlyMistake),
          WideButton(
            key: const Key('deleteCell'),
            label: texts.cellDelete,
            onPressed: busy ? null : () => unawaited(_delete(context)),
            running: running == CellAction.delete,
            runningLabel: texts.unitDeleting,
          ),
          SeenOutcomeNotice(
            key: const Key('deleteCellOutcome'),
            outcome: outcomeOf(CellAction.delete),
            text: said(CellAction.delete),
          ),
        ],
        const SizedBox(height: 8),
      ],
    );
  }

  /// Asks first; clears the removal date.
  Future<void> _putBack(BuildContext context) async {
    final model = context.read<CellViewModel>();
    final texts = AppLocalizations.of(context);
    if (model.running != null) return;
    final go = await askBefore(
      context,
      question: texts.cellNotRemovedQuestion,
      text: texts.cellNotRemovedText,
      keep: texts.cellNotRemovedKeep,
      keepKey: const Key('keepRemoved'),
      confirm: texts.cellNotRemoved,
      confirmKey: const Key('confirmPutBack'),
    );
    if (go) await model.putBack();
  }

  /// Asks first; deletes through the seam; leaves the screen once the
  /// deletion is kept.
  Future<void> _delete(BuildContext context) async {
    final model = context.read<CellViewModel>();
    final texts = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    if (model.running != null) return;
    final go = await askBefore(
      context,
      question: texts.cellDeleteQuestion,
      text: texts.cellDeleteIrreversible,
      keep: texts.cellDeleteKeep,
      keepKey: const Key('keepCell'),
      confirm: texts.cellDelete,
      confirmKey: const Key('confirmDeleteCell'),
    );
    if (!go) return;
    if (await model.delete() && navigator.mounted) navigator.pop();
  }
}

/// The days of the age limits of an installed cell, as the rules give them
/// (`ageLimitDates`, read by the repository with the cell types as they
/// apply now and the options of its unit): for each limit, which date it
/// counts from, then the first day of each of its warnings with the word
/// of its level. The screen counts nothing and holds no number of months:
/// a day that the rules do not give is said not decided, never guessed.
class _AgeLimits extends StatelessWidget {
  const _AgeLimits({required this.dates});

  final CellDatesToday dates;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // The heading is a node of its own, read first; then each limit is a
    // node of its own, its lines read in the order drawn (decision D56 (a)):
    // no line is left loose, which would merge all the limits into one node
    // read before their heading.
    return Column(
      key: const Key('cellAgeLimits'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: switch (dates) {
        CellDatesNotRead() => [
          UnitsHeader(text: texts.cellDatesHeader),
          Semantics(
            container: true,
            child: CellLine(
              key: const Key('cellDatesNotRead'),
              text: texts.cellDatesNotRead,
            ),
          ),
        ],
        CellDatesRead(dates: final read) => [
          if (read.limits.isNotEmpty || read.notDated != null)
            UnitsHeader(text: texts.cellDatesHeader),
          if (read.notDated case final why?)
            Semantics(
              container: true,
              child: CellLine(text: _whyText(texts, why)),
            ),
          for (final limit in read.limits)
            Semantics(
              key: ValueKey('ageLimit:${limit.levelKey}'),
              container: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CellLine(
                    text: _heading(texts, limit),
                    style: theme.textTheme.titleSmall,
                  ),
                  for (final line in _lines(texts, limit)) CellLine(text: line),
                ],
              ),
            ),
        ],
      },
    );
  }

  /// Which date [limit] counts from, and that the diver edited its number
  /// (decision D44 (h)): one text for each, never two joined here, so that
  /// each language has its own order of words (decision D56 (h)).
  static String _heading(AppLocalizations texts, AgeLimitDates limit) {
    final edited = switch (limit.schedule) {
      AgeDated(:final editedByUser) => editedByUser,
      _ => false,
    };
    final fromManufacture = limit.quantity == Quantity.ageFromManufacture;
    return switch ((fromManufacture, edited)) {
      (true, true) => texts.cellDatesFromManufactureEdited,
      (true, false) => texts.cellDatesFromManufacture,
      (false, true) => texts.cellDatesFromInstallationEdited,
      (false, false) => texts.cellDatesFromInstallation,
    };
  }

  /// The lines of [limit]: the day each of its warnings starts.
  static List<String> _lines(AppLocalizations texts, AgeLimitDates limit) =>
      switch (limit.schedule) {
        AgeDated(
          :final nearingFrom,
          :final nearingLevel,
          :final reachedFrom,
          :final reachedLevel,
        ) =>
          [
            if (nearingFrom != null) _dayLine(texts, nearingLevel, nearingFrom),
            _dayLine(texts, reachedLevel, reachedFrom),
          ],
        AgeDatedLow(:final limitDate, :final level) => [
          limitDate == null
              ? texts.cellDatesEveryDay(_word(texts, level))
              : texts.cellDatesUntil(_word(texts, level), limitDate.format()),
        ],
        AgeNeverReached() => [texts.cellDatesNoDay],
        AgeNoDate() => [
          limit.quantity == Quantity.ageFromManufacture
              ? texts.cellDatesNoManufacture
              : texts.cellDatesNoInstallation,
        ],
        AgeNotDated(:final why) => [_whyText(texts, why)],
      };

  /// The line of the warning of [level] that starts on [day]; a level that
  /// the rules do not give is said not decided, never taken from another.
  static String _dayLine(AppLocalizations texts, AgeLevel? level, AgeDay day) {
    switch (level) {
      case null:
        return switch (day) {
          AgeDayGiven(day: final d?) => texts.cellDatesLevelNotDecided(
            d.format(),
          ),
          AgeDayNotDecided(:final why) => _whyText(texts, why),
          AgeDayGiven() => texts.cellDatesNoDay,
        };
      case AgeLevelNotDecided(:final why):
        return switch (day) {
          AgeDayGiven(day: final d?) => texts.cellDatesLevelNotDecided(
            d.format(),
          ),
          _ => _whyText(texts, why),
        };
      case AgeWarningLevel(:final mayBeHigher):
        final word = levelWord(texts, level.level);
        return switch (day) {
          AgeDayGiven(day: final d?) =>
            mayBeHigher.isEmpty
                ? texts.cellDatesFrom(word, d.format())
                : texts.cellDatesAtLeastFrom(word, d.format()),
          AgeDayGiven() => texts.cellDatesNoDay,
          AgeDayNotDecided() => texts.cellDatesDayNotDecided(word),
        };
    }
  }

  /// The word of [level], as the warnings write it.
  static String _word(AppLocalizations texts, AgeWarningLevel level) =>
      levelWord(texts, level.level);

  /// Why nothing is dated: the open question ("not decided yet"), or the
  /// reason it cannot be judged.
  static String _whyText(AppLocalizations texts, Why why) => switch (why) {
    WaitsFor(:final question) => texts.cellNotDecidedYet(question),
    Because(:final reason) => texts.cellAgeCannotBeJudged(
      _reasonText(texts, reason),
    ),
  };

  /// The reason of an entry that cannot be judged, in the words of the
  /// shared warnings (`CellAgeWarnings`).
  static String _reasonText(AppLocalizations texts, NotJudgedReason reason) =>
      switch (reason) {
        NotJudgedReason.cellTypeUnknown => texts.cannotJudgeCellTypeUnknown,
        NotJudgedReason.manufactureDateNotADate =>
          texts.cannotJudgeManufactureDateNotADate,
        NotJudgedReason.ageNotABound ||
        NotJudgedReason.notWholeCalendarCount => texts.cannotJudgeAgeLimit,
        NotJudgedReason.generalRuleMissing ||
        NotJudgedReason.generalRuleForm => texts.cannotJudgeGeneralRule,
        _ => texts.cannotJudgeOther,
      };
}
