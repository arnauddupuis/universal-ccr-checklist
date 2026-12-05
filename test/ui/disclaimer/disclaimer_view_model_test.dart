import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/settings/settings_repository.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_view_model.dart';

import '../../support/app_fixtures.dart';

DisclaimerViewModel _over(InMemorySettingsStore store) => DisclaimerViewModel(
  settings: SettingsRepository(store: store, log: RecordingLog()),
);

void main() {
  // REQUIREMENTS.md, line 11: "It is shown when the application starts,
  // with a "do not show anymore" checkbox, and an "Accept" button blocks the
  // application until it is accepted."

  test('starts loading, then must be accepted on a new store', () async {
    final viewModel = _over(InMemorySettingsStore());
    expect(viewModel.status, DisclaimerStatus.loading);
    await viewModel.load();
    expect(viewModel.status, DisclaimerStatus.mustAccept);
    expect(viewModel.doNotShowAgain, isFalse);
  });

  test('is accepted at load when the diver chose so earlier', () async {
    final viewModel = _over(
      InMemorySettingsStore({SettingKey.disclaimerDoNotShowAgain: true}),
    );
    await viewModel.load();
    expect(viewModel.status, DisclaimerStatus.accepted);
  });

  test('reads the setting once', () async {
    final store = InMemorySettingsStore();
    final viewModel = _over(store);
    final first = viewModel.load();
    expect(viewModel.load(), same(first));
    await first;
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

  test('accept opens the application and keeps the box', () async {
    final store = InMemorySettingsStore();
    final viewModel = _over(store);
    await viewModel.load();
    viewModel.setDoNotShowAgain(true);
    expect(await viewModel.accept(), isTrue);
    expect(viewModel.status, DisclaimerStatus.accepted);
    expect(store.values[SettingKey.disclaimerDoNotShowAgain], isTrue);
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
