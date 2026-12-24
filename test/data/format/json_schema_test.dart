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
import 'package:universal_ccr_checklist/data/format/format_error.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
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

  /// Every keyword this validator checks.
  static const keywords = {
    r'$ref',
    'anyOf',
    'type',
    'const',
    'enum',
    'pattern',
    'minLength',
    'maxLength',
    'minimum',
    'minItems',
    'minProperties',
    'items',
    'required',
    'propertyNames',
    'properties',
    'additionalProperties',
  };

  /// Visits every schema inside [schema], and throws on a keyword that this
  /// validator does not check.
  static void walk(Object? schema, String path) {
    if (schema is bool) return;
    if (schema is! Map<String, Object?>) {
      throw StateError('$path is not a schema');
    }
    for (final MapEntry(:key, :value) in schema.entries) {
      if (annotations.contains(key) && key != r'$defs') continue;
      if (!keywords.contains(key) && key != r'$defs') {
        throw StateError(
          'the validator of this test does not know "$key" '
          'at $path',
        );
      }
      switch (key) {
        case r'$defs' || 'properties':
          for (final MapEntry(key: k, value: v)
              in (value! as Map<String, Object?>).entries) {
            walk(v, '$path/$key/$k');
          }
        case 'anyOf':
          final list = value! as List;
          for (var i = 0; i < list.length; i++) {
            walk(list[i], '$path/anyOf/$i');
          }
        case 'items' || 'propertyNames' || 'additionalProperties':
          walk(value, '$path/$key');
      }
    }
  }

  /// Whether [value] is an integer as JSON Schema 2020-12 counts it: a
  /// number with no fractional part, also when it is written 1000.0.
  static bool isInteger(Object? value) =>
      value is int ||
      (value is double && value.isFinite && value == value.truncateToDouble());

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
            'integer' => isInteger(value),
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
          if (value is String && value.runes.length < (rule as int)) {
            out.add('$path: shorter than $rule');
          }
        case 'maxLength':
          if (value is String && value.runes.length > (rule as int)) {
            out.add('$path: longer than $rule');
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

  test('the schema is JSON Schema 2020-12 and every keyword it uses, at '
      'every depth, is checked by this test', () {
    expect(schema[r'$schema'], 'https://json-schema.org/draft/2020-12/schema');
    SubsetValidator.walk(schema, '#');
    // The walk goes down into "properties" and "items": an unknown keyword
    // there is found.
    expect(
      () => SubsetValidator.walk({
        r'$defs': {
          'a': {
            'properties': {
              'b': {
                'items': {'multipleOf': 2},
              },
            },
          },
        },
      }, '#'),
      throwsStateError,
    );
  });

  test('the validator counts integers as JSON Schema does: 1000.0 is an '
      'integer for the schema, and the decoder refuses it (a difference by '
      'design, see the specification)', () {
    expect(SubsetValidator.isInteger(1000.0), isTrue);
    expect(SubsetValidator.isInteger(2.5), isFalse);
    final json = mutate(fullModelJson(), r'$.model.cellsAllowed[1]', 4.0);
    expect(validator.check(json), isEmpty);
    expect(
      decodeModelFileAlone(
        json,
        origin: ChecklistOrigin.shipped,
      ).errors.single.id,
      FormatMessage.mustBeWhole,
    );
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

  test('the words of the type of a value and of a unit by the setting are '
      'the words of the decoder (decision D47)', () {
    final value = (defs['value'] as Map)['properties'] as Map;
    final type = ((value['type'] as Map)['anyOf'] as List).first as Map;
    expect(type['enum'], ValueType.values.map((t) => t.wire).toList());
    expect(
      (value['unitBySetting'] as Map)['enum'],
      UnitBySetting.values.map((u) => u.wire).toList(),
    );
  });

  test('every fixture the decoder accepts is valid under the schema', () {
    final accepted = <Map<String, Object?>>[
      fullModelJson(),
      sealedModelJson(),
      userModelJson(),
      cellTypesJson(),
      appTextsJson(),
    ];
    expect(decodeWithFiles(fullModelJson()).isAccepted, isTrue);
    expect(decodeWithFiles(sealedModelJson()).isAccepted, isTrue);
    expect(
      decodeWithFiles(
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
      mutate(fullModelJson(), r'$.model.name.en', 'a\u202Eb'),
      mutate(fullModelJson(), r'$.model.name.en', 'a\u0000b'),
      mutate(
        fullModelJson(),
        r'$.lists[0].sections[0].rows[0].values[0].limits[0].number',
        '1${'0' * 40}',
      ),
      mutate(fullModelJson(), r'$.lists[0].questions', <Object?>[]),
      mutate(appTextsJson(), r'$.sheet', remove),
    ];
    for (final json in refused) {
      expect(validator.check(json), isNotEmpty);
    }
  });
}
