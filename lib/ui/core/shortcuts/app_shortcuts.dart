import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../shell/view_models/shell_view_model.dart';
import 'intents.dart';

/// Every shortcut in one place. Logical keys with [SingleActivator] only:
/// on HarmonyOS `character` is null and physical keys can turn unknown.
/// No Meta shortcuts: its key up can be lost, and then Ctrl stops working.
abstract final class AppShortcuts {
  static const SingleActivator libraryPage = SingleActivator(
    LogicalKeyboardKey.digit1,
    control: true,
  );
  static const SingleActivator settingsPage = SingleActivator(
    LogicalKeyboardKey.digit2,
    control: true,
  );
  static const SingleActivator newDocument = SingleActivator(
    LogicalKeyboardKey.keyN,
    control: true,
  );
  static const SingleActivator search = SingleActivator(LogicalKeyboardKey.keyF, control: true);
  static const SingleActivator open = SingleActivator(LogicalKeyboardKey.enter);
  static const SingleActivator rename = SingleActivator(LogicalKeyboardKey.f2);
  static const SingleActivator duplicate = SingleActivator(LogicalKeyboardKey.keyD, control: true);
  static const SingleActivator pin = SingleActivator(
    LogicalKeyboardKey.keyP,
    control: true,
    shift: true,
  );
  static const SingleActivator delete = SingleActivator(LogicalKeyboardKey.delete);
  static const SingleActivator up = SingleActivator(LogicalKeyboardKey.arrowUp);
  static const SingleActivator down = SingleActivator(LogicalKeyboardKey.arrowDown);
  static const SingleActivator menu = SingleActivator(LogicalKeyboardKey.f10, shift: true);
  static const SingleActivator cancel = SingleActivator(LogicalKeyboardKey.escape);
  static const SingleActivator bold = SingleActivator(LogicalKeyboardKey.keyB, control: true);
  static const SingleActivator italic = SingleActivator(LogicalKeyboardKey.keyI, control: true);
  static const SingleActivator heading = SingleActivator(LogicalKeyboardKey.keyH, control: true);
  static const SingleActivator link = SingleActivator(LogicalKeyboardKey.keyK, control: true);
  static const SingleActivator importFiles = SingleActivator(
    LogicalKeyboardKey.keyO,
    control: true,
  );
  static const SingleActivator exportDocument = SingleActivator(
    LogicalKeyboardKey.keyE,
    control: true,
    shift: true,
  );
  static const SingleActivator copyMarkdown = SingleActivator(
    LogicalKeyboardKey.keyC,
    control: true,
    shift: true,
  );
  static const SingleActivator togglePreview = SingleActivator(
    LogicalKeyboardKey.keyP,
    control: true,
  );

  /// Active anywhere in the shell.
  static const Map<ShortcutActivator, Intent> shell = <ShortcutActivator, Intent>{
    libraryPage: GoToPageIntent(AppPage.library),
    settingsPage: GoToPageIntent(AppPage.settings),
  };

  static SingleActivator forPage(AppPage page) => switch (page) {
    AppPage.library => libraryPage,
    AppPage.settings => settingsPage,
  };

  /// The keys of [activator] as keycap labels, for example `['Ctrl', 'N']`.
  static List<String> keys(SingleActivator activator) => <String>[
    if (activator.control) 'Ctrl',
    if (activator.shift) 'Shift',
    if (activator.alt) 'Alt',
    _keyLabel(activator.trigger),
  ];

  /// The shortcut as text, for example `Ctrl+N`.
  static String label(SingleActivator activator) => keys(activator).join('+');

  static String _keyLabel(LogicalKeyboardKey key) => switch (key) {
    LogicalKeyboardKey.delete => 'Del',
    LogicalKeyboardKey.escape => 'Esc',
    LogicalKeyboardKey.arrowUp => '↑',
    LogicalKeyboardKey.arrowDown => '↓',
    _ => key.keyLabel,
  };
}
