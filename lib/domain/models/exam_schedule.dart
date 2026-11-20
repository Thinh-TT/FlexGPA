/// An upcoming exam or project deadline tracked with countdown and local reminders.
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
  final DateTime createdAt;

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
