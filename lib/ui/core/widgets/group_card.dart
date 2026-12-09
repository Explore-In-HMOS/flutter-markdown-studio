import 'package:flutter/material.dart';

import '../theme/shell_colors.dart';
import '../theme/tokens.dart';

/// A white grouped card; [children] are separated by inset dividers.
class GroupCard extends StatelessWidget {
  const GroupCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ShellColors.of(context).surface,
        borderRadius: BorderRadius.circular(Sizes.cardRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Sizes.gap4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < children.length; i++) ...<Widget>[
              if (i > 0) const Divider(indent: Sizes.gap16, endIndent: Sizes.gap16),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}
