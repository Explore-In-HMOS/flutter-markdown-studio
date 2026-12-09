import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// A thin progress bar that appears only after 300 ms, so quick loads do not
/// flash.
class DelayedProgress extends StatefulWidget {
  const DelayedProgress({super.key});

  @override
  State<DelayedProgress> createState() => _DelayedProgressState();
}

class _DelayedProgressState extends State<DelayedProgress> {
  static const Duration _delay = Duration(milliseconds: 300);

  late final Timer _timer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_delay, () => setState(() => _visible = true));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _visible
      ? const LinearProgressIndicator(minHeight: Sizes.progressHeight)
      : const SizedBox(height: Sizes.progressHeight);
}
