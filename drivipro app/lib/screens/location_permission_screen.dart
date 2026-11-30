import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

/// Pantalla previa de solicitud de ubicación en tiempo real.
/// Explica al conductor por qué se requiere antes de lanzar el diálogo nativo de Android.
class LocationPermissionScreen extends StatefulWidget {
  final Widget authenticatedHome;

  const LocationPermissionScreen({
    super.key,
    required this.authenticatedHome,
  });

  @override
  State<LocationPermissionScreen> createState() =>
      _LocationPermissionScreenState();
}

class _LocationPermissionScreenState extends State<LocationPermissionScreen> {
  bool _requesting = false;

  Future<void> _requestLocation() async {
    setState(() => _requesting = true);
    try {
      await Geolocator.requestPermission();
    } catch (_) {
      // Si el usuario deniega o ocurre error, continuamos sin bloquear la app
    } finally {
      if (mounted) {
        setState(() => _requesting = false);
        _proceedNext();
      }
    }
  }

  Future<void> _skipForNow() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('location_prompt_skipped', true);
    if (mounted) _proceedNext();
  }

  void _proceedNext() {
    final user = FirebaseAuth.instance.currentUser;
    final target = user != null
        ? widget.authenticatedHome
        : LoginScreen(authenticatedHome: widget.authenticatedHome);

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => target,
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DriviProTheme.deepAsphalt,
      body: SafeArea(
        child: Column(
          children: [
            // Ilustración superior con halo cyan
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: DriviProTheme.carbonCard,
                        border: Border.all(
                          color: DriviProTheme.electricCyan.withValues(alpha: 0.45),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: DriviProTheme.electricCyan.withValues(alpha: 0.18),
                            blurRadius: 42,
                            spreadRadius: 6,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        size: 54,
                        color: DriviProTheme.electricCyan,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Image.asset(
                      'assets/images/drivipro_logo.png',
                      width: 150,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
              ),
            ),

            // Tarjeta inferior estilo modal (Permiso de ubicación)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
              decoration: const BoxDecoration(
                color: DriviProTheme.carbonCard,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                border: Border(
                  top: BorderSide(color: DriviProTheme.subtleBorder),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Permiso de ubicación',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: DriviProTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Para permitir el cálculo de precios precisos según tu país, moneda local y habilitar las funciones de viaje en tiempo real.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      color: DriviProTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: DriviProTheme.brandGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ElevatedButton(
                        onPressed: _requesting ? null : _requestLocation,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _requesting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Solicitar permiso de ubicación',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      onPressed: _requesting ? null : _skipForNow,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: DriviProTheme.subtleBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'En otro momento',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: DriviProTheme.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
