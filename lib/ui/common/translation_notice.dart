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

/// The languages in which the application says that its translation was
/// not checked by a human diver: Spanish, German and Polish.
///
/// REQUIREMENTS.md, "Languages": "I validate the English and the French;
/// the other languages are reviewed by independent agents, and the
/// application says in those languages that the translation was not checked
/// by a human diver." Text TX9 of docs/content/app-texts.md, "Shown": "only
/// in Spanish, German and Polish". Its text is the key `translationNotice`
/// of the translation files.
///
/// Held here, beside the home screen that shows the notice, for every screen
/// that shows it (decision D43 (g)): the home screen when the application
/// follows the language of the phone (decision D44 (k)), the settings
/// under the choice of a language (decision D44 (p)), and the disclaimer,
/// above its text (decision D122 (e)).
const Set<String> translationNoticeLanguages = {'es', 'de', 'pl'};

/// Whether the application says, in the language [languageCode], that its
/// translation was not checked by a human diver.
bool saysTranslationNotChecked(String languageCode) =>
    translationNoticeLanguages.contains(languageCode);
