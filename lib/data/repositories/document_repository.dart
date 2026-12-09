import 'dart:async';
import 'dart:developer';

import 'package:sqflite/sqflite.dart';

import '../../domain/models/document.dart';
import '../services/database_service.dart';

/// A storage error with a message that can be shown as is.
class DocumentException implements Exception {
  const DocumentException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The library in SQLite and the one in-memory copy every view model reads.
/// Every change is announced on [changes]. Every failure becomes a
/// [DocumentException].
class DocumentRepository {
  DocumentRepository({required DatabaseService database}) : _database = database;

  final DatabaseService _database;
  final StreamController<List<Document>> _changes = StreamController<List<Document>>.broadcast();

  static const String _table = DatabaseService.documents;

  List<Document> _documents = const <Document>[];

  /// Every document, most recently updated first.
  List<Document> get documents => _documents;

  /// [documents] after every change.
  Stream<List<Document>> get changes => _changes.stream;

  Document? find(int? id) {
    if (id == null) return null;
    for (final Document d in _documents) {
      if (d.id == id) return d;
    }
    return null;
  }

  Future<void> load() => _guard('The library could not be read.', () async {
    final Database db = await _database.database;
    final List<Map<String, Object?>> rows = await db.query(
      _table,
      orderBy: 'updated DESC, id DESC',
    );
    _set(rows.map(_fromRow).toList(growable: false));
  });

  Future<Document> create(String text) => _guard('The document could not be created.', () async {
    final Database db = await _database.database;
    final DateTime now = DateTime.now();
    final int id = await db.insert(_table, <String, Object?>{
      'text': text,
      'created': now.millisecondsSinceEpoch,
      'updated': now.millisecondsSinceEpoch,
      'pinned': 0,
    });
    final Document doc = Document(id: id, text: text, created: now, updated: now, pinned: false);
    _set(<Document>[doc, ..._documents]);
    return doc;
  });

  /// Stores new text, marks the document as updated now and moves it first.
  Future<Document> updateText(int id, String text) =>
      _guard('The document could not be saved.', () async {
        final Document doc = _require(id);
        final Database db = await _database.database;
        final DateTime now = DateTime.now();
        await db.update(
          _table,
          <String, Object?>{'text': text, 'updated': now.millisecondsSinceEpoch},
          where: 'id = ?',
          whereArgs: <Object?>[id],
        );
        final Document saved = doc.copyWith(text: text, updated: now);
        _set(<Document>[saved, ..._documents.where((Document d) => d.id != id)]);
        return saved;
      });

  /// Pinning does not change when the document was updated.
  Future<Document> setPinned(int id, bool pinned) => _guard(
    pinned ? 'The document could not be pinned.' : 'The document could not be unpinned.',
    () async {
      final Document doc = _require(id);
      final Database db = await _database.database;
      await db.update(
        _table,
        <String, Object?>{'pinned': pinned ? 1 : 0},
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
      final Document saved = doc.copyWith(pinned: pinned);
      _set(<Document>[for (final Document d in _documents) d.id == id ? saved : d]);
      return saved;
    },
  );

  Future<void> delete(int id) => _guard('The document could not be deleted.', () async {
    final Database db = await _database.database;
    await db.delete(_table, where: 'id = ?', whereArgs: <Object?>[id]);
    _set(_documents.where((Document d) => d.id != id).toList(growable: false));
  });

  Document _require(int id) =>
      find(id) ?? (throw const DocumentException('The document no longer exists.'));

  void _set(List<Document> documents) {
    _documents = documents;
    _changes.add(documents);
  }

  static Document _fromRow(Map<String, Object?> row) => Document(
    id: row['id']! as int,
    text: row['text']! as String,
    created: DateTime.fromMillisecondsSinceEpoch(row['created']! as int),
    updated: DateTime.fromMillisecondsSinceEpoch(row['updated']! as int),
    pinned: row['pinned'] == 1,
  );

  static Future<T> _guard<T>(String message, Future<T> Function() body) async {
    try {
      return await body();
    } on DocumentException {
      rethrow;
    } on Exception catch (e, st) {
      log(message, name: 'DocumentRepository', error: e, stackTrace: st);
      throw DocumentException(message);
    }
  }
}
