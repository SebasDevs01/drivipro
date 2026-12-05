import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Capa visual estacional (guirnalda superior con luces y nieve cayendo suavemente).
/// Se desactiva por completo cuando [enabled] es false.
class SeasonalDecorationOverlay extends StatefulWidget {
  final bool enabled;

  const SeasonalDecorationOverlay({super.key, required this.enabled});

  @override
  State<SeasonalDecorationOverlay> createState() =>
      _SeasonalDecorationOverlayState();
}

class _SeasonalDecorationOverlayState extends State<SeasonalDecorationOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Snowflake> _flakes;

  @override
  void initState() {
    super.initState();
    final rng = math.Random(42);
    _flakes = List.generate(
      20,
      (_) => _Snowflake(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        radius: 1.8 + rng.nextDouble() * 2.4,
        speed: 0.14 + rng.nextDouble() * 0.22,
        drift: (rng.nextDouble() - 0.5) * 0.04,
      ),
    );
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
    if (widget.enabled) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant SeasonalDecorationOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.enabled && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return const SizedBox.shrink();

    return IgnorePointer(
      child: Stack(
        children: [
          // Nieve cayendo sutilmente
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (_, __) => CustomPaint(
                painter: _SnowPainter(
                  flakes: _flakes,
                  progress: _controller.value,
                ),
              ),
            ),
          ),
          // Guirnalda superior con luces en la parte más alta
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 44,
            child: CustomPaint(
              painter: _GarlandPainter(),
            ),
          ),
        ],
      ),
    );
  }
}

class _Snowflake {
  final double x;
  final double y;
  final double radius;
  final double speed;
  final double drift;

  const _Snowflake({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.drift,
  });
}

class _SnowPainter extends CustomPainter {
  final List<_Snowflake> flakes;
  final double progress;

  _SnowPainter({required this.flakes, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = DriviProTheme.brandBlue.withValues(alpha: 0.16)
      ..style = PaintingStyle.fill;

    for (final f in flakes) {
      final dy = ((f.y + progress * f.speed * 4) % 1.0) * size.height;
      final dx =
          ((f.x + math.sin(progress * math.pi * 2 + f.y * 6) * f.drift) % 1.0) *
              size.width;
      canvas.drawCircle(Offset(dx, dy), f.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SnowPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _GarlandPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pinePaint = Paint()
      ..color = const Color(0xFF15803D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    final twigPaint = Paint()
      ..color = const Color(0xFF166534)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    final bulbColors = [
      DriviProTheme.electricCyan,
      DriviProTheme.warningAmber,
      DriviProTheme.alertRed,
      DriviProTheme.profitGreen,
    ];

    const segments = 3;
    final segWidth = size.width / segments;

    for (int s = 0; s < segments; s++) {
      final startX = s * segWidth;
      final endX = startX + segWidth;
      final midX = (startX + endX) / 2;

      final path = Path()
        ..moveTo(startX, 2)
        ..quadraticBezierTo(midX, 34, endX, 2);
      canvas.drawPath(path, pinePaint);

      for (int i = 1; i <= 9; i++) {
        final t = i / 10.0;
        final x = startX + segWidth * t;
        final curveY = 2 + 4 * 16 * t * (1 - t); // parábola suave
        canvas.drawLine(
          Offset(x, curveY),
          Offset(x - 4, curveY + 8),
          twigPaint,
        );
        canvas.drawLine(
          Offset(x, curveY),
          Offset(x + 4, curveY + 7),
          twigPaint,
        );

        if (i % 2 == 0) {
          final color = bulbColors[(s + i) % bulbColors.length];
          canvas.drawCircle(
            Offset(x, curveY + 8),
            4.2,
            Paint()..color = color.withValues(alpha: 0.25),
          );
          canvas.drawCircle(
            Offset(x, curveY + 8),
            2.6,
            Paint()..color = color,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Borde superior sutil de nieve para las tarjetas de apps cuando [enabled] es true.
class CardSnowHeader extends StatelessWidget {
  final bool enabled;

  const CardSnowHeader({super.key, required this.enabled});

  @override
  Widget build(BuildContext context) {
    if (!enabled) return const SizedBox.shrink();
    return SizedBox(
      height: 8,
      width: double.infinity,
      child: CustomPaint(painter: _SnowEdgePainter()),
    );
  }
}

class _SnowEdgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFEAF3FC);
    final path = Path()..moveTo(0, 0)..lineTo(size.width, 0)..lineTo(size.width, 4);
    const bumps = 6;
    final step = size.width / bumps;
    for (int i = bumps - 1; i >= 0; i--) {
      final x1 = i * step + step * 0.5;
      final x2 = i * step;
      path.quadraticBezierTo(x1, 8, x2, 4);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Pequeño gorro festivo para colocar sobre el botón del cohete cuando está activo.
class SantaHatAccent extends StatelessWidget {
  final bool enabled;

  const SantaHatAccent({super.key, required this.enabled});

  @override
  Widget build(BuildContext context) {
    if (!enabled) return const SizedBox.shrink();
    return SizedBox(
      width: 24,
      height: 18,
      child: CustomPaint(painter: _SantaHatPainter()),
    );
  }
}

class _SantaHatPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final red = Paint()..color = DriviProTheme.alertRed;
    final white = Paint()..color = Colors.white;

    final hat = Path()
      ..moveTo(2, size.height - 4)
      ..quadraticBezierTo(size.width * 0.45, 0, size.width - 2, 4)
      ..lineTo(size.width - 6, size.height - 4)
      ..close();
    canvas.drawPath(hat, red);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(1, size.height - 6, size.width - 6, 4.5),
        const Radius.circular(3),
      ),
      white,
    );
    canvas.drawCircle(Offset(size.width - 2, 5), 3, white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
