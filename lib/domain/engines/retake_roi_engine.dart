import 'package:flexgpa/domain/engines/grading_scale_engine.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/grade_tier.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/retake_course.dart';

/// Pure Dart engine for ranking low-grade retake candidates (`D / D+ / C`) by
/// GPA ROI (`ΔGPA = c_i * (g_new - g_old) / C_acc`).
abstract final class RetakeRoiEngine {
  static const double _eps = 1e-9;

  /// Evaluates a single [RetakeCourse] impact given [accumulatedCredits] and [currentGpa].
  static double calculateCourseDeltaGpa({
    required RetakeCourse course,
    required int accumulatedCredits,
  }) {
    if (accumulatedCredits <= 0 || course.credits <= 0) {
      return 0.0;
    }
    final double gain = course.targetGpa4 - course.currentGpa4;
    if (gain <= 0.0) {
      return 0.0;
    }
    return (course.credits * gain) / accumulatedCredits;
  }

  /// Evaluates, ranks, and summarizes the retake campaign for [courses].
  static RetakeCampaignSummary analyze({
    required List<RetakeCourse> courses,
    required int accumulatedCredits,
    required double currentGpa,
    GradingScale? scale,
  }) {
    final int safeAcc = accumulatedCredits < 0 ? 0 : accumulatedCredits;
    final double safeCurrentGpa = currentGpa.clamp(0.0, 4.0);

    final List<_ScoredRetake> scored = courses.map((RetakeCourse course) {
      final GradeTier? currentTier = _resolveCurrentTier(course, scale);
      final GradeTier? targetTier = scale?.findByLetter(course.targetLetter);
      final bool isPriority = currentTier != null
          ? (currentTier.isConditionalPass || currentTier.isFail)
          : course.currentGpa4 < 2.0 - _eps;

      final double effectiveCurrentGpa4 = currentTier?.gpa4 ?? course.currentGpa4;
      final double effectiveTargetGpa4 = targetTier?.gpa4 ?? course.targetGpa4;
      final double gain = effectiveTargetGpa4 - effectiveCurrentGpa4;

      final double deltaGpa = (safeAcc > 0 && course.credits > 0 && gain > 0.0)
          ? (course.credits * gain) / safeAcc
          : 0.0;

      final double roiPerCredit = (safeAcc > 0 && gain > 0.0)
          ? gain / safeAcc
          : 0.0;

      return _ScoredRetake(
        course: course,
        isPriorityConditionalOrFail: isPriority,
        deltaGpa: deltaGpa,
        roiPerCredit: roiPerCredit,
        currentTier: currentTier,
        targetTier: targetTier,
      );
    }).toList();

    scored.sort((_ScoredRetake a, _ScoredRetake b) {
      if (a.isPriorityConditionalOrFail != b.isPriorityConditionalOrFail) {
        return a.isPriorityConditionalOrFail ? -1 : 1;
      }
      final int deltaCmp = _compareDesc(a.deltaGpa, b.deltaGpa);
      if (deltaCmp != 0) return deltaCmp;

      final int roiCmp = _compareDesc(a.roiPerCredit, b.roiPerCredit);
      if (roiCmp != 0) return roiCmp;

      final int creditCmp = b.course.credits.compareTo(a.course.credits);
      if (creditCmp != 0) return creditCmp;

      return a.course.name.compareTo(b.course.name);
    });

    final List<RetakeRoiResult> rankedResults = <RetakeRoiResult>[];
    final List<RetakeRoiResult> plannedResults = <RetakeRoiResult>[];

    int totalPlannedCredits = 0;
    double totalDeltaGpa = 0.0;

    for (int i = 0; i < scored.length; i++) {
      final _ScoredRetake item = scored[i];
      final RetakeRoiResult result = RetakeRoiResult(
        course: item.course,
        rank: i + 1,
        isPriorityConditionalOrFail: item.isPriorityConditionalOrFail,
        deltaGpa: item.deltaGpa,
        roiPerCredit: item.roiPerCredit,
        projectedCumulativeGpa: GradingScaleEngine.roundToTwoDecimals(
          safeCurrentGpa + item.deltaGpa,
        ),
        currentTier: item.currentTier,
        targetTier: item.targetTier,
      );
      rankedResults.add(result);
      if (item.course.isPlanned) {
        plannedResults.add(result);
        totalPlannedCredits += item.course.credits;
        totalDeltaGpa += item.deltaGpa;
      }
    }

    final double projectedCumulativeGpa = GradingScaleEngine.roundToTwoDecimals(
      safeCurrentGpa + totalDeltaGpa,
    );

    return RetakeCampaignSummary(
      plannedCourseCount: plannedResults.length,
      totalRetakeCredits: totalPlannedCredits,
      currentCumulativeGpa: safeCurrentGpa,
      totalDeltaGpa: totalDeltaGpa,
      projectedCumulativeGpa: projectedCumulativeGpa,
      currentClassification: GradingScaleEngine.classifyCumulativeGpa(
        safeCurrentGpa,
      ),
      projectedClassification: GradingScaleEngine.classifyCumulativeGpa(
        projectedCumulativeGpa,
      ),
      rankedCourses: rankedResults,
      plannedCourses: plannedResults,
    );
  }

  static GradeTier? _resolveCurrentTier(
    RetakeCourse course,
    GradingScale? scale,
  ) {
    if (scale == null) return null;
    if (course.currentScore10 != null) {
      return GradingScaleEngine.convertScore10(course.currentScore10!, scale);
    }
    return scale.findByLetter(course.currentLetter);
  }

  static int _compareDesc(double a, double b) {
    if ((a - b).abs() <= _eps) return 0;
    return a > b ? -1 : 1;
  }
}

class _ScoredRetake {
  const _ScoredRetake({
    required this.course,
    required this.isPriorityConditionalOrFail,
    required this.deltaGpa,
    required this.roiPerCredit,
    this.currentTier,
    this.targetTier,
  });

  final RetakeCourse course;
  final bool isPriorityConditionalOrFail;
  final double deltaGpa;
  final double roiPerCredit;
  final GradeTier? currentTier;
  final GradeTier? targetTier;
}
