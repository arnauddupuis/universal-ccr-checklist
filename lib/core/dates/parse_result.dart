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
