import 'package:flutter/material.dart';

import '../../core/theme/shell_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/focus_ring.dart';
import '../destination.dart';
import '../view_models/shell_view_model.dart';

/// A 48 px side nav row: icon, label and the Ctrl+N hint on the right.
class SideNavItem extends StatelessWidget {
  const SideNavItem({super.key, required this.page, required this.selected, required this.onTap});

  final AppPage page;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ShellColors c = ShellColors.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final BorderRadius radius = BorderRadius.circular(Sizes.navItemRadius);
    return Semantics(
      selected: selected,
      button: true,
      child: FocusRing(
        borderRadius: radius,
        child: Material(
          color: selected ? c.brandTint : Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            focusColor: Colors.transparent,
            mouseCursor: SystemMouseCursors.click,
            child: SizedBox(
              height: Sizes.sideNavItemHeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Sizes.gap16),
                child: Row(
                  children: <Widget>[
                    Icon(
                      selected ? page.selectedIcon : page.icon,
                      color: selected ? c.brand : c.ink2,
                    ),
                    const SizedBox(width: Sizes.gap12),
                    Expanded(
                      child: Text(
                        page.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyLarge!.copyWith(
                          color: selected ? c.brand : c.ink,
                          fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                        ),
                      ),
                    ),
                    Text(page.shortcutLabel, style: text.labelMedium!.copyWith(color: c.ink3)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
