import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/drivipro_providers.dart';
import '../screens/rules_screen.dart';
import '../screens/settings_screen.dart';
import '../theme/app_theme.dart';
import 'drivipro_ui_components.dart';

/// Menú flotante expandible asociado al botón "+", replicando la captura de Más:
/// Comunidad WhatsApp, Perfil, Planes, Calificar, Soporte IA, FAQ, YouTube, Permisos,
/// Premios, Reglas existentes y control de decoración navideña.
class MoreMenuSheet extends ConsumerWidget {
  final VoidCallback onClose;

  const MoreMenuSheet({super.key, required this.onClose});

  void _openProvisional(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required String phaseNote,
  }) {
    onClose();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DriviProProvisionalScreen(
          title: title,
          subtitle: subtitle,
          icon: icon,
          phaseNote: phaseNote,
        ),
      ),
    );
  }

  void _openExistingScreen(
    BuildContext context, {
    required String title,
    required Widget screen,
  }) {
    onClose();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DriviProSubPageScaffold(
          title: title,
          useDarkSurface: true,
          child: screen,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final festiveEnabled = ref.watch(festiveThemeProvider);
    final permissions = ref.watch(permissionsProvider);

    return Positioned.fill(
      child: Stack(
        children: [
          // Fondo difuminado al tocar fuera
          GestureDetector(
            onTap: onClose,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
              child: Container(
                color: DriviProTheme.darkFeatureCard.withValues(alpha: 0.25),
              ),
            ),
          ),

          // Contenedor del menú flotante por encima de la barra inferior
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 94),
              child: Container(
                decoration: BoxDecoration(
                  color: DriviProTheme.lightBg,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: DriviProTheme.lightBorder),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withValues(alpha: 0.20),
                      blurRadius: 32,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    // Banner Comunidad WhatsApp
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFE6F8FF), Color(0xFFF0F6FF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: DriviProTheme.electricCyan.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'No estás solo en la vía',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: DriviProTheme.lightTextPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          DriviProCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                            borderRadius: 14,
                            onTap: () => _openProvisional(
                              context,
                              title: 'Comunidad DriviPro',
                              subtitle:
                                  'Grupo oficial de conductores DriviPro en WhatsApp para consejos de rutas y novedades.',
                              icon: Icons.groups_rounded,
                              phaseNote:
                                  'Enlace comunitario se conectará en la Fase 2H.',
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.chat_rounded,
                                  color: DriviProTheme.profitGreenDark,
                                  size: 22,
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Unirme a la Comunidad Oficial de WhatsApp',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: DriviProTheme.brandBlue,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: DriviProTheme.brandBlue,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Perfil
                    _MenuTile(
                      icon: Icons.person_outline_rounded,
                      title: 'Perfil',
                      subtitle: 'Configura tu cuenta, datos personales y vehículo',
                      onTap: () => _openProvisional(
                        context,
                        title: 'Perfil del Conductor',
                        subtitle:
                            'Nombre, teléfono vinculado, país, ciudad y vehículo registrado.',
                        icon: Icons.person_outline_rounded,
                        phaseNote:
                            'Formulario editable conectado a Supabase/Firebase en Fase 2B.',
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Tarjeta oscura destacada: Planes
                    DriviProDarkCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      borderRadius: 18,
                      onTap: () => _openProvisional(
                        context,
                        title: 'Planes DriviPro',
                        subtitle:
                            'Consulta los beneficios y la vigencia de tu acceso en DriviPro.',
                        icon: Icons.workspace_premium_rounded,
                        phaseNote:
                            'Módulo visual provisional. Los planes se integrarán en la Fase 2G.',
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: DriviProTheme.electricCyan
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.workspace_premium_rounded,
                              color: DriviProTheme.electricCyan,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Planes',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Vista provisional • Sin suscripción activa',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: DriviProTheme.electricCyan,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              gradient: DriviProTheme.brandGradient,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'Ver planes',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    _MenuTile(
                      icon: Icons.star_outline_rounded,
                      title: '¡Califícanos en Play Store!',
                      subtitle: 'Apóyanos con tu calificación',
                      onTap: () => _openProvisional(
                        context,
                        title: 'Calificar DriviPro',
                        subtitle: 'Tu opinión nos ayuda a seguir mejorando el copiloto.',
                        icon: Icons.star_rounded,
                        phaseNote: 'Enlace a tienda se habilitará en Fase 2H.',
                      ),
                    ),
                    const SizedBox(height: 10),

                    _MenuTile(
                      icon: Icons.auto_awesome_rounded,
                      title: 'Soporte Virtual con IA',
                      subtitle: 'Pregúntale lo que sea a nuestro asistente',
                      onTap: () => _openProvisional(
                        context,
                        title: 'Soporte Virtual con IA',
                        subtitle:
                            'Asistente conversacional de DriviPro para resolver dudas de permisos y uso.',
                        icon: Icons.auto_awesome_rounded,
                        phaseNote:
                            'Se conectará con backend seguro sin exponer claves en Fase 2H.',
                      ),
                    ),
                    const SizedBox(height: 10),

                    _MenuTile(
                      icon: Icons.help_outline_rounded,
                      title: 'Preguntas frecuentes',
                      subtitle: 'Respuestas a dudas comunes sobre DriviPro',
                      onTap: () => _openProvisional(
                        context,
                        title: 'Preguntas frecuentes',
                        subtitle:
                            'Guías rápidas sobre el semáforo de rentabilidad, permisos y compatibilidad.',
                        icon: Icons.help_outline_rounded,
                        phaseNote: 'Centro de preguntas frecuentes completo en Fase 2H.',
                      ),
                    ),
                    const SizedBox(height: 10),

                    _MenuTile(
                      icon: Icons.play_circle_filled_rounded,
                      iconColor: DriviProTheme.alertRed,
                      iconBg: const Color(0xFFFFEBF0),
                      title: 'Canal de YouTube',
                      subtitle: 'Tutoriales, novedades y contenido oficial',
                      onTap: () => _openProvisional(
                        context,
                        title: 'Canal oficial de YouTube',
                        subtitle: 'Tutoriales paso a paso para Android, Xiaomi, Honor y ZTE.',
                        icon: Icons.play_circle_filled_rounded,
                        phaseNote: 'Enlaces directos a videos en Fase 2H.',
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Permisos y ajustes existentes (conserva funcionalidad real + Firebase)
                    _MenuTile(
                      icon: Icons.verified_user_outlined,
                      title: 'Permisos y Cuenta',
                      subtitle: permissions.allGranted
                          ? 'Accesibilidad y Superposición activos'
                          : 'Configura permisos Android y tu cuenta',
                      showDot: !permissions.allGranted,
                      onTap: () => _openExistingScreen(
                        context,
                        title: 'Permisos y Ajustes',
                        screen: const SettingsScreen(),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Reglas existentes (conserva funcionalidad real de sliders)
                    _MenuTile(
                      icon: Icons.tune_rounded,
                      title: 'Parámetros de Rentabilidad',
                      subtitle: 'Tarifa mínima por km, minuto y viaje base',
                      onTap: () => _openExistingScreen(
                        context,
                        title: 'Reglas de Rentabilidad',
                        screen: const RulesScreen(),
                      ),
                    ),
                    const SizedBox(height: 10),

                    _MenuTile(
                      icon: Icons.card_giftcard_rounded,
                      title: 'Premios y Referidos',
                      subtitle: 'Gira la ruleta e invita amigos',
                      onTap: () {
                        ref.read(navIndexProvider.notifier).state = 3;
                        onClose();
                      },
                    ),
                    const SizedBox(height: 10),

                    // Interruptor configurable para decoración navideña
                    DriviProCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      borderRadius: 16,
                      child: Row(
                        children: [
                          const DriviProIconBadge(
                            icon: Icons.ac_unit_rounded,
                            iconColor: DriviProTheme.brandBlue,
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Decoración navideña',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: DriviProTheme.lightTextPrimary,
                                  ),
                                ),
                                Text(
                                  'Guirnaldas, nieve y gorro festivo',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: DriviProTheme.lightTextSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            value: festiveEnabled,
                            activeThumbColor: DriviProTheme.brandBlue,
                            onChanged: (v) => ref
                                .read(festiveThemeProvider.notifier)
                                .setEnabled(v),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color? iconBg;
  final String title;
  final String subtitle;
  final bool showDot;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    this.iconColor = DriviProTheme.brandBlue,
    this.iconBg,
    required this.title,
    required this.subtitle,
    this.showDot = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return DriviProCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: 16,
      onTap: onTap,
      child: Row(
        children: [
          DriviProIconBadge(
            icon: icon,
            iconColor: iconColor,
            backgroundColor: iconBg,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: DriviProTheme.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: DriviProTheme.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (showDot)
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(right: 6),
              decoration: const BoxDecoration(
                color: DriviProTheme.electricCyan,
                shape: BoxShape.circle,
              ),
            ),
          const Icon(
            Icons.chevron_right_rounded,
            color: DriviProTheme.lightTextSecondary,
          ),
        ],
      ),
    );
  }
}
