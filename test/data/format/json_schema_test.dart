// The JSON Schema of the checklist file format, tied to the decoder.
//
// No JSON Schema package is in pubspec.lock, and none is added in this
// wave: the schema is checked with a validator written here, which knows
// only the keywords the schema uses and fails on any other, so that the
// schema cannot use a rule that nothing checks. The fixtures are INVENTED
// (fixtures.dart).

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/model_decoder.dart';
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart';

import 'fixtures.dart';

const schemaPath = 'assets/format/universal-ccr-checklist-1.schema.json';

/// A validator of the subset of JSON Schema 2020-12 that the schema uses.
final class SubsetValidator {
  SubsetValidator(this.root);

  final Map<String, Object?> root;

  static const annotations = {
    r'$schema',
    r'$id',
    'title',
    'description',
    r'$defs',
  };

  /// The paths where [value] breaks [schema]; empty when it is valid.
  List<String> validate(
    Object? value,
    Map<String, Object?> schema,
    String path,
  ) {
    final out = <String>[];
    for (final MapEntry(:key, value: rule) in schema.entries) {
      if (annotations.contains(key)) continue;
      switch (key) {
        case r'$ref':
          final name = (rule as String).replaceFirst(r'#/$defs/', '');
          final target = (root[r'$defs'] as Map)[name];
          if (target == null) throw StateError('unknown \$ref $rule');
          out.addAll(validate(value, target as Map<String, Object?>, path));
        case 'anyOf':
          final branches = (rule as List)
              .map((s) => validate(value, s as Map<String, Object?>, path))
              .toList();
          if (branches.every((b) => b.isNotEmpty)) {
            out.add('$path: matches no branch of anyOf');
          }
        case 'type':
          final ok = switch (rule) {
            'object' => value is Map,
            'array' => value is List,
            'string' => value is String,
            'integer' => value is int,
            'boolean' => value is bool,
            'null' => value == null,
            _ => throw StateError('unknown type $rule'),
          };
          if (!ok) out.add('$path: not of type $rule');
        case 'const':
          if (value != rule) out.add('$path: not $rule');
        case 'enum':
          if (!(rule as List).contains(value)) out.add('$path: not in $rule');
        case 'pattern':
          if (value is String && !RegExp(rule as String).hasMatch(value)) {
            out.add('$path: "$value" does not match $rule');
          }
        case 'minLength':
          if (value is String && value.length < (rule as int)) {
            out.add('$path: shorter than $rule');
          }
        case 'minimum':
          if (value is num && value < (rule as num)) {
            out.add('$path: below $rule');
          }
        case 'minItems':
          if (value is List && value.length < (rule as int)) {
            out.add('$path: fewer than $rule items');
          }
        case 'minProperties':
          if (value is Map && value.length < (rule as int)) {
            out.add('$path: fewer than $rule properties');
          }
        case 'items':
          if (value is List) {
            for (var i = 0; i < value.length; i++) {
              out.addAll(
                validate(value[i], rule as Map<String, Object?>, '$path[$i]'),
              );
            }
          }
        case 'required':
          if (value is Map) {
            for (final k in rule as List) {
              if (!value.containsKey(k)) out.add('$path: missing $k');
            }
          }
        case 'propertyNames':
          if (value is Map) {
            for (final k in value.keys) {
              out.addAll(validate(k, rule as Map<String, Object?>, '$path.$k'));
            }
          }
        case 'properties':
          if (value is Map) {
            for (final MapEntry(key: k, value: s) in (rule as Map).entries) {
              if (value.containsKey(k)) {
                out.addAll(
                  validate(value[k], s as Map<String, Object?>, '$path.$k'),
                );
              }
            }
          }
        case 'additionalProperties':
          if (value is Map) {
            final known = (schema['properties'] as Map?)?.keys.toSet() ?? {};
            for (final k in value.keys.where((k) => !known.contains(k))) {
              if (rule == false) {
                out.add('$path.$k: not allowed');
              } else {
                out.addAll(
                  validate(value[k], rule as Map<String, Object?>, '$path.$k'),
                );
              }
            }
          }
        default:
          throw StateError('the validator of this test does not know "$key"');
      }
    }
    return out;
  }

