# TurismoApp · Rutas patrimoniales de San José de Cúcuta

Aplicación móvil del trabajo de grado *"Desarrollo de una aplicación móvil para la consulta centralizada de información turística y patrimonial de San José de Cúcuta con rutas patrimoniales personalizadas"* (Ingeniería de Sistemas, Universidad de Pamplona, 2026).

La interfaz reproduce el prototipo de Figma Make **"TurismoApp Rutas Patrimoniales"**: mismas pantallas, textos, íconos (Material Symbols Rounded) y paleta de colores.

## Stack (según el anteproyecto y el libro)

| Capa | Tecnología |
|---|---|
| App (objetivo: Android; iOS opcional) | Flutter 3 · Dart |
| Presentación | Pantallas, mapa y textos en español e inglés |
| Lógica de negocio | Motor `GeneradorRutas` (determinista, sin IA) |
| Acceso a datos | Repositorio + caché sin conexión · Historial en SQLite local (`sqflite`) |
| Backend | Firebase plan Spark: Cloud Firestore, Security Rules, autenticación anónima |
| Mapa | OpenStreetMap con `flutter_map` (sin costo ni clave) |
| "Cómo llegar" | Google Maps en modo a pie (enlace, sin clave) |

## Pantallas

1. **Bienvenida**: idioma ES/EN y "Comenzar".
2. **Inicio**: búsqueda, tarjeta "Crear mi ruta personalizada", temas, sitios destacados y aviso de fuentes.
3. **Perfil del visitante**: 5 preguntas (intereses, tiempo, compañía, ritmo, punto de partida).
4. **Armando tu ruta**: animación de los tres pasos del motor.
5. **Mi ruta**: mapa con paradas numeradas, resumen, "Iniciar recorrido" (parada actual, "Llegué · Siguiente parada", "Finalizar") y el "por qué te la sugerimos" de cada parada.
6. **Ficha del sitio**: etiquetas, descripción, historia, horario, dirección, **fuente y fecha de consulta**, "Cómo llegar" y "Agregar a mi ruta".
7. **Explorar**: búsqueda por nombre o tema (en ambos idiomas), filtros por etiqueta, vista de lista o cuadrícula.
8. **Ajustes**: idioma, "Simular sin conexión", información guardada, historial, acerca de, reiniciar demostración.
9. **Historial**: rutas hechas (completadas o no) y sitios visitados con fecha y hora. Se registra al pulsar "Llegué" en cada parada y se guarda solo en el teléfono.

## Capturas (Android, v1.0.0)

| Bienvenida | Inicio | Ficha del sitio | Cuestionario |
|---|---|---|---|
| <img src="docs/capturas/01_bienvenida.jpg" width="180"> | <img src="docs/capturas/02_inicio.jpg" width="180"> | <img src="docs/capturas/03_ficha.jpg" width="180"> | <img src="docs/capturas/04_cuestionario.jpg" width="180"> |

| Mi ruta | Explorar | Explorar (cuadrícula) | Ajustes |
|---|---|---|---|
| <img src="docs/capturas/05_mi_ruta.jpg" width="180"> | <img src="docs/capturas/07_explorar_lista.jpg" width="180"> | <img src="docs/capturas/07b_explorar_cuadricula.jpg" width="180"> | <img src="docs/capturas/08_ajustes.jpg" width="180"> |

Tomadas en un Motorola edge 60 fusion con Android 16.

## Requisitos cubiertos

