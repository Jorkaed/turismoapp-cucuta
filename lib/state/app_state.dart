import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../data/models.dart';
import '../data/sites_repository.dart';
import '../data/usage_events.dart';
import '../data/visit_history.dart';
import '../l10n/history_strings.dart';
import '../l10n/strings.dart';
import '../logic/generador_rutas.dart';

enum Mode { welcome, main, quiz, generating }

enum AppTab { home, explore, route }

sealed class AppOverlay {
  const AppOverlay();
}

class DetailOverlay extends AppOverlay {
  const DetailOverlay(this.siteId);
  final String siteId;
}

class SettingsOverlay extends AppOverlay {
  const SettingsOverlay();
}

class HistoryOverlay extends AppOverlay {
  const HistoryOverlay();
}

enum TourStatus { idle, active, done }

class Tour {
  const Tour(this.status, [this.current = 0]);
  final TourStatus status;
  final int current;
  static const idle = Tour(TourStatus.idle);
}

enum CatalogView { list, grid }

class ExploreState {
  const ExploreState({this.query = '', this.filters = const [], this.view = CatalogView.list});
  final String query;
  final List<TagId> filters;
  final CatalogView view;
  ExploreState copyWith({String? query, List<TagId>? filters, CatalogView? view}) =>
      ExploreState(query: query ?? this.query, filters: filters ?? this.filters, view: view ?? this.view);
}

class Snack {
  Snack(this.message, {this.icon, this.actionLabel, this.onAction}) : id = DateTime.now().microsecondsSinceEpoch;
  final int id;
  final String message;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;
}

/// Estado global de la app (capa de presentación ↔ lógica de negocio).
class AppState extends ChangeNotifier {
  AppState(this.repo, {this.openHistory = VisitHistory.open});

  final SitesRepository repo;

  /// Abre la base SQLite del historial (inyectable para pruebas).
  final Future<VisitHistory> Function() openHistory;
  VisitHistory? history;
  List<RouteRecord> historyRoutes = const [];
  List<VisitRecord> historyVisits = const [];
  List<BadgeRecord> historyBadges = const [];
  Set<String> visitedIds = const {};
  int? _tourRouteId;
  bool loaded = false;

  Mode mode = Mode.welcome;
  AppTab tab = AppTab.home;
  final List<AppOverlay> overlays = [];
  Lang lang = Lang.es;
  bool offline = false;
  Profile profile = Profile.demo;
  Profile draft = Profile.demo;
  int quizStep = 0;
  RouteResult? route;
  Tour tour = Tour.idle;
  ExploreState explore = const ExploreState();
  int exploreFocus = 0;
  Snack? snack;
  bool routeUnseen = false;
  bool detailCollapsed = false;
  Timer? _snackTimer;

  S get t => S.of(lang);
  HS get h => HS.of(lang);
  List<Site> get sites => repo.sites;
  GeneradorRutas get engine => GeneradorRutas(repo.sites);

  RoutePlan? get plan {
    final r = route;
    if (r == null) return null;
    return engine.buildPlan(r.stopIds, r.profile, r.start, manualIds: r.manualIds, fallback: r.fallback);
  }

