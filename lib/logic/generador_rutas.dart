import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

import '../config/app_config.dart';
import '../data/models.dart';

/// Motor GeneradorRutas: determinista y trazable (la misma entrada produce
/// siempre la misma ruta) y solo con sitios del catálogo verificado.
///
/// Cuatro pasos (libro, figura 2):
///  1. Perfil del visitante (5 preguntas cerradas).
///  2. Pesos por etiqueta: reglas que traducen las respuestas.
///  3. Selección con restricciones: tiempo disponible, horarios de apertura
///     (si se conoce la hora de inicio) y máximo 6 paradas.
///  4. Ruta explicada: orden por vecino más cercano y "por qué te la sugerimos".
///
/// La distancia se estima con Haversine × 1,3 (aproxima el recorrido por calles)
/// a 4,5 km/h (75 m/min); con niños se asume 3,6 km/h (60 m/min).
class GeneradorRutas {
  const GeneradorRutas(this.catalog);

  final List<Site> catalog;

  static const streetFactor = 1.3;
  static const walkMetersPerMinute = 75.0; // 4,5 km/h
  static const familyMetersPerMinute = 60.0; // 3,6 km/h

  static const timeBudgetMinutes = {
    TimeBudget.h1: 60,
    TimeBudget.h2: 120,
    TimeBudget.h3: 180,
    TimeBudget.half: 240,
  };

  static const _paceFactor = {Pace.tranquilo: 1.25, Pace.moderado: 1.0, Pace.intenso: 0.75};

  /// Coordenadas del Parque Santander (punto de partida por defecto).
  static final parqueSantander = LatLng(7.88912, -72.50468);

  Site _site(String id) => catalog.firstWhere((s) => s.id == id);

  // ---------- Distancias ----------

