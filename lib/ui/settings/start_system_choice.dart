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

import 'package:material_ui/material_ui.dart';

import '../../core/log/app_log.dart';
import '../../data/repositories/diver_settings_repository.dart'
    show MeasurementSystem;
import '../../l10n/app_localizations.dart';
import '../../startup/application_data.dart';
import '../../theme/field_sizes.dart';
import '../common/write_outcome.dart';

// The choice of Metric or Imperial that a start asks first while the
// setting is not chosen (decision D65 (f)), kept with the settings
// (decision D66 (c): "the choice moves into a helper of lib/ui/settings and
// the check returns to folders"): the screens that start a checklist hold
// the choice without naming the setting (test/ui/settings/
// measurement_setting_readers_test.dart).

/// Metric or Imperial, as the diver chose it before a start.
final class StartSystemChoice {
  /// The choice of [system].
  const StartSystemChoice(this.system);

  /// What the diver chose.
  final MeasurementSystem system;
}

/// Whether Metric or Imperial is chosen in the settings of [diver]:
/// `WriteDone(true)` or `WriteDone(false)`, or the read did not succeed
/// (logged to [log]).
Future<WriteOutcome<bool>> readStartSystemChosen(DiverData diver, AppLog log) =>
    runWrite<bool>(
      () async =>
          (await (await diver.diverSettings()).read()).measurementSystem !=
          null,
      log: log,
      failure: 'The settings could not be read before a start',
    );

/// Saves [choice] in the settings of [diver]; a failure is logged to [log].
Future<WriteOutcome<void>> saveStartSystemChoice(
  DiverData diver,
  StartSystemChoice choice,
  AppLog log,
) => runWrite<void>(
  () async => (await diver.diverSettings()).setMeasurementSystem(choice.system),
  log: log,
  failure: 'Metric or Imperial could not be saved before a start',
);

/// Asks the diver to choose Metric or Imperial before the first checklist
/// ([chooseMeasurementSystem]); null when the diver leaves.
Future<StartSystemChoice?> chooseStartSystem(BuildContext context) async {
  final system = await chooseMeasurementSystem(context);
  return system == null ? null : StartSystemChoice(system);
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
