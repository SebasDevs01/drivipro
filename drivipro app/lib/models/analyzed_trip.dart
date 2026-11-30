import 'trip_rule.dart';

/// Resultado del semáforo de rentabilidad.
enum TripVerdict { accept, caution, reject }

/// Modelo de viaje analizado en tiempo real o simulado.
class AnalyzedTrip {
  final String id;
  final String appSource;
  final double fare;
  final double pickupKm;
  final double tripKm;
  final double totalKm;
  final double totalMinutes;
  final double pricePerKm;
  final double pricePerMin;
  final TripVerdict verdict;
  final DateTime analyzedAt;

  const AnalyzedTrip({
    required this.id,
    required this.appSource,
    required this.fare,
    required this.pickupKm,
    required this.tripKm,
    required this.totalKm,
    required this.totalMinutes,
    required this.pricePerKm,
    required this.pricePerMin,
    required this.verdict,
    required this.analyzedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'appSource': appSource,
        'fare': fare,
        'pickupKm': pickupKm,
        'tripKm': tripKm,
        'totalKm': totalKm,
        'totalMinutes': totalMinutes,
        'pricePerKm': pricePerKm,
        'pricePerMin': pricePerMin,
        'verdict': verdict.name.toUpperCase(),
        'timestampMs': analyzedAt.millisecondsSinceEpoch,
      };

  factory AnalyzedTrip.fromMap(Map<dynamic, dynamic> map) {
    final verdictStr = (map['verdict']?.toString() ?? 'REJECT').toUpperCase();
    final verdict = switch (verdictStr) {
      'ACCEPT' => TripVerdict.accept,
      'CAUTION' => TripVerdict.caution,
      _ => TripVerdict.reject,
    };

    final timestampMs = (map['timestampMs'] as num?)?.toInt() ??
        DateTime.now().millisecondsSinceEpoch;

    return AnalyzedTrip(
      id: map['id']?.toString() ?? timestampMs.toString(),
      appSource: map['appSource']?.toString() ?? 'App',
      fare: (map['fare'] as num?)?.toDouble() ?? 0.0,
      pickupKm: (map['pickupKm'] as num?)?.toDouble() ?? 0.0,
      tripKm: (map['tripKm'] as num?)?.toDouble() ?? 0.0,
      totalKm: (map['totalKm'] as num?)?.toDouble() ?? 0.1,
      totalMinutes: (map['totalMinutes'] as num?)?.toDouble() ?? 1.0,
      pricePerKm: (map['pricePerKm'] as num?)?.toDouble() ?? 0.0,
      pricePerMin: (map['pricePerMin'] as num?)?.toDouble() ?? 0.0,
      verdict: verdict,
      analyzedAt: DateTime.fromMillisecondsSinceEpoch(timestampMs),
    );
  }
}

/// Espejo exacto en Dart de TripCalculator.kt.
class TripCalculator {
  TripCalculator._();

  static AnalyzedTrip evaluate({
    required String appSource,
    required double fare,
    required double pickupKm,
    required double tripKm,
    required double totalMinutes,
    required TripRule rules,
  }) {
    final safeFare = fare < 0 ? 0.0 : fare;
    final safePickup = pickupKm < 0 ? 0.0 : pickupKm;
    final safeTrip = tripKm < 0 ? 0.0 : tripKm;
    final totalKm = (safePickup + safeTrip) < 0.1 ? 0.1 : (safePickup + safeTrip);
    final safeMinutes = totalMinutes < 1.0 ? 1.0 : totalMinutes;

    final pricePerKm = safeFare / totalKm;
    final pricePerMin = safeFare / safeMinutes;

    final TripVerdict verdict;
    if (pricePerKm >= rules.minPricePerKm &&
        pricePerMin >= rules.minPricePerMin &&
        safeFare >= rules.minFare) {
      verdict = TripVerdict.accept;
    } else if (pricePerKm >= rules.minPricePerKm * 0.80 &&
        pricePerMin >= rules.minPricePerMin * 0.80 &&
        safeFare >= rules.minFare * 0.80) {
      verdict = TripVerdict.caution;
    } else {
      verdict = TripVerdict.reject;
    }

    final now = DateTime.now();
    return AnalyzedTrip(
      id: now.millisecondsSinceEpoch.toString(),
      appSource: appSource,
      fare: safeFare,
      pickupKm: safePickup,
      tripKm: safeTrip,
      totalKm: totalKm,
      totalMinutes: safeMinutes,
      pricePerKm: pricePerKm,
      pricePerMin: pricePerMin,
      verdict: verdict,
      analyzedAt: now,
    );
  }
}
