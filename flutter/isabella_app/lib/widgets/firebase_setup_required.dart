import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Pantalla que se muestra cuando la app arranca en una plataforma para la que
/// todavía no hay configuración de Firebase (por ahora, iOS).
///
/// Evita el cierre silencioso al abrir: en lugar de morir antes de `runApp`,
/// la app abre y explica cómo completar la configuración.
class FirebaseSetupRequiredApp extends StatelessWidget {
  const FirebaseSetupRequiredApp({super.key});

  static const String setupCommand =
      'flutterfire configure --platforms=ios --project=caynst-flutter-app';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Isabella',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: Scaffold(
        backgroundColor: paper,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.cloud_off_outlined, size: 48, color: vermilion),
                    const SizedBox(height: 20),
                    Text('Falta configurar Firebase', style: fraunces(size: 30)),
                    const SizedBox(height: 8),
                    Text(
                      'Esta versión de iOS todavía no tiene las credenciales de '
                      'Firebase, así que la app no puede iniciar sesión ni leer '
                      'las tareas. En Android y en web funciona normal.',
                      style: karla(size: 15, color: pencil, height: 1.5),
                    ),
                    const SizedBox(height: 24),
                    Text('Se arregla ejecutando, en la Mac:', style: karla(size: 14, weight: 600)),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: sand.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: sand),
                      ),
                      child: SelectableText(
                        setupCommand,
                        style: karla(size: 13, color: ink).copyWith(fontFamily: 'monospace'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Necesita la cuenta de Google con acceso al proyecto de '
                      'Firebase. Después, vuelve a instalar la app con Run desde Xcode.',
                      style: karla(size: 13, color: pencil, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
