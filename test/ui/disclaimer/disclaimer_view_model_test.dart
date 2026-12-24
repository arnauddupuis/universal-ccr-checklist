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

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/settings/settings_repository.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_view_model.dart';

import '../../support/app_fixtures.dart';

/// Test fixture: a store whose reads wait until [answer] is called.
class _SlowStore extends InMemorySettingsStore {
  final Completer<void> _gate = Completer<void>();

  void answer() => _gate.complete();

  @override
  Future<int?> readInt(SettingKey key) async {
    await _gate.future;
    return super.readInt(key);
  }
}

DisclaimerViewModel _over(InMemorySettingsStore store, {int? textVersion}) =>
    DisclaimerViewModel(
      settings: SettingsRepository(store: store, log: RecordingLog()),
      textVersion: textVersion ?? disclaimerTextVersion,
    );

void main() {
  // INT-09, INT-10, INT-11. REQUIREMENTS.md, line 11: "It is shown when the application starts,
  // with a "Do not show anymore" checkbox, and an "Accept" button blocks the
  // application until it is accepted."

  test('shows the present text by default', () {
    final viewModel = DisclaimerViewModel(
      settings: SettingsRepository(
        store: InMemorySettingsStore(),
        log: RecordingLog(),
      ),
    );
    expect(viewModel.textVersion, disclaimerTextVersion);
  });

  test('starts loading, then must be accepted on a new store', () async {
    final viewModel = _over(InMemorySettingsStore());
    expect(viewModel.status, DisclaimerStatus.loading);
    await viewModel.load();
    expect(viewModel.status, DisclaimerStatus.mustAccept);
    expect(viewModel.doNotShowAgain, isFalse);
  });

  test('is accepted at load when the diver chose so earlier for this '
      'text', () async {
    final viewModel = _over(storeWithDisclaimerSkipped());
    await viewModel.load();
    expect(viewModel.status, DisclaimerStatus.accepted);
  });

  test('must be accepted again when the text changed (present behaviour, '
      'not decided: question U9)', () async {
    // Test fixture: the next version of the text.
    final viewModel = _over(
      storeWithDisclaimerSkipped(),
      textVersion: disclaimerTextVersion + 1,
    );
    await viewModel.load();
    expect(viewModel.status, DisclaimerStatus.mustAccept);
  });

  test('reads the setting once', () async {
    final store = InMemorySettingsStore();
    final viewModel = _over(store);
    final first = viewModel.load();
    expect(viewModel.load(), same(first));
    await first;
  });

  test('a reading that ends after dispose changes nothing and throws '
      'nothing', () async {
    final store = _SlowStore();
    final viewModel = _over(store);
    final loading = viewModel.load();
    viewModel.dispose();
    store.answer();
    await loading;
    expect(viewModel.status, DisclaimerStatus.loading);
  });

  test('the box changes only while the disclaimer is shown', () async {
    final viewModel = _over(InMemorySettingsStore());
    var notified = 0;
    viewModel.addListener(() => notified++);
    viewModel.setDoNotShowAgain(true);
    expect(viewModel.doNotShowAgain, isFalse);

    await viewModel.load();
    notified = 0;
    viewModel.setDoNotShowAgain(true);
    viewModel.setDoNotShowAgain(true);
    expect(viewModel.doNotShowAgain, isTrue);
    expect(notified, 1);
  });

  test('accept with the box ticked opens the application and keeps the '
      'version of the text', () async {
    final store = InMemorySettingsStore();
    // Test fixture: a version of the text.
    final viewModel = _over(store, textVersion: 7);
    await viewModel.load();
    viewModel.setDoNotShowAgain(true);
    expect(await viewModel.accept(), isTrue);
    expect(viewModel.status, DisclaimerStatus.accepted);
    expect(store.values, {SettingKey.disclaimerDoNotShowForVersion: 7});
  });

  test('accept with the box unticked keeps nothing', () async {
    final store = InMemorySettingsStore({
      SettingKey.disclaimerDoNotShowForVersion: disclaimerTextVersion + 1,
    });
    final viewModel = _over(store);
    await viewModel.load();
    expect(await viewModel.accept(), isTrue);
    expect(store.values, isEmpty);
  });

  test('accept does nothing while loading or once accepted', () async {
    final store = InMemorySettingsStore();
    final viewModel = _over(store);
    expect(await viewModel.accept(), isFalse);
    expect(viewModel.status, DisclaimerStatus.loading);
    await viewModel.load();
    await viewModel.accept();
    expect(await viewModel.accept(), isFalse);
  });

  test(
    'loading again after accept does not show the disclaimer again',
    () async {
      final viewModel = _over(InMemorySettingsStore());
      await viewModel.load();
      await viewModel.accept();
      await viewModel.load();
      expect(viewModel.status, DisclaimerStatus.accepted);
    },
  );
}
