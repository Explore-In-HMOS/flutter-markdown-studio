import 'package:flutter/material.dart';

import '../motion.dart';
import '../theme/shell_colors.dart';
import '../theme/tokens.dart';

/// Shows [message] in a floating bar at the bottom centre for four seconds.
void showFeedback(BuildContext context, String message) {
  final ShellColors c = ShellColors.of(context);
  final double width = (MediaQuery.sizeOf(context).width - 2 * Sizes.pagePaddingCompact).clamp(
    0,
    Sizes.feedbackWidth,
  );
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        width: width,
        elevation: 0,
        clipBehavior: Clip.none,
        padding: EdgeInsets.zero,
        backgroundColor: Colors.transparent,
        duration: const Duration(seconds: 4),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: Sizes.gap16, vertical: Sizes.gap12),
          decoration: BoxDecoration(
            color: c.menu,
            borderRadius: BorderRadius.circular(Sizes.rowRadius),
            boxShadow: <BoxShadow>[
              BoxShadow(color: c.menuShadow, offset: const Offset(0, 12), blurRadius: 40),
            ],
          ),
          child: Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: c.ink),
          ),
        ),
      ),
      snackBarAnimationStyle: AppMotion.snackBarStyle(context),
    );
}
