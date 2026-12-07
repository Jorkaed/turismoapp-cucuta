import 'package:flutter/widgets.dart';

import '../l10n/strings.dart';
import 'app_state.dart';

/// Expone el [AppState] al árbol de widgets.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

extension AppContext on BuildContext {
  AppState get app => AppScope.of(this);
  S get t => AppScope.of(this).t;
}
