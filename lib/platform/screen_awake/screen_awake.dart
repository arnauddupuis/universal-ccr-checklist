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

/// Keeping the screen of the phone on while a checklist runs
/// (REQUIREMENTS.md, "Field conditions": the application "must [...] keep
/// the screen on while a checklist is running"; rules R6.1 to R6.3 of
/// docs/step-5/research/uiux.md).
///
/// The flag of the window that Android offers for it
/// (`WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON`) needs no permission
/// and no package: the activity of the application sets and clears it when
/// it is asked on [ChannelScreenAwake.channel] (MainActivity.kt; plan of
/// the trip build, section 2, verdict 4). The flag belongs to the window:
/// it holds only while the application is on the screen, and the phone
/// sleeps as usual once the application leaves it.
library;

import 'package:flutter/services.dart';

/// Keeps the screen on, or lets it sleep again.
abstract interface class ScreenAwake {
  /// Keeps the screen on. Returns whether the phone did it: false where the
  /// phone has no such channel (the Linux target of the tests) or it failed.
  /// Never throws.
  Future<bool> keepOn();

  /// Lets the screen sleep again, as the phone's own settings say. Returns
  /// whether the phone did it. Never throws.
  Future<bool> release();
}

/// [ScreenAwake] over the method channel of the activity of the
/// application (android/app/src/main/kotlin/.../MainActivity.kt).
final class ChannelScreenAwake implements ScreenAwake {
  /// The screen of the phone, through [channel].
  const ChannelScreenAwake();

  /// The channel the activity listens on.
  static const MethodChannel channel = MethodChannel(
    'io.github.arnauddupuis.universalccrchecklist/screen_awake',
  );

  /// The method that sets the flag.
  static const String keepOnMethod = 'keepOn';

  /// The method that clears it.
  static const String releaseMethod = 'release';

  @override
  Future<bool> keepOn() => _ask(keepOnMethod);

  @override
  Future<bool> release() => _ask(releaseMethod);

  static Future<bool> _ask(String method) async {
    try {
      await channel.invokeMethod<void>(method);
      return true;
    } on MissingPluginException {
      // A target without the channel (the Linux target of the tests): the
      // screen there has no flag to keep.
      return false;
    } on PlatformException {
      return false;
    }
  }
}

/// A [ScreenAwake] that records what it is asked and whether the screen is
/// kept on: for the tests of the screens, which run with no phone.
final class FakeScreenAwake implements ScreenAwake {
  /// The screen, not kept on.
  FakeScreenAwake();

  /// What it was asked, in order: `keepOn` or `release`.
  final List<String> calls = [];

  /// Whether the screen is kept on now.
  bool get isOn => _on;
  bool _on = false;

  @override
  Future<bool> keepOn() async {
    calls.add(ChannelScreenAwake.keepOnMethod);
    _on = true;
    return true;
  }

  @override
  Future<bool> release() async {
    calls.add(ChannelScreenAwake.releaseMethod);
    _on = false;
    return true;
  }
}
