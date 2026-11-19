import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:material_ui/material_ui.dart';

/// Typography hierarchy using bundled offline Plus Jakarta Sans font weights.
abstract final class AppTypography {
  static const String _family = AppConstants.fontFamily;

  static const TextStyle displayHero = TextStyle(
    fontFamily: _family,
    fontSize: 48,
    fontWeight: FontWeight.w800,
    height: 54 / 48,
    letterSpacing: -1.44,
  );

  static const TextStyle displayHeroMobile = TextStyle(
    fontFamily: _family,
    fontSize: 36,
    fontWeight: FontWeight.w800,
    height: 42 / 36,
    letterSpacing: -1.08,
  );

  static const TextStyle headlineLg = TextStyle(
    fontFamily: _family,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 38 / 32,
    letterSpacing: -0.64,
  );

  static const TextStyle headlineLgMobile = TextStyle(
    fontFamily: _family,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    height: 32 / 26,
    letterSpacing: -0.52,
  );

  static const TextStyle headlineMd = TextStyle(
    fontFamily: _family,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 28 / 22,
    letterSpacing: -0.33,
  );

  static const TextStyle headlineSm = TextStyle(
    fontFamily: _family,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 24 / 18,
  );

  static const TextStyle titleMd = TextStyle(
    fontFamily: _family,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 22 / 16,
  );

  static const TextStyle bodyLg = TextStyle(
    fontFamily: _family,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
  );

  static const TextStyle bodyMd = TextStyle(
    fontFamily: _family,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
  );

  static const TextStyle bodySm = TextStyle(
    fontFamily: _family,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
  );

  static const TextStyle labelLg = TextStyle(
    fontFamily: _family,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 16 / 13,
    letterSpacing: 0.52,
  );

  static const TextStyle labelMd = TextStyle(
    fontFamily: _family,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: 14 / 11,
    letterSpacing: 0.66,
  );

  static const TextStyle statNumeric = TextStyle(
    fontFamily: _family,
    fontSize: 28,
    fontWeight: FontWeight.w800,
    height: 32 / 28,
    letterSpacing: -0.56,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static TextTheme buildTextTheme({
    required Color onSurface,
    required Color onSurfaceVariant,
  }) {
    return TextTheme(
      displayLarge: displayHero.copyWith(color: onSurface),
      displayMedium: displayHeroMobile.copyWith(color: onSurface),
      displaySmall: headlineLg.copyWith(color: onSurface),
      headlineLarge: headlineLgMobile.copyWith(color: onSurface),
      headlineMedium: headlineMd.copyWith(color: onSurface),
      headlineSmall: headlineSm.copyWith(color: onSurface),
      titleLarge: headlineSm.copyWith(color: onSurface),
      titleMedium: titleMd.copyWith(color: onSurface),
      titleSmall: labelLg.copyWith(color: onSurface),
      bodyLarge: bodyLg.copyWith(color: onSurface),
      bodyMedium: bodyMd.copyWith(color: onSurface),
      bodySmall: bodySm.copyWith(color: onSurfaceVariant),
      labelLarge: labelLg.copyWith(color: onSurface),
      labelMedium: labelMd.copyWith(color: onSurfaceVariant),
      labelSmall: labelMd.copyWith(
        fontSize: 10,
        height: 12 / 10,
        color: onSurfaceVariant,
      ),
    );
  }
}
