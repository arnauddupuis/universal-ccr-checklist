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
