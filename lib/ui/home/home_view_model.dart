import '../../data/repositories/catalogue_repository.dart';
import '../../data/repositories/units_repository.dart';
import '../../startup/application_data.dart';
import '../common/reading_view_model.dart';

/// What the home screen shows: the units of the diver that are not
/// archived, the default unit first, then the others in the order they were
/// created (decision D44 (i)), each with its installed cells judged today;
/// and what the installed application ships.
final class HomeView {
  /// The view of [units] and [models].
  HomeView({required HomeUnits units, required List<CatalogueModel> models})
    : defaultUnitId = units.defaultUnitId,
      units = List.unmodifiable([
        ...units.units.where((u) => u.unit.id == units.defaultUnitId),
        ...units.units.where((u) => u.unit.id != units.defaultUnitId),
      ]),
      models = List.unmodifiable(models);

  /// The units that are not archived, in the order they are shown.
  final List<UnitToday> units;

  /// The default unit (decision D40 (c)), or null when there is none.
  final int? defaultUnitId;

  /// The shipped models, with their lists (decision D44 (b)).
  final List<CatalogueModel> models;
}

/// The view model of the home screen, read through the repositories of
/// [diver] and [data], never through the layer (decision D43 (ag)).
///
/// It is created above the navigator when the application starts, so that
/// the data is opened while the disclaimer is shown; the disclaimer never
/// waits for it (decision D9). It reads again when a unit, a cell, a level,
/// a setting of the diver or the shipped catalogue changes (the home screen
/// judges with the levels as they are now: decision D40 (h)), and when the
/// day changes: at midnight, or on a return to the foreground on another
/// day. It judges nothing (decision D44 (g)): the repository gives the age
/// of each cell on the day it is asked.
class HomeViewModel extends ReadingViewModel<HomeView> {
  /// The home screen of [diver] and [data] on [day]; a failure is logged to
  /// `log`.
  HomeViewModel({
    required this.diver,
    required this.data,
    required super.day,
    required super.log,
  });

  /// The diver's data: the units and their cells.
  final DiverData diver;

  /// The data of the application: what it ships.
  final ApplicationData data;

  /// The areas of the database that the home screen shows.
  static const Set<DataArea> areas = {
    DataArea.units,
    DataArea.cells,
    DataArea.levels,
    DataArea.settings,
    DataArea.catalogue,
  };

  @override
  String get readFailure => 'The home screen could not be read';

  @override
  Future<Stream<DataChange>> changes() async => (await diver.units()).changes();

  @override
  bool concerns(DataChange change) => change.areas.any(areas.contains);

  @override
  Future<HomeView> read(CalendarDate today) async {
    final units = await (await diver.units()).unitsToday(today);
    final models = await (await data.catalogue()).shippedModels();
    return HomeView(units: units, models: models);
  }
}
