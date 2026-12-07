import '../../ui/units/new_unit_screen.dart';
import '../../ui/units/unit_screen.dart';
import '../app_screen.dart';
import '../route_arguments.dart';

/// The routes of the units and the cells: task I owns this file. Today the
/// two screens that the home screen opens are stubs.
abstract final class UnitsRoutes {
  /// The creation of a unit (no arguments).
  static const String newUnit = '/units/new';

  /// The screen of a unit ([UnitRoute]).
  static const String unit = '/unit';

  /// The screens of these routes, by name.
  static final Map<String, AppScreen<Object?>> screens = {
    newUnit: AppScreen<Null>((context, _) => const NewUnitScreen()),
    unit: AppScreen<UnitRoute>(
      (context, route) => UnitScreen(unitId: route.unitId),
    ),
  };
}
