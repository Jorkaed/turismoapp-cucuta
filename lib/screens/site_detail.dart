import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../l10n/strings.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../theme/colors.dart';
import '../widgets/ui.dart';

/// Ficha del sitio: descripción, historia, horario, dirección y fuente con
/// fecha de consulta (RF1, RF2).
class SiteDetailScreen extends StatelessWidget {
  const SiteDetailScreen({super.key, required this.siteId});
  final String siteId;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final t = app.t;
    final site = app.repo.byId(siteId);
    final stopNumber = app.stopNumberOf(siteId);
    final es = app.lang == Lang.es;
    final collapsed = app.detailCollapsed;
    final pad = MediaQuery.paddingOf(context);

    final sections = [
      (Symbols.history_edu_rounded, t.history, site.history == null ? null : (es ? site.history!.es : site.history!.en), t.historyPlaceholder),
      (Symbols.schedule_rounded, t.hours, site.hours == null ? null : (es ? site.hours!.es : site.hours!.en), t.hoursPlaceholder),
      (Symbols.location_on_rounded, t.address, site.address, t.addressPlaceholder),
    ];

    return ColoredBox(
      color: Colors.white,
      child: Column(children: [
        Expanded(
          child: Stack(children: [
            NotificationListener<ScrollNotification>(
              onNotification: (n) {
                app.setDetailCollapsed(n.metrics.pixels > 250);
                return false;
              },
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  SizedBox(
                    height: 320,
                    child: Stack(fit: StackFit.expand, children: [
                      ColoredBox(
                        color: AppColors.blushStrong,
                        child: Photo(site.image, semanticLabel: es ? site.imageAlt.es : site.imageAlt.en),
                      ),
                      Align(
                        alignment: Alignment.topCenter,
                        child: Container(
                          height: 128,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.black.withValues(alpha: 0.45), Colors.transparent],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: pad.top + 4,
                        left: 12,
                        child: AppIconButton(
                          icon: Symbols.arrow_back_rounded,
                          label: t.back,
                          variant: IconButtonVariant.surface,
                          onPressed: app.back,
                        ),
                      ),
                      Positioned(
                        bottom: 40,
                        left: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(children: [
                            const AppIcon(Symbols.photo_camera_rounded, size: 16, color: Colors.white),
                            const SizedBox(width: 6),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 280),
                              child: Text(site.imageCredit != null ? app.h.imageCredit(site.imageCredit!) : t.referenceImage,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: txt(13, weight: FontWeight.w500, color: Colors.white)),
                            ),
                          ]),
                        ),
                      ),
                    ]),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -24),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        if (stopNumber != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(color: AppColors.rose, borderRadius: BorderRadius.circular(999)),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              const AppIcon(Symbols.route_rounded, size: 16, fill: true, color: AppColors.wine),
                              const SizedBox(width: 6),
                              Text(t.stopOfRoute(stopNumber), style: txt(14, weight: FontWeight.w600, color: AppColors.wine)),
                            ]),
                          ),
                        if (app.visitedIds.contains(site.id))
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                                color: const Color(0xFFDDEDD8), borderRadius: BorderRadius.circular(999)),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              const AppIcon(Symbols.check_circle_rounded, size: 16, fill: true, color: Color(0xFF2D5B28)),
                              const SizedBox(width: 6),
                              Text(app.h.visitedBadge,
                                  style: txt(14, weight: FontWeight.w600, color: const Color(0xFF2D5B28))),
                            ]),
                          ),
                        Text(site.name, style: txt(28, weight: FontWeight.w700, height: 34 / 28, spacing: -0.5)),
                        const SizedBox(height: 12),
                        TagChips(site.tags),
                        const SizedBox(height: 16),
                        Text(es ? site.description.es : site.description.en,
                            style: txt(16, color: AppColors.inkMuted, height: 1.5)),
                        const SizedBox(height: 24),
                        const Divider(height: 1, color: AppColors.outlineSoft),
                        for (final (i, (icon, title, value, placeholder)) in sections.indexed) ...[
                          if (i > 0) const Divider(height: 1, color: AppColors.outlineSoft),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(color: AppColors.blush, borderRadius: BorderRadius.circular(12)),
                                child: AppIcon(icon, color: AppColors.wine),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(title, style: txt(16, weight: FontWeight.w600)),
                                  const SizedBox(height: 6),
                                  if (value != null)
                                    Text(value, style: txt(15, color: AppColors.inkMuted, height: 1.45))
                                  else
                                    PendingPill(placeholder),
                                ]),
                              ),
                            ]),
                          ),
                        ],
                        const Divider(height: 1, color: AppColors.outlineSoft),
                        const SizedBox(height: 24),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.sourceBackground,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
                          ),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              const AppIcon(Symbols.verified_rounded, fill: true, color: AppColors.goldInk),
                              const SizedBox(width: 8),
                              Text(t.source, style: txt(16, weight: FontWeight.w700)),
                            ]),
                            const SizedBox(height: 10),
                            if (site.source != null)
                              Text(site.source!, style: txt(15, weight: FontWeight.w600))
                            else
                              PendingPill(t.sourcePlaceholder),
                            const SizedBox(height: 10),
                            Row(children: [
                              const AppIcon(Symbols.event_available_rounded, size: 18, color: AppColors.inkMuted),
                              const SizedBox(width: 6),
                              Text(t.consulted(site.consultedOn ?? DateTime(2026, 11, 6)),
                                  style: txt(14, color: AppColors.inkMuted)),
                            ]),
                          ]),
                        ),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                ignoring: !collapsed,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: collapsed ? 1 : 0,
                  child: Container(
                    padding: EdgeInsets.only(top: pad.top),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(bottom: BorderSide(color: AppColors.outlineSoft.withValues(alpha: 0.7))),
                    ),
                    child: SizedBox(
                      height: 56,
                      child: Row(children: [
                        const SizedBox(width: 4),
                        AppIconButton(icon: Symbols.arrow_back_rounded, label: t.back, onPressed: app.back),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(site.name,
                              maxLines: 1, overflow: TextOverflow.ellipsis, style: txt(17, weight: FontWeight.w700)),
                        ),
                        const SizedBox(width: 16),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ),
        Container(
          padding: EdgeInsets.fromLTRB(16, 12, 16, pad.bottom + 12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.outlineSoft.withValues(alpha: 0.7))),
          ),
          child: Row(children: [
            Expanded(
              flex: 100,
              child: AppButton(
                label: t.directions,
                variant: ButtonVariant.outlined,
                icon: Symbols.directions_rounded,
                fontSize: 15,
                padding: 14,
                onPressed: () => app.openDirections(siteId),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 125,
              child: stopNumber != null
                  ? AppButton(
                      label: t.inMyRoute,
                      variant: ButtonVariant.tonal,
                      icon: Symbols.check_rounded,
                      fontSize: 15,
                      padding: 14,
                      onPressed: () => app.goTab(AppTab.route),
                    )
                  : AppButton(
                      label: t.addToRoute,
                      icon: Symbols.add_rounded,
                      fontSize: 15,
                      padding: 14,
                      onPressed: () => app.addToRoute(siteId),
                    ),
            ),
          ]),
        ),
      ]),
    );
  }
}
