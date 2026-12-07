import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/warning_level_colours.dart';
import 'notice_box.dart';

/// The notice of a unit that Arnaud has not validated yet (REQUIREMENTS.md,
/// "Platform and distribution": "On a unit that I have not validated yet,
/// the application shows a visible notice, for example "Draft, not
/// validated: do not use it for a dive""), text TX8 of
/// docs/content/app-texts.md (key `homeDraftNotice`).
///
/// In the colours of a warning (orange), red being kept for critical
/// warnings (decision D32). Shown wherever the repository says that a model
/// or a unit needs it (`showsDraftNotice`): a screen computes nothing. Where
/// it stands on each screen is the main session's choice until Arnaud tries
/// the application (TX8, "Shown"; decision D44 (d), (u)).
class DraftNotice extends StatelessWidget {
  /// The notice; [margin] places it in its screen.
  const DraftNotice({
    super.key,
    this.margin = const EdgeInsets.fromLTRB(16, 0, 16, 8),
  });

  /// Around the notice.
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) => NoticeBox(
    text: AppLocalizations.of(context).homeDraftNotice,
    style: Theme.of(context).extension<WarningLevelColours>()!.warning,
    margin: margin,
  );
}
