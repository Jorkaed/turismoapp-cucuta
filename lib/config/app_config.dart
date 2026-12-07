/// Configuración general de TurismoApp.
abstract final class AppConfig {
  /// Activa Cloud Firestore + autenticación anónima (plan gratuito Spark).
  ///
  /// Para activarlo:
  ///   1. `dart pub global activate flutterfire_cli`
  ///   2. `flutterfire configure` (genera `lib/firebase_options.dart`)
  ///   3. Cambia este valor a `true` (o compila con `--dart-define=USE_FIREBASE=true`).
  ///
  /// Con `false` la app funciona con el catálogo empaquetado en `assets/data/sitios.json`,
  /// que también es la copia sin conexión (RNF1).
  static const useFirebase = bool.fromEnvironment('USE_FIREBASE', defaultValue: true);

  /// Máximo de paradas por ruta (anteproyecto, sección 5.3).
  static const maxStops = 6;
}
