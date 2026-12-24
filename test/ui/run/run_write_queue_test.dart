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

// The queue of the writes of one screen of a run (decision D34: one write
// for each change of a field, in order). INVENTED values only; the fake
// repository records each write when it starts.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/ui/common/write_outcome.dart';
import 'package:universal_ccr_checklist/ui/run/run_write_queue.dart';

import '../../support/app_fixtures.dart' show RecordingLog;
import '../../support/fake_runs_repository.dart';
import 'run_fixtures.dart';

/// TEST FIXTURE: a repository whose writes each wait for their own
/// completer, so that a test decides which one ends first.
final class _SlowRuns extends FakeRunsRepository {
  final List<Completer<void>> holds = [];
  final List<String> ended = [];

  @override
  Future<SaveOutcome> saveRunText(int runId, RunText field, String text) async {
    final hold = Completer<void>();
    holds.add(hold);
    calls.add('start $text');
    await hold.future;
    ended.add(text);
    return const Saved();
  }
}

void main() {
  test('two fast changes land in the order they were asked: the second '
      'starts only once the first has ended', () async {
    final runs = fakeRunsWith(sidewinderShapedView());
    final queue = RunWriteQueue(
      runs: () async => runs,
      runId: fixtureRunId,
      log: RecordingLog(),
    );
    final first = queue.save(
      (r, id) => r.saveRunText(id, RunText.location, 'F'),
    );
    final second = queue.save(
      (r, id) => r.saveRunText(id, RunText.location, 'Fi'),
    );
    expect(queue.waiting, 2);
    await Future.wait([first, second]);
    expect(runs.calls, [
      'saveRunText(41, location, F)',
      'saveRunText(41, location, Fi)',
    ]);
    expect(queue.waiting, 0);
  });

  test('a slow write and a fast one: the fast one does not start before the '
      'slow one has ended, and each caller gets its own outcome', () async {
    final runs = _SlowRuns()
      ..runs[fixtureRunId] = RunOpened(sidewinderShapedView());
    final queue = RunWriteQueue(
      runs: () async => runs,
      runId: fixtureRunId,
      log: RecordingLog(),
    );
    final slow = queue.save(
      (r, id) => r.saveRunText(id, RunText.location, 'slow'),
    );
    final fast = queue.save(
      (r, id) => r.saveRunText(id, RunText.location, 'fast'),
    );
    await pumpEventQueue();
    expect(runs.calls, ['start slow'], reason: 'the fast one waits');
    runs.holds.single.complete();
    await pumpEventQueue();
    expect(runs.calls, ['start slow', 'start fast']);
    runs.holds.last.complete();
    expect(await slow, isA<WriteDone<SaveOutcome>>());
    expect(await fast, isA<WriteDone<SaveOutcome>>());
    expect(runs.ended, ['slow', 'fast']);
    await queue.drained;
  });

  test('a write that fails is logged once, ends as WriteFailed, and does '
      'not stop the writes after it', () async {
    final log = RecordingLog();
    final runs = fakeRunsWith(sidewinderShapedView())
      ..failures[FakeRunWrite.saveRunText] = StateError('fixture');
    final queue = RunWriteQueue(
      runs: () async => runs,
      runId: fixtureRunId,
      log: log,
    );
    final failed = queue.save(
      (r, id) => r.saveRunText(id, RunText.location, 'F'),
    );
    final next = queue.save(
      (r, id) => r.saveStepState(id, 'fixture.R8', AnswerState.passed),
    );
    expect(await failed, isA<WriteFailed<SaveOutcome>>());
    expect(await next, isA<WriteDone<SaveOutcome>>());
    expect(log.errors.single.message, RunWriteQueue.failure);
    expect(troubleOf(await failed), RunSaveTrouble.failed);
    expect(troubleOf(await next), isNull);
  });

  test('the saves of a timer go through the same queue, in order with the '
      'fields', () async {
    final runs = fakeRunsWith(sidewinderShapedView());
    final queue = RunWriteQueue(
      runs: () async => runs,
      runId: fixtureRunId,
      log: RecordingLog(),
    );
    final start = DateTime.utc(2026, 12, 6, 8, 30);
    unawaited(queue.save((r, id) => r.saveRunText(id, RunText.location, 'F')));
    await queue.saveTimer('fixture.R35', startedAt: start, held: null);
    expect(runs.calls, [
      'saveRunText(41, location, F)',
      'saveTimer(41, fixture.R35, ${start.toIso8601String()}, null)',
    ]);
  });

  test('the outcomes of a save, as a field says them', () {
    expect(troubleOf(const WriteDone<SaveOutcome>(Saved())), isNull);
    expect(
      troubleOf(const WriteDone<SaveOutcome>(SaveRefusedNotStorable())),
      RunSaveTrouble.notStorable,
    );
    expect(
      troubleOf(
        const WriteDone<SaveOutcome>(RunAlreadyClosed(RunState.completed)),
      ),
      RunSaveTrouble.closed,
    );
    expect(
      troubleOf(const WriteDone<SaveOutcome>(RunGone())),
      RunSaveTrouble.closed,
    );
    expect(
      troubleOf(
        WriteDone<SaveOutcome>(
          RefusedCellsAtDate([const RunNoCellAtPosition(1)]),
        ),
      ),
      RunSaveTrouble.cellsAtDate,
    );
    expect(troubleOf(const WriteFailed<SaveOutcome>()), RunSaveTrouble.failed);
  });
}
