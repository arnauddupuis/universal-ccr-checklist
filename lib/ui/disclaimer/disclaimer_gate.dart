import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'disclaimer_screen.dart';
import 'disclaimer_view_model.dart';

/// Shows [child] only once the disclaimer is accepted.
///
/// Every screen of the navigation is built inside one (see
/// `AppNavigation`), so that no screen can be reached before "Accept":
/// until then [child] is not in the tree at all. While the setting is read
/// the gate shows an empty page, with no text; then the
/// [DisclaimerScreen], or [child].
class DisclaimerGate extends StatelessWidget {
  /// Creates the gate around [child]; it needs a [DisclaimerViewModel] above
  /// it.
  const DisclaimerGate({super.key, required this.child});

  /// The screen shown once the disclaimer is accepted.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final status = context.select<DisclaimerViewModel, DisclaimerStatus>(
      (viewModel) => viewModel.status,
    );
    return switch (status) {
      DisclaimerStatus.loading => const Scaffold(),
      DisclaimerStatus.mustAccept => const DisclaimerScreen(),
      DisclaimerStatus.accepted => child,
    };
  }
}
