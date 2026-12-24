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

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/settings/shell_settings.dart';
import '../../navigation/app_navigation.dart';
import 'cell_reminders.dart';

/// Runs the passes of the reminders of the age of the cells
/// ([CellReminders.run]) in the language shown (decisions D40 (l), D43
/// (ac), D45 (c)):
///
/// - the first, once the settings of the shell are loaded
///   ([ShellSettings.load], or its time limit): until then the language
///   shown is the phone's, which may not be the one the diver chose
///   (docs/step-7/shell-settings.md, "What the next waves get");
/// - again when the language shown changes ([Localizations.localeOf]: a
///   choice in the settings, or the phone's own language while the setting
///   follows the phone); a change of theme is not one, and runs nothing;
/// - again when the application comes back to the foreground.
///
/// It also opens the screen of the unit of each notification that the diver
/// touches ([CellReminders.unitsTouched]; decision D40 (l)), on top of what
/// is shown ([AppNavigator.openUnitFromNotification]; decision D59 (e)),
/// never before the first frame of the application: a touch that comes
/// earlier (the touch that launched it) waits for that frame.
///
/// It is the `builder` of `MaterialApp`, below its [Localizations] and
/// ABOVE the gate of the disclaimer (decision D59 (c)): the passes run
/// before "Accept"; everything that asks for the permission is a screen,
/// under the gate. It never waits in `build` and catches nothing: the
/// reminders log their own failures.
class CellRemindersRunner extends StatefulWidget {
  /// The runner above [child].
  const CellRemindersRunner({super.key, required this.child});

  /// What it shows: the gate of the disclaimer and the navigator.
  final Widget child;

  @override
  State<CellRemindersRunner> createState() => _CellRemindersRunnerState();
}

class _CellRemindersRunnerState extends State<CellRemindersRunner>
    with WidgetsBindingObserver {
  bool _loading = false;
  bool _loaded = false;

  /// The language of the last pass asked, or null before the first.
  Locale? _ran;

  /// Whether the first frame of the runner has been drawn.
  bool _framed = false;

  /// Whether a frame is asked to open the units of [_touched].
  bool _opening = false;

  /// The units touched that are not open yet, in the order of the touches.
  final List<int> _touched = [];

  StreamSubscription<int>? _touches;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _touches = context.read<CellReminders>().unitsTouched.listen(_touch);
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _framed = true;
      _openTouched();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Not awaited: nothing waits for the end of the listening.
    unawaited(_touches?.cancel());
    super.dispose();
  }

  void _touch(int unitId) {
    _touched.add(unitId);
    if (_framed) _openTouched();
  }

  /// Opens the units touched, in order, once the navigator is there; else
  /// tries again after the next frame.
  void _openTouched() {
    if (!mounted) return;
    final navigator = context.read<AppNavigator>();
    while (_touched.isNotEmpty) {
      if (!navigator.openUnitFromNotification(_touched.first)) {
        if (!_opening) {
          _opening = true;
          SchedulerBinding.instance.addPostFrameCallback((_) {
            _opening = false;
            _openTouched();
          });
          SchedulerBinding.instance.scheduleFrame();
        }
        return;
      }
      _touched.removeAt(0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shown = Localizations.localeOf(context);
    if (!_loading) {
      _loading = true;
      unawaited(_afterLoad());
    }
    if (_loaded && shown != _ran) _runIn(shown);
  }

  /// Waits for the settings of the shell, then for the frame that shows
  /// the language they give, and runs the first pass in it.
  Future<void> _afterLoad() async {
    await context.read<ShellSettings>().load();
    if (!mounted) return;
    _loaded = true;
    // The language chosen reaches MaterialApp at the next frame: the first
    // pass runs after it, in the language then shown (a change of the
    // language at that frame has already run it, through
    // didChangeDependencies).
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _ran != null) return;
      _runIn(Localizations.localeOf(context));
    });
    SchedulerBinding.instance.scheduleFrame();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final shown = _ran;
    if (state == AppLifecycleState.resumed && shown != null) _runIn(shown);
  }

  void _runIn(Locale shown) {
    _ran = shown;
    unawaited(context.read<CellReminders>().run(shown));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
