# Azure AD — Configuración rápida para DishBudget (Mobile PKCE + Web)

Este documento recopila los pasos mínimos para registrar tu aplicación en Azure Active Directory, configurar los redirect URIs para móvil y web (Firebase), y pegar el `Application (client) ID` en el proyecto Flutter.

Este archivo contiene instrucciones listas para copiar/pegar y varias opciones para no subir el client id al repositorio.

---

## 1) Resumen corto

- Registrar la app en Azure AD y copiar el `Application (client) ID`.
- Añadir Redirect URIs:
  - Móvil (PKCE): `com.example.primera_flut://auth` (ejemplo)
  - Web (Firebase handler): `https://<PROJECT_ID>.firebaseapp.com/__/auth/handler` (si usas Firebase web provider)
- Pegar el Client ID en `lib/services/auth_service.dart` o usar una variable de entorno.

---

## 2) Registrar la app en Azure (paso a paso)

1. Entra en https://portal.azure.com → Azure Active Directory → App registrations → New registration.
2. Nombre: `DishBudget Mobile` (o el que prefieras).
3. Supported account types: elige según tu caso (por ejemplo `Accounts in any organizational directory` para multi-tenant).
4. Registra la aplicación.
5. Copia el valor `Application (client) ID` desde la página Overview.

## 3) Configurar Authentication (Redirect URIs)

1. En la app registrada ve a **Authentication**.
2. Añade la plataforma para **Mobile and desktop applications** (o la que indique "Public client / native").
3. Añade el Redirect URI tipo "Public client / Native" con el esquema que usarás en la app móvil. Ejemplo:

```
com.example.primera_flut://auth
```

4. (Si usas Firebase web provider) añade también en Web:

```
https://<PROJECT_ID>.firebaseapp.com/__/auth/handler
```

5. Si tu app necesita permisos de Microsoft Graph, ve a **API permissions** y añade los permisos delegados: `openid`, `profile`, `email`, `offline_access`.

6. Si algunos permisos requieren consentimiento de administrador, en **API permissions** pulsa "Grant admin consent" (si tienes permisos) o solicita al admin que lo haga.

---

## 4) Valores a colocar en el código

Archivo: `lib/services/auth_service.dart`

Ejemplo (NO subir secretos si no quieres):

```dart
static const String _msClientId = 'xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx'; // pega aquí tu Application ID
static const String _msRedirectUri = 'com.example.primera_flut://auth';
static const String _msTenant = 'common';
```

### Alternativas sin commitear el Client ID

1) Usar variable de entorno y lectura en tiempo de ejecución (no recomendado para secretos en clientes, pero útil para evitar commits):

```dart
// no en producción: leer de dart-define
static final String _msClientId = const String.fromEnvironment('MS_CLIENT_ID', defaultValue: '');
```

Y en build/run:

```powershell
flutter run --dart-define=MS_CLIENT_ID=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
```

2) Guardarlo en un archivo local no incluido en el repo (por ejemplo `assets/.local_auth_config.dart`) y añadirlo a `.gitignore`.

---

## 5) Android / iOS (nativo)

### Android

- En `android/app/build.gradle.kts` confirma `applicationId`.
- En `android/app/src/main/AndroidManifest.xml` añade en tu `<activity>` (MainActivity) un `intent-filter` similar a:

```xml
<intent-filter android:label="flutter_auth">
  <action android:name="android.intent.action.VIEW" />
  <category android:name="android.intent.category.DEFAULT" />
  <category android:name="android.intent.category.BROWSABLE" />
  <data android:scheme="com.example.primera_flut" android:host="auth" />
</intent-filter>
```

### iOS

- En `ios/Runner/Info.plist` añade:

```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleTypeRole</key>
    <string>Editor</string>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>com.example.primera_flut</string>
    </array>
  </dict>
</array>
```

---

## 6) Debugging y pruebas

- Para Android usa `adb logcat` para ver errores nativos y logs de AppAuth.
- Para iOS usa la consola de Xcode.
- Si ves `AADSTS700016` revisa client id y redirect URI exactos.

---

## 7) Cómo puedo ayudarte ahora

1. Puedo pegar el `Application (client) ID` en `lib/services/auth_service.dart` si me lo das aquí. Dime si lo quieres en el repo o solo te doy el snippet para pegar.
2. Puedo crear un archivo local `.env` o usar `--dart-define` si no quieres commitear el Client ID.
3. Puedo generar y aplicar commits con el Client ID (si lo autorizas).

---

## Comandos útiles (PowerShell)

```powershell
cd 'C:\Users\Emersonx234\OneDrive\Desktop\primera_flut'
flutter pub get
flutter analyze
flutter run -d <device-id>
```

---

Archivo creado por el asistente para agilizar la configuración. Si quieres que inserte el Client ID en el código, pégalo aquí (ej.: `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`) y te lo incluyo en `lib/services/auth_service.dart` o te doy el snippet para añadir localmente.
