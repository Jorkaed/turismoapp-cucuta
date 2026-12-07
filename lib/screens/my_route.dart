import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../data/models.dart';
import '../l10n/strings.dart';
import '../logic/generador_rutas.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../theme/colors.dart';
import '../widgets/route_map.dart';
import '../widgets/ui.dart';

String routeSummary(RoutePlan plan, S t) =>
    t.routeSummary(plan.stops.length, S.formatDuration(plan.totalMinutes), t.formatKm(plan.totalMeters));

/// Mi ruta: mapa + paradas ordenadas con su explicación (RF4, RF5).
class MyRouteScreen extends StatefulWidget {
  const MyRouteScreen({super.key});

  @override
  State<MyRouteScreen> createState() => _MyRouteScreenState();
}

class _MyRouteScreenState extends State<MyRouteScreen> {
  bool collapsed = false;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final t = app.t;
    final plan = app.plan;
    final profile = app.route?.profile;
    final pad = MediaQuery.paddingOf(context);

    if (plan == null || profile == null || plan.stops.isEmpty) {
      return ColoredBox(
        color: Colors.white,
        child: Padding(
          padding: EdgeInsets.only(top: pad.top, bottom: pad.bottom + 80),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (app.offline) const OfflineBanner(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Text(t.routeTitle, style: txt(26, weight: FontWeight.w700, spacing: -0.5)),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(
                    width: 144,
                    height: 144,
                    decoration: const BoxDecoration(color: AppColors.blush, shape: BoxShape.circle),
                    padding: const EdgeInsets.all(12),
                    child: DashedCircle(
                      child: const Center(child: AppIcon(Symbols.route_rounded, size: 56, color: AppColors.brick)),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(t.emptyTitle, textAlign: TextAlign.center, style: txt(22, weight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(t.emptyText,
                      textAlign: TextAlign.center, style: txt(16, color: AppColors.inkMuted, height: 1.5)),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                        label: t.createRoute, icon: Symbols.add_location_alt_rounded, onPressed: app.openQuiz),
                  ),
                ]),
              ),
            ),
          ]),
        ),
      );
    }

    final tour = app.tour;
    final activeIndex = tour.status == TourStatus.active ? tour.current : null;
    final doneCount = switch (tour.status) {
      TourStatus.active => tour.current,
      TourStatus.done => plan.stops.length,
      TourStatus.idle => 0,
    };
    final summary = routeSummary(plan, t);

    return Stack(children: [
      NotificationListener<ScrollNotification>(
        onNotification: (n) {
          final next = n.metrics.pixels > 250;
          if (next != collapsed) setState(() => collapsed = next);
          return false;
        },
        child: ListView(
          padding: EdgeInsets.only(bottom: pad.bottom + 104),
          children: [
            SizedBox(
              height: 340,
              child: Stack(children: [
                Positioned.fill(
                  child: RouteMap(
                    plan: plan,
                    activeIndex: activeIndex,
                    doneCount: doneCount,
                    onSelectStop: app.openSite,
                    insetTop: pad.top + 64,
                  ),
                ),
                IgnorePointer(
                  child: Container(
                    height: 112,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.white.withValues(alpha: 0.85), Colors.white.withValues(alpha: 0)],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: pad.top + 6,
                  left: 16,
                  child: _FloatingPill(
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const AppIcon(Symbols.route_rounded, size: 20, fill: true, color: AppColors.brick),
                      const SizedBox(width: 8),
                      Text(t.routeTitle, style: txt(16, weight: FontWeight.w700)),
                    ]),
                  ),
                ),
                if (app.offline)
                  Positioned(
                    top: pad.top + 6,
                    right: 16,
                    child: _FloatingPill(
                      color: AppColors.offlineBackground,
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const AppIcon(Symbols.cloud_off_rounded, size: 18, color: AppColors.offlineForeground),
                        const SizedBox(width: 6),
                        Text(t.offline, style: txt(14, weight: FontWeight.w500, color: AppColors.offlineForeground)),
                      ]),
                    ),
                  ),
              ]),
            ),
            Transform.translate(
              offset: const Offset(0, -24),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                  boxShadow: [
                    BoxShadow(color: AppColors.ink.withValues(alpha: 0.25), blurRadius: 16, offset: const Offset(0, -6), spreadRadius: -10),
                  ],
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Center(
                    child: Container(
                      width: 32,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(color: AppColors.outlineSoft, borderRadius: BorderRadius.circular(99)),
                    ),
                  ),
                  Text(t.routeHeading, style: txt(22, weight: FontWeight.w700, spacing: -0.2)),
                  const SizedBox(height: 4),
                  Text(summary, style: txt(17, weight: FontWeight.w600, color: AppColors.brick)),
                  const SizedBox(height: 8),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: AppIcon(Symbols.person_rounded, size: 18, color: AppColors.inkMuted),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${t.tagList(profile.interests)} · ${t.duration[profile.duration]} · ${t.companion[profile.companion]} · ${t.pace[profile.pace]}',
                        style: txt(14, color: AppColors.inkMuted, height: 20 / 14),
                      ),
                    ),
                  ]),
                  if (plan.fallback) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: AppColors.placeholderBackground, borderRadius: BorderRadius.circular(16)),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const AppIcon(Symbols.info_rounded, size: 20, color: AppColors.goldInk),
                        const SizedBox(width: 8),
                        Expanded(child: Text(t.fallbackNotice, style: txt(14, color: AppColors.goldInk, height: 1.4))),
                      ]),
                    ),
                  ],
                  if (tour.status == TourStatus.idle) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: AppButton(
                        label: t.startTour,
                        icon: Symbols.directions_walk_rounded,
                        onPressed: app.startTour,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: AppButton(
                        label: t.adjustProfile,
                        variant: ButtonVariant.outlined,
                        icon: Symbols.tune_rounded,
                        onPressed: app.openQuiz,
                      ),
                    ),
                  ],
                  if (tour.status == TourStatus.active) ...[
                    const SizedBox(height: 16),
                    _ActiveTourCard(plan: plan, current: tour.current),
                  ],
                  if (tour.status == TourStatus.done) ...[
                    const SizedBox(height: 16),
                    _DoneCard(stops: plan.stops.length),
                  ],
                  const SizedBox(height: 28),
                  Text(t.stops, style: txt(18, weight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  Row(children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(color: AppColors.blushStrong, shape: BoxShape.circle),
                      child: AppIcon(
                        plan.start == StartPoint.ubicacion ? Symbols.my_location_rounded : Symbols.flag_rounded,
                        size: 20,
                        color: AppColors.wine,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text.rich(TextSpan(children: [
                          TextSpan(text: '${t.startPoint} ', style: txt(15, weight: FontWeight.w600)),
                          TextSpan(text: t.start[plan.start], style: txt(15, color: AppColors.inkMuted)),
                        ])),
                        if (plan.walkToFirst != null)
                          Text(t.walkToFirst(plan.walkToFirst!.minutes, t.formatMeters(plan.walkToFirst!.meters)),
                              style: txt(14, color: AppColors.inkMuted)),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  for (var i = 0; i < plan.stops.length; i++)
                    _StopItem(
                      stop: plan.stops[i],
                      active: activeIndex == i,
                      done: i < doneCount,
                      last: i == plan.stops.length - 1,
                    ),
                  const SizedBox(height: 8),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: AppIcon(Symbols.info_rounded, size: 18, color: AppColors.inkMuted),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(t.disclaimer, style: txt(14, color: AppColors.inkMuted, height: 20 / 14))),
                  ]),
                ]),
              ),
            ),
          ],
        ),
      ),
      // Barra superior compacta al desplazarse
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
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(children: [
                    const AppIcon(Symbols.route_rounded, fill: true, color: AppColors.brick),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.routeTitle, style: txt(17, weight: FontWeight.w700, height: 20 / 17)),
                          Text(summary,
                              maxLines: 1, overflow: TextOverflow.ellipsis, style: txt(14, color: AppColors.inkMuted)),
                        ],
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    ]);
  }
}

