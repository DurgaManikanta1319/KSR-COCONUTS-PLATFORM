import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A compact, vector-painted coconut-loaded farm delivery truck with
/// rotating wheels that travels along the splash loading bar.
class AnimatedHarvestTruck extends StatelessWidget {
  final double wheelAngle;
  final double width;
  final double height;

  const AnimatedHarvestTruck({
    super.key,
    required this.wheelAngle,
    this.width = 44,
    this.height = 24,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _HarvestTruckPainter(wheelAngle: wheelAngle),
      ),
    );
  }
}

class _HarvestTruckPainter extends CustomPainter {
  final double wheelAngle;

  const _HarvestTruckPainter({required this.wheelAngle});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Fresh green coconuts stacked in the open truck bed
    final coconutFill = Paint()..color = const Color(0xFF42B877);
    final coconutHighlight = Paint()..color = const Color(0xFFA7F45D);
    final coconutOutline = Paint()
      ..color = const Color(0xFF143D2B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    final coconuts = [
      Offset(w * 0.16, h * 0.34),
      Offset(w * 0.31, h * 0.32),
      Offset(w * 0.45, h * 0.35),
      Offset(w * 0.24, h * 0.20),
      Offset(w * 0.38, h * 0.22),
    ];

    for (final center in coconuts) {
      final r = w * 0.085;
      canvas.drawCircle(center, r, coconutFill);
      canvas.drawCircle(
        Offset(center.dx - r * 0.25, center.dy - r * 0.25),
        r * 0.3,
        coconutHighlight,
      );
      canvas.drawCircle(center, r, coconutOutline);
    }

    // Wooden / natural coconut-brown cargo bed
    final bedRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.05, h * 0.34, w * 0.50, h * 0.36),
      topLeft: const Radius.circular(2.5),
      bottomLeft: const Radius.circular(3),
    );
    canvas.drawRRect(bedRect, Paint()..color = const Color(0xFF6D4C2F));
    canvas.drawRRect(
      bedRect,
      Paint()
        ..color = const Color(0xFFE5C49F).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    // Dark coconut-green cab
    final cabPath = Path()
      ..moveTo(w * 0.56, h * 0.70)
      ..lineTo(w * 0.56, h * 0.24)
      ..quadraticBezierTo(w * 0.56, h * 0.18, w * 0.62, h * 0.18)
      ..lineTo(w * 0.78, h * 0.18)
      ..quadraticBezierTo(w * 0.84, h * 0.18, w * 0.88, h * 0.32)
      ..lineTo(w * 0.94, h * 0.44)
      ..quadraticBezierTo(w * 0.96, h * 0.47, w * 0.96, h * 0.52)
      ..lineTo(w * 0.96, h * 0.68)
      ..quadraticBezierTo(w * 0.96, h * 0.70, w * 0.92, h * 0.70)
      ..close();

    canvas.drawPath(cabPath, Paint()..color = const Color(0xFF143D2B));

    // Cab window
    final windowPath = Path()
      ..moveTo(w * 0.62, h * 0.25)
      ..lineTo(w * 0.76, h * 0.25)
      ..lineTo(w * 0.84, h * 0.42)
      ..lineTo(w * 0.62, h * 0.42)
      ..close();
    canvas.drawPath(windowPath, Paint()..color = const Color(0xFFEAF7EE));

    // Warm cream headlight
    canvas.drawCircle(
      Offset(w * 0.94, h * 0.57),
      w * 0.028,
      Paint()..color = const Color(0xFFFFF3C4),
    );

    // Chassis bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.04, h * 0.67, w * 0.92, h * 0.08),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF0E291D),
    );

    // Rotating front & rear wheels
    _drawWheel(canvas, Offset(w * 0.24, h * 0.78), w * 0.105);
    _drawWheel(canvas, Offset(w * 0.77, h * 0.78), w * 0.105);
  }

  void _drawWheel(Canvas canvas, Offset center, double radius) {
    // Tire
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFF1D241F));
    // Rim
    canvas.drawCircle(
      center,
      radius * 0.55,
      Paint()..color = const Color(0xFFFAF7F2),
    );
    // Rotating spokes
    final spokePaint = Paint()
      ..color = const Color(0xFF143D2B)
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 3; i++) {
      final angle = wheelAngle + (i * math.pi / 3);
      final dx = math.cos(angle) * radius * 0.46;
      final dy = math.sin(angle) * radius * 0.46;
      canvas.drawLine(
        Offset(center.dx - dx, center.dy - dy),
        Offset(center.dx + dx, center.dy + dy),
        spokePaint,
      );
    }
  }

  @override
  bool shouldRepaint(_HarvestTruckPainter oldDelegate) =>
      oldDelegate.wheelAngle != wheelAngle;
}
