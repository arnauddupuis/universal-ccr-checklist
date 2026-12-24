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

import '../../data/repositories/catalogue_repository.dart';
import '../../data/repositories/units_repository.dart'
    show CalendarDate, DataArea, DataChange;
import '../../startup/application_data.dart';
import '../common/reading_view_model.dart';

/// The view model of the "About" tab of ONE shipped list ([AboutScreen]):
/// it reads `CatalogueRepository.about` for the stored definition
/// [definitionId], again when the shipped catalogue changes (the signal of
/// the units, as the creation of a unit hears it), and again on a new day.
/// A null read is the list no longer shipped: the base then reads nothing
/// more (decision D48 (d)).
///
/// It writes nothing: nothing can be changed on the tab.
class AboutViewModel extends RowReadingViewModel<ListAbout?> {
  /// The "About" tab of the list of the stored definition [definitionId] of
  /// [data]; the change signal comes from [diver].
  AboutViewModel({
    required this.data,
    required this.diver,
    required this.definitionId,
    required super.day,
    required super.log,
  });

  /// What the application ships.
  final ApplicationData data;

  /// The diver's data, for the change signal of the database.
  final DiverData diver;

  /// The stored definition of the list.
  final int definitionId;

  @override
  String get readFailure => 'The About tab of a list could not be read';

  @override
  Future<Stream<DataChange>> changes() async => (await diver.units()).changes();

  @override
  bool concerns(DataChange change) => change.areas.contains(DataArea.catalogue);

  @override
  Future<ListAbout?> read(CalendarDate today) async =>
      (await data.catalogue()).about(definitionId);

  @override
  bool isGone(ListAbout? data) => data == null;
}
