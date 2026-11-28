import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/term_course.dart';

/// A lightweight preparation checklist item attached to an [ExamSchedule].
class ExamChecklistItem {
  const ExamChecklistItem({
    required this.id,
    required this.title,
    this.isDone = false,
  });

  final String id;
  final String title;
  final bool isDone;

  ExamChecklistItem copyWith({
    String? id,
    String? title,
    bool? isDone,
  }) {
    return ExamChecklistItem(
      id: id ?? this.id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'title': title,
      'isDone': isDone,
    };
  }

  static ExamChecklistItem? tryFromJson(Object? raw) {
    if (raw is! Map<Object?, Object?>) return null;
    final Object? id = raw['id'];
    final Object? title = raw['title'];
    final Object? isDone = raw['isDone'];
    if (id is! String || id.isEmpty || title is! String || title.trim().isEmpty) {
      return null;
    }
    return ExamChecklistItem(
      id: id,
      title: title.trim(),
      isDone: isDone == true,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExamChecklistItem &&
        other.id == id &&
        other.title == title &&
        other.isDone == isDone;
  }

  @override
  int get hashCode => Object.hash(id, title, isDone);
}

/// Resolution state for computing minimum required final exam score for an exam.
enum ExamTargetStatus {
  /// Exam is standalone or its linked course was removed from Tab 2.
  unlinked,

  /// Course is linked, but the user has not selected a grading scale yet.
  noScaleSelected,

  /// Linked course already has a final grade.
  alreadyGraded,

  /// Linked course is in direct 10-point mode without a score yet.
  directModeCourse,

  /// Linked course is in component mode, but process score is still empty.
  missingProcessScore,

  /// Linked course has process score and active scale: final-exam target is ready.
  targetComputed,
}

/// Computed target-score insight bridging a Tab 4 [ExamSchedule] with a Tab 2 [TermCourse].
class ExamTargetInsight {
  const ExamTargetInsight({
    required this.status,
    this.linkedCourse,
    this.primaryHint,
    this.bestAchievableHint,
    this.selectableHints = const <FinalExamHint>[],
    this.gradedResult,
    this.effectiveProcessScore,
  });

  final ExamTargetStatus status;
  final TermCourse? linkedCourse;
  final FinalExamHint? primaryHint;
  final FinalExamHint? bestAchievableHint;
  final List<FinalExamHint> selectableHints;
  final CourseScoreResult? gradedResult;
  final double? effectiveProcessScore;

  bool get hasActionableTarget =>
      status == ExamTargetStatus.targetComputed && primaryHint != null;

  /// Human-readable banner headline for Hero Card and Calendar description.
  String get shortSummary {
    switch (status) {
      case ExamTargetStatus.unlinked:
        return 'Chưa liên kết môn kỳ này';
      case ExamTargetStatus.noScaleSelected:
        return 'Chọn thang điểm trường để tính điểm CK cần đạt';
      case ExamTargetStatus.alreadyGraded:
        final CourseScoreResult? res = gradedResult;
        if (res == null || res.gradeTier == null || res.finalScore10 == null) {
          return 'Đã có điểm tổng kết môn này';
        }
        return 'Đã có điểm tổng kết: ${res.finalScore10!.toStringAsFixed(1)} (${res.gradeTier!.letter} • ${res.gradeTier!.gpa4.toStringAsFixed(1)})';
      case ExamTargetStatus.directModeCourse:
        return 'Môn đang ở chế độ Nhập thẳng — chuyển sang Thành phần để tính điểm CK cần đạt';
      case ExamTargetStatus.missingProcessScore:
        return 'Chưa có điểm quá trình — nhập ở Tab 2 để xem điểm CK cần thi';
      case ExamTargetStatus.targetComputed:
        final FinalExamHint? hint = primaryHint;
        if (hint == null) return 'Chưa có dữ liệu điểm mục tiêu';
        final String qtLabel = effectiveProcessScore != null
            ? ' (QT: ${effectiveProcessScore!.toStringAsFixed(1)})'
            : '';
        if (hint.alreadyGuaranteed) {
          return 'Đã chắc chắn đạt ${hint.targetTier.letter}$qtLabel';
        }
        if (hint.isImpossible) {
          final FinalExamHint? best = bestAchievableHint;
          if (best != null && !best.isImpossible) {
            if (best.alreadyGuaranteed) {
              return '${hint.targetTier.letter} vượt 10.0 — đã chắc đạt ${best.targetTier.letter}$qtLabel';
            }
            return '${hint.targetTier.letter} vượt 10.0 — khả thi cao nhất: ${best.targetTier.letter} (≥ ${best.requiredFinalScore.toStringAsFixed(1)})';
          }
          return '${hint.targetTier.letter} vượt ngưỡng 10.0$qtLabel';
        }
        return 'Cần thi CK ≥ ${hint.requiredFinalScore.toStringAsFixed(1)} để đạt ${hint.targetTier.letter}$qtLabel';
    }
  }

  /// Ultra-compact pill text for timeline cards and compact home widgets.
  String? get compactBadgeText {
    switch (status) {
      case ExamTargetStatus.targetComputed:
        final FinalExamHint? hint = primaryHint;
        if (hint == null) return null;
        if (hint.alreadyGuaranteed) {
          return 'Chắc ${hint.targetTier.letter} ✓';
        }
        if (hint.isImpossible) {
          final FinalExamHint? best = bestAchievableHint;
          if (best != null && !best.isImpossible) {
            return 'CK ≥ ${best.requiredFinalScore.toStringAsFixed(1)} (${best.targetTier.letter})';
          }
          return '${hint.targetTier.letter} khó đạt';
        }
        return 'CK ≥ ${hint.requiredFinalScore.toStringAsFixed(1)} (${hint.targetTier.letter})';
      case ExamTargetStatus.alreadyGraded:
        final CourseScoreResult? res = gradedResult;
        if (res == null || res.gradeTier == null || res.finalScore10 == null) {
          return null;
        }
        return 'Đã có: ${res.gradeTier!.letter} (${res.finalScore10!.toStringAsFixed(1)})';
      case ExamTargetStatus.unlinked:
      case ExamTargetStatus.noScaleSelected:
      case ExamTargetStatus.directModeCourse:
      case ExamTargetStatus.missingProcessScore:
        return null;
    }
  }

  /// Optional line appended to exported Calendar event descriptions.
  String? get calendarDescriptionLine {
    switch (status) {
      case ExamTargetStatus.targetComputed:
      case ExamTargetStatus.alreadyGraded:
        return 'Mục tiêu điểm: $shortSummary';
      case ExamTargetStatus.unlinked:
      case ExamTargetStatus.noScaleSelected:
      case ExamTargetStatus.directModeCourse:
      case ExamTargetStatus.missingProcessScore:
        return null;
    }
  }
}
