import 'package:flutter/widgets.dart';

/// Window size classes, by the width of the Flutter view.
enum Breakpoint {
  compact(label: 'Compact', minWidth: 0),
  medium(label: 'Medium', minWidth: 600),
  expanded(label: 'Expanded', minWidth: 840),
  extraLarge(label: 'Extra large', minWidth: 1440);

  const Breakpoint({required this.label, required this.minWidth});

  final String label;

  /// Smallest width (vp) in this class.
  final double minWidth;

  static Breakpoint of(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    return values.lastWhere((Breakpoint b) => width >= b.minWidth);
  }

  bool get isCompact => this == compact;

  /// Expanded and wider: side nav with shortcut hints, two-column settings.
  bool get hasSideNav => index >= expanded.index;
}
