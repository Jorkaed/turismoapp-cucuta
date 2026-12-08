// Textos de la aplicación en español e inglés (RF6), tomados del prototipo de Figma.
import '../data/models.dart';

enum Lang { es, en }

String _plural(int n, String one, String many) => n == 1 ? one : many;

class S {
  const S._({
    required this.lang,
    required this.locale,
    required this.back,
    required this.settings,
    required this.offlineBanner,
    required this.offline,
    required this.directions,
    required this.navHome,
    required this.navExplore,
    required this.navRoute,
    required this.tags,
    required this.duration,
    required this.companion,
    required this.pace,
    required this.paceDescription,
    required this.start,
    required this.startDescription,
    required this.welcomeTagline,
    required this.welcomeFeatures,
    required this.welcomeStart,
    required this.homeHello,
    required this.homeTitle,
    required this.homeSearch,
    required this.homeFeaturedBadge,
    required this.homeFeaturedTitle,
    required this.homeFeaturedText,
    required this.createRoute,
    required this.routeReady,
    required this.routeShort,
    required this.byTheme,
    required this.featuredSites,
    required this.seeAll,
    required this.sourcedTitle,
    required this.sourcedText,
    required this.quizTitle,
    required this.stepOf,
    required this.question,
    required this.questions,
    required this.multiHelper,
    required this.singleHelper,
    required this.profileSummary,
    required this.needInterest,
    required this.quizBack,
    required this.quizNext,
    required this.generate,
    required this.genTitle,
    required this.genSubtitle,
    required this.genInterests,
    required this.genFitting,
    required this.genOrdering,
    required this.genYourLocation,
    required this.routeTitle,
    required this.emptyTitle,
    required this.emptyText,
    required this.mapCredit,
    required this.routeHeading,
    required this.routeSummary,
    required this.startTour,
    required this.adjustProfile,
    required this.inProgress,
    required this.endTour,
    required this.finishTour,
    required this.nextStop,
    required this.completed,
    required this.visited,
    required this.repeat,
    required this.stops,
    required this.startPoint,
    required this.walkToFirst,
    required this.stop,
    required this.visit,
    required this.walkMinutes,
    required this.walkRest,
    required this.lastStop,
    required this.addedByYou,
    required this.suggested,
    required this.fallbackNotice,
    required this.disclaimer,
    required this.mapYourLocation,
    required this.mapStart,
    required this.referenceImage,
    required this.stopOfRoute,
    required this.history,
    required this.hours,
    required this.address,
    required this.historyPlaceholder,
    required this.hoursPlaceholder,
    required this.addressPlaceholder,
    required this.source,
    required this.sourcePlaceholder,
    required this.consulted,
    required this.inMyRoute,
    required this.addToRoute,
    required this.exploreTitle,
    required this.listView,
    required this.gridView,
    required this.searchPlaceholder,
    required this.clearSearch,
    required this.count,
    required this.savedOnPhone,
    required this.clear,
    required this.noResults,
    required this.noResultsText,
    required this.clearFilters,
    required this.inYourRoute,
    required this.saved,
    required this.settingsTitle,
    required this.language,
    required this.languageHelp,
    required this.connection,
    required this.simulateOffline,
    required this.simulateOfflineText,
    required this.savedInfo,
    required this.savedCount,
    required this.about,
    required this.version,
    required this.aboutSources,
    required this.aboutImages,
    required this.reset,
    required this.openingMaps,
    required this.added,
    required this.viewRoute,
    required this.locationFallback,
  });

