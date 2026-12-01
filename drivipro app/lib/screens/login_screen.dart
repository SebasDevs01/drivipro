import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../theme/app_theme.dart';

/// Pantalla de inicio de sesión de DriviPro:
/// - Número de teléfono con código de país (+57, +52, +51, +56, +54, +1) + SMS OTP
/// - Continuar con Google (Firebase Auth)
/// - Opción de continuar sin cuenta para pruebas rápidas
class LoginScreen extends StatefulWidget {
  final Widget authenticatedHome;

  const LoginScreen({super.key, required this.authenticatedHome});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _googleSignIn = GoogleSignIn(
    scopes: ['email'],
    serverClientId:
        '949821232932-inp7re25bqbiud2ehjbkltgniran6hak.apps.googleusercontent.com',
  );

  String _dialCode = '+57';
  String? _verificationId;
  bool _codeSent = false;
  bool _loading = false;

  static const _countryCodes = [
    ('+57', '🇨🇴 +57'),
    ('+52', '🇲🇽 +52'),
    ('+51', '🇵🇪 +51'),
    ('+56', '🇨🇱 +56'),
    ('+54', '🇦🇷 +54'),
    ('+593', '🇪🇨 +593'),
    ('+1', '🇺🇸 +1'),
  ];

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _goToHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => widget.authenticatedHome,
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: DriviProTheme.alertRed,
      ),
    );
  }

  Future<void> _sendPhoneCode() async {
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7) {
      _showError('Ingresa un número de teléfono válido.');
      return;
    }

    setState(() => _loading = true);
    final fullPhone = '$_dialCode$digits';

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: fullPhone,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            await FirebaseAuth.instance.signInWithCredential(credential);
            _goToHome();
          } catch (e) {
            if (!mounted) return;
            setState(() => _loading = false);
            _showError('Error al verificar automáticamente: $e');
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          if (!mounted) return;
          setState(() => _loading = false);
          _showError(_formatAuthError(e));
        },
        codeSent: (String verificationId, int? resendToken) {
          if (!mounted) return;
          setState(() {
            _verificationId = verificationId;
            _codeSent = true;
            _loading = false;
          });
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _showError('Error al enviar código: $e');
    }
  }

  Future<void> _verifyOtpCode() async {
    final code = _otpController.text.trim();
    if (_verificationId == null || code.length < 6) {
      _showError('Ingresa el código de 6 dígitos enviado por SMS.');
      return;
    }

    setState(() => _loading = true);
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: code,
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
      _goToHome();
    } on FirebaseAuthException catch (e) {
      setState(() => _loading = false);
      _showError(e.message ?? 'Código inválido o expirado.');
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _loading = true);
    try {
      final googleAccount = await _googleSignIn.signIn();
      if (googleAccount == null) {
        setState(() => _loading = false);
        return;
      }
      final googleAuth = await googleAccount.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
      _goToHome();
    } catch (e) {
      setState(() => _loading = false);
      _showError(_formatGoogleError(e));
    }
  }

  String _formatAuthError(FirebaseAuthException e) {
    final msg = (e.message ?? '').toLowerCase();
    if (e.code == 'operation-not-allowed' || msg.contains('region enabled')) {
      return 'El envío de SMS para esta región aún no está habilitado en Firebase Console (Authentication → Sign-in method / SMS region policy).';
    }
    if (e.code == 'too-many-requests') {
      return 'Demasiados intentos. Espera unos minutos e intenta de nuevo.';
    }
    if (e.code == 'invalid-phone-number') {
      return 'Número de teléfono inválido. Verifica el código de país y los dígitos.';
    }
    return e.message ?? 'No se pudo verificar el número (${e.code}).';
  }

  String _formatGoogleError(Object e) {
    final raw = e.toString();
    if (raw.contains('ApiException: 10')) {
      return 'Error de configuración Google (ApiException 10): verifica que el SHA-1 del APK coincida con Firebase Console y que el proveedor Google esté activo.';
    }
    return 'Error al iniciar sesión con Google: $e';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DriviProTheme.deepAsphalt,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
          child: Column(
            children: [
              // Logo superior con halo cyan
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: DriviProTheme.electricCyan.withValues(alpha: 0.14),
                      blurRadius: 48,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Image.asset(
                  'assets/images/drivipro_logo.png',
                  width: 160,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 22),

              // Tarjeta principal de Login
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: DriviProTheme.carbonCard,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: DriviProTheme.subtleBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      '¡Bienvenido de nuevo!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: DriviProTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Inicia sesión para continuar y acceder a DriviPro',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: DriviProTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 22),

                    if (!_codeSent) ...[
                      const Text(
                        'Número de teléfono',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: DriviProTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: DriviProTheme.deepAsphalt,
                              borderRadius: BorderRadius.circular(12),
                              border:
                                  Border.all(color: DriviProTheme.subtleBorder),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _dialCode,
                                dropdownColor: DriviProTheme.carbonCard,
                                style: const TextStyle(
                                  color: DriviProTheme.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                                items: _countryCodes
                                    .map(
                                      (c) => DropdownMenuItem(
                                        value: c.$1,
                                        child: Text(c.$2),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _dialCode = val);
                                  }
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              style: const TextStyle(
                                color: DriviProTheme.textPrimary,
                                fontSize: 15,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Ingresar número...',
                                hintStyle: const TextStyle(
                                  color: DriviProTheme.textSecondary,
                                  fontSize: 14,
                                ),
                                prefixIcon: const Icon(
                                  Icons.phone_outlined,
                                  color: DriviProTheme.electricCyan,
                                  size: 20,
                                ),
                                filled: true,
                                fillColor: DriviProTheme.deepAsphalt,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 14,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: DriviProTheme.subtleBorder,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: DriviProTheme.electricCyan,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 50,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: DriviProTheme.brandGradient,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: ElevatedButton(
                            onPressed: _loading ? null : _sendPhoneCode,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: _loading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Iniciar sesión',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ] else ...[
                      Text(
                        'Código SMS enviado a $_dialCode ${_phoneController.text}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: DriviProTheme.electricCyan,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: DriviProTheme.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 8,
                        ),
                        decoration: InputDecoration(
                          hintText: '000000',
                          counterText: '',
                          filled: true,
                          fillColor: DriviProTheme.deepAsphalt,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: DriviProTheme.subtleBorder,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: DriviProTheme.electricCyan,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 50,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: DriviProTheme.brandGradient,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: ElevatedButton(
                            onPressed: _loading ? null : _verifyOtpCode,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'Confirmar código',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _codeSent = false),
                        child: const Text(
                          'Cambiar número',
                          style: TextStyle(color: DriviProTheme.textSecondary),
                        ),
                      ),
                    ],

                    const SizedBox(height: 18),
                    const Row(
                      children: [
                        Expanded(
                          child: Divider(color: DriviProTheme.subtleBorder),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'o continúa con',
                            style: TextStyle(
                              fontSize: 12,
                              color: DriviProTheme.textSecondary,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(color: DriviProTheme.subtleBorder),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Botón Continuar con Google
                    SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _loading ? null : _signInWithGoogle,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black87,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.g_mobiledata_rounded, size: 28),
                        label: const Text(
                          'Continuar con Google',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Acceso rápido sin cuenta
                    TextButton(
                      onPressed: _loading ? null : _goToHome,
                      child: const Text(
                        'Continuar sin cuenta por ahora →',
                        style: TextStyle(
                          fontSize: 13,
                          color: DriviProTheme.electricCyan,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),
              const Text(
                'Versión 1.0.0',
                style: TextStyle(
                  fontSize: 12,
                  color: DriviProTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
