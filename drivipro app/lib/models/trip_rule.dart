/// Reglas de rentabilidad configuradas por el conductor.
class TripRule {
  final double minPricePerKm;
  final double minPricePerMin;
  final double minFare;
  final bool copilotEnabled;

  const TripRule({
    this.minPricePerKm = 2000.0,
    this.minPricePerMin = 600.0,
    this.minFare = 8000.0,
    this.copilotEnabled = false,
  });

  TripRule copyWith({
    double? minPricePerKm,
    double? minPricePerMin,
    double? minFare,
    bool? copilotEnabled,
  }) {
    return TripRule(
      minPricePerKm: minPricePerKm ?? this.minPricePerKm,
      minPricePerMin: minPricePerMin ?? this.minPricePerMin,
      minFare: minFare ?? this.minFare,
      copilotEnabled: copilotEnabled ?? this.copilotEnabled,
    );
  }

  Map<String, dynamic> toMap() => {
        'minPricePerKm': minPricePerKm,
        'minPricePerMin': minPricePerMin,
        'minFare': minFare,
        'copilotEnabled': copilotEnabled,
      };

  factory TripRule.fromMap(Map<String, dynamic> map) {
    return TripRule(
      minPricePerKm: (map['minPricePerKm'] as num?)?.toDouble() ?? 2000.0,
      minPricePerMin: (map['minPricePerMin'] as num?)?.toDouble() ?? 600.0,
      minFare: (map['minFare'] as num?)?.toDouble() ?? 8000.0,
      copilotEnabled: map['copilotEnabled'] as bool? ?? false,
    );
  }
}
