import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/shortcuts/app_shortcuts.dart';
import '../../core/shortcuts/intents.dart';
import '../../core/theme/shell_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/shortcut_tooltip.dart';

/// Back to the library, the title, the formatting buttons and the preview
/// toggle. Compact keeps Back, the title and the toggle; the rest moves into
/// a More menu.
class EditorToolbar extends StatelessWidget {
  const EditorToolbar({
    super.key,
    required this.title,
    required this.compact,
    required this.previewVisible,
    required this.onBack,
    required this.onFormat,
    required this.onTogglePreview,
    required this.onCopy,
    required this.onExport,
  });

  final String title;
  final bool compact;
  final bool previewVisible;
  final VoidCallback onBack;
  final ValueChanged<MarkdownFormat> onFormat;
  final VoidCallback onTogglePreview;
  final VoidCallback onCopy;
  final VoidCallback onExport;

  static const List<(MarkdownFormat, String, IconData, SingleActivator?)> _formats =
      <(MarkdownFormat, String, IconData, SingleActivator?)>[
        (MarkdownFormat.bold, 'Bold', Icons.format_bold, AppShortcuts.bold),
        (MarkdownFormat.italic, 'Italic', Icons.format_italic, AppShortcuts.italic),
        (MarkdownFormat.heading, 'Heading', Icons.title, AppShortcuts.heading),
        (MarkdownFormat.list, 'List', Icons.format_list_bulleted, null),
        (MarkdownFormat.code, 'Code', Icons.code, null),
        (MarkdownFormat.link, 'Link', Icons.link, AppShortcuts.link),
      ];

  @override
  Widget build(BuildContext context) {
    final ShellColors c = ShellColors.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return SizedBox(
      height: Sizes.toolbarHeight,
      child: Row(
        children: <Widget>[
          ShortcutTooltip(
            message: 'Library',
            shortcut: AppShortcuts.libraryPage,
            child: compact
                ? IconButton(
                    onPressed: onBack,
                    icon: Icon(Icons.arrow_back, color: c.brand),
                  )
                : TextButton.icon(
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back, size: Sizes.icon),
                    label: const Text('Library'),
                  ),
          ),
          const SizedBox(width: Sizes.gap8),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.titleMedium,
            ),
          ),
          if (!compact) ...<Widget>[
            for (final (MarkdownFormat f, String label, IconData icon, SingleActivator? key)
                in _formats)
              _button(label: label, icon: icon, shortcut: key, onPressed: () => onFormat(f)),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: Sizes.gap8),
              child: SizedBox(height: Sizes.icon, child: VerticalDivider(width: 1)),
            ),
          ],
          _button(
            label: previewVisible ? 'Hide preview' : 'Show preview',
            icon: Icons.vertical_split_outlined,
            shortcut: AppShortcuts.togglePreview,
            selected: previewVisible,
            onPressed: onTogglePreview,
          ),
          if (!compact) ...<Widget>[
            _button(
              label: 'Copy as Markdown',
              icon: Icons.content_copy_outlined,
              shortcut: AppShortcuts.copyMarkdown,
              onPressed: onCopy,
            ),
            _button(
              label: 'Export',
              icon: Icons.ios_share_outlined,
              shortcut: AppShortcuts.exportDocument,
              onPressed: onExport,
            ),
          ],
          if (compact) _moreMenu(context),
        ],
      ),
    );
  }

  Widget _button({
    required String label,
    required IconData icon,
    required SingleActivator? shortcut,
    required VoidCallback onPressed,
    bool selected = false,
  }) {
    return Builder(
      builder: (BuildContext context) {
        final ShellColors c = ShellColors.of(context);
        final Widget button = IconButton(
          onPressed: onPressed,
          isSelected: selected,
          style: IconButton.styleFrom(
            animationDuration: AppMotion.of(context, AppMotion.colorChange),
            backgroundColor: selected ? c.brandTint : Colors.transparent,
            foregroundColor: selected ? c.brand : c.ink,
          ),
          icon: Icon(icon, semanticLabel: label),
        );
        return shortcut == null
            ? Tooltip(message: label, child: button)
            : ShortcutTooltip(message: label, shortcut: shortcut, child: button);
      },
    );
  }

  Widget _moreMenu(BuildContext context) {
    final ShellColors c = ShellColors.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return MenuAnchor(
      menuChildren: <Widget>[
        for (final (VoidCallback onPressed, String label, IconData icon, SingleActivator? key)
            in <(VoidCallback, String, IconData, SingleActivator?)>[
              for (final (MarkdownFormat f, String label, IconData icon, SingleActivator? key)
                  in _formats)
                (() => onFormat(f), label, icon, key),
              (onCopy, 'Copy as Markdown', Icons.content_copy_outlined, AppShortcuts.copyMarkdown),
              (onExport, 'Export…', Icons.ios_share_outlined, AppShortcuts.exportDocument),
            ])
          MenuItemButton(
            onPressed: onPressed,
            leadingIcon: Icon(icon, size: Sizes.icon),
            style: MenuItemButton.styleFrom(
              minimumSize: const Size(Sizes.menuWidth, Sizes.controlHeight),
              padding: const EdgeInsets.symmetric(horizontal: Sizes.gap12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Sizes.rowRadius)),
            ),
            trailingIcon: key == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(left: Sizes.gap24),
                    child: Text(
                      AppShortcuts.label(key),
                      style: text.labelMedium!.copyWith(color: c.ink3),
                    ),
                  ),
            child: Text(label, style: text.bodyMedium!.copyWith(color: c.ink)),
          ),
      ],
      builder: (BuildContext context, MenuController controller, _) => Tooltip(
        message: 'More',
        child: IconButton(
          onPressed: () => controller.isOpen ? controller.close() : controller.open(),
          icon: const Icon(Icons.more_horiz),
        ),
      ),
    );
  }
}
