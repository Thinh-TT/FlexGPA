import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:material_ui/material_ui.dart';

/// Typography hierarchy pairing bundled Newsreader (editorial display),
/// Plus Jakarta Sans (UI & Vietnamese body), and JetBrains Mono (deltas & receipts).
abstract final class AppTypography {
  static const String _family = AppConstants.fontFamily;
  static const String _displayFamily = AppConstants.displayFontFamily;
  static const String _monoFamily = AppConstants.monoFontFamily;

  static const TextStyle displayHero = TextStyle(
    fontFamily: _displayFamily,
    fontSize: 50,
    fontWeight: FontWeight.w500,
    height: 52 / 50,
    letterSpacing: -1.25,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle displayHeroMobile = TextStyle(
    fontFamily: _displayFamily,
    fontSize: 40,
    fontWeight: FontWeight.w500,
    height: 44 / 40,
    letterSpacing: -1.0,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle headlineLg = TextStyle(
    fontFamily: _displayFamily,
    fontSize: 30,
    fontWeight: FontWeight.w600,
    height: 36 / 30,
    letterSpacing: -0.6,
  );

  static const TextStyle headlineLgMobile = TextStyle(
    fontFamily: _displayFamily,
    fontSize: 26,
    fontWeight: FontWeight.w600,
    height: 32 / 26,
    letterSpacing: -0.45,
  );

  static const TextStyle headlineMd = TextStyle(
    fontFamily: _displayFamily,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 28 / 22,
    letterSpacing: -0.3,
  );

  static const TextStyle headlineSm = TextStyle(
    fontFamily: _displayFamily,
    fontSize: 19,
    fontWeight: FontWeight.w600,
    height: 24 / 19,
    letterSpacing: -0.2,
  );

  static const TextStyle titleMd = TextStyle(
    fontFamily: _family,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 22 / 16,
  );

  static const TextStyle bodyLg = TextStyle(
    fontFamily: _family,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 23 / 15,
  );

  static const TextStyle bodyMd = TextStyle(
    fontFamily: _family,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
  );

  static const TextStyle bodySm = TextStyle(
    fontFamily: _family,
    fontSize: 12.5,
    fontWeight: FontWeight.w400,
    height: 17 / 12.5,
  );

  static const TextStyle labelLg = TextStyle(
    fontFamily: _family,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 16 / 13,
    letterSpacing: 0.35,
  );

  static const TextStyle labelMd = TextStyle(
    fontFamily: _family,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: 14 / 11,
    letterSpacing: 0.6,
  );

  static const TextStyle statNumeric = TextStyle(
    fontFamily: _displayFamily,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 32 / 28,
    letterSpacing: -0.5,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle mono = TextStyle(
    fontFamily: _monoFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 18 / 12,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle monoBold = TextStyle(
    fontFamily: _monoFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 18 / 12,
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
        fontSize: 10.5,
        height: 13 / 10.5,
        color: onSurfaceVariant,
      ),
    );
  }
}
