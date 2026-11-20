import 'package:flexgpa/domain/models/grade_tier.dart';
import 'package:flexgpa/domain/models/retake_course.dart';
import 'package:flexgpa/domain/models/term_course.dart';

/// Standard credit-system cumulative GPA classification.
enum GpaClassification {
  excellent('Xuất sắc', '👑', 3.60),
  veryGood('Giỏi', '🏆', 3.20),
  good('Khá', '🔥', 2.50),
  average('Trung bình', '📘', 2.00),
  weak('Yếu', '⚠️', 1.00),
  poor('Kém', '🚨', 0.00);

  const GpaClassification(this.labelVi, this.emoji, this.minCutoff);

  final String labelVi;
  final String emoji;
  final double minCutoff;
}

/// Validation issue on a custom grading scale.
class ScaleValidationError {
  const ScaleValidationError({this.tierIndex, required this.message});

  final int? tierIndex;
  final String message;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ScaleValidationError &&
        other.tierIndex == tierIndex &&
        other.message == message;
  }

  @override
  int get hashCode => Object.hash(tierIndex, message);

  @override
  String toString() =>
      tierIndex != null ? 'Bậc ${tierIndex! + 1}: $message' : message;
}

/// Result of validating a custom grading scale's tiers.
class ScaleValidationResult {
  const ScaleValidationResult({
    required this.isValid,
    this.errors = const <ScaleValidationError>[],
  });

  const ScaleValidationResult.valid()
    : isValid = true,
      errors = const <ScaleValidationError>[];

  final bool isValid;
  final List<ScaleValidationError> errors;
}

/// Feasibility level for reaching target GPA in the next semester.
enum StrategyFeasibility {
  alreadyAchieved('Đã đạt mục tiêu'),
  comfortable('Thoải mái'),
  balanced('Cân bằng'),
  challenging('Cần tập trung'),
  extreme('Thử thách cực đại'),
  impossible('Vượt ngưỡng 4.00');

  const StrategyFeasibility(this.labelVi);

  final String labelVi;
}

/// Grouped letter-grade count and credits in a strategy plan (e.g., 4 Môn A (12 TC)).
class GradeBucketCount {
  const GradeBucketCount({
    required this.tier,
    required this.courseCount,
    required this.totalCredits,
  });

  final GradeTier tier;
  final int courseCount;
  final int totalCredits;

  String get formattedSummary =>
      '$courseCount Môn ${tier.letter} ($totalCredits TC)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GradeBucketCount &&
        other.tier == tier &&
        other.courseCount == courseCount &&
        other.totalCredits == totalCredits;
  }

  @override
  int get hashCode => Object.hash(tier, courseCount, totalCredits);
}

/// A concrete letter-grade combination plan for the upcoming semester.
class StrategyPlan {
  const StrategyPlan({
    required this.id,
    required this.title,
    required this.buckets,
    required this.courseCreditsBreakdown,
    required this.projectedTermGpa,
    required this.projectedCumulativeGpa,
    required this.deltaCumulativeGpa,
    required this.meetsTarget,
  });

  final String id;
  final String title;
  final List<GradeBucketCount> buckets;
  final List<int> courseCreditsBreakdown;
  final double projectedTermGpa;
  final double projectedCumulativeGpa;
  final double deltaCumulativeGpa;
  final bool meetsTarget;
}

/// Complete output of [GpaStrategyEngine.simulate].
class GpaStrategyResult {
  const GpaStrategyResult({
    required this.currentGpa,
    required this.targetGpa,
    required this.accumulatedCredits,
    required this.nextTermCredits,
    required this.rawRequiredTermGpa,
    required this.requiredTermGpa,
    required this.feasibility,
    required this.maxAchievableCumulativeGpa,
    this.minAdditional40CreditsForTarget,
    required this.plans,
    required this.currentClassification,
    required this.targetClassification,
  });

