import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:turismo_app/config/app_config.dart';
import 'package:turismo_app/data/models.dart';
import 'package:turismo_app/logic/generador_rutas.dart';

void main() {
  final json = jsonDecode(File('assets/data/sitios.json').readAsStringSync()) as Map<String, dynamic>;
  final catalog = (json['sitios'] as List).map((e) => Site.fromJson(e as Map<String, dynamic>)).toList();
  final engine = GeneradorRutas(catalog);
  final start = GeneradorRutas.parqueSantander;

  test('Haversine: 1 grado de latitud ≈ 111 km', () {
    final d = GeneradorRutas.haversineMeters(const LatLng(0, 0), const LatLng(1, 0));
    expect(d, closeTo(111195, 200));
  });

  test('Caso de demostración: historia + arquitectura, 2 h, desde el Parque Santander', () {
    final r = engine.generate(Profile.demo, start);
    final plan = engine.buildPlan(r.stopIds, Profile.demo, start);
    expect(r.fallback, isFalse);
    expect(plan.stops, isNotEmpty);
    expect(plan.stops.length, lessThanOrEqualTo(AppConfig.maxStops));
    expect(plan.totalMinutes, lessThanOrEqualTo(120));
    for (final s in plan.stops) {
      expect(s.matchedTags, isNotEmpty, reason: '${s.site.id} debe coincidir con algún interés');
    }
  });

  test('Determinista: la misma entrada produce siempre la misma ruta', () {
    final a = engine.generate(Profile.demo, start).stopIds;
    final b = engine.generate(Profile.demo, start).stopIds;
    expect(a, b);
  });

  test('Respeta el tiempo disponible para todos los perfiles', () {
    for (final d in TimeBudget.values) {
      for (final p in Pace.values) {
        for (final c in Companion.values) {
          final profile = Profile(interests: TagId.values, duration: d, companion: c, pace: p, start: StartPoint.parque);
          final r = engine.generate(profile, start);
          final plan = engine.buildPlan(r.stopIds, profile, start);
          if (!r.fallback) {
            expect(plan.totalMinutes, lessThanOrEqualTo(GeneradorRutas.timeBudgetMinutes[d]!));
          }
          expect(plan.stops.length, inInclusiveRange(1, AppConfig.maxStops));
        }
      }
    }
  });

  test('Solo usa sitios del catálogo', () {
    final ids = catalog.map((s) => s.id).toSet();
    final r = engine.generate(Profile.demo.copyWith(duration: TimeBudget.half), start);
    expect(ids.containsAll(r.stopIds), isTrue);
  });
}

