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

/// The outcome of a strict parser: a value, or the reason it was refused.
sealed class ParseResult<T, E extends Enum> {
  /// Lets [Parsed] and [Refused], the only two outcomes, be constant.
  const ParseResult();
}

/// The text was accepted and gave [value].
final class Parsed<T, E extends Enum> extends ParseResult<T, E> {
  /// Wraps the value read from the text.
  const Parsed(this.value);

  /// The value read from the text.
  final T value;

  @override
  bool operator ==(Object other) =>
      other is Parsed<T, E> && other.value == value;

  @override
  int get hashCode => Object.hash(Parsed, value);

  @override
  String toString() => 'Parsed($value)';
}

/// The text was refused, for [reason].
final class Refused<T, E extends Enum> extends ParseResult<T, E> {
  /// Wraps the reason the text was refused.
  const Refused(this.reason);

  /// Why the text was refused.
  final E reason;

  @override
  bool operator ==(Object other) =>
      other is Refused<T, E> && other.reason == reason;

  @override
  int get hashCode => Object.hash(Refused, reason);

  @override
  String toString() => 'Refused(${reason.name})';
}
