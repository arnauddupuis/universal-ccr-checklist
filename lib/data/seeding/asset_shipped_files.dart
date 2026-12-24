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

import 'package:flutter/services.dart';

import 'shipped_content.dart';

/// The folder of the shipped checklist files in the assets of the
/// application (`pubspec.yaml`; docs/step-7/checklist-format.md, "The
/// generator").
const String shippedFilesFolder = 'assets/checklists/';

/// The shipped files of the installed application: every `.json` file of
/// [shippedFilesFolder], as the asset manifest lists them, read from
/// [bundle] at every start.
class AssetShippedFiles implements ShippedFileSource {
  /// The files of [bundle] (`rootBundle` in the application).
  const AssetShippedFiles(this.bundle);

  /// Where the assets are read.
  final AssetBundle bundle;

  @override
  Future<List<ShippedFile>> read() async {
    final manifest = await AssetManifest.loadFromAssetBundle(bundle);
    final keys = [
      for (final key in manifest.listAssets())
        if (key.startsWith(shippedFilesFolder) &&
            key.endsWith('.json') &&
            !key.substring(shippedFilesFolder.length).contains('/'))
          key,
    ]..sort();
    final files = <ShippedFile>[];
    for (final key in keys) {
      final data = await bundle.load(key);
      files.add(
        ShippedFile(
          key.substring(shippedFilesFolder.length),
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        ),
      );
    }
    return files;
  }
}
