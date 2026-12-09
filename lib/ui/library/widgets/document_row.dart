import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../domain/models/document.dart';
import '../../core/format.dart';
import '../../core/motion.dart';
import '../../core/theme/shell_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/focus_ring.dart';
import 'document_columns.dart';

/// One document: title, excerpt and date. Hover, selection (brand tint) and
/// keyboard focus (inset ring) are drawn independently.
class DocumentRow extends StatefulWidget {
  const DocumentRow({
    super.key,
    required this.document,
    required this.columns,
    required this.selected,
    required this.focusNode,
    required this.onSelect,
    required this.onOpen,
    required this.onContextMenu,
  });

  final Document document;
  final DocumentColumns columns;
  final bool selected;
  final FocusNode focusNode;
  final VoidCallback onSelect;
  final VoidCallback onOpen;

  /// Right click, with the pointer position in global coordinates.
  final ValueChanged<Offset> onContextMenu;

  @override
  State<DocumentRow> createState() => _DocumentRowState();
}

class _DocumentRowState extends State<DocumentRow> {
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(DocumentRow old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      old.focusNode.removeListener(_onFocus);
      widget.focusNode.addListener(_onFocus);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocus);
    super.dispose();
  }

  // A row reached with Tab becomes the selection, so Enter and the shortcuts
  // act on the row that shows the focus ring.
  void _onFocus() {
    if (widget.focusNode.hasFocus && !widget.selected) widget.onSelect();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final ShellColors c = ShellColors.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final Document doc = widget.document;
    final BorderRadius radius = BorderRadius.circular(Sizes.rowRadius);
    const List<FontFeature> tabular = <FontFeature>[FontFeature.tabularFigures()];
    final TextStyle dateStyle = text.labelMedium!.copyWith(color: c.ink2, fontFeatures: tabular);
    final bool stacked = widget.columns == DocumentColumns.stacked;
    final String date = Format.date(doc.updated);
    final String excerpt = doc.excerpt;

    final Widget title = Row(
      children: <Widget>[
        Flexible(
          child: Text(
            doc.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodyLarge!.copyWith(
              color: widget.selected ? c.brand : c.ink,
              fontWeight: widget.selected ? FontWeight.w500 : FontWeight.w400,
            ),
          ),
        ),
        if (doc.pinned) ...<Widget>[
          const SizedBox(width: Sizes.gap4),
          Icon(Icons.push_pin, size: Sizes.pinIcon, color: c.brand, semanticLabel: 'Pinned'),
        ],
      ],
    );

    final Widget secondLine = Text(
      stacked ? (excerpt.isEmpty ? date : '$date · $excerpt') : excerpt,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: text.bodyMedium!.copyWith(color: c.ink2, fontFeatures: stacked ? tabular : null),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DocumentColumns.rowMargin),
      child: Focus(
        focusNode: widget.focusNode,
        child: FocusRing(
          borderRadius: radius,
          focused: widget.focusNode.hasFocus,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            child: Listener(
              // Select on press, without waiting for the double-click timeout.
              onPointerDown: (PointerDownEvent e) {
                if (e.buttons == kPrimaryButton || e.buttons == kSecondaryButton) {
                  widget.onSelect();
                }
              },
              child: GestureDetector(
                // A mouse opens with a double click, a finger with one tap.
                onTapUp: (TapUpDetails d) {
                  if (d.kind == PointerDeviceKind.touch) widget.onOpen();
                },
                onDoubleTap: widget.onOpen,
                onSecondaryTapUp: (TapUpDetails d) => widget.onContextMenu(d.globalPosition),
                onLongPressStart: (LongPressStartDetails d) =>
                    widget.onContextMenu(d.globalPosition),
                child: AnimatedContainer(
                  duration: AppMotion.of(context, AppMotion.hover),
                  curve: AppMotion.standard,
                  height: widget.columns.rowHeight(MediaQuery.textScalerOf(context)),
                  padding: const EdgeInsets.symmetric(horizontal: Sizes.gap12),
                  decoration: BoxDecoration(
                    color: widget.selected
                        ? c.brandTint
                        : (_hovered ? c.hover : Colors.transparent),
                    borderRadius: radius,
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: Sizes.iconTile,
                        height: Sizes.iconTile,
                        decoration: BoxDecoration(
                          color: c.brandTint,
                          borderRadius: BorderRadius.circular(Sizes.gap8),
                        ),
                        child: Icon(
                          Icons.description_outlined,
                          size: Sizes.icon - 2,
                          color: c.brand,
                        ),
                      ),
                      const SizedBox(width: Sizes.gap12),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[title, if (stacked || excerpt.isNotEmpty) secondLine],
                        ),
                      ),
                      if (!stacked)
                        SizedBox(
                          width: DocumentColumns.updatedWidth,
                          child: Text(
                            date,
                            style: dateStyle,
                            maxLines: 1,
                            textAlign: TextAlign.end,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
