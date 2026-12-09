import 'package:flutter/material.dart';

import '../../../domain/models/document.dart';
import '../../core/motion.dart';
import '../../core/theme/shell_colors.dart';
import '../../core/theme/tokens.dart';

/// Asks before deleting. Cancel has focus, so Enter does not delete by accident.
class DeleteDialog extends StatelessWidget {
  const DeleteDialog({super.key, required this.document});

  final Document document;

  /// True when the user chose Delete.
  static Future<bool> show(BuildContext context, Document document) async =>
      await showDialog<bool>(
        context: context,
        animationStyle: AppMotion.dialogStyle(context),
        builder: (_) => DeleteDialog(document: document),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final ShellColors c = ShellColors.of(context);
    return AlertDialog(
      title: Text('Delete "${document.title}"?'),
      content: const SizedBox(width: Sizes.dialogWidth, child: Text("This can't be undone.")),
      actions: <Widget>[
        TextButton(
          autofocus: true,
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: c.danger, foregroundColor: Colors.white),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete'),
        ),
      ],
    );
  }
}
