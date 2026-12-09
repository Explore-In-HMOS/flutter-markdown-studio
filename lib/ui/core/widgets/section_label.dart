import 'package:flutter/material.dart';

import '../theme/shell_colors.dart';
import '../theme/tokens.dart';

class SectionLabel extends StatelessWidget {
  const SectionLabel({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Sizes.gap16, Sizes.gap16, Sizes.gap16, Sizes.gap8),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium!.copyWith(color: ShellColors.of(context).ink2),
      ),
    );
  }
}
