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
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/log/app_log.dart';
import 'package:universal_ccr_checklist/data/settings/settings_repository.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/data/settings/shell_choices.dart';
import 'package:universal_ccr_checklist/data/settings/shell_settings.dart';

import '../../support/app_fixtures.dart';

/// Test fixture: a store that counts its reads, and whose reads and writes
/// can be held until the test lets them go.
class _HeldStore extends InMemorySettingsStore {
  _HeldStore([super.initial]);

  /// The number of reads of each key.
  final Map<SettingKey, int> reads = {};

  /// The writes made, in the order they reached the store.
  final List<(SettingKey, Object?)> writes = [];

  /// When set, every read waits for it.
  Completer<void>? holdReads;

  /// The writes not let go yet, oldest first; when [holdWrites] is true,
  /// every write waits until its completer is completed.
  final List<Completer<void>> heldWrites = [];
  bool holdWrites = false;

  /// When set, the next write, and only that one, waits for it.
  Completer<void>? holdNextWrite;

  Future<void> _read(SettingKey key) async {
    reads[key] = (reads[key] ?? 0) + 1;
    if (holdReads case final Completer<void> hold) {
      await hold.future;
    }
  }

  Future<void> _write() async {
    if (holdNextWrite case final Completer<void> hold) {
      holdNextWrite = null;
      await hold.future;
    }
    if (holdWrites) {
      final held = Completer<void>();
      heldWrites.add(held);
      await held.future;
    }
  }

  // A held read answers with the value kept when it was asked, as a slow
  // platform would: a write made meanwhile does not reach it.

  @override
  Future<String?> readString(SettingKey key) async {
    final value = await super.readString(key);
    await _read(key);
    return value;
  }

  @override
  Future<bool?> readBool(SettingKey key) async {
    final value = await super.readBool(key);
    await _read(key);
    return value;
  }

  @override
  Future<void> writeString(SettingKey key, String value) async {
    await _write();
    writes.add((key, value));
    await super.writeString(key, value);
  }

  @override
  Future<void> writeBool(SettingKey key, bool value) async {
    await _write();
    writes.add((key, value));
    await super.writeBool(key, value);
  }

  @override
  Future<void> remove(SettingKey key) async {
    await _write();
    writes.add((key, null));
    await super.remove(key);
  }
}

/// Test fixture: a store that reads but cannot write.
class _ReadOnlyStore extends InMemorySettingsStore {
  _ReadOnlyStore([super.initial]);

  Never _refuse() => throw StateError('fixture: cannot write');

  @override
  Future<void> writeString(SettingKey key, String value) async => _refuse();

  @override
  Future<void> writeBool(SettingKey key, bool value) async => _refuse();

  @override
  Future<void> remove(SettingKey key) async => _refuse();
}

