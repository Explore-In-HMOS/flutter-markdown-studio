import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/shortcuts/app_shortcuts.dart';
import '../../core/shortcuts/intents.dart';
import '../../core/widgets/feedback.dart';
import '../../editor/view_models/editor_view_model.dart';
import '../../editor/widgets/editor_page.dart';
import '../../library/view_models/library_view_model.dart';
import '../../library/widgets/library_page.dart';
import '../../settings/view_models/settings_view_model.dart';
import '../../settings/widgets/settings_page.dart';
import '../breakpoint.dart';
import '../view_models/shell_view_model.dart';
import 'bottom_nav.dart';
import 'rail_nav.dart';
import 'side_nav.dart';

/// Navigation by window width and the current page. Ctrl+1 and Ctrl+2 work
/// anywhere.
///
/// While a document is open the editor takes the library's place: Expanded
/// swaps the side nav for the rail to give the panes room, Compact hides the
/// bottom bar. Messages from the library and Settings show as a bar at the
/// bottom on any page, and files that arrive with Open with open in the editor.
class AppShell extends StatefulWidget {
  const AppShell({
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
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  ShellViewModel get shellViewModel => widget.shellViewModel;
  LibraryViewModel get libraryViewModel => widget.libraryViewModel;
  EditorViewModel get editorViewModel => widget.editorViewModel;
  SettingsViewModel get settingsViewModel => widget.settingsViewModel;

  late final StreamSubscription<String> _messages;
  late final StreamSubscription<int> _openRequests;
  late final StreamSubscription<String> _settingsMessages;

  @override
  void initState() {
    super.initState();
    _messages = libraryViewModel.messages.listen((String message) {
      if (mounted) showFeedback(context, message);
    });
    _openRequests = libraryViewModel.openRequests.listen(_open);
    _settingsMessages = settingsViewModel.messages.listen((String message) {
      if (mounted) showFeedback(context, message);
    });
  }

  @override
  void dispose() {
    _messages.cancel();
    _openRequests.cancel();
    _settingsMessages.cancel();
    super.dispose();
  }

  void _open(int id) {
    libraryViewModel.select(id);
    editorViewModel.open(id, preview: settingsViewModel.showPreview);
    shellViewModel.openDocument(id);
  }

  Future<void> _close() async {
    await editorViewModel.close();
    shellViewModel.closeDocument();
  }

  @override
  Widget build(BuildContext context) {
    final Breakpoint breakpoint = Breakpoint.of(context);
    return Shortcuts(
      shortcuts: AppShortcuts.shell,
      child: Actions(
        actions: <Type, Action<Intent>>{
          GoToPageIntent: CallbackAction<GoToPageIntent>(
            onInvoke: (GoToPageIntent intent) {
              if (shellViewModel.editing) editorViewModel.close();
              shellViewModel.select(intent.page);
              return null;
            },
          ),
        },
        // Something must hold focus for shortcuts to fire right after launch.
        child: Focus(
          autofocus: true,
          child: ListenableBuilder(
            listenable: shellViewModel,
            builder: (BuildContext context, _) {
              final bool editing = shellViewModel.editing;
              final int? openId = shellViewModel.openDocumentId;
              return Scaffold(
                body: SafeArea(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (breakpoint.hasSideNav && !editing)
                        SideNav(viewModel: shellViewModel)
                      else if (!breakpoint.isCompact)
                        RailNav(viewModel: shellViewModel),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: AppMotion.of(context, AppMotion.crossFade),
                          switchInCurve: AppMotion.standard,
                          switchOutCurve: AppMotion.standard,
                          child: KeyedSubtree(
                            key: ValueKey<Object>(editing ? openId! : shellViewModel.page),
                            child: switch (shellViewModel.page) {
                              AppPage.library when editing => ListenableBuilder(
                                listenable: settingsViewModel,
                                builder: (BuildContext context, _) => EditorPage(
                                  viewModel: editorViewModel,
                                  textSize: settingsViewModel.editorTextSize,
                                  onClose: _close,
                                  onCopy: () => libraryViewModel.copy(openId!),
                                  onExport: () => libraryViewModel.export(openId!),
                                ),
                              ),
                              AppPage.library => LibraryPage(
                                viewModel: libraryViewModel,
                                onOpen: _open,
                              ),
                              AppPage.settings => SettingsPage(viewModel: settingsViewModel),
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                bottomNavigationBar: breakpoint.isCompact && !editing
                    ? BottomNav(viewModel: shellViewModel)
                    : null,
              );
            },
          ),
        ),
      ),
    );
  }
}
