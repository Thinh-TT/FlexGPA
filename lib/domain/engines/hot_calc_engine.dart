import 'package:flexgpa/domain/engines/grading_scale_engine.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/grade_tier.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/term_course.dart';

/// Pure Dart engine for live semester GPA calculation (component & direct modes)
/// and reverse final-exam score hints.
abstract final class HotCalcEngine {
  static const double _eps = 1e-9;

  /// Calculates a single [TermCourse] and its reverse final-exam hints if applicable.
  static CourseScoreResult calculateCourse({
    required TermCourse course,
    required GradingScale scale,
    double? currentCumulativeGpa,
    int accumulatedCredits = 0,
    int totalTermScoredCredits = 0,
  }) {
    if (course.inputMode == CourseInputMode.direct) {
      if (course.directScore10 == null) {
        return CourseScoreResult(course: course, hasFinalGrade: false);
      }
      final double score10 = GradingScaleEngine.roundToOneDecimal(
        course.directScore10!,
      );
      final GradeTier tier = GradingScaleEngine.convertScore10(score10, scale);
      final double? impact = _computeCourseImpact(
        credits: course.credits,
        gradeGpa4: tier.gpa4,
        currentCumulativeGpa: currentCumulativeGpa,
        accumulatedCredits: accumulatedCredits,
        totalTermScoredCredits: totalTermScoredCredits,
      );
      return CourseScoreResult(
        course: course,
        hasFinalGrade: true,
        finalScore10: score10,
        gradeTier: tier,
        cumulativeGpaImpact: impact,
      );
    }

    // Component mode.
    final double? effectiveProcess = course.processScore == null
        ? null
        : (course.applyHalfRounding
              ? GradingScaleEngine.roundToHalf(course.processScore!)
              : course.processScore!.clamp(0.0, 10.0));

    final double? effectiveFinal = course.finalScore == null
        ? null
        : (course.applyHalfRounding
              ? GradingScaleEngine.roundToHalf(course.finalScore!)
              : course.finalScore!.clamp(0.0, 10.0));

    if (effectiveProcess != null && effectiveFinal == null) {
      final List<FinalExamHint> hints = calculateFinalExamHints(
        processScore: effectiveProcess,
        processWeight: course.processWeight,
        finalWeight: course.finalWeight,
        applyHalfRounding: course.applyHalfRounding,
        scale: scale,
      );
      return CourseScoreResult(
        course: course,
        hasFinalGrade: false,
        effectiveProcessScore: effectiveProcess,
        finalExamHints: hints,
      );
    }

    if (effectiveProcess == null || effectiveFinal == null) {
      return CourseScoreResult(
        course: course,
        hasFinalGrade: false,
        effectiveProcessScore: effectiveProcess,
        effectiveFinalScore: effectiveFinal,
        isBelowFinalFailureThreshold:
            effectiveFinal != null && effectiveFinal < 3.0,
      );
    }

    final double rawScore10 =
        effectiveProcess * course.processWeight +
        effectiveFinal * course.finalWeight;
    final double score10 = GradingScaleEngine.roundToOneDecimal(rawScore10);
    final GradeTier tier = GradingScaleEngine.convertScore10(score10, scale);
    final double? impact = _computeCourseImpact(
      credits: course.credits,
      gradeGpa4: tier.gpa4,
      currentCumulativeGpa: currentCumulativeGpa,
      accumulatedCredits: accumulatedCredits,
      totalTermScoredCredits: totalTermScoredCredits,
    );

    return CourseScoreResult(
      course: course,
      hasFinalGrade: true,
      effectiveProcessScore: effectiveProcess,
      effectiveFinalScore: effectiveFinal,
      finalScore10: score10,
      gradeTier: tier,
      cumulativeGpaImpact: impact,
      isBelowFinalFailureThreshold: effectiveFinal < 3.0,
    );
  }

  /// Computes minimum required final exam scores for every passing tier on [scale]
  /// given [processScore] and weights.
  static List<FinalExamHint> calculateFinalExamHints({
    required double processScore,
    required double processWeight,
    required double finalWeight,
    required bool applyHalfRounding,
    required GradingScale scale,
  }) {
    final double effectiveProcess = applyHalfRounding
        ? GradingScaleEngine.roundToHalf(processScore)
        : processScore.clamp(0.0, 10.0);

    final List<GradeTier> passingTiers = scale.sortedDescendingTiers
        .where((GradeTier t) => t.isPassing)
        .toList(growable: false);

    return passingTiers.map((GradeTier tier) {
      if (finalWeight <= _eps) {
        final double score10 = GradingScaleEngine.roundToOneDecimal(
          effectiveProcess * processWeight,
        );
        final bool guaranteed = score10 >= tier.minScore10 - _eps;
        return FinalExamHint(
          targetTier: tier,
          rawMinFinalScore: guaranteed ? 0.0 : 10.1,
          requiredFinalScore: guaranteed ? 0.0 : 10.1,
          alreadyGuaranteed: guaranteed,
          isImpossible: !guaranteed,
        );
      }

      final double rawMin =
          (tier.minScore10 - effectiveProcess * processWeight) / finalWeight;

      if (rawMin <= _eps) {
        return FinalExamHint(
          targetTier: tier,
          rawMinFinalScore: rawMin,
          requiredFinalScore: 0.0,
          alreadyGuaranteed: true,
          isImpossible: false,
        );
      }

      double required;
      if (applyHalfRounding) {
        required = ((rawMin * 2.0) - _eps).ceil() / 2.0;
        while (required <= 10.0 &&
            GradingScaleEngine.roundToOneDecimal(
                  effectiveProcess * processWeight + required * finalWeight,
                ) <
                tier.minScore10 - _eps) {
          required += 0.5;
        }
      } else {
        required = ((rawMin * 10.0) - _eps).ceil() / 10.0;
        while (required <= 10.0 &&
            GradingScaleEngine.roundToOneDecimal(
                  effectiveProcess * processWeight + required * finalWeight,
                ) <
                tier.minScore10 - _eps) {
          required = GradingScaleEngine.roundToOneDecimal(required + 0.1);
        }
      }

      final bool isImpossible = required > 10.0 + _eps;
      return FinalExamHint(
        targetTier: tier,
        rawMinFinalScore: rawMin,
        requiredFinalScore: isImpossible ? required : required.clamp(0.0, 10.0),
        alreadyGuaranteed: false,
        isImpossible: isImpossible,
      );
    }).toList(growable: false);
  }

