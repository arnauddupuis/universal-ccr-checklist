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

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'settings_repository.dart';
import 'shell_choices.dart';

/// The settings of the shell as they apply in this run of the application:
/// the theme, the language, and whether the notice on translations was
/// dismissed. `MaterialApp` listens to it (decision D43 (h)), and so will
/// the settings screen.
///
/// Decision D40 (m): "The language setting offers "the language of the
/// phone", which is the default, and the five languages; a change applies
/// at once, also when the phone changes its language while the application
/// runs. A dismissed notice on translations does not come back, also after
/// a change of language. The theme setting has three values (the phone,
/// light, dark); high contrast follows the phone."
///
/// Until [load] ends, the values are the defaults (the phone, the phone,
/// not dismissed) and [loaded] is false; the cover of the disclaimer waits
/// for [loaded] (decision D43 (b)). A choice applies at once: the value
/// changes and the listeners are told before it is kept. It is then kept
/// through the [SettingsRepository], one write after the other in the order
/// the choices were made, and the call says whether it was kept; a choice
/// that could not be kept stays applied until the application closes
/// (decision D43 (i)). A choice made before [load] ends is not overwritten
/// by what the load reads. Nothing is written by [load].
class ShellSettings extends ChangeNotifier {
  /// Creates the settings over [settings]; call [load] once to read them.
  ShellSettings({required this._settings});

  final SettingsRepository _settings;

  ThemeChoice _theme = ThemeChoice.phone;
  LanguageChoice _language = LanguageChoice.phone;
  bool _noticeDismissed = false;

  // Which values were chosen in this run: the load does not overwrite them.
  bool _themeChosen = false;
  bool _languageChosen = false;

  bool _loaded = false;
  bool _disposed = false;
  Future<void>? _loading;

  // The end of the last write asked for: each write waits for it, so that
  // the writes reach the store in the order of the choices.
  Future<void> _writes = Future<void>.value();

  /// Whether the kept values were read (or their reading failed or took too
  /// long, and the defaults apply).
  bool get loaded => _loaded;

  /// The theme chosen.
  ThemeChoice get theme => _theme;

  /// The mode of the theme that `MaterialApp` is given.
  ThemeMode get themeMode => _theme.themeMode;

  /// The language chosen.
  LanguageChoice get language => _language;

  /// The language that `MaterialApp` is given, or null to follow the phone.
  Locale? get locale => _language.locale;

  /// Whether the diver dismissed the notice on translations.
  bool get translationNoticeDismissed => _noticeDismissed;

  /// Reads the kept values once, all three at the same time, each within
  /// the time limit of the [SettingsRepository]; a value that cannot be read
  /// keeps its default (see the repository). Calling it again returns the
  /// first reading.
  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    final (theme, language, dismissed) = await (
      _settings.themeChoice(),
      _settings.languageChoice(),
      _settings.translationNoticeDismissed(),
    ).wait;
    if (_disposed) {
      // The application was closed while the settings were read.
      return;
    }
    if (!_themeChosen) {
      _theme = theme;
    }
    if (!_languageChosen) {
      _language = language;
    }
    // A dismissal never comes back, whether read or made meanwhile.
    _noticeDismissed = _noticeDismissed || dismissed;
    _loaded = true;
    notifyListeners();
  }

  /// Applies [choice] at once, then keeps it, and returns whether it was
  /// kept. When it was not, it stays applied until the application closes.
  ///
  /// A write has no time limit (see [SettingsRepository]). When the store
  /// never answers a write, the choice is applied but not kept, and the
  /// returned future never completes; a later choice of any key (the theme,
  /// the language or the dismissed notice) is applied too, but its write
  /// waits behind the one that does not answer, and its call never ends
  /// either. So a screen draws a choice from this listenable, never from
  /// the end of the call: it never waits on the call to draw the choice.
  Future<bool> chooseTheme(ThemeChoice choice) {
    _themeChosen = true;
    if (choice != _theme) {
      _theme = choice;
      _notify();
    }
    return _write(() => _settings.setThemeChoice(choice));
  }

  /// Applies [choice] at once, then keeps it, and returns whether it was
  /// kept. When it was not, it stays applied until the application closes.
  ///
  /// A write has no time limit (see [SettingsRepository]). When the store
  /// never answers a write, the choice is applied but not kept, and the
  /// returned future never completes; a later choice of any key (the theme,
  /// the language or the dismissed notice) is applied too, but its write
  /// waits behind the one that does not answer, and its call never ends
  /// either. So a screen draws a choice from this listenable, never from
  /// the end of the call: it never waits on the call to draw the choice.
  Future<bool> chooseLanguage(LanguageChoice choice) {
    _languageChosen = true;
    if (choice != _language) {
      _language = choice;
      _notify();
    }
    return _write(() => _settings.setLanguageChoice(choice));
  }

  /// Dismisses the notice on translations at once, then keeps it, and
  /// returns whether it was kept. When it was not, it stays dismissed until
  /// the application closes.
  ///
  /// A write has no time limit (see [SettingsRepository]). When the store
  /// never answers a write, the choice is applied but not kept, and the
  /// returned future never completes; a later choice of any key (the theme,
  /// the language or the dismissed notice) is applied too, but its write
  /// waits behind the one that does not answer, and its call never ends
  /// either. So a screen draws a choice from this listenable, never from
  /// the end of the call: it never waits on the call to draw the choice.
  Future<bool> dismissTranslationNotice() {
    if (!_noticeDismissed) {
      _noticeDismissed = true;
      _notify();
    }
    return _write(_settings.dismissTranslationNotice);
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  /// Runs [write] once the writes asked for before it have ended. The
  /// methods of the repository never throw.
  Future<bool> _write(Future<bool> Function() write) {
    final kept = _writes.then((_) => write());
    _writes = kept;
    return kept;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
