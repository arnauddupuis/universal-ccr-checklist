import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/format/format_model.dart' show ListKind;
import '../../data/repositories/catalogue_repository.dart';
import '../../data/repositories/diver_settings_repository.dart'
    show MeasurementSystem;
import '../../data/repositories/runs_repository.dart';
import '../../data/repositories/units_repository.dart';
import '../../data/settings/shell_choices.dart';
import '../../data/settings/shell_settings.dart';
import '../../l10n/app_localizations.dart';
import '../../navigation/app_navigation.dart';
import '../../navigation/route_arguments.dart';
import '../../navigation/routes/run_routes.dart';
import '../../navigation/run_openings.dart';
import '../../theme/field_sizes.dart';
import '../../theme/warning_level_colours.dart';
import '../../widgets/cell_age/unit_positions.dart';
import '../common/draft_notice.dart';
import '../common/localized_text.dart';
import '../common/notice_box.dart';
import '../common/reading_body.dart';
import '../common/reading_view_model.dart';
import '../common/screen_bar.dart';
import '../common/translation_notice.dart';
import '../disclaimer/disclaimer_view_model.dart';
import '../units/units_parts.dart' show OutcomeNotice;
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
/// The checklists (task E of the trip build; REQUIREMENTS.md, lines 167 and
/// 168): while a checklist is in progress, a row at the top names it and
/// opens it ("Continue"), and nothing can be started; otherwise, under the
/// card of the default unit, one button "Start" per list that the runs
/// repository says can be started on it, which starts the checklist and
/// opens it at once (no screen of its own). A refusal of a start is said
/// under the button that caused it, with what to do. At the first read of
/// each start of the process, once the disclaimer is accepted, the
/// checklist in progress is opened ([HomeViewModel.takeLaunchRun]), unless
/// its screen is already on top (the touch on a timer alert that launched
/// the application opened it).
///
/// It never shows an archived unit, a removed cell or a level left open by
/// a draft sheet, and judges nothing. The archived units are reached from the settings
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
    return _LaunchOpener(
      child: Scaffold(
        // The name under the icon (REQUIREMENTS.md, "Name"), which holds on
        // two lines at the largest text size (decision D53 (g)).
        appBar: ScreenBar(
          title: texts.homeTitle,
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
      ),
    );
  }
}

/// Opens the checklist in progress ONCE at the start of the process (map
/// of M5, C.3 and F.1 (7)): after the first ready read of the home screen,
/// once the application is shown (never under the disclaimer), through
/// [openRunUnlessOnTop], so that a screen of that run already on top (the
/// touch on a timer alert that launched the application) is not opened a
/// second time.
class _LaunchOpener extends StatefulWidget {
  const _LaunchOpener({required this.child});

  final Widget child;

  @override
  State<_LaunchOpener> createState() => _LaunchOpenerState();
}

class _LaunchOpenerState extends State<_LaunchOpener> {
  bool _asked = false;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<HomeViewModel>();
    final accepted = context.select<DisclaimerViewModel, bool>(
      (d) => d.status == DisclaimerStatus.accepted,
    );
    final loaded = context.select<ShellSettings, bool>((s) => s.loaded);
    if (accepted &&
        loaded &&
        !_asked &&
        !model.launchTaken &&
        model.state is ScreenReady<HomeView>) {
      _asked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _asked = false;
        if (!mounted) return;
        final head = model.takeLaunchRun();
        if (head == null) return;
        openRunUnlessOnTop(Navigator.of(context), RunRoute(head.runId));
      });
    }
    return widget.child;
  }
}

class _HomeList extends StatelessWidget {
  const _HomeList({required this.view});

  final HomeView view;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final model = context.watch<HomeViewModel>();
    final running = view.running;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        if (running != null)
          RunInProgressRow(key: const Key('runInProgress'), head: running),
        const _TranslationNotice(),
        _Header(text: texts.homeUnitsHeader),
        if (view.units.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(texts.homeNoUnit, style: theme.textTheme.bodyLarge),
          ),
        for (final unit in view.units) ...[
          _UnitCard(
            key: ValueKey('unit:${unit.unit.id}'),
            unit: unit,
            isDefault: unit.unit.id == view.defaultUnitId,
          ),
          // Only under the default unit, and only while no checklist is in
          // progress (REQUIREMENTS.md, lines 167 and 168).
          if (running == null &&
              unit.unit.id == view.defaultUnitId &&
              view.startable.isNotEmpty)
            RunStartRows(
              key: const Key('homeStarts'),
              model: model,
              unitId: unit.unit.id,
              unitName: unit.unit.name,
              lists: view.startable,
              busy: false,
              showCells: (context) =>
                  unawaited(AppNavigation.openUnit(context, unit.unit.id)),
              showCellsLabel: texts.runStartOpenUnit,
            ),
        ],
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
      // A node of its own: a heading never takes the lines under it.
      container: true,
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    ),
  );
}

