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

import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

/// The bar at the top of every screen (decision D53 (g)), given to
/// `Scaffold.appBar` in place of `AppBar`: the title of the screen, the
/// button back when the route can be left, and the [actions].
///
/// The title WRAPS, with no limit of lines, and the bar is as tall as its
/// title: its height follows the size of the text that the phone asks for
/// (`MediaQuery.textScalerOf`), so that no title is cut at the largest text
/// size of Android on a small phone (rule R2.9 of
/// `docs/step-5/research/uiux.md`: "no clipped, truncated or overlapping
/// text"). The `AppBar` of material_ui holds its title on one line in a bar
/// of a fixed height, and cuts it.
///
/// It takes the colours of the bar of material_ui (the surface of the
/// colour scheme, its text and icons in the colour on the surface), the
/// style `titleLarge` of the text theme, and keeps the title a header that
/// names the route for a screen reader, as `AppBar` does.
class ScreenBar extends StatelessWidget implements PreferredSizeWidget {
  /// The bar of a screen titled [title] (its text widget keyed [titleKey]),
  /// with [actions] at its end; with [back] false, no button back, even when
  /// the route can be left (the disclaimer, above every route).
  const ScreenBar({
    super.key,
    required this.title,
    this.titleKey,
    this.actions = const [],
    this.back = true,
  });

  /// The title of the screen.
  final String title;

  /// The key of the text of the title, for the tests.
  final Key? titleKey;

  /// The buttons at the end of the bar.
  final List<Widget> actions;

  /// Whether the bar shows the button back when the route can be left.
  final bool back;

  /// How tall the `Scaffold` lets the bar be, at most: `Scaffold` holds its
  /// app bar within the preferred size of it, and this bar is as tall as its
  /// title, which no other widget can measure before it is laid out; so it
  /// asks for more than any screen, and takes only what its title needs.
  static const double _mostHeight = 4096;

  @override
  Size get preferredSize => const Size.fromHeight(_mostHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final background = scheme.surface;
    final foreground = scheme.onSurface;
    final route = ModalRoute.of(context);
    final leading = back && (route?.impliesAppBarDismissal ?? false)
        ? (route is PageRoute<dynamic> && route.fullscreenDialog
              ? const CloseButton()
              : const BackButton())
        : null;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: ThemeData.estimateBrightnessForColor(background) == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Material(
        color: background,
        child: SafeArea(
          bottom: false,
          child: IconTheme.merge(
            data: IconThemeData(color: foreground),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: kToolbarHeight),
              child: Row(
                children: [
                  if (leading != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 4),
                      child: leading,
                    ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        leading == null ? 16 : 12,
                        8,
                        actions.isEmpty ? 16 : 8,
                        8,
                      ),
                      child: Semantics(
                        header: true,
                        namesRoute: true,
                        child: Text(
                          title,
                          key: titleKey,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: foreground,
                          ),
                        ),
                      ),
                    ),
                  ),
                  ...actions,
                  if (actions.isNotEmpty) const SizedBox(width: 4),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
