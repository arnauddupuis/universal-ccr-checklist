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

import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Gives the directory of the log of the application.
///
/// An interface of ours over path_provider (plan, "Technical choices": every
/// plugin sits behind an interface of ours), so that tests give a temporary
/// directory.
abstract interface class LogDirectory {
  /// The directory the log is written in. It may not exist yet: the log
  /// creates it. May throw if the platform cannot give it.
  Future<Directory> find();
}

/// The [LogDirectory] of the application: a folder `logs` inside the
/// application support directory of path_provider, which belongs to the
/// application and is never shown to the diver.
class ApplicationSupportLogDirectory implements LogDirectory {
  /// Creates it.
  const ApplicationSupportLogDirectory();

  /// The name of the folder of the log inside the application support
  /// directory.
  static const String folderName = 'logs';

  @override
  Future<Directory> find() async {
    final support = await getApplicationSupportDirectory();
    return Directory('${support.path}${Platform.pathSeparator}$folderName');
  }
}
