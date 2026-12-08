import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/colors.dart';
import 'logo.dart';

/// En pantallas anchas (vista previa web) muestra la app dentro de un marco de
/// teléfono, como el prototipo de Figma. En el teléfono (Android/iOS) siempre
/// ocupa toda la pantalla, también si se gira.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child, this.lightStatus = false});
  final Widget child;
  final bool lightStatus;

  static const screenW = 390.0;
  static const screenH = 844.0;
  static const bezel = 12.0;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    if (!kIsWeb || size.width < 500) return child;

    const outerW = screenW + bezel * 2;
    const outerH = screenH + bezel * 2;
    final scale = [1.0, (size.height - 32) / outerH, (size.width - 32) / outerW].reduce((a, b) => a < b ? a : b);
    final statusColor = lightStatus ? Colors.white : const Color(0xFF1B1111);

    final phone = SizedBox(
      width: outerW * scale,
      height: outerH * scale,
      child: FittedBox(
        child: Container(
          width: outerW,
          height: outerH,
          padding: const EdgeInsets.all(bezel),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1213),
            borderRadius: BorderRadius.circular(58),
            boxShadow: [
              BoxShadow(color: const Color(0xFF461416).withValues(alpha: 0.45), blurRadius: 80, offset: const Offset(0, 30), spreadRadius: -20),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(46),
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                size: const Size(screenW, screenH),
                padding: const EdgeInsets.only(top: 47, bottom: 34),
                viewPadding: const EdgeInsets.only(top: 47, bottom: 34),
              ),
              child: Stack(
                children: [
                  Positioned.fill(child: ColoredBox(color: Colors.white, child: child)),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 47,
                    child: IgnorePointer(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(32, 4, 32, 0),
                        child: Row(children: [
                          Text('9:41', style: txt(16, weight: FontWeight.w600, color: statusColor)),
                          const Spacer(),
                          Icon(Icons.signal_cellular_alt_rounded, size: 17, color: statusColor),
                          const SizedBox(width: 5),
                          Icon(Icons.wifi_rounded, size: 17, color: statusColor),
                          const SizedBox(width: 5),
                          Icon(Icons.battery_full_rounded, size: 19, color: statusColor),
                        ]),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: (screenW - 160) / 2,
                    child: Container(
                      width: 160,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1A1213),
                        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: (screenW - 134) / 2,
                    child: IgnorePointer(
                      child: Container(
                        width: 134,
                        height: 5,
                        decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(99)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0.4, -0.6),
          radius: 1.2,
          colors: [AppColors.blush, Color(0xFFEFE5E2), Color(0xFFE7DAD6)],
          stops: [0, 0.55, 1],
        ),
      ),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (size.width >= 1000) ...[
              SizedBox(
                width: 280,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const LogoMark(size: 44),
                      const SizedBox(width: 12),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('TurismoApp', style: txt(18, weight: FontWeight.w700, color: AppColors.wine)),
                        Text('Rutas patrimoniales · Cúcuta', style: txt(14, color: AppColors.inkMuted)),
                      ]),
                    ]),
                    const SizedBox(height: 20),
                    Text(
                      'Vista previa web de la aplicación móvil (Flutter). '
                      'En Android e iOS ocupa toda la pantalla.',
                      style: txt(14, color: AppColors.inkMuted, height: 1.45),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 56),
            ],
            phone,
          ],
        ),
      ),
    );
  }
}
