import 'package:flutter/material.dart';
import 'package:super_drag_and_drop/super_drag_and_drop.dart';

import '../../../domain/models/editor_text_size.dart';
import '../../core/motion.dart';
import '../../core/shortcuts/app_shortcuts.dart';
import '../../core/shortcuts/intents.dart';
import '../../core/theme/shell_colors.dart';
import '../../core/theme/tokens.dart';
import '../../shell/breakpoint.dart';
import '../markdown_edits.dart';
import '../view_models/editor_view_model.dart';
import 'editor_toolbar.dart';
import 'markdown_editor.dart';
import 'markdown_preview.dart';
import 'split_divider.dart';
import 'status_line.dart';

/// The open document: toolbar, editor and preview, status line.
///
/// Expanded shows editor and preview side by side; Medium and Compact show
/// one of them, switched with the preview toggle.
class EditorPage extends StatefulWidget {
  const EditorPage({
    super.key,
    required this.viewModel,
    required this.onClose,
    required this.onCopy,
    required this.onExport,
    required this.textSize,
  });

  final EditorViewModel viewModel;

  final EditorTextSize textSize;

  final VoidCallback onCopy;

  final VoidCallback onExport;

  /// Leaves the editor after pending text was saved.
  final VoidCallback onClose;

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  EditorViewModel get _vm => widget.viewModel;

  late final TextEditingController _text = TextEditingController(text: _vm.document?.text ?? '');
  final FocusNode _editorFocus = FocusNode(debugLabel: 'editor');
  late final AppLifecycleListener _lifecycle;

  static const Map<ShortcutActivator, Intent> _shortcuts = <ShortcutActivator, Intent>{
    AppShortcuts.bold: FormatIntent(MarkdownFormat.bold),
    AppShortcuts.italic: FormatIntent(MarkdownFormat.italic),
    AppShortcuts.heading: FormatIntent(MarkdownFormat.heading),
    AppShortcuts.link: FormatIntent(MarkdownFormat.link),
    AppShortcuts.togglePreview: TogglePreviewIntent(),
    AppShortcuts.copyMarkdown: CopyMarkdownIntent(),
    AppShortcuts.exportDocument: ExportIntent(),
  };

  @override
  void initState() {
    super.initState();
    _text.addListener(_onText);
    // HarmonyOS closes the window without asking the app, so text is saved
    // whenever the app leaves the foreground.
    _lifecycle = AppLifecycleListener(onHide: _vm.flush, onPause: _vm.flush);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _editorFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _vm.flush();
    _lifecycle.dispose();
    _text
      ..removeListener(_onText)
      ..dispose();
    _editorFocus.dispose();
    super.dispose();
  }

  String _lastText = '';

  void _onText() {
    if (_text.text == _lastText) return;
    _lastText = _text.text;
    _vm.textChanged(_text.text);
  }

  void _format(MarkdownFormat format) {
    final TextEditingValue v = _text.value;
    _text.value = switch (format) {
      MarkdownFormat.bold => MarkdownEdits.bold(v),
      MarkdownFormat.italic => MarkdownEdits.italic(v),
      MarkdownFormat.heading => MarkdownEdits.heading(v),
      MarkdownFormat.list => MarkdownEdits.list(v),
      MarkdownFormat.code => MarkdownEdits.code(v),
      MarkdownFormat.link => MarkdownEdits.link(v),
    };
    if (!_vm.previewVisible || Breakpoint.of(context).hasSideNav) _editorFocus.requestFocus();
  }

  /// Saves pending text first, so the copy or file has every last change.
  Future<void> _copy() async {
    await _vm.flush();
    widget.onCopy();
  }

  Future<void> _export() async {
    await _vm.flush();
    widget.onExport();
  }

  /// Inserts dropped text at the caret, or at the end when the editor has
  /// no caret.
  Future<void> _drop(PerformDropEvent event) async {
    for (final DropItem item in event.session.items) {
      final String? text = await _vm.readDroppedText(item);
      if (text == null || !mounted) continue;
      _text.value = MarkdownEdits.insert(_text.value, text);
    }
    if (mounted) _editorFocus.requestFocus();
  }

  void _togglePreview() {
    _vm.togglePreview();
    final bool single = !Breakpoint.of(context).hasSideNav;
    if (!single || !_vm.previewVisible) {
      WidgetsBinding.instance
        ..addPostFrameCallback((_) {
          if (mounted) _editorFocus.requestFocus();
        })
        ..ensureVisualUpdate();
    }
  }

