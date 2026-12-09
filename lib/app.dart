import 'package:flutter/material.dart';

import 'ui/core/theme/app_theme.dart';
import 'ui/editor/view_models/editor_view_model.dart';
import 'ui/library/view_models/library_view_model.dart';
import 'ui/settings/view_models/settings_view_model.dart';
import 'ui/shell/view_models/shell_view_model.dart';
import 'ui/shell/widgets/app_shell.dart';

const String appTitle = 'Markdown Studio';

class App extends StatelessWidget {
  const App({
    super.key,
    required this.shellViewModel,
    required this.libraryViewModel,
    required this.editorViewModel,
    required this.settingsViewModel,
  });

  final ShellViewModel shellViewModel;
  final LibraryViewModel libraryViewModel;
  final EditorViewModel editorViewModel;
  final SettingsViewModel settingsViewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settingsViewModel,
      builder: (BuildContext context, Widget? child) => MaterialApp(
        title: appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: settingsViewModel.themeMode,
        home: AppShell(
          shellViewModel: shellViewModel,
          libraryViewModel: libraryViewModel,
          editorViewModel: editorViewModel,
          settingsViewModel: settingsViewModel,
        ),
      ),
    );
  }
}
