import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:super_drag_and_drop/super_drag_and_drop.dart';

import '../../../domain/models/document.dart';
import '../../core/shortcuts/app_shortcuts.dart';
import '../../core/shortcuts/intents.dart';
import '../../core/theme/shell_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/delayed_progress.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/segmented_control.dart';
import '../../core/widgets/shortcut_tooltip.dart';
import '../../shell/breakpoint.dart';
import '../view_models/library_view_model.dart';
import 'delete_dialog.dart';
import 'document_columns.dart';
import 'document_list_header.dart';
import 'document_menu.dart';
import 'document_row.dart';
import 'empty_library.dart';
import 'library_drop_zone.dart';
import 'rename_dialog.dart';
import 'search_field.dart';

/// The library: search, All / Pinned, New, the list, its context menu and
/// the keyboard.
class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key, required this.viewModel, this.onOpen});

  final LibraryViewModel viewModel;

  /// Opens a document in the editor. Null while there is no editor.
  final ValueChanged<int>? onOpen;

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  LibraryViewModel get _vm => widget.viewModel;

  final FocusNode _pageFocus = FocusNode(debugLabel: 'library page');
  final FocusNode _searchFocus = FocusNode(debugLabel: 'search');
  late final TextEditingController _search = TextEditingController(text: _vm.query);
  final ScrollController _scroll = ScrollController();
  final MenuController _menu = MenuController();
  final GlobalKey _menuAnchor = GlobalKey();
  final Map<int, FocusNode> _rowFocus = <int, FocusNode>{};

  /// The document the open context menu acts on.
  int? _menuDocumentId;
  bool _menuFromKeyboard = false;

  /// Compact only: the search field replaces the title while open.
  bool _compactSearch = false;

  static const Map<ShortcutActivator, Intent> _pageShortcuts = <ShortcutActivator, Intent>{
    AppShortcuts.newDocument: NewDocumentIntent(),
    AppShortcuts.search: FocusSearchIntent(),
    AppShortcuts.importFiles: ImportIntent(),
  };

  /// Only while a row has focus, so typing in a field is never hijacked.
  static const Map<ShortcutActivator, Intent> _listShortcuts = <ShortcutActivator, Intent>{
    AppShortcuts.open: OpenDocumentIntent(),
    AppShortcuts.rename: RenameDocumentIntent(),
    AppShortcuts.duplicate: DuplicateDocumentIntent(),
    AppShortcuts.pin: TogglePinIntent(),
    AppShortcuts.exportDocument: ExportIntent(),
    AppShortcuts.copyMarkdown: CopyMarkdownIntent(),
    AppShortcuts.delete: DeleteDocumentIntent(),
    AppShortcuts.up: MoveSelectionIntent(-1),
    AppShortcuts.down: MoveSelectionIntent(1),
    AppShortcuts.menu: ShowDocumentMenuIntent(),
  };

  @override
  void initState() {
    super.initState();
    // Coming from the nav: take focus so Ctrl+N, Ctrl+F and the arrows work.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_focusSelectedRow()) _pageFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _pageFocus.dispose();
    _searchFocus.dispose();
    _search.dispose();
    _scroll.dispose();
    for (final FocusNode node in _rowFocus.values) {
      node.dispose();
    }
    super.dispose();
  }

  FocusNode _nodeFor(int id) => _rowFocus.putIfAbsent(id, () => FocusNode(debugLabel: '$id'));

  DocumentColumns get _columns => DocumentColumns.forBreakpoint(Breakpoint.of(context));

  /// Scrolls the selected row into view and focuses it. False if none.
  bool _focusSelectedRow() {
    final List<Document> visible = _vm.documents;
    final int? id = visible.any((Document d) => d.id == _vm.selectedId)
        ? _vm.selectedId
        : (visible.isEmpty ? null : visible.first.id);
    if (id == null) return false;
    _revealRow(id);
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) _nodeFor(id).requestFocus();
      })
      // A post-frame callback does not ask for a frame; without one it waits for the next input.
      ..ensureVisualUpdate();
    return true;
  }

  void _revealRow(int id) {
    if (!_scroll.hasClients) return;
    final int index = _vm.documents.indexWhere((Document d) => d.id == id);
    if (index < 0) return;
    final double pitch = _columns.rowHeight(MediaQuery.textScalerOf(context)) + 1;
    final double top = index * pitch + Sizes.gap4;
    final ScrollPosition p = _scroll.position;
    if (top < p.pixels) {
      _scroll.jumpTo(top);
    } else if (top + pitch > p.pixels + p.viewportDimension) {
      _scroll.jumpTo(math.min(top + pitch - p.viewportDimension + Sizes.gap4, p.maxScrollExtent));
    }
  }

  Future<void> _new() async {
    final Document? doc = await _vm.create();
    if (doc == null || !mounted) return;
    _search.clear();
    if (_columns == DocumentColumns.stacked) setState(() => _compactSearch = false);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    widget.onOpen?.call(doc.id);
    _focusSelectedRow();
  }

  void _focusSearch() {
    if (_columns == DocumentColumns.stacked) setState(() => _compactSearch = true);
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _searchFocus.requestFocus();
        _search.selection = TextSelection(baseOffset: 0, extentOffset: _search.text.length);
      })
      ..ensureVisualUpdate();
  }

  void _clearSearch() {
    _search.clear();
    _vm.clearSearch();
    if (_columns == DocumentColumns.stacked) setState(() => _compactSearch = false);
    if (!_focusSelectedRow()) _pageFocus.requestFocus();
  }

  void _setFilter(LibraryFilter filter) {
    _vm.setFilter(filter);
    if (!_focusSelectedRow()) _pageFocus.requestFocus();
  }

  void _open([int? id]) {
    final int? target = id ?? _vm.selectedId;
    if (target != null) widget.onOpen?.call(target);
  }

  Future<void> _rename([int? id]) async {
    final Document? doc = _vm.find(id ?? _vm.selectedId);
    if (doc == null) return;
    final String? title = await RenameDialog.show(context, doc);
    if (title == null || !mounted) return;
    await _vm.rename(doc.id, title);
    if (mounted) _focusSelectedRow();
  }

  Future<void> _duplicate([int? id]) async {
    final int? target = id ?? _vm.selectedId;
    if (target == null) return;
    await _vm.duplicate(target);
    if (mounted) _focusSelectedRow();
  }

  Future<void> _import() async {
    await _vm.importPicked();
    if (mounted) _focusSelectedRow();
  }

  Future<void> _drop(List<DropItem> items) async {
    await _vm.importDropped(items);
    if (mounted) _focusSelectedRow();
  }

  void _export([int? id]) {
    final int? target = id ?? _vm.selectedId;
    if (target != null) _vm.export(target);
  }

  void _copy([int? id]) {
    final int? target = id ?? _vm.selectedId;
    if (target != null) _vm.copy(target);
  }

  Future<void> _togglePin([int? id]) async {
    final int? target = id ?? _vm.selectedId;
    if (target == null) return;
    await _vm.togglePin(target);
    if (mounted && !_focusSelectedRow()) _pageFocus.requestFocus();
  }

  Future<void> _delete([int? id]) async {
    final Document? doc = _vm.find(id ?? _vm.selectedId);
    if (doc == null) return;
    if (!await DeleteDialog.show(context, doc) || !mounted) return;
    await _vm.delete(doc.id);
    if (mounted && !_focusSelectedRow()) _pageFocus.requestFocus();
  }

  void _move(int delta) {
    _vm.moveSelection(delta);
    _focusSelectedRow();
  }

  void _openMenu({required int id, Offset? globalPosition}) {
    final RenderBox? anchor = _menuAnchor.currentContext?.findRenderObject() as RenderBox?;
    if (anchor == null) return;
    Offset? local;
    if (globalPosition != null) {
      local = anchor.globalToLocal(globalPosition);
    } else {
      final RenderBox? row = _rowFocus[id]?.context?.findRenderObject() as RenderBox?;
      if (row == null) return;
      local = anchor.globalToLocal(row.localToGlobal(Offset(Sizes.gap24 * 2, row.size.height / 2)));
    }
    _vm.select(id);
    setState(() {
      _menuDocumentId = id;
      _menuFromKeyboard = globalPosition == null;
    });
    _menu.open(position: local);
  }

  void _onMenu(DocumentMenuAction action) {
    final int? id = _menuDocumentId;
    if (id == null) return;
    switch (action) {
      case DocumentMenuAction.open:
        _open(id);
      case DocumentMenuAction.rename:
        _rename(id);
      case DocumentMenuAction.duplicate:
        _duplicate(id);
      case DocumentMenuAction.togglePin:
        _togglePin(id);
      case DocumentMenuAction.export:
        _export(id);
      case DocumentMenuAction.copy:
        _copy(id);
      case DocumentMenuAction.delete:
        _delete(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool compact = _columns == DocumentColumns.stacked;
    return Shortcuts(
      shortcuts: _pageShortcuts,
      child: Actions(
        actions: <Type, Action<Intent>>{
          NewDocumentIntent: CallbackAction<NewDocumentIntent>(onInvoke: (_) => _new()),
          FocusSearchIntent: CallbackAction<FocusSearchIntent>(onInvoke: (_) => _focusSearch()),
          OpenDocumentIntent: CallbackAction<OpenDocumentIntent>(onInvoke: (_) => _open()),
          RenameDocumentIntent: CallbackAction<RenameDocumentIntent>(onInvoke: (_) => _rename()),
          DuplicateDocumentIntent: CallbackAction<DuplicateDocumentIntent>(
            onInvoke: (_) => _duplicate(),
          ),
          TogglePinIntent: CallbackAction<TogglePinIntent>(onInvoke: (_) => _togglePin()),
          ImportIntent: CallbackAction<ImportIntent>(onInvoke: (_) => _import()),
          ExportIntent: CallbackAction<ExportIntent>(
            onInvoke: (_) {
              _export();
              return null;
            },
          ),
          CopyMarkdownIntent: CallbackAction<CopyMarkdownIntent>(
            onInvoke: (_) {
              _copy();
              return null;
            },
          ),
          DeleteDocumentIntent: CallbackAction<DeleteDocumentIntent>(onInvoke: (_) => _delete()),
          MoveSelectionIntent: CallbackAction<MoveSelectionIntent>(
            onInvoke: (MoveSelectionIntent i) => _move(i.delta),
          ),
          ShowDocumentMenuIntent: CallbackAction<ShowDocumentMenuIntent>(
            onInvoke: (_) {
              final int? id = _vm.selectedId;
              if (id != null) _openMenu(id: id);
              return null;
            },
          ),
        },
        child: Focus(
          focusNode: _pageFocus,
          skipTraversal: true,
          child: ListenableBuilder(
            listenable: _vm,
            builder: (BuildContext context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                PageFrame(
                  bottomPadding: false,
                  child: LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints constraints) {
                      final bool inlineFilter =
                          !compact && constraints.maxWidth >= Sizes.inlineFilterMinWidth;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          if (compact && _compactSearch)
                            _compactSearchBar()
                          else
                            _header(compact: compact, inlineFilter: inlineFilter),
                          if (!inlineFilter)
                            Padding(
                              padding: const EdgeInsets.only(bottom: Sizes.gap8),
                              child: _filter(),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                Expanded(child: PageFrame(child: _card())),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header({required bool compact, required bool inlineFilter}) {
    final ShellColors c = ShellColors.of(context);
    final int count = _vm.allDocuments.length;
    return PageHeader(
      title: 'Library',
      count: _vm.loading || count == 0 ? null : '$count',
      actions: <Widget>[
        if (compact)
          ShortcutTooltip(
            message: 'Search',
            shortcut: AppShortcuts.search,
            child: IconButton(
              onPressed: _focusSearch,
              style: IconButton.styleFrom(backgroundColor: c.fill),
              icon: const Icon(Icons.search),
            ),
          )
        else
          Flexible(child: _searchField(width: Sizes.searchWidth)),
        if (inlineFilter) _filter(),
        ShortcutTooltip(
          message: 'Import',
          shortcut: AppShortcuts.importFiles,
          child: compact
              ? IconButton(
                  onPressed: _import,
                  style: IconButton.styleFrom(backgroundColor: c.fill),
                  icon: const Icon(Icons.file_open_outlined),
                )
              : TextButton.icon(
                  onPressed: _import,
                  icon: const Icon(Icons.file_open_outlined, size: Sizes.icon),
                  label: const Text('Import'),
                ),
        ),
        ShortcutTooltip(
          message: 'New document',
          shortcut: AppShortcuts.newDocument,
          child: compact
              ? IconButton.filled(
                  onPressed: _new,
                  style: IconButton.styleFrom(backgroundColor: c.brand, foregroundColor: c.onBrand),
                  icon: const Icon(Icons.add),
                )
              : FilledButton.icon(
                  onPressed: _new,
                  icon: const Icon(Icons.add, size: Sizes.icon),
                  label: const Text('New'),
                ),
        ),
      ],
    );
  }

  Widget _filter() => SegmentedControl<LibraryFilter>(
    segments: const <LibraryFilter, String>{
      LibraryFilter.all: 'All',
      LibraryFilter.pinned: 'Pinned',
    },
    value: _vm.filter,
    onChanged: _setFilter,
  );

  Widget _compactSearchBar() {
    return SizedBox(
      height: Sizes.controlHeight + Sizes.gap16,
      child: Center(child: _searchField(width: null)),
    );
  }

  Widget _searchField({required double? width}) => SearchField(
    controller: _search,
    focusNode: _searchFocus,
    width: width,
    onChanged: _vm.search,
    onClear: _clearSearch,
  );

  Widget _card() {
    final ShellColors c = ShellColors.of(context);
    final DocumentColumns columns = _columns;
    final List<Document> documents = _vm.documents;
    final Document? menuDocument = _vm.find(_menuDocumentId);
    return DocumentMenu(
      key: _menuAnchor,
      controller: _menu,
      pinned: menuDocument?.pinned ?? false,
      focusFirst: _menuFromKeyboard,
      onSelected: _onMenu,
      onClose: () {
        final int? id = _menuDocumentId;
        if (id != null) _rowFocus[id]?.requestFocus();
      },
      child: LibraryDropZone(
        formats: _vm.dropFormats,
        onDrop: _drop,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Sizes.cardRadius),
          child: ColoredBox(
            color: c.surface,
            child: _vm.loading
                ? const Align(alignment: Alignment.topCenter, child: DelayedProgress())
                : documents.isEmpty
                ? EmptyLibrary(
                    kind: _vm.allDocuments.isEmpty
                        ? EmptyKind.noDocuments
                        : (_vm.query.trim().isNotEmpty ? EmptyKind.noMatches : EmptyKind.noPinned),
                    query: _vm.query,
                    onNew: _new,
                    onImport: _import,
                    onClearSearch: _clearSearch,
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (columns.showHeader) ...<Widget>[
                        const DocumentListHeader(),
                        const Divider(indent: Sizes.gap16, endIndent: Sizes.gap16),
                      ],
                      Expanded(child: _list(documents, columns)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _list(List<Document> documents, DocumentColumns columns) {
    // Forget focus nodes of deleted documents.
    final Set<int> ids = _vm.allDocuments.map((Document d) => d.id).toSet();
    _rowFocus.removeWhere((int id, FocusNode node) {
      if (ids.contains(id)) return false;
      node.dispose();
      return true;
    });
    final int tabStop = documents.any((Document d) => d.id == _vm.selectedId)
        ? _vm.selectedId!
        : documents.first.id;
    return Shortcuts(
      shortcuts: _listShortcuts,
      child: FocusTraversalGroup(
        child: Scrollbar(
          controller: _scroll,
          thumbVisibility: true,
          child: ListView.separated(
            controller: _scroll,
            padding: const EdgeInsets.symmetric(vertical: Sizes.gap4),
            itemCount: documents.length,
            separatorBuilder: (_, _) =>
                const Divider(indent: DocumentColumns.dividerIndent, endIndent: Sizes.gap16),
            itemBuilder: (BuildContext context, int index) {
              final Document doc = documents[index];
              final FocusNode node = _nodeFor(doc.id)..skipTraversal = doc.id != tabStop;
              return DocumentRow(
                key: ValueKey<int>(doc.id),
                document: doc,
                columns: columns,
                selected: doc.id == _vm.selectedId,
                focusNode: node,
                onSelect: () {
                  _vm.select(doc.id);
                  node.requestFocus();
                },
                onOpen: () => _open(doc.id),
                onContextMenu: (Offset position) => _openMenu(id: doc.id, globalPosition: position),
              );
            },
          ),
        ),
      ),
    );
  }
}
