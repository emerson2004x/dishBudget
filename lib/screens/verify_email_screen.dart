import 'dart:async';

import 'package:flutter/material.dart';
// firebase_dynamic_links removed to avoid analyzer errors when dependency is not
// fetched. Re-enable by adding `firebase_dynamic_links` to pubspec.yaml and
// uncommenting related code below.
import '../models/verification_result.dart';
import '../services/auth_service.dart';
import 'auth_screen.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> with WidgetsBindingObserver {
  final AuthService _authService = AuthService();
  bool _isChecking = false;
  int _resendCooldown = 0;
  Timer? _pollTimer;
  Timer? _cooldownTimer;
  int _pollAttempts = 0;
  final int _maxPollAttempts = 12; // ~1 minute of polling (5s * 12)
  // Dynamic Links integration temporarily disabled for quick testing

  @override
  void initState() {
    super.initState();
  _startPolling();
    WidgetsBinding.instance.addObserver(this);

    // Dynamic Links handling disabled in this build. To enable, add the
    // `firebase_dynamic_links` package and reintroduce the onLink/getInitialLink
    // handlers that call `_handleDynamicLink`.
    debugPrint('Dynamic Links handling is disabled.');
  }

  @override
  void dispose() {
  // no dynamic link subscription to cancel (disabled)
    WidgetsBinding.instance.removeObserver(this);
    _pollTimer?.cancel();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  // Dynamic Links handling removed temporarily to allow quick local testing.

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      // When the app resumes (user returned from browser), re-check verification
      _onCheckVerified();
    }
  }
  // _handleDynamicLink removed because firebase_dynamic_links is disabled in
  // this build. To re-enable, re-add the package and implement handling of
  // the incoming PendingDynamicLinkData param, applying the oobCode via
  // FirebaseAuth.instance.applyActionCode(oobCode).

  void _startPolling() {
    _pollTimer?.cancel();
    _pollAttempts = 0;
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (t) async {
      _pollAttempts += 1;
      final verified = await _authService.checkEmailVerified();
      if (verified) {
        t.cancel();
        if (!mounted) return;
        // After verification, send the user back to the login screen so they
        // can authenticate (this avoids auto-sign-in and ensures the user
        // explicitly logs in after confirming their email).
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AuthScreen()));
        return;
      }
      if (_pollAttempts >= _maxPollAttempts) {
        t.cancel();
      }
    });
  }

  void _onResend() async {
    // Prevent multiple fast re-sends
    if (_resendCooldown > 0) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Por favor espera ${_resendCooldown}s antes de reenviar.')));
      return;
    }

    final VerificationResult result = await _authService.resendEmailVerification();
    if (!mounted) {
      return;
    }
    if (result.ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.message ?? 'Email de verificación reenviado.')));
      _startResendCooldown();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.message ?? 'No se pudo reenviar el email. Intenta más tarde.')));
    }
  }

  void _startResendCooldown([int seconds = 30]) {
    _cooldownTimer?.cancel();
    setState(() {
      _resendCooldown = seconds;
    });
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        _resendCooldown -= 1;
        if (_resendCooldown <= 0) {
          _cooldownTimer?.cancel();
        }
      });
    });
  }

  void _onSignOut() async {
    await _authService.signOut();
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushReplacementNamed('/');
  }

  Future<void> _onCheckVerified() async {
    setState(() {
      _isChecking = true;
    });
    final verified = await _authService.checkEmailVerified();
    if (!mounted) return;
    setState(() {
      _isChecking = false;
    });
    if (verified) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AuthScreen()));
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aún no se ha verificado el correo. Revisa tu bandeja.')));
    }
  }

  // student-email helper removed (not used now)

  @override
  Widget build(BuildContext context) {
    final email = _authService.currentUser?.email ?? '';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verificar correo'),
        backgroundColor: const Color.fromARGB(255, 243, 33, 33),
      ),
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            color: const Color(0xFFFBF5F9),
            child: Center(
          child: Card(
            elevation: 6,
            margin: const EdgeInsets.symmetric(horizontal: 24),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Se ha enviado un correo de verificación a:', style: TextStyle(color: Colors.grey[700])),
                  const SizedBox(height: 8),
                  Text(email, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 18),
                  const Text(
                    'Por favor abre el email y pulsa el enlace. Luego pulsa "Ya verifiqué".',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black87),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: 160,
                    child: ElevatedButton(
                      onPressed: _isChecking ? null : _onCheckVerified,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 243, 33, 33),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: _isChecking
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Ya verifiqué', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _resendCooldown > 0 ? null : _onResend,
                    child: _resendCooldown > 0
                        ? Text('Reenviar (${_resendCooldown}s)', style: const TextStyle(color: Colors.purple))
                        : const Text('Reenviar email', style: TextStyle(color: Colors.purple)),
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: _onSignOut,
                    child: const Text('Cancelar / Cerrar sesión', style: TextStyle(color: Colors.black54)),
                  ),
                ],
              ),
            ),
          ),
        ),
          ),
          // Número de página
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Text(
                'Página 5',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 243, 33, 33),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
