import 'package:flutter/foundation.dart';

import '../../data/settings/settings_repository.dart';

/// Where the disclaimer stands in this run of the application.
enum DisclaimerStatus {
  /// The setting is being read: nothing of the application is shown yet.
  loading,

  /// The disclaimer is shown, and blocks the application until it is
  /// accepted.
  mustAccept,

  /// The disclaimer was accepted in this run, or the diver chose earlier not
  /// to see it anymore: the application is open.
  accepted,
}

/// The state of the disclaimer, shared by every screen through the
/// `DisclaimerGate`.
///
/// REQUIREMENTS.md, line 11: "It is shown when the application starts, with
/// a "do not show anymore" checkbox, and an "Accept" button blocks the
/// application until it is accepted." Only [accept] opens the application.
class DisclaimerViewModel extends ChangeNotifier {
  /// Creates the view model; call [load] once to read the setting.
  DisclaimerViewModel({required this._settings});

  final SettingsRepository _settings;

  DisclaimerStatus _status = DisclaimerStatus.loading;
  bool _doNotShowAgain = false;
  Future<void>? _loading;

  /// Where the disclaimer stands.
  DisclaimerStatus get status => _status;

  /// Whether the "Do not show anymore" box is ticked. It starts unticked at
  /// every start where the disclaimer is shown.
  bool get doNotShowAgain => _doNotShowAgain;

  /// Reads the setting once: the application opens if the diver chose not to
  /// see the disclaimer anymore, else the disclaimer is shown. A failure to
  /// read shows the disclaimer (see `SettingsRepository`). Calling it again
  /// returns the first reading.
  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    final skip = await _settings.disclaimerDoNotShowAgain();
    // Nothing else changes the status while loading: accept needs the
    // disclaimer shown.
    _status = skip ? DisclaimerStatus.accepted : DisclaimerStatus.mustAccept;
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
  /// the box is kept for the next starts. Returns whether it was kept; when
  /// it was not, the disclaimer is shown again at the next start. Does
  /// nothing unless the disclaimer is shown.
  Future<bool> accept() async {
    if (_status != DisclaimerStatus.mustAccept) {
      return false;
    }
    _status = DisclaimerStatus.accepted;
    notifyListeners();
    return _settings.setDisclaimerDoNotShowAgain(_doNotShowAgain);
  }
}
