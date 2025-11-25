# 🚀 Guía de Pruebas de Rendimiento con JMeter para DishBudget

## 📋 Tabla de Contenidos
1. [Iniciar JMeter](#iniciar-jmeter)
2. [Abrir el Plan de Pruebas](#abrir-plan)
3. [Configurar las Pruebas](#configurar)
4. [Ejecutar las Pruebas](#ejecutar)
5. [Interpretar Resultados](#resultados)
6. [Pruebas Avanzadas](#avanzadas)

---

## 🎯 1. Iniciar JMeter {#iniciar-jmeter}

### Windows:
```powershell
cd C:\Users\Emersonx234\OneDrive\Desktop\apache-jmeter-5.6.3\bin
.\jmeter.bat
```

**O haz doble clic en:** `apache-jmeter-5.6.3\bin\jmeterw.cmd`

---

## 📂 2. Abrir el Plan de Pruebas {#abrir-plan}

1. **Abre JMeter** (se abrirá una ventana GUI)
2. **File → Open** (Ctrl+O)
3. Navega a: `C:\Users\Emersonx234\OneDrive\Desktop\primera_flut\jmeter_tests\DishBudget_Firebase_Test.jmx`
4. Haz clic en **Abrir**

---

## ⚙️ 3. Configurar las Pruebas {#configurar}

### Variables de Firebase (Ya configuradas):
- ✅ `FIREBASE_PROJECT_ID`: dishbudget-86559
- ✅ `FIREBASE_API_KEY`: Tu API key
- ✅ `RTDB_URL`: URL de Realtime Database

### Ajustar la carga de usuarios:

**En el panel izquierdo, haz clic en "Usuarios Concurrentes":**

```
Número de Hilos (usuarios): 10
Período de subida (segundos): 10
Contador de Iteraciones: 5
```

**Ejemplo de configuraciones:**

| Escenario | Usuarios | Ramp-up | Iteraciones |
|-----------|----------|---------|-------------|
| Prueba Ligera | 5 | 5 seg | 3 |
| Prueba Media | 10 | 10 seg | 5 |
| Prueba Pesada | 50 | 30 seg | 10 |
| Estrés | 100 | 60 seg | 20 |

---

## ▶️ 4. Ejecutar las Pruebas {#ejecutar}

### Desde la GUI:

1. **Guarda tu configuración:** File → Save (Ctrl+S)
2. **Limpia resultados previos:** Run → Clear All (Ctrl+Shift+E)
3. **Inicia la prueba:** Run → Start (Ctrl+R)
4. **Observa en tiempo real** en los listeners

### Desde Línea de Comandos (Modo no-GUI - Recomendado para pruebas grandes):

```powershell
cd C:\Users\Emersonx234\OneDrive\Desktop\apache-jmeter-5.6.3\bin

.\jmeter.bat -n -t "C:\Users\Emersonx234\OneDrive\Desktop\primera_flut\jmeter_tests\DishBudget_Firebase_Test.jmx" -l "C:\Users\Emersonx234\OneDrive\Desktop\primera_flut\jmeter_tests\resultados.jtl" -e -o "C:\Users\Emersonx234\OneDrive\Desktop\primera_flut\jmeter_tests\reporte_html"
```

**Parámetros:**
- `-n`: Modo no-GUI
- `-t`: Archivo de test plan
- `-l`: Archivo de resultados (log)
- `-e`: Generar reporte HTML
- `-o`: Carpeta de salida del reporte

---

## 📊 5. Interpretar Resultados {#resultados}

### Ver Resultados en Árbol 🌳
Muestra cada petición individual:
- ✅ Verde = Exitosa
- ❌ Rojo = Fallida
- Ver tiempos de respuesta

### Reporte Resumen 📈

| Métrica | Qué significa | Valor ideal |
|---------|---------------|-------------|
| **Samples** | Total de peticiones | - |
| **Average** | Tiempo promedio de respuesta | < 500ms excelente<br>< 1000ms bueno<br>> 2000ms malo |
| **Min** | Tiempo mínimo | - |
| **Max** | Tiempo máximo | Detecta picos de latencia |
| **Std. Dev** | Desviación estándar | Baja = consistente |
| **Error %** | % de errores | 0% = perfecto<br>< 1% = aceptable<br>> 5% = problema |
| **Throughput** | Peticiones/seg | Mayor = mejor |
| **KB/sec** | Ancho de banda | - |

### Gráfico de Resultados 📉
- **Línea de promedio**: Tendencia general
- **Línea de throughput**: Capacidad del sistema
- **Línea de desviación**: Consistencia

---

## 🔥 6. Pruebas Avanzadas {#avanzadas}

### A. Prueba de Estrés Progresivo

**Objetivo:** Encontrar el límite de tu aplicación

```
Paso 1: 10 usuarios → 5 min
Paso 2: 20 usuarios → 5 min
Paso 3: 50 usuarios → 5 min
Paso 4: 100 usuarios → 5 min
```

Observa en qué punto empiezan los errores.

### B. Prueba de Escritura en Firestore

**Agregar un nuevo HTTP Request:**

```
Método: POST
URL: https://firestore.googleapis.com/v1/projects/dishbudget-86559/databases/(default)/documents/budgets

Body (JSON):
{
  "fields": {
    "userId": {"stringValue": "test_${__threadNum}"},
    "amount": {"doubleValue": 100.50},
    "timestamp": {"timestampValue": "${__time(yyyy-MM-dd'T'HH:mm:ss'Z')}"}
  }
}
```

### C. Prueba con Autenticación

Para probar endpoints protegidos, necesitas:

1. **Obtener un ID Token de Firebase:**
   - Inicia sesión manualmente
   - Copia el ID Token desde las dev tools del navegador

2. **Agregar Header en JMeter:**
   ```
   Authorization: Bearer YOUR_ID_TOKEN_HERE
   ```

### D. Monitoreo Durante las Pruebas

**Firebase Console:**
- Abre: https://console.firebase.google.com/project/dishbudget-86559
- Ve a **Performance Monitoring**
- Ve a **Usage and Billing** → Database usage

**Observa:**
- Lecturas/escrituras por segundo
- Latencia
- Costos estimados

---

## 🎯 Métricas Clave para Firebase

### Firestore:
- **Lecturas por segundo:** < 10,000 (límite del plan Spark gratis)
- **Latencia promedio:** 50-200ms es normal
- **Writes por segundo:** < 10,000

### Realtime Database:
- **Conexiones concurrentes:** < 100 (gratis), < 100,000 (pago)
- **Datos descargados:** < 1GB/mes (gratis)

---

## ⚠️ Advertencias Importantes

1. **🚨 Cuota Gratuita de Firebase:**
   - El plan Spark (gratis) tiene límites
   - No hagas pruebas muy agresivas o podrías agotar tu cuota
   - Firebase podría cobrar si excedes límites

2. **💰 Cuidado con Costos:**
   - Cada lectura/escritura cuenta
   - Monitorea el uso en Firebase Console

3. **🔒 Seguridad:**
   - No expongas tus API Keys en repositorios públicos
   - Usa reglas de seguridad en Firebase

4. **⏱️ Realismo:**
   - Simula escenarios reales (no 1000 usuarios simultáneos si tu app es pequeña)

---

## 📞 Comandos Rápidos

### Iniciar JMeter:
```powershell
cd C:\Users\Emersonx234\OneDrive\Desktop\apache-jmeter-5.6.3\bin
.\jmeter.bat
```

### Ejecutar prueba en modo consola:
```powershell
.\jmeter.bat -n -t "..\..\..\primera_flut\jmeter_tests\DishBudget_Firebase_Test.jmx" -l "..\..\..\primera_flut\jmeter_tests\resultados.jtl"
```

### Generar reporte HTML desde resultados existentes:
```powershell
.\jmeter.bat -g "..\..\..\primera_flut\jmeter_tests\resultados.jtl" -o "..\..\..\primera_flut\jmeter_tests\reporte_html"
```

---

## 🎓 Próximos Pasos

1. ✅ Ejecuta la prueba básica (10 usuarios, 5 iteraciones)
2. ✅ Revisa los resultados
3. ✅ Incrementa gradualmente la carga
4. ✅ Identifica cuellos de botella
5. ✅ Optimiza tu código si es necesario

---

## 📚 Recursos Adicionales

- **JMeter Docs:** https://jmeter.apache.org/usermanual/
- **Firebase Limits:** https://firebase.google.com/docs/firestore/quotas
- **Firebase Performance:** https://firebase.google.com/docs/perf-mon

---

¡Buena suerte con tus pruebas! 🚀
