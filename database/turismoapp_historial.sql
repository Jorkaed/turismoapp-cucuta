-- =====================================================================
-- TurismoApp · Rutas patrimoniales de San José de Cúcuta
-- Script de la base de datos local SQLite (historial del visitante)
-- Versión de la app: 1.0.0 · Versión del esquema: 2
--
-- La app crea esta base sola la primera vez que se abre, en el archivo
-- turismoapp_historial.db del almacenamiento privado del teléfono
-- (lib/data/visit_history.dart). Este script reproduce la misma
-- estructura para revisarla o probarla fuera del teléfono:
--
--   sqlite3 turismoapp_historial.db < turismoapp_historial.sql
--
-- El catálogo público (sitios, etiquetas) y los eventos anónimos viven en
-- Cloud Firestore (NoSQL); ver firestore.rules y assets/data/sitios.json.
-- =====================================================================

PRAGMA foreign_keys = ON;

-- Sitios visitados (copia mínima del catálogo para el historial).
CREATE TABLE IF NOT EXISTS sitio (
  id         TEXT PRIMARY KEY,          -- id del sitio en sitios.json / Firestore
  nombre     TEXT NOT NULL,
  etiquetas  TEXT NOT NULL              -- etiquetas separadas por coma
);

-- Rutas generadas por el motor a partir del perfil del visitante.
CREATE TABLE IF NOT EXISTS ruta (
  id                 INTEGER PRIMARY KEY AUTOINCREMENT,
  fecha_creacion     TEXT NOT NULL,     -- ISO 8601
  intereses          TEXT NOT NULL,     -- JSON, ej. ["historia","arquitectura"]
  duracion           TEXT NOT NULL,     -- h1, h2, h3, half
  compania           TEXT NOT NULL,     -- solo, pareja, familia, amigos
  ritmo              TEXT NOT NULL,     -- tranquilo, moderado, intenso
  punto_partida      TEXT NOT NULL,     -- ubicacion, parque
  paradas_planeadas  INTEGER NOT NULL,
  completada         INTEGER NOT NULL DEFAULT 0,   -- 0 = no, 1 = sí
  fecha_fin          TEXT               -- ISO 8601, al tocar Finalizar
);

-- Visitas registradas al tocar «Llegué» (con o sin ruta).
CREATE TABLE IF NOT EXISTS visita (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  sitio_id    TEXT NOT NULL REFERENCES sitio(id),
  ruta_id     INTEGER REFERENCES ruta(id) ON DELETE SET NULL,
  fecha_hora  TEXT NOT NULL,            -- ISO 8601
  orden       INTEGER                   -- posición de la parada en la ruta
);

CREATE INDEX IF NOT EXISTS idx_visita_sitio ON visita(sitio_id);
CREATE INDEX IF NOT EXISTS idx_visita_ruta  ON visita(ruta_id);

-- Insignias desbloqueadas (esquema v2). Ej.: explorador_curioso.
CREATE TABLE IF NOT EXISTS insignia (
  id                TEXT PRIMARY KEY,
  fecha_desbloqueo  TEXT NOT NULL       -- ISO 8601
);

PRAGMA user_version = 2;

-- ---------------------------------------------------------------------
-- Datos iniciales: los 10 sitios del catálogo (la app los inserta con
-- INSERT OR REPLACE al cargar el catálogo).
-- ---------------------------------------------------------------------
INSERT OR REPLACE INTO sitio (id, nombre, etiquetas) VALUES
  ('parque-santander', 'Parque Santander', 'historia,naturaleza'),
  ('catedral-san-jose', 'Catedral de San José', 'religioso,arquitectura,historia'),
  ('torre-del-reloj', 'Torre del Reloj', 'historia,arquitectura,cultura'),
  ('quinta-teresa', 'Quinta Teresa', 'arquitectura,historia,cultura'),
  ('biblioteca-julio-perez-ferrero', 'Biblioteca Pública Julio Pérez Ferrero', 'cultura,historia'),
  ('palacio-gobernacion', 'Palacio de la Gobernación (Cúpula Chata)', 'arquitectura,historia'),
  ('cristo-rey', 'Monumento a Cristo Rey', 'religioso,naturaleza,historia'),
  ('parque-la-victoria', 'Parque La Victoria (Parque Colón)', 'historia,naturaleza,cultura'),
  ('casa-natal-santander', 'Casa Natal del General Santander', 'historia,arquitectura,cultura'),
  ('templo-historico', 'Templo Histórico de Cúcuta', 'historia,religioso,arquitectura');

-- ---------------------------------------------------------------------
-- Datos de ejemplo (opcional, para probar las consultas).
-- ---------------------------------------------------------------------
-- INSERT INTO ruta (fecha_creacion, intereses, duracion, compania, ritmo,
--                   punto_partida, paradas_planeadas, completada, fecha_fin)
-- VALUES ('2026-12-08T09:00:00', '["historia","arquitectura"]', 'h2', 'solo',
--         'moderado', 'parque', 4, 1, '2026-12-08T11:05:00');
-- INSERT INTO visita (sitio_id, ruta_id, fecha_hora, orden) VALUES
--   ('parque-santander',   1, '2026-12-08T09:05:00', 1),
--   ('catedral-san-jose',  1, '2026-12-08T09:30:00', 2);
-- INSERT INTO insignia (id, fecha_desbloqueo)
-- VALUES ('explorador_curioso', '2026-12-08T08:55:00');

-- ---------------------------------------------------------------------
-- Consultas de referencia
-- ---------------------------------------------------------------------
-- Resumen del historial: rutas con el número de paradas visitadas.
-- SELECT r.*, COUNT(v.id) AS visitadas
-- FROM ruta r LEFT JOIN visita v ON v.ruta_id = r.id
-- GROUP BY r.id ORDER BY r.fecha_creacion DESC;

-- Veces que se ha visitado cada sitio.
-- SELECT s.nombre, COUNT(v.id) AS veces, MAX(v.fecha_hora) AS ultima
-- FROM sitio s JOIN visita v ON v.sitio_id = s.id
-- GROUP BY s.id ORDER BY veces DESC;

-- «Borrar historial» en Ajustes equivale a:
-- DELETE FROM visita; DELETE FROM ruta;
