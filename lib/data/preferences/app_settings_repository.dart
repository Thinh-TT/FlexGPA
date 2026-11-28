import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/theme_provider.dart';
import 'package:flexgpa/data/repositories/grading_scale_repository.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/quick_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted grading configuration stored in [SharedPreferences].
/// Defaults keep [activeScaleId] and [defaultProcessWeight] unset (`null`) and
/// [roundComponentToHalf] `false` so no university is hard-coded on first launch.
class GradingSettings {
  const GradingSettings({
    this.activeScaleId,
    this.roundComponentToHalf = false,
    this.defaultProcessWeight,
    this.hasCompletedQuickSetup = false,
    this.hasCustomizedProfile = false,
  });

  final String? activeScaleId;
  final bool roundComponentToHalf;
  final double? defaultProcessWeight;
  final bool hasCompletedQuickSetup;
  final bool hasCustomizedProfile;

  double? get defaultFinalWeight => defaultProcessWeight == null
      ? null
      : double.parse((1.0 - defaultProcessWeight!).toStringAsFixed(4));

  bool get hasSelectedScale =>
      activeScaleId != null && activeScaleId!.trim().isNotEmpty;

  GradingSettings copyWith({
    String? Function()? activeScaleId,
    bool? roundComponentToHalf,
    double? Function()? defaultProcessWeight,
    bool? hasCompletedQuickSetup,
    bool? hasCustomizedProfile,
  }) {
    return GradingSettings(
      activeScaleId: activeScaleId != null
          ? activeScaleId()
          : this.activeScaleId,
      roundComponentToHalf: roundComponentToHalf ?? this.roundComponentToHalf,
      defaultProcessWeight: defaultProcessWeight != null
          ? defaultProcessWeight()
          : this.defaultProcessWeight,
      hasCompletedQuickSetup:
          hasCompletedQuickSetup ?? this.hasCompletedQuickSetup,
      hasCustomizedProfile: hasCustomizedProfile ?? this.hasCustomizedProfile,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GradingSettings &&
        other.activeScaleId == activeScaleId &&
        other.roundComponentToHalf == roundComponentToHalf &&
        other.defaultProcessWeight == defaultProcessWeight &&
        other.hasCompletedQuickSetup == hasCompletedQuickSetup &&
        other.hasCustomizedProfile == hasCustomizedProfile;
  }

  @override
  int get hashCode => Object.hash(
    activeScaleId,
    roundComponentToHalf,
    defaultProcessWeight,
    hasCompletedQuickSetup,
    hasCustomizedProfile,
  );
}

/// Wrapper around [SharedPreferences] for offline-first app settings and profile.
class AppSettingsRepository {
  const AppSettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  String get themeModeRaw =>
      _prefs.getString(AppConstants.prefThemeMode) ?? 'light';

  Future<void> setThemeModeRaw(String mode) =>
      _prefs.setString(AppConstants.prefThemeMode, mode);

  String? get activeScaleId {
    final String? raw = _prefs.getString(AppConstants.prefActiveScaleId);
    if (raw == null || raw.trim().isEmpty) return null;
    return raw;
  }

  Future<void> setActiveScaleId(String? scaleId) async {
    if (scaleId == null || scaleId.trim().isEmpty) {
      await _prefs.remove(AppConstants.prefActiveScaleId);
      return;
    }
    await _prefs.setString(AppConstants.prefActiveScaleId, scaleId);
  }

  bool get roundComponentToHalf =>
      _prefs.getBool(AppConstants.prefRoundComponentToHalf) ?? false;

  Future<void> setRoundComponentToHalf(bool value) =>
      _prefs.setBool(AppConstants.prefRoundComponentToHalf, value);

  double? get defaultProcessWeight {
    if (!_prefs.containsKey(AppConstants.prefDefaultProcessWeight)) {
      return null;
    }
    return _prefs.getDouble(AppConstants.prefDefaultProcessWeight);
  }

  Future<void> setDefaultProcessWeight(double? weight) async {
    if (weight == null) {
      await _prefs.remove(AppConstants.prefDefaultProcessWeight);
      return;
    }
    await _prefs.setDouble(
      AppConstants.prefDefaultProcessWeight,
      weight.clamp(0.05, 0.95),
    );
  }

  bool get hasCompletedQuickSetup =>
      _prefs.getBool(AppConstants.prefHasCompletedQuickSetup) ?? false;

