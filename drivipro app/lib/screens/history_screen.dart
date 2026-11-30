import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/analyzed_trip.dart';
import '../providers/drivipro_providers.dart';
import '../theme/app_theme.dart';

/// Historial de viajes detectados y evaluados por el copiloto.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  String _formatCop(double value) {
    return NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    ).format(value);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trips = ref.watch(tripHistoryProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Historial de Viajes',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: DriviProTheme.textPrimary,
              ),
            ),
            if (trips.isNotEmpty)
              TextButton(
                onPressed: () =>
                    ref.read(tripHistoryProvider.notifier).clearHistory(),
                child: const Text(
                  'Limpiar',
                  style: TextStyle(color: DriviProTheme.alertRed),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Ofertas analizadas en Uber Driver, DiDi Conductor, inDrive y Yango.',
          style: TextStyle(fontSize: 13, color: DriviProTheme.textSecondary),
        ),
        const SizedBox(height: 20),
        if (trips.isEmpty)
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: DriviProTheme.carbonCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: DriviProTheme.subtleBorder),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.route_rounded,
                  size: 42,
                  color: DriviProTheme.textSecondary,
                ),
                SizedBox(height: 12),
                Text(
                  'Aún no hay viajes registrados',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: DriviProTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Activa el copiloto o usa "Probar Tarjeta Flotante" en Inicio.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: DriviProTheme.textSecondary,
                  ),
                ),
              ],
            ),
          )
        else
          ...trips.map((trip) => _TripHistoryCard(
                trip: trip,
                formatCop: _formatCop,
              )),
      ],
    );
  }
}

class _TripHistoryCard extends StatelessWidget {
  final AnalyzedTrip trip;
  final String Function(double) formatCop;

  const _TripHistoryCard({
    required this.trip,
    required this.formatCop,
  });

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (trip.verdict) {
      TripVerdict.accept => (DriviProTheme.profitGreen, 'ACEPTAR'),
      TripVerdict.caution => (DriviProTheme.warningAmber, 'PRECAUCIÓN'),
      TripVerdict.reject => (DriviProTheme.alertRed, 'RECHAZAR'),
    };

    final timeStr = DateFormat('HH:mm').format(trip.analyzedAt);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DriviProTheme.carbonCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                '${trip.appSource} • $timeStr',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: DriviProTheme.electricCyan,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatCop(trip.fare),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: DriviProTheme.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                '${trip.totalKm.toStringAsFixed(1)} km • ${trip.totalMinutes.toStringAsFixed(0)} min',
                style: const TextStyle(
                  fontSize: 13,
                  color: DriviProTheme.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '${formatCop(trip.pricePerKm)}/km',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: DriviProTheme.textPrimary,
                ),
              ),
              const SizedBox(width: 14),
              Text(
                '${formatCop(trip.pricePerMin)}/min',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: DriviProTheme.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
