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

import '../../data/format/format_values.dart' show LocalizedText;

/// [text] in the language of the application, or in [fallback], the default
/// language of its file, when it has no translation that may be shown (a
/// file holds only those: docs/step-7/checklist-format.md, "Texts and
/// languages"); else its first entry (also when [fallback] is null: a value
/// that does not say the language of its file).
String inLanguage(BuildContext context, LocalizedText text, String? fallback) {
  final language = Localizations.localeOf(context).languageCode;
  return text.entries[language] ??
      text.entries[fallback] ??
      text.entries.values.first;
}
