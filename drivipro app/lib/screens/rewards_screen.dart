import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/drivipro_ui_components.dart';

/// Pestaña 3 (Premios y Referidos) — Estructura visual de la Fase 2A.
/// Ruleta semanal, hitos de invitación y código compartible en estado provisional
/// hasta conectar la lógica real en Fase 2G.
class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const sampleChars = ['D', 'R', 'I', 'V', 'I'];

    void notifyProvisional(String feature) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$feature se habilitará en la Fase 2G (Premios y Referidos).'),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      children: [
        // Encabezado Premios + chip Mi código
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Premios',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: DriviProTheme.lightTextPrimary,
                    ),
                  ),
                  Text(
                    'Gira la ruleta e invita amigos para sumar días gratis',
                    style: TextStyle(
                      fontSize: 12,
                      color: DriviProTheme.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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
                  Text(
                    'Código: DRIVI',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: DriviProTheme.deepCyanText,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    Icons.copy_rounded,
                    size: 14,
                    color: DriviProTheme.brandBlue,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        const DriviProProvisionalBanner(
          title: 'Módulo Premios y Referidos',
          description:
              'Vista estructural provisional. Los códigos reales y giros de ruleta se conectarán en Fase 2G.',
        ),
        const SizedBox(height: 14),

        // Tarjeta oscura: Gira la ruleta
        DriviProDarkCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              SizedBox(
                width: 68,
                height: 68,
                child: CustomPaint(painter: _MiniWheelPainter()),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gira la ruleta',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Gana días extra cada semana',
                      style: TextStyle(
                        fontSize: 12,
                        color: DriviProTheme.textSecondary,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Vista previa disponible',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: DriviProTheme.electricCyan,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () => notifyProvisional('La ruleta semanal'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: DriviProTheme.brandBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: const Text(
                  'Girar',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        const Text(
          'Invita y gana',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: DriviProTheme.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'Cada amigo que active un plan con tu código te da 3 días',
          style: TextStyle(
            fontSize: 12,
            color: DriviProTheme.lightTextSecondary,
          ),
        ),
        const SizedBox(height: 12),

        // Tarjeta oscura de hitos
        DriviProDarkCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tu próxima meta',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: DriviProTheme.electricCyan,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '+3 días',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'al llegar a 5 referidos registrados',
                          style: TextStyle(
                            fontSize: 12,
                            color: DriviProTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 66,
                    height: 66,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: DriviProTheme.brandGradient,
                    ),
                    child: const Center(
                      child: Text(
                        '+3',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Invita amigos para desbloquear más días',
                style: TextStyle(
                  fontSize: 12,
                  color: DriviProTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: const [
                  Expanded(
                    child: _MilestoneBox(
                      days: '3',
                      subtitle: '0/5 registros',
                      active: true,
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: _MilestoneBox(
                      days: '5',
                      subtitle: '5 compras',
                      active: false,
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: _MilestoneBox(
                      days: '7',
                      subtitle: '10 compras',
                      active: false,
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: _MilestoneBox(
                      days: '10',
                      subtitle: '25 compras',
                      active: false,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Te faltan 5 registros',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Tarjeta Comparte con tus amigos
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: DriviProTheme.cyanSoftBg,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: DriviProTheme.electricCyan.withValues(alpha: 0.45),
            ),
          ),
          child: Column(
            children: [
              const Row(
                children: [
                  DriviProIconBadge(
                    icon: Icons.group_add_rounded,
                    backgroundColor: Colors.white,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Comparte con tus amigos',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: DriviProTheme.lightTextPrimary,
                          ),
                        ),
                        Text(
                          'Reciben días gratis al registrarse con tu código (vista previa).',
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
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: sampleChars
                    .map(
                      (c) => Container(
                        width: 52,
                        height: 54,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: DriviProTheme.lightBorder),
                        ),
                        child: Text(
                          c,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: DriviProTheme.lightTextPrimary,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
              DriviProGradientButton(
                label: 'Compartir mi código',
                onPressed: () => notifyProvisional('Compartir código'),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => notifyProvisional('Copiar código'),
                icon: const Icon(Icons.copy_rounded, size: 16),
                label: const Text(
                  'Copiar código',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: DriviProTheme.lightTextPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Lista vacía Tus referidos
        const Text(
          'Tus referidos',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: DriviProTheme.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 12),
        DriviProCard(
          padding: const EdgeInsets.all(24),
          child: const Column(
            children: [
              DriviProIconBadge(icon: Icons.people_outline_rounded, size: 54),
              SizedBox(height: 12),
              Text(
                'Aún no tienes referidos',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: DriviProTheme.lightTextPrimary,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Comparte tu código. Aquí verás a cada persona que se registre con él.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: DriviProTheme.lightTextSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MilestoneBox extends StatelessWidget {
  final String days;
  final String subtitle;
  final bool active;

  const _MilestoneBox({
    required this.days,
    required this.subtitle,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        gradient: active ? DriviProTheme.brandGradient : null,
        color: active ? null : const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: active ? DriviProTheme.electricCyan : DriviProTheme.subtleBorder,
        ),
      ),
      child: Column(
        children: [
          Text(
            days,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const Text(
            'días',
            style: TextStyle(fontSize: 11, color: Colors.white70),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniWheelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final colors = [
      DriviProTheme.electricCyan,
      const Color(0xFF1E293B),
      DriviProTheme.brandBlue,
      const Color(0xFF0F172A),
      DriviProTheme.warningAmber,
      const Color(0xFF334155),
    ];
    final sweep = (math.pi * 2) / colors.length;
    for (int i = 0; i < colors.length; i++) {
      canvas.drawArc(
        rect,
        i * sweep,
        sweep,
        true,
        Paint()..color = colors[i],
      );
    }
    canvas.drawCircle(
      size.center(Offset.zero),
      10,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      size.center(Offset.zero),
      6,
      Paint()..color = DriviProTheme.brandBlue,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
