import 'package:flexgpa/data/preferences/app_settings_repository.dart';
import 'package:flexgpa/domain/engines/gpa_strategy_engine.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/quick_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Combined reactive state for Tab 1 (Home Quick Strategy).
class HomeStrategyViewState {
  const HomeStrategyViewState({
    required this.profile,
    required this.settings,
    required this.activeScale,
    required this.strategyResult,
  });

  final QuickProfile profile;
  final GradingSettings settings;
  final GradingScale? activeScale;
  final GpaStrategyResult strategyResult;

  bool get hasCustomizedProfile => settings.hasCustomizedProfile;

  double? get effectiveProcessWeight =>
      settings.defaultProcessWeight ?? activeScale?.defaultProcessWeight;

  String? get weightRatioLabel {
    final double? qt = effectiveProcessWeight;
    if (qt == null) return null;
    final int qtPct = (qt * 100).round();
    final int ckPct = 100 - qtPct;
    return '$qtPct/$ckPct';
  }

  /// Friendly standing pill label with distance to the next GPA tier.
  String get standingLabelWithHint {
    final GpaClassification standing = strategyResult.currentClassification;
    final double gpa = profile.currentGpa;
    return switch (standing) {
      GpaClassification.excellent => 'Xuất sắc (Giữ vững phong độ)',
      GpaClassification.veryGood =>
        'Giỏi (Còn ${(3.60 - gpa).clamp(0.01, 4.0).toStringAsFixed(2)} chạm Xuất sắc)',
      GpaClassification.good =>
        'Khá (Còn ${(3.20 - gpa).clamp(0.01, 4.0).toStringAsFixed(2)} chạm Giỏi)',
      GpaClassification.average =>
        'Trung bình (Còn ${(2.50 - gpa).clamp(0.01, 4.0).toStringAsFixed(2)} chạm Khá)',
      GpaClassification.weak => 'Yếu (Nguy cơ cảnh báo • Cần kéo lên ≥ 2.00)',
      GpaClassification.poor => 'Kém (Cần lộ trình cải thiện ngay)',
    };
  }
}

final homeStrategyStateProvider = Provider<HomeStrategyViewState>((Ref ref) {
  final QuickProfile profile = ref.watch(quickProfileProvider);
  final GradingSettings settings = ref.watch(gradingSettingsProvider);
  final GradingScale? activeScale = ref.watch(activeGradingScaleProvider);

  final GpaStrategyResult strategyResult = GpaStrategyEngine.simulate(
    profile: profile,
    scale: activeScale,
  );

  return HomeStrategyViewState(
    profile: profile,
    settings: settings,
    activeScale: activeScale,
    strategyResult: strategyResult,
  );
});
