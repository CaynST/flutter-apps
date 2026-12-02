# Instalar las apps en un iPhone desde una Mac

Guía para instalar las cinco apps de este repo en un iPhone real usando una Mac con Xcode y un **Apple ID gratuito** (sin Apple Developer Program).

La red no importa: Xcode instala por cable y registra el iPhone en el perfil de firma. Solo hace falta un cable **USB‑C a USB‑C** (iPhone 15 o posterior) o **USB‑C a Lightning**, y que la Mac tenga Xcode.

---

## Requisitos

- Mac con **Xcode 26** (App Store). Xcode 26 es obligatorio para `caynst_app` e `isabella_app`, porque su Firebase iOS SDK 13 exige Swift 6.2; las otras tres compilan con Xcode más viejo.
- **Flutter** instalado (`brew install --cask flutter` o desde flutter.dev).
- Cable USB‑C y el iPhone desbloqueado.
- Apple ID normal (el mismo con el que bajas apps). No hace falta pagar nada.

Verifica la Mac:

```bash
flutter doctor -v      # debe salir Xcode ✓ y CocoaPods no es necesario
```

Los proyectos usan **Swift Package Manager**, así que no hay que ejecutar `pod install`.

---

## 1. Preparar el iPhone (una sola vez)

1. Conéctalo a la Mac con el cable. En el iPhone pulsa **Confiar** e introduce el código.
2. Activa el **Modo de desarrollador**: `Ajustes → Privacidad y seguridad → Modo de desarrollador` → activar y **reiniciar**.
   Si esa opción no aparece todavía, es normal: sale después de que Xcode vea el dispositivo por primera vez. Conéctalo, abre Xcode y vuelve a mirar.

---

## 2. Configurar la firma en Xcode (una vez por app, ~1 minuto)

```bash
cd camara/saul_camara          # o la ruta de la app que quieras instalar
flutter pub get
open ios/Runner.xcworkspace    # el .xcworkspace, NO el .xcodeproj
```

Dentro de Xcode:

1. Panel izquierdo → selecciona el proyecto **Runner** → target **Runner**.
2. Pestaña **Signing & Capabilities**.
3. Marca **Automatically manage signing**.
4. En **Team** → *Add Account…* → inicia sesión con tu Apple ID. Se crea el equipo **Personal Team**.
5. Si Xcode muestra *"The bundle identifier is not available"* o *"Failed to register bundle identifier"*, cambia el **Bundle Identifier** por uno tuyo, por ejemplo `com.tuapellido.saulcamara`.
6. Espera a que abajo aparezca **Signing Certificate: Apple Development: tu@correo**.

---

## 3. Instalar

- Con el iPhone conectado y seleccionado como destino arriba (junto al botón ▶), pulsa **Run** (⌘R).
- O desde la terminal, sin abrir Xcode (después del paso 2):

```bash
flutter devices                 # copia el id del iPhone
flutter run --release -d <id-del-iphone>
```

Al terminar, si iOS dice *"Desarrollador no confiable"*:
`Ajustes → General → VPN y gestión de dispositivos → Apple Development: tu@correo → Confiar`.

---

## Las cinco apps

| App | Ruta | Bundle ID actual | Nota |
| --- | --- | --- | --- |
| Saúl Cámara | `camara/saul_camara` | `com.example.saulCamara` | Pide permisos de cámara y fotos. |
| Isabella Cámara | `camara/isabella_camara` | `com.example.isabellaCamara` | Pide permisos de cámara y fotos. |
| Caynst | `flutter/caynst_app` | `com.example.caynstApp` | **Se cierra al abrir**: falta Firebase para iOS. |
| Isabella | `flutter/isabella_app` | `com.cayn.isabellaApp` | **Se cierra al abrir**: falta Firebase para iOS. |
| Maps and Geolocation | `flutter-mapas/maps_and_geolocation` | `com.example.mapsAndGeolocation` | Pide permiso de ubicación. |

---

## Límites del Apple ID gratuito

- **3 apps instaladas a la vez.** Para probar las cinco, instala tres, borra una y sigue con la siguiente.
- La firma caduca a los **7 días**: la app deja de abrirse y hay que volver a pulsar Run desde la Mac.
- Máximo **10 App IDs nuevos por semana**.

Para evitar reinstalar cada semana: `Window → Devices and Simulators → Connect via network` permite re-firmar por WiFi, pero el iPhone tiene que estar en la misma red que la Mac.

---

## Las dos apps de Firebase

`caynst_app` e `isabella_app` compilan e instalan, pero su `lib/firebase_options.dart` no tiene configuración para iOS. Para arreglarlo hace falta la **cuenta de Google con acceso al proyecto `caynst-flutter-app`** (no se puede hacer desde el repo, Apple/Google exigen autenticarse):

```bash
npm install -g firebase-tools
firebase login

# desde la raíz del repo
./scripts/ios-firebase-setup.sh flutter/isabella_app
./scripts/ios-firebase-setup.sh flutter/caynst_app
```

O manualmente, dentro de cada app:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --platforms=ios --project=caynst-flutter-app
```

Eso crea la app iOS en Firebase, añade el bloque iOS a `firebase_options.dart` y genera `GoogleService-Info.plist`. Después, Run otra vez.

`isabella_app` ya no se cierra al abrir cuando falta esa configuración: muestra una pantalla de aviso con el comando exacto. También se le añadió `NSPhotoLibraryUsageDescription` en el `Info.plist`, necesario para el selector de foto de perfil.

---

## Problemas comunes

| Síntoma | Solución |
| --- | --- |
| `Unable to install … not supported` | Falta el Modo de desarrollador o reiniciar tras activarlo. |
| `Untrusted Developer` | Confiar en el perfil en *VPN y gestión de dispositivos*. |
| `The bundle identifier is not available` | Cambia el Bundle Identifier a uno único. |
| `No signing certificate found` | Xcode → Settings → Accounts → añade tu Apple ID y elige el Team. |
| `Could not resolve package dependencies … firebase-ios-sdk` | Xcode anterior a 26; actualiza Xcode. |
| La app deja de abrir a los 7 días | Re-firma: Run desde Xcode o `flutter run`. |
| Pide contraseña de administrador | Es para instalar componentes de Xcode la primera vez. |

---

## Alternativas

- **IPAs ya compiladas**: el workflow `.github/workflows/ios-ipa.yml` las genera en Actions → *iOS IPA (sin firmar)* → *Artifacts*. Salen sin firmar y hay que re-firmarlas (Sideloadly/AltStore) para instalarlas.
- **AltStore/AltServer en la Mac**: instala AltStore en el iPhone y desde ahí se cargan las `.ipa` por WiFi, con renovación automática cada 7 días. Mismos límites de cuenta gratuita.
- **Apple Developer (99 USD/año)**: permite TestFlight; el iPhone instala desde la app TestFlight sin cable y sin caducar a los 7 días.
