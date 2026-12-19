# Markdown Studio For HarmonyOS

Desktop Markdown editor for HarmonyOS PC built with Flutter for HarmonyOS. Documents live in an in-app SQLite library: write in a monospace editor next to a live preview with autosave, search and pin documents, import `.md`/`.txt` files through the Open dialog, drag and drop or "Open with" from the Files app, export through the system Save dialog or copy as Markdown, and drive everything with keyboard shortcuts. The layout switches between side nav, rail and bottom bar as the window is resized, with light and dark themes. Part of the [Explore-In-HMOS sample catalog](https://github.com/Explore-In-HMOS/hmos-index).

## Project

| | |
|---|---|
| Platform | HarmonyOS PC, `deviceTypes: ["phone", "2in1"]` (`ohos/entry/src/main/module.json5`); README targets 2in1 only |
| Language | Dart `^3.11.5` with Flutter for HarmonyOS 3.41.9+ohos-1.0.2 (`pubspec.lock` needs Flutter `>=3.41.0`); ArkTS in `EntryAbility.ets` |
| HarmonyOS SDK | HarmonyOS 6.1.1 (API 24) per README; `ohos/build-profile.json5` is not in the repo |
| Packages | HarmonyOS ports from gitcode `CPF-Flutter` (git refs in `pubspec.yaml`): `sqflite`, `shared_preferences`, `file_picker_ohos`, `super_drag_and_drop`, `super_clipboard` (+ `super_native_extensions` override); `flutter_markdown_plus` from pub.dev |
| Kits (ArkTS side) | Core File Kit (`picker.DocumentViewPicker` save), Ability Kit (`setColorMode`, `onNewWant`) |
| Permissions | `ohos.permission.INTERNET`, `ohos.permission.READ_PASTEBOARD` (restricted, needs an ACL in the signing profile) |
| Bundle | `com.hmosdemos.pc_2in1.markdown_studio` |
| Window | Opens at 1100 x 720 (ability metadata), minimum 400 x 480 |

## Layout

| Path | Role |
|---|---|
| `lib/main.dart`, `lib/app.dart` | Builds services, repositories and view models; `MaterialApp` with themes |
| `lib/data/services/` | `database_service.dart` (`library.db`, `documents` table), `preferences_service.dart`, `platform_service.dart` (MethodChannel), file picker, file system, drop formats |
| `lib/data/repositories/` | Documents, settings, transfer (import, drops, Open with, export, copy) |
| `lib/domain/models/` | `Document`, `EditorTextSize` |
| `lib/ui/shell/`, `library/`, `editor/`, `settings/` | Pages, view models and widgets per feature |
| `lib/ui/core/shortcuts/` | Intents and every keyboard shortcut |
| `ohos/entry/src/main/ets/entryability/EntryAbility.ets` | `FlutterAbility`; channel `markdown_studio/platform`: `setColorMode`, `takeInitialUri`, `pickSaveUri`; sends `openWith` from `onNewWant` |
| `ohos/entry/src/main/module.json5` | Window size, Open with skill for `general.markdown` and `general.plain-text`, permissions |

## Platform constraints

- A file picked or received via Open with is only accessible while the app runs, so every file is imported into SQLite.
- The app cannot block window close: text is saved 0.8 s after the last key and when the window goes to the background; there is no Save button.
- Drops arrive as contents without a file name.

## Build and run

1. Install Flutter for HarmonyOS and DevEco Studio 6.1.1 (HarmonyOS SDK API 24), plus Rust with the `aarch64-unknown-linux-ohos` target.
2. `flutter pub get`
3. Build the drag-and-drop native part once with `cargokit/build_ohos.sh` inside the pub cache (exact command in the README, "Constraints and Restrictions").
4. `ohos/build-profile.json5` is not committed: create it (for example with `flutter create --platforms ohos .` from the Flutter for HarmonyOS SDK) and add signing in DevEco Studio; the pasteboard permission needs a manual profile with the ACL.
5. `flutter build hap`, or `flutter run` on a HarmonyOS PC.

## Conventions

- `ohos/entry/src/main/ets/plugins/GeneratedPluginRegistrant.ets`, `flutter_assets` and Flutter `.so` files are generated and ignored; do not commit them.
- Flutter apps keep the `flutter-` repo prefix even when they target PC; write "HarmonyOS PC".
- Write "HarmonyOS", never "HarmonyOS NEXT" or "Harmony OS". The first line of `README.md` is the catalog index note; keep it first.
- Never commit signing material (`*.p12`, `*.cer`, `*.p7b`, `*.csr`).
- License: MIT, `Copyright (c) <year> Explore-In-HMOS`.
