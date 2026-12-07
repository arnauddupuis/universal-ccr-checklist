import 'package:material_ui/material_ui.dart';

/// One screen of the table of the routes: how it is built from the
/// arguments of its route, of type [A]. A route that takes no arguments has
/// [A] = `Null`.
///
/// [accepts] says whether [A] is the type of given arguments, so that a
/// route with wrong arguments is never built: the navigator gets no route
/// for it, as for an unknown name.
final class AppScreen<A> {
  /// The screen that [builder] builds from arguments of type [A].
  const AppScreen(this._builder);

  final Widget Function(BuildContext context, A arguments) _builder;

  /// Whether [arguments] are arguments of this screen.
  bool accepts(Object? arguments) => arguments is A;

  /// The screen, for [arguments] that it [accepts].
  Widget build(BuildContext context, Object? arguments) =>
      _builder(context, arguments as A);
}
