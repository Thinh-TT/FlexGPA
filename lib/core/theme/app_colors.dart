import 'package:material_ui/material_ui.dart';

/// Color tokens for Fresh Gen-Z Academic (Light) and Cyber Neon Academic (Dark).
abstract final class AppColors {
  // ---------------------------------------------------------------------------
  // Light Mode: Fresh Gen-Z Academic Light
  // ---------------------------------------------------------------------------
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFF8FAFC);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightSubtleSurface = Color(0xFFF1F5F9);
  static const Color lightBorder = Color(0xFFE2E8F0);

  // Indigo #4F46E5 guarantees >= 4.5:1 text contrast on light backgrounds;
  // #6366F1 is used for vibrant fills, gradients, and container accents.
  static const Color lightPrimary = Color(0xFF4F46E5);
  static const Color lightPrimaryAccent = Color(0xFF6366F1);
  static const Color lightPrimaryContainer = Color(0xFFEEF2FF);
  static const Color lightOnPrimaryContainer = Color(0xFF3730A3);

  static const Color lightSecondary = Color(0xFF0D9488);
  static const Color lightSecondaryAccent = Color(0xFF10B981);
  static const Color lightSecondaryContainer = Color(0xFFCCFBF1);
  static const Color lightOnSecondaryContainer = Color(0xFF065F46);

  static const Color lightTertiary = Color(0xFFB45309);
  static const Color lightTertiaryAccent = Color(0xFFF59E0B);
  static const Color lightTertiaryContainer = Color(0xFFFEF3C7);
  static const Color lightOnTertiaryContainer = Color(0xFF78350F);

  static const Color lightError = Color(0xFFE11D48);
  static const Color lightErrorAccent = Color(0xFFF43F5E);
  static const Color lightErrorContainer = Color(0xFFFFE4E6);
  static const Color lightOnErrorContainer = Color(0xFF881337);

  static const Color lightOnSurface = Color(0xFF0F172A);
  static const Color lightOnSurfaceVariant = Color(0xFF64748B);
  static const Color lightOutline = Color(0xFF94A3B8);
  static const Color lightOutlineVariant = Color(0xFFE2E8F0);

  static const Color lightGradeSafeText = Color(0xFF047857);
  static const Color lightGradeSafeBg = Color(0xFFECFDF5);
  static const Color lightGradeWarningText = Color(0xFFB45309);
  static const Color lightGradeWarningBg = Color(0xFFFEF3C7);
  static const Color lightGradeDangerText = Color(0xFFBE123C);
  static const Color lightGradeDangerBg = Color(0xFFFFE4E6);

  // ---------------------------------------------------------------------------
  // Dark Mode: Cyber Neon Academic
  // ---------------------------------------------------------------------------
  static const Color darkBackground = Color(0xFF0B1326);
  static const Color darkSurface = Color(0xFF0B1326);
  static const Color darkSurfaceLowest = Color(0xFF060E20);
  static const Color darkSurfaceLow = Color(0xFF131B2E);
  static const Color darkSurfaceContainer = Color(0xFF171F33);
  static const Color darkSurfaceHigh = Color(0xFF222A3D);
  static const Color darkSurfaceHighest = Color(0xFF2D3449);
  static const Color darkSurfaceBright = Color(0xFF31394D);

  static const Color darkOnSurface = Color(0xFFDAE2FD);
  static const Color darkOnSurfaceVariant = Color(0xFFCBC3D7);
  static const Color darkOutline = Color(0xFF958EA0);
  static const Color darkOutlineVariant = Color(0xFF494454);

  static const Color darkPrimary = Color(0xFFD0BCFF);
  static const Color darkOnPrimary = Color(0xFF3C0091);
  static const Color darkPrimaryAccent = Color(0xFF8B5CF6);
  static const Color darkPrimaryContainer = Color(0xFFA078FF);
  static const Color darkOnPrimaryContainer = Color(0xFF340080);

  static const Color darkSecondary = Color(0xFF4CD7F6);
  static const Color darkOnSecondary = Color(0xFF003640);
  static const Color darkSecondaryAccent = Color(0xFF06B6D4);
  static const Color darkSecondaryContainer = Color(0xFF03B5D3);
  static const Color darkOnSecondaryContainer = Color(0xFF00424E);

  static const Color darkTertiary = Color(0xFFFFB95F);
  static const Color darkOnTertiary = Color(0xFF472A00);
  static const Color darkTertiaryAccent = Color(0xFFF59E0B);
  static const Color darkTertiaryContainer = Color(0xFFCA8100);
  static const Color darkOnTertiaryContainer = Color(0xFF3E2400);

  static const Color darkAccentMagenta = Color(0xFFEC4899);

  static const Color darkError = Color(0xFFFFB4AB);
  static const Color darkOnError = Color(0xFF690005);
  static const Color darkErrorContainer = Color(0xFF93000A);
  static const Color darkOnErrorContainer = Color(0xFFFFDAD6);

  static const Color darkGradeSafeText = Color(0xFF34D399);
  static const Color darkGradeSafeBg = Color(0x2610B981);
  static const Color darkGradeWarningText = Color(0xFFFFB95F);
  static const Color darkGradeWarningBg = Color(0x26F59E0B);
  static const Color darkGradeDangerText = Color(0xFFFFB4AB);
  static const Color darkGradeDangerBg = Color(0x33F43F5E);
}
