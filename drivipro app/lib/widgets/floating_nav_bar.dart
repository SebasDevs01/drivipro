import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Barra inferior flotante fiel a las capturas de referencia:
/// Cápsula blanca con 4 pestañas (Inicio, Mapa, Estadísticas, Premios)
/// y botón circular separado "+" que alterna a "X" cuando el menú Más está abierto.
class FloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isMoreOpen;
  final VoidCallback onToggleMore;
  final bool showRewardsDot;

  const FloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.isMoreOpen,
    required this.onToggleMore,
    this.showRewardsDot = true,
  });

  static const _items = [
    (icon: Icons.smart_toy_rounded, label: 'Inicio'),
    (icon: Icons.location_on_rounded, label: 'Mapa'),
    (icon: Icons.bar_chart_rounded, label: 'Estadísticas'),
    (icon: Icons.card_giftcard_rounded, label: 'Premios'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: Row(
          children: [
            // Cápsula blanca de 4 pestañas
            Expanded(
              child: Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: DriviProTheme.lightSurface.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: DriviProTheme.lightBorder),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withValues(alpha: 0.10),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  children: List.generate(_items.length, (index) {
                    final item = _items[index];
                    final isSelected = !isMoreOpen && index == currentIndex;

                    return Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: () => onTap(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? DriviProTheme.cyanSoftBg
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Icon(
                                    item.icon,
                                    size: 24,
                                    color: isSelected
                                        ? DriviProTheme.brandBlue
                                        : const Color(0xFF94A3B8),
                                  ),
                                  if (index == 3 && showRewardsDot)
                                    Positioned(
                                      top: -2,
                                      right: -5,
                                      child: Container(
                                        width: 9,
                                        height: 9,
                                        decoration: BoxDecoration(
                                          color: DriviProTheme.electricCyan,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.label,
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? DriviProTheme.brandBlue
                                      : const Color(0xFF94A3B8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Botón circular "+" / "X" separado a la derecha
            GestureDetector(
              onTap: onToggleMore,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: DriviProTheme.brandGradient,
                  boxShadow: [
                    BoxShadow(
                      color: DriviProTheme.brandBlue.withValues(alpha: 0.34),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Icon(
                    isMoreOpen ? Icons.close_rounded : Icons.add_rounded,
                    key: ValueKey(isMoreOpen),
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