/// The notice on translations (text TX9 of docs/content/app-texts.md,
/// REQUIREMENTS.md, "Languages": "the application says in those languages
/// that the translation was not checked by a human diver"): shown when the
/// application follows the language of the phone and that language is one
/// of `translationNoticeLanguages`, until the diver hides it; a diver who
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
    if (!followsPhone || dismissed || !saysTranslationNotChecked(language)) {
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
    void open() => unawaited(AppNavigation.openUnit(context, summary.id));
    final modelName = switch (summary.modelName) {
      null => texts.homeModelNotReadable,
      Known(:final value) => inLanguage(context, value, null),
      Undecided() => texts.homeNameNotDecided,
    };
    return Card.outlined(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      clipBehavior: Clip.antiAlias,
      // One target for the screen reader: a button whose touch says that it
      // opens the unit, and whose one label reads, in this order, the unit
      // (its name, its model, "Default unit", the draft notice), then each
      // position with its cell and the warnings of THAT cell, each with the
      // word of its level (rule R3.21; decision D51 (f)). The label is built
      // from the texts drawn; what is drawn under it is left out, so that
      // nothing is read twice or out of order.
      child: Semantics(
        container: true,
        button: true,
        label: [
          summary.name,
          modelName,
          if (isDefault) texts.homeDefaultUnit,
          if (summary.showsDraftNotice) texts.homeDraftNotice,
          ...UnitPositions.lines(context, unit.positions),
        ].join('\n'),
        onTapHint: texts.homeOpenUnit,
        onTap: open,
        excludeSemantics: true,
        child: InkWell(
          onTap: open,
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
                UnitPositions(positions: unit.positions),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
              // A node of its own: a heading never takes the lines under it.
              container: true,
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

// ------------------------------------------------------------ the runs
//
// The parts of the start of a checklist that the home screen and the
// screen of a unit share (task E of the trip build).

/// The title of the list of the run [head], from its own frozen copy:
/// "Checklist" when that copy cannot be read, never another title.
String runListTitle(BuildContext context, RunHead head) {
  final texts = AppLocalizations.of(context);
  return switch (head.listTitle) {
    null => texts.runTitle,
    Known(:final value) => inLanguage(context, value, head.listLanguage),
    Undecided() => texts.homeTitleNotDecided,
  };
}

/// The title of a list that can be started.
String startableTitle(BuildContext context, StartableList list) =>
    switch (list.title) {
      Known(:final value) => inLanguage(context, value, list.listLanguage),
      Undecided() => AppLocalizations.of(context).homeTitleNotDecided,
    };

/// A button of the whole width of its screen and of the height of a target
/// of the screens of a run (64 dp: rules R1.2 and R1.5 of
/// docs/step-5/research/uiux.md; the diver is at the water with wet hands),
/// alone on its row. While its write runs ([running]) it is disabled and
/// says [runningLabel], read so by the screen reader (decision D56 (e)).
class RunEntryButton extends StatelessWidget {
  /// The button [label]; [onPressed] null draws it disabled.
  const RunEntryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.filled = false,
    this.semanticsLabel,
    this.running = false,
    this.runningLabel,
  }) : assert(!running || runningLabel != null);

  /// What it does.
  final String label;

  /// What a touch does.
  final VoidCallback? onPressed;

  /// Whether it is the main action.
  final bool filled;

  /// What the screen reader reads in place of [label], or null.
  final String? semanticsLabel;

  /// Whether its write runs.
  final bool running;

  /// What it says while its write runs.
  final String? runningLabel;

  @override
  Widget build(BuildContext context) {
    final sizes = Theme.of(context).extension<FieldSizes>()!;
    final scheme = Theme.of(context).colorScheme;
    // While its write runs it takes no touch, but it is drawn in the colours
    // of a button that does, so that "Starting…" is read in the sun
    // (uiux R2.2), not in the faded colours of a disabled button.
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(double.infinity, sizes.runScreenTouchTarget),
      ),
      foregroundColor: running
          ? WidgetStatePropertyAll(filled ? scheme.onPrimary : scheme.primary)
          : null,
      backgroundColor: running && filled
          ? WidgetStatePropertyAll(scheme.primary)
          : null,
      side: running && !filled
          ? WidgetStatePropertyAll(BorderSide(color: scheme.outline))
          : null,
    );
    final Widget text = running
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ExcludeSemantics(child: Icon(Icons.hourglass_top)),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  runningLabel!,
                  key: const Key('runEntryRunning'),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          )
        : Text(
            label,
            textAlign: TextAlign.center,
            semanticsLabel: semanticsLabel,
          );
    final pressed = running ? null : onPressed;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: filled
          ? FilledButton(style: style, onPressed: pressed, child: text)
          : OutlinedButton(style: style, onPressed: pressed, child: text),
    );
  }
}

