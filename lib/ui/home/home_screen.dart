import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/format/format_model.dart' show ListKind;
import '../../data/format/format_values.dart';
import '../../data/repositories/catalogue_repository.dart';
import '../../data/repositories/units_repository.dart';
import '../../data/settings/shell_choices.dart';
import '../../data/settings/shell_settings.dart';
import '../../l10n/app_localizations.dart';
import '../../navigation/app_navigation.dart';
import '../../theme/field_sizes.dart';
import '../../theme/warning_level_colours.dart';
import '../../widgets/cell_age/cell_age_warnings.dart';
import '../common/draft_notice.dart';
import '../common/localized_text.dart';
import '../common/notice_box.dart';
import '../common/reading_body.dart';
import '../common/translation_notice.dart';
import 'home_view_model.dart';

/// The home screen ([HomeViewModel]):
///
/// 1. the notice on translations, when the application follows the
///    language of the phone into Spanish, German or Polish and the diver has
///    not hidden it (text TX9; decision D44 (k));
/// 2. the units of the diver that are not archived, the default unit first
///    (decision D44 (i)), each on a card that opens its screen: its name, its
///    model, "Default unit", the draft notice when its model is not
///    validated (decision D44 (d)), and under it, by position, the warnings
///    of the age of each installed cell that has one ([CellAgeWarnings]), or
///    a neutral line for a position with no cell (decision D44 (f));
/// 3. a button to add a unit (decision D44 (c));
/// 4. the models and the checklists that the application ships, which open
///    nothing yet (decision D44 (b)).
///
/// It never offers to start a checklist (milestone M5), never shows an
/// archived unit, a removed cell or a level left open by a draft sheet, and
/// judges nothing. The archived units are reached from the settings
/// (decision D44 (j)). When the data cannot be opened, the
/// `DataFailureView` stands in its place; when it cannot be read, a text
/// and a button "Try again" (decision D44 (e)).
///
/// Built with `Scaffold` and `SafeArea` (rule R8.14 of
/// `docs/step-5/research/uiux.md`).
class HomeScreen extends StatelessWidget {
  /// Creates the home screen.
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final model = context.watch<HomeViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: Text(texts.applicationName),
        actions: [
          IconButton(
            key: const Key('openSettings'),
            icon: const Icon(Icons.settings_outlined),
            tooltip: texts.homeOpenSettings,
            onPressed: () => unawaited(AppNavigation.openSettings(context)),
          ),
        ],
      ),
      body: SafeArea(
        child: ReadingBody<HomeView>(
          state: model.state,
          loading: texts.homeLoading,
          readFailed: texts.homeReadFailed,
          onRetry: () => unawaited(model.retry()),
          ready: (context, view) => _HomeList(view: view),
        ),
      ),
    );
  }
}

class _HomeList extends StatelessWidget {
  const _HomeList({required this.view});

  final HomeView view;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        const _TranslationNotice(),
        _Header(text: texts.homeUnitsHeader),
        if (view.units.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(texts.homeNoUnit, style: theme.textTheme.bodyLarge),
          ),
        for (final unit in view.units)
          _UnitCard(
            key: ValueKey('unit:${unit.unit.id}'),
            unit: unit,
            isDefault: unit.unit.id == view.defaultUnitId,
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: view.units.isEmpty
              ? FilledButton(
                  key: const Key('addUnit'),
                  onPressed: () =>
                      unawaited(AppNavigation.openNewUnit(context)),
                  child: Text(texts.homeAddUnit),
                )
              : OutlinedButton(
                  key: const Key('addUnit'),
                  onPressed: () =>
                      unawaited(AppNavigation.openNewUnit(context)),
                  child: Text(texts.homeAddUnit),
                ),
        ),
        _Header(text: texts.homeChecklistsHeader),
        if (view.models.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(texts.homeEmpty, style: theme.textTheme.bodyLarge),
          ),
        for (final m in view.models)
          _ModelSection(key: ValueKey('model:${m.modelKey}'), model: m),
      ],
    );
  }
}

/// A heading of the home screen.
class _Header extends StatelessWidget {
  const _Header({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    ),
  );
}

/// The notice on translations (text TX9 of docs/content/app-texts.md,
/// REQUIREMENTS.md, "Languages": "the application says in those languages
/// that the translation was not checked by a human diver"): shown when the
/// application follows the language of the phone and that language is one
/// of [translationNoticeLanguages], until the diver hides it; a diver who
/// chose the language in the settings read the line under the choice there
/// (decision D44 (k)). Blue, the colours of an info, with no word of a level
/// (TX9, "Shown": "the toast is blue"). Hidden at once, for ever, also after
/// a change of language (decision D40 (m)); when the choice could not be
/// kept, it stays hidden until the application closes (decision D43 (i)).
class _TranslationNotice extends StatelessWidget {
  const _TranslationNotice();

