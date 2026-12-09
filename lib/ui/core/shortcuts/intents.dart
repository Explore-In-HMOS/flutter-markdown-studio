import 'package:flutter/widgets.dart';

import '../../shell/view_models/shell_view_model.dart';

class GoToPageIntent extends Intent {
  const GoToPageIntent(this.page);
  final AppPage page;
}

class NewDocumentIntent extends Intent {
  const NewDocumentIntent();
}

class FocusSearchIntent extends Intent {
  const FocusSearchIntent();
}

class OpenDocumentIntent extends Intent {
  const OpenDocumentIntent();
}

class RenameDocumentIntent extends Intent {
  const RenameDocumentIntent();
}

class DuplicateDocumentIntent extends Intent {
  const DuplicateDocumentIntent();
}

class TogglePinIntent extends Intent {
  const TogglePinIntent();
}

class DeleteDocumentIntent extends Intent {
  const DeleteDocumentIntent();
}

class MoveSelectionIntent extends Intent {
  const MoveSelectionIntent(this.delta);
  final int delta;
}

class ShowDocumentMenuIntent extends Intent {
  const ShowDocumentMenuIntent();
}

enum MarkdownFormat { bold, italic, heading, list, code, link }

class FormatIntent extends Intent {
  const FormatIntent(this.format);
  final MarkdownFormat format;
}

class TogglePreviewIntent extends Intent {
  const TogglePreviewIntent();
}

class ImportIntent extends Intent {
  const ImportIntent();
}

class ExportIntent extends Intent {
  const ExportIntent();
}

class CopyMarkdownIntent extends Intent {
  const CopyMarkdownIntent();
}
