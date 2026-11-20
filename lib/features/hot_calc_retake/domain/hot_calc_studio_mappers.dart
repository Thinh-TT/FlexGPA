import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/domain/engines/grading_scale_engine.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/quick_profile.dart';
import 'package:flexgpa/domain/models/term_course.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_payload.dart';

/// Maps Tab 2 live semester calculation & retake ROI summary into FlexGPA Studio payloads.
abstract final class HotCalcStudioMappers {
  /// Builds [SemesterResultPayload] (Branch 1.2) from scored current-term courses.
  static SemesterResultPayload toSemesterResultPayload({
    required QuickProfile profile,
    required SemesterCalculationResult semesterResult,
    GradingScale? activeScale,
  }) {
    final List<StudioCourseSnapshot> snapshots = semesterResult.courseResults
        .where(
          (CourseScoreResult r) =>
              r.hasFinalGrade && r.finalScore10 != null && r.gradeTier != null,
        )
        .map(
          (CourseScoreResult r) => StudioCourseSnapshot(
            name: r.course.name,
            credits: r.course.credits,
            weightLabel: r.course.inputMode == CourseInputMode.direct
                ? 'Nhập thẳng'
                : r.course.weightRatioLabel,
            score10: r.finalScore10!,
            letterGrade: r.gradeTier!.letter,
            gpa4: r.gradeTier!.gpa4,
          ),
        )
        .toList(growable: false);

    return SemesterResultPayload(
      universityName: _resolveUniversityName(profile, activeScale),
      semesterLabel: _resolveSemesterLabel(profile),
      facultyName: profile.facultyName.trim(),
      maskedStudentId: profile.maskedStudentId.trim(),
      termGpa: semesterResult.termGpa,
      termCredits: semesterResult.scoredCredits,
      newCumulativeGpa: semesterResult.newCumulativeGpa,
      deltaCumulativeGpa: semesterResult.deltaCumulativeGpa,
      courses: snapshots,
    );
  }

  /// Builds [RetakeCampaignPayload] (Branch 2) from planned retake courses
  /// or falls back to top priority ranked retake courses if none are toggled yet.
  static RetakeCampaignPayload toRetakeCampaignPayload({
    required QuickProfile profile,
    required RetakeCampaignSummary summary,
    GradingScale? activeScale,
  }) {
    final bool hasPlanned = summary.plannedCourses.isNotEmpty;
    final List<RetakeRoiResult> selected = hasPlanned
        ? summary.plannedCourses
        : summary.rankedCourses.take(5).toList(growable: false);

    final double totalDelta = hasPlanned
        ? summary.totalDeltaGpa
        : selected.fold<double>(
            0.0,
            (double sum, RetakeRoiResult r) => sum + r.deltaGpa,
          );
    final double projectedGpa = hasPlanned
        ? summary.projectedCumulativeGpa
        : GradingScaleEngine.roundToTwoDecimals(
            summary.currentCumulativeGpa + totalDelta,
          );

    final List<StudioRetakeSnapshot> items = selected
        .map(
          (RetakeRoiResult item) => StudioRetakeSnapshot(
            name: item.course.name,
            credits: item.course.credits,
            currentLetter: item.currentTier?.letter ?? item.course.currentLetter,
            currentGpa4: item.currentTier?.gpa4 ?? item.course.currentGpa4,
            targetLetter: item.targetTier?.letter ?? item.course.targetLetter,
            targetGpa4: item.targetTier?.gpa4 ?? item.course.targetGpa4,
            deltaGpa: item.deltaGpa,
          ),
        )
        .toList(growable: false);

    return RetakeCampaignPayload(
      universityName: _resolveUniversityName(profile, activeScale),
      semesterLabel: _resolveSemesterLabel(profile),
      facultyName: profile.facultyName.trim(),
      maskedStudentId: profile.maskedStudentId.trim(),
      currentGpa: summary.currentCumulativeGpa,
      projectedGpa: projectedGpa,
      totalDeltaGpa: totalDelta,
      retakeItems: items,
    );
  }

  static String _resolveUniversityName(
    QuickProfile profile,
    GradingScale? activeScale,
  ) {
    final String customName = profile.universityDisplayName.trim();
    if (customName.isNotEmpty) return customName;
    return activeScale?.displayUniversityName ?? '';
  }

  static String _resolveSemesterLabel(QuickProfile profile) {
    final String label = profile.semesterLabel.trim();
    return label.isNotEmpty ? label : AppConstants.defaultSemesterLabel;
  }
}
