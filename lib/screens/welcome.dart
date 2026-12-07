import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../l10n/strings.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../theme/colors.dart';
import '../widgets/logo.dart';
import '../widgets/secret_badge.dart';
import '../widgets/ui.dart';

const welcomeImage = 'https://images.unsplash.com/photo-1774144799433-c93abe4bc8c2?auto=format&fit=crop&w=900&q=75';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final t = app.t;
    final pad = MediaQuery.paddingOf(context);
    const archRadius = BorderRadius.only(
      topLeft: Radius.circular(200),
      topRight: Radius.circular(200),
      bottomLeft: Radius.circular(24),
      bottomRight: Radius.circular(24),
    );
    return Stack(
      children: [
        Container(
          height: 360,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.blush, Color(0xB3F7EEEE), Colors.white],
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            padding: EdgeInsets.only(top: pad.top, bottom: pad.bottom + 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight - pad.top - pad.bottom - 16),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    // Arco con foto de referencia
                    SizedBox(
                      width: 236 + 24,
                      height: 280 + 12 + 28,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.topCenter,
                        children: [
                          Container(
                            width: 260,
                            height: 304,
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(200),
                                topRight: Radius.circular(200),
                                bottomLeft: Radius.circular(30),
                                bottomRight: Radius.circular(30),
                              ),
                              border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
                            ),
                          ),
                          Positioned(
                            top: 12,
                            child: Container(
                              width: 236,
                              height: 280,
                              decoration: BoxDecoration(
                                color: AppColors.blushStrong,
                                borderRadius: archRadius,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.wine.withValues(alpha: 0.55),
                                    blurRadius: 40,
                                    offset: const Offset(0, 18),
                                    spreadRadius: -18,
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: archRadius,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    const Photo(welcomeImage),
                                    DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                          colors: [AppColors.wine.withValues(alpha: 0.45), Colors.transparent],
                                          stops: const [0, 0.5],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(22),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.wine.withValues(alpha: 0.45),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                    spreadRadius: -8,
                                  ),
                                ],
                              ),
                              child: const _SecretLogo(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        children: [
                          Text(
                            'TurismoApp',
                            style: txt(30, weight: FontWeight.w800, color: AppColors.wine, spacing: -0.6, height: 1.2),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'SAN JOSÉ DE CÚCUTA',
                            style: txt(14, weight: FontWeight.w600, color: AppColors.goldInk, spacing: 2),
                          ),
                          const SizedBox(height: 16),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 310),
                            child: Text(
                              t.welcomeTagline,
                              textAlign: TextAlign.center,
                              style: txt(22, weight: FontWeight.w500, height: 30 / 22, spacing: -0.2),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (final (i, icon) in [
                          Symbols.verified_rounded,
                          Symbols.route_rounded,
                          Symbols.cloud_off_rounded,
                        ].indexed)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Column(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: const BoxDecoration(color: AppColors.blush, shape: BoxShape.circle),
                                  child: AppIcon(icon, size: 22, color: AppColors.brick),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  t.welcomeFeatures[i],
                                  style: txt(14, weight: FontWeight.w500, color: AppColors.inkMuted),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const Expanded(child: SizedBox(height: 24)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Idioma / Language',
                            style: txt(14, weight: FontWeight.w600, color: AppColors.inkMuted),
                          ),
                          const SizedBox(height: 8),
                          Segmented<Lang>(
                            value: app.lang,
                            onChanged: app.setLang,
                            options: const [(Lang.es, 'ES · Español'), (Lang.en, 'EN · English')],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: AppButton(
                              label: t.welcomeStart,
                              trailingIcon: Symbols.arrow_forward_rounded,
                              onPressed: () => app.goTab(AppTab.home),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Logo de la bienvenida con un secreto: 5 toques seguidos sobre el pórtico
/// desbloquean la insignia «Explorador curioso».
class _SecretLogo extends StatefulWidget {
  const _SecretLogo();

  @override
  State<_SecretLogo> createState() => _SecretLogoState();
}

class _SecretLogoState extends State<_SecretLogo> {
  static const _tapsNeeded = 5;
  static const _maxGap = Duration(milliseconds: 1500);
  int _taps = 0;
  DateTime? _lastTap;
  bool _busy = false;

  Future<void> _onPorticoTap() async {
    final now = DateTime.now();
    final last = _lastTap;
    _taps = (last != null && now.difference(last) <= _maxGap) ? _taps + 1 : 1;
    _lastTap = now;
    if (_taps < _tapsNeeded || _busy) return;
    _taps = 0;
    _lastTap = null;
    _busy = true;
    final app = context.app;
    final isNew = app.history == null || await app.unlockCuriousBadge();
    if (mounted) await showSecretCard(context, app.h, isNew: isNew);
    _busy = false;
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 60,
    child: Stack(
      children: [
        const LogoMark(size: 60),
        // Zona del pin y el pórtico (retícula 64 → 60 px).
        Positioned(
          left: 18,
          top: 4,
          width: 34,
          height: 34,
          child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: _onPorticoTap),
        ),
      ],
    ),
  );
}
