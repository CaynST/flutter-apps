#!/usr/bin/env bash
#
# Genera la configuración de Firebase para iOS en una de las apps del repo.
#
# Uso:
#   ./scripts/ios-firebase-setup.sh flutter/isabella_app
#   ./scripts/ios-firebase-setup.sh flutter/caynst_app
#
# Requiere:
#   - macOS con Xcode
#   - firebase-tools:  npm i -g firebase-tools   &&  firebase login
#   - flutterfire_cli: dart pub global activate flutterfire_cli
#
# Necesita una cuenta de Google con acceso al proyecto de Firebase.

set -euo pipefail

PROJECT_ID="caynst-flutter-app"
APP_DIR="${1:-}"

if [[ -z "$APP_DIR" ]]; then
  echo "Uso: $0 <ruta-de-la-app>"
  echo "Ejemplo: $0 flutter/isabella_app"
  exit 1
fi

if [[ ! -f "$APP_DIR/pubspec.yaml" ]]; then
  echo "Error: '$APP_DIR' no parece un proyecto Flutter (falta pubspec.yaml)."
  exit 1
fi

if ! command -v firebase >/dev/null 2>&1; then
  echo "Falta Firebase CLI. Instálalo con:"
  echo "  npm install -g firebase-tools"
  echo "y después inicia sesión con:"
  echo "  firebase login"
  exit 1
fi

if ! command -v flutterfire >/dev/null 2>&1; then
  echo "Instalando flutterfire_cli…"
  dart pub global activate flutterfire_cli
  export PATH="$PATH:$HOME/.pub-cache/bin"
fi

cd "$APP_DIR"

echo "→ Proyecto: $APP_DIR"
echo "→ Firebase: $PROJECT_ID"
echo

flutter pub get
flutterfire configure --platforms=ios --project="$PROJECT_ID"

echo
echo "Listo. 'lib/firebase_options.dart' ya tiene el bloque de iOS."
echo "Vuelve a instalar la app desde Xcode (Run) o con: flutter run --release"