| Código | Dónde |
|---|---|
| RF1 Catálogo con ficha | `screens/explore.dart`, `screens/site_detail.dart` |
| RF2 Fuente y fecha de consulta | Tarjeta "Fuente" de la ficha |
| RF3 Perfil con 5 preguntas | `screens/quiz.dart` |
| RF4 Ruta de hasta 6 paradas con explicación | `logic/generador_rutas.dart`, `screens/my_route.dart` |
| RF5 Mapa y "Cómo llegar" | `widgets/route_map.dart`, `AppState.openDirections` |
| RF6 Español / inglés | `l10n/strings.dart` |
| RNF1 Sin conexión | Catálogo empaquetado + caché local de Firestore |
| RNF2 Sin registro | Autenticación anónima, eventos sin datos personales |
| RNF3 Catálogo de solo lectura | `firestore.rules` |
| RNF4 Una sola base de código | Flutter |
| RNF5 Sin costo | Firebase Spark, OSM, Google Maps por enlace |
| RNF6 Ruta inmediata en el dispositivo | El motor corre localmente (milisegundos) |

## Motor de rutas (`lib/logic/generador_rutas.dart`)

1. **Perfil**: respuestas cerradas.
2. **Pesos por etiqueta**: cada interés pesa 1; reglas complementarias solo desempatan (con niños +0,25 a naturaleza; en pareja o con amigos +0,1 a cultura).
3. **Selección con restricciones**: candidatos ordenados por puntaje y cercanía; se agregan mientras la ruta quepa en el tiempo disponible y cada sitio esté abierto a la hora estimada de llegada (si tiene `horarioApertura`), con máximo 6 paradas. La visita se ajusta al ritmo (tranquilo ×1,25, intenso ×0,75).
4. **Ruta explicada**: orden por vecino más cercano desde el punto de partida. Distancia = Haversine × 1,3, a 4,5 km/h (3,6 km/h con niños). Si no cabe ningún sitio, propone una ruta general con los sitios más representativos y lo avisa.

La misma entrada produce siempre la misma ruta (hay pruebas en `test/generador_rutas_test.dart`).

## Paleta de colores (del prototipo)

| Token | Hex | Uso |
|---|---|---|
| brick | `#A83636` | Primario: botones, acentos, paradas |
| brickDark | `#8E2B2B` | Presionado |
| wine | `#6B2427` | Títulos de marca, tarjeta destacada, pantalla "Armando tu ruta" |
| gold | `#C9A24A` | Secundario: pin, botón dorado, parada activa |
| goldInk | `#6E4F0E` | Texto sobre dorado claro |
| blush | `#F7EEEE` | Tarjetas |
| blushStrong | `#F0E1E0` | Buscador, fondos de imagen |
| rose | `#FFDAD6` | Contenedor tonal, selección |
| ink | `#231919` | Texto principal |
| inkMuted | `#534341` | Texto secundario |
| outline | `#857371` | Bordes |
| outlineSoft | `#E6D6D4` | Divisores |

Etiquetas: Historia `#F5E6C8/#6E4A0C`, Arquitectura `#F8DCD8/#8E2B2B`, Religioso `#EADFF2/#57367A`, Naturaleza `#DDEDD8/#2D5B28`, Cultura `#D8E8F0/#1D516C`. Todo está en `lib/theme/colors.dart` y `lib/data/models.dart`.

## Ejecutar

```bash
flutter pub get
flutter test            # pruebas del motor de rutas
flutter run             # en un emulador o teléfono conectado
flutter build apk       # APK para el piloto en Android
```

Requiere Flutter 3.35 o superior (probado con 3.50.1). Para iOS se necesita macOS con Xcode.

## Activar Firebase (opcional, plan Spark)

Sin Firebase la app funciona completa con `assets/data/sitios.json`. Para usar Firestore:

1. Crea un proyecto en la consola de Firebase y habilita **Cloud Firestore** y **Authentication → Anónimo**.
2. `dart pub global activate flutterfire_cli` y luego `flutterfire configure` (reemplaza `lib/firebase_options.dart`).
3. Publica las reglas: `firebase deploy --only firestore:rules` (archivo `firestore.rules`).
4. Carga el catálogo: `node tool/seed_firestore.js` (ver instrucciones en el archivo).
5. Ejecuta con `flutter run --dart-define=USE_FIREBASE=true`.

