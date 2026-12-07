import '../../ui/settings/settings_screen.dart';
import '../app_screen.dart';

/// The routes of the settings and of the editor of the levels: task H owns
/// this file. Today the settings screen is a stub.
abstract final class SettingsRoutes {
  /// The settings (no arguments).
  static const String settings = '/settings';

  /// The screens of these routes, by name.
  static final Map<String, AppScreen<Object?>> screens = {
    settings: AppScreen<Null>((context, _) => const SettingsScreen()),
  };
}
