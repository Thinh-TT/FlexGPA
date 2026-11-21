import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Context-aware data passed from Tabs 1 & 2 into FlexGPA Studio (Tab 3).
sealed class StudioPayload {
  const StudioPayload({
    required this.universityName,
    required this.semesterLabel,
    this.facultyName = '',
    this.maskedStudentId = '',
  });

  final String universityName;
  final String semesterLabel;
  final String facultyName;
  final String maskedStudentId;

  /// Representative GPA for rank calculations and hero callouts.
  double get representativeGpa;

  /// Gacha classification rank (SSR / SR / R / N) derived from representative GPA.
  GachaRank get gachaRank => GachaRank.fromGpa(representativeGpa);

  /// Default title for Receiptify and card headers.
  String get defaultCardTitle;

  /// Default template suggested for this source payload.
  StudioTemplateType get suggestedTemplate;

  /// Human-readable label of the source calculation.
  String get sourceBranchLabel;

  /// Creates a copy with updated header metadata (semesterLabel, facultyName, universityName).
  StudioPayload copyWithMetadata({
    String? universityName,
    String? semesterLabel,
    String? facultyName,
  });
}

/// Branch 1.1 handoff: next-semester target GPA & recommended grade plans.
class TargetStrategyPayload extends StudioPayload {
  const TargetStrategyPayload({
    required super.universityName,
    required super.semesterLabel,
    super.facultyName,
    super.maskedStudentId,
    required this.currentGpa,
    required this.targetGpa,
    required this.requiredTermGpa,
    required this.nextTermCredits,
    required this.feasibility,
    required this.recommendedPlans,
    this.scaleShortLabel,
    this.currentClassification,
    this.targetClassification,
  });

  final double currentGpa;
  final double targetGpa;
  final double requiredTermGpa;
  final int nextTermCredits;
  final StrategyFeasibility feasibility;
  final List<StrategyPlan> recommendedPlans;
  final String? scaleShortLabel;
  final GpaClassification? currentClassification;
  final GpaClassification? targetClassification;

  @override
  double get representativeGpa => targetGpa;

  @override
  String get defaultCardTitle => '★ HÓA ĐƠN ĐẶT CỌC MỤC TIÊU ★';

  @override
  StudioTemplateType get suggestedTemplate => StudioTemplateType.gachaQuest;

  @override
  String get sourceBranchLabel => 'Chiến lược kỳ tới';

  @override
  TargetStrategyPayload copyWithMetadata({
    String? universityName,
    String? semesterLabel,
    String? facultyName,
  }) {
    return TargetStrategyPayload(
      universityName: universityName ?? this.universityName,
      semesterLabel: semesterLabel ?? this.semesterLabel,
      facultyName: facultyName ?? this.facultyName,
      maskedStudentId: maskedStudentId,
      currentGpa: currentGpa,
      targetGpa: targetGpa,
      requiredTermGpa: requiredTermGpa,
      nextTermCredits: nextTermCredits,
      feasibility: feasibility,
      recommendedPlans: recommendedPlans,
      scaleShortLabel: scaleShortLabel,
      currentClassification: currentClassification,
      targetClassification: targetClassification,
    );
  }
}

/// Course snapshot for SemesterResultPayload in Studio.
class StudioCourseSnapshot {
  const StudioCourseSnapshot({
    required this.name,
    required this.credits,
    required this.weightLabel,
    required this.score10,
    required this.letterGrade,
    required this.gpa4,
  });

  final String name;
  final int credits;
  final String weightLabel;
  final double score10;
  final String letterGrade;
  final double gpa4;
}

/// Branch 1.2 handoff: live current-semester score breakdown & updated GPA.
class SemesterResultPayload extends StudioPayload {
  const SemesterResultPayload({
    required super.universityName,
    required super.semesterLabel,
    super.facultyName,
    super.maskedStudentId,
    required this.termGpa,
    required this.termCredits,
    required this.newCumulativeGpa,
    required this.deltaCumulativeGpa,
    required this.courses,
  });

  final double termGpa;
  final int termCredits;
  final double newCumulativeGpa;
  final double deltaCumulativeGpa;
  final List<StudioCourseSnapshot> courses;

  @override
  double get representativeGpa => termGpa;

  @override
  String get defaultCardTitle => '★ HÓA ĐƠN NHÂN PHẨM HỌC KỲ ★';

  @override
  StudioTemplateType get suggestedTemplate => StudioTemplateType.receiptify;

  @override
  String get sourceBranchLabel => 'Kết quả kỳ này';

  @override
  SemesterResultPayload copyWithMetadata({
    String? universityName,
    String? semesterLabel,
    String? facultyName,
  }) {
    return SemesterResultPayload(
      universityName: universityName ?? this.universityName,
      semesterLabel: semesterLabel ?? this.semesterLabel,
      facultyName: facultyName ?? this.facultyName,
      maskedStudentId: maskedStudentId,
      termGpa: termGpa,
      termCredits: termCredits,
      newCumulativeGpa: newCumulativeGpa,
      deltaCumulativeGpa: deltaCumulativeGpa,
      courses: courses,
    );
  }
}

/// Retake candidate snapshot for RetakeCampaignPayload in Studio.
class StudioRetakeSnapshot {
  const StudioRetakeSnapshot({
    required this.name,
    required this.credits,
    required this.currentLetter,
    required this.currentGpa4,
    required this.targetLetter,
    required this.targetGpa4,
    required this.deltaGpa,
  });

  final String name;
  final int credits;
  final String currentLetter;
  final double currentGpa4;
  final String targetLetter;
  final double targetGpa4;
  final double deltaGpa;
}

/// Branch 2 handoff: D/D+ retake priority campaign & projected GPA gain.
class RetakeCampaignPayload extends StudioPayload {
  const RetakeCampaignPayload({
    required super.universityName,
    required super.semesterLabel,
    super.facultyName,
    super.maskedStudentId,
    required this.currentGpa,
    required this.projectedGpa,
    required this.totalDeltaGpa,
    required this.retakeItems,
  });

  final double currentGpa;
  final double projectedGpa;
  final double totalDeltaGpa;
  final List<StudioRetakeSnapshot> retakeItems;

  @override
  double get representativeGpa => projectedGpa;

  @override
  String get defaultCardTitle => '★ HÓA ĐƠN CHIẾN DỊCH GỠ ĐIỂM ★';

  @override
  StudioTemplateType get suggestedTemplate => StudioTemplateType.gpaWrapped;

  @override
  String get sourceBranchLabel => 'Học cải thiện';

  @override
  RetakeCampaignPayload copyWithMetadata({
    String? universityName,
    String? semesterLabel,
    String? facultyName,
  }) {
    return RetakeCampaignPayload(
      universityName: universityName ?? this.universityName,
      semesterLabel: semesterLabel ?? this.semesterLabel,
      facultyName: facultyName ?? this.facultyName,
      maskedStudentId: maskedStudentId,
      currentGpa: currentGpa,
      projectedGpa: projectedGpa,
      totalDeltaGpa: totalDeltaGpa,
      retakeItems: retakeItems,
    );
  }
}

/// Holds the active handoff [StudioPayload] consumed by FlexGPA Studio.
class StudioPayloadNotifier extends Notifier<StudioPayload?> {
  @override
  StudioPayload? build() => null;

  void setPayload(StudioPayload payload) {
    state = payload;
  }

  void clearPayload() {
    state = null;
  }
}

final studioPayloadProvider =
    NotifierProvider<StudioPayloadNotifier, StudioPayload?>(
      StudioPayloadNotifier.new,
    );
