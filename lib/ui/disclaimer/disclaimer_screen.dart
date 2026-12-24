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

import '../../l10n/app_localizations.dart';
import '../../theme/field_sizes.dart';
import '../../theme/warning_level_colours.dart';
import '../common/notice_box.dart';
import '../common/screen_bar.dart';
import '../common/translation_notice.dart';
import 'disclaimer_view_model.dart';

/// The disclaimer, shown when the application starts.
///
/// REQUIREMENTS.md, line 11: "The application does not replace the
/// manufacturer's procedures or proper rebreather training. It must say so
/// in a disclaimer. [...] It is shown when the application starts, with a
/// "Do not show anymore" checkbox, and an "Accept" button blocks the
/// application until it is accepted."
///
/// Its text is the key `disclaimerText`: in English the text of TX1 of
/// `docs/content/app-texts.md`, four statements, the first one the sentence
/// above (decision D115 (c) (4)).
///
/// In Spanish, German and Polish (`translationNoticeLanguages`), the notice
/// that the translation was not checked by a human diver, the key
/// `translationNotice` of the home screen, stands above the text, in the
/// colours of an info, with no button: the disclaimer is read and accepted
/// before the home screen says it (decision D122 (e); REQUIREMENTS.md,
/// "Languages": "the application says in those languages that the
/// translation was not checked by a human diver"). Not in English, not in
/// French. It follows the language the application shows, whether it is
/// the phone's or the one chosen in the settings.
///
/// The screen listens to the [DisclaimerViewModel] and owns no state. It is
/// shown by the `DisclaimerGate`, above the navigator of the application,
/// so it is in no route and does not handle the system back gesture (see
/// `DisclaimerGate`: what back does here is question U7 of
/// `docs/step-7/questions-for-arnaud.md`). Only "Accept" opens the
/// application. The text, the box and the button are in one scrolling
/// column, so that the button is reached at any text size (rule R8.13 of
/// `docs/step-5/research/uiux.md`), within the safe area of the phone (rule
/// R8.14); the button is not pinned to the bottom (rule R3.9).
class DisclaimerScreen extends StatelessWidget {
  /// Creates the screen; it needs a [DisclaimerViewModel] above it.
  const DisclaimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final sizes = theme.extension<FieldSizes>() ?? FieldSizes.standard;
    final viewModel = context.watch<DisclaimerViewModel>();
    return Scaffold(
      // The full name of the application, where it presents itself
      // (decision D53 (g)).
      appBar: ScreenBar(title: texts.applicationName, back: false),
      body: SafeArea(
        // A column that scrolls, not a lazy list: the screen is short, and
        // every part of it is built, for the screen reader too.
        child: SingleChildScrollView(
          padding: EdgeInsets.all(sizes.touchTargetSpacing * 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (saysTranslationNotChecked(
                Localizations.localeOf(context).languageCode,
              ))
                NoticeBox(
                  key: const Key('disclaimerTranslationNotice'),
                  style: theme.extension<WarningLevelColours>()?.info,
                  text: texts.translationNotice,
                  margin: EdgeInsets.only(bottom: sizes.touchTargetSpacing * 2),
                ),
              Text(texts.disclaimerText, style: theme.textTheme.bodyLarge),
              SizedBox(height: sizes.touchTargetSpacing * 2),
              CheckboxListTile(
                value: viewModel.doNotShowAgain,
                onChanged: (value) =>
                    viewModel.setDoNotShowAgain(value ?? false),
                title: Text(texts.disclaimerDoNotShowAgain),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              SizedBox(height: sizes.touchTargetSpacing * 2),
              FilledButton(
                onPressed: viewModel.accept,
                style: FilledButton.styleFrom(
                  minimumSize: Size.fromHeight(sizes.minimumTouchTarget),
                ),
                child: Text(
                  texts.disclaimerAccept,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