  @override
  Widget build(BuildContext context) {
    final followsPhone = context.select<ShellSettings, bool>(
      (shell) => shell.language == LanguageChoice.phone,
    );
    final dismissed = context.select<ShellSettings, bool>(
      (shell) => shell.translationNoticeDismissed,
    );
    final language = Localizations.localeOf(context).languageCode;
    if (!followsPhone ||
        dismissed ||
        !translationNoticeLanguages.contains(language)) {
      return const SizedBox.shrink();
    }
    final texts = AppLocalizations.of(context);
    return NoticeBox(
      key: const Key('translationNotice'),
      style: Theme.of(context).extension<WarningLevelColours>()!.info,
      text: texts.translationNotice,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      action: TextButton(
        // The choice is drawn from the settings, never from the end of the
        // call (decision D45 (b)).
        onPressed: () =>
            unawaited(context.read<ShellSettings>().dismissTranslationNotice()),
        child: Text(texts.translationNoticeHide),
      ),
    );
  }
}

/// One unit: a card that opens its screen.
class _UnitCard extends StatelessWidget {
  const _UnitCard({super.key, required this.unit, required this.isDefault});

  final UnitToday unit;
  final bool isDefault;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final summary = unit.unit;
    final modelName = switch (summary.modelName) {
      null => texts.homeModelNotReadable,
      Known(:final value) => inLanguage(context, value, null),
      Undecided() => texts.homeNameNotDecided,
    };
    return Card.outlined(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      clipBehavior: Clip.antiAlias,
      // One node for the screen reader: the touch and everything the card
      // says, the words of the levels included (rule R3.21).
      child: MergeSemantics(
        child: InkWell(
          onTap: () => unawaited(AppNavigation.openUnit(context, summary.id)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              summary.name,
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(modelName, style: theme.textTheme.bodyLarge),
                            if (isDefault)
                              Text(
                                texts.homeDefaultUnit,
                                key: const Key('defaultUnit'),
                                style: theme.textTheme.labelLarge,
                              ),
                          ],
                        ),
                      ),
                      const ExcludeSemantics(child: Icon(Icons.chevron_right)),
                    ],
                  ),
                ),
                if (summary.showsDraftNotice)
                  const DraftNotice(key: Key('unitDraftNotice')),
                for (final position in unit.positions)
                  ..._position(context, texts, position),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _position(
    BuildContext context,
    AppLocalizations texts,
    PositionToday position,
  ) {
    final theme = Theme.of(context);
    if (position.cells.isEmpty) {
      return [
        Padding(
          key: ValueKey('notEntered:${position.position}'),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            texts.homeCellNotEntered(position.position),
            style: theme.textTheme.bodyLarge,
          ),
        ),
      ];
    }
    return [
      for (final cell in position.cells)
        if (CellAgeWarnings.showsAnything(cell.age, CellAgeMode.home)) ...[
          Padding(
            key: ValueKey('cell:${cell.cell.id}'),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              texts.homeCellLine(
                position.position,
                _typeName(context, texts, cell.cell),
              ),
              style: theme.textTheme.titleSmall,
            ),
          ),
          CellAgeWarnings(
            age: cell.age,
            dates: cell.dates,
            mode: CellAgeMode.home,
          ),
        ],
    ];
  }

  static String _typeName(
    BuildContext context,
    AppLocalizations texts,
    CellView cell,
  ) => switch (cell.typeName) {
    null => texts.homeCellTypeNotShipped,
    Known(:final value) => inLanguage(context, value, null),
    Undecided() => texts.homeNameNotDecided,
  };
}

/// One model: its name, its draft notice, its lists.
class _ModelSection extends StatelessWidget {
  const _ModelSection({super.key, required this.model});

  final CatalogueModel model;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = model.name.valueOrNull;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Semantics(
              header: true,
              child: Text(
                name == null
                    ? texts.homeNameNotDecided
                    : inLanguage(context, name, model.defaultLanguage),
                style: theme.textTheme.titleMedium,
              ),
            ),
          ),
          // Computed by the repository: unless the model, the cell types and
          // the application texts files are all sealed.
          if (model.showsDraftNotice)
            const DraftNotice(key: Key('draftNotice')),
          for (final list in model.lists)
            _ListRow(list: list, defaultLanguage: model.defaultLanguage),
        ],
      ),
    );
  }
}

/// One list of a model, by its title, with what kind of list it is. It
/// opens nothing until milestone M5 (decision D44 (b)).
class _ListRow extends StatelessWidget {
  const _ListRow({required this.list, required this.defaultLanguage});

  final CatalogueList list;
  final String defaultLanguage;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final sizes = Theme.of(context).extension<FieldSizes>()!;
    final title = list.title.valueOrNull;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: sizes.minimumTouchTarget),
      child: ListTile(
        title: Text(
          title == null
              ? texts.homeTitleNotDecided
              : inLanguage(context, title, defaultLanguage),
        ),
        subtitle: Text(switch (list.kind.valueOrNull) {
          ListKind.checklist => texts.homeKindChecklist,
          ListKind.reminder => texts.homeKindReminder,
          null => texts.homeKindNotDecided,
        }),
      ),
    );
  }
}
