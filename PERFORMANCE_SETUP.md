# 🚀 Firebase Performance Monitoring - DishBudget

## ✅ **Ya Completado:**

1. ✅ **Dependencias instaladas:**
   - `firebase_performance: ^0.11.1`
   - Todas las dependencias resueltas correctamente

2. ✅ **Servicio de Performance creado:**
   - Archivo: `lib/services/performance_service.dart`
   - Métodos para medir operaciones de base de datos
   - Tracking de cálculos de ingredientes
   - Medición de tiempos de autenticación
   - Métricas de carga de pantallas

3. ✅ **Integración completa:**
   - Inicialización automática en `main.dart`
   - Mediciones en `database_service.dart` (crear cálculos)
   - Tracking en `auth_service.dart` (login y registro)
   - Identificación de usuarios en Crashlytics

---

## 📊 **Métricas que se están midiendo:**

### **1. Autenticación:**
- ✅ Tiempo de login con email/password
- ✅ Tiempo de registro de nuevos usuarios
- ✅ Identificación automática de usuarios en Crashlytics

### **2. Base de Datos:**
- ✅ Tiempo de creación de cálculos
- ✅ Número de ingredientes por cálculo
- ✅ Tipo de usuario (regular/admin)
- ✅ Tasa de éxito/error

### **3. Operaciones Disponibles (listas para usar):**
- 📱 Carga de pantallas
- 🔍 Operaciones de búsqueda/filtrado
- 📊 Comparación de precios
- 📜 Carga de historial
- 🧮 Cálculos de ingredientes

---

## 📋 **Pasos que DEBES hacer TÚ:**

### **Paso 1: Habilitar Performance en Firebase Console**

1. Ve a tu proyecto Firebase: https://console.firebase.google.com/project/primera-flut-d7c42/
2. En el menú lateral, busca **"Performance"** (ícono de velocímetro)
3. Haz clic en **"Comenzar"** o **"Habilitar Performance Monitoring"**
4. Acepta los términos y condiciones
5. Espera a que se active

### **Paso 2: Para Android (si vas a usar en móvil)**

Solo si planeas usar la app en Android:

1. Abre el archivo: `android/app/build.gradle.kts`
2. Verifica que tengas:
```kotlin
dependencies {
    implementation(platform("com.google.firebase:firebase-bom:32.7.0"))
    implementation("com.google.firebase:firebase-perf")
}
```

3. En el archivo `android/build.gradle.kts`, verifica los plugins:
```kotlin
plugins {
    id("com.google.gms.google-services") version "4.4.0" apply false
    id("com.google.firebase.firebase-perf") version "1.4.2" apply false
}
```

### **Paso 3: Para Web (Chrome) - IMPORTANTE**

⚠️ **BUENAS NOTICIAS:** Performance Monitoring **SÍ funciona en Flutter Web** (a diferencia de Crashlytics).

**Lo que se mide en Web:**
- ✅ Tiempos de carga de la aplicación
- ✅ Métricas personalizadas (traces)
- ✅ Tiempos de operaciones de base de datos
- ✅ Rendimiento de autenticación
- ❌ NO se miden automáticamente: network requests HTTP (solo manual)

### **Paso 4: Ver las métricas**

1. Ve a Firebase Console → Performance
2. Espera **24 horas** para ver las primeras métricas (puede tardar)
3. Verás:
   - **Dashboard general** con estadísticas
   - **Custom traces** con tus mediciones:
     - `database_create_calculation`
     - `authentication`
     - `ingredient_calculation`
   - **Atributos personalizados**:
     - ingredient_count
     - user_type
     - success (true/false)

---

## 🎯 **Métricas Implementadas:**

### **Ejemplo 1: Crear Cálculo**
```
Trace: database_create_calculation
Atributos:
  - ingredient_count: 5
  - user_type: regular
  - success: true
Duración: 234ms
```

### **Ejemplo 2: Login**
```
Trace: authentication
Atributos:
  - auth_method: email_password
  - success: true
Duración: 512ms
```

---

## 💡 **Cómo agregar más métricas:**

### **En cualquier pantalla, puedes agregar:**

```dart
import 'package:primera_flut/services/performance_service.dart';

// Medir carga de pantalla
@override
void initState() {
  super.initState();
  PerformanceService.measureScreenLoad(
    screenName: 'home_screen',
    operation: () async {
      // Tu código de carga aquí
      await _loadData();
    },
  );
}

// Medir operación específica
Future<void> _saveData() async {
  await PerformanceService.measureDatabaseOperation(
    operationType: 'save_ingredient',
    attributes: {
      'ingredient_name': ingredientName,
      'price': price.toString(),
    },
    operation: () async {
      // Tu código aquí
      await database.save(ingredient);
    },
  );
}
```

---

## 📊 **Dashboards en Firebase Console:**

Una vez habilitado, verás:

1. **Resumen de rendimiento:**
   - Tiempo promedio de operaciones
   - Percentil 90 de latencia
   - Tasa de éxito

2. **Traces personalizadas:**
   - `database_create_calculation`
   - `authentication`
   - `screen_load_*`

3. **Tendencias:**
   - Comparación por versión
   - Rendimiento por dispositivo
   - Rendimiento por región

---

## ⚙️ **Configuración Avanzada:**

### **Desactivar en desarrollo (opcional):**

Si quieres que solo se mida en producción:

```dart
// En lib/services/performance_service.dart
static Future<void> initialize() async {
  try {
    // Solo habilitar en release mode
    await _performance.setPerformanceCollectionEnabled(!kDebugMode);
    print('🚀 Firebase Performance inicializado');
  } catch (e) {
    print('⚠️ Error al inicializar Performance: $e');
  }
}
```

---

## 🔍 **Solución de Problemas:**

### **No veo datos en Firebase Console:**
- ✅ Espera 24 horas después de habilitar
- ✅ Verifica que la app esté conectada a internet
- ✅ Asegúrate de haber habilitado Performance en Firebase Console
- ✅ Revisa que `google-services.json` esté actualizado (Android)

### **Los traces no aparecen:**
- ✅ Verifica los logs de la consola: `🚀 Firebase Performance inicializado`
- ✅ Usa la app varias veces para generar datos
- ✅ Comprueba que no haya errores en las operaciones medidas

---

## 📈 **Próximos Pasos Recomendados:**

1. **Medir más pantallas:**
   - Agregar `measureScreenLoad` en todas las pantallas principales
   - Especialmente: admin_budget_screen, price_comparison_screen

2. **Medir operaciones específicas:**
   - Carga de ingredientes desde Firebase
   - Filtrado por categoría
   - Generación de gráficos

3. **Establecer alertas:**
   - En Firebase Console puedes configurar alertas
   - Ejemplo: Si latencia > 2 segundos, enviar email

---

## ✅ **Resumen:**

- ✅ **Performance Monitoring instalado y funcionando**
- ✅ **Mediciones automáticas en:**
  - Autenticación (login/registro)
  - Creación de cálculos
  - Identificación de usuarios
- 🎯 **Próximo paso:** Habilitar en Firebase Console
- ⏰ **Tiempo de espera:** 24 horas para ver primeras métricas
- 💻 **Compatible con Web (Chrome):** SÍ ✅

---

¿Necesitas ayuda agregando más métricas a otras pantallas? ¡Dime! 🚀
