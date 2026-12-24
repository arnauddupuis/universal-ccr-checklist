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

import '../../l10n/app_localizations.dart';
import 'closing_texts.dart';

/// Shows, at the first touch of the big button, the steps whose timer
/// still runs (decision D66 (a): "a completion asked while a timer still
/// runs asks first"): which step's timer runs, one sentence that says that
/// a test stopped before its duration is recorded as stopped, and two
/// choices on separate rows (rule R1.5 of docs/step-5/research/uiux.md).
/// Gives true for "Stop the timer and continue", false for "Back to the
/// checklist". A touch outside chooses nothing and stays (rule R4.5).
Future<bool> showRunningTimersDialog(
  BuildContext context, {
  required List<String> steps,
}) async =>
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => RunningTimersDialog(steps: steps),
    ) ??
    false;

/// The dialog of [showRunningTimersDialog].
class RunningTimersDialog extends StatelessWidget {
  /// The steps [steps] whose timer runs, named as the list names them.
  const RunningTimersDialog({super.key, required this.steps});

  /// The steps, by their number and their text.
  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final sizes = closingSizes(context);
    final theme = Theme.of(context);
    return Dialog(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: Text(
                texts.closingTimersRunningTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(height: 16),
            for (final step in steps) ClosingLine(step),
            ClosingLine(texts.closingTimersRunningLine),
            SizedBox(height: sizes.opposedActionSpacing),
            ClosingButton(
              key: const Key('closingTimersStop'),
              text: texts.closingTimersStop,
              onPressed: () => Navigator.of(context).pop(true),
              prominent: true,
              height: sizes.runScreenTouchTarget,
            ),
            SizedBox(height: sizes.opposedActionSpacing),
            ClosingButton(
              key: const Key('closingTimersBack'),
              text: texts.closingTimersBack,
              onPressed: () => Navigator.of(context).pop(false),
              prominent: false,
              height: sizes.runScreenTouchTarget,
            ),
          ],
        ),
      ),
    );
  }
}
