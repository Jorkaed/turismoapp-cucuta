import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// Logotipo de TurismoApp: pin dorado con un pórtico patrimonial (frontón y
/// columnas) y una ruta punteada a pie que llega hasta él.
/// Fuente vectorial: docs/logo/turismoapp_logo.svg (retícula 64 × 64).
class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.size = 56});
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'TurismoApp',
        child: CustomPaint(size: Size.square(size), painter: _LogoPainter()),
      );
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 64, 64), const Radius.circular(18)),
      Paint()..color = AppColors.brick,
    );
    canvas.translate(2, -1);

    // Ruta a pie: punto de partida y pasos hacia el pin.
    final white = Paint()..color = Colors.white;
    canvas.drawCircle(const Offset(14.5, 53.2), 2.9, white);
    for (final p in const [Offset(20.6, 54.6), Offset(26.2, 54.3), Offset(31.3, 52.7)]) {
      canvas.drawCircle(p, 1.6, white);
    }

    // Pin de ubicación.
    final pin = Path()
      ..moveTo(35, 50)
      ..cubicTo(35, 50, 21, 36.5, 21, 24)
      ..arcToPoint(const Offset(49, 24), radius: const Radius.circular(14))
      ..cubicTo(49, 36.5, 35, 50, 35, 50)
      ..close();
    canvas.drawPath(pin, Paint()..color = AppColors.gold);

    // Pórtico patrimonial: frontón, cornisa, tres columnas y basamento.
    final wine = Paint()..color = AppColors.wine;
    canvas.drawPath(
      Path()
        ..moveTo(26, 22.6)
        ..lineTo(35, 16)
        ..lineTo(44, 22.6)
        ..close(),
      wine,
    );
    canvas.drawRect(const Rect.fromLTRB(26.6, 23.6, 43.4, 25.4), wine);
    for (final x in const [28.3, 33.7, 39.1]) {
      canvas.drawRect(Rect.fromLTRB(x, 26.3, x + 2.6, 32), wine);
    }
    canvas.drawRect(const Rect.fromLTRB(26, 32.9, 44, 35), wine);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
