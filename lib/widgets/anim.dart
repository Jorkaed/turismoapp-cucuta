import 'package:flutter/material.dart';

/// Animación de entrada de pantalla del prototipo (fade + desplazamiento).
class ScreenIn extends StatelessWidget {
  const ScreenIn({super.key, required this.child, this.dx = 0, this.dy = 10, this.ms = 280});
  final Widget child;
  final double dx;
  final double dy;
  final int ms;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: ms),
        curve: const Cubic(0.2, 0, 0, 1),
        builder: (context, v, child) => Opacity(
          opacity: dx != 0 ? 0.4 + 0.6 * v : v,
          child: Transform.translate(offset: Offset(dx * (1 - v), dy * (1 - v)), child: child),
        ),
        child: child,
      );
}
