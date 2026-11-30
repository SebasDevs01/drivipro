import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/analyzed_trip.dart';
import '../providers/drivipro_providers.dart';
import '../theme/app_theme.dart';

/// Dashboard principal de DriviPro:
/// - Interruptor maestro "Activar Copiloto"
/// - Estado de permisos en tiempo real (indicadores verde/rojo)
/// - Tarjetas resumen de ganancias y viajes filtrados hoy
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _formatCop(double value) {
    final fmt = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    );
    return fmt.format(value);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rules = ref.watch(tripRulesProvider);
    final permissions = ref.watch(permissionsProvider);
    final history = ref.watch(tripHistoryProvider);

    final now = DateTime.now();
    final todayTrips = history.where((t) {
      return t.analyzedAt.year == now.year &&
          t.analyzedAt.month == now.month &&
          t.analyzedAt.day == now.day;
    }).toList();

    final acceptedToday =
        todayTrips.where((t) => t.verdict == TripVerdict.accept).toList();
    final projectedEarnings =
        acceptedToday.fold<double>(0.0, (sum, t) => sum + t.fare);

    return RefreshIndicator(
      color: DriviProTheme.electricCyan,
      backgroundColor: DriviProTheme.carbonCard,
      onRefresh: () => ref.read(permissionsProvider.notifier).refresh(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
        children: [
          // Encabezado de marca
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: DriviProTheme.brandGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.speed_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DriviPro',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: DriviProTheme.textPrimary,
                    ),
                  ),
                  Text(
                    'Copiloto de rentabilidad en tiempo real',
                    style: TextStyle(
                      fontSize: 12,
                      color: DriviProTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 22),

          // Tarjeta Interruptor Maestro ("Activar Copiloto")
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: DriviProTheme.carbonCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: rules.copilotEnabled
                    ? DriviProTheme.profitGreen
                    : DriviProTheme.subtleBorder,
                width: rules.copilotEnabled ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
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
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: rules.copilotEnabled
                                  ? DriviProTheme.profitGreen
                                  : DriviProTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Activar Copiloto',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: DriviProTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Lee Uber, DiDi, inDrive y Yango automáticamente en pantalla.',
                        style: TextStyle(
                          fontSize: 13,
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
          const SizedBox(height: 16),

          // Estado de Permisos en tiempo real (Verde / Rojo)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: DriviProTheme.carbonCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: DriviProTheme.subtleBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Permisos del Sistema',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: DriviProTheme.textPrimary,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () =>
                          ref.read(permissionsProvider.notifier).refresh(),
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: const Text('Verificar'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _PermissionTile(
                  title: 'Lectura de Pantalla (Accesibilidad)',
                  granted: permissions.accessibilityGranted,
                  onPressed: () => ref
                      .read(nativeBridgeProvider)
                      .openAccessibilitySettings(),
                ),
                const Divider(color: DriviProTheme.subtleBorder, height: 18),
                _PermissionTile(
                  title: 'Tarjeta Flotante (Superposición)',
                  granted: permissions.overlayGranted,
                  onPressed: () =>
                      ref.read(nativeBridgeProvider).openOverlaySettings(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Métricas de hoy (Ganancias estimadas + Viajes filtrados)
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  label: 'Ganancias Hoy (Verdes)',
                  value: _formatCop(projectedEarnings),
                  accent: DriviProTheme.profitGreen,
                  icon: Icons.attach_money_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricCard(
                  label: 'Viajes Analizados Hoy',
                  value: '${todayTrips.length}',
                  accent: DriviProTheme.electricCyan,
                  icon: Icons.analytics_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Botón de prueba rápida del Overlay nativo o simulación en Dart
          SizedBox(
            height: 52,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: DriviProTheme.brandGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () async {
                  final simulated = TripCalculator.evaluate(
                    appSource: 'Uber Driver (Demo)',
                    fare: 18500,
                    pickupKm: 1.2,
                    tripKm: 5.0,
                    totalMinutes: 14,
                    rules: rules,
                  );
                  await ref
                      .read(tripHistoryProvider.notifier)
                      .addTrip(simulated);

                  try {
                    await ref.read(nativeBridgeProvider).showTestOverlay();
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString())),
                      );
                    }
                  }
                },
                icon: const Icon(Icons.bolt_rounded, color: Colors.white),
                label: const Text(
                  'Probar Tarjeta Flotante',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  final String title;
  final bool granted;
  final VoidCallback onPressed;

  const _PermissionTile({
    required this.title,
    required this.granted,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor =
        granted ? DriviProTheme.profitGreen : DriviProTheme.alertRed;

    return Row(
      children: [
        Icon(
          granted ? Icons.check_circle_rounded : Icons.error_rounded,
          color: statusColor,
          size: 20,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: DriviProTheme.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                granted ? 'Activo y listo' : 'Requiere activación',
                style: TextStyle(color: statusColor, fontSize: 12),
              ),
            ],
          ),
        ),
        if (!granted)
          OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: DriviProTheme.electricCyan),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            ),
            child: const Text(
              'Activar',
              style: TextStyle(color: DriviProTheme.electricCyan, fontSize: 12),
            ),
          ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;
  final IconData icon;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.accent,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DriviProTheme.carbonCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: DriviProTheme.subtleBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent, size: 22),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: DriviProTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: DriviProTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
