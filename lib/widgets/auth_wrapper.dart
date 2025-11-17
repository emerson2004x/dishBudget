import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../screens/auth_screen.dart';
import '../screens/user_budget_screen.dart';
import '../screens/home_screen.dart';
// verify_email_screen import not required here now

class AuthWrapper extends StatelessWidget {
  final AuthService _authService = AuthService();

  AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges,
      builder: (context, snapshot) {
        // Mostrar loading mientras se verifica el estado
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: Color.fromARGB(255, 243, 33, 33),
              ),
            ),
          );
        }

        // Si hay error en el stream
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Text(
                'Ha ocurrido un error. Por favor reinicia la aplicación.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.red,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        // Si el usuario está autenticado, decidir si es admin o usuario normal.
        if (snapshot.hasData && snapshot.data != null) {
          final user = snapshot.data!;
          
          // UID del administrador principal
          const String adminUid = 'EJZunCRYXBUgmVIn1eqElKKeTS32';
          
          // Verificar por UID o por dominio de email
          final allowedAdminDomains = ['@admin.dishbudget.com', '@administrator.dishbudget.com'];
          final email = user.email?.toLowerCase() ?? '';
          final isAdminByEmail = allowedAdminDomains.any((d) => email.endsWith(d));
          final isAdminByUid = user.uid == adminUid;
          
          final isAdmin = isAdminByUid || isAdminByEmail;

          if (isAdmin) {
            return const HomeScreen();
          }

          // Usuarios normales van a UserBudget
          return const UserBudgetScreen();
        }

        // Si no está autenticado, mostrar AuthScreen
        return const AuthScreen();
      },
    );
  }
}