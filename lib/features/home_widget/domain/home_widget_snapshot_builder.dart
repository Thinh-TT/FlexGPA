import 'package:flexgpa/domain/engines/exam_target_resolver.dart';
import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/domain/models/exam_target_insight.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/term_course.dart';
import 'package:flexgpa/features/home_widget/domain/home_widget_snapshot.dart';

/// Pure Dart builder producing a [HomeWidgetSnapshot] from current app state.
abstract final class HomeWidgetSnapshotBuilder {
  /// Builds the latest snapshot for the Home Screen countdown widget.
  ///
  /// Strictly respects product invariants: when [activeScale] is `null`, target
  /// final-score hints are omitted instead of falling back to any university scale.
  static HomeWidgetSnapshot build({
    required List<ExamSchedule> exams,
    required List<TermCourse> courses,
    required GradingScale? activeScale,
    required String themeModeKey,
    DateTime? now,
  }) {
    final DateTime reference = now ?? DateTime.now();
    final String normalizedTheme = switch (themeModeKey) {
      'dark' => 'dark',
      'system' => 'system',
      _ => 'light',
    };

    if (exams.isEmpty) {
      return HomeWidgetSnapshot(
        state: HomeWidgetState.empty,
        themeModeKey: normalizedTheme,
        updatedAtEpochMs: reference.millisecondsSinceEpoch,
      );
    }

    final List<ExamSchedule> upcoming = exams
        .where(
          (ExamSchedule e) =>
              !e.isCompleted && e.examDateTime.isAfter(reference),
        )
        .toList(growable: false)
      ..sort(
        (ExamSchedule a, ExamSchedule b) =>
            a.examDateTime.compareTo(b.examDateTime),
      );

    if (upcoming.isEmpty) {
      return HomeWidgetSnapshot(
        state: HomeWidgetState.allDone,
        themeModeKey: normalizedTheme,
        updatedAtEpochMs: reference.millisecondsSinceEpoch,
      );
    }

    final ExamSchedule earliest = upcoming.first;
    final int extraCount = upcoming.length - 1;

    TermCourse? linkedCourse;
    if (earliest.linkedCourseId != null) {
      for (final TermCourse c in courses) {
        if (c.id == earliest.linkedCourseId) {
          linkedCourse = c;
          break;
        }
      }
    }

    final ExamTargetInsight insight = ExamTargetResolver.resolve(
      exam: earliest,
      linkedCourse: linkedCourse,
      activeScale: activeScale,
    );

    final String targetShort = _formatTargetHintShort(insight);
    final String targetCompact = insight.compactBadgeText ?? '';

    return HomeWidgetSnapshot(
      state: HomeWidgetState.upcoming,
      examId: earliest.id,
      subjectName: earliest.subjectName.trim(),
      examEpochMs: earliest.examDateTime.millisecondsSinceEpoch,
      examDateLabel: _formatDateLabel(earliest.examDateTime),
      roomLabel: earliest.room.trim(),
      weightLabel: earliest.weightLabel.trim().isNotEmpty
          ? earliest.weightLabel.trim()
          : earliest.examType.trim(),
      targetHintShort: targetShort,
      targetHintCompact: targetCompact,
      upcomingExtraCount: extraCount,
      themeModeKey: normalizedTheme,
      updatedAtEpochMs: reference.millisecondsSinceEpoch,
    );
  }

  static String _formatTargetHintShort(ExamTargetInsight insight) {
    switch (insight.status) {
      case ExamTargetStatus.targetComputed:
        if (insight.primaryHint?.alreadyGuaranteed == true) {
          return '🎉 ${insight.shortSummary}';
        }
        if (insight.primaryHint?.isImpossible == true) {
          return '⚠️ ${insight.shortSummary}';
        }
        return '🎯 ${insight.shortSummary}';
      case ExamTargetStatus.alreadyGraded:
        return '✓ ${insight.shortSummary}';
      case ExamTargetStatus.unlinked:
      case ExamTargetStatus.noScaleSelected:
      case ExamTargetStatus.directModeCourse:
      case ExamTargetStatus.missingProcessScore:
        return '';
    }
  }

  static String _formatDateLabel(DateTime dt) {
    final String day = dt.day.toString().padLeft(2, '0');
    final String month = dt.month.toString().padLeft(2, '0');
    final String hour = dt.hour.toString().padLeft(2, '0');
    final String minute = dt.minute.toString().padLeft(2, '0');
    return '$day/$month • $hour:$minute';
  }
}
