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
import '../../navigation/app_navigation.dart';
import '../../startup/application_data.dart';
import '../common/reading_body.dart';
import '../common/reading_view_model.dart';
import '../common/screen_bar.dart';
import 'units_parts.dart';

/// The view model of the archived units: a list (`ReadingViewModel`), read
/// again when a unit or the shipped catalogue changes.
class ArchivedUnitsViewModel extends ReadingViewModel<List<UnitSummary>> {
  /// The archived units of [diver].
  ArchivedUnitsViewModel({
    required this.diver,
    required super.day,
    required super.log,
  });

  /// The diver's data.
  final DiverData diver;

  @override
  String get readFailure => 'The archived units could not be read';

  @override
  Future<Stream<DataChange>> changes() async => (await diver.units()).changes();

  @override
  bool concerns(DataChange change) =>
      change.areas.any({DataArea.units, DataArea.catalogue}.contains);

  @override
  Future<List<UnitSummary>> read(CalendarDate today) async =>
      (await diver.units()).archivedUnits();
}

/// The archived units (route `UnitsRoutes.archivedUnits`), reached from the
/// settings, beside the units of the diver (decision D44 (j)): each row
/// gives the name of a unit, its model and the day it was archived, and
/// opens its screen, where it can be brought back. A unit with recorded
/// checklists is archived, not deleted: it leaves the home screen and its
/// history stays (decision D40 (d)).
class ArchivedUnitsScreen extends StatelessWidget {
  /// The archived units.
  const ArchivedUnitsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      ChangeNotifierProvider<ArchivedUnitsViewModel>(
        create: (context) {
          final model = ArchivedUnitsViewModel(
            diver: context.read<DiverData>(),
            day: context.read<AppDay>(),
            log: context.read<AppLog>(),
          );
          unawaited(model.start());
          return model;
        },
        child: const _ArchivedUnitsPage(),
      );
}

class _ArchivedUnitsPage extends StatelessWidget {
  const _ArchivedUnitsPage();

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final model = context.watch<ArchivedUnitsViewModel>();
    return Scaffold(
      appBar: ScreenBar(
        title: texts.unitArchivedTitle,
        titleKey: const Key('archivedUnitsTitle'),
      ),
      body: SafeArea(
        child: ReadingBody<List<UnitSummary>>(
          state: model.state,
          loading: texts.unitLoading,
          readFailed: texts.unitArchivedReadFailed,
          onRetry: () => unawaited(model.retry()),
          ready: (context, units) => ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              if (units.isEmpty)
                Padding(
                  key: const Key('noArchivedUnit'),
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    texts.unitNoArchived,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              for (final unit in units)
                Semantics(
                  key: ValueKey('archivedUnit:${unit.id}'),
                  onTapHint: texts.homeOpenUnit,
                  child: ListTile(
                    title: Text(unit.name),
                    subtitle: Text(
                      [
                        unitModelName(context, texts, unit),
                        if (unit.archivedOn case final day?)
                          texts.unitArchivedOn(day.format()),
                      ].join('\n'),
                    ),
                    trailing: const ExcludeSemantics(
                      child: Icon(Icons.chevron_right),
                    ),
                    onTap: () =>
                        unawaited(AppNavigation.openUnit(context, unit.id)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
