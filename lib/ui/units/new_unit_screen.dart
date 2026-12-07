import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates/app_day.dart';
import '../../core/log/app_log.dart';
import '../../data/repositories/catalogue_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../navigation/routes/units_routes.dart';
import '../../startup/application_data.dart';
import '../common/draft_notice.dart';
import '../common/localized_text.dart';
import '../common/reading_body.dart';
import '../common/screen_bar.dart';
import 'new_unit_view_model.dart';
import 'units_parts.dart';

/// The creation of a unit (route `UnitsRoutes.newUnit`), with its own
/// [NewUnitViewModel].
///
/// From top to bottom: the models that the application ships, each with the
/// draft notice when it is not validated (decision D44 (u)), a model whose
/// numbers of cells are not decided being shown with no choice; the name;
/// the number of cells of the model chosen, a plain line when it allows
/// one; an explicit answer for each of its hardware options (decision D44
/// (v)); then "Create the unit". What is missing is said under its field,
/// a refusal under the button, both in a neutral style (decision D44 (ad)).
/// Once the unit is created, its screen takes the place of this one. Back
/// with input asks first (decision D44 (z)).
class NewUnitScreen extends StatelessWidget {
  /// The creation of a unit.
  const NewUnitScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      ChangeNotifierProvider<NewUnitViewModel>(
        create: (context) {
          final model = NewUnitViewModel(
            data: context.read<ApplicationData>(),
            diver: context.read<DiverData>(),
            day: context.read<AppDay>(),
            log: context.read<AppLog>(),
          );
          unawaited(model.start());
          return model;
        },
        child: const _NewUnitPage(),
      );
}

class _NewUnitPage extends StatelessWidget {
  const _NewUnitPage();

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final model = context.watch<NewUnitViewModel>();
    return UnsavedFormGuard(
      dirty: model.dirty,
      child: Scaffold(
        appBar: ScreenBar(
          title: texts.homeAddUnit,
          titleKey: const Key('newUnitTitle'),
        ),
        body: SafeArea(
          child: ReadingBody<List<CatalogueModel>>(
            state: model.state,
            loading: texts.unitLoading,
            readFailed: texts.unitModelsReadFailed,
            onRetry: () => unawaited(model.retry()),
            ready: (context, models) => _NewUnitForm(models: models),
          ),
        ),
      ),
    );
  }
}

class _NewUnitForm extends StatefulWidget {
  const _NewUnitForm({required this.models});

  final List<CatalogueModel> models;

  @override
  State<_NewUnitForm> createState() => _NewUnitFormState();
}

class _NewUnitFormState extends State<_NewUnitForm> {
  final TextEditingController _name = TextEditingController();
  final FocusNode _nameFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _name.text = context.read<NewUnitViewModel>().name;
    _nameFocus.addListener(_focusChanged);
  }

  void _focusChanged() {
    if (!_nameFocus.hasFocus) context.read<NewUnitViewModel>().leftName();
  }

  @override
  void dispose() {
    _nameFocus.removeListener(_focusChanged);
    _nameFocus.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final navigator = Navigator.of(context);
    final id = await context.read<NewUnitViewModel>().create();
    if (id != null && navigator.mounted) {
      unawaited(UnitsRoutes.replaceWithUnit(navigator, id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final model = context.watch<NewUnitViewModel>();
    final chosen = model.model;
    final count = model.count;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        UnitsHeader(text: texts.unitModelLabel),
        if (widget.models.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(texts.unitNoModel, style: theme.textTheme.bodyLarge),
          ),
        RadioGroup<String>(
          groupValue: chosen?.modelKey,
          onChanged: model.chooseModel,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final m in widget.models) ..._modelRows(context, texts, m),
            ],
          ),
        ),
        if (model.modelMissing) FieldMessage(text: texts.unitChooseModel),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            key: const Key('unitName'),
            controller: _name,
            focusNode: _nameFocus,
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
        if (chosen != null) ...[
          UnitsHeader(text: texts.unitCellCountLabel),
          if (NewUnitViewModel.countsOf(chosen).length == 1)
            Padding(
              key: const Key('onlyCount'),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                texts.unitCellCount(NewUnitViewModel.countsOf(chosen).single),
                style: theme.textTheme.bodyLarge,
              ),
            )
          else
            RadioGroup<int>(
              groupValue: count,
              onChanged: model.chooseCount,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final n in NewUnitViewModel.countsOf(chosen))
                    RadioListTile<int>(
                      key: ValueKey('count:$n'),
                      value: n,
                      title: Text(texts.unitCellCount(n)),
                    ),
                ],
              ),
            ),
          if (model.countMissing) FieldMessage(text: texts.unitChooseCount),
          if (chosen.hardwareOptions.isNotEmpty) ...[
            UnitsHeader(text: texts.unitOptionsLabel),
            for (final option in chosen.hardwareOptions) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  optionName(context, texts, option.id, option.name),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              RadioGroup<bool>(
                groupValue: model.answer(option.id),
                onChanged: (fitted) => model.answerOption(option.id, fitted),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RadioListTile<bool>(
                      key: ValueKey('option:${option.id}:fitted'),
                      value: true,
                      title: Text(texts.unitOptionFitted),
                    ),
                    RadioListTile<bool>(
                      key: ValueKey('option:${option.id}:notFitted'),
                      value: false,
                      title: Text(texts.unitOptionNotFitted),
                    ),
                  ],
                ),
              ),
              if (model.optionMissing(option.id))
                FieldMessage(text: texts.unitChooseOption),
            ],
          ],
        ],
        const SizedBox(height: 16),
        WideButton(
          key: const Key('createUnit'),
          label: texts.unitCreate,
          filled: true,
          onPressed: () => unawaited(_create()),
        ),
        OutcomeNotice(
          key: const Key('createOutcome'),
          text: outcomeText(texts, model.outcome),
        ),
      ],
    );
  }

  List<Widget> _modelRows(
    BuildContext context,
    AppLocalizations texts,
    CatalogueModel m,
  ) {
    final name = m.name.valueOrNull;
    final title = Text(
      name == null
          ? texts.homeNameNotDecided
          : inLanguage(context, name, m.defaultLanguage),
    );
    return [
      if (NewUnitViewModel.choosable(m))
        RadioListTile<String>(
          key: ValueKey('newUnitModel:${m.modelKey}'),
          value: m.modelKey,
          title: title,
        )
      else
        ListTile(
          key: ValueKey('newUnitModel:${m.modelKey}'),
          title: title,
          subtitle: m.cellsAllowed.isEmpty
              ? Text(texts.unitCellsNotDecided)
              : null,
        ),
      // Computed by the repository, never by the screen (decision D44 (u)).
      if (m.showsDraftNotice)
        DraftNotice(key: ValueKey('draftNotice:${m.modelKey}')),
    ];
  }
}
