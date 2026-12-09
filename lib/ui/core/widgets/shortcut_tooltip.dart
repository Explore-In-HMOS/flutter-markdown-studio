import 'package:flutter/material.dart';

import '../shortcuts/app_shortcuts.dart';
import '../theme/tokens.dart';
import 'keycaps.dart';

/// A tooltip with the action's name and its shortcut as keycaps.
class ShortcutTooltip extends StatelessWidget {
  const ShortcutTooltip({
    super.key,
    required this.message,
    required this.shortcut,
    required this.child,
  });

  final String message;
  final SingleActivator shortcut;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Tooltip(
      richMessage: TextSpan(
        children: <InlineSpan>[
          TextSpan(text: message),
          const WidgetSpan(child: SizedBox(width: Sizes.gap8)),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            // Text.rich scales WidgetSpan children by the text scale once
            // more; the keycaps already scale their own text.
            child: MediaQuery.withNoTextScaling(
              child: Keycaps(
                keys: AppShortcuts.keys(shortcut),
                color: scheme.onInverseSurface,
                background: scheme.onInverseSurface.withValues(alpha: .16),
              ),
            ),
          ),
        ],
      ),
      child: child,
    );
  }
}
