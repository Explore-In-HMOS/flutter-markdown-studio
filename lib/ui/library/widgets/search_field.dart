import 'package:flutter/material.dart';

import '../../core/shortcuts/app_shortcuts.dart';
import '../../core/theme/shell_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/keycaps.dart';

/// The search capsule. Shows Ctrl+F while empty; Esc clears it.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
    required this.width,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final ShellColors c = ShellColors.of(context);
    final OutlineInputBorder capsule = OutlineInputBorder(
      borderRadius: BorderRadius.circular(Sizes.controlHeight / 2),
      borderSide: BorderSide.none,
    );
    return SizedBox(
      width: width,
      height: Sizes.controlHeight,
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{AppShortcuts.cancel: onClear},
        child: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (BuildContext context, TextEditingValue value, _) => TextField(
            controller: controller,
            focusNode: focusNode,
            onChanged: onChanged,
            textAlignVertical: TextAlignVertical.center,
            style: Theme.of(context).textTheme.bodyMedium,
            decoration: InputDecoration(
              hintText: 'Search',
              hintStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(color: c.ink3),
              contentPadding: EdgeInsets.zero,
              border: capsule,
              enabledBorder: capsule,
              focusedBorder: capsule.copyWith(
                borderSide: BorderSide(color: c.brand, width: Sizes.focusRingWidth),
              ),
              prefixIcon: Icon(Icons.search, color: c.ink2, size: Sizes.icon),
              suffixIcon: value.text.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(right: Sizes.gap8),
                      child: Keycaps(keys: AppShortcuts.keys(AppShortcuts.search)),
                    )
                  : IconButton(
                      tooltip: 'Clear',
                      onPressed: onClear,
                      icon: Icon(Icons.close, color: c.ink2, size: Sizes.icon - 2),
                      style: IconButton.styleFrom(
                        fixedSize: const Size(32, 32),
                        minimumSize: const Size(32, 32),
                      ),
                    ),
              suffixIconConstraints: const BoxConstraints(minHeight: Sizes.controlHeight),
            ),
          ),
        ),
      ),
    );
  }
}
