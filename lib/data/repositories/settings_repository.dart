import 'dart:developer';

import 'package:flutter/material.dart';

import '../../domain/models/editor_text_size.dart';
import '../services/preferences_service.dart';

/// The saved settings, read once at start.
class Settings {
  const Settings({
    this.themeMode = ThemeMode.system,
    this.editorTextSize = EditorTextSize.medium,
    this.showPreview = true,
  });

  final ThemeMode themeMode;
  final EditorTextSize editorTextSize;
  final bool showPreview;
}

/// A setting that could not be saved, with a message that can be shown as is.
class SettingsException implements Exception {
  const SettingsException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Settings in `shared_preferences`. A failed read falls back to the
/// defaults; a failed write becomes a [SettingsException].
class SettingsRepository {
  SettingsRepository({required PreferencesService preferences}) : _preferences = preferences;

  final PreferencesService _preferences;

  static const String _themeModeKey = 'theme_mode';
  static const String _editorTextSizeKey = 'editor_text_size';
  static const String _showPreviewKey = 'show_preview';

  Future<Settings> load() async {
    try {
      return Settings(
        themeMode:
            ThemeMode.values.asNameMap()[await _preferences.getString(_themeModeKey)] ??
            ThemeMode.system,
        editorTextSize:
            EditorTextSize.values.asNameMap()[await _preferences.getString(_editorTextSizeKey)] ??
            EditorTextSize.medium,
        showPreview: await _preferences.getBool(_showPreviewKey) ?? true,
      );
    } on Exception catch (error, stack) {
      log('Settings could not be read', error: error, stackTrace: stack);
      return const Settings();
    }
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _guard(() => _preferences.setString(_themeModeKey, mode.name));

  Future<void> setEditorTextSize(EditorTextSize size) =>
      _guard(() => _preferences.setString(_editorTextSizeKey, size.name));

  Future<void> setShowPreview(bool show) =>
      _guard(() => _preferences.setBool(_showPreviewKey, show));

  Future<void> _guard(Future<void> Function() write) async {
    try {
      await write();
    } on Exception catch (error, stack) {
      log('Setting could not be saved', error: error, stackTrace: stack);
      throw const SettingsException("The setting couldn't be saved.");
    }
  }
}
