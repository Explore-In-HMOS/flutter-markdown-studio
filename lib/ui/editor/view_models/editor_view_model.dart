import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:super_drag_and_drop/super_drag_and_drop.dart';

import '../../../data/repositories/document_repository.dart';
import '../../../data/repositories/transfer_repository.dart';
import '../../../domain/models/document.dart';

enum SaveState { saved, saving, failed }

/// The open document: autosave, the preview toggle and the split position.
///
/// There is no Save button: HarmonyOS closes the window without asking the
/// app, so every change is stored shortly after typing stops and whenever
/// the app goes to the background.
class EditorViewModel extends ChangeNotifier {
  EditorViewModel({
    required DocumentRepository documentRepository,
    required TransferRepository transferRepository,
  }) : _documents = documentRepository,
       _transfer = transferRepository;

  final DocumentRepository _documents;
  final TransferRepository _transfer;

  static const Duration saveDelay = Duration(milliseconds: 800);
  static const double defaultSplit = .5;

  Timer? _timer;
  int? _documentId;
  String? _pendingText;
  Future<void>? _saving;

  /// The document being edited, as last stored.
  Document? get document => _documents.find(_documentId);

  List<DataFormat<Object>> get dropFormats => _transfer.textDropFormats;

  /// The text of an item dropped onto the editor, or null when it has none.
  Future<String?> readDroppedText(DropItem item) => _transfer.readDroppedText(item);

  SaveState _state = SaveState.saved;
  SaveState get state => _state;

  String? _error;

  /// Why the last save failed.
  String? get error => _error;

  bool _previewVisible = true;
  bool get previewVisible => _previewVisible;

  double _split = defaultSplit;

  /// The editor's share of the width in Expanded, kept for the session.
  double get split => _split;

  /// Starts editing [id]. Anything still pending for the previous document
  /// is saved first.
  void open(int id, {required bool preview}) {
    flush();
    _documentId = id;
    _previewVisible = preview;
    _state = SaveState.saved;
    _error = null;
    notifyListeners();
  }

  /// Records [text] and saves it after [saveDelay] without further changes.
  void textChanged(String text) {
    if (_documentId == null) return;
    _pendingText = text;
    _timer?.cancel();
    _timer = Timer(saveDelay, flush);
    if (_state != SaveState.saving) {
      _state = SaveState.saving;
      notifyListeners();
    }
  }

  /// Saves pending text now. The document and text are taken at the call,
  /// so a later [open] cannot redirect them.
  Future<void> flush() async {
    _timer?.cancel();
    _timer = null;
    final String? text = _pendingText;
    final int? id = _documentId;
    if (text == null || id == null) {
      await _saving;
      return;
    }
    _pendingText = null;
    final Future<void>? previous = _saving;
    final Future<void> current = () async {
      await previous;
      await _save(id, text);
    }();
    _saving = current;
    await current;
    if (identical(_saving, current)) _saving = null;
  }

  Future<void> _save(int id, String text) async {
    try {
      if (_documents.find(id)?.text != text) await _documents.updateText(id, text);
      if (id != _documentId) return;
      _state = _pendingText == null ? SaveState.saved : SaveState.saving;
      _error = null;
    } on DocumentException catch (e) {
      if (id != _documentId) return;
      _pendingText ??= text;
      _state = SaveState.failed;
      _error = e.message;
    }
    notifyListeners();
  }

  Future<void> close() async {
    await flush();
    _documentId = null;
    notifyListeners();
  }

  void togglePreview() {
    _previewVisible = !_previewVisible;
    notifyListeners();
  }

  /// Moves the split by [delta] of [width], keeping both panes at least
  /// [minPane] wide.
  void resizeSplit(double delta, double width, double minPane) {
    if (width <= 2 * minPane) return;
    final double min = minPane / width;
    final double next = (_split + delta / width).clamp(min, 1 - min);
    if (next == _split) return;
    _split = next;
    notifyListeners();
  }

  void resetSplit() {
    if (_split == defaultSplit) return;
    _split = defaultSplit;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
