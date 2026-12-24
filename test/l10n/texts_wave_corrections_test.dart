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

// The texts that the corrections of the texts wave changed (the reviews
// docs/step-7/reviews/app-texts-1/domain-check-outcome.md, items 1, 3, 6, 7
// and 8): each said more than the code does. The words of today are drafts
// (Arnaud reads them on docs/content/app-texts.md): this test does not hold
// them. It holds only that no language is back to the wording each text had
// BEFORE its correction. TEST FIXTURES: those old wordings, copied by a
// script from `git show c6f94c6:lib/l10n/app_<language>.arb`; never a text of
// the application.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The wording of each text before its correction, by language.
const Map<String, Map<String, String>> _before = {
  'timerAlertChannelDescription': {
    'en': 'An alert at the end of the timer of a checklist step, also when the phone is locked or the application is in the background.',
    'de': 'Ein Alarm am Ende des Timers eines Schritts einer Checkliste, auch wenn das Telefon gesperrt ist oder die Anwendung im Hintergrund läuft.',
    'es': 'Una alerta al final del temporizador de un paso de una lista de comprobación, también cuando el teléfono está bloqueado o la aplicación está en segundo plano.',
    'fr': 'Une alerte à la fin du minuteur d\'une étape d\'une liste de contrôle, aussi quand le téléphone est verrouillé ou que l\'application est en arrière-plan.',
    'pl': 'Alert po zakończeniu minutnika kroku listy kontrolnej, także gdy telefon jest zablokowany lub aplikacja działa w tle.',
  },
  'historyRecordUnreadable': {
    'en': 'This record cannot be fully read: only its outcome, its date, the warnings recorded and the check of its fingerprint are shown.',
    'de': 'Diese Aufzeichnung kann nicht vollständig gelesen werden: Nur ihr Ergebnis, ihr Datum, die aufgezeichneten Warnungen und die Prüfung ihres Fingerabdrucks werden angezeigt.',
    'es': 'Este registro no se puede leer por completo: solo se muestran su resultado, su fecha, las advertencias registradas y la comprobación de su huella.',
    'fr': 'Cet enregistrement ne peut pas être lu en entier : seuls son issue, sa date, les avertissements enregistrés et la vérification de son empreinte sont affichés.',
    'pl': 'Tego zapisu nie można w pełni odczytać: pokazano tylko jego wynik, datę, zapisane ostrzeżenia i sprawdzenie jego odcisku.',
  },
  'settingsRemindersSettingsFailed': {
    'en': 'The settings of Android could not be opened; they are found in the settings of the phone, under Apps, then CCR Checklist, then Notifications.',
    'de': 'Die Einstellungen von Android konnten nicht geöffnet werden; sie befinden sich in den Einstellungen des Telefons unter Apps, dann CCR Checklist, dann Benachrichtigungen.',
    'es': 'No se pudieron abrir los ajustes de Android; se encuentran en los ajustes del teléfono, en Aplicaciones, luego CCR Checklist, luego Notificaciones.',
    'fr': 'Les réglages d\'Android n\'ont pas pu être ouverts ; ils se trouvent dans les paramètres du téléphone, sous Applications, puis CCR Checklist, puis Notifications.',
    'pl': 'Nie udało się otworzyć ustawień Androida; znajdują się w ustawieniach telefonu, w sekcji Aplikacje, następnie CCR Checklist, następnie Powiadomienia.',
  },
  'timerReachNotAvailable': {
    'en': 'The phone will not sound, vibrate or alert at the end of a timer: this version shows the end on this screen only.',
    'de': 'Das Telefon wird am Ende eines Timers weder klingeln noch vibrieren noch alarmieren: Diese Version zeigt das Ende nur auf diesem Bildschirm.',
    'es': 'El teléfono no sonará, no vibrará ni avisará al final de un temporizador: esta versión muestra el final solo en esta pantalla.',
    'fr': 'Le téléphone ne sonnera pas, ne vibrera pas et n\'alertera pas à la fin d\'un minuteur : cette version montre la fin sur cet écran seulement.',
    'pl': 'Telefon nie zadzwoni, nie zawibruje ani nie zaalarmuje na końcu minutnika: ta wersja pokazuje koniec tylko na tym ekranie.',
  },
};

Map<String, Object?> _arb(String language) =>
    jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
        as Map<String, Object?>;

void main() {
  for (final MapEntry(key: key, value: byLanguage) in _before.entries) {
    for (final MapEntry(key: language, value: old) in byLanguage.entries) {
      test('$language: $key is not back to its wording before the '
          'corrections of the texts wave', () {
        final now = _arb(language)[key];
        expect(now, isA<String>(), reason: '$key in app_$language.arb');
        expect(now, isNot(old));
      });
    }
  }
}
