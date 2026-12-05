import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Tarjeta blanca estándar del sistema visual claro de DriviPro.
class DriviProCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? borderColor;
  final Color? backgroundColor;
  final VoidCallback? onTap;

  const DriviProCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.borderRadius = 20,
    this.borderColor,
    this.backgroundColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? DriviProTheme.lightSurface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? DriviProTheme.lightBorder,
        ),
        boxShadow: DriviProTheme.softCardShadow,
      ),
      child: child,
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(borderRadius),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

/// Tarjeta oscura (#0F172A) para módulos y métricas destacadas (Servicios, Ruleta, Planes).
class DriviProDarkCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final VoidCallback? onTap;

  const DriviProDarkCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.borderRadius = 22,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: DriviProTheme.darkFeatureGradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: DriviProTheme.darkFeatureCardBorder),
        boxShadow: [
          BoxShadow(
            color: DriviProTheme.darkFeatureCard.withValues(alpha: 0.20),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );

    if (onTap == null) return box;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(borderRadius),
        onTap: onTap,
        child: box,
      ),
    );
  }
}

/// Botón principal con el gradiente oficial de DriviPro (#00D2FF -> #0066FF).
class DriviProGradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final double height;
  final double borderRadius;

  const DriviProGradientButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.height = 52,
    this.borderRadius = 16,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: onPressed == null ? null : DriviProTheme.brandGradient,
          color: onPressed == null ? DriviProTheme.lightBorder : null,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: onPressed == null
              ? null
              : [
                  BoxShadow(
                    color: DriviProTheme.brandBlue.withValues(alpha: 0.26),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: Colors.white),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Contenedor cuadrado suave para iconos dentro de listas y tarjetas.
class DriviProIconBadge extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color? backgroundColor;
  final double size;

  const DriviProIconBadge({
    super.key,
    required this.icon,
    this.iconColor = DriviProTheme.brandBlue,
    this.backgroundColor,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? DriviProTheme.cyanSoftBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: iconColor, size: size * 0.52),
    );
  }
}

/// Etiqueta sutil para identificar módulos provisionales de la Fase 2A.
class DriviProProvisionalBanner extends StatelessWidget {
  final String title;
  final String description;
  final String phaseTag;

  const DriviProProvisionalBanner({
    super.key,
    required this.title,
    required this.description,
    this.phaseTag = 'Vista previa UI • Fase 2A',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: DriviProTheme.cyanSoftBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: DriviProTheme.electricCyan.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: DriviProTheme.brandBlue,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$title · $phaseTag',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: DriviProTheme.deepCyanText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: DriviProTheme.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Envoltorio con AppBar para abrir pantallas heredadas o provisionales sin alterar su código.
class DriviProSubPageScaffold extends StatelessWidget {
  final String title;
  final Widget child;
  final bool useDarkSurface;

  const DriviProSubPageScaffold({
    super.key,
    required this.title,
    required this.child,
    this.useDarkSurface = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg =
        useDarkSurface ? DriviProTheme.deepAsphalt : DriviProTheme.lightBg;
    final fg = useDarkSurface
        ? DriviProTheme.textPrimary
        : DriviProTheme.lightTextPrimary;

    final scaffold = Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor:
            useDarkSurface ? DriviProTheme.deepAsphalt : DriviProTheme.lightSurface,
        foregroundColor: fg,
        elevation: 0,
        title: Text(
          title,
          style: TextStyle(
            color: fg,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(top: false, child: child),
    );

    if (!useDarkSurface) return scaffold;
    return Theme(data: DriviProTheme.darkTheme, child: scaffold);
  }
}

/// Pantalla provisional reutilizable para secciones del menú "+" aún pendientes de lógica.
class DriviProProvisionalScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String phaseNote;

  const DriviProProvisionalScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.phaseNote,
  });

  @override
  Widget build(BuildContext context) {
    return DriviProSubPageScaffold(
      title: title,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: DriviProCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DriviProIconBadge(
                  icon: icon,
                  size: 64,
                  iconColor: DriviProTheme.brandBlue,
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: DriviProTheme.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: DriviProTheme.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                DriviProProvisionalBanner(
                  title: 'Contenido provisional',
                  description: phaseNote,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
