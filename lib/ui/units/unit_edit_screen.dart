import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates/app_day.dart';
import '../../core/log/app_log.dart';
import '../../data/repositories/units_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../startup/application_data.dart';
import '../common/notice_box.dart';
import '../common/reading_body.dart';
import '../common/refusal_texts.dart';
import '../common/screen_bar.dart';
import 'unit_edit_view_model.dart';
import 'units_parts.dart';

/// The correction of a unit (route `UnitsRoutes.unitEdit`), with its own
/// [UnitEditViewModel]: its name, always; its number of cells, as a choice
/// when there are several to choose from; an answer for each hardware
/// option. There is no model to choose: the model of a unit does not
/// change. On an archived unit, the name only (decision D44 (w)). "Save the
/// unit" sends only what changed, then goes back; a refusal is said under
/// the button (decision D44 (ad)). Back with a change not saved asks first
/// (decision D44 (z)).
class UnitEditScreen extends StatelessWidget {
  /// The correction of the unit [unitId].
  const UnitEditScreen({super.key, required this.unitId});

  /// The unit.
  final int unitId;

  @override
  Widget build(BuildContext context) =>
      ChangeNotifierProvider<UnitEditViewModel>(
        create: (context) {
          final model = UnitEditViewModel(
            diver: context.read<DiverData>(),
            unitId: unitId,
            day: context.read<AppDay>(),
            log: context.read<AppLog>(),
          );
          unawaited(model.start());
          return model;
        },
        child: const _UnitEditPage(),
      );
}

class _UnitEditPage extends StatelessWidget {
  const _UnitEditPage();

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final model = context.watch<UnitEditViewModel>();
    return UnsavedFormGuard(
      dirty: model.dirty,
      child: Scaffold(
        appBar: ScreenBar(
          title: texts.unitCorrect,
          titleKey: const Key('unitEditTitle'),
        ),
        body: SafeArea(
          child: ReadingBody<UnitDetail?>(
            state: model.state,
            loading: texts.unitLoading,
            readFailed: texts.unitReadFailed,
            gone: goneText(texts, DiverRowKind.unit),
            onRetry: () => unawaited(model.retry()),
            ready: (context, detail) => _UnitEditForm(detail: detail!),
          ),
        ),
      ),
    );
  }
}

class _UnitEditForm extends StatefulWidget {
  const _UnitEditForm({required this.detail});

  final UnitDetail detail;

  @override
  State<_UnitEditForm> createState() => _UnitEditFormState();
}

class _UnitEditFormState extends State<_UnitEditForm> {
  final TextEditingController _name = TextEditingController();

  @override
  void initState() {
    super.initState();
    _name.text = context.read<UnitEditViewModel>().name;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final navigator = Navigator.of(context);
    final saved = await context.read<UnitEditViewModel>().save();
    // Saved: the change signal brings the read of the screen below.
    if (saved && navigator.mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final model = context.watch<UnitEditViewModel>();
    final detail = widget.detail;
    final unit = detail.today.unit;
    final counts = UnitEditViewModel.countsOf(detail);
    final options = UnitEditViewModel.optionsOf(detail);
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        if (unit.archived)
          NoticeBox(
            key: const Key('archivedNameOnly'),
            text: texts.unitEditArchivedNotice,
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            key: const Key('unitName'),
            controller: _name,
            onChanged: model.typeName,
            textCapitalization: TextCapitalization.sentences,
            // A long name wraps, never scrolls out of sight (rule R2.9 of
            // docs/step-5/research/uiux.md: no clipped text).
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.done,
            maxLines: null,
            decoration: InputDecoration(
              labelText: texts.unitNameLabel,
              floatingLabelBehavior: FloatingLabelBehavior.always,
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        if (model.nameMissing) FieldMessage(text: texts.refusalEmptyName),
        if (!unit.archived) ...[
          UnitsHeader(text: texts.unitCellCountLabel),
          if (counts.length == 1)
            Padding(
              key: const Key('onlyCount'),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                texts.unitCellCount(counts.single),
                style: theme.textTheme.bodyLarge,
              ),
            )
          else
            RadioGroup<int>(
              groupValue: model.count,
              onChanged: model.chooseCount,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final n in counts)
                    RadioListTile<int>(
                      key: ValueKey('count:$n'),
                      value: n,
                      title: Text(texts.unitCellCount(n)),
                    ),
                ],
              ),
            ),
          if (options.isNotEmpty) ...[
            UnitsHeader(text: texts.unitOptionsLabel),
            for (final option in options) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  optionName(context, texts, option.key, option.name),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              RadioGroup<bool>(
                groupValue: model.fitted(option.key),
                onChanged: (fitted) => model.chooseOption(option.key, fitted),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RadioListTile<bool>(
                      key: ValueKey('option:${option.key}:fitted'),
                      value: true,
                      title: Text(texts.unitOptionFitted),
                    ),
                    RadioListTile<bool>(
                      key: ValueKey('option:${option.key}:notFitted'),
                      value: false,
                      title: Text(texts.unitOptionNotFitted),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
        const SizedBox(height: 16),
        WideButton(
          key: const Key('saveUnit'),
          label: texts.unitSave,
          filled: true,
          onPressed: () => unawaited(_save()),
        ),
        OutcomeNotice(
          key: const Key('saveOutcome'),
          text: outcomeText(
            texts,
            model.outcome,
            // The count of a unit below an installed cell: the shared
            // sentence speaks of a position (map I, A6).
            refusal: (refusal) => refusal == DiverRefusal.cellBeyondCount
                ? texts.unitCountBelowCell
                : null,
          ),
        ),
      ],
    );
  }
}
