import 'package:flutter/material.dart';

import '../../core/shortcuts/app_shortcuts.dart';
import '../../core/theme/shell_colors.dart';
import '../../core/theme/tokens.dart';

enum DocumentMenuAction { open, rename, duplicate, togglePin, export, copy, delete }

/// The context menu around the document list. The page opens it with
/// [controller] at the pointer (right click) or at the row (Shift+F10).
class DocumentMenu extends StatelessWidget {
  const DocumentMenu({
    super.key,
    required this.controller,
    required this.pinned,
    required this.onSelected,
    required this.onClose,
    required this.focusFirst,
    required this.child,
  });

  final MenuController controller;

  /// Whether the document the menu acts on is pinned: Pin or Unpin.
  final bool pinned;
  final ValueChanged<DocumentMenuAction> onSelected;
  final VoidCallback onClose;

  /// Focus Open when the menu opens (Shift+F10), not on right click.
  final bool focusFirst;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ShellColors c = ShellColors.of(context);
    return MenuAnchor(
      controller: controller,
      onClose: onClose,
      consumeOutsideTap: true,
      menuChildren: <Widget>[
        _item(context, 'Open', AppShortcuts.open, DocumentMenuAction.open, autofocus: focusFirst),
        _item(context, 'Rename', AppShortcuts.rename, DocumentMenuAction.rename),
        _item(context, 'Duplicate', AppShortcuts.duplicate, DocumentMenuAction.duplicate),
        _item(
          context,
          pinned ? 'Unpin' : 'Pin to top',
          AppShortcuts.pin,
          DocumentMenuAction.togglePin,
        ),
        _item(context, 'Export…', AppShortcuts.exportDocument, DocumentMenuAction.export),
        _item(context, 'Copy as Markdown', AppShortcuts.copyMarkdown, DocumentMenuAction.copy),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: Sizes.gap4, horizontal: Sizes.gap12),
          child: Divider(),
        ),
        _item(context, 'Delete', AppShortcuts.delete, DocumentMenuAction.delete, color: c.danger),
      ],
      child: child,
    );
  }

  Widget _item(
    BuildContext context,
    String label,
    SingleActivator shortcut,
    DocumentMenuAction action, {
    Color? color,
    bool autofocus = false,
  }) {
    final ShellColors c = ShellColors.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return MenuItemButton(
      autofocus: autofocus,
      onPressed: () => onSelected(action),
      style:
          MenuItemButton.styleFrom(
            minimumSize: const Size(Sizes.menuWidth, Sizes.controlHeight),
            padding: const EdgeInsets.symmetric(horizontal: Sizes.gap12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Sizes.rowRadius)),
            foregroundColor: color ?? c.ink,
            textStyle: text.bodyMedium,
          ).copyWith(
            overlayColor: WidgetStateProperty.resolveWith(
              (Set<WidgetState> states) =>
                  states.contains(WidgetState.hovered) || states.contains(WidgetState.focused)
                  ? c.hover
                  : null,
            ),
          ),
      trailingIcon: Padding(
        padding: const EdgeInsets.only(left: Sizes.gap24),
        child: Text(AppShortcuts.label(shortcut), style: text.labelMedium!.copyWith(color: c.ink3)),
      ),
      child: Text(label, style: text.bodyMedium!.copyWith(color: color ?? c.ink)),
    );
  }
}
