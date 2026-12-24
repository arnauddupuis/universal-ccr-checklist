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
import '../home/data_failure_view.dart';
import 'reading_view_model.dart';

/// The body of a screen that reads the diver's data, for each state of its
/// [ReadingViewModel]: a spinner with [loading] while the first read runs;
/// the [DataFailureView] when the data cannot be opened; [readFailed] and a
/// button "Try again" ([onRetry]) when a read failed; [gone] when the one
/// row that the screen reads is gone; [ready] with the data otherwise.
class ReadingBody<T> extends StatelessWidget {
  /// The body for [state].
  const ReadingBody({
    super.key,
    required this.state,
    required this.loading,
    required this.readFailed,
    required this.onRetry,
    required this.ready,
    this.gone,
  });

  /// Where the screen stands.
  final ScreenState<T> state;

  /// Said while the first read runs.
  final String loading;

  /// Said when a read failed.
  final String readFailed;

  /// Reads again.
  final VoidCallback onRetry;

  /// The screen, with its data.
  final Widget Function(BuildContext context, T data) ready;

  /// Said when the one row that the screen reads is gone (`goneText`): a
  /// screen whose view model is a `RowReadingViewModel` gives it. A screen
  /// of a list
  /// never reaches that state; without it, [readFailed] is said, with no
  /// button.
  final String? gone;

  @override
  Widget build(BuildContext context) => switch (state) {
    ScreenLoading() => Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(loading, textAlign: TextAlign.center),
          ],
        ),
      ),
    ),
    ScreenOpenFailed() => const DataFailureView(),
    ScreenReadFailed() => ReadFailedView(text: readFailed, onRetry: onRetry),
    ScreenGone() => GoneView(text: gone ?? readFailed),
    ScreenReady(:final data) => ready(context, data),
  };
}

/// The one row that the screen reads is gone: what is gone, and nothing to
/// try again (the view model reads it no more). Back leaves the screen.
class GoneView extends StatelessWidget {
  /// Says [text].
  const GoneView({super.key, required this.text});

  /// What is gone (`goneText`).
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: Icon(
                Icons.info_outline,
                size: 48,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              text,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// A read failed: what failed, and a button to try again (decision D44
/// (e): the old data is not kept on the screen).
class ReadFailedView extends StatelessWidget {
  /// Says [text]; [onRetry] reads again.
  const ReadFailedView({super.key, required this.text, required this.onRetry});

  /// What failed.
  final String text;

  /// Reads again.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: Icon(
                Icons.error_outline,
                size: 48,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              text,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context).commonTryAgain),
            ),
          ],
        ),
      ),
    );
  }
}
