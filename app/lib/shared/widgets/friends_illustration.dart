import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Resolution-independent artwork, using only the product's palette.
class FriendsIllustration extends StatelessWidget {
  const FriendsIllustration({super.key, this.height = 240});
  final double height;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      child: CustomPaint(
        painter: _FriendsPainter(context.colors),
        size: Size.infinite,
      ),
    ),
  );
}

class _FriendsPainter extends CustomPainter {
  _FriendsPainter(this.c);
  final AppColors c;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    final scale = math.min(size.width / 340, size.height / 260);
    canvas.scale(scale);
    final blob = Path()
      ..moveTo(-152, 18)
      ..cubicTo(-166, -95, -87, -125, -8, -104)
      ..cubicTo(94, -136, 174, -65, 147, 22)
      ..cubicTo(137, 105, 83, 119, -3, 110)
      ..cubicTo(-116, 127, -161, 92, -152, 18);
    canvas.drawPath(blob, Paint()..color = c.accentSoft);
    canvas.drawOval(
      const Rect.fromLTWH(-129, 78, 256, 22),
      Paint()..color = c.accent.withValues(alpha: .12),
    );
    void person(
      double x,
      double y,
      double rotation,
      Color shirt,
      Color skin,
      bool longHair,
    ) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotation);
      final hair = Paint()..color = c.textPrimary;
      if (longHair) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-27, -76, 55, 75),
            const Radius.circular(28),
          ),
          hair,
        );
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-31, -4, 62, 73),
          const Radius.circular(25),
        ),
        Paint()..color = shirt,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-12, -24, 24, 31),
          const Radius.circular(8),
        ),
        Paint()..color = skin,
      );
      canvas.drawOval(
        const Rect.fromLTWH(-23, -69, 46, 54),
        Paint()..color = skin,
      );
      final hairTop = Path()
        ..moveTo(-24, -48)
        ..lineTo(-26, -64)
        ..quadraticBezierTo(-20, -86, 7, -78)
        ..quadraticBezierTo(33, -72, 24, -46)
        ..lineTo(15, -61)
        ..quadraticBezierTo(-11, -47, -18, -62)
        ..close();
      canvas.drawPath(hairTop, hair);
      canvas.drawCircle(const Offset(-8, -44), 1.8, hair);
      canvas.drawCircle(const Offset(9, -44), 1.8, hair);
      canvas.drawArc(
        const Rect.fromLTWH(-6, -38, 14, 9),
        0,
        math.pi,
        false,
        Paint()
          ..color = c.textPrimary
          ..strokeWidth = 1.8
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
      for (final dx in [-18.0, 9.0]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(dx, 54, 15, 39),
            const Radius.circular(7),
          ),
          hair,
        );
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-30, 87, 28, 11),
          const Radius.circular(5),
        ),
        Paint()..color = c.surface,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(9, 87, 28, 11),
          const Radius.circular(5),
        ),
        Paint()..color = c.surface,
      );
      canvas.restore();
    }

    person(-83, -3, -.15, c.primary, c.primarySoft, true);
    person(82, -5, .12, c.accent, c.primarySoft, false);
    person(0, -11, 0, c.surface, c.primarySoft, false);
    final armPaint = Paint()
      ..color = c.primary
      ..strokeWidth = 15
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(-108, 3)
        ..quadraticBezierTo(-123, 34, -75, 42),
      armPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-56, 5)
        ..quadraticBezierTo(-25, 25, -16, 1),
      armPaint,
    );
    armPaint.color = c.accent;
    canvas.drawPath(
      Path()
        ..moveTo(60, 3)
        ..quadraticBezierTo(31, 29, 19, 3),
      armPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(107, 0)
        ..quadraticBezierTo(133, 20, 107, 43),
      armPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-14, 20, 29, 41),
        const Radius.circular(6),
      ),
      Paint()..color = c.accent,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-10, 24, 21, 28),
        const Radius.circular(3),
      ),
      Paint()..color = c.accentSoft,
    );
    canvas.drawCircle(const Offset(130, -78), 24, Paint()..color = c.primary);
    final tick = Path()
      ..moveTo(120, -78)
      ..lineTo(127, -71)
      ..lineTo(140, -85);
    canvas.drawPath(
      tick,
      Paint()
        ..color = c.surface
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    void star(double x, double y, double r) {
      final p = Path()
        ..moveTo(x, y - r)
        ..quadraticBezierTo(x + 2, y - 2, x + r, y)
        ..quadraticBezierTo(x + 2, y + 2, x, y + r)
        ..quadraticBezierTo(x - 2, y + 2, x - r, y)
        ..quadraticBezierTo(x - 2, y - 2, x, y - r);
      canvas.drawPath(p, Paint()..color = c.accent);
    }

    star(-132, -73, 10);
    star(135, 48, 8);
    star(35, -108, 6);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FriendsPainter oldDelegate) => oldDelegate.c != c;
}
