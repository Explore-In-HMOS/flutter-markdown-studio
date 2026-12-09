import 'package:flutter/material.dart';

import '../../core/theme/shell_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/focus_ring.dart';
import '../destination.dart';
import '../view_models/shell_view_model.dart';

/// Rail and bottom bar item: the icon in a 56 × 32 chip, the label under it.
class NavChipItem extends StatelessWidget {
  const NavChipItem({super.key, required this.page, required this.selected, required this.onTap});

  final AppPage page;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ShellColors c = ShellColors.of(context);
    final BorderRadius chipRadius = BorderRadius.circular(Sizes.railChipHeight / 2);
    return Semantics(
      selected: selected,
      button: true,
      label: page.label,
      excludeSemantics: true,
      child: Tooltip(
        message: '${page.label}  ${page.shortcutLabel}',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Sizes.rowRadius),
          focusColor: Colors.transparent,
          hoverColor: Colors.transparent,
          mouseCursor: SystemMouseCursors.click,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Sizes.gap4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                FocusRing(
                  borderRadius: chipRadius,
                  child: _Chip(selected: selected, radius: chipRadius, page: page),
                ),
                const SizedBox(height: Sizes.gap4),
                Text(
                  page.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall!.copyWith(
                    color: selected ? c.brand : c.ink2,
                    fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatefulWidget {
  const _Chip({required this.selected, required this.radius, required this.page});

  final bool selected;
  final BorderRadius radius;
  final AppPage page;

  @override
  State<_Chip> createState() => _ChipState();
}

class _ChipState extends State<_Chip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final ShellColors c = ShellColors.of(context);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: Sizes.railChipWidth,
        height: Sizes.railChipHeight,
        decoration: BoxDecoration(
          color: widget.selected ? c.brandTint : (_hovered ? c.hover : Colors.transparent),
          borderRadius: widget.radius,
        ),
        child: Icon(
          widget.selected ? widget.page.selectedIcon : widget.page.icon,
          color: widget.selected ? c.brand : c.ink2,
        ),
      ),
    );
  }
}
