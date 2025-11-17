# 🔥 Configuración de Firebase Crashlytics para DishBudget

## ✅ **Ya Completado:**

1. ✅ **Dependencias instaladas:**
   - `firebase_crashlytics: ^5.0.2`
   - Todas las dependencias resueltas correctamente

2. ✅ **Servicio de Crashlytics creado:**
   - Archivo: `lib/services/crashlytics_service.dart`
   - Métodos implementados para reportar errores de cálculos
   - Logging de acciones de ingredientes
   - Tracking de operaciones exitosas

3. ✅ **Integración en la app:**
   - Inicialización automática en `main.dart`
   - Reportes de errores en `database_service.dart`
   - Captura de errores de Flutter Framework
   - Captura de errores asíncronos

---

## 📋 **Pasos que DEBES hacer TÚ:**

### **Paso 1: Habilitar Crashlytics en Firebase Console**

1. Ve a tu proyecto Firebase: https://console.firebase.google.com/project/primera-flut-d7c42/
2. En el menú lateral, busca **"Crashlytics"** (ícono de rayo)
3. Haz clic en **"Comenzar"** o **"Habilitar Crashlytics"**
4. Acepta los términos y condiciones
5. Espera a que se active (puede tomar unos minutos)

### **Paso 2: Configurar para Android (si vas a usar en móvil)**

Solo si planeas usar la app en Android, necesitas:

1. Abre el archivo: `android/app/build.gradle.kts`
2. Agrega al final del archivo (antes del último `}`):
```kotlin
dependencies {
    implementation(platform("com.google.firebase:firebase-bom:32.7.0"))
    implementation("com.google.firebase:firebase-crashlytics")
    implementation("com.google.firebase:firebase-analytics")
}
```

3. En el archivo `android/build.gradle.kts`, agrega en plugins:
```kotlin
plugins {
    id("com.android.application") version "8.1.0" apply false
    id("com.google.gms.google-services") version "4.4.0" apply false
    id("com.google.firebase.crashlytics") version "2.9.9" apply false
}
```

### **Paso 3: Para Web (Chrome) - IMPORTANTE**

⚠️ **NOTA CRÍTICA:** Crashlytics **NO funciona en Flutter Web (Chrome)**. 

**Estado actual:**
- ✅ **ARREGLADO:** La app ahora detecta automáticamente si está en web y desactiva Crashlytics
- ✅ La app funciona sin errores en Chrome
- ❌ Los reportes de Crashlytics NO se envían en web (solo funcionan en móviles)
- ℹ️ En web verás el mensaje: `⚠️ Crashlytics no disponible en Web`

**Alternativas para Web:**
- ✅ **Firebase Performance** - SÍ funciona en web (ya implementado)
- ✅ Los logs se muestran en la consola del navegador
- ✅ Firebase Analytics - Para eventos y tracking
- 💡 **Sentry** - Mejor opción para reportes de errores en web producción

### **Paso 4: Probar Crashlytics**

Cuando la app esté corriendo, puedes probar que funciona:

1. **Ir a la calculadora de ingredientes**
2. **Crear un cálculo** - Se registrará automáticamente:
   ```
   📊 Error de cálculo reportado: CreateCalculationError
   👤 Usuario identificado en Crashlytics: [tu-user-id]
   ```

3. **Para ver un error de prueba**, puedes agregar temporalmente en cualquier pantalla:
   ```dart
   ElevatedButton(
     onPressed: () => CrashlyticsService.testError(),
     child: Text('Test Crashlytics'),
   )
   ```

---

## 🎯 **Funcionalidades Implementadas:**

### **1. Reportes Automáticos de Errores en Cálculos:**
- ✅ Error al crear cálculo
- ✅ Error al actualizar cálculo
- ✅ Error al eliminar cálculo
- ✅ Error con adminId inválido

### **2. Logging de Acciones Exitosas:**
- ✅ Cálculo guardado correctamente
- ✅ Número de ingredientes
- ✅ Costo total
- ✅ Nombre del cálculo

### **3. Tracking de Ingredientes:**
- ✅ Acción (agregar, editar, eliminar)
- ✅ Nombre del ingrediente
- ✅ Precio
- ✅ Categoría

### **4. Información de Usuario:**
- ✅ ID de usuario automático
- ✅ Contexto de la sesión

---

## 📊 **Cómo ver los reportes:**

1. Ve a Firebase Console → Crashlytics
2. Espera 5-10 minutos después de un error (primera vez puede tardar más)
3. Verás:
   - Dashboard con estadística de errores
   - Lista de crashes por tipo
   - Stack traces completos
   - Información del dispositivo/navegador
   - Custom keys (calculation_name, ingredients_count, etc.)

---

## 🔍 **Ejemplo de datos que se envían:**

Cuando ocurre un error en un cálculo, se envía:
```json
{
  "errorType": "CreateCalculationError",
  "calculation_name": "Pizza Margherita",
  "ingredients_count": 5,
  "total_cost": 15000,
  "user_id": "EJZunCRYXBUgmVIn1eqElKKeTS32",
  "timestamp": "2025-11-16T10:30:00Z"
}
```

---

## ⚠️ **Limitaciones Importantes:**

### **Para Flutter Web (Chrome):**
- ❌ Los crashes NO se envían a Firebase Crashlytics
- ✅ Los errores se ven en console.log()
- ✅ Los logs funcionan localmente
- ℹ️ Crashlytics está diseñado para iOS/Android principalmente

### **Solución para Web:**
Si necesitas tracking de errores en producción web, usa:
- **Sentry** (https://sentry.io) - Mejor opción para web
- **Firebase Analytics** - Para eventos, no crashes
- **Google Cloud Logging** - Para logs avanzados

---

## 🚀 **Para habilitar en producción:**

1. En `lib/services/crashlytics_service.dart`, la línea:
   ```dart
   await _crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
   ```
   Ya está configurada para **solo enviar en modo release**.

2. Para compilar en release:
   ```bash
   flutter build web --release
   flutter build apk --release
   flutter build ios --release
   ```

---

## 📝 **Resumen:**

✅ **Ya está todo implementado en el código**
⏳ **Tú debes:** Habilitar Crashlytics en Firebase Console
⚠️ **Recuerda:** Crashlytics funciona mejor en móvil (Android/iOS)
💡 **Para web:** Considera alternativas como Sentry

---

¿Necesitas ayuda con alguno de estos pasos? ¡Dime y te ayudo! 🚀