  Future<void> setHasCompletedQuickSetup(bool value) =>
      _prefs.setBool(AppConstants.prefHasCompletedQuickSetup, value);

  bool get hasCustomizedProfile {
    if (_prefs.containsKey(AppConstants.prefHasCustomizedProfile)) {
      return _prefs.getBool(AppConstants.prefHasCustomizedProfile) ?? false;
    }
    // Upgrade-safe fallback: if a tester already edited core metrics in v1.0/v1.1,
    // infer customized state so we never show the sample badge on real numbers.
    final String? rawJson = _prefs.getString(AppConstants.prefQuickProfileJson);
    if (rawJson == null || rawJson.trim().isEmpty) return false;
    final QuickProfile loaded = QuickProfile.fromJsonString(rawJson);
    const QuickProfile sample = QuickProfile.initial();
    return loaded.totalProgramCredits != sample.totalProgramCredits ||
        loaded.accumulatedCredits != sample.accumulatedCredits ||
        (loaded.currentGpa - sample.currentGpa).abs() > 0.001 ||
        loaded.nextTermCredits != sample.nextTermCredits ||
        (loaded.targetGpa - sample.targetGpa).abs() > 0.001;
  }

  Future<void> setHasCustomizedProfile(bool value) =>
      _prefs.setBool(AppConstants.prefHasCustomizedProfile, value);

  GradingSettings loadGradingSettings() {
    return GradingSettings(
      activeScaleId: activeScaleId,
      roundComponentToHalf: roundComponentToHalf,
      defaultProcessWeight: defaultProcessWeight,
      hasCompletedQuickSetup: hasCompletedQuickSetup,
      hasCustomizedProfile: hasCustomizedProfile,
    );
  }

  QuickProfile loadQuickProfile() {
    return QuickProfile.fromJsonString(
      _prefs.getString(AppConstants.prefQuickProfileJson),
    );
  }

  Future<void> saveQuickProfile(QuickProfile profile) => _prefs.setString(
    AppConstants.prefQuickProfileJson,
    profile.toJsonString(),
  );

  /// Applies a chosen [GradingScale] (preset or custom) and persists its recommended defaults.
  Future<GradingSettings> applyScaleSelection(GradingScale scale) async {
    await setActiveScaleId(scale.id);
    await setRoundComponentToHalf(scale.roundToHalf);
    await setDefaultProcessWeight(scale.defaultProcessWeight);
    await setHasCompletedQuickSetup(true);
    return loadGradingSettings();
  }
}

final appSettingsRepositoryProvider = Provider<AppSettingsRepository>((
  Ref ref,
) {
  return AppSettingsRepository(ref.watch(sharedPreferencesProvider));
});

/// Manages reactive [GradingSettings] backed by [AppSettingsRepository].
class GradingSettingsNotifier extends Notifier<GradingSettings> {
  @override
  GradingSettings build() {
    return ref.watch(appSettingsRepositoryProvider).loadGradingSettings();
  }

  Future<void> selectScale(
    GradingScale scale, {
    bool syncUniversityDisplayName = true,
  }) async {
    final AppSettingsRepository repo = ref.read(appSettingsRepositoryProvider);
    state = await repo.applyScaleSelection(scale);
    if (syncUniversityDisplayName) {
      await ref
          .read(quickProfileProvider.notifier)
          .setUniversityDisplayName(scale.displayUniversityName);
    }
  }

  Future<void> setActiveScaleId(String? scaleId) async {
    final AppSettingsRepository repo = ref.read(appSettingsRepositoryProvider);
    await repo.setActiveScaleId(scaleId);
    state = state.copyWith(activeScaleId: () => scaleId);
  }

  Future<void> setRoundComponentToHalf(bool value) async {
    final AppSettingsRepository repo = ref.read(appSettingsRepositoryProvider);
    await repo.setRoundComponentToHalf(value);
    state = state.copyWith(roundComponentToHalf: value);
  }

  Future<void> setDefaultProcessWeight(double? weight) async {
    final double? normalized = weight?.clamp(0.05, 0.95);
    final AppSettingsRepository repo = ref.read(appSettingsRepositoryProvider);
    await repo.setDefaultProcessWeight(normalized);
    state = state.copyWith(defaultProcessWeight: () => normalized);
  }

  Future<void> markQuickSetupCompleted(bool value) async {
    final AppSettingsRepository repo = ref.read(appSettingsRepositoryProvider);
    await repo.setHasCompletedQuickSetup(value);
    state = state.copyWith(hasCompletedQuickSetup: value);
  }

