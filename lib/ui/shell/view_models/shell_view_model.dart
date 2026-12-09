import 'package:flutter/foundation.dart';

/// The top-level pages, in navigation order (Ctrl+1, Ctrl+2).
enum AppPage { library, settings }

/// Which page the shell shows, and the document open in the editor.
class ShellViewModel extends ChangeNotifier {
  AppPage _page = AppPage.library;
  AppPage get page => _page;

  int? _openDocumentId;

  /// The document shown in the editor in place of the library, if any.
  int? get openDocumentId => _openDocumentId;

  bool get editing => _page == AppPage.library && _openDocumentId != null;

  /// Going to any page, even the library, closes the editor.
  void select(AppPage page) {
    if (page == _page && _openDocumentId == null) return;
    _page = page;
    _openDocumentId = null;
    notifyListeners();
  }

  void openDocument(int id) {
    _page = AppPage.library;
    _openDocumentId = id;
    notifyListeners();
  }

  void closeDocument() {
    if (_openDocumentId == null) return;
    _openDocumentId = null;
    notifyListeners();
  }
}
