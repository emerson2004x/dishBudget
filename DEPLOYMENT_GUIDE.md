# 📱 Guía para Ejecutar DishBudget en Móvil y Web

## ✅ **Configuraciones Completadas:**

### 🌐 **Web (Chrome/Navegador):**
- ✅ Manifest.json actualizado con nombre "DishBudget"
- ✅ Meta tags para viewport responsive
- ✅ Soporte PWA (Progressive Web App)
- ✅ Tema color rojo (#F32121)
- ✅ Optimizado para móvil y desktop

### 📱 **Android:**
- ✅ Firebase configurado
- ✅ Google Services integrado
- ✅ Crashlytics deshabilitado en web (funciona solo en móvil)
- ✅ Performance Monitoring habilitado

---

## 🚀 **Cómo Ejecutar el Proyecto:**

### **1. En Web (Chrome):**

```bash
# Método 1: Ejecutar directamente
flutter run -d chrome

# Método 2: Compilar para producción
flutter build web --release

# Los archivos estarán en: build/web/
```

**Acceder desde móvil a la versión web:**
1. Ejecuta: `flutter run -d chrome`
2. En la consola verás algo como: `localhost:49699`
3. Obtén tu IP local:
   ```bash
   ipconfig
   # Busca "Dirección IPv4" (ej: 192.168.1.10)
   ```
4. En tu móvil, abre el navegador y ve a: `http://192.168.1.10:49699`

---

### **2. En Android (Dispositivo Físico):**

**Requisitos previos:**
1. ✅ Habilitar "Modo Desarrollador" en tu Android:
   - Ve a Ajustes → Acerca del teléfono
   - Toca 7 veces en "Número de compilación"
   - Se activará el modo desarrollador

2. ✅ Habilitar "Depuración USB":
   - Ve a Ajustes → Opciones de desarrollador
   - Activa "Depuración USB"

3. ✅ Conectar el dispositivo por USB al PC

**Verificar que el dispositivo esté conectado:**
```bash
flutter devices
```

Deberías ver algo como:
```
Android SDK built for x86 (mobile) • emulator-5554 • android-x86 • Android 12 (API 32)
POCO X3 (mobile) • abc123def • android-arm64 • Android 13 (API 33)
Chrome (web) • chrome • web-javascript • Google Chrome 120.0.6099.62
```

**Ejecutar en el dispositivo:**
```bash
# Si solo hay un dispositivo conectado
flutter run

# Si hay múltiples dispositivos, especifica cuál
flutter run -d abc123def

# Para ver la lista de dispositivos
flutter devices
```

---

### **3. En Android (Emulador):**

**Abrir Android Studio:**
1. Abre Android Studio
2. Ve a: Tools → Device Manager
3. Crea un nuevo Virtual Device o inicia uno existente
4. Espera a que el emulador inicie completamente

**Ejecutar en el emulador:**
```bash
flutter run
```

---

### **4. En iOS (Mac únicamente):**

```bash
# Abrir simulador de iOS
open -a Simulator

# Ejecutar en el simulador
flutter run

# Para dispositivo físico iOS
flutter run -d <device-id>
```

---

## 🔧 **Comandos Útiles:**

### **Verificar configuración:**
```bash
# Ver todos los dispositivos disponibles
flutter devices

# Verificar configuración de Flutter
flutter doctor

# Limpiar caché y rebuild
flutter clean
flutter pub get
```

### **Hot Reload y Hot Restart:**
Cuando la app esté corriendo:
- **r** → Hot Reload (recarga cambios rápidamente)
- **R** → Hot Restart (reinicia la app completamente)
- **q** → Quit (cerrar la app)

---

## 📊 **Compilar para Producción:**

### **Web:**
```bash
flutter build web --release
# Los archivos estarán en: build/web/
# Puedes subirlos a Firebase Hosting, Netlify, Vercel, etc.
```

### **Android APK:**
```bash
flutter build apk --release
# El APK estará en: build/app/outputs/flutter-apk/app-release.apk
```

### **Android App Bundle (para Google Play):**
```bash
flutter build appbundle --release
# El bundle estará en: build/app/outputs/bundle/release/app-release.aab
```

---

## 🎯 **Funcionalidades Multiplataforma:**

### ✅ **Funcionan en Web y Móvil:**
- Firebase Authentication (Email/Password)
- Firebase Realtime Database
- Firebase Performance Monitoring ✅
- Comparación de precios con gráficos
- Calculadora de ingredientes
- Historial de cálculos
- Interfaz de administrador

### ⚠️ **Solo Móvil:**
- Firebase Crashlytics (deshabilitado automáticamente en web)
- Login con Microsoft OAuth (mejor experiencia en móvil)

---

## 🐛 **Solución de Problemas:**

### **"No devices found":**
```bash
# Verificar que ADB detecte el dispositivo
adb devices

# Si no aparece, reiniciar ADB
adb kill-server
adb start-server
```

### **Error de compilación Android:**
```bash
# Limpiar proyecto
flutter clean
cd android
./gradlew clean
cd ..
flutter pub get
flutter run
```

### **Error "Execution failed for task ':app:processDebugGoogleServices'":**
- Verifica que `google-services.json` esté en `android/app/`
- Verifica que Firebase esté correctamente configurado

### **App muy lenta en debug:**
- Es normal en modo debug
- Compila en release para mejor rendimiento:
  ```bash
  flutter run --release
  ```

---

## 📱 **Características Específicas de Plataforma:**

### **Web:**
- ✅ Responsive design (se adapta a móvil y desktop)
- ✅ PWA instalable
- ✅ Funciona offline (con service worker)
- ❌ No soporta Crashlytics
- ✅ Performance Monitoring funcional

### **Android:**
- ✅ Todas las funcionalidades
- ✅ Crashlytics completo
- ✅ Performance Monitoring
- ✅ Notificaciones push (si se implementan)

### **iOS:**
- ✅ Todas las funcionalidades
- ✅ Crashlytics completo
- ✅ Performance Monitoring
- ⚠️ Requiere Mac para compilar

---

## 🎨 **Optimizaciones Implementadas:**

1. **Responsive Design:**
   - Se adapta automáticamente a diferentes tamaños de pantalla
   - Viewport configurado para móviles
   - Scrollable en pantallas pequeñas

2. **Performance:**
   - Crashlytics solo en móvil (no afecta web)
   - Performance Monitoring multiplataforma
   - Carga optimizada de Firebase

3. **PWA (Progressive Web App):**
   - Instalable en móvil desde el navegador
   - Funciona offline
   - Ícono en pantalla de inicio

---

## 📝 **Próximos Pasos Recomendados:**

1. **Para distribuir en Google Play Store:**
   - Crear cuenta de desarrollador ($25 USD una vez)
   - Firmar el APK con keystore
   - Subir el App Bundle

2. **Para distribuir en web:**
   - Compilar: `flutter build web --release`
   - Subir a Firebase Hosting, Netlify, o Vercel
   - Configurar dominio personalizado

3. **Para iOS App Store:**
   - Cuenta de desarrollador de Apple ($99 USD/año)
   - Compilar en Xcode
   - Subir a App Store Connect

---

¿Necesitas ayuda con algún paso específico? 🚀
