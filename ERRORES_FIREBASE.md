# 🔥 ERRORES COMUNES DE FIREBASE - DIAGNÓSTICO DISHBUDGET

## 📊 ANÁLISIS DE ERRORES POSIBLES

### 🚫 **1. ERRORES DE AUTENTICACIÓN**
```
❌ Usuario no autenticado
❌ Token de autenticación expirado
❌ Configuración incorrecta de Firebase Auth
```

**SOLUCIONES:**
- Verificar que el usuario esté logueado correctamente
- Comprobar configuración en `firebase_options.dart`
- Revisar reglas de Firebase Authentication

### 🚫 **2. ERRORES DE REGLAS DE FIREBASE DATABASE**
```
❌ Permission denied (reglas muy restrictivas)
❌ Timeout en escritura (reglas bloqueando acceso)
❌ Path no permitido por reglas de seguridad
```

**REGLAS RECOMENDADAS:**
```json
{
  "rules": {
    "users": {
      "$uid": {
        ".read": "$uid === auth.uid",
        ".write": "$uid === auth.uid"
      }
    },
    "admins": {
      "$uid": {
        ".read": "$uid === auth.uid",
        ".write": "$uid === auth.uid"
      }
    }
  }
}
```

### 🚫 **3. ERRORES DE CONFIGURACIÓN**
```
❌ firebase_options.dart mal configurado
❌ Firebase no inicializado correctamente
❌ Proyecto Firebase incorrecto
```

**VERIFICACIONES:**
- Confirmar proyecto: `dishbudget-86559`
- Verificar API keys en firebase_options.dart
- Comprobar inicialización en main.dart

### 🚫 **4. ERRORES DE CONECTIVIDAD**
```
❌ Timeout en conexión (más de 10-15 segundos)
❌ Error de red o internet
❌ Firebase Realtime Database inactivo
```

**SOLUCIONES:**
- Verificar conexión a internet
- Comprobar estado de Firebase Console
- Aumentar timeout en operaciones críticas

### 🚫 **5. ERRORES DE DATOS/FORMATO**
```
❌ Error parseando fechas desde Firebase
❌ Datos corruptos en estructura de cálculos
❌ Incompatibilidad de tipos de datos
```

**YA SOLUCIONADO EN EL CÓDIGO:**
- ✅ Parsing mejorado de fechas con múltiples formatos
- ✅ Manejo de errores individual por cálculo
- ✅ Validación de tipos de datos

## 🛠️ HERRAMIENTAS DE DIAGNÓSTICO IMPLEMENTADAS

### **1. Diagnóstico Completo** (Menú → Diagnóstico Completo)
- ✅ Verifica autenticación
- ✅ Prueba escritura básica
- ✅ Prueba escritura de cálculos
- ✅ Identifica errores específicos
- ✅ Sugiere soluciones

### **2. Prueba de Firebase** (Menú → Probar Firebase)
- ✅ Test básico de conectividad
- ✅ Verificación de escritura
- ✅ Logs detallados en consola

### **3. Limpieza de Datos** (Menú → Limpiar datos de prueba)
- ✅ Elimina cálculos de testing
- ✅ Limpia datos temporales
- ✅ Mantiene datos reales del usuario

## 🔍 CÓMO USAR EL DIAGNÓSTICO

1. **Abrir la app** e ir al menú de 3 puntos (⋮)
2. **Seleccionar "Diagnóstico Completo"**
3. **Revisar el resultado:**
   - 🟢 **Verde**: Todo funcionando
   - 🟠 **Naranja**: Problemas menores
   - 🔴 **Rojo**: Errores críticos

## 📱 ERRORES TÍPICOS QUE VERÁS

### **Error típico #1: Timeout**
```
Error: Timeout al guardar en Firebase
Solución: Revisar reglas de Firebase Database
```

### **Error típico #2: Permission Denied**
```
Error: Permission denied en escritura
Solución: Verificar reglas de seguridad y autenticación
```

### **Error típico #3: Usuario no autenticado**
```
Error: Usuario no autenticado
Solución: Volver a iniciar sesión
```

## 🔗 ENLACES ÚTILES

- **Firebase Console**: https://console.firebase.google.com/project/dishbudget-86559
- **Reglas Database**: https://console.firebase.google.com/project/dishbudget-86559/database/dishbudget-86559-default-rtdb/rules
- **Authentication**: https://console.firebase.google.com/project/dishbudget-86559/authentication/users

## 🚀 PRÓXIMOS PASOS

1. **Ejecutar diagnóstico** desde la app
2. **Revisar logs** en consola de Flutter
3. **Verificar reglas** en Firebase Console si hay errores
4. **Contactar** si persisten problemas específicos

---
*Generado automáticamente - Fecha: $(Get-Date)*