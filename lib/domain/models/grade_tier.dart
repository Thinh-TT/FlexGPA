/// Academic pass classification for a grading tier.
enum GradePassStatus {
  pass('pass', 'Đạt'),
  conditionalPass('conditionalPass', 'Đạt có ĐK'),
  fail('fail', 'Không đạt');

  const GradePassStatus(this.storageKey, this.labelVi);

  final String storageKey;
  final String labelVi;

  bool get isPassing => this != GradePassStatus.fail;
  bool get isConditionalPass => this == GradePassStatus.conditionalPass;
  bool get isFail => this == GradePassStatus.fail;

  static GradePassStatus fromStorageKey(String raw) {
    return switch (raw) {
      'pass' => GradePassStatus.pass,
      'conditionalPass' => GradePassStatus.conditionalPass,
      'fail' => GradePassStatus.fail,
      _ => GradePassStatus.fail,
    };
  }
}

/// A single grade tier mapping a 10-point score interval to a letter grade and 4.0 GPA.
class GradeTier {
  const GradeTier({
    required this.letter,
    required this.minScore10,
    required this.maxScore10,
    required this.gpa4,
    required this.status,
    required this.classificationLabel,
  });

  final String letter;
  final double minScore10;
  final double maxScore10;
  final double gpa4;
  final GradePassStatus status;
  final String classificationLabel;

  bool get isPassing => status.isPassing;
  bool get isConditionalPass => status.isConditionalPass;
  bool get isFail => status.isFail;

  String get scoreRangeLabel =>
      '${minScore10.toStringAsFixed(1)} – ${maxScore10.toStringAsFixed(1)}';

  GradeTier copyWith({
    String? letter,
    double? minScore10,
    double? maxScore10,
    double? gpa4,
    GradePassStatus? status,
    String? classificationLabel,
  }) {
    return GradeTier(
      letter: letter ?? this.letter,
      minScore10: minScore10 ?? this.minScore10,
      maxScore10: maxScore10 ?? this.maxScore10,
      gpa4: gpa4 ?? this.gpa4,
      status: status ?? this.status,
      classificationLabel: classificationLabel ?? this.classificationLabel,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GradeTier &&
        other.letter == letter &&
        other.minScore10 == minScore10 &&
        other.maxScore10 == maxScore10 &&
        other.gpa4 == gpa4 &&
        other.status == status &&
        other.classificationLabel == classificationLabel;
  }

  @override
  int get hashCode => Object.hash(
    letter,
    minScore10,
    maxScore10,
    gpa4,
    status,
    classificationLabel,
  );

  @override
  String toString() =>
      'GradeTier($letter: $minScore10-$maxScore10 => $gpa4, ${status.storageKey})';
}
