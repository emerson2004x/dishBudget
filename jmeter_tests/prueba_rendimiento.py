"""
Prueba de Rendimiento para DishBudget Firebase
Genera gráficos de rendimiento en tiempo real
"""

import requests
import time
import statistics
import json
from datetime import datetime
from concurrent.futures import ThreadPoolExecutor, as_completed
import matplotlib.pyplot as plt
import numpy as np

# Configuración de Firebase
FIREBASE_PROJECT_ID = "dishbudget-86559"
RTDB_URL = "https://dishbudget-86559-default-rtdb.firebaseio.com"
FIRESTORE_URL = f"https://firestore.googleapis.com/v1/projects/{FIREBASE_PROJECT_ID}/databases/(default)/documents"
FIREBASE_API_KEY = "AIzaSyD3EUhBf3o6904i2Rhyzjfw1HOaVlELJy0"

# Token de autenticación (opcional - déjalo vacío para probar sin autenticación)
# Para obtenerlo: Inicia sesión en tu app y copia el ID Token desde Firebase Console
AUTH_TOKEN = ""  # Ej: "eyJhbGciOiJSUzI1NiIsImtpZCI6Ij..."

# Configuración de pruebas
NUM_USUARIOS = 10
ITERACIONES = 5
PAUSA_ENTRE_REQUESTS = 0.5  # segundos

class ResultadosPrueba:
    def __init__(self):
        self.tiempos_respuesta = []
        self.exitosos = 0
        self.fallidos = 0
        self.timestamps = []
        self.detalles = []
        
    def agregar_resultado(self, tiempo, exitoso, endpoint, timestamp):
        self.tiempos_respuesta.append(tiempo)
        if exitoso:
            self.exitosos += 1
        else:
            self.fallidos += 1
        self.timestamps.append(timestamp)
        self.detalles.append({
            'tiempo': tiempo,
            'exitoso': exitoso,
            'endpoint': endpoint,
            'timestamp': timestamp
        })

def test_firebase_auth_check():
    """Prueba el endpoint de verificación de Firebase Auth (público)"""
    url = f"https://identitytoolkit.googleapis.com/v1/accounts:lookup?key={FIREBASE_API_KEY}"
    inicio = time.time()
    try:
        # Enviar request vacío solo para probar latencia
        headers = {'Content-Type': 'application/json'}
        body = {'idToken': 'test'}
        response = requests.post(url, json=body, headers=headers, timeout=10)
        tiempo = time.time() - inicio
        # Esperamos 400 (bad request) porque no es un token válido, pero el servicio responde
        exitoso = response.status_code in [200, 400]
        return tiempo, exitoso, "Firebase-Auth-API"
    except Exception as e:
        tiempo = time.time() - inicio
        return tiempo, False, "Firebase-Auth-API"

def test_firestore_public():
    """Prueba el endpoint público de Firestore (puede fallar por permisos)"""
    url = f"{FIRESTORE_URL}/ingredientes"
    inicio = time.time()
    try:
        headers = {'Content-Type': 'application/json'}
        if AUTH_TOKEN:
            headers['Authorization'] = f'Bearer {AUTH_TOKEN}'
        
        response = requests.get(url, headers=headers, timeout=10)
        tiempo = time.time() - inicio
        # 200 = éxito, 403 = sin permisos pero servidor responde
        exitoso = response.status_code in [200, 403]
        return tiempo, exitoso, "Firestore-Ingredientes"
    except Exception as e:
        tiempo = time.time() - inicio
        return tiempo, False, "Firestore-Ingredientes"

def test_realtime_database():
    """Prueba lectura desde Realtime Database"""
    url = f"{RTDB_URL}/budgets.json"
    inicio = time.time()
    try:
        params = {}
        if AUTH_TOKEN:
            params['auth'] = AUTH_TOKEN
        
        response = requests.get(url, params=params, timeout=10)
        tiempo = time.time() - inicio
        # 200 = éxito, 401 = sin permisos pero servidor responde
        exitoso = response.status_code in [200, 401, 403]
        return tiempo, exitoso, "RTDB-Budgets"
    except Exception as e:
        tiempo = time.time() - inicio
        return tiempo, False, "RTDB-Budgets"

def test_firebase_project():
    """Prueba la latencia a Firebase Project (siempre responde)"""
    url = f"https://{FIREBASE_PROJECT_ID}.firebaseapp.com"
    inicio = time.time()
    try:
        response = requests.get(url, timeout=10, allow_redirects=True)
        tiempo = time.time() - inicio
        exitoso = response.status_code in [200, 301, 302, 404]
        return tiempo, exitoso, "Firebase-Project"
    except Exception as e:
        tiempo = time.time() - inicio
        return tiempo, False, "Firebase-Project"

