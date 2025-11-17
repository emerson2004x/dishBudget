import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/verification_result.dart';
import 'performance_service.dart';
import 'crashlytics_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream para escuchar cambios en el estado de autenticación
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Usuario actual
  User? get currentUser => _auth.currentUser;

  // Registro con email y contraseña
  Future<UserCredential?> registerWithEmailAndPassword(
      String email, String password) async {
    return await PerformanceService.measureAuthentication(
      authMethod: 'email_password_register',
      operation: () async {
        try {
          UserCredential result = await _auth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          );
          
          // Identificar usuario en Crashlytics
          await CrashlyticsService.setUserId(result.user?.uid ?? 'unknown');
          
          // Enviar email de verificación inmediatamente después del registro.
          try {
            await result.user?.sendEmailVerification();
          } catch (e) {
            // No queremos fallar el registro por un problema enviando el email;
            // solo lo registramos para depuración.
            print('No se pudo enviar email de verificación: $e');
          }
          return result;
        } on FirebaseAuthException catch (e) {
          print('Error de registro: ${e.message}');
          throw e;
        } catch (e) {
          print('Error: $e');
          return null;
        }
      },
    );
  }

  // Inicia sesión con Microsoft (OAuth). En web usa popup, en mobile intenta
  // usar el proveedor nativo si está disponible. Requiere configurar el
  // proveedor Microsoft en la consola de Firebase y en Azure (redirect URI).
  Future<UserCredential?> signInWithMicrosoft() async {
    try {
      final provider = OAuthProvider('microsoft.com');
      if (kIsWeb) {
        // En web usar popup/redirect (popup preferido para mejor UX)
        return await _auth.signInWithPopup(provider);
      } else {
        // En plataformas móviles/desktop intentamos usar signInWithProvider
        // si la versión del plugin lo soporta. Esto requiere configurar
        // correctamente los clientes OAuth en Firebase / Azure.
        return await _auth.signInWithProvider(provider);
      }
    } on FirebaseAuthException catch (e) {
      print('Error Microsoft sign-in: ${e.code} ${e.message}');
      throw e;
    } catch (e) {
      print('Error Microsoft sign-in: $e');
      return null;
    }
  }

  // Reenvía el email de verificación para el usuario actualmente autenticado
  Future<VerificationResult> resendEmailVerification() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return VerificationResult.error('No hay un usuario autenticado.');
      }
      if (user.emailVerified) {
        return VerificationResult.alreadyVerified();
      }
      await user.sendEmailVerification();
      return VerificationResult.success('Email de verificación reenviado.');
    } catch (e) {
      print('Error reenviando email de verificación: $e');
      return VerificationResult.error('No se pudo reenviar el email.');
    }
  }

  // Comprueba si el email del usuario actual ya está verificado (recarga el usuario)
  Future<bool> checkEmailVerified() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;
      await user.reload();
      return _auth.currentUser?.emailVerified ?? false;
    } catch (e) {
      print('Error comprobando verificación de email: $e');
      return false;
    }
  }

  // Iniciar sesión con email y contraseña
  Future<UserCredential?> signInWithEmailAndPassword(
      String email, String password) async {
    return await PerformanceService.measureAuthentication(
      authMethod: 'email_password',
      operation: () async {
        try {
          UserCredential result = await _auth.signInWithEmailAndPassword(
            email: email,
            password: password,
          );
          
          // Identificar usuario en Crashlytics
          await CrashlyticsService.setUserId(result.user?.uid ?? 'unknown');
          
          return result;
        } on FirebaseAuthException catch (e) {
          print('Error de inicio de sesión: ${e.message}');
          throw e;
        } catch (e) {
          print('Error: $e');
          return null;
        }
      },
    );
  }

  // Cerrar sesión
  Future<void> signOut() async {
    try {
      return await _auth.signOut();
    } catch (e) {
      print('Error al cerrar sesión: $e');
    }
  }

  // Restablecer contraseña
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      print('Error al enviar email de restablecimiento: ${e.message}');
      throw e;
    }
  }

  // Obtener mensaje de error en español
  String getErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'weak-password':
        return 'La contraseña es muy débil.';
      case 'email-already-in-use':
        return 'Ya existe una cuenta con este email.';
      case 'invalid-email':
        return 'El email no es válido.';
      case 'user-not-found':
        return 'No se encontró un usuario con este email.';
      case 'wrong-password':
        return 'Contraseña incorrecta.';
      case 'user-disabled':
        return 'Esta cuenta ha sido deshabilitada.';
      case 'too-many-requests':
        return 'Demasiados intentos fallidos. Intenta más tarde.';
      case 'operation-not-allowed':
        return 'Operación no permitida.';
      default:
        return 'Ha ocurrido un error. Intenta nuevamente.';
    }
  }
}