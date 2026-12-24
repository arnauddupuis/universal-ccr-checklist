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
import '../common/screen_bar.dart';

/// The copyright notice of the application, the one line of the file NOTICE
/// at the root of the project that starts with "Copyright " (tested equal to
/// it, test/ui/about/application_about_screen_test.dart). REQUIREMENTS.md,
/// line 34: "The copyright owner is Arnaud Dupuis."; the year is Arnaud's
/// answer to question U11 (docs/step-7/questions-for-arnaud.md,
/// 2026-12-23): "both, starting 2026, yes for the Apache header". Neither the
/// name of the owner nor the year is translated.
const String copyrightNotice = 'Copyright 2026 Arnaud Dupuis';

/// The version name of the package, as the Flutter tools give it to the code
/// of every build: the define `FLUTTER_BUILD_NAME`, the `--build-name` of
/// the command or else the version of pubspec.yaml before its "+"
/// (flutter_tools 3.50.1, lib/src/runner/flutter_command.dart, where
/// `kAppBuildName` of lib/src/build_info.dart is added to the defines). Empty
/// when a run of the code was given none: the line of the version is then
/// left out, never guessed.
const String packageVersionName = String.fromEnvironment('FLUTTER_BUILD_NAME');

/// The "About" screen of the application (Arnaud's answer to question U11:
/// the copyright notice appears on "the About screen" and in a NOTICE file),
/// opened from the last row of the settings. It is not the "About" tab of a
/// list (`AboutScreen` of about_screen.dart), and it shows no version of a
/// list.
///
/// From top to bottom: the name of the application, the version name of the
/// package when the build gives one ([packageVersionName]), the copyright
/// notice ([copyrightNotice]), the licence, and the text of the disclaimer,
/// the key `disclaimerText` of the disclaimer, reused as it is: in English
/// the text of TX1 of `docs/content/app-texts.md`, its four statements
/// (decision D115 (c) (4)), the first one the sentence of REQUIREMENTS.md,
/// line 11: "The application does not replace the manufacturer's procedures
/// or proper rebreather training.". Nothing can be changed here; each line
/// is a node of its own for a screen reader.
///
/// Built with `Scaffold`, the shared [ScreenBar] and `SafeArea` (rule R8.14
/// of `docs/step-5/research/uiux.md`).
class ApplicationAboutScreen extends StatelessWidget {
  /// The screen; [versionName] is the version name of the package (by
  /// default [packageVersionName]), and an empty one leaves its line out.
  const ApplicationAboutScreen({
    super.key,
    this.versionName = packageVersionName,
  });

  /// The version name of the package, or empty when the build gave none.
  final String versionName;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: ScreenBar(
        title: texts.aboutApplicationTitle,
        titleKey: const Key('aboutApplicationTitle'),
      ),
      // The list ends above the navigation bar of the system (decision D72
      // (d)).
      body: SafeArea(
        child: ListView(
          key: const Key('aboutApplicationList'),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Semantics(
              // A node of its own: a heading never takes the lines under it.
              container: true,
              header: true,
              child: Text(
                texts.applicationName,
                key: const Key('aboutApplicationName'),
                style: theme.textTheme.titleLarge,
              ),
            ),
            // The space between two lines is the padding of a line, never a
            // child of its own (about_screen.dart says why).
            if (versionName.isNotEmpty)
              _Line(
                key: const Key('aboutApplicationVersion'),
                top: 4,
                text: texts.aboutApplicationVersion(versionName),
              ),
            _Line(
              key: const Key('aboutApplicationCopyright'),
              top: 16,
              text: copyrightNotice,
            ),
            _Line(
              key: const Key('aboutApplicationLicence'),
              top: 4,
              text: texts.aboutApplicationLicence,
            ),
            _Line(
              key: const Key('aboutApplicationDisclaimer'),
              top: 16,
              text: texts.disclaimerText,
            ),
          ],
        ),
      ),
    );
  }
}

/// One line of the screen: a node of its own, read once, [top] under the
/// line before it.
class _Line extends StatelessWidget {
  const _Line({super.key, required this.text, this.top = 0});

  final String text;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top),
    child: Semantics(
      container: true,
      child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
    ),
  );
}
