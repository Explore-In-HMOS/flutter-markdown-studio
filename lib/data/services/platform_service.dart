import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The MethodChannel to the ArkTS side (`EntryAbility.ets`).
class PlatformService {
  PlatformService() {
    _channel.setMethodCallHandler(_handle);
  }

  final MethodChannel _channel = const MethodChannel('markdown_studio/platform');

  final StreamController<String> _openWith = StreamController<String>.broadcast();

  /// `file://` URIs sent with Open with while the app is running.
  Stream<String> get openWithUris => _openWith.stream;

  /// Sets the app's colour mode in HarmonyOS, so the title bar follows.
  /// [ThemeMode.system] clears it.
  Future<void> setColorMode(ThemeMode mode) =>
      _channel.invokeMethod<void>('setColorMode', mode.name);

  /// The URI the app was started with by Open with, once.
  Future<String?> takeInitialUri() => _channel.invokeMethod<String>('takeInitialUri');

  /// Shows the system Save as dialog suggesting [fileName]; returns the
  /// chosen `file://` URI or null when cancelled.
  Future<String?> pickSaveUri(String fileName) =>
      _channel.invokeMethod<String>('pickSaveUri', fileName);

  Future<void> _handle(MethodCall call) async {
    if (call.method == 'openWith') _openWith.add(call.arguments as String);
  }
}
