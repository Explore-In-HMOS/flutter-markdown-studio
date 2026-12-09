import 'package:flutter/material.dart';

import '../theme/shell_colors.dart';
import '../theme/tokens.dart';
import 'focus_ring.dart';

/// A segmented control: grey track, the selected segment a raised thumb.
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
  });

  /// Values and their labels, in display order.
  final Map<T, String> segments;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final ShellColors c = ShellColors.of(context);
    final BorderRadius thumbRadius = BorderRadius.circular(Sizes.controlHeight / 2 - 3);
    return Container(
      height: Sizes.controlHeight,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.fill,
        borderRadius: BorderRadius.circular(Sizes.controlHeight / 2),
      ),
      child: FocusTraversalGroup(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final MapEntry<T, String> e in segments.entries)
              Flexible(
                child: Semantics(
                  selected: e.key == value,
                  inMutuallyExclusiveGroup: true,
                  child: FocusRing(
                    borderRadius: thumbRadius,
                    child: Material(
                      color: e.key == value ? c.thumb : Colors.transparent,
                      borderRadius: thumbRadius,
                      child: InkWell(
                        borderRadius: thumbRadius,
                        focusColor: Colors.transparent,
                        mouseCursor: SystemMouseCursors.click,
                        onTap: () => onChanged(e.key),
                        child: Container(
                          alignment: Alignment.center,
                          constraints: const BoxConstraints(minWidth: 72),
                          padding: const EdgeInsets.symmetric(horizontal: Sizes.gap12),
                          child: Text(
                            e.value,
                            maxLines: 1,
                            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                              fontWeight: e.key == value ? FontWeight.w500 : FontWeight.w400,
                              color: e.key == value ? c.ink : c.ink2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
