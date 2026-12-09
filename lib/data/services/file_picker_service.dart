import 'package:file_picker_ohos/file_picker_ohos.dart';

class FilePickerService {
  static const List<String> extensions = <String>['md', 'txt'];

  /// The `file://` URIs of the chosen files; empty when cancelled.
  Future<List<String>> pickTextFiles() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: extensions,
      allowMultiple: true,
    );
    // `PlatformFile.path` is a copy in the app cache; `identifier` is the
    // original file the user chose.
    return <String>[
      for (final PlatformFile file in result?.files ?? const <PlatformFile>[])
        if (file.identifier != null) file.identifier!,
    ];
  }
}
