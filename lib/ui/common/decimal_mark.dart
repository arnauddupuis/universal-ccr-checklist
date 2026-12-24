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

import 'package:intl/intl.dart' show Intl;
import 'package:intl/number_symbols_data.dart' show numberFormatSymbols;
import 'package:material_ui/material_ui.dart';

/// The decimal mark of the phone's region: plan, default P4, "Numbers are
/// shown with the mark of the phone's region", through this one shared
/// helper (decision D44 (o)). The region is that of the first language of
/// the phone, not that of the application. A region whose mark is neither
/// a comma nor a point is shown with a point, which the parser reads back
/// (`parseTypedDecimal`).
String phoneDecimalMark(BuildContext context) {
  final dispatcher = View.of(context).platformDispatcher;
  final phone = dispatcher.locales.firstOrNull ?? dispatcher.locale;
  final symbols =
      numberFormatSymbols[Intl.canonicalizedLocale(phone.toString())] ??
      numberFormatSymbols[phone.languageCode];
  return symbols?.DECIMAL_SEP == ',' ? ',' : '.';
}
