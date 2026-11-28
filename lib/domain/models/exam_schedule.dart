import 'package:flexgpa/domain/models/exam_target_insight.dart';

/// An upcoming exam or project deadline tracked with countdown, local reminders,
/// optional link to a Tab 2 semester course, and quick study checklist.
class ExamSchedule {
  const ExamSchedule({
    required this.id,
    required this.subjectName,
    this.courseCode,
    this.credits,
    required this.examDateTime,
    required this.room,
    required this.examType,
    required this.weightLabel,
    this.reminderEnabled = true,
    this.isCompleted = false,
    this.notificationIds = const <int>[],
    this.linkedCourseId,
    this.targetTierLetter,
    this.studyChecklist = const <ExamChecklistItem>[],
    required this.createdAt,
  });

  final String id;
  final String subjectName;
  final String? courseCode;
  final int? credits;
  final DateTime examDateTime;
  final String room;
  final String examType;
  final String weightLabel;
  final bool reminderEnabled;
  final bool isCompleted;
  final List<int> notificationIds;

  /// Soft reference to [TermCourse.id] in Tab 2 (`null` for standalone exams).
  final String? linkedCourseId;

  /// Preferred letter-grade tier (e.g. 'A', 'B+') highlighted on countdown cards.
  final String? targetTierLetter;

  /// Lightweight study checklist items (up to 8 recommended).
  final List<ExamChecklistItem> studyChecklist;
  final DateTime createdAt;

  bool get hasChecklist => studyChecklist.isNotEmpty;

  int get completedChecklistCount =>
      studyChecklist.where((ExamChecklistItem item) => item.isDone).length;

  ExamSchedule copyWith({
    String? id,
    String? subjectName,
    String? Function()? courseCode,
    int? Function()? credits,
    DateTime? examDateTime,
    String? room,
    String? examType,
    String? weightLabel,
    bool? reminderEnabled,
    bool? isCompleted,
    List<int>? notificationIds,
    String? Function()? linkedCourseId,
    String? Function()? targetTierLetter,
    List<ExamChecklistItem>? studyChecklist,
    DateTime? createdAt,
  }) {
    return ExamSchedule(
      id: id ?? this.id,
      subjectName: subjectName ?? this.subjectName,
      courseCode: courseCode != null ? courseCode() : this.courseCode,
      credits: credits != null ? credits() : this.credits,
      examDateTime: examDateTime ?? this.examDateTime,
      room: room ?? this.room,
      examType: examType ?? this.examType,
      weightLabel: weightLabel ?? this.weightLabel,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      isCompleted: isCompleted ?? this.isCompleted,
      notificationIds: notificationIds ?? this.notificationIds,
      linkedCourseId:
          linkedCourseId != null ? linkedCourseId() : this.linkedCourseId,
      targetTierLetter:
          targetTierLetter != null ? targetTierLetter() : this.targetTierLetter,
      studyChecklist: studyChecklist ?? this.studyChecklist,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExamSchedule &&
        other.id == id &&
        other.subjectName == subjectName &&
        other.courseCode == courseCode &&
        other.credits == credits &&
        other.examDateTime == examDateTime &&
        other.room == room &&
        other.examType == examType &&
        other.weightLabel == weightLabel &&
        other.reminderEnabled == reminderEnabled &&
        other.isCompleted == isCompleted &&
        _intListEquals(other.notificationIds, notificationIds) &&
        other.linkedCourseId == linkedCourseId &&
        other.targetTierLetter == targetTierLetter &&
        _checklistEquals(other.studyChecklist, studyChecklist) &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    subjectName,
    courseCode,
    credits,
    examDateTime,
    room,
    examType,
    weightLabel,
    reminderEnabled,
    isCompleted,
    Object.hashAll(notificationIds),
    linkedCourseId,
    targetTierLetter,
    Object.hashAll(studyChecklist),
    createdAt,
  );
}

bool _intListEquals(List<int> a, List<int> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

bool _checklistEquals(List<ExamChecklistItem> a, List<ExamChecklistItem> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
