import 'package:flutter/material.dart';

class FaceOverlay extends CustomPainter {
  final bool isValid;

  const FaceOverlay({required this.isValid});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.43);

    final ovalWidth = size.width * 0.68;

    final ovalHeight = size.height * 0.54;

    final rect = Rect.fromCenter(
      center: center,
      width: ovalWidth,
      height: ovalHeight,
    );

    final background = Paint()..color = Colors.black.withValues(alpha: 0.55);

    final outer = Path()..addRect(Offset.zero & size);

    final cutout = Path()..addOval(rect);

    final combined = Path.combine(PathOperation.difference, outer, cutout);

    canvas.drawPath(combined, background);

    final border = Paint()
      ..color = isValid ? Colors.green : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;

    canvas.drawOval(rect, border);
  }

  @override
  bool shouldRepaint(covariant FaceOverlay oldDelegate) {
    return oldDelegate.isValid != isValid;
  }
}
