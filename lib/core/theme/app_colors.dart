import 'package:material_ui/material_ui.dart';

/// Color tokens for Editorial Paper & Campus Notebook (Light default & Dark).
abstract final class AppColors {
  // ---------------------------------------------------------------------------
  // Light Mode (Default): Warm Parchment & Academic Ink
  // ---------------------------------------------------------------------------
  static const Color lightBackground = Color(0xFFF6F3EC);
  static const Color lightSurface = Color(0xFFF6F3EC);
  static const Color lightCard = Color(0xFFFFFDF9);
  static const Color lightSubtleSurface = Color(0xFFEDE9DF);
  static const Color lightBorder = Color(0xFFE2DBD0);
  static const Color lightBorderStrong = Color(0xFFCFC6B8);

  // Academic Ink Navy
  static const Color lightPrimary = Color(0xFF1E3A5F);
  static const Color lightOnPrimary = Color(0xFFF7F9FC);
  static const Color lightPrimaryAccent = Color(0xFF284D7D);
  static const Color lightPrimaryContainer = Color(0xFFE6EDF5);
  static const Color lightOnPrimaryContainer = Color(0xFF152944);

  // Academic Sage Forest
  static const Color lightSecondary = Color(0xFF2B6B4F);
  static const Color lightOnSecondary = Color(0xFFF4FAF7);
  static const Color lightSecondaryAccent = Color(0xFF368261);
  static const Color lightSecondaryContainer = Color(0xFFE6F3EC);
  static const Color lightOnSecondaryContainer = Color(0xFF184531);

  // Editorial Terracotta (Action CTA / highlights)
  static const Color lightTertiary = Color(0xFFC84B31);
  static const Color lightOnTertiary = Color(0xFFFFF6F3);
  static const Color lightTertiaryAccent = Color(0xFFD85B40);
  static const Color lightTertiaryContainer = Color(0xFFFBEAE5);
  static const Color lightOnTertiaryContainer = Color(0xFF7D2A18);

  // Crimson Error
  static const Color lightError = Color(0xFFB42318);
  static const Color lightErrorAccent = Color(0xFFD92D20);
  static const Color lightErrorContainer = Color(0xFFFDECEB);
  static const Color lightOnErrorContainer = Color(0xFF7A150E);

  // Ink & Warm Paper Neutrals
  static const Color lightOnSurface = Color(0xFF1C1A17);
  static const Color lightOnSurfaceVariant = Color(0xFF5C574F);
  static const Color lightOutline = Color(0xFF8A8277);
  static const Color lightOutlineVariant = Color(0xFFE2DBD0);

  // Semantic Grade Tones (pre-blended solid paper tints, WCAG AA >= 4.5:1)
  static const Color lightGradeSafeText = Color(0xFF2B6B4F);
  static const Color lightGradeSafeBg = Color(0xFFE6F3EC);
  static const Color lightGradeWarningText = Color(0xFFA9650D);
  static const Color lightGradeWarningBg = Color(0xFFFBF1DE);
  static const Color lightGradeDangerText = Color(0xFFB42318);
  static const Color lightGradeDangerBg = Color(0xFFFDECEB);

  // ---------------------------------------------------------------------------
  // Dark Mode: Warm Charcoal Paper (1-Tap Toggle)
  // ---------------------------------------------------------------------------
  static const Color darkBackground = Color(0xFF141311);
  static const Color darkSurface = Color(0xFF141311);
  static const Color darkSurfaceLowest = Color(0xFF0E0D0B);
  static const Color darkSurfaceLow = Color(0xFF1E1C19);
  static const Color darkSurfaceContainer = Color(0xFF282521);
  static const Color darkSurfaceHigh = Color(0xFF302C27);
  static const Color darkSurfaceHighest = Color(0xFF3B3630);
  static const Color darkSurfaceBright = Color(0xFF454038);

  static const Color darkOnSurface = Color(0xFFF3EEE5);
  static const Color darkOnSurfaceVariant = Color(0xFFB3ABA0);
  static const Color darkOutline = Color(0xFF847C71);
  static const Color darkOutlineVariant = Color(0xFF36322C);
  static const Color darkBorderStrong = Color(0xFF4A443C);

  // Soft Ink Blue
  static const Color darkPrimary = Color(0xFF8AB4E8);
  static const Color darkOnPrimary = Color(0xFF10233C);
  static const Color darkPrimaryAccent = Color(0xFF73A3DF);
  static const Color darkPrimaryContainer = Color(0xFF1D3049);
  static const Color darkOnPrimaryContainer = Color(0xFFD5E6FA);

  // Luminous Sage
  static const Color darkSecondary = Color(0xFF5CC492);
  static const Color darkOnSecondary = Color(0xFF0B291B);
  static const Color darkSecondaryAccent = Color(0xFF47B37F);
  static const Color darkSecondaryContainer = Color(0xFF172E23);
  static const Color darkOnSecondaryContainer = Color(0xFFC5F0DA);

  // Warm Terracotta
  static const Color darkTertiary = Color(0xFFE87A5D);
  static const Color darkOnTertiary = Color(0xFF2A110A);
  static const Color darkTertiaryAccent = Color(0xFFF08D72);
  static const Color darkTertiaryContainer = Color(0xFF3B2018);
  static const Color darkOnTertiaryContainer = Color(0xFFFFD6CA);

  static const Color darkError = Color(0xFFF27B72);
  static const Color darkOnError = Color(0xFF3D0C08);
  static const Color darkErrorContainer = Color(0xFF381B19);
  static const Color darkOnErrorContainer = Color(0xFFFFDAD6);

  // Semantic Grade Tones (Dark)
  static const Color darkGradeSafeText = Color(0xFF5CC492);
  static const Color darkGradeSafeBg = Color(0xFF172E23);
  static const Color darkGradeWarningText = Color(0xFFEAB553);
  static const Color darkGradeWarningBg = Color(0xFF332712);
  static const Color darkGradeDangerText = Color(0xFFF27B72);
  static const Color darkGradeDangerBg = Color(0xFF381B19);
}
