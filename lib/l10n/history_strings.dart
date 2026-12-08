// Textos del historial de visitas y de los avisos de la ruta, en español e inglés (RF6).
import 'strings.dart';

class HS {
  const HS._(this.lang);
  final Lang lang;

  static HS of(Lang lang) => lang == Lang.es ? es : en;
  static const es = HS._(Lang.es);
  static const en = HS._(Lang.en);

  bool get _es => lang == Lang.es;

  String get title => _es ? 'Historial' : 'History';
  String get open => _es ? 'Ver historial' : 'View history';
  String get subtitle => _es
      ? 'Se guarda solo en este teléfono. No requiere cuenta ni conexión.'
      : 'Stored only on this phone. No account or connection needed.';
  String get routes => _es ? 'Rutas' : 'Routes';
  String get visitedSites => _es ? 'Sitios visitados' : 'Visited sites';
  String get emptyTitle => _es ? 'Aún no hay visitas' : 'No visits yet';
  String get emptyText => _es
      ? 'Inicia el recorrido en «Mi ruta» y pulsa «Llegué» en cada parada para registrarla aquí.'
      : 'Start the tour in “My route” and tap “I’m here” at each stop to record it here.';
  String get completed => _es ? 'Completada' : 'Completed';
  String get unfinished => _es ? 'Sin terminar' : 'Unfinished';
  String get clear => _es ? 'Borrar historial' : 'Clear history';
  String get cleared => _es ? 'Historial borrado' : 'History cleared';
  String get clearConfirmTitle => _es ? '¿Borrar historial?' : 'Clear history?';
  String get clearConfirmText => _es
      ? 'Se borrarán todas las rutas y los sitios visitados guardados en este teléfono. Esta acción no se puede deshacer. Las insignias se conservan.'
      : 'All routes and visited sites saved on this phone will be deleted. This cannot be undone. Badges are kept.';
  String get clearConfirmCancel => _es ? 'Cancelar' : 'Cancel';
  String get clearConfirmOk => _es ? 'Borrar' : 'Clear';
  String get visitedBadge => _es ? 'Visitado' : 'Visited';
  String get unavailable =>
      _es ? 'El historial no está disponible en este dispositivo.' : 'History is not available on this device.';

  String stopsOf(int visited, int planned) =>
      _es ? '$visited de $planned paradas visitadas' : '$visited of $planned stops visited';
  String summary(int routes, int sites) => _es
      ? '$routes ${routes == 1 ? 'ruta completada' : 'rutas completadas'} · $sites ${sites == 1 ? 'sitio' : 'sitios'}'
      : '$routes ${routes == 1 ? 'route completed' : 'routes completed'} · $sites ${sites == 1 ? 'site' : 'sites'}';
  String visitedTimes(int n) => _es ? (n == 1 ? 'Visitado 1 vez' : 'Visitado $n veces') : (n == 1 ? 'Visited once' : 'Visited $n times');

  String arrived(String name) => _es ? 'Visita registrada: $name' : 'Visit recorded: $name';
  String get routeFull => _es
      ? 'Tu ruta ya tiene el máximo de paradas'
      : 'Your route already has the maximum number of stops';
  String overTime(String duration) => _es
      ? 'Agregado. Ojo: la ruta ya supera tu tiempo disponible ($duration)'
      : 'Added. Note: the route now exceeds your available time ($duration)';
  // ---- Secreto del logo e insignias ----
  String get badges => _es ? 'Insignias' : 'Badges';
  String get curiousName => _es ? 'Explorador curioso' : 'Curious explorer';
  String get curiousRibbon => _es ? 'EXPLORADOR CURIOSO' : 'CURIOUS EXPLORER';
  String get curiousHow => _es ? 'Encontraste el secreto del logo' : 'You found the logo’s secret';
  String get secretTitle => _es ? '¡Eres curioso! 🧭' : 'You’re curious! 🧭';
  String get secretUnlocked => _es
      ? 'Desbloqueaste la insignia «Explorador curioso».'
      : 'You unlocked the “Curious explorer” badge.';
  String get secretAgain => _es
      ? 'Ya tienes la insignia «Explorador curioso». Está en tu historial.'
      : 'You already have the “Curious explorer” badge. It’s in your history.';
  String get didYouKnow => _es ? '¿Sabías que…?' : 'Did you know…?';
  String get secretFact => _es
      ? 'El 18 de mayo de 1875 un sismo de magnitud 6,8 destruyó casi toda Cúcuta. Cerca de los ríos '
          'Pamplonita y Táchira se abrieron grietas de 2 a 3 metros de profundidad de las que brotó agua '
          'negra. La magnitud se calculó 150 años después, con las cartas de los sobrevivientes.'
      : 'On 18 May 1875 a magnitude 6.8 earthquake destroyed almost all of Cúcuta. Near the Pamplonita '
          'and Táchira rivers, cracks 2 to 3 metres deep opened and black water gushed out. The magnitude '
          'was calculated 150 years later, from survivors’ letters.';
  String get secretSource =>
      _es ? 'Fuente: Servicio Geológico Colombiano (2025)' : 'Source: Colombian Geological Survey (2025)';
  String get secretOk => _es ? '¡Genial!' : 'Awesome!';

  String imageCredit(String credit) => _es ? 'Imagen: $credit' : 'Image: $credit';

  static const _mEs = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];
  static const _mEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  String dateTime(DateTime d) {
    final m = (_es ? _mEs : _mEn)[d.month - 1];
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return _es ? '${d.day} $m ${d.year} · $hh:$mm' : '$m ${d.day}, ${d.year} · $hh:$mm';
  }
}
