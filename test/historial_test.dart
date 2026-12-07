import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:turismo_app/config/app_config.dart';
import 'package:turismo_app/data/models.dart';
import 'package:turismo_app/data/sites_repository.dart';
import 'package:turismo_app/data/visit_history.dart';
import 'package:turismo_app/logic/generador_rutas.dart';
import 'package:turismo_app/state/app_state.dart';

List<Site> loadCatalog() {
  final json = jsonDecode(File('assets/data/sitios.json').readAsStringSync()) as Map<String, dynamic>;
  return (json['sitios'] as List).map((e) => Site.fromJson(e as Map<String, dynamic>)).toList();
}

/// Base en memoria, vacía en cada prueba (SQLite FFI comparte la instancia en memoria).
Future<VisitHistory> memoryHistory() async {
  final h = await VisitHistory.open(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
  await h.clear();
  return h;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  group('Catálogo', () {
    test('Cada sitio tiene historia, fuente, fecha de consulta e imagen con crédito', () {
      for (final s in loadCatalog()) {
        expect(s.history, isNotNull, reason: s.id);
        expect(s.source, isNotNull, reason: s.id);
        expect(s.consultedOn, isNotNull, reason: s.id);
        expect(s.imageCredit, isNotNull, reason: s.id);
        expect(s.image, startsWith('https://'), reason: s.id);
      }
    });
  });

  group('Horarios de apertura en el motor', () {
    final catalog = loadCatalog();
    final start = GeneradorRutas.parqueSantander;
    const profile = Profile(
      interests: [TagId.cultura],
      duration: TimeBudget.half,
      companion: Companion.solo,
      pace: Pace.moderado,
      start: StartPoint.parque,
    );
    // Copia del catálogo en la que la biblioteca solo abre de lunes a viernes, 8:00–12:00.
    final withHours = [
      for (final s in catalog)
        if (s.id == 'biblioteca-julio-perez-ferrero')
          Site.fromJson({
            'id': s.id,
            'nombre': s.name,
            'etiquetas': s.tags.map((t) => t.name).toList(),
            'imagen': s.image,
            'imagenAlt': s.imageAlt.toJson(),
            'descripcion': s.description.toJson(),
            'duracionVisita': s.visitMinutes,
            'ubicacion': {'lat': s.location.latitude, 'lng': s.location.longitude},
            'horarioApertura': {'dias': [1, 2, 3, 4, 5], 'abre': '08:00', 'cierra': '12:00'},
          })
        else
          s,
    ];
    final engine = GeneradorRutas(withHours);

    test('OpeningHours.allowsVisit respeta día y franja', () {
      final h = OpeningHours.fromJson({'dias': [1, 2, 3, 4, 5], 'abre': '08:00', 'cierra': '12:00'});
      expect(h.allowsVisit(DateTime(2026, 12, 7, 9), 30), isTrue); // lunes
      expect(h.allowsVisit(DateTime(2026, 12, 7, 11, 45), 30), isFalse); // se pasa del cierre
      expect(h.allowsVisit(DateTime(2026, 12, 6, 9), 30), isFalse); // sábado
    });

    test('Incluye el sitio si está abierto a la hora de llegada', () {
      final r = engine.generate(profile, start, at: DateTime(2026, 12, 7, 9)); // lunes 9:00
      expect(r.stopIds, contains('biblioteca-julio-perez-ferrero'));
    });

    test('Lo descarta si estaría cerrado', () {
      final r = engine.generate(profile, start, at: DateTime(2026, 12, 6, 9)); // sábado
      expect(r.stopIds, isNot(contains('biblioteca-julio-perez-ferrero')));
      final plan = engine.buildPlan(r.stopIds, profile, start);
      expect(GeneradorRutas.fitsOpeningHours(plan, DateTime(2026, 12, 6, 9)), isTrue);
    });

    test('Sin hora de inicio el motor ignora los horarios (determinista)', () {
      final a = engine.generate(profile, start).stopIds;
      expect(a, contains('biblioteca-julio-perez-ferrero'));
    });
  });

  group('Historial SQLite', () {
    test('Registra ruta, visitas y ruta completada con sus relaciones', () async {
      final h = await memoryHistory();
      await h.syncSites(loadCatalog());
      final routeId = await h.startRoute(Profile.demo, 2, at: DateTime(2026, 12, 6, 10));
      await h.recordVisit('catedral-san-jose', routeId: routeId, order: 1, at: DateTime(2026, 12, 6, 10, 20));
      await h.recordVisit('torre-del-reloj', routeId: routeId, order: 2, at: DateTime(2026, 12, 6, 10, 50));
      await h.completeRoute(routeId, at: DateTime(2026, 12, 6, 11));

      final routes = await h.routes();
      expect(routes, hasLength(1));
      expect(routes.first.completed, isTrue);
      expect(routes.first.visitedStops, 2);
      expect(routes.first.interests, Profile.demo.interests);

      final visits = await h.visits();
      expect(visits.map((v) => v.siteId), ['torre-del-reloj', 'catedral-san-jose']);
      expect(visits.first.siteName, 'Torre del Reloj');
      expect(await h.visitedSiteIds(), {'catedral-san-jose', 'torre-del-reloj'});

      await h.clear();
      expect(await h.visits(), isEmpty);
      expect(await h.routes(), isEmpty);
      await h.close();
    });

    test('La clave foránea impide registrar un sitio que no existe', () async {
      final h = await memoryHistory();
      await h.syncSites(loadCatalog());
      expect(() => h.recordVisit('sitio-inexistente'), throwsA(isA<DatabaseException>()));
      await h.close();
    });
  });

  group('AppState: recorrido → historial', () {
    late AppState app;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      app = AppState(SitesRepository(), openHistory: memoryHistory);
      await app.init();
      app.route = app.engine.generate(Profile.demo, GeneradorRutas.parqueSantander);
    });

    test('«Llegué» en cada parada guarda visitas y completa la ruta', () async {
      final stops = app.plan!.stops.length;
      await app.startTour();
      for (var i = 0; i < stops; i++) {
        await app.arriveAtStop();
      }
      expect(app.tour.status, TourStatus.done);
      expect(app.historyVisits, hasLength(stops));
      expect(app.historyRoutes.single.completed, isTrue);
      expect(app.visitedIds, app.route!.stopIds.toSet());
    });

    test('Terminar antes deja la ruta sin completar', () async {
      await app.startTour();
      await app.arriveAtStop();
      app.setTour(Tour.idle);
      expect(app.historyRoutes.single.completed, isFalse);
      expect(app.historyRoutes.single.visitedStops, 1);
    });

    test('«Agregar a mi ruta» no supera el máximo de paradas', () {
      app.route = RouteResult(const [], Profile.demo, const LatLng(7.88912, -72.50468));
      for (final s in app.sites) {
        app.addToRoute(s.id);
      }
      expect(app.route!.stopIds.length, lessThanOrEqualTo(AppConfig.maxStops));
    });
  });

  group('Insignias', () {
    test('El secreto del logo se desbloquea una sola vez y sobrevive a «Borrar historial»', () async {
      final h = await memoryHistory();
      final first = await h.unlockBadge(VisitHistory.curiousBadge, at: DateTime(2026, 12, 6, 10));
      final again = await h.unlockBadge(VisitHistory.curiousBadge);
      await h.clear();
      final badges = await h.badges();
      expect(first || badges.isNotEmpty, isTrue);
      expect(again, isFalse);
      expect(badges.single.id, VisitHistory.curiousBadge);
    });
  });
}