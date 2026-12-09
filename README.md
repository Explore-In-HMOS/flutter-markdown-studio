> **Note:** To access all shared projects, get information about environment setup, and view other guides, please visit [Explore-In-HMOS Index](https://github.com/Explore-In-HMOS/hmos-index).

# Markdown Studio For HarmonyOS

Markdown Studio is a desktop Markdown editor for HarmonyOS PC, built with Flutter for HarmonyOS, the Flutter fork that adds HarmonyOS as a platform. Every document lives in a library inside the app: write in a monospace editor next to a live preview, and the text is saved as you type. Documents come in through the Open dialog, by dropping files or text, or with Open with from the Files app, and go out as `.md` files or as Markdown on the clipboard. The window switches between a side nav, a rail and a bottom bar as it is resized, with light and dark themes in the HarmonyOS look and a keyboard shortcut for every action.

On HarmonyOS, access to a file picked in the Open dialog or received with Open with ends when the app closes, so the app imports each file into SQLite instead of keeping a list of outside files. HarmonyOS does not let an app stop its window from closing, so there is no Save button and no unsaved-changes dialog: text is saved after a short pause and when the window goes to the background. Export uses the system Save dialog through a small ArkTS method, drops arrive as contents without a file name, and paste needs a restricted permission in the signing profile.

# Preview

<div>
  <img src="./screenshots/1.png" width="24%"/>
  <img src="./screenshots/2.png" width="24%"/>
  <img src="./screenshots/3.png" width="24%"/>
  <img src="./screenshots/4.png" width="24%"/>
</div>

# Use Cases

- Switch pages with the nav or with Ctrl+1 (Library) and Ctrl+2 (Settings).

- Press Ctrl+N or click New for a new document; it opens in the editor.

- Type in the editor. The preview on the right follows, the status line shows words and characters, and "Saved" appears 0.8 s after the last key and whenever the window is minimised or hidden.

- Press Ctrl+B (bold), Ctrl+I (italic), Ctrl+H (heading) or Ctrl+K (link), or use the toolbar for those and for list and code.

- Press Ctrl+P to show or hide the preview. In a wide window drag the divider between editor and preview, use Left and Right on it, or double-click it to reset; in a narrow window Ctrl+P switches between editor and preview.

- Drop text from another app onto the editor; it is inserted at the caret.

- Right-click a link in the preview for Copy link. Links are not opened.

- In the library, move with Up and Down and press Enter, double-click or tap to open a document. The Library button or Ctrl+1 goes back.

- Press Ctrl+F and type to search titles and text; Esc clears the search. Choose All or Pinned to filter.

- Right-click a document or press Shift+F10 for Open, Rename (F2), Duplicate (Ctrl+D), Pin to top or Unpin (Ctrl+Shift+P), Export… (Ctrl+Shift+E), Copy as Markdown (Ctrl+Shift+C) and Delete (Del, with a confirmation).

- Press Ctrl+O or click Import to pick one or more `.md` or `.txt` files in the Open dialog. Each becomes a library document.

- Drop `.md` or `.txt` files, or text, onto the library.

- In the Files app, open a `.md` or `.txt` file with Markdown Studio. It is imported and opens in the editor, whether the app was running or not.

- Press Ctrl+Shift+E to save the document as a `.md` file through the system Save dialog, or Ctrl+Shift+C to copy its Markdown.

- Under Settings choose the theme (System, Light, Dark), the editor text size (Small, Medium, Large) and whether the preview shows when a document opens. The choices are kept after a restart.

# Technology

## Stack

- Language: Dart 3.11.5, ArkTS
- Framework: Flutter for HarmonyOS 3.41.9+ohos-1.0.2, HarmonyOS SDK 6.1.1 (API 24)
- Packages (adapted for HarmonyOS, git dependencies with the TAG from each repo's README, see `pubspec.yaml`): `sqflite` 2.4.2, `shared_preferences` 2.5.4, `file_picker_ohos` 10.3.8, `super_drag_and_drop` and `super_clipboard` 0.9.1 with their native part `super_native_extensions` 0.9.1; `flutter_markdown_plus` 1.0.12 from pub.dev (pure Dart)
- Data: SQLite (`library.db`) for documents, `shared_preferences` for settings
- Tools: DevEco Studio 6.1.1, VS Code, Rust 1.99.1 with the `aarch64-unknown-linux-ohos` target (installed with rustup)

# Directory Structure

```
lib/
├── main.dart                               Builds services, repositories and view models; reads settings first
├── app.dart                                MaterialApp: themes, theme mode, title
├── domain/models/
│   ├── document.dart                       Id, text, created, updated, pinned; title and excerpt from the text
│   └── editor_text_size.dart               Small, Medium, Large
├── data/
│   ├── services/
│   │   ├── database_service.dart           Opens library.db and creates the documents table
│   │   ├── preferences_service.dart        shared_preferences
│   │   ├── platform_service.dart           MethodChannel to EntryAbility.ets
│   │   ├── file_picker_service.dart        Open dialog for .md and .txt
│   │   ├── file_system_service.dart        Reads and writes UTF-8 files
│   │   └── drop_service.dart               Formats and reading of dropped files and text
│   └── repositories/
│       ├── document_repository.dart        The library in SQLite; the one list both pages read
│       ├── settings_repository.dart        Theme, editor text size, preview on open
│       └── transfer_repository.dart        Import, drops, Open with, Export, Copy as Markdown
└── ui/
    ├── core/
    │   ├── motion.dart                     Durations and curves, reduced motion
    │   ├── format.dart                     Dates and counts
    │   ├── shortcuts/                      Intents and every shortcut
    │   ├── theme/                          Tokens, ShellColors, light and dark themes
    │   └── widgets/                        Snackbar, progress, cards, rows, keycaps, menus
    ├── shell/                              Breakpoints, side nav, rail, bottom bar, library ⇄ editor
    ├── library/                            Library page, rows, search, filter, menu, dialogs, drop zone
    ├── editor/                             Editor, preview, divider, toolbar, status line, autosave, Markdown edits
    └── settings/                           Theme, editor text, preview on open, shortcut list
pubspec.yaml                                Packages and dependency_overrides; version 1.0.0+1000000
ohos/
├── AppScope/app.json5                      bundleName (a new one needs a new signature)
└── entry/src/main/
    ├── module.json5                        "2in1"; opens at 1100 × 720, stops at 400 × 480; Open with skill for
    │                                       general.markdown and general.plain-text; READ_PASTEBOARD permission
    ├── ets/entryability/EntryAbility.ets   Channel: setColorMode, takeInitialUri (Open with at start),
    │                                       pickSaveUri (system Save dialog); onNewWant sends Open with while running
    └── resources/
        ├── base/element/string.json        EntryAbility_label, paste_reason
        └── base/media/                     Layered icon, 384 × 384 start window icon
```

# Constraints and Restrictions

- The drag-and-drop package's native part must be built once before the first build, with Rust and DevEco Studio's `cmake` on the `PATH`, because the build does not do it inside the pub cache:

  ```
  cd ~/.pub-cache/git/fluttertpc_super_native_extensions-<commit>/super_native_extensions/cargokit
  PUB_CACHE=/tmp/cargokit-pub \
  DEVECO_SDK_HOME=/Applications/DevEco-Studio.app/Contents/sdk \
  PATH=$HOME/.cargo/bin:/Applications/DevEco-Studio.app/Contents/sdk/default/openharmony/native/build-tools/cmake/bin:$PATH \
  ./build_ohos.sh
  ```

## Supported Devices

- HarmonyOS PC (2in1) devices

# License

**Markdown Studio For HarmonyOS** is distributed under the terms of the MIT License.
See the [LICENSE](./LICENSE) for more information.
