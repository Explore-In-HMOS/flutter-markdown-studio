import 'dart:convert';
import 'dart:io';

/// Reads and writes files the user granted through a system dialog or
/// Open with.
class FileSystemService {
  const FileSystemService();

  Future<String> read(String path) async =>
      utf8.decode(await File(path).readAsBytes(), allowMalformed: true);

  Future<void> write(String path, String content) => File(path).writeAsString(content, flush: true);
}