  /// Calculates full semester GPA and updated cumulative GPA merged with prior profile.
  static SemesterCalculationResult calculateSemester({
    required List<TermCourse> courses,
    required GradingScale scale,
    required int accumulatedCredits,
    required double currentGpa,
  }) {
    final int safeAcc = accumulatedCredits < 0 ? 0 : accumulatedCredits;
    final double safeCurrentGpa = currentGpa.clamp(0.0, 4.0);

    // First pass: evaluate all courses to know scored credits denominator.
    final List<CourseScoreResult> initialResults = courses
        .map(
          (TermCourse c) => calculateCourse(course: c, scale: scale),
        )
        .toList(growable: false);

    int scoredCredits = 0;
    int totalRegisteredCredits = 0;
    double weightedTermPoints = 0.0;

    for (final CourseScoreResult res in initialResults) {
      final int credits = res.course.credits < 0 ? 0 : res.course.credits;
      totalRegisteredCredits += credits;
      if (res.hasFinalGrade && res.gradeTier != null) {
        scoredCredits += credits;
        weightedTermPoints += credits * res.gradeTier!.gpa4;
      }
    }

    // Second pass: compute each scored course's contribution to cumulative GPA delta.
    final List<CourseScoreResult> finalResults = initialResults
        .map((CourseScoreResult res) {
          if (!res.hasFinalGrade || res.gradeTier == null) return res;
          final double? impact = _computeCourseImpact(
            credits: res.course.credits,
            gradeGpa4: res.gradeTier!.gpa4,
            currentCumulativeGpa: safeCurrentGpa,
            accumulatedCredits: safeAcc,
            totalTermScoredCredits: scoredCredits,
          );
          return CourseScoreResult(
            course: res.course,
            hasFinalGrade: res.hasFinalGrade,
            effectiveProcessScore: res.effectiveProcessScore,
            effectiveFinalScore: res.effectiveFinalScore,
            finalScore10: res.finalScore10,
            gradeTier: res.gradeTier,
            cumulativeGpaImpact: impact,
            isBelowFinalFailureThreshold: res.isBelowFinalFailureThreshold,
            finalExamHints: res.finalExamHints,
          );
        })
        .toList(growable: false);

    final double termGpa = scoredCredits > 0
        ? GradingScaleEngine.roundToTwoDecimals(
            weightedTermPoints / scoredCredits,
          )
        : 0.0;

    final int combinedCredits = safeAcc + scoredCredits;
    final double rawNewCumulativeGpa = combinedCredits > 0
        ? (safeAcc * safeCurrentGpa + weightedTermPoints) / combinedCredits
        : safeCurrentGpa;

    final double newCumulativeGpa = GradingScaleEngine.roundToTwoDecimals(
      rawNewCumulativeGpa,
    );
    final double deltaCumulativeGpa = double.parse(
      (rawNewCumulativeGpa - safeCurrentGpa).toStringAsFixed(2),
    );

    return SemesterCalculationResult(
      courseResults: finalResults,
      scoredCredits: scoredCredits,
      totalRegisteredCredits: totalRegisteredCredits,
      termGpa: termGpa,
      termClassification: GradingScaleEngine.classifyCumulativeGpa(termGpa),
      newCumulativeGpa: newCumulativeGpa,
      deltaCumulativeGpa: deltaCumulativeGpa,
      newCumulativeClassification: GradingScaleEngine.classifyCumulativeGpa(
        newCumulativeGpa,
      ),
    );
  }

  static double? _computeCourseImpact({
    required int credits,
    required double gradeGpa4,
    required double? currentCumulativeGpa,
    required int accumulatedCredits,
    required int totalTermScoredCredits,
  }) {
    if (currentCumulativeGpa == null || credits <= 0) return null;
    final int denominator =
        accumulatedCredits +
        (totalTermScoredCredits > 0 ? totalTermScoredCredits : credits);
    if (denominator <= 0) return null;
    return (credits * (gradeGpa4 - currentCumulativeGpa)) / denominator;
  }
}
