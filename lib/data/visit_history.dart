import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'models.dart';

/// Ruta guardada en el historial (tabla `ruta`).
class RouteRecord {
  const RouteRecord({
    required this.id,
    required this.createdAt,
    required this.interests,
    required this.plannedStops,
    required this.visitedStops,
    required this.completed,
    this.finishedAt,
  });

  final int id;
  final DateTime createdAt;
  final List<TagId> interests;
  final int plannedStops;
  final int visitedStops;
  final bool completed;
  final DateTime? finishedAt;
}

/// Visita registrada (tabla `visita` unida con `sitio`).
class VisitRecord {
  const VisitRecord({
    required this.id,
    required this.siteId,
    required this.siteName,
    required this.visitedAt,
    this.routeId,
  });

  final int id;
  final String siteId;
  final String siteName;
  final DateTime visitedAt;
  final int? routeId;
}

/// Insignia desbloqueada (tabla `insignia`).
class BadgeRecord {
  const BadgeRecord({required this.id, required this.unlockedAt});
  final String id;
  final DateTime unlockedAt;
}

/// Historial de visitas en una base de datos relacional local (SQLite).
///
/// Vive solo en el teléfono: no requiere cuenta ni conexión y no envía datos
/// personales a ningún servidor (RNF1, RNF2, Ley 1581 de 2012).
///
/// Modelo entidad-relación:
///   sitio (id PK, nombre, etiquetas)
///   ruta  (id PK, fecha_creacion, intereses, duracion, compania, ritmo,
///          punto_partida, paradas_planeadas, completada, fecha_fin)
///   visita(id PK, sitio_id FK→sitio, ruta_id FK→ruta, fecha_hora, orden)
///   insignia(id PK, fecha_desbloqueo)   — desde la versión 2 del esquema
class VisitHistory {
  VisitHistory._(this._db);

  final Database _db;

  static const fileName = 'turismoapp_historial.db';
  static const schemaVersion = 2;

  /// Insignia del secreto del logo (5 toques al pórtico en la bienvenida).
  static const curiousBadge = 'explorador_curioso';

  static Future<void> _createBadges(Database db) => db.execute('''
        CREATE TABLE IF NOT EXISTS insignia (
          id TEXT PRIMARY KEY,
          fecha_desbloqueo TEXT NOT NULL
        )''');

