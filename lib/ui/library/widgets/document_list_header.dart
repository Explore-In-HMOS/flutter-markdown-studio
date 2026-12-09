import 'package:flutter/material.dart';

import '../../core/theme/shell_colors.dart';
import '../../core/theme/tokens.dart';
import 'document_columns.dart';

class DocumentListHeader extends StatelessWidget {
  const DocumentListHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final TextStyle style = Theme.of(
      context,
    ).textTheme.labelMedium!.copyWith(color: ShellColors.of(context).ink2);
    return SizedBox(
      height: Sizes.controlHeight,
      child: Padding(
        padding: DocumentColumns.rowPadding,
        child: Row(
          children: <Widget>[
            const SizedBox(width: Sizes.iconTile + Sizes.gap12),
            Expanded(child: Text('Title', style: style)),
            SizedBox(
              width: DocumentColumns.updatedWidth,
              child: Text('Updated', style: style, textAlign: TextAlign.end),
            ),
          ],
        ),
      ),
    );
  }
}
