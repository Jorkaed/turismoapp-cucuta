import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'config/app_config.dart';
import 'data/sites_repository.dart';
import 'firebase_options.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Las pantallas están diseñadas en vertical: se bloquea la rotación.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  if (AppConfig.useFirebase) {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      // Sesión anónima: sin registro ni datos personales (RNF2).
      await FirebaseAuth.instance.signInAnonymously();
    } catch (e) {
      debugPrint('Firebase no inicializado: $e');
    }
  }

  final state = AppState(SitesRepository());
  runApp(TurismoApp(state: state));
  await state.init();
}
