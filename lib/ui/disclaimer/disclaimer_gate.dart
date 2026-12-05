import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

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
/// gate shows an empty page, with no text, while the setting is read, then
/// the [DisclaimerScreen]. The cover has a `ScaffoldMessenger` of its own,
/// so that a snack bar or a banner asked for by a hidden screen does not
/// show on the disclaimer.
///
/// The system back gesture is not handled by the gate: on the disclaimer it
/// goes to the hidden navigator, which, with its first screen alone, gives
/// it to the platform, and on Android the application leaves the screen as
/// at its root; the disclaimer shows again at the next start, since it was
/// not accepted. If a route was pushed on the hidden navigator, back pops
/// that hidden route instead, which shows nothing. This is the present
/// behaviour and it is not decided: question U7 of
/// `docs/step-7/questions-for-arnaud.md`.
class DisclaimerGate extends StatelessWidget {
  /// Creates the gate around [child]; it needs a [DisclaimerViewModel] above
  /// it.
  const DisclaimerGate({super.key, required this.child});

  /// The navigator of the application, shown once the disclaimer is
  /// accepted.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final status = context.select<DisclaimerViewModel, DisclaimerStatus>(
      (viewModel) => viewModel.status,
    );
    final accepted = status == DisclaimerStatus.accepted;
    // The navigator is always the first child, so that it keeps its state
    // when the cover goes.
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: !accepted,
          child: TickerMode(
            enabled: accepted,
            child: ExcludeFocus(excluding: !accepted, child: child),
          ),
        ),
        if (!accepted)
          ScaffoldMessenger(
            child: switch (status) {
              DisclaimerStatus.loading => const Scaffold(),
              _ => const DisclaimerScreen(),
            },
          ),
      ],
    );
  }
}
