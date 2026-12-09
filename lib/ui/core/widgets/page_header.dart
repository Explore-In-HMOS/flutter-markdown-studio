import 'package:flutter/material.dart';

import '../theme/shell_colors.dart';
import '../theme/tokens.dart';

class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.count, this.actions = const <Widget>[]});

  final String title;

  /// Shown after the title in ink3, for example the number of documents.
  final String? count;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Sizes.controlHeight + Sizes.gap16,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text.rich(
              TextSpan(
                text: title,
                children: <InlineSpan>[
                  if (count != null)
                    TextSpan(
                      text: '  $count',
                      style: TextStyle(color: ShellColors.of(context).ink3),
                    ),
                ],
              ),
              style: Theme.of(context).textTheme.headlineSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          for (final Widget action in actions) ...<Widget>[
            const SizedBox(width: Sizes.gap8),
            action,
          ],
        ],
      ),
    );
  }
}
