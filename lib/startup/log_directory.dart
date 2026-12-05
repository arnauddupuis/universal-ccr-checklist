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