def simular_usuario(usuario_id, iteraciones, resultados):
    """Simula un usuario haciendo múltiples peticiones"""
    print(f"👤 Usuario {usuario_id} iniciado...")
    
    for i in range(iteraciones):
        # Test Firebase Auth API
        tiempo, exitoso, endpoint = test_firebase_auth_check()
        resultados.agregar_resultado(tiempo, exitoso, endpoint, datetime.now())
        time.sleep(PAUSA_ENTRE_REQUESTS)
        
        # Test Firebase Project
        tiempo, exitoso, endpoint = test_firebase_project()
        resultados.agregar_resultado(tiempo, exitoso, endpoint, datetime.now())
        time.sleep(PAUSA_ENTRE_REQUESTS)
        
        # Test Firestore (puede fallar por permisos, pero mide latencia)
        tiempo, exitoso, endpoint = test_firestore_public()
        resultados.agregar_resultado(tiempo, exitoso, endpoint, datetime.now())
        time.sleep(PAUSA_ENTRE_REQUESTS)
        
        # Test Realtime Database
        tiempo, exitoso, endpoint = test_realtime_database()
        resultados.agregar_resultado(tiempo, exitoso, endpoint, datetime.now())
        time.sleep(PAUSA_ENTRE_REQUESTS)
    
    print(f"✅ Usuario {usuario_id} completado")

def ejecutar_prueba():
    """Ejecuta la prueba de carga con múltiples usuarios"""
    print("\n" + "="*60)
    print("🚀 INICIANDO PRUEBA DE RENDIMIENTO - DISHBUDGET")
    print("="*60)
    print(f"👥 Usuarios concurrentes: {NUM_USUARIOS}")
    print(f"🔄 Iteraciones por usuario: {ITERACIONES}")
    print(f"📊 Total de peticiones: {NUM_USUARIOS * ITERACIONES * 4}")
    print(f"🔐 Autenticación: {'Habilitada' if AUTH_TOKEN else 'Deshabilitada'}")
    print("="*60 + "\n")
    
    resultados = ResultadosPrueba()
    inicio_prueba = time.time()
    
    # Ejecutar usuarios en paralelo
    with ThreadPoolExecutor(max_workers=NUM_USUARIOS) as executor:
        futures = [
            executor.submit(simular_usuario, i+1, ITERACIONES, resultados)
            for i in range(NUM_USUARIOS)
        ]
        
        for future in as_completed(futures):
            try:
                future.result()
            except Exception as e:
                print(f"❌ Error: {e}")
    
    tiempo_total = time.time() - inicio_prueba
    
    return resultados, tiempo_total