  List<String> check(Object? value) => validate(value, root, r'$');
}

void main() {
  final text = File(schemaPath).readAsStringSync();
  final schema = jsonDecode(text) as Map<String, Object?>;
  final validator = SubsetValidator(schema);
  final defs = schema[r'$defs'] as Map<String, Object?>;

  test('the schema is JSON Schema 2020-12 and every keyword it uses is '
      'checked by this test', () {
    expect(schema[r'$schema'], 'https://json-schema.org/draft/2020-12/schema');
    // Walks every rule of every definition: an unknown keyword throws.
    for (final def in defs.values) {
      validator.validate(
        <String, Object?>{},
        def as Map<String, Object?>,
        r'$',
      );
      validator.validate(<Object?>[], def, r'$');
      validator.validate('x', def, r'$');
    }
  });

  test('the schema names every key the decoder knows, and no other', () {
    final withProperties = {
      for (final MapEntry(:key, :value) in defs.entries)
        if ((value as Map).containsKey('properties')) key: value,
    };
    expect(withProperties.keys.toSet(), formatObjectKeys.keys.toSet());
    for (final MapEntry(:key, value: keys) in formatObjectKeys.entries) {
      final def = withProperties[key] as Map;
      expect((def['properties'] as Map).keys.toSet(), keys, reason: key);
      expect(def['additionalProperties'], isFalse, reason: key);
    }
  });

  test('every fixture the decoder accepts is valid under the schema', () {
    final accepted = <Map<String, Object?>>[
      fullModelJson(),
      sealedModelJson(),
      userModelJson(),
      cellTypesJson(),
      appTextsJson(),
    ];
    expect(
      decodeModelFile(
        fullModelJson(),
        origin: ChecklistOrigin.shipped,
      ).isAccepted,
      isTrue,
    );
    expect(
      decodeModelFile(
        userModelJson(),
        origin: ChecklistOrigin.created,
      ).isAccepted,
      isTrue,
    );
    expect(decodeCellTypesFile(cellTypesJson()).isAccepted, isTrue);
    expect(decodeAppTextsFile(appTextsJson()).isAccepted, isTrue);
    const defsOf = [
      'modelFile',
      'modelFile',
      'modelFile',
      'cellTypesFile',
      'appTextsFile',
    ];
    for (var i = 0; i < accepted.length; i++) {
      expect(
        validator.validate(
          accepted[i],
          defs[defsOf[i]] as Map<String, Object?>,
          r'$',
        ),
        isEmpty,
      );
      expect(validator.check(accepted[i]), isEmpty);
    }
  });

  test('the schema refuses what breaks the structure', () {
    final refused = [
      mutate(fullModelJson(), r'$.colour', 'blue'),
      mutate(
        fullModelJson(),
        r'$.lists[0].sections[0].rows[0].values[0].limits[0].number',
        1.5,
      ),
      mutate(
        fullModelJson(),
        r'$.lists[0].sections[0].rows[0].values[0].limits[0].number',
        '1.50',
      ),
      mutate(fullModelJson(), r'$.model.name', {'it': 'x'}),
      mutate(fullModelJson(), r'$.model.cellsByDefault', 3.5),
      mutate(fullModelJson(), r'$.lists', <Object?>[]),
      mutate(
        fullModelJson(),
        r'$.lists[0].sections[0].rows[0].kind',
        'question',
      ),
      mutate(cellTypesJson(), r'$.generalRules[0].defaultFor', 'preBreathe'),
      mutate(appTextsJson(), r'$.texts[0].placeholders', {'Limit': 'x'}),
      mutate(appTextsJson(), r'$.format', 'other'),
    ];
    for (final json in refused) {
      expect(validator.check(json), isNotEmpty);
    }
  });
}
