/// How scores are entered for a current-semester course.
enum CourseInputMode {
  component('component'),
  direct('direct');

  const CourseInputMode(this.storageKey);

  final String storageKey;

  static CourseInputMode fromStorageKey(String raw) {
    return switch (raw) {
      'direct' => CourseInputMode.direct,
      _ => CourseInputMode.component,
    };
  }
}

/// A course in the current semester supporting both component weights and direct 10-point score.
class TermCourse {
  const TermCourse({
    required this.id,
    required this.name,
    this.courseCode,
    required this.credits,
    this.inputMode = CourseInputMode.component,
    this.processScore,
    this.finalScore,
    this.processWeight = 0.5,
    this.finalWeight = 0.5,
    this.directScore10,
    this.applyHalfRounding = false,
    this.sortOrder = 0,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String? courseCode;
  final int credits;
  final CourseInputMode inputMode;
  final double? processScore;
  final double? finalScore;
  final double processWeight;
  final double finalWeight;
  final double? directScore10;
  final bool applyHalfRounding;
  final int sortOrder;
  final DateTime updatedAt;

  bool get hasScore {
    return switch (inputMode) {
      CourseInputMode.component => processScore != null && finalScore != null,
      CourseInputMode.direct => directScore10 != null,
    };
  }

  bool get hasOnlyProcessScore =>
      inputMode == CourseInputMode.component &&
      processScore != null &&
      finalScore == null;

  bool get isWaitingForScore => !hasScore;

  String get weightRatioLabel {
    final int qt = (processWeight * 100).round();
    final int ck = (finalWeight * 100).round();
    return '$qt/$ck';
  }

  TermCourse copyWith({
    String? id,
    String? name,
    String? Function()? courseCode,
    int? credits,
    CourseInputMode? inputMode,
    double? Function()? processScore,
    double? Function()? finalScore,
    double? processWeight,
    double? finalWeight,
    double? Function()? directScore10,
    bool? applyHalfRounding,
    int? sortOrder,
    DateTime? updatedAt,
  }) {
    return TermCourse(
      id: id ?? this.id,
      name: name ?? this.name,
      courseCode: courseCode != null ? courseCode() : this.courseCode,
      credits: credits ?? this.credits,
      inputMode: inputMode ?? this.inputMode,
      processScore: processScore != null ? processScore() : this.processScore,
      finalScore: finalScore != null ? finalScore() : this.finalScore,
      processWeight: processWeight ?? this.processWeight,
      finalWeight: finalWeight ?? this.finalWeight,
      directScore10: directScore10 != null
          ? directScore10()
          : this.directScore10,
      applyHalfRounding: applyHalfRounding ?? this.applyHalfRounding,
      sortOrder: sortOrder ?? this.sortOrder,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TermCourse &&
        other.id == id &&
        other.name == name &&
        other.courseCode == courseCode &&
        other.credits == credits &&
        other.inputMode == inputMode &&
        other.processScore == processScore &&
        other.finalScore == finalScore &&
        other.processWeight == processWeight &&
        other.finalWeight == finalWeight &&
        other.directScore10 == directScore10 &&
        other.applyHalfRounding == applyHalfRounding &&
        other.sortOrder == sortOrder &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    courseCode,
    credits,
    inputMode,
    processScore,
    finalScore,
    processWeight,
    finalWeight,
    directScore10,
    applyHalfRounding,
    sortOrder,
    updatedAt,
  );
}