/// The checklist in progress at the top of the home screen: one line that
/// names it (the title of its list, its unit, its date), then "Continue the
/// checklist", which opens it where it was left (REQUIREMENTS.md, line 169:
/// "it reopens where it was left": the run screen brings that row back
/// when it is opened with no row asked).
class RunInProgressRow extends StatelessWidget {
  /// The row of the run [head].
  const RunInProgressRow({super.key, required this.head});

  /// The run in progress.
  final RunHead head;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Semantics(
            container: true,
            child: Text(
              texts.runStartInProgress(
                runListTitle(context, head),
                head.unitName,
                head.date.format(),
              ),
              key: const Key('runInProgressLine'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        RunEntryButton(
          key: const Key('continueRun'),
          label: texts.runStartContinue,
          filled: true,
          onPressed: () => unawaited(RunRoutes.openRun(context, head.runId)),
        ),
      ],
    );
  }
}

/// One button "Start" per list of [lists] that can be started on the unit
/// [unitId] (decision D44 (z): actions as rows of full width), each with,
/// under it, what its last start said ([RunStartSaidBox]). While a start
/// runs, its button says so and no button starts anything (a second touch
/// starts nothing); [busy] disables them all (a write of the screen runs).
/// A start that is kept opens the run at once (map of M5, E.1: no screen of
/// its own).
class RunStartRows extends StatelessWidget {
  /// The starts of [lists] on the unit [unitId], named [unitName].
  const RunStartRows({
    super.key,
    required this.model,
    required this.unitId,
    required this.unitName,
    required this.lists,
    required this.busy,
    required this.showCells,
    required this.showCellsLabel,
  });

  /// The view model that starts.
  final RunStartWrites<Object?> model;

  /// The unit.
  final int unitId;

  /// Its name, which the screen reader reads with each button.
  final String unitName;

  /// The lists, in the order of the repository.
  final List<StartableList> lists;

  /// Whether another write of the screen runs.
  final bool busy;

  /// Brings the cells of the unit to the diver: opens the unit (home), or
  /// brings its positions into view (the screen of the unit).
  final void Function(BuildContext context) showCells;

  /// The label of the control of [showCells].
  final String showCellsLabel;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    // Under the choice of Metric or Imperial the rows stay as they were
    // drawn: the choice is modal, and the start takes no second touch
    // ([RunStartWrites.startList]).
    final starting = model.asking ? null : model.starting;
    final said = model.said;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final list in lists) ...[
          RunEntryButton(
            key: ValueKey('startList:${list.definitionId}'),
            label: texts.runStartList(startableTitle(context, list)),
            semanticsLabel: texts.runStartListOn(
              startableTitle(context, list),
              unitName,
            ),
            filled: true,
            running: starting == list.definitionId,
            runningLabel: texts.runStartStarting,
            onPressed: busy || starting != null
                ? null
                : () => unawaited(_start(context, list.definitionId)),
          ),
          if (said != null && said.definitionId == list.definitionId)
            RunStartSaidBox(
              key: ValueKey('startSaid:${list.definitionId}'),
              said: said,
              showCells: showCells,
              showCellsLabel: showCellsLabel,
            ),
        ],
      ],
    );
  }

  Future<void> _start(BuildContext context, int definitionId) async {
    final navigator = Navigator.of(context);
    final runId = await model.startList(
      unitId: unitId,
      definitionId: definitionId,
      chooseSystem: () => chooseMeasurementSystem(context),
    );
    if (runId != null && navigator.mounted) {
      unawaited(RunRoutes.openRun(navigator.context, runId));
    }
  }
}

