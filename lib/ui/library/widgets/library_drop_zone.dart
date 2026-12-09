import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:super_drag_and_drop/super_drag_and_drop.dart';

import '../../core/motion.dart';
import '../../core/theme/shell_colors.dart';
import '../../core/theme/tokens.dart';

/// Makes the library card a drop target for `.md` and `.txt` files and text
/// from other apps. While something is dragged over it, the card shows a
/// brand tint, a dashed border and one line.
class LibraryDropZone extends StatefulWidget {
  const LibraryDropZone({
    super.key,
    required this.formats,
    required this.onDrop,
    required this.child,
  });

  final List<DataFormat<Object>> formats;
  final ValueChanged<List<DropItem>> onDrop;
  final Widget child;

  @override
  State<LibraryDropZone> createState() => _LibraryDropZoneState();
}

class _LibraryDropZoneState extends State<LibraryDropZone> {
  bool _over = false;

  void _setOver(bool over) {
    if (over != _over && mounted) setState(() => _over = over);
  }

  @override
  Widget build(BuildContext context) {
    final ShellColors c = ShellColors.of(context);
    return DropRegion(
      formats: widget.formats,
      hitTestBehavior: HitTestBehavior.opaque,
      onDropOver: (_) {
        _setOver(true);
        return DropOperation.copy;
      },
      onDropLeave: (_) => _setOver(false),
      onDropEnded: (_) => _setOver(false),
      onPerformDrop: (PerformDropEvent event) async {
        _setOver(false);
        widget.onDrop(event.session.items);
      },
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          widget.child,
          IgnorePointer(
            child: AnimatedOpacity(
              opacity: _over ? 1 : 0,
              duration: AppMotion.of(context, AppMotion.colorChange),
              curve: AppMotion.standard,
              child: CustomPaint(
                painter: _DashedBorderPainter(color: c.brand),
                child: ColoredBox(
                  color: c.brandTint,
                  child: Center(
                    child: Text(
                      'Drop .md or .txt files to import',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium!.copyWith(color: c.brand),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A 2 px dashed rounded rectangle just inside the card's edge.
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  final Color color;

  static const double _width = 2;
  static const double _dash = 8;
  static const double _gap = 6;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = (Offset.zero & size).deflate(_width / 2);
    final Path border = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(Sizes.cardRadius)));
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _width;
    for (final PathMetric metric in border.computeMetrics()) {
      for (double d = 0; d < metric.length; d += _dash + _gap) {
        canvas.drawPath(metric.extractPath(d, d + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) => old.color != color;
}
