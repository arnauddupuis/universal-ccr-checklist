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

// The cases of the history (task H of the trip build): the list of the past
// checklists of a unit and the record of one of them
// (test/ui/screen_cases/screen_case.dart says what a case is). The data is
// INVENTED (test/history/history_fixtures.dart): every outcome, a critical
// warning recorded and warnings below it, the notice of a draft; a record
// with every row kind of the Sidewinder list, a warning at each level, an
// "at least", a "not judged", the check of its fingerprint in each of its
// two notices, an aborted run with its reason and the warning that it could
// not be judged; a record that cannot be fully read.
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show WarningLevel;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/ui/history/history_screen.dart';
import 'package:universal_ccr_checklist/ui/history/record_screen.dart';

import '../../history/history_fixtures.dart';
import '../../support/fake_runs_repository.dart';
import 'screen_case.dart';

/// The screens of the history, in the states worth trying.
final List<ScreenCase> historyCases = [
  ScreenCase(
    name:
        'the past checklists of a draft unit: in progress, completed with '
        'a critical warning, aborted with warnings, completed with none',
    screen: HistoryScreen,
    data: () => historyData(
      FakeRunsRepository()..summariesOf[fixtureUnitId] = fixtureEntries(),
    ),
    open: openHistory,
  ),
  ScreenCase(
    name: 'the past checklists of a unit with none',
    screen: HistoryScreen,
    data: () => historyData(
      FakeRunsRepository()..summariesOf[fixtureUnitId] = const [],
      draft: false,
    ),
    open: openHistory,
  ),
  ScreenCase(
    name:
        'the record of a completed run, every row kind, its fingerprint '
        'changed outside the application',
    screen: RecordScreen,
    data: () => historyData(
      FakeRunsRepository()
        ..records[fixtureRunId] = RecordOpened(
          fixtureRecord(hash: RunHashCheck.differs),
        ),
    ),
    open: (tester) => openRecord(tester, fixtureRunId),
  ),
  ScreenCase(
    name:
        'the record of an aborted run with its reason, not judged at its '
        'abort, its fingerprint not checked',
    screen: RecordScreen,
    data: () => historyData(
      FakeRunsRepository()
        ..records[fixtureRunId] = RecordOpened(
          fixtureRecord(
            state: RunState.aborted,
            abortReason: fixtureAbortReason,
            hash: RunHashCheck.cannotBeChecked,
          ),
        ),
    ),
    open: (tester) => openRecord(tester, fixtureRunId),
  ),
  ScreenCase(
    name: 'the record of an aborted run that cannot be fully read',
    screen: RecordScreen,
    data: () => historyData(
      FakeRunsRepository()
        ..records[fixtureRunId] = RecordUnreadable(
          closedHead(
            fixtureHead(),
            RunState.aborted,
            abortReason: fixtureAbortReason,
          ),
          recorded: [
            RunWarningAt(fixtureNotJudgedAtClosing()),
            RunWarningAt(fixtureWarning(WarningLevel.critical)),
            RunWarningAt(fixtureWarning(WarningLevel.info)),
          ],
          hash: RunHashCheck.differs,
        ),
    ),
    open: (tester) => openRecord(tester, fixtureRunId),
  ),
];
