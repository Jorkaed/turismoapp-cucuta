import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:turismo_app/data/models.dart';
import 'package:turismo_app/data/sites_repository.dart';
import 'package:turismo_app/data/visit_history.dart';
import 'package:turismo_app/logic/generador_rutas.dart';
import 'package:turismo_app/screens/history.dart';
import 'package:turismo_app/state/app_scope.dart';
import 'package:turismo_app/state/app_state.dart';

void main() {
  sqfliteFfiInit();

  testWidgets('La pantalla Historial muestra rutas y sitios visitados', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final app = AppState(SitesRepository(), openHistory: () async {
      final h = await VisitHistory.open(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
      await h.clear();
      return h;
    });
    await tester.runAsync(() async {
      await app.init();
      app.route = app.engine.generate(Profile.demo, GeneradorRutas.parqueSantander);
      await app.startTour();
      await app.arriveAtStop();
    });
    final firstStop = app.historyVisits.first.siteName;

    await tester.pumpWidget(AppScope(state: app, child: const MaterialApp(home: Scaffold(body: HistoryScreen()))));
    await tester.pump();

    expect(find.text('Historial'), findsOneWidget);
    expect(find.text(firstStop), findsOneWidget);
    expect(find.text('Sin terminar'), findsOneWidget);
  });
}
