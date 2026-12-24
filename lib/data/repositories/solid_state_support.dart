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

/// Which models officially support solid state sensors (Arnaud's answer R9
/// of docs/step-7/questions-for-arnaud.md, line 326: "a) yes. b) a
/// warning.", to the question of line 324; decision D117 (b), T2).
///
/// REQUIREMENTS.md, line 138: "The only CCR model on our list that
/// officially supports solid state sensors is the Halcyon Symbios. Mixing
/// them on a rEvo (2 solid state sensors and 3 galvanic) is an unsupported
/// modification of the rEvo."
///
/// Pure Dart: no Flutter import.
library;

import 'units_repository.dart' show UnitSummary;

/// Whether the model of [unit] officially supports solid state sensors.
///
/// FALSE FOR EVERY MODEL TODAY. No shipped model is the Halcyon Symbios
/// (only the Sidewinder ships), and the checklist file format has no fact
/// that says a model supports them: this application never tells a model by
/// its name. The fact comes into the model file when the sheet of the
/// Symbios is drafted (REQUIREMENTS.md, line 138, quoted above); this
/// function then reads it there, and stays the one place that answers.
bool modelOfficiallySupportsSolidStateSensors(UnitSummary unit) => false;
