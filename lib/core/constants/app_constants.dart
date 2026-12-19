/// Application-wide constants for FlexGPA.
abstract final class AppConstants {
  static const String appName = 'FlexGPA';
  static const String appTagline = 'Trợ lý Chiến lược GPA & Xưởng Flex Điểm';
  static const String studioTagline = 'Tính & Flex GPA chuẩn tín chỉ';
  static const String studioBarcodeValue = 'FLEXGPA-4.0';

  /// Bundled offline font family names mapped in pubspec.yaml.
  static const String fontFamily = 'PlusJakartaSans';
  static const String displayFontFamily = 'Newsreader';
  static const String monoFontFamily = 'JetBrainsMono';

  // SharedPreferences keys (aligned with T02 AppSettingsRepository).
  static const String prefThemeMode = 'theme_mode';
  static const String prefActiveScaleId = 'active_scale_id';
  static const String prefRoundComponentToHalf = 'round_component_to_half';
  static const String prefDefaultProcessWeight = 'default_process_weight';
  static const String prefHasCompletedQuickSetup = 'has_completed_quick_setup';
  static const String prefHasCustomizedProfile = 'has_customized_profile';
  static const String prefQuickProfileJson = 'quick_profile_json';

  // Route paths for onboarding & the 4-tab shell.
  static const String routeSplash = '/splash';
  static const String routeWelcome = '/welcome';
  static const String routeSchoolSetup = '/school-setup';
  static const String routeHome = '/home';
  static const String routeCalcRetake = '/calc-retake';
  static const String routeStudio = '/studio';
  static const String routeExams = '/exams';

  // GPA & grading bounds.
  static const double minGpa4 = 0.0;
  static const double maxGpa4 = 4.0;
  static const double minScore10 = 0.0;
  static const double maxScore10 = 10.0;

  // Standard credit-system classification cutoffs (Product Spec §2.3).
  static const double gpaExcellentCutoff = 3.60;
  static const double gpaVeryGoodCutoff = 3.20;
  static const double gpaGoodCutoff = 2.50;
  static const double gpaAverageCutoff = 2.00;
  static const double gpaWeakCutoff = 1.00;

  // Default values for initial QuickProfile preview (university left blank).
  static const int defaultTotalProgramCredits = 135;
  static const int defaultAccumulatedCredits = 85;
  static const double defaultCurrentGpa = 3.15;
  static const int defaultNextTermCredits = 18;
  static const double defaultTargetGpa = 3.25;
  static const String defaultSemesterLabel = 'HK 2026.1';

  // Design system spacing & radius tokens.
  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 16.0;
  static const double spaceLg = 24.0;
  static const double spaceXl = 32.0;

  static const double radiusSm = 8.0;
  static const double radiusDefault = 12.0;
  static const double radiusCard = 18.0;
  static const double radiusLg = 24.0;
  static const double radiusFull = 9999.0;
}
