import 'package:flutter/material.dart';

enum OwlMood { happy, excited, crying }

/// Maskot Burung Hantu Ubaca dengan ekspresi (happy, excited/semangat, crying/nangis).
class UbacaOwlMascot extends StatelessWidget {
  final double size;
  final OwlMood mood;
  const UbacaOwlMascot({
    super.key,
    this.size = 96,
    this.mood = OwlMood.excited,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _UbacaOwlPainter(mood),
      ),
    );
  }
}

class _UbacaOwlPainter extends CustomPainter {
  final OwlMood mood;
  _UbacaOwlPainter(this.mood);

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
    final cheek = Paint()..color = const Color(0xFFFF8A80);
    final tear = Paint()..color = const Color(0xFF4FC3F7);

    // Ear tufts
    final earTopY = mood == OwlMood.crying ? 13.0 : 8.0;
    canvas.drawPath(
      Path()
        ..moveTo(14, 22)
        ..lineTo(10, earTopY)
        ..lineTo(24, 16)
        ..close(),
      darkOrange,
    );
    canvas.drawPath(
      Path()
        ..moveTo(50, 22)
        ..lineTo(54, earTopY)
        ..lineTo(40, 16)
        ..close(),
      darkOrange,
    );

    // Wings (raised when excited, droopy when crying)
    if (mood == OwlMood.excited) {
      canvas.drawOval(const Rect.fromLTWH(4, 20, 14, 18), darkOrange);
      canvas.drawOval(const Rect.fromLTWH(46, 20, 14, 18), darkOrange);
    } else {
      canvas.drawOval(const Rect.fromLTWH(6, 33, 14, 20), darkOrange);
      canvas.drawOval(const Rect.fromLTWH(44, 33, 14, 20), darkOrange);
    }

    // Body
    canvas.drawOval(const Rect.fromLTWH(10, 12, 44, 46), mainOrange);

    // Belly
    canvas.drawOval(const Rect.fromLTWH(18, 34, 28, 23), cream);

    // Eye whites
    canvas.drawCircle(const Offset(23, 27), 8.0, white);
    canvas.drawCircle(const Offset(41, 27), 8.0, white);

    if (mood == OwlMood.excited) {
      // Happy curved eyes (^ ^)
      final eyeArc = Paint()
        ..color = const Color(0xFF2D3142)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(
        Path()
          ..moveTo(18.5, 28)
          ..quadraticBezierTo(23, 21.5, 27.5, 28),
        eyeArc,
      );
      canvas.drawPath(
        Path()
          ..moveTo(36.5, 28)
          ..quadraticBezierTo(41, 21.5, 45.5, 28),
        eyeArc,
      );
      // Rosy cheeks
      canvas.drawOval(const Rect.fromLTWH(13, 32, 6, 4), cheek);
      canvas.drawOval(const Rect.fromLTWH(45, 32, 6, 4), cheek);
    } else if (mood == OwlMood.crying) {
      // Sad pupils
      canvas.drawCircle(const Offset(23, 28.5), 3.8, pupil);
      canvas.drawCircle(const Offset(41, 28.5), 3.8, pupil);
      // Sad eyebrows
      final brow = Paint()
        ..color = const Color(0xFFE65100)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(16, 22), const Offset(27, 19), brow);
      canvas.drawLine(const Offset(48, 22), const Offset(37, 19), brow);
      // Teardrops
      canvas.drawOval(const Rect.fromLTWH(15.5, 34, 4.5, 7.5), tear);
      canvas.drawOval(const Rect.fromLTWH(44, 34, 4.5, 7.5), tear);
    } else {
      // Happy default eyes
      canvas.drawCircle(const Offset(24, 27), 4.0, pupil);
      canvas.drawCircle(const Offset(40, 27), 4.0, pupil);
      canvas.drawCircle(const Offset(25.5, 25.5), 1.5, white);
      canvas.drawCircle(const Offset(41.5, 25.5), 1.5, white);
      canvas.drawOval(const Rect.fromLTWH(13, 33, 5.5, 3.5), cheek);
      canvas.drawOval(const Rect.fromLTWH(45.5, 33, 5.5, 3.5), cheek);
    }

    // Beak
    canvas.drawPath(
      Path()
        ..moveTo(28, 32)
        ..lineTo(36, 32)
        ..lineTo(32, 39)
        ..close(),
      beak,
    );
  }

  @override
  bool shouldRepaint(covariant _UbacaOwlPainter oldDelegate) =>
      oldDelegate.mood != mood;
}
