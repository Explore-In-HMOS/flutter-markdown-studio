import 'package:flutter/material.dart';

import '../../core/shortcuts/app_shortcuts.dart';
import '../../core/theme/shell_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/keycaps.dart';
import '../../core/widgets/shortcut_tooltip.dart';

enum EmptyKind { noDocuments, noMatches, noPinned }

/// One line and the actions that fit: New document and Import, Clear
/// search, or nothing.
class EmptyLibrary extends StatelessWidget {
  const EmptyLibrary({
    super.key,
    required this.kind,
    required this.query,
    required this.onNew,
    required this.onImport,
    required this.onClearSearch,
  });

  final EmptyKind kind;
  final String query;
  final VoidCallback onNew;
  final VoidCallback onImport;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) {
    final ShellColors c = ShellColors.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Sizes.gap24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (kind == EmptyKind.noDocuments) ...<Widget>[
              Icon(Icons.description_outlined, size: Sizes.emptyIcon, color: c.ink3),
              const SizedBox(height: Sizes.gap16),
            ],
            Text(
              switch (kind) {
                EmptyKind.noDocuments => 'No documents yet',
                EmptyKind.noMatches => 'No documents match "${query.trim()}"',
                EmptyKind.noPinned => 'No pinned documents',
              },
              textAlign: TextAlign.center,
              style: kind == EmptyKind.noDocuments
                  ? text.titleMedium
                  : text.bodyLarge!.copyWith(color: c.ink2),
            ),
            if (kind == EmptyKind.noDocuments) ...<Widget>[
              const SizedBox(height: Sizes.gap16),
              Wrap(
                spacing: Sizes.gap8,
                runSpacing: Sizes.gap8,
                alignment: WrapAlignment.center,
                children: <Widget>[
                  ShortcutTooltip(
                    message: 'New document',
                    shortcut: AppShortcuts.newDocument,
                    child: FilledButton.icon(
                      onPressed: onNew,
                      icon: const Icon(Icons.add, size: Sizes.icon),
                      label: const Text('New document'),
                    ),
                  ),
                  ShortcutTooltip(
                    message: 'Import',
                    shortcut: AppShortcuts.importFiles,
                    child: TextButton.icon(
                      onPressed: onImport,
                      icon: const Icon(Icons.file_open_outlined, size: Sizes.icon),
                      label: const Text('Import…'),
                    ),
                  ),
                ],
              ),
            ],
            if (kind == EmptyKind.noMatches) ...<Widget>[
              const SizedBox(height: Sizes.gap16),
              TextButton(
                onPressed: onClearSearch,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Text('Clear search'),
                    const SizedBox(width: Sizes.gap8),
                    Keycaps(keys: AppShortcuts.keys(AppShortcuts.cancel)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
