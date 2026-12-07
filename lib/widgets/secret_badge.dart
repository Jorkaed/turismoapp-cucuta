import 'package:flutter/material.dart';

import '../l10n/history_strings.dart';
import '../theme/app_theme.dart';
import '../theme/colors.dart';
import 'ui.dart';

/// Foto de la insignia «Explorador curioso» (broma interna del equipo de desarrollo).
const curiousBadgeImage = 'assets/images/insignia_explorador.jpg';

/// Medalla circular: fondo ladrillo, aro dorado y la foto al centro.
class BadgeMedal extends StatelessWidget {
  const BadgeMedal({super.key, this.size = 56});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * 0.04),
    decoration: BoxDecoration(
      color: AppColors.brick,
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: AppColors.wine.withValues(alpha: 0.35),
          blurRadius: size * 0.2,
          offset: Offset(0, size * 0.06),
          spreadRadius: -size * 0.06,
        ),
      ],
    ),
    child: Container(
      padding: EdgeInsets.all(size * 0.035),
      decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
      child: ClipOval(
        child: Image.asset(curiousBadgeImage, fit: BoxFit.cover, filterQuality: FilterQuality.medium),
      ),
    ),
  );
}

/// Tarjeta «¡Eres curioso!» que aparece al encontrar el secreto del logo.
Future<void> showSecretCard(BuildContext context, HS h, {required bool isNew}) => showDialog<void>(
  context: context,
  barrierColor: Colors.black.withValues(alpha: 0.55),
  builder: (context) => _SecretCard(h: h, isNew: isNew),
);

class _SecretCard extends StatelessWidget {
  const _SecretCard({required this.h, required this.isNew});
  final HS h;
  final bool isNew;

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Medalla con cinta
          SizedBox(
            width: 260,
            height: 150,
            child: Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: [
                const BadgeMedal(size: 132),
                Positioned(
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.wine,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.gold, width: 1.5),
                    ),
                    child: Text(
                      h.curiousRibbon,
                      style: txt(12, weight: FontWeight.w700, color: AppColors.gold, spacing: 1.2),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            h.secretTitle,
            textAlign: TextAlign.center,
            style: txt(24, weight: FontWeight.w700, color: AppColors.wine),
          ),
          const SizedBox(height: 6),
          Text(
            isNew ? h.secretUnlocked : h.secretAgain,
            textAlign: TextAlign.center,
            style: txt(15, color: AppColors.inkMuted, height: 21 / 15),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.sourceBackground, borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  h.didYouKnow,
                  style: txt(15, weight: FontWeight.w700, color: AppColors.goldInk),
                ),
                const SizedBox(height: 6),
                Text(h.secretFact, style: txt(14, height: 20 / 14)),
                const SizedBox(height: 8),
                Text(h.secretSource, style: txt(12, color: AppColors.inkMuted)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: AppButton(label: h.secretOk, onPressed: () => Navigator.of(context).pop()),
          ),
        ],
      ),
    ),
  );
}