  Future<void> markProfileCustomized(bool value) async {
    if (state.hasCustomizedProfile == value) return;
    final AppSettingsRepository repo = ref.read(appSettingsRepositoryProvider);
    await repo.setHasCustomizedProfile(value);
    state = state.copyWith(hasCustomizedProfile: value);
  }
}

final gradingSettingsProvider =
    NotifierProvider<GradingSettingsNotifier, GradingSettings>(
      GradingSettingsNotifier.new,
    );

/// Exposes the currently selected grading scale ID (`null` on first launch).
final activeScaleIdProvider = Provider<String?>((Ref ref) {
  return ref.watch(gradingSettingsProvider).activeScaleId;
});

/// Manages reactive [QuickProfile] persisted as JSON in [SharedPreferences].
class QuickProfileNotifier extends Notifier<QuickProfile> {
  @override
  QuickProfile build() {
    return ref.watch(appSettingsRepositoryProvider).loadQuickProfile();
  }

  Future<void> updateProfile(
    QuickProfile profile, {
    bool markCustomized = false,
  }) async {
    state = profile;
    await ref.read(appSettingsRepositoryProvider).saveQuickProfile(profile);
    if (markCustomized) {
      await ref
          .read(gradingSettingsProvider.notifier)
          .markProfileCustomized(true);
    }
  }

  Future<void> updateCoreMetrics({
    int? totalProgramCredits,
    int? accumulatedCredits,
    double? currentGpa,
    int? nextTermCredits,
    double? targetGpa,
  }) async {
    await updateProfile(
      state.copyWith(
        totalProgramCredits: totalProgramCredits,
        accumulatedCredits: accumulatedCredits,
        currentGpa: currentGpa?.clamp(0.0, 4.0),
        nextTermCredits: nextTermCredits?.clamp(1, 40),
        targetGpa: targetGpa?.clamp(0.0, 4.0),
      ),
      markCustomized: true,
    );
  }

  Future<void> setNextTermCredits(int credits) async {
    await updateCoreMetrics(nextTermCredits: credits);
  }

  Future<void> setTargetGpa(double targetGpa) async {
    await updateCoreMetrics(targetGpa: targetGpa);
  }

  Future<void> setUniversityDisplayName(String name) async {
    await updateProfile(state.copyWith(universityDisplayName: name));
  }

  Future<void> setStudioMetadata({
    String? semesterLabel,
    String? universityDisplayName,
    String? facultyName,
    String? maskedStudentId,
  }) async {
    await updateProfile(
      state.copyWith(
        semesterLabel: semesterLabel,
        universityDisplayName: universityDisplayName,
        facultyName: facultyName,
        maskedStudentId: maskedStudentId,
      ),
    );
  }

  Future<void> resetToDefaults() async {
    await updateProfile(const QuickProfile.initial());
  }
}

final quickProfileProvider =
    NotifierProvider<QuickProfileNotifier, QuickProfile>(
      QuickProfileNotifier.new,
    );

/// Streams the user-defined custom scale (Preset 6) from Drift SQLite.
final customGradingScaleProvider = StreamProvider<GradingScale?>((Ref ref) {
  return ref.watch(gradingScaleRepositoryProvider).watchCustomScale();
});

/// Resolves the currently active [GradingScale], or `null` if no university/scale
/// has been selected yet (never falls back silently to HUTECH).
final activeGradingScaleProvider = Provider<GradingScale?>((Ref ref) {
  final GradingSettings settings = ref.watch(gradingSettingsProvider);
  final String? scaleId = settings.activeScaleId;
  if (scaleId == null) return null;

  if (scaleId == PresetGradingScales.customId) {
    final GradingScale? custom = ref.watch(customGradingScaleProvider).value;
    if (custom == null) return null;
    return custom.copyWith(
      roundToHalf: settings.roundComponentToHalf,
      defaultProcessWeight:
          settings.defaultProcessWeight ?? custom.defaultProcessWeight,
    );
  }

  final GradingScale? preset = PresetGradingScales.findPresetById(scaleId);
  if (preset == null) return null;

  return preset.copyWith(
    roundToHalf: settings.roundComponentToHalf,
    defaultProcessWeight:
        settings.defaultProcessWeight ?? preset.defaultProcessWeight,
  );
});
