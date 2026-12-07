import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../data/models.dart';
import '../l10n/strings.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../theme/colors.dart';
import '../widgets/logo.dart';
import '../widgets/ui.dart';

const featuredImage = 'https://images.unsplash.com/photo-1787172560132-e0730b8bcf02?auto=format&fit=crop&w=900&q=75';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final t = app.t;
    final plan = app.plan;
    final pad = MediaQuery.paddingOf(context);
    return ColoredBox(
      color: Colors.white,
      child: Column(
        children: [
          SizedBox(height: pad.top),
          if (app.offline) const OfflineBanner(),
          Expanded(
            child: ListView(
              padding: EdgeInsets.only(bottom: pad.bottom + 104),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
                  child: Row(children: [
                    const LogoMark(size: 36),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text('TurismoApp', style: txt(20, weight: FontWeight.w700, color: AppColors.wine, spacing: -0.2)),
                    ),
                    AppIconButton(icon: Symbols.history_rounded, label: app.h.title, onPressed: app.openHistoryScreen),
                    AppIconButton(icon: Symbols.settings_rounded, label: t.settings, onPressed: app.openSettings),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t.homeHello, style: txt(16, weight: FontWeight.w500, color: AppColors.inkMuted)),
                    const SizedBox(height: 4),
                    Text(t.homeTitle, style: txt(26, weight: FontWeight.w700, height: 32 / 26, spacing: -0.5)),
                    const SizedBox(height: 20),
                    Tappable(
                      color: AppColors.blushStrong,
                      radius: 999,
                      onTap: app.searchFromHome,
                      child: SizedBox(
                        height: 56,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(children: [
                            const AppIcon(Symbols.search_rounded, color: AppColors.ink),
                            const SizedBox(width: 12),
                            Text(t.homeSearch, style: txt(16, color: AppColors.inkMuted)),
                          ]),
                        ),
                      ),
                    ),
                  ]),
                ),
                // Tarjeta destacada: ruta personalizada
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Stack(children: [
                      const Positioned.fill(child: ColoredBox(color: AppColors.wine)),
                      const Positioned.fill(child: Photo(featuredImage)),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                AppColors.wine,
                                AppColors.wine.withValues(alpha: 0.85),
                                AppColors.wine.withValues(alpha: 0.3),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 64, 20, 20),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.gold.withValues(alpha: 0.95),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              const AppIcon(Symbols.route_rounded, size: 18, color: AppColors.onGold),
                              const SizedBox(width: 6),
                              Text(t.homeFeaturedBadge, style: txt(14, weight: FontWeight.w600, color: AppColors.onGold)),
                            ]),
                          ),
                          const SizedBox(height: 12),
                          Text(t.homeFeaturedTitle,
                              style: txt(24, weight: FontWeight.w700, color: Colors.white, height: 30 / 24, spacing: -0.2)),
                          const SizedBox(height: 6),
                          Text(t.homeFeaturedText,
                              style: txt(15, color: Colors.white.withValues(alpha: 0.9), height: 22 / 15)),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: AppButton(
                              label: t.createRoute,
                              variant: ButtonVariant.gold,
                              trailingIcon: Symbols.arrow_forward_rounded,
                              padding: 16,
                              onPressed: app.openQuiz,
                            ),
                          ),
                        ]),
                      ),
                    ]),
                  ),
                ),
                if (plan != null && plan.stops.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Tappable(
                      color: Colors.white,
                      border: const BorderSide(color: AppColors.outlineSoft),
                      onTap: () => app.setTab(AppTab.route),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
                        child: Row(children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(color: AppColors.rose, borderRadius: BorderRadius.circular(16)),
                            child: const AppIcon(Symbols.route_rounded, fill: true, color: AppColors.wine),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(t.routeReady, style: txt(16, weight: FontWeight.w600)),
                              Text(t.routeShort(plan.stops.length, S.formatDuration(plan.totalMinutes)),
                                  style: txt(14, color: AppColors.inkMuted)),
                            ]),
                          ),
                          const AppIcon(Symbols.chevron_right_rounded, color: AppColors.inkMuted),
                        ]),
                      ),
                    ),
                  ),
                const SizedBox(height: 28),
                SectionHeader(t.byTheme),
                const SizedBox(height: 12),
                SizedBox(
                  height: 48,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: tagStyles.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final tag = tagStyles[i];
                      return Center(
                        child: Tappable(
                          color: tag.bg,
                          radius: 12,
                          onTap: () => app.exploreTag(tag.id),
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Row(children: [
                              AppIcon(tag.icon, size: 20, color: tag.fg),
                              const SizedBox(width: 8),
                              Text(t.tags[tag.id]!, style: txt(15, weight: FontWeight.w600, color: tag.fg)),
                            ]),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 28),
                SectionHeader(
                  t.featuredSites,
                  action: TextButton(
                    onPressed: app.seeAll,
                    style: TextButton.styleFrom(foregroundColor: AppColors.brick, shape: const StadiumBorder()),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(t.seeAll, style: txt(15, weight: FontWeight.w600, color: AppColors.brick)),
                      const AppIcon(Symbols.chevron_right_rounded, size: 20, color: AppColors.brick),
                    ]),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 140 + 14 + 44 + 8 + 28 + 14 + 8,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    itemCount: app.sites.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, i) {
                      final site = app.sites[i];
                      return SizedBox(
                        width: 236,
                        child: Tappable(
                          onTap: () => app.openSite(site.id),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            SizedBox(
                              height: 140,
                              child: ColoredBox(
                                color: AppColors.blushStrong,
                                child: Photo(site.image, semanticLabel: app.lang == Lang.es ? site.imageAlt.es : site.imageAlt.en),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                SizedBox(
                                  height: 44,
                                  child: Text(site.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: txt(16, weight: FontWeight.w600, height: 22 / 16)),
                                ),
                                const SizedBox(height: 8),
                                TagChips(site.tags, small: true, max: 2, showIcon: false, counter: false),
                              ]),
                            ),
                          ]),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.sourceBackground,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
                    ),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const AppIcon(Symbols.verified_rounded, fill: true, color: AppColors.goldInk),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text.rich(
                          TextSpan(children: [
                            TextSpan(text: '${t.sourcedTitle} ', style: txt(14, weight: FontWeight.w600, height: 20 / 14)),
                            TextSpan(text: t.sourcedText, style: txt(14, height: 20 / 14)),
                          ]),
                        ),
                      ),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
