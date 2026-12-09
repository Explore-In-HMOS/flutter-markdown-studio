import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:super_clipboard/super_clipboard.dart';
import 'package:super_drag_and_drop/super_drag_and_drop.dart';

sealed class DroppedItem {
  const DroppedItem();
}

class DroppedText extends DroppedItem {
  const DroppedText(this.text);
  final String text;
}

/// A dropped `.md` or `.txt` file. HarmonyOS hands over its contents and
/// extension only, no name or path.
class DroppedFile extends DroppedItem {
  const DroppedFile(this.extension, this.text);
  final String extension;
  final String text;
}

class UnsupportedDrop extends DroppedItem {
  const UnsupportedDrop(this.extension);

  /// The file extension, or null when the item offered nothing readable.
  final String? extension;
}

/// Reads items dropped onto the window by another app.
///
/// On HarmonyOS the adapted plugin sends a dropped file as its contents under
/// a format named after the file extension (`md`, `txt`, `pdf`, ...).
class DropService {
  const DropService();

  static const List<String> _fileExtensions = <String>['md', 'txt'];
  static const String _plainTextFormat = 'general.plain-text';

  /// Text and text files: what the library takes.
  List<DataFormat<Object>> get libraryFormats => <DataFormat<Object>>[
    Formats.plainText,
    for (final String e in _fileExtensions) SimpleFileFormat(ohosFormats: <String>[e]),
  ];

  /// Plain text only: what the editor takes.
  List<DataFormat<Object>> get textFormats => <DataFormat<Object>>[Formats.plainText];

  Future<DroppedItem> read(DropItem item) async {
    final DataReader? reader = item.dataReader;
    if (reader == null) return const UnsupportedDrop(null);
    final List<String> formats = reader.platformFormats;
    if (formats.contains(_plainTextFormat)) {
      final String? text = await _readText(reader);
      return text == null ? const UnsupportedDrop(null) : DroppedText(text);
    }
    if (formats.isEmpty) return const UnsupportedDrop(null);
    final String extension = formats.first.toLowerCase();
    if (!_fileExtensions.contains(extension)) return UnsupportedDrop(extension);
    final Uint8List bytes = await _readFile(
      reader,
      SimpleFileFormat(ohosFormats: <String>[extension]),
    );
    return DroppedFile(extension, utf8.decode(bytes, allowMalformed: true));
  }

  /// The plain text of a drop, or null when it has none.
  Future<String?> readText(DropItem item) async {
    final DataReader? reader = item.dataReader;
    return reader == null ? null : _readText(reader);
  }

  Future<String?> _readText(DataReader reader) {
    final Completer<String?> completer = Completer<String?>();
    final Object? progress = reader.getValue<String>(
      Formats.plainText,
      completer.complete,
      onError: completer.completeError,
    );
    if (progress == null) completer.complete(null);
    return completer.future;
  }

  Future<Uint8List> _readFile(DataReader reader, FileFormat format) {
    final Completer<Uint8List> completer = Completer<Uint8List>();
    final Object? progress = reader.getFile(
      format,
      (DataReaderFile file) => completer.complete(file.readAll()),
      onError: completer.completeError,
    );
    if (progress == null) completer.completeError(StateError('Format $format is not available'));
    return completer.future;
  }
}
