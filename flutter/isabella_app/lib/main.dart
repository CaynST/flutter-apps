import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'widgets/firebase_setup_required.dart';

const bool useEmulator =
    bool.fromEnvironment('USE_EMULATOR', defaultValue: false);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on UnsupportedError catch (error) {
    // Plataforma sin credenciales de Firebase (hoy: iOS). En vez de cerrarse
    // al abrir, la app muestra cómo terminar la configuración.
    debugPrint('Firebase sin configurar para esta plataforma: $error');
    runApp(const FirebaseSetupRequiredApp());
    return;
  } on FirebaseException catch (error) {
    debugPrint('No se pudo inicializar Firebase: $error');
    runApp(const FirebaseSetupRequiredApp());
    return;
  }
  if (useEmulator) {
    await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
    FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
  }
  runApp(const IsabellaApp());
}