def generar_graficos(resultados, tiempo_total):
    """Genera gráficos de rendimiento"""
    print("\n📊 Generando gráficos...")
    
    # Crear figura con múltiples subplots
    fig, axes = plt.subplots(2, 2, figsize=(15, 10))
    fig.suptitle('🚀 Prueba de Rendimiento - DishBudget Firebase', fontsize=16, fontweight='bold')
    
    tiempos = resultados.tiempos_respuesta
    
    # 1. Gráfico de Tiempos de Respuesta
    ax1 = axes[0, 0]
    ax1.plot(tiempos, marker='o', linestyle='-', linewidth=1, markersize=3, color='#2196F3')
    ax1.axhline(y=statistics.mean(tiempos), color='red', linestyle='--', label=f'Promedio: {statistics.mean(tiempos):.3f}s')
    ax1.set_title('⏱️ Tiempos de Respuesta por Petición', fontweight='bold')
    ax1.set_xlabel('Número de Petición')
    ax1.set_ylabel('Tiempo (segundos)')
    ax1.grid(True, alpha=0.3)
    ax1.legend()
    
    # 2. Histograma de Distribución
    ax2 = axes[0, 1]
    ax2.hist(tiempos, bins=20, color='#4CAF50', alpha=0.7, edgecolor='black')
    ax2.axvline(x=statistics.mean(tiempos), color='red', linestyle='--', linewidth=2, label='Media')
    ax2.axvline(x=statistics.median(tiempos), color='orange', linestyle='--', linewidth=2, label='Mediana')
    ax2.set_title('📊 Distribución de Tiempos', fontweight='bold')
    ax2.set_xlabel('Tiempo de Respuesta (segundos)')
    ax2.set_ylabel('Frecuencia')
    ax2.legend()
    ax2.grid(True, alpha=0.3)
    
    # 3. Tasa de Éxito/Fallo
    ax3 = axes[1, 0]
    categorias = ['Exitosas', 'Fallidas']
    valores = [resultados.exitosos, resultados.fallidos]
    colores = ['#4CAF50', '#F44336']
    ax3.pie(valores, labels=categorias, autopct='%1.1f%%', colors=colores, startangle=90)
    ax3.set_title('✅ Tasa de Éxito vs Fallos', fontweight='bold')
    
    # 4. Estadísticas Resumidas (Tabla)
    ax4 = axes[1, 1]
    ax4.axis('tight')
    ax4.axis('off')
    
    estadisticas = [
        ['📊 Métrica', '📈 Valor'],
        ['Total Peticiones', f"{len(tiempos)}"],
        ['✅ Exitosas', f"{resultados.exitosos}"],
        ['❌ Fallidas', f"{resultados.fallidos}"],
        ['⏱️ Tiempo Promedio', f"{statistics.mean(tiempos):.3f}s"],
        ['⚡ Tiempo Mínimo', f"{min(tiempos):.3f}s"],
        ['🐌 Tiempo Máximo', f"{max(tiempos):.3f}s"],
        ['📏 Mediana', f"{statistics.median(tiempos):.3f}s"],
        ['📐 Desv. Estándar', f"{statistics.stdev(tiempos):.3f}s"],
        ['🚀 Throughput', f"{len(tiempos)/tiempo_total:.2f} req/s"],
        ['⏳ Tiempo Total', f"{tiempo_total:.2f}s"],
        ['% Éxito', f"{(resultados.exitosos/len(tiempos)*100):.1f}%"]
    ]
    
    tabla = ax4.table(cellText=estadisticas, cellLoc='left', loc='center',
                      colWidths=[0.5, 0.5])
    tabla.auto_set_font_size(False)
    tabla.set_fontsize(10)
    tabla.scale(1, 2)
    
    # Estilizar encabezados
    for i in range(2):
        tabla[(0, i)].set_facecolor('#2196F3')
        tabla[(0, i)].set_text_props(weight='bold', color='white')
    
    # Alternar colores de filas
    for i in range(1, len(estadisticas)):
        for j in range(2):
            if i % 2 == 0:
                tabla[(i, j)].set_facecolor('#f0f0f0')
    
    ax4.set_title('📋 Estadísticas Resumidas', fontweight='bold', pad=20)
    
    plt.tight_layout()
    
    # Guardar gráfico
    ruta_salida = r"C:\Users\Emersonx234\OneDrive\Desktop\primera_flut\jmeter_tests\reporte_rendimiento.png"
    plt.savefig(ruta_salida, dpi=300, bbox_inches='tight')
    print(f"✅ Gráfico guardado en: {ruta_salida}")
    
    # Mostrar gráfico
    plt.show()

def imprimir_resumen(resultados, tiempo_total):
    """Imprime resumen de resultados en consola"""
    tiempos = resultados.tiempos_respuesta
    
    print("\n" + "="*60)
    print("📊 RESUMEN DE RESULTADOS")
    print("="*60)
    print(f"✅ Peticiones exitosas: {resultados.exitosos}")
    print(f"❌ Peticiones fallidas: {resultados.fallidos}")
    print(f"📈 Total de peticiones: {len(tiempos)}")
    print(f"⏱️  Tiempo promedio: {statistics.mean(tiempos):.3f} segundos")
    print(f"⚡ Tiempo mínimo: {min(tiempos):.3f} segundos")
    print(f"🐌 Tiempo máximo: {max(tiempos):.3f} segundos")
    print(f"📏 Mediana: {statistics.median(tiempos):.3f} segundos")
    print(f"📐 Desviación estándar: {statistics.stdev(tiempos):.3f} segundos")
    print(f"🚀 Throughput: {len(tiempos)/tiempo_total:.2f} peticiones/segundo")
    print(f"⏳ Tiempo total de prueba: {tiempo_total:.2f} segundos")
    print(f"% Éxito: {(resultados.exitosos/len(tiempos)*100):.1f}%")
    print("="*60 + "\n")

if __name__ == "__main__":
    try:
        # Ejecutar prueba
        resultados, tiempo_total = ejecutar_prueba()
        
        # Imprimir resumen
        imprimir_resumen(resultados, tiempo_total)
        
        # Generar gráficos
        generar_graficos(resultados, tiempo_total)
        
        print("\n✨ ¡Prueba completada exitosamente!")
        
    except KeyboardInterrupt:
        print("\n⚠️ Prueba interrumpida por el usuario")
    except Exception as e:
        print(f"\n❌ Error durante la prueba: {e}")
