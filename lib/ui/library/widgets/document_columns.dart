import 'package:flutter/widgets.dart';

import '../../core/theme/tokens.dart';
import '../../shell/breakpoint.dart';

/// How the document list is laid out at a breakpoint.
enum DocumentColumns {
  /// Compact: the date on the excerpt line, no header.
  stacked(showHeader: false),

  /// Medium: the date on the right, no header.
  plain(showHeader: false),

  /// Expanded and wider: the date on the right, with a Title / Updated header.
  withHeader(showHeader: true);

  const DocumentColumns({required this.showHeader});

  final bool showHeader;

  static const double updatedWidth = 140;

  /// Space between the card edge and a row's highlight.
  static const double rowMargin = Sizes.gap4;
  static const EdgeInsets rowPadding = EdgeInsets.symmetric(horizontal: Sizes.gap12 + rowMargin);

  /// Where the inset dividers start: under the title, past the icon tile.
  static const double dividerIndent = Sizes.gap12 + rowMargin + Sizes.iconTile + Sizes.gap12;

  /// Row height, grown by what the system text size adds to its two lines.
  double rowHeight(TextScaler scaler) {
    final double grown = (scaler.scale(16) - 16) + (scaler.scale(14) - 14);
    return (this == stacked ? Sizes.documentRowHeightCompact : Sizes.documentRowHeight) + grown;
  }

  static DocumentColumns forBreakpoint(Breakpoint b) => switch (b) {
    Breakpoint.compact => stacked,
    Breakpoint.medium => plain,
    _ => withHeader,
  };
}
