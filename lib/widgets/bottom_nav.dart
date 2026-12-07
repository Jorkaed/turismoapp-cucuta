import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../theme/colors.dart';
import 'ui.dart';

class BottomNav extends StatelessWidget {
  const BottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final t = app.t;
    final items = [
      (AppTab.home, Symbols.home_rounded, t.navHome),
      (AppTab.explore, Symbols.explore_rounded, t.navExplore),
      (AppTab.route, Symbols.route_rounded, t.navRoute),
    ];
    return Container(
      decoration: BoxDecoration(
        color: AppColors.navBackground,
        border: Border(top: BorderSide(color: AppColors.outlineSoft.withValues(alpha: 0.7))),
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      child: SizedBox(
        height: 80,
        child: Row(
          children: [
            for (final (tab, icon, label) in items)
              Expanded(
                child: InkWell(
                  onTap: () => app.goTab(tab),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 64,
                        height: 32,
                        decoration: BoxDecoration(
                          color: app.tab == tab ? AppColors.rose : Colors.transparent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            AppIcon(icon,
                                fill: app.tab == tab, color: app.tab == tab ? AppColors.wine : AppColors.inkMuted),
                            if (tab == AppTab.route && app.routeUnseen && app.tab != AppTab.route)
                              Positioned(
                                top: 4,
                                right: 16,
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: AppColors.brick,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.navBackground, width: 2),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(label,
                          style: txt(14,
                              weight: app.tab == tab ? FontWeight.w700 : FontWeight.w500,
                              color: app.tab == tab ? AppColors.ink : AppColors.inkMuted)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
