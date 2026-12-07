import '../../ui/home/home_screen.dart';
import '../app_screen.dart';

/// The routes of the home screen (task G).
abstract final class HomeRoutes {
  /// The home screen, the first and only screen at start.
  static const String home = '/';

  /// The screens of these routes, by name.
  static final Map<String, AppScreen<Object?>> screens = {
    home: AppScreen<Null>((context, _) => const HomeScreen()),
  };
}
