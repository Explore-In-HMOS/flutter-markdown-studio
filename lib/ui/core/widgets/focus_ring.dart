import 'package:flutter/material.dart';

import '../theme/shell_colors.dart';
import '../theme/tokens.dart';

/// Draws a 2 px inset brand ring on [child] while something inside it has
/// focus and the highlight mode is traditional (keyboard or mouse in use).
/// On HarmonyOS touch input switches the mode, and the ring hides.
class FocusRing extends StatefulWidget {
  const FocusRing({super.key, required this.borderRadius, required this.child, this.focused});

  final BorderRadius borderRadius;
  final Widget child;

  /// Overrides the tracked focus, for widgets that already know it.
  final bool? focused;

  @override
  State<FocusRing> createState() => _FocusRingState();
}

class _FocusRingState extends State<FocusRing> {
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightMode);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightMode);
    super.dispose();
  }

  void _onHighlightMode(FocusHighlightMode _) {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final bool visible =
        (widget.focused ?? _hasFocus) &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (bool value) => setState(() => _hasFocus = value),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: widget.borderRadius,
          border: visible
              ? Border.all(color: ShellColors.of(context).brand, width: Sizes.focusRingWidth)
              : null,
        ),
        child: widget.child,
      ),
    );
  }
}
