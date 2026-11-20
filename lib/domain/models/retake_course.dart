/// A low-grade completed course being evaluated for retake GPA ROI optimization.
class RetakeCourse {
  const RetakeCourse({
    required this.id,
    required this.name,
    this.courseCode,
    required this.credits,
    this.currentScore10,
    required this.currentLetter,
    required this.currentGpa4,
    required this.targetLetter,
    required this.targetGpa4,
    this.isPlanned = false,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String? courseCode;
  final int credits;
  final double? currentScore10;
  final String currentLetter;
  final double currentGpa4;
  final String targetLetter;
  final double targetGpa4;
  final bool isPlanned;
  final DateTime updatedAt;

  RetakeCourse copyWith({
    String? id,
    String? name,
    String? Function()? courseCode,
    int? credits,
    double? Function()? currentScore10,
    String? currentLetter,
    double? currentGpa4,
    String? targetLetter,
    double? targetGpa4,
    bool? isPlanned,
    DateTime? updatedAt,
  }) {
    return RetakeCourse(
      id: id ?? this.id,
      name: name ?? this.name,
      courseCode: courseCode != null ? courseCode() : this.courseCode,
      credits: credits ?? this.credits,
      currentScore10: currentScore10 != null
          ? currentScore10()
          : this.currentScore10,
      currentLetter: currentLetter ?? this.currentLetter,
      currentGpa4: currentGpa4 ?? this.currentGpa4,
      targetLetter: targetLetter ?? this.targetLetter,
      targetGpa4: targetGpa4 ?? this.targetGpa4,
      isPlanned: isPlanned ?? this.isPlanned,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RetakeCourse &&
        other.id == id &&
        other.name == name &&
        other.courseCode == courseCode &&
        other.credits == credits &&
        other.currentScore10 == currentScore10 &&
        other.currentLetter == currentLetter &&
        other.currentGpa4 == currentGpa4 &&
        other.targetLetter == targetLetter &&
        other.targetGpa4 == targetGpa4 &&
        other.isPlanned == isPlanned &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    courseCode,
    credits,
    currentScore10,
    currentLetter,
    currentGpa4,
    targetLetter,
    targetGpa4,
    isPlanned,
    updatedAt,
  );
}
