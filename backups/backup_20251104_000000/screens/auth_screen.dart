import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher_string.dart';
import '../services/auth_service.dart';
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

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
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

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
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

        // Si inició sesión correctamente, redirigir a la interfaz de usuario
        if (result != null) {
          if (!mounted) return;
          Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const UserBudgetScreen()));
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
          // Enviar email de verificación y llevar a la pantalla de verificación
          try {
            await result.user?.sendEmailVerification();
          } catch (e) {
            // no-fatal, mostrar aviso
            debugPrint('No se pudo enviar email de verificación: $e');
          }
          // Navegar a la pantalla de verificación (AuthWrapper also handles this)
          if (!mounted) return;
          Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const VerifyEmailScreen()));
        }
      }
      
      // Si llegamos aquí, la autenticación fue exitosa
      // El StreamBuilder en AuthWrapper se encargará de la navegación
      
    } on FirebaseAuthException catch (e) {
      _showErrorDialog(_authService.getErrorMessage(e.code));
    } catch (e) {
      _showErrorDialog('Ha ocurrido un error inesperado. Intenta nuevamente.');
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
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
            padding: const EdgeInsets.all(20.0),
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
                      if (!_isLogin && value.length < 6) {
                        return 'La contraseña debe tener al menos 6 caracteres';
                      }
                      return null;
                    },
                  ),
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
                    TextButton(
                      onPressed: _isLoading ? null : _openAdminPortal,
                      child: const Text(
                        'Acceso Administrativos',
                        style: TextStyle(
                          color: Color.fromARGB(255, 0, 0, 0),
                          fontSize: 14,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showForgotPasswordDialog() {
    final TextEditingController resetEmailController = TextEditingController();
    
    showDialog(
      context: context,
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
                  await _authService.resetPassword(email);
                  Navigator.of(ctx).pop();
                  _showSuccessDialog('Se ha enviado un enlace de restablecimiento a tu email.');
                } on FirebaseAuthException catch (e) {
                  Navigator.of(ctx).pop();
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

  Future<void> _openAdminPortal() async {
    const portalUrl = 'https://adfs.inacap.cl/adfs/ls/?wtrealm=https://siga.inacap.cl/sts/';
    try {
      // try to open with url_launcher
      final launched = await launchUrlString(portalUrl, mode: LaunchMode.externalApplication);
      if (!launched) {
        _showErrorDialog('No se pudo abrir el portal administrativo. Copia esta URL y pégala en tu navegador: $portalUrl');
      }
    } catch (e) {
      _showErrorDialog('Error al intentar abrir el portal administrativo. Copia esta URL y pégala en tu navegador: $portalUrl');
    }
  }

  // Muestra un bottom sheet con un formulario de inicio de sesión administrativo
  void _showAdminLoginSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final TextEditingController adminEmailController = TextEditingController(text: _emailController.text);
        final TextEditingController adminPasswordController = TextEditingController();
        final _formKeyAdmin = GlobalKey<FormState>();

        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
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
                        labelText: 'Correo institucional',
                        hintText: 'usuario@inacap.cl',
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: const Icon(Icons.email),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) return 'Ingresa tu correo institucional';
                          if (!value.trim().toLowerCase().endsWith('@inacap.cl')) return 'Solo correos @inacap.cl';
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
        if (!mounted) return;
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
      }
    } on FirebaseAuthException catch (e) {
      _showErrorDialog(_authService.getErrorMessage(e.code));
    } catch (e) {
      _showErrorDialog('Error al intentar iniciar sesión administrativo. Intenta nuevamente.');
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
