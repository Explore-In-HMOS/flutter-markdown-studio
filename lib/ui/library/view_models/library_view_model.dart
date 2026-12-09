import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:super_drag_and_drop/super_drag_and_drop.dart';

import '../../../data/repositories/document_repository.dart';
import '../../../data/repositories/transfer_repository.dart';
import '../../../domain/models/document.dart';

enum LibraryFilter { all, pinned }

/// The library: documents, search, filter, selection, every change to them,
/// and getting documents in and out.
class LibraryViewModel extends ChangeNotifier {
  LibraryViewModel({
    required DocumentRepository documentRepository,
    required TransferRepository transferRepository,
  }) : _repository = documentRepository,
       _transfer = transferRepository;

  final DocumentRepository _repository;
  final TransferRepository _transfer;
  StreamSubscription<String>? _openWith;
  StreamSubscription<List<Document>>? _changes;

  final StreamController<String> _messages = StreamController<String>.broadcast();
  final StreamController<int> _openRequests = StreamController<int>.broadcast();

  /// Readable messages for the user, such as a failed save.
  Stream<String> get messages => _messages.stream;

  /// Documents to show in the editor: files that arrived with Open with.
  Stream<int> get openRequests => _openRequests.stream;

  List<DataFormat<Object>> get dropFormats => _transfer.libraryDropFormats;

  /// Every document, most recently updated first.
  List<Document> get allDocuments => _repository.documents;

  bool _loading = true;
  bool get loading => _loading;

  String _query = '';
  String get query => _query;

  LibraryFilter _filter = LibraryFilter.all;
  LibraryFilter get filter => _filter;

  int? _selectedId;
  int? get selectedId => _selectedId;

  Document? get selected => find(_selectedId);

  /// The documents that pass the filter and contain the query in their text.
  List<Document> get documents {
    final String q = _query.trim().toLowerCase();
    return _repository.documents
        .where(
          (Document d) =>
              (_filter == LibraryFilter.all || d.pinned) &&
              (q.isEmpty || d.text.toLowerCase().contains(q)),
        )
        .toList(growable: false);
  }

  /// The error for a title, or null when it is valid.
  static String? validateTitle(String title) {
    final String t = title.trim();
    if (t.isEmpty) return 'Enter a title';
    if (t.contains('\n')) return 'Use one line';
    return null;
  }

  /// Loads the library and follows every later change to it, also those
  /// made in the editor. Then imports the file the app was started with by
  /// Open with and every file that arrives later.
  Future<void> start() async {
    _changes = _repository.changes.listen((_) => notifyListeners());
    await _run(_repository.load);
    _loading = false;
    notifyListeners();
    _openWith = _transfer.openWithUris.listen(_importUri);
    final String? uri = await _transfer.takeInitialUri();
    if (uri != null) await _importUri(uri);
  }

  Future<void> _importUri(String uri) async {
    final List<Document> added = await _import(<ImportResult>[await _transfer.readUri(uri)]);
    if (added.isNotEmpty) _openRequests.add(added.last.id);
  }

  Future<void> importPicked() async => _import(await _transfer.pickAndRead());

  Future<void> importDropped(List<DropItem> items) async =>
      _import(await _transfer.readDrop(items));

  /// Stores each imported text as a document, selects the last one and says
  /// what happened.
  Future<List<Document>> _import(List<ImportResult> results) async {
    if (results.isEmpty) return const <Document>[];
    final List<Document> added = <Document>[];
    final List<ImportFailure> failed = <ImportFailure>[];
    for (final ImportResult r in results) {
      switch (r) {
        case ImportedText(:final String text):
          final Document? doc = await _run(() => _repository.create(text));
          if (doc != null) added.add(doc);
        case final ImportFailure f:
          failed.add(f);
      }
    }
    if (added.isNotEmpty) {
      _query = '';
      _filter = LibraryFilter.all;
      _selectedId = added.last.id;
      notifyListeners();
    }
    final String? message = _importMessage(results, added.length, failed);
    if (message != null) _messages.add(message);
    return added;
  }

