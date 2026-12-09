import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/motion.dart';
import '../../core/theme/shell_colors.dart';
import '../../core/theme/tokens.dart';

/// The draggable divider between editor and preview. Arrow keys move it when
/// focused; Home or a double click resets it.
class SplitDivider extends StatefulWidget {
  const SplitDivider({super.key, required this.onResize, required this.onReset});

  static const double _keyboardStep = 16;

  final ValueChanged<double> onResize;
  final VoidCallback onReset;

  @override
  State<SplitDivider> createState() => _SplitDividerState();
}

class _SplitDividerState extends State<SplitDivider> {
  bool _hovered = false;
  bool _focused = false;
  bool _dragging = false;

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      widget.onResize(-SplitDivider._keyboardStep);
    } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      widget.onResize(SplitDivider._keyboardStep);
    } else if (event.logicalKey == LogicalKeyboardKey.home) {
      widget.onReset();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final ShellColors c = ShellColors.of(context);
    final bool active = _hovered || _focused || _dragging;
    return Semantics(
      label: 'Resize editor and preview',
      child: Focus(
        onFocusChange: (bool f) => setState(() => _focused = f),
        onKeyEvent: _onKey,
        // SystemMouseCursors.resizeColumn fails on HarmonyOS (setPointerStyle
        // error 401); resizeLeftRight shows the same horizontal resize cursor.
        child: MouseRegion(
          cursor: SystemMouseCursors.resizeLeftRight,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: Tooltip(
            message: 'Drag or use ←/→ to resize · double-click or Home to reset',
            waitDuration: const Duration(milliseconds: 600),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (_) => setState(() => _dragging = true),
              onHorizontalDragUpdate: (DragUpdateDetails d) => widget.onResize(d.delta.dx),
              onHorizontalDragEnd: (_) => setState(() => _dragging = false),
              onDoubleTap: widget.onReset,
              child: SizedBox(
                width: Sizes.splitGap,
                child: Center(
                  child: AnimatedContainer(
                    duration: AppMotion.of(context, AppMotion.dividerHover),
                    curve: AppMotion.standard,
                    width: active ? Sizes.splitLineActive : 1,
                    color: active ? c.brand : Theme.of(context).colorScheme.outlineVariant,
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
