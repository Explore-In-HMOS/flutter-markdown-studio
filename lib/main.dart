import 'dart:async';

import 'package:flutter/material.dart';

import 'app.dart';
import 'data/repositories/document_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/transfer_repository.dart';
import 'data/services/database_service.dart';
import 'data/services/drop_service.dart';
import 'data/services/file_picker_service.dart';
import 'data/services/file_system_service.dart';
import 'data/services/platform_service.dart';
import 'data/services/preferences_service.dart';
import 'ui/editor/view_models/editor_view_model.dart';
import 'ui/library/view_models/library_view_model.dart';
import 'ui/settings/view_models/settings_view_model.dart';
import 'ui/shell/view_models/shell_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final PlatformService platformService = PlatformService();
  final DocumentRepository documentRepository = DocumentRepository(database: DatabaseService());

  final TransferRepository transferRepository = TransferRepository(
    filePicker: FilePickerService(),
    fileSystem: const FileSystemService(),
    platform: platformService,
    drops: const DropService(),
  );
  final SettingsRepository settingsRepository = SettingsRepository(
    preferences: PreferencesService(),
  );
  // Read before the first frame so a saved dark theme doesn't flash light.
  final SettingsViewModel settingsViewModel = SettingsViewModel(
    platformService: platformService,
    settingsRepository: settingsRepository,
    initial: await settingsRepository.load(),
  );
  unawaited(settingsViewModel.start());

  final LibraryViewModel libraryViewModel = LibraryViewModel(
    documentRepository: documentRepository,
    transferRepository: transferRepository,
  );
  unawaited(libraryViewModel.start());

  runApp(
    App(
      shellViewModel: ShellViewModel(),
      libraryViewModel: libraryViewModel,
      editorViewModel: EditorViewModel(
        documentRepository: documentRepository,
        transferRepository: transferRepository,
      ),
      settingsViewModel: settingsViewModel,
    ),
  );
}
