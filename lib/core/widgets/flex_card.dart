import 'dart:ui';

import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Rounded 24px surface card adapting cleanly between Light and Cyber Dark modes.
class FlexCard extends StatelessWidget {
  const FlexCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppConstants.spaceMd),
    this.margin,
    this.borderRadius = AppConstants.radiusCard,
    this.gradient,
    this.backgroundColor,
    this.borderColor,
    this.enableBlur = false,
    this.showNeonGlow = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Gradient? gradient;
  final Color? backgroundColor;
  final Color? borderColor;
  final bool enableBlur;
  final bool showNeonGlow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final FlexThemeExtension flex = context.flexTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final BorderRadius radius = BorderRadius.circular(borderRadius);

    final BoxDecoration decoration = BoxDecoration(
      color: gradient == null ? (backgroundColor ?? flex.cardSurface) : null,
      gradient: gradient,
      borderRadius: radius,
      border: Border.all(color: borderColor ?? flex.cardBorder, width: 1),
      boxShadow: [
        BoxShadow(
          color: flex.cardShadowColor,
          blurRadius: isDark ? 20 : 16,
          offset: Offset(0, isDark ? 8 : 6),
        ),
        if (showNeonGlow)
          BoxShadow(color: flex.neonGlowColor, blurRadius: 20, spreadRadius: 0),
      ],
    );

    Widget content = Padding(padding: padding, child: child);

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(onTap: onTap, borderRadius: radius, child: content),
      );
    }

    Widget card = Container(decoration: decoration, child: content);

    if (enableBlur && flex.glassBlur > 0) {
      card = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: flex.glassBlur,
            sigmaY: flex.glassBlur,
          ),
          child: card,
        ),
      );
    }

    if (margin != null) {
      card = Padding(padding: margin!, child: card);
    }

    return card;
  }
}
