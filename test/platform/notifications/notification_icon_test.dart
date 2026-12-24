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

// The small icon of the notifications, tied together (decision D80 (g);
// docs/step-7/reviews/m5/round-k7-review.md, "Should be corrected" 2): the
// name that PluginNotifications.icon gives to the plugin, the drawing it
// names (decision D78 (g)), and the line of res/raw/keep.xml that keeps it
// in a release build. Renaming or dropping the drawing broke only the
// release package (fault F7 of that review): this test now fails first.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/platform/notifications/plugin_notifications.dart';

const String _res = 'android/app/src/main/res';

/// [xml] without its comments, which name the attributes in words.
String _withoutComments(String xml) =>
    xml.replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '');

void main() {
  final name = RegExp(r'^@drawable/([a-z0-9_]+)$')
      .firstMatch(PluginNotifications.icon);

  test('PluginNotifications.icon names a drawable', () {
    expect(name, isNotNull, reason: PluginNotifications.icon);
  });

  test('res/raw/keep.xml keeps the resource that PluginNotifications.icon '
      'names', () {
    final keep = _withoutComments(
      File('$_res/raw/keep.xml').readAsStringSync(),
    );
    final kept = RegExp(r'tools:keep="([^"]*)"').firstMatch(keep);
    expect(kept, isNotNull, reason: keep);
    expect(
      kept!.group(1)!.split(',').map((r) => r.trim()),
      contains(PluginNotifications.icon),
    );
  });

  test('the drawing exists, has no fill, and draws in one stroke colour: '
      'Android draws a small icon from its shape alone', () {
    final file = File('$_res/drawable/${name!.group(1)}.xml');
    expect(file.existsSync(), isTrue, reason: file.path);
    final drawing = _withoutComments(file.readAsStringSync());
    expect(drawing, contains('<vector'));
    expect(drawing, isNot(contains('fillColor')));
    final strokes = {
      for (final m in RegExp(
        r'android:strokeColor="([^"]*)"',
      ).allMatches(drawing))
        m.group(1)!.toUpperCase(),
    };
    expect(strokes, hasLength(1), reason: '$strokes');
    expect(RegExp('<path').allMatches(drawing), isNotEmpty);
  });
}