  final Lang lang;
  final String locale;
  final String back, settings, offlineBanner, offline, directions;
  final String navHome, navExplore, navRoute;
  final Map<TagId, String> tags;
  final Map<TimeBudget, String> duration;
  final Map<Companion, String> companion;
  final Map<Pace, String> pace;
  final Map<Pace, String> paceDescription;
  final Map<StartPoint, String> start;
  final Map<StartPoint, String> startDescription;
  final String welcomeTagline;
  final List<String> welcomeFeatures;
  final String welcomeStart;
  final String homeHello, homeTitle, homeSearch, homeFeaturedBadge, homeFeaturedTitle, homeFeaturedText;
  final String createRoute, routeReady;
  final String Function(int stops, String duration) routeShort;
  final String byTheme, featuredSites, seeAll, sourcedTitle, sourcedText;
  final String quizTitle;
  final String Function(int step, int total) stepOf;
  final String Function(int n) question;
  final List<String> questions;
  final String multiHelper, singleHelper, profileSummary, needInterest, quizBack, quizNext, generate;
  final String genTitle, genSubtitle;
  final String Function(String list) genInterests;
  final String Function(String duration, String pace) genFitting;
  final String Function(String from) genOrdering;
  final String genYourLocation;
  final String routeTitle, emptyTitle, emptyText, mapCredit, routeHeading;
  final String Function(int stops, String duration, String distance) routeSummary;
  final String startTour, adjustProfile;
  final String Function(int stop, int total) inProgress;
  final String endTour, finishTour, nextStop, completed;
  final String Function(int n) visited;
  final String repeat, stops, startPoint;
  final String Function(int minutes, String distance) walkToFirst;
  final String Function(int n) stop;
  final String visit;
  final String Function(int minutes) walkMinutes;
  final String Function(String distance) walkRest;
  final String lastStop, addedByYou;
  final String Function(String tags) suggested;
  final String fallbackNotice, disclaimer;
  final String mapYourLocation, mapStart;
  final String referenceImage;
  final String Function(int n) stopOfRoute;
  final String history, hours, address, historyPlaceholder, hoursPlaceholder, addressPlaceholder;
  final String source, sourcePlaceholder;
  final String Function(DateTime date) consulted;
  final String inMyRoute, addToRoute;
  final String exploreTitle, listView, gridView, searchPlaceholder, clearSearch;
  final String Function(int n) count;
  final String savedOnPhone, clear, noResults, noResultsText, clearFilters, inYourRoute, saved;
  final String settingsTitle, language, languageHelp, connection, simulateOffline, simulateOfflineText, savedInfo;
  final String Function(int n) savedCount;
  final String about, version, aboutSources, aboutImages, reset;
  final String openingMaps;
  final String Function(String name) added;
  final String viewRoute, locationFallback;

  static S of(Lang lang) => lang == Lang.es ? es : en;

  /// Une una lista en lenguaje natural: "A, B y C" / "A, B and C".
  String joinList(List<String> items) {
    if (items.length <= 1) return items.join();
    final last = items.last;
    final connector = lang == Lang.en ? 'and' : (RegExp(r'^h?i', caseSensitive: false).hasMatch(last) ? 'e' : 'y');
    return '${items.sublist(0, items.length - 1).join(', ')} $connector $last';
  }

  String tagList(List<TagId> ids) => joinList(ids.map((t) => tags[t]!).toList());

  String formatKm(int meters) {
    final value = (meters / 1000).toStringAsFixed(1);
    return '${lang == Lang.es ? value.replaceAll('.', ',') : value} km';
  }

  String formatMeters(int meters) => meters >= 1000 ? formatKm(meters) : '$meters m';

  static String formatDuration(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '$m min';
    if (m == 0) return '$h h';
    return '$h h $m min';
  }

  static const _monthsEs = ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'];
  static const _monthsEn = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

