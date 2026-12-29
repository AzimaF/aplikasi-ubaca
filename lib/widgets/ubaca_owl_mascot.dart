import 'package:flutter/material.dart';

/// Maskot Burung Hantu Ubaca (vektor transparan tanpa kotak putih).
class UbacaOwlMascot extends StatelessWidget {
  final double size;
  const UbacaOwlMascot({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _UbacaOwlPainter(),
      ),
    );
  }
}

class _UbacaOwlPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64.0;
    canvas.scale(s, s);

    final darkOrange = Paint()..color = const Color(0xFFE65100);
    final mainOrange = Paint()..color = const Color(0xFFFF8C00);
    final cream = Paint()..color = const Color(0xFFFFE0B2);
    final white = Paint()..color = Colors.white;
    final pupil = Paint()..color = const Color(0xFF2D3142);
    final beak = Paint()..color = const Color(0xFFFFD54F);

    // Ear tufts
    canvas.drawPath(
      Path()
        ..moveTo(14, 22)
        ..lineTo(10, 8)
        ..lineTo(24, 16)
        ..close(),
      darkOrange,
    );
    canvas.drawPath(
      Path()
        ..moveTo(50, 22)
        ..lineTo(54, 8)
        ..lineTo(40, 16)
        ..close(),
      darkOrange,
    );

    // Wings
    canvas.drawOval(const Rect.fromLTWH(6, 31, 14, 20), darkOrange);
    canvas.drawOval(const Rect.fromLTWH(44, 31, 14, 20), darkOrange);

    // Body
    canvas.drawOval(const Rect.fromLTWH(10, 12, 44, 46), mainOrange);

    // Belly
    canvas.drawOval(const Rect.fromLTWH(18, 34, 28, 23), cream);

    // Eyes
    canvas.drawCircle(const Offset(23, 26), 8.2, white);
    canvas.drawCircle(const Offset(41, 26), 8.2, white);
    canvas.drawCircle(const Offset(24, 26), 4.0, pupil);
    canvas.drawCircle(const Offset(40, 26), 4.0, pupil);
    canvas.drawCircle(const Offset(25.5, 24.5), 1.5, white);
    canvas.drawCircle(const Offset(41.5, 24.5), 1.5, white);

    // Beak
    canvas.drawPath(
      Path()
        ..moveTo(28, 31)
        ..lineTo(36, 31)
        ..lineTo(32, 38)
        ..close(),
      beak,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
