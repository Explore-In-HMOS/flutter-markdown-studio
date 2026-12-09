import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'keycap.dart';

class Keycaps extends StatelessWidget {
  const Keycaps({super.key, required this.keys, this.color, this.background});

  final List<String> keys;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < keys.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: Sizes.gap4),
          Keycap(label: keys[i], color: color, background: background),
        ],
      ],
    );
  }
}
