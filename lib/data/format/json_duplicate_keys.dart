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

/// Two scans of the text of a file, made without building its values: the
/// depth of its nesting, before it is parsed, and the keys written twice in
/// one object, after.
///
/// `jsonDecode` keeps the last of two equal keys without a word, so a text
/// written twice in one language, or a key given twice, would be lost
/// silently. [findDuplicateKeys] reads the text again and names them.
///
/// Both scans read any text, JSON or not, in one pass, never throw, and
/// keep no more than one small frame per open object or list.
///
/// Pure Dart: no Flutter import.
library;

import 'dart:convert';

import 'format_reader.dart';

/// Whether [text] opens more than [limit] objects and lists inside one
/// another. Brackets inside strings do not count. The scan stops as soon as
/// the depth passes [limit].
bool nestsDeeperThan(String text, int limit) {
  var depth = 0;
  var i = 0;
  while (i < text.length) {
    final c = text.codeUnitAt(i);
    if (c == 0x22) {
      i = _endOfString(text, i) + 1;
      continue;
    }
    if (c == 0x7B || c == 0x5B) {
      if (++depth > limit) return true;
    } else if (c == 0x7D || c == 0x5D) {
      if (depth > 0) depth--;
    }
    i++;
  }
  return false;
}

/// The index of the double quote that closes the string opened at [start],
/// or the last index of [text] when the string is not closed.
int _endOfString(String text, int start) {
  var end = start + 1;
  while (end < text.length) {
    final c = text.codeUnitAt(end);
    if (c == 0x22) return end;
    end += c == 0x5C ? 2 : 1;
  }
  return text.length - 1;
}

/// One open object or list of the scan of [findDuplicateKeys].
final class _Frame {
  _Frame(this.keys);

  /// The keys seen in an object; null for a list.
  final Set<String>? keys;

  /// For a list, the index of the element being read.
  int index = 0;

  /// For an object, the key of the member being read.
  String key = '';
}

/// The paths of the keys that [text] writes twice in one object, for example
/// `$.model.name.en`, with each key of the path cut as a path of the decoder
/// is ([showKey]). A path is built only for a key found twice. Meant for a
/// text that `jsonDecode` accepted; on any other text it returns what it
/// found and never throws.
List<String> findDuplicateKeys(String text) {
  final found = <String>[];
  final frames = <_Frame>[];
  var expectKey = false;
  var i = 0;

  String pathOf(String key) {
    final b = StringBuffer(r'$');
    for (var j = 0; j < frames.length - 1; j++) {
      final f = frames[j];
      b.write(f.keys == null ? '[${f.index}]' : '.${showKey(f.key)}');
    }
    b.write('.${showKey(key)}');
    return b.toString();
  }

  while (i < text.length) {
    final c = text.codeUnitAt(i);
    if (c == 0x7B || c == 0x5B) {
      frames.add(_Frame(c == 0x7B ? <String>{} : null));
      expectKey = c == 0x7B;
    } else if (c == 0x7D || c == 0x5D) {
      if (frames.isNotEmpty) frames.removeLast();
      expectKey = false;
    } else if (c == 0x2C) {
      if (frames.isNotEmpty) {
        final top = frames.last;
        if (top.keys == null) {
          top.index++;
        } else {
          expectKey = true;
        }
      }
    } else if (c == 0x22) {
      final end = _endOfString(text, i);
      if (expectKey && frames.isNotEmpty && frames.last.keys != null) {
        final raw = text.substring(i, end + 1);
        String key;
        try {
          key = jsonDecode(raw) as String;
        } on Object {
          key = raw;
        }
        final top = frames.last;
        top.key = key;
        if (!top.keys!.add(key)) found.add(pathOf(key));
        expectKey = false;
      }
      i = end + 1;
      continue;
    }
    i++;
  }
  return found;
}
