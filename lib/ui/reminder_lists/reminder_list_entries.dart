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
import '../../core/time/clock.dart';
import '../../data/format/format_values.dart';
import '../../data/repositories/catalogue_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../navigation/routes/reminder_list_routes.dart';
import '../../startup/application_data.dart';
import '../common/localized_text.dart';
import '../common/notice_box.dart';
import '../common/reading_view_model.dart';
import '../home/home_screen.dart' show RunEntryButton;
import '../units/units_parts.dart' show UnitsHeader;
import 'free_timer.dart';
import 'reminder_list_content.dart';
import 'reminder_list_view_models.dart';

/// The rows of the screen of a unit that open its reminder lists
/// (REQUIREMENTS.md, line 100: "it can be shown at any time from the
/// unit"): under the heading of the reminder lists, one row per reminder
/// list of its model, by its title, in the order of the file; a touch opens
/// that list ([ReminderListRoutes.openReminderList]). Also on an archived
/// unit, and while a checklist is in progress: reading a reminder changes
/// nothing. NOTHING at all, no heading either, while the lists are read and
/// when the model has none: the screen of such a unit is as it was.
///
/// Nothing opens while a write of the screen of the unit runs ([busy]).
class UnitReminderLists extends StatelessWidget {
  /// The rows of the unit [unitId].
  const UnitReminderLists({
    super.key,
    required this.unitId,
    required this.busy,
  });

  /// The unit.
  final int unitId;

  /// Whether a write of the screen of the unit runs.
  final bool busy;

  @override
  Widget build(BuildContext context) =>
      ChangeNotifierProvider<UnitReminderListsViewModel>(
        create: (context) {
          final model = UnitReminderListsViewModel(
            data: context.read<ApplicationData>(),
            diver: context.read<DiverData>(),
            unitId: unitId,
            day: context.read<AppDay>(),
            log: context.read<AppLog>(),
          );
          unawaited(model.start());
          return model;
        },
        child: _UnitReminderListsBody(unitId: unitId, busy: busy),
      );
}

class _UnitReminderListsBody extends StatelessWidget {
  const _UnitReminderListsBody({required this.unitId, required this.busy});

  final int unitId;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final model = context.watch<UnitReminderListsViewModel>();
    return switch (model.state) {
      ScreenReady(data: final lists?) when lists.isNotEmpty => Column(
        key: const Key('unitReminderLists'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UnitsHeader(text: texts.reminderListsHeader),
          for (final list in lists)
            RunEntryButton(
              key: ValueKey('openReminderList.${list.definitionId}'),
              label: _titleOf(context, texts, list),
              onPressed: busy
                  ? null
                  : () => unawaited(
                      ReminderListRoutes.openReminderList(
                        context,
                        definitionId: list.definitionId,
                        unitId: unitId,
                      ),
                    ),
            ),
        ],
      ),
      ScreenReadFailed() => _ReadFailed(onRetry: model.retry),
      // Read, none, or the unit gone (its screen says so), or loading, or
      // the data not opened (the screen of the unit says so).
      _ => const SizedBox.shrink(),
    };
  }
}

/// The title of [list], or the line of a title not decided.
String _titleOf(
  BuildContext context,
  AppLocalizations texts,
  ReminderList list,
) => switch (list.title) {
  Known(:final value) => inLanguage(context, value, list.defaultLanguage),
  Undecided() => texts.homeTitleNotDecided,
};

/// The reminder lists shown IN PLACE after the completion of the run
/// [runId] (REQUIREMENTS.md, line 100: "It is shown after the checklist is
/// completed"; decision D90 (a)): each reminder list whose lists followed
/// name the completed list, its title as a heading and its rows as text,
/// with no touch needed to read them (line 100: "divers are fully equipped
/// and may not have their phone with them, and gloves can prevent the use
/// of a touch screen."), then ONE timer ([FreeTimer]) under them; above the
/// first list, room and a line that set the lists apart from the closing
/// lines (decision D93, G2 (3)). Nothing
/// when no reminder list follows the list (the read says so: none after an
/// abort, a cancel, or a run that is not completed), and nothing while they
/// are read.
class RemindersAfterCompletion extends StatefulWidget {
  /// The reminder lists after the completion of the run [runId]; the timer
  /// reads [now].
  const RemindersAfterCompletion({
    super.key,
    required this.runId,
    this.now = systemNow,
  });

  /// The completed run.
  final int runId;

  /// The clock of the timer.
  final Now now;

  @override
  State<RemindersAfterCompletion> createState() =>
      _RemindersAfterCompletionState();
}

class _RemindersAfterCompletionState extends State<RemindersAfterCompletion> {
  late final RemindersAfterCompletionViewModel _model;

  @override
  void initState() {
    super.initState();
    _model = RemindersAfterCompletionViewModel(
      data: context.read<ApplicationData>(),
      diver: context.read<DiverData>(),
      runId: widget.runId,
      day: context.read<AppDay>(),
      log: context.read<AppLog>(),
    )..addListener(_changed);
    unawaited(_model.start());
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _model
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => switch (_model.state) {
    ScreenReady(:final data) when data.isNotEmpty => Column(
      key: const Key('remindersAfterCompletion'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Room and a line above the first list, so that its title never
        // reads as a third closing line (decision D93, G2 (3); review of
        // wave 2, task E, "Should" 6). The closing lines stay first and as
        // they are; with no reminder list nothing here is drawn.
        const Padding(
          key: Key('remindersAfterCompletionDivider'),
          padding: EdgeInsets.only(top: 24, bottom: 8),
          child: Divider(height: 1, thickness: 1),
        ),
        // The screen after a completion already leaves its room on the
        // sides.
        for (final list in data) ReminderListContent(list: list, inset: 0),
        FreeTimer(now: widget.now, inset: 0),
      ],
    ),
    ScreenReadFailed() => _ReadFailed(onRetry: _model.retry),
    _ => const SizedBox.shrink(),
  };
}

/// The reminder lists could not be read: said, with "Try again".
class _ReadFailed extends StatelessWidget {
  const _ReadFailed({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      key: const Key('reminderListsReadFailed'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NoticeBox(text: texts.reminderListsReadFailed),
        RunEntryButton(
          label: texts.commonTryAgain,
          onPressed: () => unawaited(onRetry()),
        ),
      ],
    );
  }
}
