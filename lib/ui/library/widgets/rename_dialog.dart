import 'package:flutter/material.dart';

import '../../../domain/models/document.dart';
import '../../core/motion.dart';
import '../../core/theme/tokens.dart';
import '../view_models/library_view_model.dart';

/// The title field with Cancel and Rename. Enter renames, Esc cancels.
class RenameDialog extends StatefulWidget {
  const RenameDialog({super.key, required this.document});

  final Document document;

  /// The new title, or null when cancelled.
  static Future<String?> show(BuildContext context, Document document) => showDialog<String>(
    context: context,
    animationStyle: AppMotion.dialogStyle(context),
    builder: (_) => RenameDialog(document: document),
  );

  @override
  State<RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<RenameDialog> {
  late final TextEditingController _title = TextEditingController(text: widget.document.title)
    ..selection = TextSelection(baseOffset: 0, extentOffset: widget.document.title.length);
  final FocusNode _titleFocus = FocusNode();
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _titleFocus.dispose();
    super.dispose();
  }

  void _rename() {
    final String? error = LibraryViewModel.validateTitle(_title.text);
    if (error != null) {
      setState(() => _error = error);
      _titleFocus.requestFocus();
      return;
    }
    Navigator.pop(context, _title.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Rename'),
      content: SizedBox(
        width: Sizes.dialogWidth,
        child: TextField(
          controller: _title,
          focusNode: _titleFocus,
          autofocus: true,
          onSubmitted: (_) => _rename(),
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: InputDecoration(labelText: 'Title', errorText: _error),
        ),
      ),
      actions: <Widget>[
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _rename, child: const Text('Rename')),
      ],
    );
  }
}
