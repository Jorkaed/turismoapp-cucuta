import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../data/models.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../theme/colors.dart';
import '../widgets/ui.dart';

/// Pantalla de transición mientras el motor arma la ruta.
class GeneratingScreen extends StatefulWidget {
  const GeneratingScreen({super.key});

  @override
  State<GeneratingScreen> createState() => _GeneratingScreenState();
}

class _GeneratingScreenState extends State<GeneratingScreen> with TickerProviderStateMixin {
  static const totalMs = 3200;
  int phase = 0;
  final _timers = <Timer>[];
  late final AnimationController _loop =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat();
  late final AnimationController _bounce =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();
  late final AnimationController _draw =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..forward();
  late final AnimationController _progress =
      AnimationController(vsync: this, duration: const Duration(milliseconds: totalMs))..forward();

  @override
  void initState() {
    super.initState();
    _timers.addAll([
      Timer(const Duration(milliseconds: 900), () => setState(() => phase = 1)),
      Timer(const Duration(milliseconds: 1800), () => setState(() => phase = 2)),
      Timer(const Duration(milliseconds: 2600), () => setState(() => phase = 3)),
      Timer(const Duration(milliseconds: totalMs), () => context.app.onGenerated()),
    ]);
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    _loop.dispose();
    _bounce.dispose();
    _draw.dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final t = app.t;
    final p = app.profile;
    final pad = MediaQuery.paddingOf(context);
    final steps = [
      t.genInterests(t.tagList(p.interests)),
      t.genFitting(t.duration[p.duration]!.toLowerCase(), t.pace[p.pace]!.toLowerCase()),
      t.genOrdering(p.start == StartPoint.parque ? t.start[StartPoint.parque]! : t.genYourLocation),
    ];

    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.36),
          radius: 1.0,
          colors: [AppColors.brick, AppColors.wine, Color(0xFF4F191C)],
          stops: [0, 0.62, 1],
        ),
      ),
      padding: EdgeInsets.fromLTRB(32, pad.top, 32, pad.bottom + 24),
      child: Column(children: [
        const SizedBox(height: 96),
        SizedBox(
          width: 220,
          height: 220,
          child: AnimatedBuilder(
            animation: Listenable.merge([_loop, _bounce, _draw]),
            builder: (context, _) {
              Widget ring(double offset, Color color) {
                final v = (_loop.value + offset) % 1.0;
                return Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Opacity(
                      opacity: 0.55 * (1 - v),
                      child: Transform.scale(
                        scale: 0.6 + v,
                        child: DecoratedBox(
                          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color)),
                        ),
                      ),
                    ),
                  ),
                );
              }

              final bounce = math.sin(_bounce.value * math.pi);
              return Stack(clipBehavior: Clip.none, children: [
                ring(0, Colors.white.withValues(alpha: 0.25)),
                ring(0.5, AppColors.gold.withValues(alpha: 0.5)),
                Positioned.fill(child: CustomPaint(painter: _RoutePainter(Curves.easeInOut.transform(_draw.value)))),
                Positioned(
                  top: 34 - 10 * bounce,
                  left: 136,
                  child: CustomPaint(size: const Size(48, 60), painter: _PinPainter()),
                ),
              ]);
            },
          ),
        ),
        const SizedBox(height: 24),
        Text(t.genTitle, style: txt(28, weight: FontWeight.w700, color: Colors.white, spacing: -0.5)),
        const SizedBox(height: 8),
        Text(t.genSubtitle, textAlign: TextAlign.center, style: txt(16, color: Colors.white.withValues(alpha: 0.8))),
        const SizedBox(height: 32),
        for (var i = 0; i < steps.length; i++) ...[
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: phase > i
                  ? Colors.white.withValues(alpha: 0.12)
                  : phase == i
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: phase > i ? AppColors.gold : Colors.transparent,
                  shape: BoxShape.circle,
                  border: phase > i ? null : Border.all(color: Colors.white.withValues(alpha: 0.4), width: 2),
                ),
                child: phase > i
                    ? const AppIcon(Symbols.check_rounded, size: 18, weight: 600, color: AppColors.onGold)
                    : phase == i
                        ? Center(
                            child: FadeTransition(
                              opacity: ReverseAnimation(_loop),
                              child: Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          )
                        : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(steps[i],
                    style: txt(15,
                        height: 20 / 15,
                        color: Colors.white.withValues(alpha: phase > i ? 1 : (phase == i ? 0.9 : 0.5)))),
              ),
            ]),
          ),
          const SizedBox(height: 12),
        ],
        const Spacer(),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: Container(
            height: 6,
            color: Colors.white.withValues(alpha: 0.15),
            child: AnimatedBuilder(
              animation: _progress,
              builder: (_, _) => FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: Curves.easeInOut.transform(_progress.value),
                child: Container(color: AppColors.gold),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _RoutePainter extends CustomPainter {
  _RoutePainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(const Offset(110, 110), 78, Paint()..color = Colors.white.withValues(alpha: 0.06));
    final path = Path()
      ..moveTo(48, 160)
      ..cubicTo(60, 120, 100, 150, 108, 116)
      ..cubicTo(116, 82, 140, 84, 160, 92);
    final dots = Paint()..color = Colors.white.withValues(alpha: 0.25);
    for (final m in path.computeMetrics()) {
      for (double d = 0; d <= m.length; d += 13) {
        canvas.drawCircle(m.getTangentForOffset(d)!.position, 2.5, dots);
      }
      final line = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(m.extractPath(0, m.length * progress), line);
    }
    canvas.drawCircle(const Offset(48, 160), 8, Paint()..color = Colors.white);
    canvas.drawCircle(const Offset(108, 116), 6, Paint()..color = AppColors.gold);
  }

  @override
  bool shouldRepaint(covariant _RoutePainter old) => old.progress != progress;
}

class _PinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pin = Path()
      ..moveTo(24, 2)
      ..cubicTo(12, 2, 2.5, 11.3, 2.5, 23)
      ..cubicTo(2.5, 38.8, 24, 57, 24, 57)
      ..cubicTo(24, 57, 45.5, 38.8, 45.5, 23)
      ..cubicTo(45.5, 11.3, 36, 2, 24, 2)
      ..close();
    canvas.drawPath(pin, Paint()..color = AppColors.gold);
    canvas.drawCircle(const Offset(24, 22.5), 8.5, Paint()..color = AppColors.wine);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
