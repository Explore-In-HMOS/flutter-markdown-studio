import 'package:flutter/material.dart';

import '../../core/shortcuts/app_shortcuts.dart';
import '../../core/widgets/group_card.dart';
import '../../core/widgets/info_row.dart';
import '../../core/widgets/keycaps.dart';

class ShortcutList extends StatelessWidget {
  const ShortcutList({super.key});

  static const List<(String, SingleActivator)> _entries = <(String, SingleActivator)>[
    ('Library', AppShortcuts.libraryPage),
    ('Settings', AppShortcuts.settingsPage),
    ('New document', AppShortcuts.newDocument),
    ('Import', AppShortcuts.importFiles),
    ('Search', AppShortcuts.search),
    ('Open', AppShortcuts.open),
    ('Rename', AppShortcuts.rename),
    ('Duplicate', AppShortcuts.duplicate),
    ('Pin or unpin', AppShortcuts.pin),
    ('Export', AppShortcuts.exportDocument),
    ('Copy as Markdown', AppShortcuts.copyMarkdown),
    ('Delete', AppShortcuts.delete),
    ('Context menu', AppShortcuts.menu),
    ('Bold', AppShortcuts.bold),
    ('Italic', AppShortcuts.italic),
    ('Heading', AppShortcuts.heading),
    ('Link', AppShortcuts.link),
    ('Show or hide preview', AppShortcuts.togglePreview),
  ];

  @override
  Widget build(BuildContext context) {
    return GroupCard(
      children: <Widget>[
        for (final (String label, SingleActivator activator) in _entries)
          InfoRow(
            label: label,
            trailing: Keycaps(keys: AppShortcuts.keys(activator)),
          ),
      ],
    );
  }
}
