// This file intentionally avoids using the State's BuildContext after async gaps
// by routing dialogs/navigation through a global navigator key. The analyzer
// can still be conservative in some cases; suppress the specific lint here.
// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
// url_launcher removed from this screen when the admin portal link was removed.
// If you re-enable the admin portal, re-add the import.
import '../services/auth_service.dart';
import '../utils/app_navigator.dart';
import 'verify_email_screen.dart';
import 'user_budget_screen.dart';
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  
  bool _isLogin = true;
  bool _isLoading = false;
  bool _obscurePassword = true;
  
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Listener para actualizar indicadores de requisitos en tiempo real
    _passwordController.addListener(() {
      if (!_isLogin) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _toggleAuthMode() {
    setState(() {
      _isLogin = !_isLogin;
      _formKey.currentState?.reset();
    });
  }

  bool _isInstitutionalEmail(String email) {
    // Simple heuristic blacklist for institutional/enterprise domains.
    // Adjust this list as needed. We treat common academic/government
    // domains and a small set of specific domains as disallowed.
    final domain = email.split('@').length > 1 ? email.split('@').last.toLowerCase() : '';
    if (domain.isEmpty) return false;

    final blockedExact = <String>{'inacap.cl', 'siga.inacap.cl', 'intranet.inacap.cl'};
    if (blockedExact.contains(domain)) return true;

    // Block typical academic / institutional patterns
    if (domain.endsWith('.edu') || domain.contains('.edu.') || domain.endsWith('.ac') || domain.contains('.gov')) {
      return true;
    }

    // Block longer country-specific edu domains
    if (domain.endsWith('.edu.mx') || domain.endsWith('.edu.ar') || domain.endsWith('.edu.cl')) return true;

    return false;
  }

  String? _validatePassword(String password) {
    if (password.length < 8) {
      return 'La contraseña debe tener al menos 8 caracteres';
    }
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      return 'La contraseña debe contener al menos una letra mayúscula';
    }
    if (!RegExp(r'[a-z]').hasMatch(password)) {
      return 'La contraseña debe contener al menos una letra minúscula';
    }
    if (!RegExp(r'[0-9]').hasMatch(password)) {
      return 'La contraseña debe contener al menos un número';
    }
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) {
      return 'La contraseña debe contener al menos un símbolo (!@#\$%^&*)';
    }
    return null;
  }

  Widget _buildPasswordRequirement(String text, bool isMet) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Icon(
            isMet ? Icons.check_circle : Icons.cancel,
            size: 16,
            color: isMet ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    // Use the global navigator context only. Avoid falling back to this State's
    // BuildContext to prevent any accidental use of a stale context across
    // async gaps (and silence analyzer warnings).
    final navigatorContext = appNavigatorKey.currentContext;
    if (navigatorContext == null) return;
    showDialog(
      context: navigatorContext,
      builder: (ctx) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Helpers seguros para navegación / UI que comprueban `mounted` antes de
  // usar `BuildContext` — evita las advertencias `use_build_context_synchronously`.
  void _safePushReplacement(Widget page) {
    // Use the global navigator key so we don't rely on this State's BuildContext
    appNavigatorKey.currentState?.pushReplacement(MaterialPageRoute(builder: (_) => page));
  }

  // _safeShowSnackBar removed — snackbars aren't used from this file anymore.

  void _showSuccessDialog(String message) {
    final navigatorContext = appNavigatorKey.currentContext;
    if (navigatorContext == null) return;
    showDialog(
      context: navigatorContext,
      builder: (ctx) => AlertDialog(
        title: const Text('Éxito'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // If registering, block institutional/admin email domains per requirement.
    if (!_isLogin) {
      final email = _emailController.text.trim().toLowerCase();
      if (_isInstitutionalEmail(email)) {
        _showErrorDialog('Por favor utiliza un correo consumidor/personal. Los correos institucionales no están permitidos.');
        return;
      }
    }

    setState(() {
      _isLoading = true;
    });

    try {
      if (_isLogin) {
        // Iniciar sesión
        final result = await _authService.signInWithEmailAndPassword(
          _emailController.text.trim(),
          _passwordController.text,
        );

        // Si inició sesión correctamente, comprobar que el correo esté verificado
        if (result != null) {
          final verified = await _authService.checkEmailVerified();
          if (verified) {
            _safePushReplacement(const UserBudgetScreen());
          } else {
            // Si no está verificado, cerrar sesión y dirigir a la pantalla de verificación
            await _authService.signOut();
            _safePushReplacement(const VerifyEmailScreen());
          }
        }
      } else {
        // Registrarse
        UserCredential? result = await _authService.registerWithEmailAndPassword(
          _emailController.text.trim(),
          _passwordController.text,
        );
        
        if (result != null) {
          // Actualizar el nombre del usuario
          await result.user?.updateDisplayName(_nameController.text.trim());
          // Navegar a la pantalla de verificación (el servicio ya envía el email)
          // Navegar a la pantalla de verificación (el servicio ya envía el email)
          _safePushReplacement(const VerifyEmailScreen());
        }
      }
      
      // Si llegamos aquí, la autenticación fue exitosa
      // El StreamBuilder en AuthWrapper se encargará de la navegación
      
    } on FirebaseAuthException catch (e) {
      // Schedule the dialog using post-frame but rely on the dialog helper's
      // global navigator context rather than this State's BuildContext. That
      // avoids using this State's context across async gaps.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showErrorDialog(_authService.getErrorMessage(e.code));
      });
    } catch (e) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showErrorDialog('Ha ocurrido un error inesperado. Intenta nuevamente.');
      });
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _handleMicrosoftSignIn() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _authService.signInWithMicrosoft();
      if (result != null) {
        // OAuth providers usually deliver a verified email. Navigate directly.
        _safePushReplacement(const UserBudgetScreen());
      }
    } on FirebaseAuthException catch (e) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showErrorDialog(_authService.getErrorMessage(e.code));
      });
    } catch (e) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showErrorDialog('Error iniciando sesión con Microsoft. Revisa la configuración de OAuth en Azure y Firebase.');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(
                  'https://cdn.shopify.com/s/files/1/0603/4161/6812/files/alimentos-ultraprocesados-fondo-amarillo.webp?v=1739963490',
                ),
                fit: BoxFit.cover,
              ),
            ),
            child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 40.0),
            child: Form(
              key: _formKey,
              child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      // ignore: deprecated_member_use
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          // ignore: deprecated_member_use
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Text(
                      "DishBudget".toUpperCase(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color.fromARGB(255, 0, 0, 0),
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Impact',
                        shadows: [
                          Shadow(
                            offset: Offset(2.0, 2.0),
                            blurRadius: 3.0,
                            color: Colors.black26,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (!_isLogin) _toggleAuthMode();
                        },
                        child: Text(
                          "Iniciar sesión",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 25,
                            color: _isLogin 
                              ? const Color.fromARGB(255, 0, 55, 255)
                              : const Color.fromARGB(255, 0, 0, 0),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          if (_isLogin) _toggleAuthMode();
                        },
                        child: Text(
                          "Registrarse",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 25,
                            color: !_isLogin 
                              ? const Color.fromARGB(255, 243, 33, 33)
                              : const Color.fromARGB(255, 0, 0, 0),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),

                  // Campo de nombre (solo para registro)
                  if (!_isLogin) ...[
                    AuthTextField(
                      controller: _nameController,
                      labelText: 'Nombre Completo',
                      hintText: 'ej. Juan Perez',
                      keyboardType: TextInputType.name,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Por favor ingresa tu nombre';
                        }
                        return null;
                      },
                      prefixIcon: const Icon(Icons.person),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Campo de email
                  AuthTextField(
                    controller: _emailController,
                    labelText: 'Correo Electrónico',
                    hintText: 'example@test.com',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: const Icon(Icons.email),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Por favor ingresa tu email';
                      }
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                        return 'Por favor ingresa un email válido';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // Campo de contraseña
                  AuthTextField(
                    controller: _passwordController,
                    labelText: 'Contraseña',
                    hintText: '********',
                    keyboardType: TextInputType.visiblePassword,
                    obscureText: _obscurePassword,
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor ingresa tu contraseña';
                      }
                      // Validación estricta solo al registrarse
                      if (!_isLogin) {
                        final validationError = _validatePassword(value);
                        if (validationError != null) {
                          return validationError;
                        }
                      }
                      return null;
                    },
                  ),
                  // Mostrar requisitos de contraseña al registrarse
                  if (!_isLogin) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 25.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'La contraseña debe cumplir:',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 4),
                          _buildPasswordRequirement('Al menos 8 caracteres', _passwordController.text.length >= 8),
                          _buildPasswordRequirement('Una letra mayúscula', RegExp(r'[A-Z]').hasMatch(_passwordController.text)),
                          _buildPasswordRequirement('Una letra minúscula', RegExp(r'[a-z]').hasMatch(_passwordController.text)),
                          _buildPasswordRequirement('Un número', RegExp(r'[0-9]').hasMatch(_passwordController.text)),
                          _buildPasswordRequirement('Un símbolo (!@#\$%^&*)', RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(_passwordController.text)),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 25),

                  // Botón de envío
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 243, 33, 33),
                        padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              _isLogin ? 'Iniciar Sesión' : 'Registrarse',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),

                  // Botón administrativo (debajo del botón principal) - solo en modo login
                  if (_isLogin) ...[
                    const SizedBox(height: 12),
                    // Microsoft sign-in button (login only)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _isLoading ? null : _handleMicrosoftSignIn,
                        icon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(width: 8, height: 8, color: Color(0xFFf35325)),
                            const SizedBox(width: 2),
                            Container(width: 8, height: 8, color: Color(0xFF81bc06)),
                            const SizedBox(width: 2),
                            Container(width: 8, height: 8, color: Color(0xFF05a6f0)),
                            const SizedBox(width: 2),
                            Container(width: 8, height: 8, color: Color(0xFFffba00)),
                          ],
                        ),
                        label: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14.0),
                          child: Text('Continuar con Microsoft', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: Colors.grey),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _showAdminLoginSheet,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 0, 55, 255),
                          padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Iniciar sesión administrativo',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],

                  // Botón de olvidé mi contraseña (solo para login)
                  if (_isLogin) ...[
                    const SizedBox(height: 15),
                    TextButton(
                      onPressed: _isLoading ? null : _showForgotPasswordDialog,
                      child: const Text(
                        '¿Olvidaste tu contraseña?',
                        style: TextStyle(
                          color: Color.fromARGB(255, 0, 0, 0),
                          fontSize: 16,
                        ),
                      ),
                    ),
                    // Acceso para administrativos (portal externo)
                    // 'Acceso Administrativos' link removed per request.
                  ],
                  
                  // Espacio adicional al final para que los créditos no molesten
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ),
          ),
          // Número de página en la esquina superior derecha
          Positioned(
            top: 40,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Text(
                'Página 1',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 243, 33, 33),
                ),
              ),
            ),
          ),
          // Créditos de los creadores en la parte inferior (más compacto)
          Positioned(
            bottom: 8,
            left: 0,
            right: 0,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 32),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.92),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.people,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Creadores del Sistema',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildCreatorCard('E. San Martin'),
                      _buildCreatorCard('Y. Alvarez'),
                      _buildCreatorCard('D. Senat'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreatorCard(String name) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color.fromARGB(255, 243, 33, 33),
            Color.fromARGB(255, 255, 87, 34),
          ],
        ),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: const Color.fromARGB(255, 243, 33, 33).withOpacity(0.25),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.person,
            size: 12,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }

  void _showForgotPasswordDialog() {
    final TextEditingController resetEmailController = TextEditingController();
    final navigatorContext = appNavigatorKey.currentContext;
    if (navigatorContext == null) return;

    showDialog(
      context: navigatorContext,
      builder: (ctx) => AlertDialog(
        title: const Text('Restablecer Contraseña'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Ingresa tu email para recibir un enlace de restablecimiento:'),
            const SizedBox(height: 10),
            TextField(
              controller: resetEmailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              final email = resetEmailController.text.trim();
              if (email.isNotEmpty) {
                try {
                  final navigator = Navigator.of(ctx);
                  await _authService.resetPassword(email);
                  navigator.pop();
                  if (!mounted) return;
                  _showSuccessDialog('Se ha enviado un enlace de restablecimiento a tu email.');
                } on FirebaseAuthException catch (e) {
                  final navigator = Navigator.of(ctx);
                  navigator.pop();
                  if (!mounted) return;
                  _showErrorDialog(_authService.getErrorMessage(e.code));
                }
              }
            },
            child: const Text('Enviar'),
          ),
        ],
      ),
    );
  }

  // Admin portal removed; helper deleted.

  // Muestra un bottom sheet con un formulario de inicio de sesión administrativo
  void _showAdminLoginSheet() {
    final navigatorContext = appNavigatorKey.currentContext;
    if (navigatorContext == null) return;

    showModalBottomSheet(
      context: navigatorContext,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final TextEditingController adminEmailController = TextEditingController(text: _emailController.text);
        final TextEditingController adminPasswordController = TextEditingController();
        final _formKeyAdmin = GlobalKey<FormState>();

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 16.0,
            right: 16.0,
            top: 16.0,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Acceso Administrativo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold), textAlign: TextAlign.center,),
                const SizedBox(height: 12),
                Form(
                  key: _formKeyAdmin,
                  child: Column(
                    children: [
                      AuthTextField(
                        controller: adminEmailController,
                        labelText: 'Correo administrativo',
                        hintText: 'usuario@inacap.cl',
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: const Icon(Icons.email),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) return 'Ingresa tu correo administrativo';
                          if (!value.trim().toLowerCase().endsWith('@inacap.cl')) return 'Solo correos administrativos EJ: Usuario@inacap.cl';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      AuthTextField(
                        controller: adminPasswordController,
                        labelText: 'Contraseña',
                        hintText: '********',
                        keyboardType: TextInputType.visiblePassword,
                        obscureText: true,
                        prefixIcon: const Icon(Icons.lock),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Ingresa tu contraseña';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (!_formKeyAdmin.currentState!.validate()) return;
                            Navigator.of(ctx).pop(); // cerrar sheet antes de intentar
                            await _adminSignInWithCredentials(adminEmailController.text.trim().toLowerCase(), adminPasswordController.text);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(255, 0, 55, 255),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Ingresar', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Realiza el inicio de sesión administrativo con credenciales proporcionadas
  Future<void> _adminSignInWithCredentials(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      _showErrorDialog('Por favor ingresa correo y contraseña.');
      return;
    }

    if (!email.endsWith('@inacap.cl')) {
      _showErrorDialog('Solo las cuentas con dominio @inacap.cl pueden acceder al panel administrativo.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _authService.signInWithEmailAndPassword(email, password);
        if (result != null) {
          _safePushReplacement(const HomeScreen());
        }
    } on FirebaseAuthException catch (e) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _showErrorDialog(_authService.getErrorMessage(e.code));
      });
    } catch (e) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _showErrorDialog('Error al intentar iniciar sesión administrativo. Intenta nuevamente.');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}

class AuthTextField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final String hintText;
  final TextInputType keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final String? Function(String?)? validator;

  const AuthTextField({
    Key? key,
    required this.controller,
    required this.labelText,
    required this.hintText,
    required this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.prefixIcon,
    this.validator,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        validator: validator,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          labelText: labelText,
          hintText: hintText,
          suffixIcon: suffixIcon,
          prefixIcon: prefixIcon,
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10.0)),
          ),
          errorBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10.0)),
            borderSide: BorderSide(color: Colors.red),
          ),
        ),
      ),
    );
  }
}