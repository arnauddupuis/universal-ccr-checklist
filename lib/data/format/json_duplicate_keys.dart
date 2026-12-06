/// Finds the keys written twice in one JSON object.
///
/// `jsonDecode` keeps the last of two equal keys without a word, so a text
/// written twice in one language, or a key given twice, would be lost
/// silently. This scanner reads the text again and names them.
///
/// Pure Dart: no Flutter import.
library;

import 'dart:convert';

/// The paths of the keys that [text] writes twice in one object, for example
/// `$.model.name.en`. [text] must be valid JSON: call it after `jsonDecode`
/// succeeded.
List<String> findDuplicateKeys(String text) {
  final found = <String>[];
  // One frame per open container: the keys seen for an object, null for an
  // array; the path of the container; the index of the next element of an
  // array.
  final keys = <Set<String>?>[];
  final paths = <String>[];
  final indexes = <int>[];
  var expectKey = false;
  var pendingKey = r'$';
  var i = 0;

  String valuePath() {
    if (keys.isEmpty) return r'$';
    if (keys.last == null) return '${paths.last}[${indexes.last}]';
    return pendingKey;
  }

  while (i < text.length) {
    final c = text[i];
    switch (c) {
      case '{' || '[':
        paths.add(valuePath());
        keys.add(c == '{' ? <String>{} : null);
        indexes.add(0);
        expectKey = c == '{';
        i++;
      case '}' || ']':
        keys.removeLast();
        paths.removeLast();
        indexes.removeLast();
        expectKey = false;
        i++;
      case ',':
        if (keys.last == null) {
          indexes[indexes.length - 1]++;
        } else {
          expectKey = true;
        }
        i++;
      case '"':
        var end = i + 1;
        while (text[end] != '"') {
          end += text[end] == r'\' ? 2 : 1;
        }
        if (expectKey) {
          final key = jsonDecode(text.substring(i, end + 1)) as String;
          pendingKey = '${paths.last}.$key';
          if (!keys.last!.add(key)) found.add(pendingKey);
          expectKey = false;
        }
        i = end + 1;
      default:
        i++;
    }
  }
  return found;
}
