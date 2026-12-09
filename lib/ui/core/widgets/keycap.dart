import 'package:flutter/material.dart';

import '../theme/shell_colors.dart';
import '../theme/tokens.dart';

class Keycap extends StatelessWidget {
  const Keycap({super.key, required this.label, this.color, this.background});

  final String label;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final ShellColors c = ShellColors.of(context);
    return Container(
      constraints: const BoxConstraints(minWidth: Sizes.gap24),
      padding: const EdgeInsets.symmetric(horizontal: Sizes.gap8 - 2, vertical: 2),
      decoration: BoxDecoration(
        color: background ?? c.fill,
        borderRadius: BorderRadius.circular(Sizes.gap8 - 2),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelSmall!.copyWith(color: color ?? c.ink2),
      ),
    );
  }
}
