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

  testWidgets('Borrar historial pide confirmación antes de borrar', (tester) async {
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

    await tester.pumpWidget(AppScope(state: app, child: const MaterialApp(home: Scaffold(body: HistoryScreen()))));
    await tester.pump();

    // Cancelar no borra nada.
    await tester.tap(find.byTooltip('Borrar historial'));
    await tester.pumpAndSettle();
    expect(find.text('¿Borrar historial?'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Borrar historial?'), findsNothing);
    expect(app.historyVisits, isNotEmpty);

    // Confirmar sí borra.
    await tester.tap(find.byTooltip('Borrar historial'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Borrar'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 20 && app.historyVisits.isNotEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    expect(app.historyVisits, isEmpty);
    expect(app.historyRoutes, isEmpty);
    // Deja vencer el aviso «Historial borrado».
    await tester.pump(const Duration(seconds: 10));
  });
}
