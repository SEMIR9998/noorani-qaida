import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Subtle eight-pointed-star lattice used as a decorative background.
class IslamicPatternPainter extends CustomPainter {
  final Color color;
  final double cell;
  IslamicPatternPainter({required this.color, this.cell = 56});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final r = cell * 0.36;
    for (double y = 0; y <= size.height + cell; y += cell) {
      for (double x = 0; x <= size.width + cell; x += cell) {
        _star(canvas, Offset(x, y), r, paint);
        canvas.drawCircle(Offset(x + cell / 2, y + cell / 2), 2, paint);
      }
    }
  }

  void _star(Canvas canvas, Offset c, double r, Paint paint) {
    for (final rot in [0.0, math.pi / 4]) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final a = rot + i * math.pi / 2;
        final pt = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
        i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant IslamicPatternPainter old) =>
      old.color != color || old.cell != cell;
}

class PatternBackground extends StatelessWidget {
  final Widget child;
  final Color color;
  final Color patternColor;
  final BorderRadius? radius;
  final EdgeInsets padding;

  const PatternBackground({
    super.key,
    required this.child,
    required this.color,
    required this.patternColor,
    this.radius,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: radius ?? BorderRadius.zero,
      child: Stack(
        children: [
          Positioned.fill(child: ColoredBox(color: color)),
          Positioned.fill(
            child: CustomPaint(painter: IslamicPatternPainter(color: patternColor)),
          ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}
