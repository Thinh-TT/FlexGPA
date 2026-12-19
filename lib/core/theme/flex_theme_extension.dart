import 'dart:ui';

import 'package:flexgpa/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Semantic design tokens beyond Material [ColorScheme] for Editorial Paper.
@immutable
class FlexThemeExtension extends ThemeExtension<FlexThemeExtension> {
  const FlexThemeExtension({
    required this.cardSurface,
    required this.cardBorder,
    required this.borderStrong,
    required this.subtleSurface,
    required this.glassBlur,
    required this.neonGlowColor,
    required this.heroGradient,
    required this.ctaGradient,
    required this.actionColor,
    required this.onActionColor,
    required this.actionContainer,
    required this.gaugeTrack,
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
  final Color borderStrong;
  final Color subtleSurface;
  final double glassBlur;
  final Color neonGlowColor;
  final LinearGradient heroGradient;
  final LinearGradient ctaGradient;
  final Color actionColor;
  final Color onActionColor;
  final Color actionContainer;
  final Color gaugeTrack;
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
    borderStrong: AppColors.lightBorderStrong,
    subtleSurface: AppColors.lightSubtleSurface,
    glassBlur: 0.0,
    neonGlowColor: Colors.transparent,
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFFFDF9), Color(0xFFFAF7F0)],
    ),
    ctaGradient: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [AppColors.lightPrimary, AppColors.lightPrimaryAccent],
    ),
    actionColor: AppColors.lightTertiary,
    onActionColor: AppColors.lightOnTertiary,
    actionContainer: AppColors.lightTertiaryContainer,
    gaugeTrack: Color(0xFFE7E1D6),
    gradeSafeColor: AppColors.lightGradeSafeText,
    gradeWarningColor: AppColors.lightGradeWarningText,
    gradeDangerColor: AppColors.lightGradeDangerText,
    gradeSafeBg: AppColors.lightGradeSafeBg,
    gradeWarningBg: AppColors.lightGradeWarningBg,
    gradeDangerBg: AppColors.lightGradeDangerBg,
    hotBadgeGradient: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [AppColors.lightTertiary, AppColors.lightTertiary],
    ),
    navBarBackground: Color(0xFFFFFDF9),
    cardShadowColor: Color(0x0A1C1A17),
  );

  static const FlexThemeExtension dark = FlexThemeExtension(
    cardSurface: AppColors.darkSurfaceLow,
    cardBorder: AppColors.darkOutlineVariant,
    borderStrong: AppColors.darkBorderStrong,
    subtleSurface: AppColors.darkSurfaceContainer,
    glassBlur: 0.0,
    neonGlowColor: Colors.transparent,
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF1E1C19), Color(0xFF1B1916)],
    ),
    ctaGradient: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [AppColors.darkPrimary, AppColors.darkPrimaryAccent],
    ),
    actionColor: AppColors.darkTertiary,
    onActionColor: AppColors.darkOnTertiary,
    actionContainer: AppColors.darkTertiaryContainer,
    gaugeTrack: Color(0xFF2D2924),
    gradeSafeColor: AppColors.darkGradeSafeText,
    gradeWarningColor: AppColors.darkGradeWarningText,
    gradeDangerColor: AppColors.darkGradeDangerText,
    gradeSafeBg: AppColors.darkGradeSafeBg,
    gradeWarningBg: AppColors.darkGradeWarningBg,
    gradeDangerBg: AppColors.darkGradeDangerBg,
    hotBadgeGradient: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [AppColors.darkTertiary, AppColors.darkTertiary],
    ),
    navBarBackground: Color(0xFF1E1C19),
    cardShadowColor: Color(0x33000000),
  );

  @override
  FlexThemeExtension copyWith({
    Color? cardSurface,
    Color? cardBorder,
    Color? borderStrong,
    Color? subtleSurface,
    double? glassBlur,
    Color? neonGlowColor,
    LinearGradient? heroGradient,
    LinearGradient? ctaGradient,
    Color? actionColor,
    Color? onActionColor,
    Color? actionContainer,
    Color? gaugeTrack,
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
      borderStrong: borderStrong ?? this.borderStrong,
      subtleSurface: subtleSurface ?? this.subtleSurface,
      glassBlur: glassBlur ?? this.glassBlur,
      neonGlowColor: neonGlowColor ?? this.neonGlowColor,
      heroGradient: heroGradient ?? this.heroGradient,
      ctaGradient: ctaGradient ?? this.ctaGradient,
      actionColor: actionColor ?? this.actionColor,
      onActionColor: onActionColor ?? this.onActionColor,
      actionContainer: actionContainer ?? this.actionContainer,
      gaugeTrack: gaugeTrack ?? this.gaugeTrack,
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
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
      glassBlur: lerpDouble(glassBlur, other.glassBlur, t) ?? glassBlur,
      neonGlowColor: Color.lerp(neonGlowColor, other.neonGlowColor, t)!,
      heroGradient: LinearGradient.lerp(heroGradient, other.heroGradient, t)!,
      ctaGradient: LinearGradient.lerp(ctaGradient, other.ctaGradient, t)!,
      actionColor: Color.lerp(actionColor, other.actionColor, t)!,
      onActionColor: Color.lerp(onActionColor, other.onActionColor, t)!,
      actionContainer: Color.lerp(actionContainer, other.actionContainer, t)!,
      gaugeTrack: Color.lerp(gaugeTrack, other.gaugeTrack, t)!,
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
