import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/quick_profile.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_payload.dart';

/// Maps Home Strategy state into a [TargetStrategyPayload] for FlexGPA Studio.
abstract final class HomeStudioHandoffMapper {
  static TargetStrategyPayload toTargetStrategyPayload({
    required QuickProfile profile,
    required GpaStrategyResult strategyResult,
    GradingScale? activeScale,
  }) {
    final String universityName = profile.universityDisplayName.trim().isNotEmpty
        ? profile.universityDisplayName.trim()
        : (activeScale?.displayUniversityName ?? '');

    return TargetStrategyPayload(
      universityName: universityName,
      semesterLabel: profile.semesterLabel.trim().isNotEmpty
          ? profile.semesterLabel.trim()
          : 'HK 2026.1',
      facultyName: profile.facultyName.trim(),
      maskedStudentId: profile.maskedStudentId.trim(),
      currentGpa: strategyResult.currentGpa,
      targetGpa: strategyResult.targetGpa,
      requiredTermGpa: strategyResult.requiredTermGpa,
      nextTermCredits: strategyResult.nextTermCredits,
      feasibility: strategyResult.feasibility,
      recommendedPlans: strategyResult.plans,
      scaleShortLabel: activeScale?.shortLabel,
      currentClassification: strategyResult.currentClassification,
      targetClassification: strategyResult.targetClassification,
    );
  }
}
