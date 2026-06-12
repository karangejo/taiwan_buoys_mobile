import 'dart:math';
import 'package:flutter/material.dart';

// Converts a 16-point compass string to degrees (0 = N, clockwise).
// Returns null for unknown / missing values.
double? compassToDegrees(String? compass) {
  if (compass == null || compass.isEmpty) return null;
  const map = {
    'N': 0.0, 'NNE': 22.5, 'NE': 45.0, 'ENE': 67.5,
    'E': 90.0, 'ESE': 112.5, 'SE': 135.0, 'SSE': 157.5,
    'S': 180.0, 'SSW': 202.5, 'SW': 225.0, 'WSW': 247.5,
    'W': 270.0, 'WNW': 292.5, 'NW': 315.0, 'NNW': 337.5,
  };
  return map[compass.toUpperCase()];
}

/// Draws small directional arrow triangles over a bar/line chart.
///
/// Arrows point in the direction the wind/wave is TRAVELLING (away from the
/// compass source reported by the API).  So a "N" (north) reading — wind
/// blowing FROM north — yields a downward-pointing arrow.
///
/// [leftReserved] / [rightReserved] / [bottomReserved] must match the
/// fl_chart title reserved sizes so arrows land on bar centres.
class DirectionArrowPainter extends CustomPainter {
  final List<String?> directions;
  final int xInterval;
  final double leftReserved;
  final double rightReserved;
  final double bottomReserved;
  final Color color;

  const DirectionArrowPainter({
    required this.directions,
    required this.xInterval,
    required this.leftReserved,
    required this.rightReserved,
    required this.bottomReserved,
    required this.color,
  });

  static const double _arrowSize = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    final n = directions.length;
    if (n == 0) return;

    final plotWidth = size.width - leftReserved - rightReserved;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Fixed y just inside the top edge so arrows don't clip.
    const arrowY = _arrowSize + 2.0;

    for (var i = 0; i < n; i += xInterval) {
      final deg = compassToDegrees(directions[i]);
      if (deg == null) continue;

      // Bar centre x under BarChartAlignment.spaceEvenly.
      final x = leftReserved + (i + 0.5) * plotWidth / n;
      _drawArrow(canvas, Offset(x, arrowY), deg, paint);
    }
  }

  // Draws a filled triangle pointing in the travel direction of the wind/wave.
  void _drawArrow(Canvas canvas, Offset centre, double angleDeg, Paint paint) {
    final rad = angleDeg * pi / 180;

    // Travel direction vector in Flutter canvas coords (y increases downward):
    //   dir = (−sin θ, cos θ)  →  N(0°)=(0,+1) = south/down ✓
    final dx = -sin(rad);
    final dy = cos(rad);
    final dir = Offset(dx, dy);
    final perp = Offset(dy, -dx); // 90° rotation of dir

    final tip = centre + dir * _arrowSize;
    final base = centre - dir * (_arrowSize * 0.4);
    final base1 = base + perp * (_arrowSize * 0.55);
    final base2 = base - perp * (_arrowSize * 0.55);

    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(base1.dx, base1.dy)
        ..lineTo(base2.dx, base2.dy)
        ..close(),
      paint,
    );
  }

  @override
  bool shouldRepaint(DirectionArrowPainter old) =>
      old.directions != directions ||
      old.xInterval != xInterval ||
      old.color != color;
}
