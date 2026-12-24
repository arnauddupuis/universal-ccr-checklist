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

/// The values of the two settings of the shell that the first frame needs:
/// the theme and the language (decision D40 (b) and (m)).
///
/// No text a diver reads lives here: the names of the choices and the order
/// in which a screen offers them belong to the settings screen.
library;

import 'package:material_ui/material_ui.dart';

/// The theme the diver chose: the one of the phone (the default), light or
/// dark (decision D40 (m); default P14 of the plan, "the theme follows the
/// phone by default"). In every choice the high contrast versions follow
/// the phone (`pickTheme` in `lib/theme/app_theme.dart`).
enum ThemeChoice {
  /// The theme follows the phone. Kept as an absent value (decision D43
  /// (e)), so it has no storage name.
  phone(null, ThemeMode.system),

  /// Always the light theme.
  light('light', ThemeMode.light),

  /// Always the dark theme.
  dark('dark', ThemeMode.dark);

  const ThemeChoice(this.storageName, this.themeMode);

  /// The word kept under `SettingKey.themeMode`, written out by hand so that
  /// renaming a value in the code never loses a diver's choice; null for
  /// [phone], which is kept as an absent value. Never change one.
  final String? storageName;

  /// The mode `MaterialApp` is given.
  final ThemeMode themeMode;

  /// The choice kept under [storageName], or null when no choice of this
  /// version has that name.
  static ThemeChoice? fromStorageName(String storageName) {
    for (final choice in values) {
      if (choice.storageName != null && choice.storageName == storageName) {
        return choice;
      }
    }
    return null;
  }
}

/// The language the diver chose: the one of the phone (the default) or one
/// of the five languages of the application (decision D40 (m)).
///
/// The five are those of `AppLocalizations.supportedLocales`; a test holds
/// the two lists equal.
enum LanguageChoice {
  /// The language follows the phone, also when the phone changes its
  /// language while the application runs; a language the application does
  /// not have gives English. Kept as an absent value (decision D43 (e)), so
  /// it has no storage name.
  phone(null),

  /// English.
  english('en'),

  /// French.
  french('fr'),

  /// Spanish.
  spanish('es'),

  /// German.
  german('de'),

  /// Polish.
  polish('pl');

  const LanguageChoice(this.storageName);

  /// The word kept under `SettingKey.language`: the language code, written
  /// out by hand. Null for [phone], which is kept as an absent value. Never
  /// change one.
  final String? storageName;

  /// The language `MaterialApp` is given, or null to follow the phone.
  Locale? get locale => switch (storageName) {
    final String code => Locale(code),
    null => null,
  };

  /// The choice kept under [storageName], or null when no choice of this
  /// version has that name.
  static LanguageChoice? fromStorageName(String storageName) {
    for (final choice in values) {
      if (choice.storageName != null && choice.storageName == storageName) {
        return choice;
      }
    }
    return null;
  }
}
