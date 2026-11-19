import 'dart:ui';

import 'package:flexgpa/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Semantic design tokens beyond Material [ColorScheme].
@immutable
class FlexThemeExtension extends ThemeExtension<FlexThemeExtension> {
  const FlexThemeExtension({
    required this.cardSurface,
    required this.cardBorder,
    required this.subtleSurface,
    required this.glassBlur,
    required this.neonGlowColor,
    required this.heroGradient,
    required this.ctaGradient,
    required this.gradeSafeColor,
    required this.gradeWarningColor,
    required this.gradeDangerColor,
    required this.gradeSafeBg,
    required this.gradeWarningBg,
    required this.gradeDangerBg,
    required this.hotBadgeGradient,
    required this.navBarBackground,
    required this.cardShadowColor,
  });

  final Color cardSurface;
  final Color cardBorder;
  final Color subtleSurface;
  final double glassBlur;
  final Color neonGlowColor;
  final LinearGradient heroGradient;
  final LinearGradient ctaGradient;
  final Color gradeSafeColor;
  final Color gradeWarningColor;
  final Color gradeDangerColor;
  final Color gradeSafeBg;
  final Color gradeWarningBg;
  final Color gradeDangerBg;
  final LinearGradient hotBadgeGradient;
  final Color navBarBackground;
  final Color cardShadowColor;

  static const FlexThemeExtension light = FlexThemeExtension(
    cardSurface: AppColors.lightCard,
    cardBorder: AppColors.lightBorder,
    subtleSurface: AppColors.lightSubtleSurface,
    glassBlur: 0.0,
    neonGlowColor: Color(0x1F6366F1),
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFEEF2FF), Color(0xFFFFFFFF), Color(0xFFECFDF5)],
    ),
    ctaGradient: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [
        AppColors.lightPrimary,
        AppColors.lightPrimaryAccent,
        AppColors.lightSecondary,
      ],
    ),
    gradeSafeColor: AppColors.lightGradeSafeText,
    gradeWarningColor: AppColors.lightGradeWarningText,
    gradeDangerColor: AppColors.lightGradeDangerText,
    gradeSafeBg: AppColors.lightGradeSafeBg,
    gradeWarningBg: AppColors.lightGradeWarningBg,
    gradeDangerBg: AppColors.lightGradeDangerBg,
    hotBadgeGradient: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [AppColors.lightTertiaryAccent, AppColors.lightErrorAccent],
    ),
    navBarBackground: Color(0xF5FFFFFF),
    cardShadowColor: Color(0x120F172A),
  );

  static const FlexThemeExtension dark = FlexThemeExtension(
    cardSurface: AppColors.darkSurfaceLow,
    cardBorder: Color(0x33958EA0),
    subtleSurface: AppColors.darkSurfaceContainer,
    glassBlur: 16.0,
    neonGlowColor: Color(0x598B5CF6),
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF222A3D), Color(0xFF171F33), Color(0xFF131B2E)],
    ),
    ctaGradient: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [AppColors.darkPrimaryAccent, AppColors.darkAccentMagenta],
    ),
    gradeSafeColor: AppColors.darkGradeSafeText,
    gradeWarningColor: AppColors.darkGradeWarningText,
    gradeDangerColor: AppColors.darkGradeDangerText,
    gradeSafeBg: AppColors.darkGradeSafeBg,
    gradeWarningBg: AppColors.darkGradeWarningBg,
    gradeDangerBg: AppColors.darkGradeDangerBg,
    hotBadgeGradient: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [AppColors.lightTertiaryAccent, AppColors.darkAccentMagenta],
    ),
    navBarBackground: Color(0xEA060E20),
    cardShadowColor: Color(0x80000000),
  );

  @override
  FlexThemeExtension copyWith({
    Color? cardSurface,
    Color? cardBorder,
    Color? subtleSurface,
    double? glassBlur,
    Color? neonGlowColor,
    LinearGradient? heroGradient,
    LinearGradient? ctaGradient,
    Color? gradeSafeColor,
    Color? gradeWarningColor,
    Color? gradeDangerColor,
    Color? gradeSafeBg,
    Color? gradeWarningBg,
    Color? gradeDangerBg,
    LinearGradient? hotBadgeGradient,
    Color? navBarBackground,
    Color? cardShadowColor,
  }) {
    return FlexThemeExtension(
      cardSurface: cardSurface ?? this.cardSurface,
      cardBorder: cardBorder ?? this.cardBorder,
      subtleSurface: subtleSurface ?? this.subtleSurface,
      glassBlur: glassBlur ?? this.glassBlur,
      neonGlowColor: neonGlowColor ?? this.neonGlowColor,
      heroGradient: heroGradient ?? this.heroGradient,
      ctaGradient: ctaGradient ?? this.ctaGradient,
      gradeSafeColor: gradeSafeColor ?? this.gradeSafeColor,
      gradeWarningColor: gradeWarningColor ?? this.gradeWarningColor,
      gradeDangerColor: gradeDangerColor ?? this.gradeDangerColor,
      gradeSafeBg: gradeSafeBg ?? this.gradeSafeBg,
      gradeWarningBg: gradeWarningBg ?? this.gradeWarningBg,
      gradeDangerBg: gradeDangerBg ?? this.gradeDangerBg,
      hotBadgeGradient: hotBadgeGradient ?? this.hotBadgeGradient,
      navBarBackground: navBarBackground ?? this.navBarBackground,
      cardShadowColor: cardShadowColor ?? this.cardShadowColor,
    );
  }

  @override
  FlexThemeExtension lerp(
    covariant ThemeExtension<FlexThemeExtension>? other,
    double t,
  ) {
    if (other is! FlexThemeExtension) {
      return this;
    }
    return FlexThemeExtension(
      cardSurface: Color.lerp(cardSurface, other.cardSurface, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
      glassBlur: lerpDouble(glassBlur, other.glassBlur, t) ?? glassBlur,
      neonGlowColor: Color.lerp(neonGlowColor, other.neonGlowColor, t)!,
      heroGradient: LinearGradient.lerp(heroGradient, other.heroGradient, t)!,
      ctaGradient: LinearGradient.lerp(ctaGradient, other.ctaGradient, t)!,
      gradeSafeColor: Color.lerp(gradeSafeColor, other.gradeSafeColor, t)!,
      gradeWarningColor: Color.lerp(
        gradeWarningColor,
        other.gradeWarningColor,
        t,
      )!,
      gradeDangerColor: Color.lerp(
        gradeDangerColor,
        other.gradeDangerColor,
        t,
      )!,
      gradeSafeBg: Color.lerp(gradeSafeBg, other.gradeSafeBg, t)!,
      gradeWarningBg: Color.lerp(gradeWarningBg, other.gradeWarningBg, t)!,
      gradeDangerBg: Color.lerp(gradeDangerBg, other.gradeDangerBg, t)!,
      hotBadgeGradient: LinearGradient.lerp(
        hotBadgeGradient,
        other.hotBadgeGradient,
        t,
      )!,
      navBarBackground: Color.lerp(
        navBarBackground,
        other.navBarBackground,
        t,
      )!,
      cardShadowColor: Color.lerp(cardShadowColor, other.cardShadowColor, t)!,
    );
  }
}

/// Convenient BuildContext accessor for [FlexThemeExtension].
extension FlexThemeBuildContext on BuildContext {
  FlexThemeExtension get flexTheme {
    final ThemeData theme = Theme.of(this);
    return theme.extension<FlexThemeExtension>() ??
        (theme.brightness == Brightness.dark
            ? FlexThemeExtension.dark
            : FlexThemeExtension.light);
  }
}
