import 'package:flutter/material.dart';

import '../../shell/breakpoint.dart';
import '../theme/tokens.dart';

/// Page padding for the breakpoint, and the content max width in Extra large.
class PageFrame extends StatelessWidget {
  const PageFrame({super.key, required this.child, this.bottomPadding = true});

  final Widget child;

  /// False for a header that sits above the page body.
  final bool bottomPadding;

  @override
  Widget build(BuildContext context) {
    final double padding = Breakpoint.of(context).isCompact
        ? Sizes.pagePaddingCompact
        : Sizes.pagePadding;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Sizes.contentMaxWidth + 2 * Sizes.pagePadding),
        child: Padding(
          padding: EdgeInsets.fromLTRB(padding, Sizes.gap8, padding, bottomPadding ? padding : 0),
          child: child,
        ),
      ),
    );
  }
}