Colecciones: `sitios` (ficha autocontenida), `etiquetas` y `eventos` (uso anónimo: `app_abierta`, `ruta_solicitada`, `ruta_generada`, `ficha_abierta`, `como_llegar`, `sitio_visitado`, `ruta_completada`).

## Historial de visitas (SQLite local)

`lib/data/visit_history.dart` crea la base `turismoapp_historial.db` en el teléfono con tres tablas relacionadas:

```
sitio (id PK, nombre, etiquetas)
ruta  (id PK, fecha_creacion, intereses, duracion, compania, ritmo, punto_partida,
       paradas_planeadas, completada, fecha_fin)
visita(id PK, sitio_id FK→sitio, ruta_id FK→ruta, fecha_hora, orden)
insignia(id PK, fecha_desbloqueo)   -- desde la versión 2 del esquema
```

El script equivalente, con los 10 sitios del catálogo y consultas de referencia, está en [`database/turismoapp_historial.sql`](database/turismoapp_historial.sql). «Borrar historial» pide confirmación antes de borrar rutas y visitas (las insignias se conservan).

No requiere cuenta ni conexión y no sale del dispositivo (RNF1, RNF2, Ley 1581). El catálogo público sigue en `sitios.json`/Firestore; el historial privado vive en SQLite.

## Catálogo (versión prototipo)

`assets/data/sitios.json` tiene 10 sitios (2 en el Parque Grancolombiano de Villa del Rosario) con historia, dirección, fuente y fecha de consulta (2026-12-06) tomadas de Alcaldía de Cúcuta (cucuta.gov.co), Procolombia (colombia.travel), Radio Nacional de Colombia y Wikipedia. Las imágenes se cargan desde Wikimedia Commons y desde la Alcaldía (`imagenCredito` indica el origen). Campo opcional `horarioApertura`: `{"dias": [1,…,7], "abre": "HH:MM", "cierra": "HH:MM"}`.

## Pendiente antes del piloto

- **Verificar el catálogo**: los horarios y la dirección de la Torre del Reloj siguen en `null` ("[por verificar]"); contrastar los demás datos con fuentes oficiales (Alcaldía, Ministerio de Cultura) para la entrega final.
- **Coordenadas**: son aproximadas; confírmalas en el sitio o en OpenStreetMap.
- **Imágenes**: son fotos reales de Wikimedia Commons cargadas desde la web (necesitan conexión la primera vez). Para la entrega final, revisar autor y licencia de cada archivo, descargarlas a `assets/images/` y citar el crédito completo.
- Íconos de la app y pantalla de inicio nativa (`flutter_launcher_icons`).

## Estructura

```
lib/
  main.dart, app.dart          Arranque y navegación (pantallas, pestañas, superposiciones)
  config/app_config.dart       Firebase on/off, máximo de paradas
  data/                        Modelos, repositorio del catálogo, eventos de uso
  logic/generador_rutas.dart   Motor de rutas
  state/                       Estado global (ChangeNotifier)
  l10n/strings.dart            Textos ES/EN
  theme/                       Paleta y tipografía
  widgets/                     Componentes (botones, chips, mapa, logo, marco de teléfono)
  screens/                     Las 8 pantallas
assets/data/sitios.json        Catálogo semilla (también es la copia sin conexión)
assets/fonts/                  Roboto empaquetada
firestore.rules                Security Rules
tool/seed_firestore.js         Carga del catálogo en Firestore
test/                          Pruebas del motor
```

## Licencia

El código está bajo licencia [MIT](LICENSE). Las fotografías, la fuente Roboto, los sellos de la
Universidad de Pamplona y la foto de la insignia conservan sus propias licencias o permisos (ver el final de `LICENSE`).
## Autores

Stevenson Arias · Thomas Ramirez · Camilo Silva · Kevin Quintero
Programa de Ingeniería de Sistemas, Universidad de Pamplona (Cúcuta, 2026). Director: Harvey Gamboa.
