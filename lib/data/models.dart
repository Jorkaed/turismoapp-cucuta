import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Etiquetas temáticas del catálogo (colección `etiquetas`).
enum TagId { historia, arquitectura, religioso, naturaleza, cultura }

class TagStyle {
  const TagStyle(this.id, this.icon, this.bg, this.fg);
  final TagId id;
  final IconData icon;
  final Color bg;
  final Color fg;
}

/// Colores e íconos de cada etiqueta, tal como en el prototipo de Figma.
const tagStyles = <TagStyle>[
  TagStyle(TagId.historia, Symbols.history_edu_rounded, Color(0xFFF5E6C8), Color(0xFF6E4A0C)),
  TagStyle(TagId.arquitectura, Symbols.account_balance_rounded, Color(0xFFF8DCD8), Color(0xFF8E2B2B)),
  TagStyle(TagId.religioso, Symbols.church_rounded, Color(0xFFEADFF2), Color(0xFF57367A)),
  TagStyle(TagId.naturaleza, Symbols.park_rounded, Color(0xFFDDEDD8), Color(0xFF2D5B28)),
  TagStyle(TagId.cultura, Symbols.theater_comedy_rounded, Color(0xFFD8E8F0), Color(0xFF1D516C)),
];

TagStyle tagStyle(TagId id) => tagStyles.firstWhere((t) => t.id == id);

/// Texto disponible en los dos idiomas de la interfaz.
class Localized {
  const Localized(this.es, this.en);
  final String es;
  final String en;

  factory Localized.fromJson(Map<String, dynamic> json) => Localized(json['es'] as String, json['en'] as String);
  Map<String, dynamic> toJson() => {'es': es, 'en': en};
}

/// Ficha autocontenida de un sitio patrimonial (colección `sitios`).
class Site {
  const Site({
    required this.id,
    required this.name,
    required this.shortName,
    required this.tags,
    required this.image,
    required this.imageAlt,
    required this.description,
    required this.visitMinutes,
    required this.location,
    this.history,
    this.hours,
    this.address,
    this.source,
    this.consultedOn,
    this.imageCredit,
    this.openingHours,
  });

  final String id;
  final String name;
  final String shortName;
  final List<TagId> tags;

  /// Foto del sitio real (Wikimedia Commons o Alcaldía; ver la fuente en sitios.json).
  final String image;
  final Localized imageAlt;
  final Localized description;
  final Localized? history;
  final Localized? hours;
  final String? address;

  /// Fuente oficial o verificable del contenido (RF2).
  final String? source;
  final DateTime? consultedOn;

  /// Crédito de la imagen (autor o archivo de origen).
  final String? imageCredit;

  /// Horario de apertura estructurado para el motor de rutas; null = siempre abierto.
  final OpeningHours? openingHours;

  /// Duración sugerida de la visita a ritmo moderado, en minutos.
  final int visitMinutes;
  final LatLng location;

  factory Site.fromJson(Map<String, dynamic> json, {DateTime? defaultConsulted}) {
    Localized? loc(Object? v) => v is Map<String, dynamic> ? Localized.fromJson(v) : null;
    final ubicacion = json['ubicacion'] as Map<String, dynamic>;
    final fecha = json['fechaConsulta'] as String?;
    return Site(
      id: json['id'] as String,
      name: json['nombre'] as String,
      shortName: (json['nombreCorto'] ?? json['nombre']) as String,
      tags: (json['etiquetas'] as List).map((e) => TagId.values.byName(e as String)).toList(),
      image: json['imagen'] as String,
      imageAlt: Localized.fromJson(json['imagenAlt'] as Map<String, dynamic>),
      description: Localized.fromJson(json['descripcion'] as Map<String, dynamic>),
      history: loc(json['historia']),
      hours: loc(json['horario']),
      address: json['direccion'] as String?,
      source: json['fuente'] as String?,
      consultedOn: fecha != null ? DateTime.parse(fecha) : defaultConsulted,
      imageCredit: json['imagenCredito'] as String?,
      openingHours: json['horarioApertura'] is Map<String, dynamic>
          ? OpeningHours.fromJson(json['horarioApertura'] as Map<String, dynamic>)
          : null,
      visitMinutes: (json['duracionVisita'] as num).toInt(),
      location: LatLng((ubicacion['lat'] as num).toDouble(), (ubicacion['lng'] as num).toDouble()),
    );
  }
}

/// Horario de apertura: días (1 = lunes … 7 = domingo) y franja HH:MM.
class OpeningHours {
  const OpeningHours({required this.days, required this.opensMinute, required this.closesMinute});

  final Set<int> days;
  final int opensMinute;
  final int closesMinute;

  static int _parse(String hhmm) {
    final p = hhmm.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  factory OpeningHours.fromJson(Map<String, dynamic> json) => OpeningHours(
        days: ((json['dias'] as List?) ?? const [1, 2, 3, 4, 5, 6, 7]).map((e) => (e as num).toInt()).toSet(),
        opensMinute: _parse(json['abre'] as String),
        closesMinute: _parse(json['cierra'] as String),
      );

  /// ¿Se puede hacer una visita completa que empieza en [arrival] y dura [minutes]?
  bool allowsVisit(DateTime arrival, int minutes) {
    if (!days.contains(arrival.weekday)) return false;
    final start = arrival.hour * 60 + arrival.minute;
    return start >= opensMinute && start + minutes <= closesMinute;
  }
}

// ---- Perfil del visitante (RF3) ----

enum TimeBudget { h1, h2, h3, half }

enum Companion { solo, pareja, familia, amigos }

enum Pace { tranquilo, moderado, intenso }

enum StartPoint { ubicacion, parque }

class Profile {
  const Profile({
    required this.interests,
    required this.duration,
    required this.companion,
    required this.pace,
    required this.start,
  });

  final List<TagId> interests;
  final TimeBudget duration;
  final Companion companion;
  final Pace pace;
  final StartPoint start;

  Profile copyWith({
    List<TagId>? interests,
    TimeBudget? duration,
    Companion? companion,
    Pace? pace,
    StartPoint? start,
  }) =>
      Profile(
        interests: interests ?? this.interests,
        duration: duration ?? this.duration,
        companion: companion ?? this.companion,
        pace: pace ?? this.pace,
        start: start ?? this.start,
      );

  /// Caso de demostración para la sustentación.
  static const demo = Profile(
    interests: [TagId.historia, TagId.arquitectura],
    duration: TimeBudget.h2,
    companion: Companion.solo,
    pace: Pace.moderado,
    start: StartPoint.parque,
  );
}