  AppOverlay? get topOverlay => overlays.isEmpty ? null : overlays.last;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('lang');
    if (saved != null) lang = Lang.values.byName(saved);
    await repo.load();
    try {
      history = await openHistory();
      await history!.syncSites(repo.sites);
      await _refreshHistory();
    } catch (e) {
      debugPrint('Historial no disponible: $e');
    }
    loaded = true;
    UsageEvents.log('app_abierta');
    notifyListeners();
  }

  void setLang(Lang l) {
    lang = l;
    SharedPreferences.getInstance().then((p) => p.setString('lang', l.name));
    notifyListeners();
  }

  void setOffline(bool v) {
    offline = v;
    notifyListeners();
  }

  void notify(String message, {IconData? icon, String? actionLabel, VoidCallback? onAction}) {
    snack = Snack(message, icon: icon, actionLabel: actionLabel, onAction: onAction);
    _snackTimer?.cancel();
    _snackTimer = Timer(const Duration(milliseconds: 3200), () {
      snack = null;
      notifyListeners();
    });
    notifyListeners();
  }

  void dismissSnack() {
    snack = null;
    notifyListeners();
  }

  void goTab(AppTab next) {
    mode = Mode.main;
    overlays.clear();
    tab = next;
    if (next == AppTab.route) routeUnseen = false;
    notifyListeners();
  }

  void setTab(AppTab next) {
    tab = next;
    if (next == AppTab.route) routeUnseen = false;
    notifyListeners();
  }

  // ---- Cuestionario ----
  void openQuiz() {
    draft = route?.profile ?? profile;
    quizStep = 0;
    mode = Mode.quiz;
    notifyListeners();
  }

  void closeQuiz() {
    mode = Mode.main;
    notifyListeners();
  }

  void setDraft(Profile p) {
    draft = p;
    notifyListeners();
  }

  void quizBack() {
    if (quizStep == 0) {
      closeQuiz();
    } else {
      quizStep--;
      notifyListeners();
    }
  }

  void quizNext() {
    if (quizStep < 4) {
      quizStep++;
      notifyListeners();
    } else {
      profile = draft;
      mode = Mode.generating;
      UsageEvents.log('ruta_solicitada');
      notifyListeners();
    }
  }

  Future<LatLng> _startCoords(Profile p) async {
    if (p.start == StartPoint.parque) return GeneradorRutas.parqueSantander;
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) throw Exception('denied');
      final pos = await Geolocator.getCurrentPosition().timeout(const Duration(seconds: 6));
      return LatLng(pos.latitude, pos.longitude);
    } catch (_) {
      notify(t.locationFallback, icon: Icons.info_outline);
      return GeneradorRutas.parqueSantander;
    }
  }

  Future<void> onGenerated() async {
    final start = await _startCoords(profile);
    route = engine.generate(profile, start, at: DateTime.now());
    tour = Tour.idle;
    overlays.clear();
    tab = AppTab.route;
    mode = Mode.main;
    routeUnseen = false;
    UsageEvents.log('ruta_generada');
    notifyListeners();
  }

  // ---- Fichas ----
  void openSite(String id) {
    detailCollapsed = false;
    overlays.add(DetailOverlay(id));
    UsageEvents.log('ficha_abierta', siteId: id);
    notifyListeners();
  }

  void openSettings() {
    overlays.add(const SettingsOverlay());
    notifyListeners();
  }

  void back() {
    detailCollapsed = false;
    if (overlays.isNotEmpty) overlays.removeLast();
    notifyListeners();
  }

  void setDetailCollapsed(bool v) {
    if (v == detailCollapsed) return;
    detailCollapsed = v;
    notifyListeners();
  }

  int? stopNumberOf(String siteId) {
    final r = route;
    if (r == null || !r.stopIds.contains(siteId)) return null;
    return r.stopIds.indexOf(siteId) + 1;
  }

  void addToRoute(String id) {
    final r = route;
    if (r != null && r.stopIds.contains(id)) return;
    if (r != null && r.stopIds.length >= AppConfig.maxStops) {
      notify(h.routeFull, icon: Icons.info_outline, actionLabel: t.viewRoute, onAction: () => goTab(AppTab.route));
      return;
    }
    route = r == null ? RouteResult([id], profile, GeneradorRutas.parqueSantander, manualIds: [id]) : r.withAdded(id);
    routeUnseen = true;
    final budget = GeneradorRutas.timeBudgetMinutes[route!.profile.duration]!;
    if ((plan?.totalMinutes ?? 0) > budget) {
      notify(h.overTime(t.duration[route!.profile.duration]!),
          icon: Icons.schedule, actionLabel: t.viewRoute, onAction: () => goTab(AppTab.route));
      return;
    }
    notify(t.added(repo.byId(id).name),
        icon: Icons.check_circle, actionLabel: t.viewRoute, onAction: () => goTab(AppTab.route));
  }

  /// "Cómo llegar": indicaciones a pie en Google Maps, sin costo ni clave (RF5).
  Future<void> openDirections(String siteId) async {
    final s = repo.byId(siteId);
    notify(t.openingMaps, icon: Icons.map_outlined);
    UsageEvents.log('como_llegar', siteId: siteId);
    final uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=${s.location.latitude},${s.location.longitude}&travelmode=walking');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void setTour(Tour v) {
    tour = v;
    if (v.status == TourStatus.idle) _tourRouteId = null;
    notifyListeners();
  }

  // ---- Recorrido e historial ----
  Future<void> _refreshHistory() async {
    final hist = history;
    if (hist == null) return;
    historyRoutes = await hist.routes();
    historyVisits = await hist.visits();
    historyBadges = await hist.badges();
    visitedIds = await hist.visitedSiteIds();
  }

  /// Secreto del logo: desbloquea la insignia «Explorador curioso».
  /// Devuelve true la primera vez; solo entonces registra el evento anónimo.
  Future<bool> unlockCuriousBadge() async {
    final hist = history;
    if (hist == null) return false;
    final isNew = await hist.unlockBadge(VisitHistory.curiousBadge);
    if (isNew) {
      UsageEvents.log('secreto_encontrado');
      historyBadges = await hist.badges();
      notifyListeners();
    }
    return isNew;
  }

  /// «Iniciar recorrido»: crea la ruta en el historial.
  Future<void> startTour() async {
    tour = const Tour(TourStatus.active, 0);
    notifyListeners();
    final r = route;
    final p = plan;
    if (history != null && r != null && p != null) {
      _tourRouteId = await history!.startRoute(r.profile, p.stops.length);
    }
  }

  /// «Llegué · Siguiente parada» / «Finalizar»: registra la visita de la parada
  /// actual y avanza. En la última parada marca la ruta como completada.
  Future<void> arriveAtStop() async {
    final p = plan;
    if (p == null || tour.status != TourStatus.active || tour.current >= p.stops.length) return;
    final current = tour.current;
    final site = p.stops[current].site;
    final isLast = current == p.stops.length - 1;
    tour = isLast ? const Tour(TourStatus.done) : Tour(TourStatus.active, current + 1);
    UsageEvents.log('sitio_visitado', siteId: site.id);
    if (isLast) UsageEvents.log('ruta_completada');
    notifyListeners();
    final hist = history;
    if (hist == null) return;
    await hist.recordVisit(site.id, routeId: _tourRouteId, order: current + 1);
    if (isLast && _tourRouteId != null) await hist.completeRoute(_tourRouteId!);
    await _refreshHistory();
    notifyListeners();
  }

  void openHistoryScreen() {
    overlays.add(const HistoryOverlay());
    notifyListeners();
  }

  Future<void> clearHistory() async {
    await history?.clear();
    await _refreshHistory();
    notify(h.cleared, icon: Icons.delete_outline);
  }

  // ---- Explorar ----
  void setExplore(ExploreState s) {
    explore = s;
    notifyListeners();
  }

  void searchFromHome() {
    tab = AppTab.explore;
    exploreFocus++;
    notifyListeners();
  }

  void exploreTag(TagId tag) {
    explore = explore.copyWith(query: '', filters: [tag]);
    tab = AppTab.explore;
    notifyListeners();
  }

  void seeAll() {
    explore = explore.copyWith(query: '', filters: []);
    tab = AppTab.explore;
    notifyListeners();
  }

  void reset() {
    mode = Mode.welcome;
    tab = AppTab.home;
    overlays.clear();
    offline = false;
    profile = Profile.demo;
    draft = Profile.demo;
    quizStep = 0;
    route = null;
    tour = Tour.idle;
    _tourRouteId = null;
    explore = const ExploreState();
    snack = null;
    routeUnseen = false;
    setLang(Lang.es);
  }
}

String _strip(String v) {
  const from = 'áéíóúüñÁÉÍÓÚÜÑ';
  const to = 'aeiouunAEIOUUN';
  final b = StringBuffer();
  for (final ch in v.split('')) {
    final i = from.indexOf(ch);
    b.write(i >= 0 ? to[i] : ch);
  }
  return b.toString().toLowerCase();
}

/// Búsqueda por nombre o etiqueta, en cualquiera de los dos idiomas.
bool matchesSearch(Site site, String query) {
  final q = _strip(query.trim());
  if (q.isEmpty) return true;
  final labels = site.tags.expand((t) => [S.es.tags[t]!, S.en.tags[t]!]);
  final hay = _strip([site.name, ...labels].join(' '));
  return q.split(RegExp(r'\s+')).every(hay.contains);
}
