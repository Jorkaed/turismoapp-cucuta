import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../theme/colors.dart';
import '../widgets/secret_badge.dart';
import '../widgets/ui.dart';

/// Historial de rutas y sitios visitados (base SQLite local del teléfono).
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final t = app.t;
    final h = app.h;
    final pad = MediaQuery.paddingOf(context);
    final routes = app.historyRoutes;
    final visits = app.historyVisits;
    final badges = app.historyBadges;
    final completed = routes.where((r) => r.completed).length;

    // Veces que se ha visitado cada sitio.
    final counts = <String, int>{};
    for (final v in visits) {
      counts[v.siteId] = (counts[v.siteId] ?? 0) + 1;
    }

    Widget heading(String s) => Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 8),
      child: Text(
        s.toUpperCase(),
        style: txt(14, weight: FontWeight.w600, color: AppColors.brick, spacing: 0.8),
      ),
    );

    return ColoredBox(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: pad.top),
          Padding(
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                AppIconButton(icon: Symbols.arrow_back_rounded, label: t.back, onPressed: app.back),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(h.title, style: txt(22, weight: FontWeight.w700)),
                ),
                if (visits.isNotEmpty || routes.isNotEmpty)
                  AppIconButton(icon: Symbols.delete_rounded, label: h.clear, onPressed: () => confirmClearHistory(context)),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(20, 8, 20, pad.bottom + 24),
              children: [
                Text(
                  h.subtitle,
                  style: txt(14, color: AppColors.inkMuted, height: 20 / 14),
                ),
                const SizedBox(height: 16),
                if (app.history == null)
                  _Empty(icon: Symbols.error_rounded, title: h.title, text: h.unavailable)
                else ...[
                  if (badges.isNotEmpty) ...[
                    heading(h.badges),
                    for (final b in badges) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.outlineSoft),
                        ),
                        child: Row(
                          children: [
                            const BadgeMedal(size: 56),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    h.curiousName,
                                    style: txt(16, weight: FontWeight.w700, color: AppColors.wine),
                                  ),
                                  Text(h.curiousHow, style: txt(14, color: AppColors.inkMuted)),
                                  Text(h.dateTime(b.unlockedAt), style: txt(13, color: AppColors.inkMuted)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    const SizedBox(height: 8),
                  ],
                  if (routes.isEmpty && visits.isEmpty)
                    _Empty(icon: Symbols.history_rounded, title: h.emptyTitle, text: h.emptyText)
                  else ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: AppColors.wine, borderRadius: BorderRadius.circular(24)),
                      child: Row(
                        children: [
                          const AppIcon(Symbols.emoji_events_rounded, fill: true, color: AppColors.gold),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              h.summary(completed, counts.length),
                              style: txt(16, weight: FontWeight.w600, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (visits.isNotEmpty) ...[
                      heading(h.visitedSites),
                      for (final v in visits) ...[
                        Tappable(
                          onTap: () => app.openSite(v.siteId),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                const AppIcon(Symbols.check_circle_rounded, fill: true, color: Color(0xFF2D5B28)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(v.siteName, style: txt(16, weight: FontWeight.w600)),
                                      Text(
                                        '${h.dateTime(v.visitedAt)} · ${h.visitedTimes(counts[v.siteId] ?? 1)}',
                                        style: txt(14, color: AppColors.inkMuted),
                                      ),
                                    ],
                                  ),
                                ),
                                const AppIcon(Symbols.chevron_right_rounded, color: AppColors.inkMuted),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      const SizedBox(height: 8),
                    ],
                    if (routes.isNotEmpty) ...[
                      heading(h.routes),
                      for (final r in routes) ...[
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: AppColors.blush, borderRadius: BorderRadius.circular(20)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  AppIcon(
                                    r.completed ? Symbols.flag_rounded : Symbols.directions_walk_rounded,
                                    fill: r.completed,
                                    color: r.completed ? AppColors.goldInk : AppColors.inkMuted,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(h.dateTime(r.createdAt), style: txt(15, weight: FontWeight.w600)),
                                  ),
                                  Text(
                                    r.completed ? h.completed : h.unfinished,
                                    style: txt(
                                      13,
                                      weight: FontWeight.w600,
                                      color: r.completed ? AppColors.goldInk : AppColors.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                h.stopsOf(r.visitedStops, r.plannedStops),
                                style: txt(14, color: AppColors.inkMuted),
                              ),
                              if (r.interests.isNotEmpty) ...[const SizedBox(height: 8), TagChips(r.interests)],
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.icon, required this.title, required this.text});
  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(color: AppColors.blush, borderRadius: BorderRadius.circular(24)),
    child: Column(
      children: [
        AppIcon(icon, size: 40, color: AppColors.wine),
        const SizedBox(height: 12),
        Text(
          title,
          style: txt(18, weight: FontWeight.w700),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          text,
          style: txt(14, color: AppColors.inkMuted, height: 20 / 14),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

/// Pide confirmación antes de borrar el historial (aviso estándar de Android).
Future<void> confirmClearHistory(BuildContext context) async {
  final app = context.app;
  final h = app.h;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      title: Text(h.clearConfirmTitle, style: txt(20, weight: FontWeight.w700)),
      content: Text(h.clearConfirmText, style: txt(14, color: AppColors.inkMuted, height: 20 / 14)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(h.clearConfirmCancel, style: txt(14, weight: FontWeight.w600, color: AppColors.brick)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.brick, foregroundColor: Colors.white),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(h.clearConfirmOk, style: txt(14, weight: FontWeight.w600, color: Colors.white)),
        ),
      ],
    ),
  );
  if (ok == true) await app.clearHistory();
}
