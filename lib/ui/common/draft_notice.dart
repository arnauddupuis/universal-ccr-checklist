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
