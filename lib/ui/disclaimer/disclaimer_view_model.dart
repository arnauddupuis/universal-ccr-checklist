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

import 'package:flutter/foundation.dart';

import '../../data/settings/settings_repository.dart';

/// The version of the text of the disclaimer that the application shows.
///
/// The text is the key `disclaimerText` of `lib/l10n/app_<language>.arb`, a
/// draft until Arnaud validates it (REQUIREMENTS.md, line 11: "I validate a
/// proposal for its text."). When the diver ticks "Do not show anymore", this
/// number is what is kept (`SettingKey.disclaimerDoNotShowForVersion`), and
/// the disclaimer is skipped only while the kept number is this one.
///
/// Raise it by one whenever that text changes in any of the five languages.
/// `test/l10n/localization_test.dart` holds the texts of the present version
/// next to this number: a changed text fails there, as a reminder to raise
/// it. Nothing can check that it was raised.
///
/// A changed text is shown again, also to a diver who ticked "Do not show
/// anymore" (decision D10; Arnaud's answer to U9 of
/// `docs/step-7/questions-for-arnaud.md`: "Yes, if the disclaimer changes it
/// should be shown again.").
///
/// Version 1 was the sentence of REQUIREMENTS.md, line 11, alone. Version 2
/// is the text of TX1 of `docs/content/app-texts.md`, its four statements
/// (decision D115 (c) (4)), and its draft translations.
const int disclaimerTextVersion = 2;

/// Where the disclaimer stands in this run of the application.
enum DisclaimerStatus {
  /// The setting is being read: nothing of the application is shown yet.
  loading,

  /// The disclaimer is shown, and blocks the application until it is
  /// accepted.
  mustAccept,

  /// The disclaimer was accepted in this run, or the diver chose earlier not
  /// to see this text of it anymore: the application is open.
  accepted,
}

/// The state of the disclaimer, which the `DisclaimerGate` above the
/// navigator of the application follows.
///
/// REQUIREMENTS.md, line 11: "It is shown when the application starts, with
/// a "Do not show anymore" checkbox, and an "Accept" button blocks the
/// application until it is accepted." Only [accept] opens the application.
///
/// The disclaimer is skipped at start only when the diver ticked "Do not
/// show anymore" for the text of version [textVersion]; a choice made for
/// another version of the text, or one kept by older code as a plain yes or
/// no, shows it again: a changed text is shown again (decision D10;
/// Arnaud's answer to U9 of `docs/step-7/questions-for-arnaud.md`: "Yes, if
/// the disclaimer changes it should be shown again.").
class DisclaimerViewModel extends ChangeNotifier {
  /// Creates the view model; call [load] once to read the setting.
  /// [textVersion] is the version of the text shown; tests give another one
  /// to stand for a changed text.
  DisclaimerViewModel({
    required this._settings,
    this.textVersion = disclaimerTextVersion,
  });

  final SettingsRepository _settings;

  /// The version of the text of the disclaimer that is shown.
  final int textVersion;

  DisclaimerStatus _status = DisclaimerStatus.loading;
  bool _doNotShowAgain = false;
  bool _disposed = false;
  Future<void>? _loading;

  /// Where the disclaimer stands.
  DisclaimerStatus get status => _status;

  /// Whether the "Do not show anymore" box is ticked. It starts unticked at
  /// every start where the disclaimer is shown.
  bool get doNotShowAgain => _doNotShowAgain;

  /// Reads the setting once: the application opens if the diver chose not to
  /// see this text of the disclaimer anymore, else the disclaimer is shown.
  /// A failure to read, or a read that takes too long, shows the disclaimer
  /// (see `SettingsRepository`). Calling it again returns the first reading.
  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    final keptVersion = await _settings.disclaimerDoNotShowForVersion();
    if (_disposed) {
      // The application was closed while the setting was read.
      return;
    }
    // Nothing else changes the status while loading: accept needs the
    // disclaimer shown.
    _status = keptVersion == textVersion
        ? DisclaimerStatus.accepted
        : DisclaimerStatus.mustAccept;
    notifyListeners();
  }

  /// Ticks or unticks the "Do not show anymore" box.
  void setDoNotShowAgain(bool value) {
    if (_status != DisclaimerStatus.mustAccept || value == _doNotShowAgain) {
      return;
    }
    _doNotShowAgain = value;
    notifyListeners();
  }

  /// Accepts the disclaimer: the application opens now, and the choice of
  /// the box is kept for the next starts (the version of the text when the
  /// box is ticked, nothing when it is not). Returns whether it was kept;
  /// when it was not, what was kept before stays. Does nothing unless the
  /// disclaimer is shown.
  Future<bool> accept() async {
    if (_status != DisclaimerStatus.mustAccept) {
      return false;
    }
    _status = DisclaimerStatus.accepted;
    notifyListeners();
    return _settings.setDisclaimerDoNotShowForVersion(
      _doNotShowAgain ? textVersion : null,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