  @override
  Widget build(BuildContext context) {
    _lastText = _text.text;
    final Breakpoint breakpoint = Breakpoint.of(context);
    final bool compact = breakpoint.isCompact;
    final double padding = compact ? Sizes.pagePaddingCompact : Sizes.pagePadding;
    return Shortcuts(
      shortcuts: _shortcuts,
      child: Actions(
        actions: <Type, Action<Intent>>{
          FormatIntent: CallbackAction<FormatIntent>(
            onInvoke: (FormatIntent i) {
              _format(i.format);
              return null;
            },
          ),
          TogglePreviewIntent: CallbackAction<TogglePreviewIntent>(
            onInvoke: (_) {
              _togglePreview();
              return null;
            },
          ),
          CopyMarkdownIntent: CallbackAction<CopyMarkdownIntent>(
            onInvoke: (_) {
              _copy();
              return null;
            },
          ),
          ExportIntent: CallbackAction<ExportIntent>(
            onInvoke: (_) {
              _export();
              return null;
            },
          ),
        },
        child: ListenableBuilder(
          listenable: _vm,
          builder: (BuildContext context, _) => Padding(
            padding: EdgeInsets.fromLTRB(padding, Sizes.gap8, padding, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _text,
                  builder: (BuildContext context, TextEditingValue value, _) => EditorToolbar(
                    title: _vm.document?.title ?? '',
                    compact: compact,
                    previewVisible: _vm.previewVisible,
                    onBack: widget.onClose,
                    onFormat: _format,
                    onTogglePreview: _togglePreview,
                    onCopy: _copy,
                    onExport: _export,
                  ),
                ),
                const SizedBox(height: Sizes.gap8),
                Expanded(child: _panes(breakpoint)),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _text,
                  builder: (BuildContext context, TextEditingValue value, _) =>
                      StatusLine(text: value.text, state: _vm.state, error: _vm.error),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _panes(Breakpoint breakpoint) {
    final bool compact = breakpoint.isCompact;
    final Widget editor = DropRegion(
      formats: _vm.dropFormats,
      hitTestBehavior: HitTestBehavior.opaque,
      onDropOver: (_) => DropOperation.copy,
      onPerformDrop: _drop,
      child: _card(
        MarkdownEditor(
          controller: _text,
          focusNode: _editorFocus,
          fontSize: switch (widget.textSize) {
            EditorTextSize.small => Sizes.editorFontSmall,
            EditorTextSize.medium => Sizes.editorFontMedium,
            EditorTextSize.large => Sizes.editorFontLarge,
          },
          padding: compact ? Sizes.editorPaddingCompact : Sizes.editorPadding,
        ),
      ),
    );
    final Widget preview = _card(
      ValueListenableBuilder<TextEditingValue>(
        valueListenable: _text,
        builder: (BuildContext context, TextEditingValue value, _) => MarkdownPreview(
          text: value.text,
          padding: compact ? Sizes.editorPaddingCompact : Sizes.previewPadding,
        ),
      ),
    );

    if (breakpoint.hasSideNav) {
      return LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double width = constraints.maxWidth - Sizes.splitGap;
          final bool split = _vm.previewVisible;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(width: split ? width * _vm.split : constraints.maxWidth, child: editor),
              if (split) ...<Widget>[
                SplitDivider(
                  onResize: (double dx) => _vm.resizeSplit(dx, width, Sizes.minPaneWidth),
                  onReset: _vm.resetSplit,
                ),
                Expanded(child: _FadeIn(child: preview)),
              ],
            ],
          );
        },
      );
    }
    // One pane: both stay mounted, so the caret and scroll positions survive
    // switching between them.
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        _layer(editor, visible: !_vm.previewVisible),
        _layer(preview, visible: _vm.previewVisible),
      ],
    );
  }

  Widget _layer(Widget child, {required bool visible}) => IgnorePointer(
    ignoring: !visible,
    child: ExcludeFocus(
      excluding: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: AppMotion.of(context, AppMotion.crossFade),
        curve: AppMotion.standard,
        child: child,
      ),
    ),
  );

  Widget _card(Widget child) => ClipRRect(
    borderRadius: BorderRadius.circular(Sizes.cardRadius),
    child: ColoredBox(color: ShellColors.of(context).surface, child: child),
  );
}

/// Fades its child in once, when it first appears.
class _FadeIn extends StatelessWidget {
  const _FadeIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: 0, end: 1),
    duration: AppMotion.of(context, AppMotion.crossFade),
    curve: AppMotion.standard,
    builder: (BuildContext context, double opacity, Widget? child) =>
        Opacity(opacity: opacity, child: child),
    child: child,
  );
}