class _FloatingPill extends StatelessWidget {
  const _FloatingPill({required this.child, this.color = Colors.white});
  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [BoxShadow(color: AppColors.ink.withValues(alpha: 0.16), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Center(widthFactor: 1, child: child),
      );
}

class _ActiveTourCard extends StatelessWidget {
  const _ActiveTourCard({required this.plan, required this.current});
  final RoutePlan plan;
  final int current;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final t = app.t;
    final isLast = current == plan.stops.length - 1;
    final site = plan.stops[current].site;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.wine, borderRadius: BorderRadius.circular(24)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(t.inProgress(current + 1, plan.stops.length),
                style: txt(14, weight: FontWeight.w600, color: AppColors.gold)),
          ),
          TextButton(
            onPressed: () => app.setTour(Tour.idle),
            style: TextButton.styleFrom(foregroundColor: Colors.white, shape: const StadiumBorder()),
            child: Text(t.endTour,
                style: txt(14, weight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.85))),
          ),
        ]),
        const SizedBox(height: 4),
        Text(site.name, style: txt(20, weight: FontWeight.w700, color: Colors.white)),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: AppButton(
            label: isLast ? t.finishTour : t.nextStop,
            variant: ButtonVariant.gold,
            trailingIcon: isLast ? Symbols.flag_rounded : Symbols.arrow_forward_rounded,
            onPressed: app.arriveAtStop,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: AppButton(
            label: t.directions,
            large: false,
            variant: ButtonVariant.outlinedOnDark,
            icon: Symbols.directions_rounded,
            onPressed: () => app.openDirections(site.id),
          ),
        ),
      ]),
    );
  }
}