  static double haversineMeters(LatLng a, LatLng b) {
    const r = 6371000.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(b.latitude - a.latitude);
    final dLng = rad(b.longitude - a.longitude);
    final h = math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(a.latitude)) * math.cos(rad(b.latitude)) * math.pow(math.sin(dLng / 2), 2);
    return 2 * r * math.asin(math.sqrt(h));
  }

  /// Distancia a pie estimada, redondeada a 10 m.
  static int walkingMeters(LatLng a, LatLng b) => ((haversineMeters(a, b) * streetFactor) / 10).round() * 10;

  static Walk walk(int meters, Profile p) {
    final speed = p.companion == Companion.familia ? familyMetersPerMinute : walkMetersPerMinute;
    return Walk(meters, meters == 0 ? 0 : (meters / speed).ceil());
  }

  static int visitMinutesFor(Site s, Pace pace) =>
      math.max(10, ((s.visitMinutes * _paceFactor[pace]!) / 5).round() * 5);

  // ---------- Paso 2: pesos por etiqueta ----------

  /// Reglas que traducen las respuestas del perfil en pesos por etiqueta.
  static Map<TagId, double> tagWeights(Profile p) {
    final w = {for (final t in TagId.values) t: 0.0};
    for (final t in p.interests) {
      w[t] = 1.0;
    }
    // Reglas complementarias (solo desempatan; no agregan sitios fuera de los intereses).
    if (p.companion == Companion.familia) w[TagId.naturaleza] = w[TagId.naturaleza]! + 0.25;
    if (p.companion == Companion.amigos || p.companion == Companion.pareja) {
      w[TagId.cultura] = w[TagId.cultura]! + 0.1;
    }
    return w;
  }

  static double score(Site s, Profile p, Map<TagId, double> w) {
    if (!s.tags.any(p.interests.contains)) return 0;
    return s.tags.fold(0.0, (sum, t) => sum + w[t]!);
  }

  // ---------- Paso 4: orden ----------

  List<String> _orderByProximity(List<String> ids, LatLng start) {
    final remaining = [...ids];
    final ordered = <String>[];
    var cursor = start;
    while (remaining.isNotEmpty) {
      remaining.sort((a, b) {
        final c = walkingMeters(cursor, _site(a).location).compareTo(walkingMeters(cursor, _site(b).location));
        return c != 0 ? c : a.compareTo(b);
      });
      final next = remaining.removeAt(0);
      ordered.add(next);
      cursor = _site(next).location;
    }
    return ordered;
  }

  /// Calcula tiempos y distancias de una secuencia de paradas.
  RoutePlan buildPlan(List<String> stopIds, Profile profile, LatLng start,
      {List<String> manualIds = const [], bool fallback = false}) {
    final stops = <RouteStop>[];
    for (var i = 0; i < stopIds.length; i++) {
      final site = _site(stopIds[i]);
      final next = i + 1 < stopIds.length ? _site(stopIds[i + 1]) : null;
      stops.add(RouteStop(
        site: site,
        index: i,
        visitMinutes: visitMinutesFor(site, profile.pace),
        matchedTags: TagId.values.where((t) => site.tags.contains(t) && profile.interests.contains(t)).toList(),
        manual: manualIds.contains(site.id),
        walkToNext: next == null ? null : walk(walkingMeters(site.location, next.location), profile),
      ));
    }
    Walk? walkToFirst;
    if (stops.isNotEmpty) {
      final w = walk(walkingMeters(start, stops.first.site.location), profile);
      if (w.meters > 30) walkToFirst = w;
    }
    final legs = [?walkToFirst, ...stops.map((s) => s.walkToNext).whereType<Walk>()];
    return RoutePlan(
      start: profile.start,
      startCoords: start,
      walkToFirst: walkToFirst,
      stops: stops,
      totalMinutes:
          stops.fold(0, (s, x) => s + x.visitMinutes) + legs.fold(0, (s, l) => s + l.minutes),
      totalMeters: legs.fold(0, (s, l) => s + l.meters),
      fallback: fallback,
    );
  }

  /// Comprueba que cada parada esté abierta durante toda su visita si el
  /// recorrido empieza en [at]. Los sitios sin horario estructurado se
  /// consideran abiertos.
  static bool fitsOpeningHours(RoutePlan plan, DateTime at) {
    var t = at.add(Duration(minutes: plan.walkToFirst?.minutes ?? 0));
    for (final stop in plan.stops) {
      final hours = stop.site.openingHours;
      if (hours != null && !hours.allowsVisit(t, stop.visitMinutes)) return false;
      t = t.add(Duration(minutes: stop.visitMinutes + (stop.walkToNext?.minutes ?? 0)));
    }
    return true;
  }

  /// Pasos 2 y 3: elige los sitios más pertinentes que caben en el tiempo
  /// disponible y los ordena como un recorrido a pie desde el punto de partida.
  ///
  /// Si se indica [at] (hora de inicio), descarta combinaciones en las que
  /// algún sitio estaría cerrado al llegar. Sin [at] el resultado depende solo
  /// del perfil y del punto de partida (determinista).
  RouteResult generate(Profile profile, LatLng start, {DateTime? at}) {
    final budget = timeBudgetMinutes[profile.duration]!;
    final w = tagWeights(profile);

    int dist(Site s) => walkingMeters(start, s.location);
    final candidates = catalog.where((s) => score(s, profile, w) > 0).toList()
      ..sort((a, b) {
        final c = score(b, profile, w).compareTo(score(a, profile, w));
        if (c != 0) return c;
        final d = dist(a).compareTo(dist(b));
        return d != 0 ? d : a.id.compareTo(b.id);
      });

    final chosen = _fill(candidates, profile, start, budget, at);
    if (chosen.isNotEmpty) return RouteResult(chosen, profile, start, fallback: false);

    // Sin sitios que quepan: ruta general con los sitios más representativos.
    final representative = [...catalog]
      ..sort((a, b) {
        final c = b.tags.length.compareTo(a.tags.length);
        if (c != 0) return c;
        final d = dist(a).compareTo(dist(b));
        return d != 0 ? d : a.id.compareTo(b.id);
      });
    var general = _fill(representative, profile, start, budget, at);
    if (general.isEmpty && representative.isNotEmpty) {
      general = [(representative.toList()..sort((a, b) => dist(a).compareTo(dist(b)))).first.id];
    }
    return RouteResult(general, profile, start, fallback: true);
  }

  List<String> _fill(List<Site> ordered, Profile profile, LatLng start, int budget, DateTime? at) {
    var chosen = <String>[];
    for (final site in ordered) {
      if (chosen.length >= AppConfig.maxStops) break;
      final attempt = _orderByProximity([...chosen, site.id], start);
      final plan = buildPlan(attempt, profile, start);
      if (plan.totalMinutes <= budget && (at == null || fitsOpeningHours(plan, at))) chosen = attempt;
    }
    return chosen;
  }
}

class Walk {
  const Walk(this.meters, this.minutes);
  final int meters;
  final int minutes;
}

class RouteStop {
  const RouteStop({
    required this.site,
    required this.index,
    required this.visitMinutes,
    required this.matchedTags,
    required this.manual,
    required this.walkToNext,
  });
  final Site site;
  final int index;
  final int visitMinutes;
  final List<TagId> matchedTags;
  final bool manual;
  final Walk? walkToNext;
}

class RoutePlan {
  const RoutePlan({
    required this.start,
    required this.startCoords,
    required this.walkToFirst,
    required this.stops,
    required this.totalMinutes,
    required this.totalMeters,
    required this.fallback,
  });
  final StartPoint start;
  final LatLng startCoords;
  final Walk? walkToFirst;
  final List<RouteStop> stops;
  final int totalMinutes;
  final int totalMeters;
  final bool fallback;
}

/// Estado persistible de una ruta generada.
class RouteResult {
  RouteResult(this.stopIds, this.profile, this.start, {this.manualIds = const [], this.fallback = false});
  final List<String> stopIds;
  final List<String> manualIds;
  final Profile profile;
  final LatLng start;
  final bool fallback;

  RouteResult withAdded(String id) => RouteResult([...stopIds, id], profile, start,
      manualIds: [...manualIds, id], fallback: fallback);
}
