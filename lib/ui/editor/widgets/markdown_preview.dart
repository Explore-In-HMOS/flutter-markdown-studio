import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../../core/theme/shell_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/desktop_context_menu.dart';

/// The rendered document. Text is selectable; links are not opened, but a
/// right click on one offers Copy link.
class MarkdownPreview extends StatefulWidget {
  const MarkdownPreview({super.key, required this.text, required this.padding});

  final String text;
  final double padding;

  @override
  State<MarkdownPreview> createState() => _MarkdownPreviewState();
}

class _MarkdownPreviewState extends State<MarkdownPreview> {
  final ScrollController _scroll = ScrollController();

  /// Filled by [_onTapLink] while the context menu asks a link for its href.
  String? _capturedHref;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onTapLink(String text, String? href, String title) => _capturedHref = href;

  /// The href of the link at [globalPosition] in [state], if any. The package
  /// keeps the href only inside the link's tap callback, so that callback is
  /// run and [_onTapLink] records it instead of opening anything.
  String? _hrefAt(EditableTextState state, Offset globalPosition) {
    final RenderEditable editable = state.renderEditable;
    final TextPosition position = editable.getPositionForPoint(globalPosition);
    final InlineSpan? span = editable.text?.getSpanForPosition(position);
    final GestureRecognizer? recognizer = span is TextSpan ? span.recognizer : null;
    if (recognizer is! TapGestureRecognizer) return null;
    _capturedHref = null;
    recognizer.onTap?.call();
    return _capturedHref;
  }

  @override
  Widget build(BuildContext context) {
    final ShellColors c = ShellColors.of(context);
    return PointerKindTracker(
      builder: (BuildContext context, ValueGetter<bool> isMouse) => Scrollbar(
        controller: _scroll,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _scroll,
          padding: EdgeInsets.all(widget.padding),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: Sizes.previewMaxWidth,
                maxWidth: Sizes.previewMaxWidth,
              ),
              child: widget.text.trim().isEmpty
                  ? Text(
                      'Nothing to preview',
                      style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: c.ink3),
                    )
                  : MarkdownBody(
                      data: widget.text,
                      selectable: true,
                      onTapLink: _onTapLink,
                      styleSheet: _styleSheet(context),
                      contextMenuBuilder: (BuildContext context, EditableTextState state) {
                        final String? href = _hrefAt(state, state.contextMenuAnchors.primaryAnchor);
                        return buildTextContextMenu(
                          context: context,
                          isMouse: isMouse(),
                          anchors: state.contextMenuAnchors,
                          items: <ContextMenuButtonItem>[
                            ...state.contextMenuButtonItems,
                            if (href != null)
                              ContextMenuButtonItem(
                                label: 'Copy link',
                                onPressed: () {
                                  Clipboard.setData(ClipboardData(text: href));
                                  state.hideToolbar();
                                },
                              ),
                          ],
                        );
                      },
                    ),
            ),
          ),
        ),
      ),
    );
  }

  static MarkdownStyleSheet _styleSheet(BuildContext context) {
    final ShellColors c = ShellColors.of(context);
    final TextStyle body = Theme.of(
      context,
    ).textTheme.bodyLarge!.copyWith(fontSize: 16, height: 1.65, color: c.ink);
    TextStyle heading(double size) =>
        body.copyWith(fontSize: size, fontWeight: FontWeight.w500, height: 1.3);
    final TextStyle code = TextStyle(fontFamily: 'monospace', fontSize: 14, color: c.ink);
    return MarkdownStyleSheet(
      p: body,
      h1: heading(28),
      h2: heading(22),
      h3: heading(18),
      h4: heading(16),
      h5: heading(16),
      h6: heading(16),
      h1Padding: const EdgeInsets.only(top: Sizes.gap8),
      h2Padding: const EdgeInsets.only(top: Sizes.gap8),
      strong: const TextStyle(fontWeight: FontWeight.w700),
      em: const TextStyle(fontStyle: FontStyle.italic),
      a: TextStyle(color: c.brand, decoration: TextDecoration.underline, decorationColor: c.brand),
      code: code.copyWith(backgroundColor: c.fill),
      codeblockPadding: const EdgeInsets.all(Sizes.gap16),
      codeblockDecoration: BoxDecoration(
        color: c.fill,
        borderRadius: BorderRadius.circular(Sizes.rowRadius),
      ),
      blockquote: body.copyWith(color: c.ink2),
      blockquotePadding: const EdgeInsets.only(left: Sizes.gap16),
      blockquoteDecoration: BoxDecoration(
        border: Border(left: BorderSide(color: c.line, width: 3)),
      ),
      listBullet: body,
      tableHead: body.copyWith(fontWeight: FontWeight.w500),
      tableBody: body,
      tableBorder: TableBorder.all(color: c.line),
      tableHeadAlign: TextAlign.start,
      tableCellsPadding: const EdgeInsets.symmetric(horizontal: Sizes.gap12, vertical: Sizes.gap8),
      tableCellsDecoration: const BoxDecoration(),
      tableHeadCellsDecoration: BoxDecoration(color: c.fill),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.line)),
      ),
      blockSpacing: Sizes.gap12,
    );
  }
}
