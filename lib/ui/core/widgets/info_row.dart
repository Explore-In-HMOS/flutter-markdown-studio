import 'package:flutter/material.dart';

import '../theme/shell_colors.dart';
import '../theme/tokens.dart';

/// A row in a group card: label (with an optional line under it) and a value
/// or control on the right.
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.label,
    this.subtitle,
    this.value,
    this.trailing,
    this.stackTrailing = false,
  });

  final String label;
  final String? subtitle;
  final String? value;
  final Widget? trailing;

  /// Puts [trailing] under the label, for narrow windows.
  final bool stackTrailing;

  @override
  Widget build(BuildContext context) {
    final ShellColors c = ShellColors.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    if (stackTrailing && trailing != null) {
      return Padding(
        padding: const EdgeInsets.all(Sizes.gap12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(left: Sizes.gap4, bottom: Sizes.gap8),
              child: Text(label, style: text.bodyLarge),
            ),
            trailing!,
          ],
        ),
      );
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: Sizes.rowHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Sizes.gap16, vertical: Sizes.gap8),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(label, style: text.bodyLarge),
                  if (subtitle != null)
                    Text(subtitle!, style: text.labelMedium!.copyWith(color: c.ink2)),
                ],
              ),
            ),
            if (value != null)
              Container(
                // Long values wrap instead of pushing the label out.
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .4),
                padding: const EdgeInsets.only(left: Sizes.gap16),
                child: Text(
                  value!,
                  textAlign: TextAlign.end,
                  style: text.bodyMedium!.copyWith(
                    color: c.ink2,
                    fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                  ),
                ),
              ),
            if (trailing != null) ...<Widget>[const SizedBox(width: Sizes.gap16), trailing!],
          ],
        ),
      ),
    );
  }
}