class _DoneCard extends StatelessWidget {
  const _DoneCard({required this.stops});
  final int stops;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final t = app.t;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.sourceBackground,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Column(children: [
        Row(children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
            child: const AppIcon(Symbols.emoji_events_rounded, fill: true, color: AppColors.onGold),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.completed, style: txt(18, weight: FontWeight.w700)),
              Text(t.visited(stops), style: txt(14, color: AppColors.inkMuted)),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: AppButton(
                label: t.repeat, large: false, variant: ButtonVariant.outlined, onPressed: () => app.setTour(Tour.idle)),
          ),
          const SizedBox(width: 10),
          Expanded(child: AppButton(label: t.adjustProfile, large: false, onPressed: app.openQuiz)),
        ]),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: AppButton(
            label: app.h.open,
            large: false,
            variant: ButtonVariant.text,
            icon: Symbols.history_rounded,
            onPressed: app.openHistoryScreen,
          ),
        ),
      ]),
    );
  }
}

class _StopItem extends StatelessWidget {
  const _StopItem({required this.stop, required this.active, required this.done, required this.last});
  final RouteStop stop;
  final bool active;
  final bool done;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final t = app.t;
    final reason = stop.manual || stop.matchedTags.isEmpty ? t.addedByYou : t.suggested(t.tagList(stop.matchedTags));
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: 36,
          child: Column(children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: active ? AppColors.gold : (done ? AppColors.wine : AppColors.brick),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: Center(
                child: done
                    ? const AppIcon(Symbols.check_rounded, size: 20, weight: 600, color: Colors.white)
                    : Text('${stop.index + 1}',
                        style: txt(16, weight: FontWeight.w700, color: active ? AppColors.onGold : Colors.white)),
              ),
            ),
            if (!last) Expanded(child: CustomPaint(painter: _DashedLine(), size: const Size(2, double.infinity))),
          ]),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Tappable(
              color: active ? AppColors.activeStopBackground : AppColors.blush,
              border: active ? const BorderSide(color: AppColors.gold, width: 2) : null,
              onTap: () => app.openSite(stop.site.id),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: Text(stop.site.name, style: txt(17, weight: FontWeight.w600, height: 24 / 17))),
                    const AppIcon(Symbols.chevron_right_rounded, color: AppColors.inkMuted),
                  ]),
                  const SizedBox(height: 8),
                  TagChips(stop.site.tags, small: true),
                  const SizedBox(height: 12),
                  Row(children: [
                    const AppIcon(Symbols.schedule_rounded, size: 18, color: AppColors.inkMuted),
                    const SizedBox(width: 8),
                    Text.rich(TextSpan(children: [
                      TextSpan(text: '${t.visit} ', style: txt(14)),
                      TextSpan(text: '${stop.visitMinutes} min', style: txt(14, weight: FontWeight.w600)),
                    ])),
                  ]),
                  const SizedBox(height: 6),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    AppIcon(stop.walkToNext != null ? Symbols.directions_walk_rounded : Symbols.sports_score_rounded,
                        size: 18, color: AppColors.inkMuted),
                    const SizedBox(width: 8),
                    Expanded(
                      child: stop.walkToNext != null
                          ? Text.rich(TextSpan(children: [
                              TextSpan(text: t.walkMinutes(stop.walkToNext!.minutes), style: txt(14, weight: FontWeight.w600)),
                              TextSpan(text: ' ${t.walkRest(t.formatMeters(stop.walkToNext!.meters))}', style: txt(14)),
                            ]))
                          : Text(t.lastStop, style: txt(14)),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(12)),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: AppIcon(stop.manual ? Symbols.bookmark_added_rounded : Symbols.lightbulb_rounded,
                            size: 18, color: AppColors.wine),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(reason, style: txt(14, weight: FontWeight.w500, color: AppColors.wine, height: 20 / 14)),
                      ),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _DashedLine extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.rose
      ..strokeWidth = 2;
    for (double y = 0; y < size.height; y += 8) {
      canvas.drawLine(Offset(size.width / 2, y), Offset(size.width / 2, y + 4), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DashedCircle extends StatelessWidget {
  const DashedCircle({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _DashedCirclePainter(), child: child);
}

class _DashedCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.rose
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final path = Path()..addOval(Offset.zero & size);
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 10) {
        canvas.drawPath(m.extractPath(d, d + 5), p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
