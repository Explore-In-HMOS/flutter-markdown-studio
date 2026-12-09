import 'dart:async';

import 'package:flutter/material.dart';

import '../../../data/repositories/settings_repository.dart';
import '../../../data/services/platform_service.dart';
import '../../../domain/models/editor_text_size.dart';

/// Theme, editor text size and whether the preview shows when a document
/// opens. Saved with every change and read once at start.
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({
    required PlatformService platformService,
    required SettingsRepository settingsRepository,
    required Settings initial,
  }) : _platform = platformService,
       _repository = settingsRepository,
       _themeMode = initial.themeMode,
       _editorTextSize = initial.editorTextSize,
       _showPreview = initial.showPreview;

  final PlatformService _platform;
  final SettingsRepository _repository;
  final StreamController<String> _messages = StreamController<String>.broadcast();

  /// The window size HarmonyOS opens the app at and its minimum. Mirrors
  /// `ohos.ability.window.width/height` and `minWindowWidth/Height` in
  /// `ohos/entry/src/main/module.json5`; change both together.
  static const Size openSize = Size(1100, 720);
  static const Size minimumSize = Size(400, 480);

  /// Save failures, shown as a bar at the bottom.
  Stream<String> get messages => _messages.stream;

  ThemeMode _themeMode;
  ThemeMode get themeMode => _themeMode;

  EditorTextSize _editorTextSize;
  EditorTextSize get editorTextSize => _editorTextSize;

  bool _showPreview;
  bool get showPreview => _showPreview;

  /// Applies the saved theme to the title bar. Call once at start.
  Future<void> start() async {
    if (_themeMode != ThemeMode.system) await _platform.setColorMode(_themeMode);
  }

  /// Switches the theme and tells HarmonyOS, so the title bar follows.
  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
    await _platform.setColorMode(mode);
    await _save(() => _repository.setThemeMode(mode));
  }

  Future<void> setEditorTextSize(EditorTextSize size) async {
    if (size == _editorTextSize) return;
    _editorTextSize = size;
    notifyListeners();
    await _save(() => _repository.setEditorTextSize(size));
  }

  Future<void> setShowPreview(bool show) async {
    if (show == _showPreview) return;
    _showPreview = show;
    notifyListeners();
    await _save(() => _repository.setShowPreview(show));
  }

  Future<void> _save(Future<void> Function() write) async {
    try {
      await write();
    } on SettingsException catch (error) {
      _messages.add(error.message);
    }
  }

  @override
  void dispose() {
    _messages.close();
    super.dispose();
  }
}
