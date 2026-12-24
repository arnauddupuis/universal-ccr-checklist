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

import 'package:flutter/widgets.dart';

/// Shown in place of a part of the screen that failed to build, in release
/// mode (see `runWithErrorHandlers`).
///
/// It depends on no theme, localisation or text direction from above, since
/// it can be built anywhere in the tree, even above the application widget.
/// The caller gives the [message], already translated; the error itself has
/// already been logged by the framework handler.
class BrokenPart extends StatelessWidget {
  /// Creates the placeholder with the text the diver reads.
  const BrokenPart({
    super.key,
    required this.message,
    this.textDirection,
    this.style,
  });

  /// The text shown to the diver, given by the caller.
  final String message;

  /// The direction of [message]; when null, the direction of the context if
  /// there is one, else left to right.
  final TextDirection? textDirection;

  /// The style of [message]; when null, the default text style of the
  /// context.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection:
          textDirection ?? Directionality.maybeOf(context) ?? TextDirection.ltr,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(message, style: style, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
