import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../providers/drivipro_providers.dart';
import '../theme/app_theme.dart';

/// Pantalla de Ajustes: Permisos nativos, apps monitoreadas y cuenta Firebase.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _googleSignIn = GoogleSignIn(
    scopes: ['email'],
    serverClientId:
        '949821232932-inp7re25bqbiud2ehjbkltgniran6hak.apps.googleusercontent.com',
  );
  User? _firebaseUser;
  bool _signingIn = false;
  StreamSubscription<User?>? _authSub;

  @override
  void initState() {
    super.initState();
    // Verificar si ya hay sesión activa
    _firebaseUser = FirebaseAuth.instance.currentUser;
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (mounted) setState(() => _firebaseUser = user);
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  /// Inicia sesión con Google y autentica en Firebase
  Future<void> _signInWithGoogle() async {
    setState(() => _signingIn = true);
    try {
      final googleAccount = await _googleSignIn.signIn();
      if (googleAccount == null) {
        setState(() => _signingIn = false);
        return; // Usuario canceló
      }
      final googleAuth = await googleAccount.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al iniciar sesión: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _signingIn = false);
    }
  }

  /// Cierra sesión de Google y Firebase
  Future<void> _signOut() async {
    await _googleSignIn.signOut();
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final permissions = ref.watch(permissionsProvider);
    final bridge = ref.read(nativeBridgeProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      children: [
        const Text(
          'Ajustes y Permisos',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: DriviProTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Configura los permisos del sistema Android y las plataformas monitoreadas.',
          style: TextStyle(fontSize: 13, color: DriviProTheme.textSecondary),
        ),
        const SizedBox(height: 22),

        // ── Tarjeta de Permisos nativos ──────────────────────────────────
        _SectionCard(
          title: 'Accesos Nativos Requeridos',
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                Icons.accessibility_new_rounded,
                color: permissions.accessibilityGranted
                    ? DriviProTheme.profitGreen
                    : DriviProTheme.alertRed,
              ),
              title: const Text(
                'Servicio de Accesibilidad',
                style: TextStyle(color: DriviProTheme.textPrimary),
              ),
              subtitle: Text(
                permissions.accessibilityGranted
                    ? '✓ Habilitado — Lee pantallas de Uber, DiDi, inDrive'
                    : 'Toca para activarlo en Ajustes de Android',
                style: TextStyle(
                  color: permissions.accessibilityGranted
                      ? DriviProTheme.profitGreen
                      : DriviProTheme.textSecondary,
                  fontSize: 12,
                ),
              ),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: DriviProTheme.textSecondary,
              ),
              onTap: bridge.openAccessibilitySettings,
            ),
            const Divider(color: DriviProTheme.subtleBorder),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                Icons.layers_rounded,
                color: permissions.overlayGranted
                    ? DriviProTheme.profitGreen
                    : DriviProTheme.alertRed,
              ),
              title: const Text(
                'Mostrar sobre otras apps',
                style: TextStyle(color: DriviProTheme.textPrimary),
              ),
              subtitle: Text(
                permissions.overlayGranted
                    ? '✓ Habilitado — La tarjeta flotante puede aparecer'
                    : 'Toca para activarlo en Ajustes de Android',
                style: TextStyle(
                  color: permissions.overlayGranted
                      ? DriviProTheme.profitGreen
                      : DriviProTheme.textSecondary,
                  fontSize: 12,
                ),
              ),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: DriviProTheme.textSecondary,
              ),
              onTap: bridge.openOverlaySettings,
            ),
          ],
        ),
        const SizedBox(height: 16),

        // ── Plataformas monitoreadas ─────────────────────────────────────
        _SectionCard(
          title: 'Apps Monitoreadas (Paquetes Android)',
          children: const [
            _PackageRow(
              name: 'Uber Driver',
              pkg: 'com.ubercab.driver',
              color: Color(0xFF000000),
            ),
            _PackageRow(
              name: 'DiDi Conductor',
              pkg: 'com.didiglobal.driver',
              color: Color(0xFFFF6900),
            ),
            _PackageRow(
              name: 'inDrive',
              pkg: 'sinet.startup.inDriver',
              color: Color(0xFF00C853),
            ),
            _PackageRow(
              name: 'Yango Pro',
              pkg: 'ru.yandex.taximeter',
              color: Color(0xFFFF3D00),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // ── Cuenta Firebase / Google Sign-In ─────────────────────────────
        _SectionCard(
          title: 'Cuenta y Respaldo en la Nube',
          children: [
            if (_firebaseUser == null) ...[
              const Text(
                'Inicia sesión para guardar tu historial y reglas en la nube.',
                style: TextStyle(
                  fontSize: 13,
                  color: DriviProTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _signingIn ? null : _signInWithGoogle,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black87,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: _signingIn
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.login_rounded),
                  label: Text(_signingIn
                      ? 'Iniciando sesión...'
                      : 'Iniciar sesión con Google'),
                ),
              ),
            ] else ...[
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundImage: _firebaseUser!.photoURL != null
                        ? NetworkImage(_firebaseUser!.photoURL!)
                        : null,
                    backgroundColor: DriviProTheme.electricCyan,
                    child: _firebaseUser!.photoURL == null
                        ? const Icon(Icons.person, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _firebaseUser!.displayName ?? 'Conductor',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: DriviProTheme.textPrimary,
                          ),
                        ),
                        Text(
                          (_firebaseUser!.email?.isNotEmpty == true)
                              ? _firebaseUser!.email!
                              : (_firebaseUser!.phoneNumber ?? ''),
                          style: const TextStyle(
                            fontSize: 12,
                            color: DriviProTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.cloud_done_rounded,
                    color: DriviProTheme.profitGreen,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: _signOut,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: DriviProTheme.alertRed),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(
                    Icons.logout_rounded,
                    color: DriviProTheme.alertRed,
                  ),
                  label: const Text(
                    'Cerrar sesión',
                    style: TextStyle(color: DriviProTheme.alertRed),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),

        // ── Versión de la app ─────────────────────────────────────────────
        const Center(
          child: Text(
            'DriviPro v1.0.0 • com.drivipro.app',
            style: TextStyle(
              fontSize: 11,
              color: DriviProTheme.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Tarjeta de sección reutilizable con lista de hijos
class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: DriviProTheme.carbonCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: DriviProTheme.subtleBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: DriviProTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

/// Fila de paquete de app monitoreada
class _PackageRow extends StatelessWidget {
  final String name;
  final String pkg;
  final Color color;

  const _PackageRow({
    required this.name,
    required this.pkg,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: DriviProTheme.profitGreen,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                color: DriviProTheme.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          Text(
            pkg,
            style: const TextStyle(
              color: DriviProTheme.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
