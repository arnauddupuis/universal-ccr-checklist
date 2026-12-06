import 'package:material_ui/material_ui.dart';

import '../../core/log/app_log.dart';
import '../../data/repositories/catalogue_repository.dart';
import '../../startup/application_data.dart';

/// Where the home screen stands.
enum HomeStatus {
  /// The data is being opened.
  loading,

  /// The shipped models are listed.
  ready,

  /// The data could not be opened: the failure screen is shown.
  failed,
}

/// The view model of the home screen: what the installed application ships,
/// read from the database through the [CatalogueRepository] of [data].
///
/// It starts opening the data when it is created, beside the disclaimer,
/// which never waits for it (decision D9: the disclaimer sits above
/// everything).
class HomeViewModel extends ChangeNotifier {
  /// The home screen of [data]; a failure is logged to [log].
  HomeViewModel({required this.data, required this.log});

  /// The data of the application.
  final ApplicationData data;

  /// The log of the application.
  final AppLog log;

  HomeStatus _status = HomeStatus.loading;
  List<CatalogueModel> _models = const [];
  bool _disposed = false;

  /// Where the screen stands.
  HomeStatus get status => _status;

  /// The shipped models, once [status] is [HomeStatus.ready].
  List<CatalogueModel> get models => _models;

  /// Opens the data and reads what is shipped. Never throws: a failure is
  /// [HomeStatus.failed].
  Future<void> load() async {
    try {
      final catalogue = await data.catalogue();
      _models = await catalogue.shippedModels();
      _status = HomeStatus.ready;
    } on ApplicationDataException {
      // Logged where it happened, with its stage.
      _status = HomeStatus.failed;
    } catch (error, stackTrace) {
      log.log(
        LogLevel.error,
        'The shipped checklists could not be read',
        error: error,
        stackTrace: stackTrace,
      );
      _status = HomeStatus.failed;
    }
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
