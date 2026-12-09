import 'package:flutter/material.dart';

import '../../core/theme/shell_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/desktop_context_menu.dart';

/// The monospace text field that fills its card, with a visible scrollbar
/// and the desktop context menu.
class MarkdownEditor extends StatefulWidget {
  const MarkdownEditor({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.fontSize,
    required this.padding,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final double fontSize;
  final double padding;

  @override
  State<MarkdownEditor> createState() => _MarkdownEditorState();
}

class _MarkdownEditorState extends State<MarkdownEditor> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ShellColors c = ShellColors.of(context);
    const InputBorder none = InputBorder.none;
    return PointerKindTracker(
      builder: (BuildContext context, ValueGetter<bool> isMouse) => Scrollbar(
        controller: _scroll,
        thumbVisibility: true,
        child: TextField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          scrollController: _scroll,
          maxLines: null,
          expands: true,
          keyboardType: TextInputType.multiline,
          textAlignVertical: TextAlignVertical.top,
          cursorColor: c.brand,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: widget.fontSize,
            height: Sizes.editorLineHeight,
            color: c.ink,
          ),
          decoration: InputDecoration(
            filled: false,
            border: none,
            enabledBorder: none,
            focusedBorder: none,
            hintText: 'Start writing…',
            hintStyle: TextStyle(fontSize: widget.fontSize, color: c.ink3),
            contentPadding: EdgeInsets.all(widget.padding),
          ),
          contextMenuBuilder: (BuildContext context, EditableTextState state) =>
              buildTextContextMenu(
                context: context,
                isMouse: isMouse(),
                anchors: state.contextMenuAnchors,
                items: state.contextMenuButtonItems,
              ),
        ),
      ),
    );
  }
}
