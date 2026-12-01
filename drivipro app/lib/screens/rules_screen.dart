import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/trip_rule.dart';
import '../providers/drivipro_providers.dart';
import '../theme/app_theme.dart';

/// Pantalla de Filtros y Reglas de Rentabilidad.
/// Sincroniza sliders e inputs numéricos con SharedPreferences y Kotlin al instante.
class RulesScreen extends ConsumerStatefulWidget {
  const RulesScreen({super.key});

  @override
  ConsumerState<RulesScreen> createState() => _RulesScreenState();
}

class _RulesScreenState extends ConsumerState<RulesScreen> {
  late TextEditingController _kmCtrl;
  late TextEditingController _minCtrl;
  late TextEditingController _fareCtrl;

  @override
  void initState() {
    super.initState();
    final rules = ref.read(tripRulesProvider);
    _kmCtrl = TextEditingController(text: rules.minPricePerKm.round().toString());
    _minCtrl = TextEditingController(text: rules.minPricePerMin.round().toString());
    _fareCtrl = TextEditingController(text: rules.minFare.round().toString());
  }

  @override
  void dispose() {
    _kmCtrl.dispose();
    _minCtrl.dispose();
    _fareCtrl.dispose();
    super.dispose();
  }

  void _saveRules(TripRule updated) {
    ref.read(tripRulesProvider.notifier).updateRules(updated);
  }

  @override
  Widget build(BuildContext context) {
    final rules = ref.watch(tripRulesProvider);

    ref.listen<TripRule>(tripRulesProvider, (prev, next) {
      final kmText = next.minPricePerKm.round().toString();
      if (_kmCtrl.text != kmText && prev?.minPricePerKm != next.minPricePerKm) {
        _kmCtrl.text = kmText;
      }
      final minText = next.minPricePerMin.round().toString();
      if (_minCtrl.text != minText && prev?.minPricePerMin != next.minPricePerMin) {
        _minCtrl.text = minText;
      }
      final fareText = next.minFare.round().toString();
      if (_fareCtrl.text != fareText && prev?.minFare != next.minFare) {
        _fareCtrl.text = fareText;
      }
    });

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      children: [
        const Text(
          'Reglas de Rentabilidad',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: DriviProTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Define tus umbrales mínimos para que el semáforo evalúe cada oferta en menos de 100ms.',
          style: TextStyle(fontSize: 13, color: DriviProTheme.textSecondary),
        ),
        const SizedBox(height: 22),

        _RuleSliderCard(
          title: 'Tarifa mínima por kilómetro',
          subtitle: 'Verde si cumple 100%, Amarillo desde 80%',
          value: rules.minPricePerKm.clamp(1000, 5000),
          min: 1000,
          max: 5000,
          divisions: 40,
          suffix: '/km',
          controller: _kmCtrl,
          onChanged: (val) {
            _kmCtrl.text = val.round().toString();
            _saveRules(rules.copyWith(minPricePerKm: val));
          },
          onSubmitted: (raw) {
            final parsed = double.tryParse(raw);
            if (parsed != null && parsed >= 500) {
              _saveRules(rules.copyWith(minPricePerKm: parsed));
            }
          },
        ),
        const SizedBox(height: 16),

        _RuleSliderCard(
          title: 'Tarifa mínima por minuto',
          subtitle: 'Protege tus ingresos en horas pico o tráfico lento',
          value: rules.minPricePerMin.clamp(300, 2000),
          min: 300,
          max: 2000,
          divisions: 34,
          suffix: '/min',
          controller: _minCtrl,
          onChanged: (val) {
            _minCtrl.text = val.round().toString();
            _saveRules(rules.copyWith(minPricePerMin: val));
          },
          onSubmitted: (raw) {
            final parsed = double.tryParse(raw);
            if (parsed != null && parsed >= 100) {
              _saveRules(rules.copyWith(minPricePerMin: parsed));
            }
          },
        ),
        const SizedBox(height: 16),

        _RuleSliderCard(
          title: 'Monto mínimo de viaje',
          subtitle: 'Descarta carreras demasiado cortas',
          value: rules.minFare.clamp(5000, 30000),
          min: 5000,
          max: 30000,
          divisions: 50,
          suffix: ' COP',
          controller: _fareCtrl,
          onChanged: (val) {
            _fareCtrl.text = val.round().toString();
            _saveRules(rules.copyWith(minFare: val));
          },
          onSubmitted: (raw) {
            final parsed = double.tryParse(raw);
            if (parsed != null && parsed >= 1000) {
              _saveRules(rules.copyWith(minFare: parsed));
            }
          },
        ),
      ],
    );
  }
}

class _RuleSliderCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String suffix;
  final TextEditingController controller;
  final ValueChanged<double> onChanged;
  final ValueChanged<String> onSubmitted;

  const _RuleSliderCard({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.suffix,
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
  });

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
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: DriviProTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Slider(
                  value: value,
                  min: min,
                  max: max,
                  divisions: divisions,
                  onChanged: onChanged,
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 112,
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  onSubmitted: onSubmitted,
                  style: const TextStyle(
                    color: DriviProTheme.electricCyan,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    prefixText: '\$',
                    suffixText: suffix,
                    suffixStyle: const TextStyle(
                      color: DriviProTheme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
