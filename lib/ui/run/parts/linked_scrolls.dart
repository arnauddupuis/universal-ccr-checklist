import 'package:material_ui/material_ui.dart';

/// The sideways scrolls of the lines of one table, moved together: when the
/// diver scrolls one line, every other line follows, so that the columns
/// stay one under the other while the first column of each line stays in
/// view (rule R7.3 of docs/step-5/research/uiux.md: the worksheet "scrolls
/// horizontally with the first column (the sensor) locked").
///
/// Each line keeps its own [Scrollable], so that a screen reader can scroll
/// any line, and reads the cells of a line in their order.
class LinkedScrolls {
  final Map<Key, ScrollController> _controllers = {};
  double _offset = 0;
  bool _moving = false;

  /// The controller of the line [line]: the same one at every build.
  ScrollController add(Key line) => _controllers.putIfAbsent(line, () {
    final controller = ScrollController(initialScrollOffset: _offset);
    controller.addListener(() => _moved(controller));
    return controller;
  });

  void _moved(ScrollController moved) {
    if (_moving || !moved.hasClients) return;
    _moving = true;
    _offset = moved.offset;
    for (final controller in _controllers.values) {
      if (identical(controller, moved) || !controller.hasClients) continue;
      final position = controller.position;
      if (!position.hasContentDimensions) continue;
      final target = _offset.clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      if (position.pixels != target) controller.jumpTo(target);
    }
    _moving = false;
  }

  /// Releases every controller.
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _controllers.clear();
  }
}
