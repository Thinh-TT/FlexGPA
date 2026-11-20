import 'dart:convert';

/// Fast-Track 4 core academic metrics + target GPA + Studio display metadata.
class QuickProfile {
  const QuickProfile({
    this.totalProgramCredits = 135,
    this.accumulatedCredits = 85,
    this.currentGpa = 3.15,
    this.nextTermCredits = 18,
    this.targetGpa = 3.25,
    this.semesterLabel = 'HK 2026.1',
    this.universityDisplayName = '',
    this.facultyName = '',
    this.maskedStudentId = '',
  });

  const QuickProfile.initial() : this();

  final int totalProgramCredits;
  final int accumulatedCredits;
  final double currentGpa;
  final int nextTermCredits;
  final double targetGpa;
  final String semesterLabel;
  final String universityDisplayName;
  final String facultyName;
  final String maskedStudentId;

  double get completionProgress {
    if (totalProgramCredits <= 0) return 0.0;
    return (accumulatedCredits / totalProgramCredits).clamp(0.0, 1.0);
  }

  int get completionPercent => (completionProgress * 100).round();

  int get remainingCredits =>
      (totalProgramCredits - accumulatedCredits).clamp(0, totalProgramCredits);

  QuickProfile copyWith({
    int? totalProgramCredits,
    int? accumulatedCredits,
    double? currentGpa,
    int? nextTermCredits,
    double? targetGpa,
    String? semesterLabel,
    String? universityDisplayName,
    String? facultyName,
    String? maskedStudentId,
  }) {
    return QuickProfile(
      totalProgramCredits: totalProgramCredits ?? this.totalProgramCredits,
      accumulatedCredits: accumulatedCredits ?? this.accumulatedCredits,
      currentGpa: currentGpa ?? this.currentGpa,
      nextTermCredits: nextTermCredits ?? this.nextTermCredits,
      targetGpa: targetGpa ?? this.targetGpa,
      semesterLabel: semesterLabel ?? this.semesterLabel,
      universityDisplayName:
          universityDisplayName ?? this.universityDisplayName,
      facultyName: facultyName ?? this.facultyName,
      maskedStudentId: maskedStudentId ?? this.maskedStudentId,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'totalProgramCredits': totalProgramCredits,
      'accumulatedCredits': accumulatedCredits,
      'currentGpa': currentGpa,
      'nextTermCredits': nextTermCredits,
      'targetGpa': targetGpa,
      'semesterLabel': semesterLabel,
      'universityDisplayName': universityDisplayName,
      'facultyName': facultyName,
      'maskedStudentId': maskedStudentId,
    };
  }

  String toJsonString() => jsonEncode(toJson());

  factory QuickProfile.fromJson(Map<String, dynamic> json) {
    return QuickProfile(
      totalProgramCredits:
          _parseInt(json['totalProgramCredits']) ?? 135,
      accumulatedCredits:
          _parseInt(json['accumulatedCredits']) ?? 85,
      currentGpa:
          (_parseDouble(json['currentGpa']) ?? 3.15).clamp(0.0, 4.0),
      nextTermCredits:
          (_parseInt(json['nextTermCredits']) ?? 18).clamp(1, 40),
      targetGpa:
          (_parseDouble(json['targetGpa']) ?? 3.25).clamp(0.0, 4.0),
      semesterLabel:
          json['semesterLabel'] as String? ?? 'HK 2026.1',
      universityDisplayName:
          json['universityDisplayName'] as String? ?? '',
      facultyName: json['facultyName'] as String? ?? '',
      maskedStudentId: json['maskedStudentId'] as String? ?? '',
    );
  }

  static QuickProfile fromJsonString(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return const QuickProfile.initial();
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return QuickProfile.fromJson(decoded);
      }
      if (decoded is Map) {
        return QuickProfile.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      // Fallback safely to initial values on malformed persisted JSON.
    }
    return const QuickProfile.initial();
  }

  static int? _parseInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static double? _parseDouble(Object? value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is QuickProfile &&
        other.totalProgramCredits == totalProgramCredits &&
        other.accumulatedCredits == accumulatedCredits &&
        other.currentGpa == currentGpa &&
        other.nextTermCredits == nextTermCredits &&
        other.targetGpa == targetGpa &&
        other.semesterLabel == semesterLabel &&
        other.universityDisplayName == universityDisplayName &&
        other.facultyName == facultyName &&
        other.maskedStudentId == maskedStudentId;
  }

  @override
  int get hashCode => Object.hash(
    totalProgramCredits,
    accumulatedCredits,
    currentGpa,
    nextTermCredits,
    targetGpa,
    semesterLabel,
    universityDisplayName,
    facultyName,
    maskedStudentId,
  );
}