  static String? _importMessage(List<ImportResult> results, int added, List<ImportFailure> failed) {
    if (failed.isEmpty) {
      if (added == 0) return null;
      final ImportResult only = results.single;
      return added == 1 && only.label.contains('.') && !only.label.startsWith('a .')
          ? 'Imported ${only.label}'
          : 'Imported $added ${added == 1 ? 'document' : 'documents'}';
    }
    if (added == 0 && failed.length == 1) {
      return "Couldn't import ${failed.single.label}: ${failed.single.reason}";
    }
    final String files = failed.length == 1 ? '1 file' : '${failed.length} files';
    return added == 0
        ? "Couldn't import $files: ${failed.first.reason}"
        : "Imported $added ${added == 1 ? 'document' : 'documents'} · $files couldn't be imported";
  }

  /// Saves [id] as a `.md` file through the Save as dialog.
  Future<void> export(int id) async {
    final Document? doc = find(id);
    if (doc == null) return;
    try {
      final String? name = await _transfer.export(doc);
      if (name != null) _messages.add('Exported $name');
    } on TransferException catch (e) {
      _messages.add(e.message);
    }
  }

  Future<void> copy(int id) async {
    final Document? doc = find(id);
    if (doc == null) return;
    try {
      await _transfer.copy(doc.text);
      _messages.add('Copied as Markdown');
    } on TransferException catch (e) {
      _messages.add(e.message);
    }
  }

  void search(String query) {
    if (query == _query) return;
    _query = query;
    notifyListeners();
  }

  void clearSearch() => search('');

  void setFilter(LibraryFilter filter) {
    if (filter == _filter) return;
    _filter = filter;
    notifyListeners();
  }

  void select(int? id) {
    if (id == _selectedId) return;
    _selectedId = id;
    notifyListeners();
  }

  /// Moves the selection by [delta] within the visible documents.
  void moveSelection(int delta) {
    final List<Document> visible = documents;
    if (visible.isEmpty) return;
    final int current = visible.indexWhere((Document d) => d.id == _selectedId);
    select(
      visible[current < 0
              ? (delta > 0 ? 0 : visible.length - 1)
              : (current + delta).clamp(0, visible.length - 1)]
          .id,
    );
  }

  /// Adds a document with [text], shows it in the list and selects it.
  /// Returns null when it could not be stored.
  Future<Document?> create([String text = '']) async {
    final Document? doc = await _run(() => _repository.create(text));
    if (doc == null) return null;
    _query = '';
    _filter = LibraryFilter.all;
    _selectedId = doc.id;
    notifyListeners();
    return doc;
  }

  /// Sets the title of [id] by changing its first heading.
  Future<bool> rename(int id, String title) async {
    final Document? doc = find(id);
    if (doc == null || validateTitle(title) != null) return false;
    final String text = Document.retitle(doc.text, title.trim());
    if (text == doc.text) return true;
    return await _run(() => _repository.updateText(id, text)) != null;
  }

  /// Adds a copy titled "`<title>` copy" and selects it.
  Future<void> duplicate(int id) async {
    final Document? doc = find(id);
    if (doc == null) return;
    await create(Document.retitle(doc.text, '${doc.title} copy'));
  }

  Future<void> togglePin(int id) async {
    final Document? doc = find(id);
    if (doc == null) return;
    await _run(() => _repository.setPinned(id, !doc.pinned));
  }

  /// Deletes [id]; the selection moves to the next visible document.
  Future<void> delete(int id) async {
    final Document? doc = find(id);
    if (doc == null) return;
    final List<Document> visible = documents;
    final bool ok =
        await _run(() async {
          await _repository.delete(id);
          return true;
        }) ??
        false;
    if (!ok) return;
    if (_selectedId == id) {
      final int index = visible.indexWhere((Document d) => d.id == id);
      final List<Document> rest = List<Document>.of(visible)..removeAt(index);
      _selectedId = rest.isEmpty ? null : rest[index.clamp(0, rest.length - 1)].id;
      notifyListeners();
    }
  }

  Document? find(int? id) => _repository.find(id);

  Future<T?> _run<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on DocumentException catch (e) {
      _messages.add(e.message);
      return null;
    }
  }

  @override
  void dispose() {
    _openWith?.cancel();
    _changes?.cancel();
    _openRequests.close();
    _messages.close();
    super.dispose();
  }
}
