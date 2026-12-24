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
import '../../data/repositories/catalogue_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../startup/application_data.dart';
import '../common/reading_body.dart';
import '../common/screen_bar.dart';
import 'free_timer.dart';
import 'reminder_list_content.dart';
import 'reminder_list_view_models.dart';

/// The screen of ONE reminder list (REQUIREMENTS.md, line 100: "A reminder
/// list is text only in the first version: it has no ticks and nothing is
/// recorded for it. [...] it can be shown at any time from the unit. A timer
/// is offered with the reminders, as a general tool: the diver can start it
/// from the reminder screen, it is not tied to a step and nothing is
/// recorded."), opened from a row of the screen of a unit, at any time:
/// also on an archived unit, and while a checklist is in progress.
///
/// From top to bottom: the title of the list, the notice of a draft when
/// its model is not validated, every section and row as text
/// ([ReminderListContent]: no tick, no field, nothing folded), then the
/// timer ([FreeTimer]). Nothing on it is written.
///
/// Built with `Scaffold`, the shared [ScreenBar] and `SafeArea` (rule R8.14
/// of `docs/step-5/research/uiux.md`), as the screens of milestone M4.
class ReminderListScreen extends StatefulWidget {
  /// The reminder list of the stored definition [definitionId], for the
  /// unit [unitId]; its timer reads [now].
  const ReminderListScreen({
    super.key,
    required this.definitionId,
    required this.unitId,
    this.now = systemNow,
  });

  /// The stored definition of the list.
  final int definitionId;

  /// The unit it is shown for.
  final int unitId;

  /// The clock of its timer.
  final Now now;

  @override
  State<ReminderListScreen> createState() => _ReminderListScreenState();
}

class _ReminderListScreenState extends State<ReminderListScreen> {
  late final ReminderListViewModel _model;

  @override
  void initState() {
    super.initState();
    _model = ReminderListViewModel(
      data: context.read<ApplicationData>(),
      diver: context.read<DiverData>(),
      definitionId: widget.definitionId,
      unitId: widget.unitId,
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
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Scaffold(
      appBar: ScreenBar(
        title: texts.reminderListScreenTitle,
        titleKey: const Key('reminderListScreenTitle'),
      ),
      // The list ends above the navigation bar of the system (decision D72
      // (d)).
      body: SafeArea(
        child: ReadingBody<ReminderList?>(
          state: _model.state,
          loading: texts.reminderListLoading,
          readFailed: texts.reminderListReadFailed,
          gone: texts.reminderListGone,
          onRetry: () => unawaited(_model.retry()),
          ready: (context, list) => list == null
              ? GoneView(text: texts.reminderListGone)
              // One scroll view that builds all of it: the timer is never
              // dropped (and its time lost) when it is scrolled out of view.
              : SingleChildScrollView(
                  key: const Key('reminderListView'),
                  padding: const EdgeInsets.only(bottom: 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ReminderListContent(list: list),
                      FreeTimer(now: widget.now),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
