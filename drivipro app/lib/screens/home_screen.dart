import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/drivipro_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/drivipro_ui_components.dart';
import '../widgets/festive_decorations.dart';
import 'rules_screen.dart';
import 'settings_screen.dart';

/// Pestaña 0 (Inicio):
/// Combina la nueva interfaz clara de DriviPro (selección 2x2 de plataformas,
/// banner promocional y botones flotantes de Primeros Pasos / Asistente)
/// conservando íntegro el interruptor maestro del copiloto, permisos y prueba flotante.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const _platforms = [
    (
      id: 'indrive',
      name: 'inDrive',
      asset: 'assets/images/apps/indrive.png',
      activeBg: Color(0xFFA7F300),
      activeFg: Color(0xFF0F172A),
    ),
    (
      id: 'didi',
      name: 'DiDi',
      asset: 'assets/images/apps/didi.png',
      activeBg: Color(0xFFFF8C00),
      activeFg: Colors.white,
    ),
    (
      id: 'uber',
      name: 'Uber',
      asset: 'assets/images/apps/uber.png',
      activeBg: Color(0xFF0F172A),
      activeFg: Colors.white,
    ),
    (
      id: 'yango',
      name: 'Yango',
      asset: 'assets/images/apps/yango.png',
      activeBg: Color(0xFFE11D48),
      activeFg: Colors.white,
    ),
  ];

  void _openRules(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const DriviProSubPageScaffold(
          title: 'Parámetros de Rentabilidad',
          useDarkSurface: true,
          child: RulesScreen(),
        ),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const DriviProSubPageScaffold(
          title: 'Permisos y Ajustes',
          useDarkSurface: true,
          child: SettingsScreen(),
        ),
      ),
    );
  }

  void _openProvisionalModal(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required String phaseNote,
  }) {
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rules = ref.watch(tripRulesProvider);
    final permissions = ref.watch(permissionsProvider);
    final selectedPlatforms = ref.watch(selectedPlatformsProvider);
    final festiveEnabled = ref.watch(festiveThemeProvider);

    return Stack(
      children: [
        RefreshIndicator(
          color: DriviProTheme.brandBlue,
          backgroundColor: DriviProTheme.lightSurface,
          onRefresh: () => ref.read(permissionsProvider.notifier).refresh(),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              20,
              festiveEnabled ? 34 : 18,
              20,
              120,
            ),
            children: [
              // Encabezado oficial DriviPro
              Row(
                children: [
                  Image.asset(
                    'assets/images/drivipro_logo.png',
                    width: 44,
                    height: 44,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DriviPro',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                            color: DriviProTheme.lightTextPrimary,
                          ),
                        ),
                        Text(
                          'Tu copiloto inteligente: menos lío, más ganancia',
                          style: TextStyle(
                            fontSize: 12,
                            color: DriviProTheme.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Pill Código promocional (provisional Fase 2G)
              Align(
                alignment: Alignment.centerLeft,
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => _openProvisionalModal(
                    context,
                    title: 'Código promocional',
                    subtitle:
                        'Canjea códigos promocionales o de invitación para sumar días gratis.',
                    icon: Icons.confirmation_number_outlined,
                    phaseNote:
                        'Validación y canje de códigos se conectarán en la Fase 2G.',
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: DriviProTheme.cyanSoftBg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: DriviProTheme.electricCyan.withValues(alpha: 0.45),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.local_offer_rounded,
                          size: 15,
                          color: DriviProTheme.brandBlue,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Código promocional',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: DriviProTheme.deepCyanText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Sección Aplicaciones de transporte (Grid 2x2)
              const Row(
                children: [
                  Icon(
                    Icons.directions_car_filled_outlined,
                    size: 18,
                    color: DriviProTheme.lightTextPrimary,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Aplicaciones de transporte',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: DriviProTheme.lightTextPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _platforms.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.25,
                ),
                itemBuilder: (context, index) {
                  final p = _platforms[index];
                  final isSelected = selectedPlatforms.contains(p.id);

                  return GestureDetector(
                    onTap: () => ref
                        .read(selectedPlatformsProvider.notifier)
                        .togglePlatform(p.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? p.activeBg
                            : DriviProTheme.lightSurface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isSelected
                              ? p.activeBg
                              : DriviProTheme.lightBorder,
                          width: isSelected ? 1.5 : 1,
                        ),
                        boxShadow: DriviProTheme.softCardShadow,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(17),
                        child: Stack(
                          children: [
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: CardSnowHeader(enabled: festiveEnabled),
                            ),
                            if (isSelected)
                              const Positioned(
                                top: 10,
                                right: 10,
                                child: CircleAvatar(
                                  radius: 12,
                                  backgroundColor: Colors.white,
                                  child: Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                    color: DriviProTheme.lightTextPrimary,
                                  ),
                                ),
                              ),
                            Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Image.asset(
                                      p.asset,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    p.name,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected
                                          ? p.activeFg
                                          : DriviProTheme.lightTextPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),

              // Banner aviso + botón Configurar parámetros para iniciar
              if (selectedPlatforms.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: DriviProTheme.cyanSoftBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: DriviProTheme.electricCyan.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: DriviProTheme.brandBlue,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Configura tus tarifas una sola vez para poder iniciar',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: DriviProTheme.deepCyanText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],

              DriviProGradientButton(
                label: 'Configurar parámetros para iniciar',
                icon: Icons.tune_rounded,
                onPressed: () => _openRules(context),
              ),
              const SizedBox(height: 16),

              // Tarjeta oscura destacada: Motor Copiloto Activo (funcionalidad real)
              DriviProDarkCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 9,
                                height: 9,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: rules.copilotEnabled
                                      ? DriviProTheme.profitGreen
                                      : DriviProTheme.alertRed,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                rules.copilotEnabled
                                    ? 'COPILOTO ACTIVO'
                                    : 'COPILOTO EN PAUSA',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                  color: rules.copilotEnabled
                                      ? DriviProTheme.profitGreen
                                      : DriviProTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Activar Copiloto',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Evalúa ofertas en pantalla con el semáforo flotante.',
                            style: TextStyle(
                              fontSize: 12,
                              color: DriviProTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: rules.copilotEnabled,
                      activeThumbColor: DriviProTheme.profitGreen,
                      onChanged: (value) async {
                        await ref.read(permissionsProvider.notifier).refresh();
                        final perms = ref.read(permissionsProvider);
                        if (value && !perms.allGranted && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Activa primero los permisos de Accesibilidad y Superposición.',
                              ),
                            ),
                          );
                        }
                        await ref
                            .read(tripRulesProvider.notifier)
                            .toggleCopilot(value);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Estado resumido de Permisos + Acceso rápido a Prueba Flotante
              DriviProCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Estado del Sistema',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: DriviProTheme.lightTextPrimary,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _openSettings(context),
                          icon: const Icon(Icons.settings_outlined, size: 16),
                          label: const Text('Configurar'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _PermissionCompactRow(
                      label: 'Accesibilidad',
                      granted: permissions.accessibilityGranted,
                      onTap: () => ref
                          .read(nativeBridgeProvider)
                          .openAccessibilitySettings(),
                    ),
                    const Divider(color: DriviProTheme.lightBorder, height: 18),
                    _PermissionCompactRow(
                      label: 'Superposición',
                      granted: permissions.overlayGranted,
                      onTap: () =>
                          ref.read(nativeBridgeProvider).openOverlaySettings(),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          try {
                            await ref
                                .read(nativeBridgeProvider)
                                .showTestOverlay();
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.toString())),
                              );
                            }
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: DriviProTheme.brandBlue,
                          side: const BorderSide(
                            color: DriviProTheme.electricCyan,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: const Icon(Icons.bolt_rounded, size: 18),
                        label: const Text(
                          'Probar Tarjeta Flotante',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Dos botones flotantes circulares a la derecha inferior (Cohete + Soporte)
        Positioned(
          right: 16,
          bottom: 102,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  _FloatingSideCircle(
                    filled: true,
                    icon: Icons.rocket_launch_rounded,
                    tooltip: 'Primeros Pasos',
                    onTap: () => _openProvisionalModal(
                      context,
                      title: 'Primeros Pasos',
                      subtitle:
                          'Tutoriales paso a paso para instalar DriviPro, AD Plugin, permisos Xiaomi/Honor/ZTE y zonas.',
                      icon: Icons.rocket_launch_rounded,
                      phaseNote:
                          'Guía interactiva completa con videos en Fase 2H.',
                    ),
                  ),
                  if (festiveEnabled)
                    const Positioned(
                      top: -7,
                      right: -2,
                      child: SantaHatAccent(enabled: true),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              _FloatingSideCircle(
                filled: false,
                icon: Icons.support_agent_rounded,
                tooltip: 'Asistente / Soporte',
                onTap: () => _openProvisionalModal(
                  context,
                  title: 'Soporte Virtual con IA',
                  subtitle:
                      'Asistente de soporte DriviPro para resolver dudas sobre tu cuenta, permisos y configuración.',
                  icon: Icons.support_agent_rounded,
                  phaseNote:
                      'Chat IA conectado con backend seguro en Fase 2H.',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PermissionCompactRow extends StatelessWidget {
  final String label;
  final bool granted;
  final VoidCallback onTap;

  const _PermissionCompactRow({
    required this.label,
    required this.granted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          granted ? Icons.check_circle_rounded : Icons.error_outline_rounded,
          size: 18,
          color: granted
              ? DriviProTheme.profitGreenDark
              : DriviProTheme.alertRed,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: DriviProTheme.lightTextPrimary,
            ),
          ),
        ),
        if (granted)
          const Text(
            'Activo',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: DriviProTheme.profitGreenDark,
            ),
          )
        else
          InkWell(
            onTap: onTap,
            child: const Text(
              'Activar >',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: DriviProTheme.brandBlue,
              ),
            ),
          ),
      ],
    );
  }
}

class _FloatingSideCircle extends StatelessWidget {
  final bool filled;
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _FloatingSideCircle({
    required this.filled,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: filled ? DriviProTheme.brandGradient : null,
            color: filled ? null : DriviProTheme.lightSurface,
            border: filled
                ? Border.all(color: Colors.white, width: 2)
                : Border.all(color: DriviProTheme.electricCyan, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.14),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Icon(
            icon,
            color: filled ? Colors.white : DriviProTheme.brandBlue,
            size: 24,
          ),
        ),
      ),
    );
  }
}
