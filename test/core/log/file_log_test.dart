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

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/log/app_log.dart';
import 'package:universal_ccr_checklist/core/log/file_log.dart';

/// Test fixture: an enum standing for an enum of the application.
enum _Kind { completed }

void main() {
  late Directory temp;
  late DateTime now;
  late List<String> console;

  // Test fixture: a fixed instant, advanced by hand.
  DateTime clock() => now;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('file_log_test');
    now = DateTime.utc(2026, 12, 5, 10, 30, 0);
    console = [];
  });

  tearDown(() {
    if (temp.existsSync()) {
      temp.deleteSync(recursive: true);
    }
  });

  FileLog makeLog({
    Directory? directory,
    int maxFileBytes = 1000,
    int backupFiles = 2,
    bool debugMode = true,
  }) => FileLog(
    directory: directory ?? Directory('${temp.path}/logs'),
    clock: clock,
    maxFileBytes: maxFileBytes,
    backupFiles: backupFiles,
    debugMode: debugMode,
    console: console.add,
  );

  test('writes one line per entry with time, level, message and fields', () {
    final log = makeLog();
    log.log(
      LogLevel.info,
      'Run saved',
      fields: [
        LogField.count('steps', 31),
        LogField.flag('aborted', false),
        LogField.kind('status', _Kind.completed),
        LogField.duration('took', const Duration(milliseconds: 12)),
      ],
    );
    now = now.add(const Duration(seconds: 1));
    expect(log.log(LogLevel.warning, 'Second'), isTrue);

    expect(
      log.currentFile.readAsStringSync(),
      '2026-12-05T10:30:00.000Z INFO Run saved steps=31 aborted=false '
      'status=completed took=12ms\n'
      '2026-12-05T10:30:01.000Z WARNING Second\n',
    );
    expect(log.failedWrites, 0);
    expect(log.lastFailure, isNull);
  });

  test('writes the time in UTC whatever the zone of the clock', () {
    now = DateTime.utc(2026, 12, 5, 10).toLocal();
    final log = makeLog()..log(LogLevel.debug, 'm');
    expect(log.readAll(), startsWith('2026-12-05T10:00:00.000Z DEBUG m'));
  });

  test('writes the type of an error, never its text, and its stack trace', () {
    final log = makeLog();
    // Test fixture: a parse error that quotes what was typed.
    const typed = 'Diver typed 10,2 and Jane Doe';
    final stack = StackTrace.fromString('#0 main (file.dart:1)\n\n#1 run');
    log.log(
      LogLevel.error,
      'Parse failed',
      error: const FormatException('bad', typed),
      stackTrace: stack,
    );
    final text = log.readAll();
    expect(text, isNot(contains('10,2')));
    expect(text, isNot(contains('Jane')));
    expect(
      text,
      '2026-12-05T10:30:00.000Z ERROR Parse failed error=FormatException\n'
      '  #0 main (file.dart:1)\n'
      '  #1 run\n',
    );
  });

  test('keeps an entry on one line by escaping line breaks', () {
    final log = makeLog()..log(LogLevel.info, 'a\nb\r\\c');
    expect(
      log.readAll(),
      endsWith(
        r' INFO a\nb\r\\c'
        '\n',
      ),
    );
  });

  test('field names are cleaned so that a line always parses', () {
    expect(LogField.count('a b=c', 1).toString(), 'a_b_c=1');
    expect(LogField.flag('', true).toString(), '_=true');
  });

  test('rotates at the cap, keeps the given number of older files', () {
    final log = makeLog(maxFileBytes: 100, backupFiles: 2);
    // Each entry is the time and ' INFO ' (30 bytes), 20 bytes and '\n'.
    final entries = [for (var i = 0; i < 8; i++) 'entry $i'.padRight(20, '.')];
    for (final entry in entries) {
      log.log(LogLevel.info, entry);
    }
    final dir = Directory('${temp.path}/logs');
    final names = dir.listSync().map((f) => f.uri.pathSegments.last).toList()
      ..sort();
    expect(names, ['app.log', 'app.log.1', 'app.log.2']);
    for (final name in names) {
      final size = File('${dir.path}/$name').lengthSync();
      expect(size, lessThanOrEqualTo(100));
    }
    // 51 bytes per entry: two would make 102 bytes, so each file holds one,
    // and the three files hold the last three entries.
    final text = log.readAll();
    expect(text, isNot(contains('entry 4')));
    expect(text, contains('entry 5'));
    expect(text, contains('entry 7'));
    expect(text.indexOf('entry 5'), lessThan(text.indexOf('entry 7')));
    expect(log.failedWrites, 0);
  });

  test('with no older file kept, rotation starts the file again', () {
    final log = makeLog(maxFileBytes: 60, backupFiles: 0);
    log.log(LogLevel.info, 'first');
    log.log(LogLevel.info, 'second'.padRight(25, '.'));
    expect(log.readAll(), isNot(contains('first')));
    expect(log.readAll(), contains('second'));
  });

  test('an entry larger than the cap is cut to fit, never mid-character', () {
    final log = makeLog(maxFileBytes: 50);
    log.log(LogLevel.info, 'é' * 100);
    final bytes = log.currentFile.readAsBytesSync();
    expect(bytes.length, lessThanOrEqualTo(50));
    final text = utf8.decode(bytes);
    expect(text, endsWith(' [cut]\n'));
  });

  test('survives a directory that cannot be written, and says so', () {
    // A path below a regular file can never be created.
    final blocker = File('${temp.path}/blocker')..writeAsStringSync('x');
    final log = makeLog(directory: Directory('${blocker.path}/logs'));

    expect(log.log(LogLevel.error, 'lost'), isFalse);
    expect(log.log(LogLevel.error, 'lost again'), isFalse);

    expect(log.failedWrites, 2);
    expect(log.lastFailure, isA<FileSystemException>());
    expect(console, hasLength(2));
    expect(console.first, startsWith('FileLog: could not write an entry'));
    expect(log.readAll(), isEmpty);
  });

  test('in release, a failure to write is counted and not printed', () {
    final blocker = File('${temp.path}/blocker')..writeAsStringSync('x');
    final log = makeLog(
      directory: Directory('${blocker.path}/logs'),
      debugMode: false,
    )..log(LogLevel.error, 'lost');
    expect(log.failedWrites, 1);
    expect(console, isEmpty);
  });

  test('the reader returns what was written, across files', () {
    final log = makeLog(maxFileBytes: 200);
    final written = StringBuffer();
    for (var i = 0; i < 6; i++) {
      final entry = FileLog.formatEntry(now, LogLevel.info, 'message $i');
      written.write(entry);
      log.log(LogLevel.info, 'message $i');
    }
    expect(Directory('${temp.path}/logs').listSync(), hasLength(2));
    expect(log.readAll(), written.toString());
  });

  test('the reader returns an empty text when nothing was written', () {
    expect(makeLog().readAll(), isEmpty);
  });

  test('the reader throws when a file exists but cannot be read', () {
    final log = makeLog();
    // A directory in place of the log file exists but cannot be read.
    Directory(log.currentFile.path).createSync(recursive: true);
    expect(log.readAll, throwsA(isA<FileSystemException>()));
  });

  test('an entry given a time is written with that time', () {
    final log = makeLog()
      ..log(LogLevel.info, 'm', time: DateTime.utc(2026, 1, 2, 3, 4, 5));
    expect(log.readAll(), startsWith('2026-01-02T03:04:05.000Z INFO m'));
  });

  group('sizes that cannot work are refused, also in release', () {
    test('a cap that cannot hold the cut marker', () {
      expect(() => makeLog(maxFileBytes: 7), throwsArgumentError);
      expect(() => makeLog(maxFileBytes: 0), throwsArgumentError);
      expect(makeLog(maxFileBytes: 8).maxFileBytes, 8);
    });

    test('a negative number of older files', () {
      expect(() => makeLog(backupFiles: -1), throwsArgumentError);
    });
  });

  group('a rotation that fails does not stop the log', () {
    test('an older file that cannot be replaced', () {
      final log = makeLog(maxFileBytes: 100, backupFiles: 2);
      // A directory where the oldest file goes cannot be deleted as a file.
      Directory('${temp.path}/logs/app.log.2').createSync(recursive: true);
      final entries = [
        for (var i = 0; i < 6; i++) 'entry $i'.padRight(20, '.'),
      ];
      for (final entry in entries) {
        expect(log.log(LogLevel.info, entry), isTrue);
      }
      // 51 bytes per entry: entries 1 to 5 each need a rotation. The first
      // one only moves app.log to app.log.1; the four after it cannot move
      // app.log.1 onto the directory app.log.2.
      expect(log.failedWrites, 0);
      expect(log.failedRotations, 4);
      expect(log.lastFailure, isA<FileSystemException>());
      expect(log.currentFile.lengthSync(), lessThanOrEqualTo(100));
      expect(log.currentFile.readAsStringSync(), contains('entry 5'));
      // Writing goes on, but reading the whole log still fails while a
      // directory sits in the place of an older file.
      expect(log.readAll, throwsA(isA<FileSystemException>()));
      expect(console, everyElement(startsWith('FileLog: could not rotate')));

      // A new log on the same directory writes too.
      final again = makeLog(maxFileBytes: 100, backupFiles: 2);
      expect(again.log(LogLevel.info, 'again'.padRight(20, '.')), isTrue);
      expect(again.failedWrites, 0);
      expect(again.currentFile.readAsStringSync(), contains('again'));
    });

    test('in release, a failed rotation is counted and not printed', () {
      final log = makeLog(maxFileBytes: 60, backupFiles: 1, debugMode: false);
      Directory('${temp.path}/logs/app.log.1').createSync(recursive: true);
      log.log(LogLevel.info, 'first');
      expect(log.log(LogLevel.info, 'second'.padRight(25, '.')), isTrue);
      expect(log.failedRotations, 1);
      expect(console, isEmpty);
    });
  });

  test('an empty read does not prove that nothing was logged', () {
    final dir = Directory('${temp.path}/logs');
    final log = makeLog(directory: dir)..log(LogLevel.info, 'two');
    // The directory is replaced by a regular file after a write.
    dir.deleteSync(recursive: true);
    File(dir.path).writeAsStringSync('x');

    expect(log.log(LogLevel.info, 'three'), isFalse);
    expect(log.readAll(), isEmpty);
    expect(log.failedWrites, 1);
  });
}