  static final S es = S._(
    lang: Lang.es,
    locale: 'es-CO',
    back: 'Volver',
    settings: 'Ajustes',
    offlineBanner: 'Sin conexión · Mostrando información guardada',
    offline: 'Sin conexión',
    directions: 'Cómo llegar',
    navHome: 'Inicio',
    navExplore: 'Explorar',
    navRoute: 'Mi ruta',
    tags: const {
      TagId.historia: 'Historia',
      TagId.arquitectura: 'Arquitectura',
      TagId.religioso: 'Religioso',
      TagId.naturaleza: 'Naturaleza',
      TagId.cultura: 'Cultura',
    },
    duration: const {TimeBudget.h1: '1 hora', TimeBudget.h2: '2 horas', TimeBudget.h3: '3 horas', TimeBudget.half: 'Medio día'},
    companion: const {
      Companion.solo: 'Solo',
      Companion.pareja: 'En pareja',
      Companion.familia: 'En familia con niños',
      Companion.amigos: 'Con amigos',
    },
    pace: const {Pace.tranquilo: 'Tranquilo', Pace.moderado: 'Moderado', Pace.intenso: 'Intenso'},
    paceDescription: const {
      Pace.tranquilo: 'Más tiempo en cada parada',
      Pace.moderado: 'Equilibrio entre visitas y caminata',
      Pace.intenso: 'Más paradas en menos tiempo',
    },
    start: const {StartPoint.ubicacion: 'Mi ubicación actual', StartPoint.parque: 'Parque Santander'},
    startDescription: const {
      StartPoint.ubicacion: 'Usaremos el GPS de tu teléfono',
      StartPoint.parque: 'Punto de partida en el centro',
    },
    welcomeTagline: 'Todo el patrimonio de Cúcuta, verificado y en un solo lugar',
    welcomeFeatures: const ['Con fuente', 'Rutas a pie', 'Sin conexión'],
    welcomeStart: 'Comenzar',
    homeHello: '¡Hola! Te damos la bienvenida',
    homeTitle: '¿Qué quieres descubrir hoy en Cúcuta?',
    homeSearch: 'Buscar sitios patrimoniales',
    homeFeaturedBadge: 'Rutas patrimoniales',
    homeFeaturedTitle: 'Un recorrido a pie hecho a tu medida',
    homeFeaturedText: 'Responde 5 preguntas y te proponemos las paradas según tus intereses y tu tiempo.',
    createRoute: 'Crear mi ruta personalizada',
    routeReady: 'Tu ruta está lista',
    routeShort: (s, d) => '$s ${_plural(s, 'parada', 'paradas')} · $d',
    byTheme: 'Explora por tema',
    featuredSites: 'Sitios destacados',
    seeAll: 'Ver todos',
    sourcedTitle: 'Información con fuente.',
    sourcedText: 'Cada ficha indica de dónde proviene su contenido y cuándo fue consultado.',
    quizTitle: 'Perfil del visitante',
    stepOf: (s, t) => '$s de $t',
    question: (n) => 'Pregunta $n',
    questions: const [
      '¿Qué te interesa?',
      '¿Cuánto tiempo tienes?',
      '¿Con quién viajas?',
      '¿Qué ritmo prefieres?',
      '¿Desde dónde sales?',
    ],
    multiHelper: 'Puedes elegir varias opciones.',
    singleHelper: 'Elige una opción.',
    profileSummary: 'Resumen de tu perfil',
    needInterest: 'Elige al menos un interés para continuar.',
    quizBack: 'Atrás',
    quizNext: 'Siguiente',
    generate: 'Generar mi ruta',
    genTitle: 'Armando tu ruta…',
    genSubtitle: 'Seleccionamos sitios patrimoniales según tu perfil',
    genInterests: (l) => 'Revisando tus intereses: $l',
    genFitting: (d, p) => 'Ajustando a $d a ritmo $p',
    genOrdering: (f) => 'Ordenando paradas desde $f',
    genYourLocation: 'tu ubicación',
    routeTitle: 'Mi ruta',
    emptyTitle: 'Aún no tienes una ruta',
    emptyText: 'Responde 5 preguntas y te proponemos un recorrido a pie por el patrimonio de Cúcuta.',
    mapCredit: '© OpenStreetMap',
    routeHeading: 'Tu ruta patrimonial',
    routeSummary: (s, d, km) => '$s ${_plural(s, 'parada', 'paradas')} · $d · $km a pie',
    startTour: 'Iniciar recorrido',
    adjustProfile: 'Ajustar mi perfil',
    inProgress: (s, t) => 'Recorrido en curso · Parada $s de $t',
    endTour: 'Detener',
    finishTour: 'Finalizar recorrido',
    nextStop: 'Llegué · Siguiente parada',
    completed: '¡Recorrido completado!',
    visited: (n) => 'Visitaste $n ${_plural(n, 'sitio patrimonial', 'sitios patrimoniales')}.',
    repeat: 'Repetir',
    stops: 'Paradas',
    startPoint: 'Punto de partida:',
    walkToFirst: (m, d) => '$m min a pie ($d) hasta la parada 1',
    stop: (n) => 'Parada $n',
    visit: 'Visita:',
    walkMinutes: (m) => '$m min a pie',
    walkRest: (d) => '($d) hasta la siguiente',
    lastStop: 'Última parada del recorrido',
    addedByYou: 'Lo agregaste desde la ficha del sitio',
    suggested: (t) => 'Te lo sugerimos porque elegiste $t',
    fallbackNotice: 'Con tu tiempo no cabía ningún sitio de tus intereses; te proponemos una ruta general con los sitios más representativos.',
    disclaimer: 'Tiempos y distancias estimados. Consulta el horario de cada sitio antes de tu visita.',
    mapYourLocation: 'Tu ubicación',
    mapStart: 'Inicio',
    referenceImage: 'Imagen de referencia',
    stopOfRoute: (n) => 'Parada $n de tu ruta',
    history: 'Historia',
    hours: 'Horario',
    address: 'Dirección',
    historyPlaceholder: '[Historia por verificar]',
    hoursPlaceholder: '[Horario por verificar]',
    addressPlaceholder: '[Dirección por verificar]',
    source: 'Fuente',
    sourcePlaceholder: '[Fuente oficial por verificar]',
    consulted: (d) => 'Consultado el ${d.day} de ${_monthsEs[d.month - 1]} de ${d.year}',
    inMyRoute: 'En mi ruta',
    addToRoute: 'Agregar a mi ruta',
    exploreTitle: 'Explorar',
    listView: 'Ver como lista',
    gridView: 'Ver como cuadrícula',
    searchPlaceholder: 'Buscar por nombre o tema',
    clearSearch: 'Borrar búsqueda',
    count: (n) => '$n ${_plural(n, 'sitio', 'sitios')}',
    savedOnPhone: 'guardados en el teléfono',
    clear: 'Limpiar',
    noResults: 'No encontramos sitios',
    noResultsText: 'Prueba con otra palabra o quita algún filtro.',
    clearFilters: 'Limpiar filtros',
    inYourRoute: 'En tu ruta',
    saved: 'Guardado',
    settingsTitle: 'Ajustes',
    language: 'Idioma',
    languageHelp: 'Elige el idioma de la aplicación.',
    connection: 'Conexión',
    simulateOffline: 'Simular sin conexión',
    simulateOfflineText: 'Muestra la información guardada en el teléfono.',
    savedInfo: 'Información guardada',
    savedCount: (n) => '$n sitios disponibles sin conexión',
    about: 'Acerca de',
    version: 'Versión 1.0 · Prototipo académico',
    aboutSources: 'Cada ficha indica su fuente y la fecha en que fue consultada.',
    aboutImages: 'Las fotos muestran los sitios reales y provienen de Wikimedia Commons y de la Alcaldía de Cúcuta.',
    reset: 'Reiniciar demostración',
    openingMaps: 'Abriendo Google Maps…',
    added: (n) => '$n se agregó a tu ruta',
    viewRoute: 'Ver ruta',
    locationFallback: 'No pudimos obtener tu ubicación; partimos desde el Parque Santander.',
  );

