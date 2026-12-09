import 'package:sqflite/sqflite.dart';

/// The SQLite database that holds the library. Opened on first use.
class DatabaseService {
  static const String _fileName = 'library.db';
  static const String documents = 'documents';

  Future<Database>? _db;

  /// The open database. A failed open is tried again on the next call.
  Future<Database> get database async {
    final Future<Database> db = _db ??= _open();
    try {
      return await db;
    } on Exception {
      _db = null;
      rethrow;
    }
  }

  Future<Database> _open() async => openDatabase(
    '${await getDatabasesPath()}/$_fileName',
    version: 1,
    onCreate: (Database db, int version) async {
      await db.execute('''
        CREATE TABLE $documents (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          text TEXT NOT NULL,
          created INTEGER NOT NULL,
          updated INTEGER NOT NULL,
          pinned INTEGER NOT NULL DEFAULT 0
        )''');
      await db.execute('CREATE INDEX ${documents}_updated ON $documents (updated)');
    },
  );
}
