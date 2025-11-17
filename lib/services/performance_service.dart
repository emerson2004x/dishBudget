import 'package:firebase_performance/firebase_performance.dart';

class PerformanceService {
  static final FirebasePerformance _performance = FirebasePerformance.instance;

  /// Inicializa Performance Monitoring
  static Future<void> initialize() async {
    try {
      // Habilitar la recopilación automática de datos
      await _performance.setPerformanceCollectionEnabled(true);
      print('🚀 Firebase Performance inicializado');
    } catch (e) {
      print('⚠️ Error al inicializar Performance: $e');
    }
  }

  /// Medir el tiempo de carga de una pantalla
  static Future<T> measureScreenLoad<T>({
    required String screenName,
    required Future<T> Function() operation,
  }) async {
    final trace = _performance.newTrace('screen_load_$screenName');
    await trace.start();
    
    try {
      final result = await operation();
      trace.putAttribute('screen_name', screenName);
      trace.putAttribute('success', 'true');
      return result;
    } catch (e) {
      trace.putAttribute('success', 'false');
      trace.putAttribute('error', e.toString());
      rethrow;
    } finally {
      await trace.stop();
    }
  }

  /// Medir el tiempo de una operación de base de datos
  static Future<T> measureDatabaseOperation<T>({
    required String operationType,
    required Future<T> Function() operation,
    Map<String, String>? attributes,
  }) async {
    final trace = _performance.newTrace('database_$operationType');
    await trace.start();
    
    try {
      // Agregar atributos personalizados
      if (attributes != null) {
        attributes.forEach((key, value) {
          trace.putAttribute(key, value);
        });
      }
      
      final result = await operation();
      trace.putAttribute('success', 'true');
      return result;
    } catch (e) {
      trace.putAttribute('success', 'false');
      trace.putAttribute('error', e.toString());
      rethrow;
    } finally {
      await trace.stop();
    }
  }

  /// Medir cálculo de ingredientes
  static Future<T> measureCalculation<T>({
    required int ingredientCount,
    required Future<T> Function() calculation,
  }) async {
    final trace = _performance.newTrace('ingredient_calculation');
    await trace.start();
    
    try {
      trace.putAttribute('ingredient_count', ingredientCount.toString());
      trace.incrementMetric('total_calculations', 1);
      
      final result = await calculation();
      trace.putAttribute('success', 'true');
      return result;
    } catch (e) {
      trace.putAttribute('success', 'false');
      trace.putAttribute('error', e.toString());
      rethrow;
    } finally {
      await trace.stop();
    }
  }

  /// Medir tiempo de autenticación
  static Future<T> measureAuthentication<T>({
    required String authMethod,
    required Future<T> Function() operation,
  }) async {
    final trace = _performance.newTrace('authentication');
    await trace.start();
    
    try {
      trace.putAttribute('auth_method', authMethod);
      final result = await operation();
      trace.putAttribute('success', 'true');
      return result;
    } catch (e) {
      trace.putAttribute('success', 'false');
      trace.putAttribute('error_type', e.runtimeType.toString());
      rethrow;
    } finally {
      await trace.stop();
    }
  }

  /// Medir carga de historial
  static Future<T> measureHistoryLoad<T>({
    required int itemCount,
    required Future<T> Function() operation,
  }) async {
    final trace = _performance.newTrace('history_load');
    await trace.start();
    
    try {
      final result = await operation();
      trace.putAttribute('item_count', itemCount.toString());
      trace.incrementMetric('history_loads', 1);
      trace.putAttribute('success', 'true');
      return result;
    } catch (e) {
      trace.putAttribute('success', 'false');
      rethrow;
    } finally {
      await trace.stop();
    }
  }

  /// Medir comparación de precios
  static Future<T> measurePriceComparison<T>({
    required int comparisonCount,
    required Future<T> Function() operation,
  }) async {
    final trace = _performance.newTrace('price_comparison');
    await trace.start();
    
    try {
      trace.putAttribute('comparison_count', comparisonCount.toString());
      final result = await operation();
      trace.putAttribute('success', 'true');
      return result;
    } catch (e) {
      trace.putAttribute('success', 'false');
      rethrow;
    } finally {
      await trace.stop();
    }
  }

  /// Crear una traza personalizada
  static Trace createCustomTrace(String traceName) {
    return _performance.newTrace(traceName);
  }

  /// Registrar una métrica de red HTTP (para APIs externas)
  static HttpMetric? httpMetric(String url, HttpMethod method) {
    try {
      return _performance.newHttpMetric(url, method);
    } catch (e) {
      print('⚠️ Error al crear HTTP metric: $e');
      return null;
    }
  }

  /// Medir operación de búsqueda/filtrado
  static Future<T> measureSearch<T>({
    required String searchType,
    required int resultCount,
    required Future<T> Function() operation,
  }) async {
    final trace = _performance.newTrace('search_operation');
    await trace.start();
    
    try {
      trace.putAttribute('search_type', searchType);
      trace.putAttribute('result_count', resultCount.toString());
      final result = await operation();
      trace.putAttribute('success', 'true');
      return result;
    } catch (e) {
      trace.putAttribute('success', 'false');
      rethrow;
    } finally {
      await trace.stop();
    }
  }

  /// Logging simple de eventos de performance
  static Future<void> logPerformanceEvent({
    required String eventName,
    Map<String, String>? attributes,
  }) async {
    final trace = _performance.newTrace(eventName);
    await trace.start();
    
    if (attributes != null) {
      attributes.forEach((key, value) {
        trace.putAttribute(key, value);
      });
    }
    
    await trace.stop();
  }
}
