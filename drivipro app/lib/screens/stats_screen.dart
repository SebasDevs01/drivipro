import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/analyzed_trip.dart';
import '../providers/drivipro_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/drivipro_ui_components.dart';
import 'history_screen.dart';

/// Pestaña 2 (Estadísticas):
/// Muestra métricas reales derivadas de [tripHistoryProvider] (ofertas analizadas,
/// aceptadas, en revisión y descartadas, gráfica semanal Lun–Dom y desglose por plataforma),
/// conservando el acceso completo a [HistoryScreen].
class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  String _selectedApp = 'INDRIVE';

  static const _apps = [
    (key: 'INDRIVE', label: 'inDrive', asset: 'assets/images/apps/indrive.png'),
    (key: 'UBER', label: 'Uber', asset: 'assets/images/apps/uber.png'),
    (key: 'DIDI', label: 'DiDi', asset: 'assets/images/apps/didi.png'),
    (key: 'YANGO', label: 'Yango', asset: 'assets/images/apps/yango.png'),
  ];

  bool _matchesApp(AnalyzedTrip trip, String appKey) {
    return trip.appSource.toUpperCase().contains(appKey);
  }

  void _showAppSelectorSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: DriviProTheme.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Selecciona una app para ver sus ofertas',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: DriviProTheme.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 16),
              ..._apps.map((app) => ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    leading: Container(
                      width: 42,
                      height: 42,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: DriviProTheme.lightBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: DriviProTheme.lightBorder),
                      ),
                      child: Image.asset(app.asset, fit: BoxFit.contain),
                    ),
                    title: Text(
                      app.key,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: DriviProTheme.lightTextPrimary,
                      ),
                    ),
                    subtitle: Text(
                      'Ver ofertas analizadas en ${app.label}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: DriviProTheme.lightTextSecondary,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      setState(() => _selectedApp = app.key);
                      Navigator.of(context).pop();
                    },
                  )),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trips = ref.watch(tripHistoryProvider);

    final totalAnalyzed = trips.length;
    final accepted =
        trips.where((t) => t.verdict == TripVerdict.accept).length;
    final inReview =
        trips.where((t) => t.verdict == TripVerdict.caution).length;
    final discarded =
        trips.where((t) => t.verdict == TripVerdict.reject).length;
    final appTrips = trips.where((t) => _matchesApp(t, _selectedApp)).toList();

    final weekCounts = List<int>.filled(7, 0);
    for (final trip in appTrips) {
      final weekdayIndex = (trip.analyzedAt.weekday - 1).clamp(0, 6);
      weekCounts[weekdayIndex]++;
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Estadísticas',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: DriviProTheme.lightTextPrimary,
                  ),
                ),
                Text(
                  'Lo que DriviPro analizó por ti',
                  style: TextStyle(
                    fontSize: 13,
                    color: DriviProTheme.lightTextSecondary,
                  ),
                ),
              ],
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const DriviProSubPageScaffold(
                      title: 'Historial Detallado',
                      useDarkSurface: true,
                      child: HistoryScreen(),
                    ),
                  ),
                );
              },
              child: const Text(
                'Ver detalle',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: DriviProTheme.brandBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Banner estado vacío cuando aún no hay ofertas analizadas
        if (trips.isEmpty) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: DriviProTheme.cyanSoftBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: DriviProTheme.electricCyan.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                Image.asset(
                  'assets/images/drivipro_logo.png',
                  width: 48,
                  height: 48,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Aún no hay ofertas registradas',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: DriviProTheme.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Activa el copiloto en Inicio para registrar las ofertas evaluadas.',
                        style: TextStyle(
                          fontSize: 12,
                          color: DriviProTheme.lightTextSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: () =>
                            ref.read(navIndexProvider.notifier).state = 0,
                        child: const Text(
                          'Ir al Inicio',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: DriviProTheme.brandBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Tarjeta oscura principal: Ofertas analizadas (dato real de tripHistoryProvider)
        DriviProDarkCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ofertas analizadas',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: DriviProTheme.electricCyan,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$totalAnalyzed',
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      totalAnalyzed == 0
                          ? 'Sin ofertas aún'
                          : 'Evaluadas según tus reglas',
                      style: const TextStyle(
                        fontSize: 12,
                        color: DriviProTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: DriviProTheme.brandGradient,
                  border: Border.all(
                    color: DriviProTheme.electricCyan.withValues(alpha: 0.45),
                    width: 4,
                  ),
                ),
                child: const Icon(Icons.analytics_rounded, color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Desglose exacto según TripVerdict (accept / caution / reject)
        Row(
          children: [
            Expanded(
              child: _VerdictMetricCard(
                title: 'Ofertas aceptadas',
                count: accepted,
                dotColor: DriviProTheme.profitGreenDark,
                subtitle: accepted == 0
                    ? 'Sin ofertas aún'
                    : 'Cumplen 100% tus reglas',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _VerdictMetricCard(
                title: 'Ofertas en revisión',
                count: inReview,
                dotColor: DriviProTheme.warningAmber,
                subtitle: inReview == 0
                    ? 'Sin ofertas aún'
                    : 'Precaución (≥80%)',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _VerdictMetricCard(
          title: 'Ofertas descartadas',
          count: discarded,
          dotColor: DriviProTheme.alertRed,
          subtitle:
              discarded == 0 ? 'Sin ofertas aún' : 'Debajo del 80% mínimo',
          horizontal: true,
        ),
        const SizedBox(height: 14),

        // Tarjeta gráfica semanal Lun–Dom con selector por plataforma
        DriviProCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ofertas por semana',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: DriviProTheme.lightTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${appTrips.length}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: DriviProTheme.lightTextPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: _showAppSelectorSheet,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: DriviProTheme.lightBg,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: DriviProTheme.lightBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _selectedApp,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: DriviProTheme.lightTextPrimary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _WeeklyChart(counts: weekCounts),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Grid 2x2 resumen por aplicación conectada
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _apps.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.45,
          ),
          itemBuilder: (_, index) {
            final app = _apps[index];
            final count = trips.where((t) => _matchesApp(t, app.key)).length;
            return DriviProCard(
              padding: const EdgeInsets.all(14),
              onTap: () => setState(() => _selectedApp = app.key),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: DriviProTheme.lightBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Image.asset(app.asset, fit: BoxFit.contain),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.label,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: DriviProTheme.lightTextPrimary,
                        ),
                      ),
                      Text(
                        count == 0 ? 'Sin ofertas aún' : '$count analizadas',
                        style: const TextStyle(
                          fontSize: 12,
                          color: DriviProTheme.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  final List<int> counts;

  const _WeeklyChart({required this.counts});

  static const _days = ['Lun', 'Mar', 'Mie', 'Jue', 'Vie', 'Sab', 'Dom'];

  @override
  Widget build(BuildContext context) {
    final maxVal = counts.fold<int>(1, (a, b) => a > b ? a : b);
    final total = counts.fold<int>(0, (a, b) => a + b);

    return Stack(
      alignment: Alignment.center,
      children: [
        Column(
          children: [
            SizedBox(
              height: 112,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(7, (i) {
                  final ratio = total == 0 ? 0.0 : counts[i] / maxVal;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Container(
                        height: 8 + (ratio * 96),
                        decoration: BoxDecoration(
                          gradient: total == 0
                              ? null
                              : DriviProTheme.brandGradient,
                          color: total == 0
                              ? DriviProTheme.lightSurfaceSoft
                              : null,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: _days
                  .map(
                    (d) => Expanded(
                      child: Text(
                        d,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: DriviProTheme.lightTextPrimary,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
        if (total == 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: DriviProTheme.lightBorder),
              boxShadow: DriviProTheme.softCardShadow,
            ),
            child: const Text(
              'Aquí verás tu semana cuando DriviPro analice ofertas',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: DriviProTheme.lightTextSecondary,
              ),
            ),
          ),
      ],
    );
  }
}

class _VerdictMetricCard extends StatelessWidget {
  final String title;
  final int count;
  final Color dotColor;
  final String subtitle;
  final bool horizontal;

  const _VerdictMetricCard({
    required this.title,
    required this.count,
    required this.dotColor,
    required this.subtitle,
    this.horizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    final header = Row(
      children: [
        Icon(Icons.circle, size: 9, color: dotColor),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: DriviProTheme.lightTextPrimary,
            ),
          ),
        ),
      ],
    );

    final countText = Text(
      '$count',
      style: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: DriviProTheme.lightTextPrimary,
      ),
    );

    final subtitleText = Text(
      subtitle,
      style: const TextStyle(
        fontSize: 12,
        color: DriviProTheme.lightTextSecondary,
      ),
    );

    return DriviProCard(
      padding: const EdgeInsets.all(16),
      child: horizontal
          ? Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      header,
                      const SizedBox(height: 4),
                      subtitleText,
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                countText,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header,
                const SizedBox(height: 8),
                countText,
                subtitleText,
              ],
            ),
    );
  }
}