/// Lets the microtasks and the zero timers run.
Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late RecordingLog log;
  setUp(() => log = RecordingLog());

  ShellSettings over(SettingsStore store) => ShellSettings(
    settings: SettingsRepository(store: store, log: log),
  );

  /// The number of times [shell] notified its listeners.
  int Function() countNotifications(ShellSettings shell) {
    var count = 0;
    shell.addListener(() => count++);
    return () => count;
  }

  test('before the load, the defaults apply and nothing is loaded', () {
    final shell = over(InMemorySettingsStore());
    expect(shell.loaded, isFalse);
    expect(shell.theme, ThemeChoice.phone);
    expect(shell.themeMode, ThemeMode.system);
    expect(shell.language, LanguageChoice.phone);
    expect(shell.locale, isNull);
    expect(shell.translationNoticeDismissed, isFalse);
  });

  test('the load reads each kept value once, notifies once, and writes '
      'nothing', () async {
    final store = _HeldStore({
      SettingKey.themeMode: 'dark',
      SettingKey.language: 'fr',
      SettingKey.translationNoticeDismissed: true,
    });
    final shell = over(store);
    final notified = countNotifications(shell);
    final first = shell.load();
    expect(shell.load(), same(first));
    await first;
    await shell.load();
    expect(shell.loaded, isTrue);
    expect(notified(), 1);
    expect(shell.theme, ThemeChoice.dark);
    expect(shell.themeMode, ThemeMode.dark);
    expect(shell.language, LanguageChoice.french);
    expect(shell.locale, const Locale('fr'));
    expect(shell.translationNoticeDismissed, isTrue);
    expect(store.reads, {
      SettingKey.themeMode: 1,
      SettingKey.language: 1,
      SettingKey.translationNoticeDismissed: 1,
    });
    expect(store.writes, isEmpty);
  });

  // What wave 4 relies on (docs/step-7/shell-settings.md, "The scheduler").
  test('a load asked again after a choice reads nothing, notifies no one, '
      'and leaves the choice', () async {
    final store = _HeldStore({SettingKey.language: 'fr'});
    final shell = over(store);
    await shell.load();
    expect(await shell.chooseLanguage(LanguageChoice.german), isTrue);
    final notified = countNotifications(shell);
    await shell.load();
    expect(notified(), 0);
    expect(shell.loaded, isTrue);
    expect(shell.language, LanguageChoice.german);
    expect(store.reads[SettingKey.language], 1);
  });

  test('the three values are read at the same time', () async {
    final store = _HeldStore()..holdReads = Completer<void>();
    final shell = over(store);
    final loading = shell.load();
    await _settle();
    // All three reads have started while none has answered.
    expect(store.reads, {
      SettingKey.themeMode: 1,
      SettingKey.language: 1,
      SettingKey.translationNoticeDismissed: 1,
    });
    expect(shell.loaded, isFalse);
    store.holdReads!.complete();
    await loading;
    expect(shell.loaded, isTrue);
  });

  test('a store that fails still loads, with the defaults', () async {
    final store = InMemorySettingsStore({
      SettingKey.themeMode: 'dark',
      SettingKey.language: 'fr',
    })..failing = true;
    final shell = over(store);
    await shell.load();
    expect(shell.loaded, isTrue);
    expect(shell.theme, ThemeChoice.phone);
    expect(shell.language, LanguageChoice.phone);
    expect(shell.translationNoticeDismissed, isFalse);
    expect(log.entries, hasLength(3));
  });

  test('a choice applies and notifies before it is kept, and the call then '
      'says that it was kept', () async {
    final store = _HeldStore()..holdWrites = true;
    final shell = over(store);
    await shell.load();
    final notified = countNotifications(shell);

    final theme = shell.chooseTheme(ThemeChoice.dark);
    expect(shell.theme, ThemeChoice.dark);
    expect(shell.themeMode, ThemeMode.dark);
    expect(notified(), 1);
    final language = shell.chooseLanguage(LanguageChoice.german);
    expect(shell.language, LanguageChoice.german);
    expect(shell.locale, const Locale('de'));
    expect(notified(), 2);
    final notice = shell.dismissTranslationNotice();
    expect(shell.translationNoticeDismissed, isTrue);
    expect(notified(), 3);
    await _settle();
    expect(store.writes, isEmpty);

    var done = false;
    unawaited(Future.wait([theme, language, notice]).then((_) => done = true));
    while (store.heldWrites.isNotEmpty || !done) {
      for (final held in [...store.heldWrites]) {
        store.heldWrites.remove(held);
        held.complete();
      }
      await _settle();
    }
    expect(await theme, isTrue);
    expect(await language, isTrue);
    expect(await notice, isTrue);
    expect(store.values, {
      SettingKey.themeMode: 'dark',
      SettingKey.language: 'de',
      SettingKey.translationNoticeDismissed: true,
    });
    expect(notified(), 3);
  });

  test('choosing the phone removes the kept value', () async {
    final store = InMemorySettingsStore({
      SettingKey.themeMode: 'light',
      SettingKey.language: 'pl',
    });
    final shell = over(store);
    await shell.load();
    expect(await shell.chooseTheme(ThemeChoice.phone), isTrue);
    expect(await shell.chooseLanguage(LanguageChoice.phone), isTrue);
    expect(shell.themeMode, ThemeMode.system);
    expect(shell.locale, isNull);
    expect(store.values, isEmpty);
  });

  test('a choice equal to the present one does not notify, and is kept '
      'again', () async {
    final store = _HeldStore({SettingKey.themeMode: 'dark'});
    final shell = over(store);
    await shell.load();
    final notified = countNotifications(shell);
    expect(await shell.chooseTheme(ThemeChoice.dark), isTrue);
    expect(notified(), 0);
    expect(store.writes, [(SettingKey.themeMode, 'dark')]);
  });

  test('two quick choices are kept in the order they were made, also when '
      'the first write is the slower', () async {
    final slow = Completer<void>();
    final store = _HeldStore()..holdNextWrite = slow;
    final shell = over(store);
    await shell.load();
    final first = shell.chooseTheme(ThemeChoice.dark);
    final second = shell.chooseTheme(ThemeChoice.light);
    final third = shell.chooseLanguage(LanguageChoice.spanish);
    await _settle();
    // The first write is held: the two others, which the store would take at
    // once, wait for it.
    expect(store.writes, isEmpty);
    expect(shell.theme, ThemeChoice.light);
    slow.complete();
    expect(await first, isTrue);
    expect(await second, isTrue);
    expect(await third, isTrue);
    expect(store.writes, [
      (SettingKey.themeMode, 'dark'),
      (SettingKey.themeMode, 'light'),
      (SettingKey.language, 'es'),
    ]);
    expect(store.values, {
      SettingKey.themeMode: 'light',
      SettingKey.language: 'es',
    });
  });

  // Adopted from the probe of the review of task D (S1; decision D45 (b)).
  // A widget test only for its clock: a day passes in no time.
  testWidgets('a write that never answers leaves every later choice, of any '
      'key, applied and not kept, and none of their calls ends until it '
      'answers (a write has no time limit)', (tester) async {
    final hung = Completer<void>();
    final store = _HeldStore()..holdNextWrite = hung;
    final shell = over(store);
    await shell.load();
    final notified = countNotifications(shell);
    final ended = <String>[];
    void track(String name, Future<bool> call) =>
        unawaited(call.then((_) => ended.add(name)));

    track('theme', shell.chooseTheme(ThemeChoice.dark));
    track('language', shell.chooseLanguage(LanguageChoice.french));
    track('notice', shell.dismissTranslationNotice());
    track('theme again', shell.chooseTheme(ThemeChoice.light));
    await tester.pump(const Duration(days: 1));

    // Each choice is applied at once and told to the listeners: a screen
    // draws it from the listenable.
    expect(shell.theme, ThemeChoice.light);
    expect(shell.language, LanguageChoice.french);
    expect(shell.translationNoticeDismissed, isTrue);
    expect(notified(), 4);
    // Nothing is kept, and no call has ended: the later ones, of other keys
    // too, wait behind the write that does not answer.
    expect(store.writes, isEmpty);
    expect(store.values, isEmpty);
    expect(ended, isEmpty);

    // When it answers at last, the others follow in their order.
    hung.complete();
    await tester.pump();
    expect(ended, ['theme', 'language', 'notice', 'theme again']);
    expect(store.writes, [
      (SettingKey.themeMode, 'dark'),
      (SettingKey.language, 'fr'),
      (SettingKey.translationNoticeDismissed, true),
      (SettingKey.themeMode, 'light'),
    ]);
  });

  test('a choice made while the load is pending is not overwritten by what '
      'the load reads', () async {
    final store = _HeldStore({
      SettingKey.themeMode: 'dark',
      SettingKey.language: 'fr',
    })..holdReads = Completer<void>();
    final shell = over(store);
    final loading = shell.load();
    await _settle();
    expect(await shell.chooseTheme(ThemeChoice.light), isTrue);
    expect(await shell.chooseLanguage(LanguageChoice.phone), isTrue);
    expect(shell.loaded, isFalse);
    store.holdReads!.complete();
    await loading;
    expect(shell.loaded, isTrue);
    expect(shell.theme, ThemeChoice.light);
    expect(shell.language, LanguageChoice.phone);
    expect(store.values, {SettingKey.themeMode: 'light'});
  });

  test('a dismissal made while the load is pending stays, and a kept one is '
      'not undone by the load', () async {
    final store = _HeldStore()..holdReads = Completer<void>();
    final shell = over(store);
    final loading = shell.load();
    await _settle();
    expect(await shell.dismissTranslationNotice(), isTrue);
    store.holdReads!.complete();
    await loading;
    expect(shell.translationNoticeDismissed, isTrue);
  });

  test('a choice that cannot be kept stays applied, and the call says that '
      'it was not kept (decision D43 (i))', () async {
    final store = _ReadOnlyStore({SettingKey.themeMode: 'light'});
    final shell = over(store);
    await shell.load();
    expect(await shell.chooseTheme(ThemeChoice.dark), isFalse);
    expect(shell.theme, ThemeChoice.dark);
    expect(await shell.chooseLanguage(LanguageChoice.polish), isFalse);
    expect(shell.language, LanguageChoice.polish);
    expect(await shell.dismissTranslationNotice(), isFalse);
    expect(shell.translationNoticeDismissed, isTrue);
    expect(store.values, {SettingKey.themeMode: 'light'});
    expect(log.entries.map((entry) => entry.level), [
      LogLevel.warning,
      LogLevel.warning,
      LogLevel.warning,
    ]);
  });

  test('closed while the load is pending, it reports no error and notifies '
      'no one', () async {
    final store = _HeldStore({SettingKey.themeMode: 'dark'})
      ..holdReads = Completer<void>();
    final shell = over(store);
    final notified = countNotifications(shell);
    final loading = shell.load();
    shell.dispose();
    store.holdReads!.complete();
    await loading;
    expect(notified(), 0);
    expect(shell.loaded, isFalse);
  });

  test('a choice made after it is closed reports no error', () async {
    final store = InMemorySettingsStore();
    final shell = over(store);
    await shell.load();
    shell.dispose();
    expect(await shell.chooseTheme(ThemeChoice.dark), isTrue);
    expect(await shell.chooseLanguage(LanguageChoice.french), isTrue);
    expect(await shell.dismissTranslationNotice(), isTrue);
  });
}
