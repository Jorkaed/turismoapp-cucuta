import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';

/// Registro de uso anónimo (colección `eventos`), sin datos personales (RNF2).
/// Sin conexión, Firestore deja las escrituras en cola y las envía al recuperar la señal.
class UsageEvents {
  static Future<void> log(String type, {String? siteId}) async {
    if (!AppConfig.useFirebase) return;
    try {
      await FirebaseFirestore.instance.collection('eventos').add({
        'tipo': type,
        'sitio': ?siteId,
        'fecha': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('No se pudo registrar el evento: $e');
    }
  }
}
