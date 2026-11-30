import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/drivipro_providers.dart';
import '../theme/app_theme.dart';

/// Pantalla de Ajustes: Permisos nativos, apps monitoreadas y cuenta Firebase.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

        // Tarjeta de Permisos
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
              const Text(
                'Accesos Nativos Requeridos',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: DriviProTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.accessibility_new_rounded,
                  color: permissions.accessibilityGranted
                      ? DriviProTheme.profitGreen
                      : DriviProTheme.alertRed,
                ),
                title: const Text('Servicio de Accesibilidad'),
                subtitle: Text(
                  permissions.accessibilityGranted
                      ? 'Habilitado'
                      : 'Toca para activar en Ajustes',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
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
                title: const Text('Mostrar sobre otras apps'),
                subtitle: Text(
                  permissions.overlayGranted
                      ? 'Habilitado'
                      : 'Toca para activar en Ajustes',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: bridge.openOverlaySettings,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Plataformas monitoreadas
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: DriviProTheme.carbonCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: DriviProTheme.subtleBorder),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Apps Monitoreadas (Paquetes Android)',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: DriviProTheme.textPrimary,
                ),
              ),
              SizedBox(height: 10),
              _PackageRow(name: 'Uber Driver', pkg: 'com.ubercab.driver'),
              _PackageRow(name: 'DiDi Conductor', pkg: 'com.didiglobal.driver'),
              _PackageRow(name: 'inDrive', pkg: 'sinet.startup.inDriver'),
              _PackageRow(name: 'Yango Pro', pkg: 'ru.yandex.taximeter'),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Estado de sincronización en la nube (Firebase)
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: DriviProTheme.carbonCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: DriviProTheme.subtleBorder),
          ),
          child: const Row(
            children: [
              Icon(Icons.cloud_done_rounded, color: DriviProTheme.electricCyan),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Respaldo Firebase (Auth & Firestore)',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: DriviProTheme.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Estructura lista para conectar google-services.json',
                      style: TextStyle(
                        fontSize: 12,
                        color: DriviProTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PackageRow extends StatelessWidget {
  final String name;
  final String pkg;

  const _PackageRow({required this.name, required this.pkg});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            name,
            style: const TextStyle(
              color: DriviProTheme.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          Text(
            pkg,
            style: const TextStyle(
              color: DriviProTheme.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
