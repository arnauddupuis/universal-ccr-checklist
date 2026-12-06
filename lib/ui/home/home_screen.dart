import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/format/format_model.dart';
import '../../data/format/format_values.dart';
import '../../data/repositories/catalogue_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/field_sizes.dart';
import '../../theme/warning_level_colours.dart';
import 'data_failure_view.dart';
import 'home_view_model.dart';

/// The home screen: what the installed application ships, read from the
/// database ([HomeViewModel]): each model, its draft notice when its sheet
/// is not sealed, and under it its lists by their titles. Touching a list
/// does nothing yet: the screens of a unit and of a run come with later
/// milestones. When the data cannot be opened, the [DataFailureView] stands
/// in its place.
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
      appBar: AppBar(title: Text(texts.applicationName)),
      body: SafeArea(
        child: switch (model.status) {
          HomeStatus.loading => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(texts.homeLoading, textAlign: TextAlign.center),
              ],
            ),
          ),
          HomeStatus.failed => const DataFailureView(),
          HomeStatus.ready when model.models.isEmpty => Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(texts.homeEmpty, textAlign: TextAlign.center),
            ),
          ),
          HomeStatus.ready => ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              for (final m in model.models)
                _ModelSection(key: ValueKey('model:${m.modelKey}'), model: m),
            ],
          ),
        },
      ),
    );
  }
}

/// [text] in the language of the application, or in the default language of
/// its file when it has no translation that may be shown (a file holds only
/// those: docs/step-7/checklist-format.md, "Texts and languages").
String _inLanguage(BuildContext context, LocalizedText text, String fallback) {
  final language = Localizations.localeOf(context).languageCode;
  return text.entries[language] ??
      text.entries[fallback] ??
      text.entries.values.first;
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
                    : _inLanguage(context, name, model.defaultLanguage),
                style: theme.textTheme.titleLarge,
              ),
            ),
          ),
          // Computed by the repository: unless the model, the cell types and
          // the application texts files are all sealed.
          if (model.showsDraftNotice) const _DraftNotice(),
          for (final list in model.lists)
            _ListRow(list: list, defaultLanguage: model.defaultLanguage),
        ],
      ),
    );
  }
}

/// The notice of a unit that Arnaud has not validated yet (REQUIREMENTS.md,
/// "Platform and distribution": "On a unit that I have not validated yet,
/// the application shows a visible notice, for example "Draft, not
/// validated: do not use it for a dive"").
class _DraftNotice extends StatelessWidget {
  const _DraftNotice();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.extension<WarningLevelColours>()!.warning;
    return Container(
      key: const Key('draftNotice'),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: style.container,
        border: Border(left: BorderSide(color: style.accent, width: 4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(child: Icon(style.icon, color: style.accent)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              AppLocalizations.of(context).homeDraftNotice,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: style.onContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One list of a model, by its title, with what kind of list it is.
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
              : _inLanguage(context, title, defaultLanguage),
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