  static final S en = S._(
    lang: Lang.en,
    locale: 'en-US',
    back: 'Back',
    settings: 'Settings',
    offlineBanner: 'Offline · Showing saved information',
    offline: 'Offline',
    directions: 'Get directions',
    navHome: 'Home',
    navExplore: 'Explore',
    navRoute: 'My route',
    tags: const {
      TagId.historia: 'History',
      TagId.arquitectura: 'Architecture',
      TagId.religioso: 'Religious',
      TagId.naturaleza: 'Nature',
      TagId.cultura: 'Culture',
    },
    duration: const {TimeBudget.h1: '1 hour', TimeBudget.h2: '2 hours', TimeBudget.h3: '3 hours', TimeBudget.half: 'Half a day'},
    companion: const {
      Companion.solo: 'Solo',
      Companion.pareja: 'As a couple',
      Companion.familia: 'Family with children',
      Companion.amigos: 'With friends',
    },
    pace: const {Pace.tranquilo: 'Relaxed', Pace.moderado: 'Moderate', Pace.intenso: 'Intense'},
    paceDescription: const {
      Pace.tranquilo: 'More time at each stop',
      Pace.moderado: 'A balance of visits and walking',
      Pace.intenso: 'More stops in less time',
    },
    start: const {StartPoint.ubicacion: 'My current location', StartPoint.parque: 'Parque Santander'},
    startDescription: const {
      StartPoint.ubicacion: "We'll use your phone's GPS",
      StartPoint.parque: 'Starting point downtown',
    },
    welcomeTagline: "All of Cúcuta's heritage, verified and in one place",
    welcomeFeatures: const ['Sourced', 'Walking routes', 'Works offline'],
    welcomeStart: 'Get started',
    homeHello: 'Hello! Welcome',
    homeTitle: 'What would you like to discover in Cúcuta today?',
    homeSearch: 'Search heritage sites',
    homeFeaturedBadge: 'Heritage routes',
    homeFeaturedTitle: 'A walking tour made just for you',
    homeFeaturedText: "Answer 5 questions and we'll suggest stops based on your interests and your time.",
    createRoute: 'Create my personalized route',
    routeReady: 'Your route is ready',
    routeShort: (s, d) => '$s ${_plural(s, 'stop', 'stops')} · $d',
    byTheme: 'Explore by theme',
    featuredSites: 'Featured sites',
    seeAll: 'See all',
    sourcedTitle: 'Sourced information.',
    sourcedText: 'Every site page shows where its content comes from and when it was accessed.',
    quizTitle: 'Visitor profile',
    stepOf: (s, t) => '$s of $t',
    question: (n) => 'Question $n',
    questions: const [
      'What are you interested in?',
      'How much time do you have?',
      'Who are you traveling with?',
      'What pace do you prefer?',
      'Where are you starting from?',
    ],
    multiHelper: 'You can choose more than one.',
    singleHelper: 'Choose one option.',
    profileSummary: 'Your profile summary',
    needInterest: 'Choose at least one interest to continue.',
    quizBack: 'Back',
    quizNext: 'Next',
    generate: 'Generate my route',
    genTitle: 'Building your route…',
    genSubtitle: 'We are selecting heritage sites based on your profile',
    genInterests: (l) => 'Reviewing your interests: $l',
    genFitting: (d, p) => 'Fitting it into $d at a $p pace',
    genOrdering: (f) => 'Ordering stops from $f',
    genYourLocation: 'your location',
    routeTitle: 'My route',
    emptyTitle: "You don't have a route yet",
    emptyText: "Answer 5 questions and we'll suggest a walking tour of Cúcuta's heritage.",
    mapCredit: '© OpenStreetMap',
    routeHeading: 'Your heritage route',
    routeSummary: (s, d, km) => '$s ${_plural(s, 'stop', 'stops')} · $d · $km on foot',
    startTour: 'Start tour',
    adjustProfile: 'Adjust my profile',
    inProgress: (s, t) => 'Tour in progress · Stop $s of $t',
    endTour: 'End',
    finishTour: 'Finish tour',
    nextStop: "I'm here · Next stop",
    completed: 'Tour completed!',
    visited: (n) => 'You visited $n ${_plural(n, 'heritage site', 'heritage sites')}.',
    repeat: 'Repeat',
    stops: 'Stops',
    startPoint: 'Starting point:',
    walkToFirst: (m, d) => '$m min walk ($d) to stop 1',
    stop: (n) => 'Stop $n',
    visit: 'Visit:',
    walkMinutes: (m) => '$m min walk',
    walkRest: (d) => '($d) to the next stop',
    lastStop: 'Last stop of the tour',
    addedByYou: 'You added it from the site page',
    suggested: (t) => 'Suggested because you chose $t',
    fallbackNotice: "No site matching your interests fit in your time, so we suggest a general route with the most representative sites.",
    disclaimer: "Estimated times and distances. Check each site's opening hours before your visit.",
    mapYourLocation: 'Your location',
    mapStart: 'Start',
    referenceImage: 'Reference image',
    stopOfRoute: (n) => 'Stop $n of your route',
    history: 'History',
    hours: 'Opening hours',
    address: 'Address',
    historyPlaceholder: '[History to be verified]',
    hoursPlaceholder: '[Opening hours to be verified]',
    addressPlaceholder: '[Address to be verified]',
    source: 'Source',
    sourcePlaceholder: '[Official source to be verified]',
    consulted: (d) => 'Accessed on ${_monthsEn[d.month - 1]} ${d.day}, ${d.year}',
    inMyRoute: 'In my route',
    addToRoute: 'Add to my route',
    exploreTitle: 'Explore',
    listView: 'View as list',
    gridView: 'View as grid',
    searchPlaceholder: 'Search by name or theme',
    clearSearch: 'Clear search',
    count: (n) => '$n ${_plural(n, 'site', 'sites')}',
    savedOnPhone: 'saved on your phone',
    clear: 'Clear',
    noResults: 'No sites found',
    noResultsText: 'Try another word or remove a filter.',
    clearFilters: 'Clear filters',
    inYourRoute: 'In your route',
    saved: 'Saved',
    settingsTitle: 'Settings',
    language: 'Language',
    languageHelp: 'Choose the app language.',
    connection: 'Connection',
    simulateOffline: 'Simulate offline mode',
    simulateOfflineText: 'Shows the information saved on your phone.',
    savedInfo: 'Saved information',
    savedCount: (n) => '$n sites available offline',
    about: 'About',
    version: 'Version 1.0 · Academic prototype',
    aboutSources: 'Every site page shows its source and the date it was accessed.',
    aboutImages: 'Photos show the actual sites and come from Wikimedia Commons and Cúcuta City Hall.',
    reset: 'Reset demo',
    openingMaps: 'Opening Google Maps…',
    added: (n) => '$n was added to your route',
    viewRoute: 'View route',
    locationFallback: "We couldn't get your location, so the route starts at Parque Santander.",
  );
}
