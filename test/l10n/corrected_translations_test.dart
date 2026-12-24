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

// The translations of the three texts that the round K4 of wave 4
// corrected (docs/step-7/reviews/m5/wave-4-report-k4.md, items 19, 20 and
// 21; docs/step-7/reviews/m5/wave-4-review-k4.md, "Should be corrected" 3:
// their translations had no test beyond "not empty / holds its
// placeholders", so the old wording put back in French or German passed;
// decision D69 (d), K4 S3; round K16 (f)).
//
// The words of today are drafts (the content-drafter reviews them): this
// test does not hold them. It holds only that no language is back to the
// wording each text had BEFORE its correction, as the commits of the
// correction removed it from lib/l10n. TEST FIXTURES: those old wordings,
// copied from `git show 908cac0 8bc5104 8ebbc42 -- lib/l10n`; never a text
// of the application.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The wording of each text before its correction, by language.
const Map<String, Map<String, String>> _before = {
  // Item 19 of the round K4 of wave 4, corrected by 908cac0.
  'historyHashDiffers': {
    'en': 'This record does not match its fingerprint: it was changed outside the application.',
    'de': 'Diese Aufzeichnung stimmt nicht mit ihrem Fingerabdruck überein: Sie wurde außerhalb der Anwendung geändert.',
    'es': 'Este registro no coincide con su huella: se modificó fuera de la aplicación.',
    'fr': 'Cet enregistrement ne correspond pas à son empreinte : il a été modifié en dehors de l\'application.',
    'pl': 'Ten zapis nie zgadza się ze swoim odciskiem: został zmieniony poza aplikacją.',
  },
  // Item 20 of the round K4 of wave 4, corrected by 8bc5104.
  'runStartRefusedCells': {
    'en': 'The checklist did not start: on {date}, {positions}. A checklist starts only when each cell position of the unit holds exactly one cell installed on its date: enter or correct the cells first.',
    'de': 'Die Checkliste wurde nicht gestartet: Am {date} {positions}. Eine Checkliste startet nur, wenn jede Zellenposition des Geräts an ihrem Datum genau eine eingebaute Zelle hat: Tragen Sie zuerst die Zellen ein oder korrigieren Sie sie.',
    'es': 'La lista no se ha iniciado: el {date}, {positions}. Una lista solo se inicia cuando cada posición de célula del equipo tiene exactamente una célula instalada en su fecha: introduzca o corrija primero las células.',
    'fr': 'La check-list n\'a pas démarré : le {date}, {positions}. Une check-list ne démarre que si chaque position de cellule du recycleur porte exactement une cellule installée à sa date : saisissez ou corrigez d\'abord les cellules.',
    'pl': 'Lista kontrolna nie została rozpoczęta: w dniu {date} {positions}. Lista kontrolna rozpoczyna się tylko wtedy, gdy w każdej pozycji ogniwa rebreathera jest w jej dniu zamontowane dokładnie jedno ogniwo: najpierw wprowadź lub popraw ogniwa.',
  },
  // Item 21 of the round K4 of wave 4, corrected by 8ebbc42.
  'refusalRunInProgress': {
    'en':
        'A checklist is in progress on this unit: complete or cancel it first.',
    'de': 'Auf diesem Gerät läuft eine Checkliste: Schließen Sie sie zuerst ab oder brechen Sie sie ab.',
    'es': 'Hay una lista de comprobación en curso en este equipo: complétela o cancélela primero.',
    'fr': 'Une check-list est en cours sur ce recycleur : terminez-la ou annulez-la d\'abord.',
    'pl': 'Na tym rebreatherze trwa lista kontrolna: najpierw ją zakończ lub anuluj.',
  },
  // Item 21 of the round K4 of wave 4, corrected by 8ebbc42.
  'unitInProgressNotice': {
    'en': 'A checklist is in progress on this unit. Until it is completed or cancelled, its cells, its number of cells and its options cannot be changed, and the unit cannot be archived or deleted.',
    'de': 'Auf diesem Gerät läuft eine Checkliste. Bis sie abgeschlossen oder abgebrochen ist, können seine Zellen, seine Zellenanzahl und seine Optionen nicht geändert werden, und das Gerät kann weder archiviert noch gelöscht werden.',
    'es': 'Hay una lista de comprobación en curso en este equipo. Hasta que se complete o se cancele, no se pueden cambiar sus células, su número de células ni sus opciones, y el equipo no se puede archivar ni eliminar.',
    'fr': 'Une liste de contrôle est en cours sur ce recycleur. Tant qu\'elle n\'est pas terminée ou annulée, ses cellules, son nombre de cellules et ses options ne peuvent pas être modifiés, et le recycleur ne peut être ni archivé ni supprimé.',
    'pl': 'Na tym rebreatherze trwa lista kontrolna. Dopóki nie zostanie ukończona lub anulowana, nie można zmienić jego ogniw, liczby ogniw ani opcji, a rebreathera nie można zarchiwizować ani usunąć.',
  },
};

Map<String, Object?> _arb(String language) =>
    jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
        as Map<String, Object?>;

void main() {
  for (final MapEntry(key: key, value: byLanguage) in _before.entries) {
    for (final MapEntry(key: language, value: old) in byLanguage.entries) {
      test('$language: $key is not back to its wording before the correction '
          'of wave 4 (K4 S3)', () {
        final now = _arb(language)[key];
        expect(now, isA<String>(), reason: '$key in app_$language.arb');
        expect(now, isNot(old));
      });
    }
  }
}
