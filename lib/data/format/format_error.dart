/// The errors of the decoder of the checklist file format.
///
/// Pure Dart: no Flutter import.
library;

/// Why a file, or one of its parts, was refused.
///
/// Each kind has one message, given with the details of the place in
/// [FormatError.message]. The interface translates the kind later.
enum FormatErrorKind {
  /// The text is longer than the caller accepts.
  tooLarge,

  /// The text is not JSON.
  notJson,

  /// An object holds the same key twice.
  duplicateKey,

  /// The file does not say that it is a file of this format.
  notThisFormat,

  /// The file is of another version of the format.
  unsupportedVersion,

  /// The file is of another kind than the one asked for.
  wrongFileKind,

  /// A key that the object does not have.
  unknownKey,

  /// A required key is absent.
  missingKey,

  /// A value of the wrong JSON type.
  wrongType,

  /// A word that is not one of the words allowed here.
  notAllowedWord,

  /// A number of the domain that is not an exact decimal string.
  notExactDecimal,

  /// A whole number that is out of its range.
  outOfRange,

  /// An identifier that does not have its form.
  badIdentifier,

  /// A name of a sheet, a fingerprint, a date or a placeholder name that
  /// does not have its form.
  badForm,

  /// A worksheet column that no row fills.
  notFilled,

  /// An identifier given to two things.
  duplicateIdentifier,

  /// A reference to something that does not exist.
  unknownReference,

  /// A text that is empty, or without the entry of the default language.
  badText,

  /// A text in an unknown language.
  unknownLanguage,

  /// The placeholders of a text are not those its rules ask for.
  badPlaceholder,

  /// A key that this kind of row, value, list or file does not allow.
  notAllowedHere,

  /// A list that holds too few or too many elements.
  wrongCount,

  /// An undecided value in a file that is not a draft.
  undecidedOutsideDraft,

  /// A maximum duration that offers "keep going".
  maximumKeepsGoing,

  /// A limit or rule in another unit than what it judges.
  unitMismatch,

  /// A default duration on a row without the role it is the default of.
  defaultWithoutRole,

  /// A pre-breathe whose tick is mandatory.
  mandatoryPreBreathe,

  /// A duration or a divisor that is zero.
  zeroNumber,

  /// A key without the sources a shipped file must give.
  missingSource,

  /// Not an error: the sheet of a file that is not shipped was read and not
  /// kept. Given in [FormatResult.notices].
  ignoredSheet,

  /// Not an error: the sources of the limits, rules and durations of a file
  /// that is not shipped were read and not kept. Given in
  /// [FormatResult.notices].
  ignoredSources,
}

/// One error of a file: where it is and what is wrong.
final class FormatError {
  /// An error of [kind] at [path], explained by [message].
  const FormatError(this.path, this.kind, this.message);

  /// The place in the file, from `$` (the whole file), for example
  /// `$.lists[0].sections[1].rows[3].values[0].unit`.
  final String path;

  /// The kind of error.
  final FormatErrorKind kind;

  /// What is wrong, in words a person who writes a checklist file can act
  /// on.
  final String message;

  @override
  bool operator ==(Object other) =>
      other is FormatError &&
      other.path == path &&
      other.kind == kind &&
      other.message == message;

  @override
  int get hashCode => Object.hash(path, kind, message);

  @override
  String toString() => '$path: $message (${kind.name})';
}

/// The outcome of decoding a file: the file, or the errors, never both.
final class FormatResult<T> {
  /// A file that was accepted, with the [notices] of what was ignored.
  const FormatResult.accepted(T this.file, {this.notices = const []})
    : errors = const [];

  /// A file that was refused, with every error found.
  const FormatResult.refused(this.errors) : file = null, notices = const [];

  /// The file, or null when it was refused.
  final T? file;

  /// The errors; empty when the file was accepted.
  final List<FormatError> errors;

  /// What the decoder read and did not keep, for example the sheet of a
  /// file that is not shipped.
  final List<FormatError> notices;

  /// Whether the file was accepted.
  bool get isAccepted => file != null;
}
