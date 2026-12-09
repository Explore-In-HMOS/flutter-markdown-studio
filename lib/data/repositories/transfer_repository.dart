import 'dart:developer';

import 'package:flutter/services.dart';
import 'package:super_drag_and_drop/super_drag_and_drop.dart';

import '../../domain/models/document.dart';
import '../services/drop_service.dart';
import '../services/file_picker_service.dart';
import '../services/file_system_service.dart';
import '../services/platform_service.dart';

sealed class ImportResult {
  const ImportResult(this.label);

  /// How the source is named to the user: a file name, "a .md file" for a
  /// drop (HarmonyOS gives no name), or "the dropped text".
  final String label;
}

class ImportedText extends ImportResult {
  const ImportedText(super.label, this.text);
  final String text;
}

class ImportFailure extends ImportResult {
  const ImportFailure(super.label, this.reason);

  /// Why, as the end of a sentence: "only .md and .txt files".
  final String reason;
}

/// An export or copy error with a message that can be shown as is.
class TransferException implements Exception {
  const TransferException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Documents in and out of the app: the Open dialog, drops, Open with, the
/// Save as dialog and the clipboard.
class TransferRepository {
  TransferRepository({
    required FilePickerService filePicker,
    required FileSystemService fileSystem,
    required PlatformService platform,
    required DropService drops,
  }) : _picker = filePicker,
       _files = fileSystem,
       _platform = platform,
       _drops = drops;

  final FilePickerService _picker;
  final FileSystemService _files;
  final PlatformService _platform;
  final DropService _drops;

  static const String _unsupported = 'only .md and .txt files';
  static const String _unreadable = "it couldn't be read";

  /// What the library takes: text and `.md` and `.txt` files.
  List<DataFormat<Object>> get libraryDropFormats => _drops.libraryFormats;

  /// What the editor takes: plain text.
  List<DataFormat<Object>> get textDropFormats => _drops.textFormats;

  /// The plain text of an item dropped onto the editor, or null.
  Future<String?> readDroppedText(DropItem item) async {
    try {
      return await _drops.readText(item);
    } on Object catch (e, st) {
      log('text drop failed', name: 'TransferRepository', error: e, stackTrace: st);
      return null;
    }
  }

  /// Files sent with Open with while the app runs.
  Stream<String> get openWithUris => _platform.openWithUris;

  /// The file the app was started with by Open with, if any.
  Future<String?> takeInitialUri() async {
    try {
      return await _platform.takeInitialUri();
    } on PlatformException catch (e, st) {
      log('takeInitialUri failed', name: 'TransferRepository', error: e, stackTrace: st);
      return null;
    }
  }

  Future<List<ImportResult>> pickAndRead() async {
    final List<String> uris;
    try {
      uris = await _picker.pickTextFiles();
    } on PlatformException catch (e, st) {
      log('pickFiles failed', name: 'TransferRepository', error: e, stackTrace: st);
      return const <ImportResult>[ImportFailure('the files', _unreadable)];
    }
    return <ImportResult>[for (final String uri in uris) await readUri(uri)];
  }

  /// Reads the file at a `file://docs/...` URI from the Open dialog or Open with.
  Future<ImportResult> readUri(String uri) async {
    final String path = _pathOf(uri);
    final String name = path.split('/').last;
    final String extension = name.contains('.') ? name.split('.').last.toLowerCase() : '';
    if (!FilePickerService.extensions.contains(extension)) return ImportFailure(name, _unsupported);
    try {
      return ImportedText(name, await _files.read(path));
    } on Exception catch (e, st) {
      log('read $path failed', name: 'TransferRepository', error: e, stackTrace: st);
      return ImportFailure(name, _unreadable);
    }
  }

  Future<List<ImportResult>> readDrop(List<DropItem> items) async {
    final List<ImportResult> results = <ImportResult>[];
    for (final DropItem item in items) {
      try {
        results.add(switch (await _drops.read(item)) {
          DroppedText(:final String text) => ImportedText('the dropped text', text),
          DroppedFile(:final String extension, :final String text) => ImportedText(
            'a .$extension file',
            text,
          ),
          UnsupportedDrop(:final String? extension) => ImportFailure(
            extension == null ? 'the dropped item' : 'a .$extension file',
            _unsupported,
          ),
        });
      } on Object catch (e, st) {
        log('drop failed', name: 'TransferRepository', error: e, stackTrace: st);
        results.add(const ImportFailure('a dropped file', _unreadable));
      }
    }
    return results;
  }

  /// Saves [document] as a `.md` file the user picks. Returns the file name,
  /// or null when the dialog was cancelled.
  Future<String?> export(Document document) async {
    final String? uri;
    try {
      uri = await _platform.pickSaveUri('${_fileNameOf(document.title)}.md');
    } on PlatformException catch (e, st) {
      log('pickSaveUri failed', name: 'TransferRepository', error: e, stackTrace: st);
      throw const TransferException("The Save as dialog couldn't be opened.");
    }
    if (uri == null) return null;
    final String path = _pathOf(uri);
    final String name = path.split('/').last;
    try {
      await _files.write(path, document.text);
    } on Exception catch (e, st) {
      log('write $path failed', name: 'TransferRepository', error: e, stackTrace: st);
      throw TransferException('"$name" couldn\'t be written.');
    }
    return name;
  }

  Future<void> copy(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } on PlatformException catch (e, st) {
      log('copy failed', name: 'TransferRepository', error: e, stackTrace: st);
      throw const TransferException("The text couldn't be copied.");
    }
  }

  /// A title as a file name: no characters the file system rejects.
  static String _fileNameOf(String title) {
    final String name = title.replaceAll(RegExp(r'[\\/:*?"<>|]'), '-').trim();
    return name.isEmpty ? Document.untitled : name;
  }

  /// `file://docs/storage/Users/...` -> `/storage/Users/...`, which dart:io
  /// can read and write after the user granted the file.
  static String _pathOf(String uri) {
    if (!uri.startsWith('file://')) return uri;
    final String path = uri.substring(uri.indexOf('/', 'file://'.length));
    try {
      return Uri.decodeFull(path);
    } on ArgumentError {
      return path;
    }
  }
}
