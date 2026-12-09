import 'package:flutter/material.dart';

/// A vertical scroll view with its own controller and an always-visible
/// scrollbar: on HarmonyOS Flutter adds no scrollbar by itself.
class PageScrollView extends StatefulWidget {
  const PageScrollView({super.key, required this.child});

  final Widget child;

  @override
  State<PageScrollView> createState() => _PageScrollViewState();
}

class _PageScrollViewState extends State<PageScrollView> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: _controller,
      thumbVisibility: true,
      child: SingleChildScrollView(controller: _controller, child: widget.child),
    );
  }
}
