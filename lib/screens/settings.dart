import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../l10n/strings.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../theme/colors.dart';
import '../widgets/ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final t = app.t;
    final pad = MediaQuery.paddingOf(context);
    Widget heading(String s) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(s.toUpperCase(), style: txt(14, weight: FontWeight.w600, color: AppColors.brick, spacing: 0.8)),
        );
    Widget aboutRow(IconData icon, Widget content) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AppIcon(icon, color: AppColors.wine),
            const SizedBox(width: 12),
            Expanded(child: content),
          ]),
        );

    return ColoredBox(
      color: Colors.white,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(height: pad.top),
        Padding(
          padding: const EdgeInsets.all(4),
          child: Row(children: [
            AppIconButton(icon: Symbols.arrow_back_rounded, label: t.back, onPressed: app.back),
            const SizedBox(width: 4),
            Text(t.settingsTitle, style: txt(22, weight: FontWeight.w700)),
          ]),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(20, 12, 20, pad.bottom + 24),
            children: [
              heading(t.language),
              Segmented<Lang>(
                value: app.lang,
                onChanged: app.setLang,
                options: const [(Lang.es, 'ES · Español'), (Lang.en, 'EN · English')],
              ),
              const SizedBox(height: 8),
              Text(t.languageHelp, style: txt(14, color: AppColors.inkMuted)),
              const SizedBox(height: 24),
              heading(t.connection),
              Container(
                decoration: BoxDecoration(color: AppColors.blush, borderRadius: BorderRadius.circular(24)),
                child: Column(children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(children: [
                      const AppIcon(Symbols.cloud_off_rounded, color: AppColors.wine),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(t.simulateOffline, style: txt(16, weight: FontWeight.w600)),
                          Text(t.simulateOfflineText, style: txt(14, color: AppColors.inkMuted, height: 20 / 14)),
                        ]),
                      ),
                      const SizedBox(width: 8),
                      AppSwitch(value: app.offline, onChanged: app.setOffline),
                    ]),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16, color: AppColors.outlineSoft),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(children: [
                      const AppIcon(Symbols.offline_pin_rounded, color: AppColors.wine),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(t.savedInfo, style: txt(16, weight: FontWeight.w600)),
                          Text(t.savedCount(app.sites.length), style: txt(14, color: AppColors.inkMuted)),
                        ]),
                      ),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 24),
              heading(app.h.title),
              Tappable(
                onTap: app.openHistoryScreen,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    const AppIcon(Symbols.history_rounded, color: AppColors.wine),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(app.h.open, style: txt(16, weight: FontWeight.w600)),
                        Text(app.h.summary(app.historyRoutes.where((r) => r.completed).length, app.visitedIds.length),
                            style: txt(14, color: AppColors.inkMuted)),
                      ]),
                    ),
                    const AppIcon(Symbols.chevron_right_rounded, color: AppColors.inkMuted),
                  ]),
                ),
              ),
              const SizedBox(height: 24),
              heading(t.about),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                decoration: BoxDecoration(color: AppColors.blush, borderRadius: BorderRadius.circular(24)),
                child: Column(children: [
                  aboutRow(
                    Symbols.info_rounded,
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('TurismoApp', style: txt(16, weight: FontWeight.w600)),
                      Text(t.version, style: txt(14, height: 20 / 14)),
                    ]),
                  ),
                  aboutRow(Symbols.verified_rounded, Text(t.aboutSources, style: txt(14, height: 20 / 14))),
                  aboutRow(Symbols.photo_camera_rounded, Text(t.aboutImages, style: txt(14, height: 20 / 14))),
                ]),
              ),
              const SizedBox(height: 24),
              AppButton(
                label: t.reset,
                variant: ButtonVariant.outlined,
                icon: Symbols.restart_alt_rounded,
                onPressed: app.reset,
              ),
            ],
          ),
        ),
      ]),
    );
  }
}
