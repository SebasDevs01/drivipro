import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/drivipro_ui_components.dart';

/// Pestaña 1 (Mapa y Zonas) — Estructura visual de la Fase 2A.
/// Muestra la distribución exacta de controles flotantes sobre un lienzo provisional
/// hasta la integración del mapa real y motor de zonas en Fase 2E.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  bool _creatingZone = false;
  bool _showFiltersMenu = false;
  double _zoneRadius = 0.25;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Lienzo provisional tipo mapa claro
        Positioned.fill(
          child: Container(
            color: const Color(0xFFEAF3EC),
            child: CustomPaint(painter: _MapPlaceholderPainter()),
          ),
        ),

        // Círculo visual provisional al simular modo "Crear nueva zona"
        if (_creatingZone)
          Center(
            child: Container(
              width: 120 + (_zoneRadius * 160),
              height: 120 + (_zoneRadius * 160),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: DriviProTheme.electricCyan.withValues(alpha: 0.16),
                border: Border.all(
                  color: DriviProTheme.brandBlue,
                  width: 2,
                ),
              ),
            ),
          ),

        // Barra superior flotante ("Navegar / Crear nueva zona" + contador + filtros)
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DriviProCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        borderRadius: 16,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _creatingZone ? 'Crear nueva zona' : 'Navegar',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: DriviProTheme.lightTextPrimary,
                                ),
                              ),
                            ),
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  color: DriviProTheme.brandBlue,
                                  size: 22,
                                ),
                                Positioned(
                                  top: -5,
                                  right: -6,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 1,
                                    ),
                                    decoration: const BoxDecoration(
                                      color: DriviProTheme.brandBlue,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Text(
                                      '0',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    DriviProCard(
                      padding: const EdgeInsets.all(12),
                      borderRadius: 16,
                      onTap: () =>
                          setState(() => _showFiltersMenu = !_showFiltersMenu),
                      child: const Icon(
                        Icons.tune_rounded,
                        color: DriviProTheme.brandBlue,
                        size: 22,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const DriviProProvisionalBanner(
                  title: 'Mapa y Zonas Bloqueadas',
                  description:
                      'Estructura visual lista. La integración con el mapa real y guardado de zonas se implementará en la Fase 2E.',
                ),
              ],
            ),
          ),
        ),

        // Menú desplegable de filtros (5 opciones de la captura)
        if (_showFiltersMenu)
          Positioned(
            top: 96,
            right: 16,
            width: 230,
            child: DriviProCard(
              padding: const EdgeInsets.symmetric(vertical: 6),
              borderRadius: 18,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _FilterOption(
                    icon: Icons.play_circle_filled_rounded,
                    label: 'Ver tutorial de zonas',
                    highlight: true,
                    onTap: () => _showProvisionalInfo('Tutorial de zonas'),
                  ),
                  _FilterOption(
                    icon: Icons.visibility_outlined,
                    label: 'Ver zonas',
                    onTap: () => _showProvisionalInfo('Ver zonas'),
                  ),
                  _FilterOption(
                    icon: Icons.delete_outline_rounded,
                    label: 'Eliminar zonas',
                    onTap: () => _showProvisionalInfo('Eliminar zonas'),
                  ),
                  _FilterOption(
                    icon: Icons.add_location_alt_outlined,
                    label: 'Poner markers',
                    onTap: () => _showProvisionalInfo('Poner markers'),
                  ),
                  _FilterOption(
                    icon: Icons.location_off_outlined,
                    label: 'Quitar marker',
                    onTap: () => _showProvisionalInfo('Quitar marker'),
                  ),
                ],
              ),
            ),
          ),

        // Menú lateral derecho flotante: Navegar / Crear / Eliminar
        Positioned(
          right: 16,
          top: MediaQuery.of(context).size.height * 0.34,
          child: DriviProCard(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            borderRadius: 22,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SideMapAction(
                  icon: Icons.near_me_outlined,
                  label: 'Navegar',
                  active: !_creatingZone,
                  onTap: () => setState(() => _creatingZone = false),
                ),
                const SizedBox(height: 14),
                _SideMapAction(
                  icon: Icons.add_circle_outline_rounded,
                  label: 'Crear',
                  active: _creatingZone,
                  onTap: () => setState(() => _creatingZone = true),
                ),
                const SizedBox(height: 14),
                _SideMapAction(
                  icon: Icons.delete_outline_rounded,
                  label: 'Eliminar',
                  active: false,
                  onTap: () => _showProvisionalInfo('Eliminar zona'),
                ),
              ],
            ),
          ),
        ),

        // Sheet inferior al previsualizar "Crear nueva zona"
        if (_creatingZone)
          Positioned(
            left: 0,
            right: 0,
            bottom: 92,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              decoration: BoxDecoration(
                color: DriviProTheme.lightSurface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: DriviProTheme.lightBorder),
                boxShadow: DriviProTheme.softCardShadow,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => setState(() => _creatingZone = false),
                        icon: const Icon(Icons.close_rounded),
                      ),
                      const Expanded(
                        child: Text(
                          'Crear nueva zona',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: DriviProTheme.lightTextPrimary,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() => _creatingZone = false);
                          _showProvisionalInfo('Guardar zona');
                        },
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: DriviProTheme.brandGradient,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _zoneRadius,
                    onChanged: (v) => setState(() => _zoneRadius = v),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  void _showProvisionalInfo(String action) {
    setState(() => _showFiltersMenu = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$action estará disponible al conectar el mapa en Fase 2E.'),
      ),
    );
  }
}

class _SideMapAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SideMapAction({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        active ? DriviProTheme.brandBlue : DriviProTheme.lightTextSecondary;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool highlight;
  final VoidCallback onTap;

  const _FilterOption({
    required this.icon,
    required this.label,
    this.highlight = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(
        icon,
        color: highlight
            ? DriviProTheme.brandBlue
            : DriviProTheme.lightTextSecondary,
        size: 20,
      ),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: highlight ? FontWeight.w700 : FontWeight.w600,
          color: highlight
              ? DriviProTheme.brandBlue
              : DriviProTheme.lightTextPrimary,
        ),
      ),
      onTap: onTap,
    );
  }
}

class _MapPlaceholderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;

    final majorRoad = Paint()
      ..color = const Color(0xFFC9D9E8)
      ..strokeWidth = 9
      ..style = PaintingStyle.stroke;

    for (double y = 80; y < size.height; y += 110) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y + 26), roadPaint);
    }
    for (double x = 50; x < size.width; x += 95) {
      canvas.drawLine(Offset(x, 0), Offset(x - 24, size.height), roadPaint);
    }
    canvas.drawLine(
      Offset(0, size.height * 0.62),
      Offset(size.width, size.height * 0.56),
      majorRoad,
    );

    // Indicador de ubicación actual simulado
    final center = Offset(size.width * 0.52, size.height * 0.54);
    canvas.drawCircle(
      center,
      14,
      Paint()..color = DriviProTheme.brandBlue.withValues(alpha: 0.18),
    );
    canvas.drawCircle(center, 7, Paint()..color = Colors.white);
    canvas.drawCircle(center, 5, Paint()..color = DriviProTheme.brandBlue);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
