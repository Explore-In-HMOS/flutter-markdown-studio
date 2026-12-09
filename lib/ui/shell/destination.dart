import 'package:flutter/material.dart';

import '../core/shortcuts/app_shortcuts.dart';
import 'view_models/shell_view_model.dart';

extension Destination on AppPage {
  String get label => switch (this) {
    AppPage.library => 'Library',
    AppPage.settings => 'Settings',
  };

  IconData get icon => switch (this) {
    AppPage.library => Icons.library_books_outlined,
    AppPage.settings => Icons.settings_outlined,
  };

  IconData get selectedIcon => switch (this) {
    AppPage.library => Icons.library_books,
    AppPage.settings => Icons.settings,
  };

  String get shortcutLabel => AppShortcuts.label(AppShortcuts.forPage(this));
}
