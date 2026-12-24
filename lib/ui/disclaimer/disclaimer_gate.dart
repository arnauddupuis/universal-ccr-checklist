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
import 'package:provider/provider.dart';

import '../../data/settings/shell_settings.dart';
import 'disclaimer_screen.dart';
import 'disclaimer_view_model.dart';

/// Hides the whole navigator of the application until the disclaimer is
/// accepted.
///
/// REQUIREMENTS.md, line 11: an "Accept" button "blocks the application
/// until it is accepted". The gate is given to `MaterialApp.builder`, so
/// that its [child] is the `Navigator` with everything it shows: every
/// screen, and every route pushed on it however it is pushed (by name,
/// directly, by the platform, or as a dialog, a sheet or the calendar of
/// the date field). No convention has to be followed by the code that
/// pushes.
///
/// Until the disclaimer is accepted, the navigator stays in the tree, so
/// that a route pushed meanwhile is still there afterwards, but nothing of
/// it reaches the diver: it is off stage (not painted, not hit by a touch,
/// not read by a screen reader), cannot take the keyboard focus, and its
/// animations are stopped. Its screens are built, off stage. Over it the
/// gate shows an empty page, with no text, while the settings are read (the
/// disclaimer's, and the theme and the language of the [ShellSettings], so
/// that nothing is shown in a theme or a language that is not the chosen
/// one: decision D43 (b)), then the [DisclaimerScreen]. Each read has the
/// same time limit (see `SettingsRepository`), and they run at the same
/// time. The cover has a `ScaffoldMessenger` of its own,
/// so that a snack bar or a banner asked for by a hidden screen does not
/// show on the disclaimer.
///
/// The keyboard focus follows what is shown: the cover at start, the
/// navigator once the disclaimer is accepted.
///
/// The system back gesture is not handled by the gate: on the disclaimer it
/// goes to the hidden navigator, which, with its first screen alone, hands
/// it to the platform (`SystemNavigator.pop`), as at the root of the
/// application; what the phone then does is seen on a device only. The
/// disclaimer shows again at the next start, since it was not accepted. If a route was pushed on the
/// hidden navigator, back pops that hidden route instead, which shows
/// nothing. This is the present behaviour and it is not decided: question
/// U7 of `docs/step-7/questions-for-arnaud.md`.
class DisclaimerGate extends StatefulWidget {
  /// Creates the gate around [child]; it needs a [DisclaimerViewModel] and
  /// the [ShellSettings] above it.
  const DisclaimerGate({super.key, required this.child});

  /// The navigator of the application, shown once the disclaimer is
  /// accepted.
  final Widget child;

  @override
  State<DisclaimerGate> createState() => _DisclaimerGateState();
}

class _DisclaimerGateState extends State<DisclaimerGate> {
  /// The keyboard focus of the cover: the disclaimer, or the empty page.
  final FocusScopeNode _cover = FocusScopeNode(
    debugLabel: 'The cover of the disclaimer gate',
  );

  /// The keyboard focus of everything behind the gate.
  final FocusScopeNode _application = FocusScopeNode(
    debugLabel: 'The application behind the disclaimer gate',
  );

  bool? _wasAccepted;

  @override
  void dispose() {
    _cover.dispose();
    _application.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = context.select<DisclaimerViewModel, DisclaimerStatus>(
      (viewModel) => viewModel.status,
    );
    final shellLoaded = context.select<ShellSettings, bool>(
      (shell) => shell.loaded,
    );
    // The application opens only once the disclaimer is accepted AND the
    // theme and the language are read.
    final accepted = status == DisclaimerStatus.accepted && shellLoaded;
    if (accepted != _wasAccepted) {
      // The keyboard focus goes to what is shown, at start and when the
      // application opens: the navigator asked for it at its start, while
      // it was hidden, and the cover is in no route that would ask for it.
      final shown = accepted ? _application : _cover;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          shown.requestFocus();
        }
      });
    }
    _wasAccepted = accepted;
    // The navigator is always the first child, so that it keeps its state
    // when the cover goes.
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: !accepted,
          child: TickerMode(
            enabled: accepted,
            child: FocusScope(
              node: _application,
              child: ExcludeFocus(excluding: !accepted, child: widget.child),
            ),
          ),
        ),
        if (!accepted)
          FocusScope(
            node: _cover,
            child: ScaffoldMessenger(
              child: status == DisclaimerStatus.loading || !shellLoaded
                  ? const Scaffold()
                  : const DisclaimerScreen(),
            ),
          ),
      ],
    );
  }
}
