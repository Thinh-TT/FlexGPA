import 'package:flexgpa/data/preferences/app_settings_repository.dart';
import 'package:flexgpa/domain/engines/gpa_strategy_engine.dart';
import 'package:flexgpa/domain/engines/hot_calc_engine.dart';
import 'package:flexgpa/domain/engines/retake_roi_engine.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/quick_profile.dart';
import 'package:flexgpa/domain/models/retake_course.dart';
import 'package:flexgpa/domain/models/term_course.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_payload.dart';
import 'package:flexgpa/features/home_strategy/domain/studio_handoff_mapper.dart';
import 'package:flexgpa/features/hot_calc_retake/domain/hot_calc_studio_mappers.dart';

/// Fallback and on-demand builder for [StudioPayload] in FlexGPA Studio.
abstract final class StudioAutofillEngine {
  /// Resolves payload when user opens Tab 3 directly without an explicit handoff.
  /// Priority:
  /// (a) Scored current-term courses -> [SemesterResultPayload]
  /// (b) Planned or ranked retake courses -> [RetakeCampaignPayload]
  /// (c) Baseline target strategy -> [TargetStrategyPayload]
  static StudioPayload resolveFallbackPayload({
    required QuickProfile profile,
    required GradingScale? activeScale,
    required List<TermCourse> termCourses,
    required List<RetakeCourse> retakeCourses,
    required GradingSettings settings,
  }) {
    // 1. Check current semester courses
    final SemesterResultPayload? semesterPayload = buildSemesterPayload(
      profile: profile,
      activeScale: activeScale,
      termCourses: termCourses,
      settings: settings,
    );
    if (semesterPayload != null && semesterPayload.termCredits > 0) {
      return semesterPayload;
    }

    // 2. Check retake courses
    final RetakeCampaignPayload? retakePayload = buildRetakePayload(
      profile: profile,
      activeScale: activeScale,
      retakeCourses: retakeCourses,
    );
    if (retakePayload != null && retakePayload.retakeItems.isNotEmpty) {
      return retakePayload;
    }

    // 3. Fallback to Target Strategy
    return buildTargetStrategyPayload(
      profile: profile,
      activeScale: activeScale,
    );
  }

  /// Builds [SemesterResultPayload] if scored courses exist in the current term.
  static SemesterResultPayload? buildSemesterPayload({
    required QuickProfile profile,
    required GradingScale? activeScale,
    required List<TermCourse> termCourses,
    required GradingSettings settings,
  }) {
    if (termCourses.isEmpty || activeScale == null) return null;

    final List<TermCourse> evaluatedCourses = termCourses
        .map(
          (TermCourse c) =>
              c.copyWith(applyHalfRounding: settings.roundComponentToHalf),
        )
        .toList(growable: false);

    final SemesterCalculationResult semesterResult =
        HotCalcEngine.calculateSemester(
      courses: evaluatedCourses,
      scale: activeScale,
      accumulatedCredits: profile.accumulatedCredits,
      currentGpa: profile.currentGpa,
    );

    if (semesterResult.scoredCredits <= 0) return null;

    return HotCalcStudioMappers.toSemesterResultPayload(
      profile: profile,
      semesterResult: semesterResult,
      activeScale: activeScale,
    );
  }

  /// Builds [RetakeCampaignPayload] if retake candidates exist.
  static RetakeCampaignPayload? buildRetakePayload({
    required QuickProfile profile,
    required GradingScale? activeScale,
    required List<RetakeCourse> retakeCourses,
  }) {
    if (retakeCourses.isEmpty) return null;

    final RetakeCampaignSummary summary = RetakeRoiEngine.analyze(
      courses: retakeCourses,
      accumulatedCredits: profile.accumulatedCredits,
      currentGpa: profile.currentGpa,
      scale: activeScale,
    );

    if (summary.rankedCourses.isEmpty) return null;

    return HotCalcStudioMappers.toRetakeCampaignPayload(
      profile: profile,
      summary: summary,
      activeScale: activeScale,
    );
  }

  /// Builds [TargetStrategyPayload] from quick profile indicators and strategy simulation.
  static TargetStrategyPayload buildTargetStrategyPayload({
    required QuickProfile profile,
    required GradingScale? activeScale,
  }) {
    final GpaStrategyResult strategyResult = GpaStrategyEngine.simulate(
      profile: profile,
      scale: activeScale,
    );

    return HomeStudioHandoffMapper.toTargetStrategyPayload(
      profile: profile,
      strategyResult: strategyResult,
      activeScale: activeScale,
    );
  }
}
