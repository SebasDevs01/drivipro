import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import 'location_permission_screen.dart';
import 'login_screen.dart';

/// Preloader inicial de DriviPro que muestra el logo oficial con animación
/// y enruta en orden: Preloader → Ubicación → Login → Panel Principal.
class SplashScreen extends StatefulWidget {
  final Widget nextScreen;

  const SplashScreen({super.key, required this.nextScreen});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeIn;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.90, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();

    _navigateNext();
  }

  Future<void> _navigateNext() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;

    Widget destination = widget.nextScreen;

    try {
      final prefs = await SharedPreferences.getInstance();
      final skippedLocation = prefs.getBool('location_prompt_skipped') ?? false;
      final locPerm = await Geolocator.checkPermission();

      if (locPerm == LocationPermission.denied && !skippedLocation) {
        destination = LocationPermissionScreen(
          authenticatedHome: widget.nextScreen,
        );
      } else if (FirebaseAuth.instance.currentUser == null) {
        destination = LoginScreen(authenticatedHome: widget.nextScreen);
      }
    } catch (_) {
      // Fallback seguro si falla el chequeo nativo
      if (FirebaseAuth.instance.currentUser == null) {
        destination = LoginScreen(authenticatedHome: widget.nextScreen);
      }
    }

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => destination,
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DriviProTheme.deepAsphalt,
      body: Center(
        child: FadeTransition(
          opacity: _fadeIn,
          child: ScaleTransition(
            scale: _scale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Halo cyan sutil detrás del logo
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color:
                            DriviProTheme.electricCyan.withValues(alpha: 0.14),
                        blurRadius: 64,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/images/drivipro_logo.png',
                    width: 210,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: 120,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: const LinearProgressIndicator(
                      minHeight: 3,
                      backgroundColor: DriviProTheme.subtleBorder,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        DriviProTheme.electricCyan,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Iniciando copiloto...',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                    color: DriviProTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
