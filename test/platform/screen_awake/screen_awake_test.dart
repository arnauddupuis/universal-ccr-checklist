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

// The screen kept on (REQUIREMENTS.md, "Field conditions": "keep the screen
// on while a checklist is running"): the channel to the activity of the
// application, and its fake. The run screen's use of it is tested in
// test/ui/run/run_screen_test.dart.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/platform/screen_awake/screen_awake.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(
    () => messenger.setMockMethodCallHandler(ChannelScreenAwake.channel, null),
  );

  test('the channel asks the activity to keep the screen on, then to let it '
      'sleep, by the names MainActivity.kt answers', () async {
    final asked = <String>[];
    messenger.setMockMethodCallHandler(ChannelScreenAwake.channel, (
      call,
    ) async {
      asked.add(call.method);
      return null;
    });
    const awake = ChannelScreenAwake();
    expect(await awake.keepOn(), isTrue);
    expect(await awake.release(), isTrue);
    expect(asked, ['keepOn', 'release']);
    expect(
      ChannelScreenAwake.channel.name,
      'io.github.arnauddupuis.universalccrchecklist/screen_awake',
    );
  });

  test('a target with no such channel, and a phone that refuses, give false '
      'and never throw', () async {
    const awake = ChannelScreenAwake();
    // No handler: the Linux target of the tests.
    expect(await awake.keepOn(), isFalse);
    messenger.setMockMethodCallHandler(
      ChannelScreenAwake.channel,
      (call) async => throw PlatformException(code: 'fixture'),
    );
    expect(await awake.keepOn(), isFalse);
    expect(await awake.release(), isFalse);
  });

  test('MainActivity.kt answers the two methods of the channel on that '
      'name, with the flag that keeps the screen on, and asks for no '
      'permission', () {
    final activity = File(
      'android/app/src/main/kotlin/io/github/arnauddupuis/'
      'universalccrchecklist/MainActivity.kt',
    ).readAsStringSync();
    expect(activity, contains('"${ChannelScreenAwake.channel.name}"'));
    expect(activity, contains('"${ChannelScreenAwake.keepOnMethod}" ->'));
    expect(activity, contains('"${ChannelScreenAwake.releaseMethod}" ->'));
    expect(
      activity,
      contains(
        'window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)',
      ),
    );
    expect(
      activity,
      contains(
        'window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)',
      ),
    );
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, isNot(contains('WAKE_LOCK')));
  });

  test(
    'the fake records what it is asked and whether the screen is on',
    () async {
      final awake = FakeScreenAwake();
      expect(awake.isOn, isFalse);
      await awake.keepOn();
      expect(awake.isOn, isTrue);
      await awake.release();
      expect(awake.isOn, isFalse);
      expect(awake.calls, ['keepOn', 'release']);
    },
  );
}
