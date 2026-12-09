import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../theme/shell_colors.dart';
import '../theme/tokens.dart';

/// Remembers whether the last pointer was a mouse, so a text context menu can
/// pick its style.
///
/// On HarmonyOS the platform is `TargetPlatform.ohos`, which Flutter treats
/// like Android: a right-click opens the mobile toolbar above the selection,
/// even on a 2in1 PC.
class PointerKindTracker extends StatefulWidget {
  const PointerKindTracker({super.key, required this.builder});

  final Widget Function(BuildContext context, ValueGetter<bool> isMouse) builder;

  @override
  State<PointerKindTracker> createState() => _PointerKindTrackerState();
}

class _PointerKindTrackerState extends State<PointerKindTracker> {
  PointerDeviceKind _kind = PointerDeviceKind.mouse;

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (PointerDownEvent event) => _kind = event.kind,
      child: widget.builder(context, () => _kind == PointerDeviceKind.mouse),
    );
  }
}

/// A desktop context menu at the pointer with the shortcut of each item, or
/// the default toolbar for touch.
Widget buildTextContextMenu({
  required BuildContext context,
  required bool isMouse,
  required TextSelectionToolbarAnchors anchors,
  required List<ContextMenuButtonItem> items,
}) {
  if (!isMouse) {
    return AdaptiveTextSelectionToolbar.buttonItems(anchors: anchors, buttonItems: items);
  }
  final ShellColors c = ShellColors.of(context);
  final TextTheme text = Theme.of(context).textTheme;
  return DesktopTextSelectionToolbar(
    anchor: anchors.primaryAnchor,
    children: <Widget>[
      for (final ContextMenuButtonItem item in items)
        DesktopTextSelectionToolbarButton(
          onPressed: item.onPressed,
          child: SizedBox(
            width: Sizes.textMenuWidth,
            child: Row(
              children: <Widget>[
                Text(
                  AdaptiveTextSelectionToolbar.getButtonLabel(context, item),
                  style: text.bodyMedium!.copyWith(color: c.ink),
                ),
                const Spacer(),
                Text(_shortcuts[item.type] ?? '', style: text.labelMedium!.copyWith(color: c.ink3)),
              ],
            ),
          ),
        ),
    ],
  );
}

const Map<ContextMenuButtonType, String> _shortcuts = <ContextMenuButtonType, String>{
  ContextMenuButtonType.cut: 'Ctrl+X',
  ContextMenuButtonType.copy: 'Ctrl+C',
  ContextMenuButtonType.paste: 'Ctrl+V',
  ContextMenuButtonType.selectAll: 'Ctrl+A',
};
