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
