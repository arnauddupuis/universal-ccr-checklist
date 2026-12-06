import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Where the database lives: its folder, and the folder where SQLite may
/// write its temporary files.
class DatabaseFolders {
  /// The folders [data] and [temporary].
  const DatabaseFolders({required this.data, required this.temporary});

  /// The folder of the database file. It may not exist yet: it is created.
  final Directory data;

  /// The folder of the temporary files of SQLite.
  final Directory temporary;
}

/// Gives the folders of the database.
///
/// An interface of ours over path_provider (plan, "Technical choices": every
/// plugin sits behind an interface of ours), as `LogDirectory` is, so that
/// every test gives temporary folders and none ever opens the database of
/// the application installed on the machine that runs it. Only
/// `lib/main.dart` gives [ApplicationSupportDatabaseLocation].
abstract interface class DatabaseLocation {
  /// The folders. May throw if the platform cannot give them.
  Future<DatabaseFolders> find();
}

/// The [DatabaseLocation] of the application: the application support
/// directory of path_provider, which belongs to the application and is
/// never shown to the diver, and its cache directory for the temporary files
/// of SQLite (as drift_flutter does: docs/step-7/database.md, "The file and
/// its connection").
class ApplicationSupportDatabaseLocation implements DatabaseLocation {
  /// Creates it.
  const ApplicationSupportDatabaseLocation();

  @override
  Future<DatabaseFolders> find() async => DatabaseFolders(
    data: await getApplicationSupportDirectory(),
    temporary: await getApplicationCacheDirectory(),
  );
}
