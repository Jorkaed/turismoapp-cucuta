import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../config/app_config.dart';
import 'models.dart';

/// Capa de acceso a datos: repositorio del catálogo + caché sin conexión.
///
/// - Con Firebase activo, lee la colección `sitios` de Cloud Firestore. Firestore
///   guarda una copia local, así que los datos ya consultados siguen disponibles
///   sin conexión (RNF1). Si la lectura falla, usa el catálogo empaquetado.
/// - Sin Firebase, lee `assets/data/sitios.json`.
///
/// La app solo LEE el catálogo; las Security Rules impiden escribirlo (RNF3).
class SitesRepository {
  List<Site> _sites = const [];
  List<Site> get sites => _sites;

  Site byId(String id) => _sites.firstWhere((s) => s.id == id);

  Future<List<Site>> load() async {
    if (AppConfig.useFirebase) {
      try {
        final snap = await FirebaseFirestore.instance.collection('sitios').orderBy('nombre').get();
        if (snap.docs.isNotEmpty) {
          _sites = snap.docs.map((d) => Site.fromJson({'id': d.id, ...d.data()})).toList();
          return _sites;
        }
      } catch (e) {
        debugPrint('Firestore no disponible, usando catálogo local: $e');
      }
    }
    _sites = await _loadBundled();
    return _sites;
  }

  Future<List<Site>> _loadBundled() async {
    final raw = await rootBundle.loadString('assets/data/sitios.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final fallbackDate = DateTime.tryParse(json['fechaConsultaPorDefecto'] as String? ?? '');
    return (json['sitios'] as List)
        .map((e) => Site.fromJson(e as Map<String, dynamic>, defaultConsulted: fallbackDate))
        .toList();
  }
}
