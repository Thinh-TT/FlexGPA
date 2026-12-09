import 'package:flexgpa/domain/engines/hot_calc_engine.dart';
import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/domain/models/exam_target_insight.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/term_course.dart';

/// Pure Dart engine resolving target final-exam score insights by bridging an
/// [ExamSchedule] with its linked [TermCourse] and active [GradingScale].
abstract final class ExamTargetResolver {
  /// Resolves the actionable target score insight for [exam].
  ///
  /// Strictly respects product invariants: never falls back silently to any
  /// university scale when [activeScale] is `null`.
  static ExamTargetInsight resolve({
    required ExamSchedule exam,
    required TermCourse? linkedCourse,
    required GradingScale? activeScale,
  }) {
    if (exam.linkedCourseId == null || linkedCourse == null) {
      return const ExamTargetInsight(status: ExamTargetStatus.unlinked);
    }

    if (activeScale == null) {
      return ExamTargetInsight(
        status: ExamTargetStatus.noScaleSelected,
        linkedCourse: linkedCourse,
      );
    }

    final CourseScoreResult courseResult = HotCalcEngine.calculateCourse(
      course: linkedCourse,
      scale: activeScale,
    );

    if (courseResult.hasFinalGrade && courseResult.gradeTier != null) {
      return ExamTargetInsight(
        status: ExamTargetStatus.alreadyGraded,
        linkedCourse: linkedCourse,
        gradedResult: courseResult,
        effectiveProcessScore: courseResult.effectiveProcessScore,
      );
    }

    if (linkedCourse.inputMode == CourseInputMode.direct) {
      return ExamTargetInsight(
        status: ExamTargetStatus.directModeCourse,
        linkedCourse: linkedCourse,
      );
    }

    if (linkedCourse.processScore == null) {
      return ExamTargetInsight(
        status: ExamTargetStatus.missingProcessScore,
        linkedCourse: linkedCourse,
      );
    }

    final List<FinalExamHint> hints = courseResult.finalExamHints;
    if (hints.isEmpty) {
      return ExamTargetInsight(
        status: ExamTargetStatus.missingProcessScore,
        linkedCourse: linkedCourse,
        effectiveProcessScore: courseResult.effectiveProcessScore,
      );
    }

    final FinalExamHint? bestAchievable = _findBestAchievable(hints);
    final FinalExamHint primary = _pickPrimaryHint(
      hints: hints,
      preferredLetter: exam.targetTierLetter,
      bestAchievable: bestAchievable,
    );

    return ExamTargetInsight(
      status: ExamTargetStatus.targetComputed,
      linkedCourse: linkedCourse,
      primaryHint: primary,
      bestAchievableHint: bestAchievable,
      selectableHints: hints,
      effectiveProcessScore: courseResult.effectiveProcessScore,
    );
  }

  /// Resolves a map of `exam.id -> ExamTargetInsight` for all [exams].
  static Map<String, ExamTargetInsight> resolveAll({
    required List<ExamSchedule> exams,
    required List<TermCourse> courses,
    required GradingScale? activeScale,
  }) {
    final Map<String, TermCourse> courseById = <String, TermCourse>{
      for (final TermCourse c in courses) c.id: c,
    };

    return <String, ExamTargetInsight>{
      for (final ExamSchedule exam in exams)
        exam.id: resolve(
          exam: exam,
          linkedCourse: exam.linkedCourseId != null
              ? courseById[exam.linkedCourseId!]
              : null,
          activeScale: activeScale,
        ),
    };
  }

  /// Finds the earliest upcoming (non-completed, future) exam linked to each course ID.
  static Map<String, ExamSchedule> mapNearestUpcomingExamByCourseId(
    List<ExamSchedule> exams, {
    DateTime? now,
  }) {
    final DateTime reference = now ?? DateTime.now();
    final Map<String, ExamSchedule> result = <String, ExamSchedule>{};

    for (final ExamSchedule exam in exams) {
      final String? courseId = exam.linkedCourseId;
      if (courseId == null ||
          exam.isCompleted ||
          !exam.examDateTime.isAfter(reference)) {
        continue;
      }
      final ExamSchedule? existing = result[courseId];
      if (existing == null ||
          exam.examDateTime.isBefore(existing.examDateTime)) {
        result[courseId] = exam;
      }
    }

    return result;
  }

  static FinalExamHint? _findBestAchievable(List<FinalExamHint> hints) {
    for (final FinalExamHint hint in hints) {
      if (!hint.isImpossible) return hint;
    }
    return null;
  }

  static FinalExamHint _pickPrimaryHint({
    required List<FinalExamHint> hints,
    required String? preferredLetter,
    required FinalExamHint? bestAchievable,
  }) {
    if (preferredLetter != null && preferredLetter.trim().isNotEmpty) {
      final String normalized = preferredLetter.trim().toUpperCase();
      for (final FinalExamHint hint in hints) {
        if (hint.targetTier.letter.toUpperCase() == normalized) {
          return hint;
        }
      }
    }
    return bestAchievable ?? hints.last;
  }
}