/// What a start said, in place under its button, in the neutral style
/// (decision D44 (ad)), with the control of what to do: the checklist in
/// progress opens; the cells of the unit are shown.
class RunStartSaidBox extends StatelessWidget {
  /// The box of [said].
  const RunStartSaidBox({
    super.key,
    required this.said,
    required this.showCells,
    required this.showCellsLabel,
  });

  /// What the start said.
  final RunStartSaid said;

  /// Brings the cells of the unit to the diver.
  final void Function(BuildContext context) showCells;

  /// The label of the control of [showCells].
  final String showCellsLabel;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final shown = said;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutcomeNotice(text: runStartSaidText(context, shown)),
        if (shown case RunStartRefused(
          outcome: StartRefusedRunInProgress(:final running),
        ))
          RunEntryButton(
            key: const Key('openRunInProgress'),
            label: texts.runStartOpenInProgress,
            onPressed: () =>
                unawaited(RunRoutes.openRun(context, running.runId)),
          ),
        if (shown case RunStartRefused(outcome: RefusedCellsAtDate()))
          RunEntryButton(
            key: const Key('showCells'),
            label: showCellsLabel,
            onPressed: () => showCells(context),
          ),
      ],
    );
  }
}

/// The sentence of what a start said (decision D61 (a): the refusal says
/// why and what to do). A refusal for the cells names EACH position that
/// the repository gives and what is wrong there, in one sentence.
String runStartSaidText(BuildContext context, RunStartSaid said) {
  final texts = AppLocalizations.of(context);
  return switch (said) {
    RunStartNotSaved() => texts.commonWriteFailed,
    RunStartRefused(:final outcome, :final date) => switch (outcome) {
      StartRefusedRunInProgress(:final running) =>
        texts.runStartRefusedInProgress(
          running.unitName,
          runListTitle(context, running),
          running.date.format(),
        ),
      RefusedCellsAtDate(:final positions) => texts.runStartRefusedCells(
        date.format(),
        [
          for (final p in positions)
            switch (p) {
              RunNoCellAtPosition() => texts.runStartCellNone(p.position),
              RunCellsAtPosition(:final cellIds) => texts.runStartCellSeveral(
                p.position,
                cellIds.length,
              ),
              RunCellAtPosition() => texts.runStartCellOther(p.position),
            },
        ].join(', '),
      ),
      StartRefusedUnitArchived() => texts.runStartRefusedArchived,
      StartRefusedListRetired() => texts.runStartRefusedRetired,
      RunGone() => texts.runStartRefusedGone,
      // Never kept as a refusal: a run started is opened.
      RunStarted() => texts.commonWriteFailed,
    },
  };
}

/// Asks the diver to choose Metric or Imperial before the first checklist
/// (decision D65 (f): REQUIREMENTS.md, line 37, gives no default, and a
/// number typed before the choice would have to be typed again): one
/// sentence that says why, then the two choices in the words of the
/// settings, each a button of the height of a target of a run. Gives the
/// choice touched, or null when the diver leaves (back, or a touch outside):
/// nothing then starts.
Future<MeasurementSystem?> chooseMeasurementSystem(BuildContext context) async {
  if (!context.mounted) return null;
  final texts = AppLocalizations.of(context);
  final sizes = Theme.of(context).extension<FieldSizes>()!;
  final style = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(
      Size(double.infinity, sizes.runScreenTouchTarget),
    ),
  );
  return showDialog<MeasurementSystem>(
    context: context,
    builder: (context) => AlertDialog(
      key: const Key('startSystemDialog'),
      title: Text(texts.settingsMeasurementHeader),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(texts.runStartUnitsWhy),
            for (final system in MeasurementSystem.values) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                key: ValueKey('startSystem:${system.name}'),
                style: style,
                onPressed: () => Navigator.of(context).pop(system),
                child: Text(switch (system) {
                  MeasurementSystem.metric => texts.settingsMetric,
                  MeasurementSystem.imperial => texts.settingsImperial,
                }, textAlign: TextAlign.center),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
