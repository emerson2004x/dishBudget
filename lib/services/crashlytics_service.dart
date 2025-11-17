import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

class CrashlyticsService {
  static FirebaseCrashlytics? get _crashlytics => 
      kIsWeb ? null : FirebaseCrashlytics.instance;

  /// Inicializa Crashlytics con configuración personalizada
  static Future<void> initialize() async {
    // Crashlytics NO funciona en web
    if (kIsWeb) {
      print('⚠️ Crashlytics no disponible en Web');
      return;
    }

    // Solo habilitar Crashlytics en modo release
    await _crashlytics?.setCrashlyticsCollectionEnabled(!kDebugMode);

    // Capturar errores de Flutter Framework
    FlutterError.onError = _crashlytics?.recordFlutterFatalError;

    // Capturar errores asíncronos
    PlatformDispatcher.instance.onError = (error, stack) {
      _crashlytics?.recordError(error, stack, fatal: true);
      return true;
    };

    print('🔥 Crashlytics inicializado correctamente');
  }

  /// Reportar error de cálculo
  static Future<void> reportCalculationError({
    required String errorType,
    required String errorMessage,
    Map<String, dynamic>? calculationData,
    StackTrace? stackTrace,
  }) async {
    if (kIsWeb) return; // No disponible en web
    
    try {
      // Registrar datos del cálculo
      if (calculationData != null) {
        await _crashlytics?.setCustomKey('calculation_type', errorType);
        await _crashlytics?.setCustomKey('calculation_error', errorMessage);
        
        // Agregar información detallada
        calculationData.forEach((key, value) {
          _crashlytics?.setCustomKey(key, value.toString());
        });
      }

      // Registrar el error
      await _crashlytics?.recordError(
        Exception('Calculation Error: $errorType - $errorMessage'),
        stackTrace ?? StackTrace.current,
        reason: errorMessage,
        fatal: false,
      );

      print('📊 Error de cálculo reportado: $errorType');
    } catch (e) {
      print('⚠️ Error al reportar a Crashlytics: $e');
    }
  }

  /// Reportar error general
  static Future<void> reportError({
    required dynamic error,
    StackTrace? stackTrace,
    String? reason,
    bool fatal = false,
  }) async {
    if (kIsWeb) return;
    try {
      await _crashlytics?.recordError(
        error,
        stackTrace ?? StackTrace.current,
        reason: reason,
        fatal: fatal,
      );
      print('📝 Error reportado a Crashlytics');
    } catch (e) {
      print('⚠️ Error al reportar a Crashlytics: $e');
    }
  }

  /// Registrar evento personalizado (breadcrumb)
  static Future<void> log(String message) async {
    if (kIsWeb) return;
    try {
      await _crashlytics?.log(message);
    } catch (e) {
      print('⚠️ Error al registrar log: $e');
    }
  }

  /// Establecer ID de usuario
  static Future<void> setUserId(String userId) async {
    if (kIsWeb) return;
    try {
      await _crashlytics?.setUserIdentifier(userId);
      print('👤 Usuario identificado en Crashlytics: $userId');
    } catch (e) {
      print('⚠️ Error al establecer usuario: $e');
    }
  }

  /// Registrar información de ingrediente
  static Future<void> logIngredientAction({
    required String action,
    required String ingredientName,
    double? price,
    String? category,
  }) async {
    if (kIsWeb) return;
    try {
      await _crashlytics?.log('Ingrediente: $action - $ingredientName');
      await _crashlytics?.setCustomKey('last_ingredient_action', action);
      await _crashlytics?.setCustomKey('last_ingredient_name', ingredientName);
      if (price != null) {
        await _crashlytics?.setCustomKey('last_ingredient_price', price);
      }
      if (category != null) {
        await _crashlytics?.setCustomKey('last_ingredient_category', category);
      }
    } catch (e) {
      print('⚠️ Error al registrar acción de ingrediente: $e');
    }
  }

  /// Registrar cálculo exitoso
  static Future<void> logCalculationSuccess({
    required int ingredientCount,
    required double totalCost,
    String? calculationName,
  }) async {
    if (kIsWeb) return;
    try {
      await _crashlytics?.log(
        'Cálculo exitoso: ${calculationName ?? "Sin nombre"} - $ingredientCount ingredientes - \$$totalCost',
      );
      await _crashlytics?.setCustomKey('last_calculation_ingredients', ingredientCount);
      await _crashlytics?.setCustomKey('last_calculation_total', totalCost);
    } catch (e) {
      print('⚠️ Error al registrar cálculo exitoso: $e');
    }
  }

  /// Forzar un crash de prueba (solo para testing)
  static void testCrash() {
    if (kIsWeb) return;
    _crashlytics?.crash();
  }

  /// Enviar un error de prueba
  static Future<void> testError() async {
    if (kIsWeb) return;
    try {
      await _crashlytics?.recordError(
        Exception('Test Error - Prueba de Crashlytics'),
        StackTrace.current,
        reason: 'Error de prueba para verificar configuración',
        fatal: false,
      );
      print('✅ Error de prueba enviado a Crashlytics');
    } catch (e) {
      print('⚠️ Error al enviar error de prueba: $e');
    }
  }
}
