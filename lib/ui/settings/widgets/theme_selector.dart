import 'package:flutter/material.dart';

import '../../core/widgets/segmented_control.dart';

class ThemeSelector extends StatelessWidget {
  const ThemeSelector({super.key, required this.value, required this.onChanged});

  final ThemeMode value;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) => SegmentedControl<ThemeMode>(
    segments: const <ThemeMode, String>{
      ThemeMode.system: 'System',
      ThemeMode.light: 'Light',
      ThemeMode.dark: 'Dark',
    },
    value: value,
    onChanged: onChanged,
  );
}