  final double currentGpa;
  final double targetGpa;
  final int accumulatedCredits;
  final int nextTermCredits;
  final double rawRequiredTermGpa;
  final double requiredTermGpa;
  final StrategyFeasibility feasibility;
  final double maxAchievableCumulativeGpa;
  final int? minAdditional40CreditsForTarget;
  final List<StrategyPlan> plans;
  final GpaClassification currentClassification;
  final GpaClassification targetClassification;
}

/// Minimum final exam score needed to achieve [targetTier] when only process score is entered.
class FinalExamHint {
  const FinalExamHint({
    required this.targetTier,
    required this.rawMinFinalScore,
    required this.requiredFinalScore,
    required this.alreadyGuaranteed,
    required this.isImpossible,
  });

  final GradeTier targetTier;
  final double rawMinFinalScore;
  final double requiredFinalScore;
  final bool alreadyGuaranteed;
  final bool isImpossible;
}

/// Calculation outcome for a single current-semester course.
class CourseScoreResult {
  const CourseScoreResult({
    required this.course,
    required this.hasFinalGrade,
    this.effectiveProcessScore,
    this.effectiveFinalScore,
    this.finalScore10,
    this.gradeTier,
    this.cumulativeGpaImpact,
    this.isBelowFinalFailureThreshold = false,
    this.finalExamHints = const <FinalExamHint>[],
  });

  final TermCourse course;
  final bool hasFinalGrade;
  final double? effectiveProcessScore;
  final double? effectiveFinalScore;
  final double? finalScore10;
  final GradeTier? gradeTier;
  final double? cumulativeGpaImpact;
  final bool isBelowFinalFailureThreshold;
  final List<FinalExamHint> finalExamHints;
}

/// Aggregate result for all courses in the current semester merged with prior GPA.
class SemesterCalculationResult {
  const SemesterCalculationResult({
    required this.courseResults,
    required this.scoredCredits,
    required this.totalRegisteredCredits,
    required this.termGpa,
    required this.termClassification,
    required this.newCumulativeGpa,
    required this.deltaCumulativeGpa,
    required this.newCumulativeClassification,
  });

  final List<CourseScoreResult> courseResults;
  final int scoredCredits;
  final int totalRegisteredCredits;
  final double termGpa;
  final GpaClassification termClassification;
  final double newCumulativeGpa;
  final double deltaCumulativeGpa;
  final GpaClassification newCumulativeClassification;
}

/// ROI calculation result for a single retake candidate course.
class RetakeRoiResult {
  const RetakeRoiResult({
    required this.course,
    required this.rank,
    required this.isPriorityConditionalOrFail,
    required this.deltaGpa,
    required this.roiPerCredit,
    required this.projectedCumulativeGpa,
    this.currentTier,
    this.targetTier,
  });

  final RetakeCourse course;
  final int rank;
  final bool isPriorityConditionalOrFail;
  final double deltaGpa;
  final double roiPerCredit;
  final double projectedCumulativeGpa;
  final GradeTier? currentTier;
  final GradeTier? targetTier;
}

/// Summary of planned retake campaign across selected low-grade courses.
class RetakeCampaignSummary {
  const RetakeCampaignSummary({
    required this.plannedCourseCount,
    required this.totalRetakeCredits,
    required this.currentCumulativeGpa,
    required this.totalDeltaGpa,
    required this.projectedCumulativeGpa,
    required this.currentClassification,
    required this.projectedClassification,
    required this.rankedCourses,
    required this.plannedCourses,
  });

  final int plannedCourseCount;
  final int totalRetakeCredits;
  final double currentCumulativeGpa;
  final double totalDeltaGpa;
  final double projectedCumulativeGpa;
  final GpaClassification currentClassification;
  final GpaClassification projectedClassification;
  final List<RetakeRoiResult> rankedCourses;
  final List<RetakeRoiResult> plannedCourses;
}