  /// Abre (o crea) la base. [factory] permite usar SQLite FFI en las pruebas;
  /// [path] = `inMemoryDatabasePath` crea una base temporal.
  static Future<VisitHistory> open({DatabaseFactory? factory, String? path}) async {
    final f = factory ?? databaseFactory;
    final dbPath = path ?? p.join(await f.getDatabasesPath(), fileName);
    final db = await f.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, _) async {
          await db.execute('''
            CREATE TABLE sitio (
              id TEXT PRIMARY KEY,
              nombre TEXT NOT NULL,
              etiquetas TEXT NOT NULL
            )''');
          await db.execute('''
            CREATE TABLE ruta (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              fecha_creacion TEXT NOT NULL,
              intereses TEXT NOT NULL,
              duracion TEXT NOT NULL,
              compania TEXT NOT NULL,
              ritmo TEXT NOT NULL,
              punto_partida TEXT NOT NULL,
              paradas_planeadas INTEGER NOT NULL,
              completada INTEGER NOT NULL DEFAULT 0,
              fecha_fin TEXT
            )''');
          await db.execute('''
            CREATE TABLE visita (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              sitio_id TEXT NOT NULL REFERENCES sitio(id),
              ruta_id INTEGER REFERENCES ruta(id) ON DELETE SET NULL,
              fecha_hora TEXT NOT NULL,
              orden INTEGER
            )''');
          await db.execute('CREATE INDEX idx_visita_sitio ON visita(sitio_id)');
          await db.execute('CREATE INDEX idx_visita_ruta ON visita(ruta_id)');
          await _createBadges(db);
        },
        onUpgrade: (db, from, _) async {
          if (from < 2) await _createBadges(db);
        },
      ),
    );
    return VisitHistory._(db);
  }

  Future<void> close() => _db.close();

  /// Sincroniza la tabla `sitio` con el catálogo vigente (para los JOIN).
  Future<void> syncSites(List<Site> sites) async {
    final batch = _db.batch();
    for (final s in sites) {
      batch.insert(
        'sitio',
        {'id': s.id, 'nombre': s.name, 'etiquetas': s.tags.map((t) => t.name).join(',')},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// Registra el inicio de un recorrido y devuelve el id de la ruta.
  Future<int> startRoute(Profile profile, int plannedStops, {DateTime? at}) => _db.insert('ruta', {
        'fecha_creacion': (at ?? DateTime.now()).toIso8601String(),
        'intereses': jsonEncode(profile.interests.map((t) => t.name).toList()),
        'duracion': profile.duration.name,
        'compania': profile.companion.name,
        'ritmo': profile.pace.name,
        'punto_partida': profile.start.name,
        'paradas_planeadas': plannedStops,
      });

  Future<int> recordVisit(String siteId, {int? routeId, int? order, DateTime? at}) => _db.insert('visita', {
        'sitio_id': siteId,
        'ruta_id': routeId,
        'fecha_hora': (at ?? DateTime.now()).toIso8601String(),
        'orden': order,
      });

  Future<void> completeRoute(int routeId, {DateTime? at}) => _db.update(
        'ruta',
        {'completada': 1, 'fecha_fin': (at ?? DateTime.now()).toIso8601String()},
        where: 'id = ?',
        whereArgs: [routeId],
      );

  /// Rutas, de la más reciente a la más antigua, con el número de paradas visitadas.
  Future<List<RouteRecord>> routes() async {
    final rows = await _db.rawQuery('''
      SELECT r.*, COUNT(v.id) AS visitadas
      FROM ruta r LEFT JOIN visita v ON v.ruta_id = r.id
      GROUP BY r.id
      ORDER BY r.fecha_creacion DESC, r.id DESC''');
    return [
      for (final r in rows)
        RouteRecord(
          id: r['id'] as int,
          createdAt: DateTime.parse(r['fecha_creacion'] as String),
          interests: (jsonDecode(r['intereses'] as String) as List)
              .map((e) => TagId.values.byName(e as String))
              .toList(),
          plannedStops: r['paradas_planeadas'] as int,
          visitedStops: r['visitadas'] as int,
          completed: (r['completada'] as int) == 1,
          finishedAt: r['fecha_fin'] == null ? null : DateTime.parse(r['fecha_fin'] as String),
        ),
    ];
  }

  /// Visitas, de la más reciente a la más antigua.
  Future<List<VisitRecord>> visits() async {
    final rows = await _db.rawQuery('''
      SELECT v.id, v.sitio_id, v.ruta_id, v.fecha_hora, s.nombre
      FROM visita v JOIN sitio s ON s.id = v.sitio_id
      ORDER BY v.fecha_hora DESC, v.id DESC''');
    return [
      for (final r in rows)
        VisitRecord(
          id: r['id'] as int,
          siteId: r['sitio_id'] as String,
          siteName: r['nombre'] as String,
          visitedAt: DateTime.parse(r['fecha_hora'] as String),
          routeId: r['ruta_id'] as int?,
        ),
    ];
  }

  Future<Set<String>> visitedSiteIds() async {
    final rows = await _db.rawQuery('SELECT DISTINCT sitio_id FROM visita');
    return {for (final r in rows) r['sitio_id'] as String};
  }

  /// Desbloquea una insignia. Devuelve true si es nueva (no estaba guardada).
  Future<bool> unlockBadge(String id, {DateTime? at}) async {
    final existing = await _db.query('insignia', where: 'id = ?', whereArgs: [id], limit: 1);
    if (existing.isNotEmpty) return false;
    await _db.insert('insignia', {'id': id, 'fecha_desbloqueo': (at ?? DateTime.now()).toIso8601String()});
    return true;
  }

  /// Insignias desbloqueadas, de la más reciente a la más antigua.
  Future<List<BadgeRecord>> badges() async {
    final rows = await _db.query('insignia', orderBy: 'fecha_desbloqueo DESC');
    return [
      for (final r in rows)
        BadgeRecord(id: r['id'] as String, unlockedAt: DateTime.parse(r['fecha_desbloqueo'] as String)),
    ];
  }

  /// Borra el historial de rutas y visitas (conserva `sitio` y las insignias).
  Future<void> clear() async {
    await _db.delete('visita');
    await _db.delete('ruta');
  }
}
