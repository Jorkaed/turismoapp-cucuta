import 'package:flutter/material.dart';

import 'state/app_scope.dart';
import 'state/app_state.dart';
import 'screens/explore.dart';
import 'screens/history.dart';
import 'screens/generating.dart';
import 'screens/home.dart';
import 'screens/my_route.dart';
import 'screens/quiz.dart';
import 'screens/settings.dart';
import 'screens/site_detail.dart';
import 'screens/welcome.dart';
import 'theme/app_theme.dart';
import 'theme/colors.dart';
import 'widgets/anim.dart';
import 'widgets/bottom_nav.dart';
import 'widgets/logo.dart';
import 'widgets/phone_frame.dart';
import 'widgets/ui.dart';

class TurismoApp extends StatelessWidget {
  const TurismoApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'TurismoApp · Patrimonio de Cúcuta',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const _Root(),
      ),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final lightStatus = app.mode == Mode.generating ||
        (app.mode == Mode.main && app.topOverlay is DetailOverlay && !app.detailCollapsed);
    return Scaffold(
      backgroundColor: Colors.white,
      body: PhoneFrame(
        lightStatus: lightStatus,
        child: app.loaded ? const _Shell() : const _Splash(),
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) => const ColoredBox(
        color: Colors.white,
        child: Center(child: LogoMark(size: 72)),
      );
}

class _Shell extends StatelessWidget {
  const _Shell();

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final pad = MediaQuery.paddingOf(context);

    Widget tabScreen() => switch (app.tab) {
          AppTab.home => const HomeScreen(),
          AppTab.explore => const ExploreScreen(),
          AppTab.route => const MyRouteScreen(),
        };

    final snack = app.snack;
    final snackBottom = app.mode == Mode.main && app.topOverlay == null
        ? pad.bottom + 92
        : app.mode == Mode.main && app.topOverlay is DetailOverlay
            ? pad.bottom + 90
            : pad.bottom + 16;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (app.overlays.isNotEmpty) {
          app.back();
        } else if (app.mode == Mode.quiz) {
          app.quizBack();
        } else if (app.mode == Mode.main && app.tab != AppTab.home) {
          app.goTab(AppTab.home);
        }
      },
      child: Stack(children: [
        if (app.mode == Mode.welcome) const Positioned.fill(child: ScreenIn(key: ValueKey('welcome'), child: WelcomeScreen())),
        if (app.mode == Mode.quiz) const Positioned.fill(child: ScreenIn(key: ValueKey('quiz'), child: QuizScreen())),
        if (app.mode == Mode.generating)
          const Positioned.fill(child: ScreenIn(key: ValueKey('generating'), child: GeneratingScreen())),
        if (app.mode == Mode.main) ...[
          Positioned.fill(child: ScreenIn(key: ValueKey('tab-${app.tab}'), child: tabScreen())),
          const Positioned(left: 0, right: 0, bottom: 0, child: BottomNav()),
          for (final (i, o) in app.overlays.indexed)
            Positioned.fill(
              child: ScreenIn(
                key: ValueKey('overlay-$i-${switch (o) { DetailOverlay(:final siteId) => siteId, SettingsOverlay() => 'settings', HistoryOverlay() => 'history' }}'),
                dx: 28,
                dy: 0,
                ms: 320,
                child: ColoredBox(
                  color: Colors.white,
                  child: switch (o) {
                    DetailOverlay(:final siteId) => SiteDetailScreen(siteId: siteId),
                    SettingsOverlay() => const SettingsScreen(),
                    HistoryOverlay() => const HistoryScreen(),
                  },
                ),
              ),
            ),
        ],
        if (snack != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: snackBottom,
            child: ScreenIn(
              key: ValueKey(snack.id),
              dy: 12,
              ms: 240,
              child: Material(
                color: AppColors.snackBackground,
                elevation: 6,
                borderRadius: BorderRadius.circular(12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                    child: Row(children: [
                      if (snack.icon != null) ...[
                        AppIcon(snack.icon!, size: 20, color: AppColors.gold),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Text(snack.message, style: txt(15, color: AppColors.snackForeground, height: 20 / 15)),
                      ),
                      if (snack.actionLabel != null)
                        TextButton(
                          onPressed: () {
                            snack.onAction?.call();
                            app.dismissSnack();
                          },
                          style: TextButton.styleFrom(shape: const StadiumBorder()),
                          child: Text(snack.actionLabel!,
                              style: txt(15, weight: FontWeight.w600, color: AppColors.snackAction)),
                        ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}
