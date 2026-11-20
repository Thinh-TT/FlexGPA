import 'package:flexgpa/domain/models/grade_tier.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';

/// Built-in Vietnamese university grading scale presets (5 presets + custom ID).
abstract final class PresetGradingScales {
  static const String hutechId = 'hutech';
  static const String standardPlusId = 'standard_plus';
  static const String aPlus37Id = 'a_plus_37';
  static const String uehId = 'ueh';
  static const String basic5Id = 'basic_5';
  static const String customId = 'custom';

  /// Preset 1: HUTECH (Điều 15 Tín chỉ • Đề xuất 50/50 • Làm tròn 0.5).
  static const GradingScale hutech = GradingScale(
    id: hutechId,
    name: 'ĐH Công nghệ TP.HCM (HUTECH)',
    shortLabel: 'HUTECH (Điều 15)',
    subtitle: 'Điều 15 Tín chỉ • Đạt từ 4.0 (D) • Làm tròn 0.5',
    displayUniversityName: 'HUTECH',
    defaultProcessWeight: 0.5,
    roundToHalf: true,
    tiers: <GradeTier>[
      GradeTier(
        letter: 'A',
        minScore10: 8.5,
        maxScore10: 10.0,
        gpa4: 4.0,
        status: GradePassStatus.pass,
        classificationLabel: 'Giỏi',
      ),
      GradeTier(
        letter: 'B+',
        minScore10: 7.8,
        maxScore10: 8.4,
        gpa4: 3.5,
        status: GradePassStatus.pass,
        classificationLabel: 'Khá',
      ),
      GradeTier(
        letter: 'B',
        minScore10: 7.0,
        maxScore10: 7.7,
        gpa4: 3.0,
        status: GradePassStatus.pass,
        classificationLabel: 'Khá',
      ),
      GradeTier(
        letter: 'C+',
        minScore10: 6.3,
        maxScore10: 6.9,
        gpa4: 2.5,
        status: GradePassStatus.pass,
        classificationLabel: 'Trung bình',
      ),
      GradeTier(
        letter: 'C',
        minScore10: 5.5,
        maxScore10: 6.2,
        gpa4: 2.0,
        status: GradePassStatus.pass,
        classificationLabel: 'Trung bình',
      ),
      GradeTier(
        letter: 'D+',
        minScore10: 4.8,
        maxScore10: 5.4,
        gpa4: 1.5,
        status: GradePassStatus.conditionalPass,
        classificationLabel: 'Trung bình yếu',
      ),
      GradeTier(
        letter: 'D',
        minScore10: 4.0,
        maxScore10: 4.7,
        gpa4: 1.0,
        status: GradePassStatus.conditionalPass,
        classificationLabel: 'Trung bình yếu',
      ),
      GradeTier(
        letter: 'F+',
        minScore10: 3.0,
        maxScore10: 3.9,
        gpa4: 0.5,
        status: GradePassStatus.fail,
        classificationLabel: 'Kém',
      ),
      GradeTier(
        letter: 'F',
        minScore10: 0.0,
        maxScore10: 2.9,
        gpa4: 0.0,
        status: GradePassStatus.fail,
        classificationLabel: 'Kém',
      ),
    ],
  );

  /// Preset 2: Nhóm Thang Cộng Chuẩn (IUH / HUIT / VLU / HUST / NEU / PTIT).
  static const GradingScale standardPlus = GradingScale(
    id: standardPlusId,
    name: 'Nhóm Thang Cộng Chuẩn (IUH / HUIT / VLU / HUST / NEU / PTIT)',
    shortLabel: 'IUH / HUIT / VLU',
    subtitle: 'Mốc chuẩn 8.0 / 6.5 / 5.0 • Đạt từ 4.0 (D)',
    displayUniversityName: 'IUH / HUIT / VLU / HUST / NEU / PTIT',
    defaultProcessWeight: 0.4,
    roundToHalf: false,
    tiers: <GradeTier>[
      GradeTier(
        letter: 'A',
        minScore10: 8.5,
        maxScore10: 10.0,
        gpa4: 4.0,
        status: GradePassStatus.pass,
        classificationLabel: 'Giỏi',
      ),
      GradeTier(
        letter: 'B+',
        minScore10: 8.0,
        maxScore10: 8.4,
        gpa4: 3.5,
        status: GradePassStatus.pass,
        classificationLabel: 'Khá giỏi',
      ),
      GradeTier(
        letter: 'B',
        minScore10: 7.0,
        maxScore10: 7.9,
        gpa4: 3.0,
        status: GradePassStatus.pass,
        classificationLabel: 'Khá',
      ),
      GradeTier(
        letter: 'C+',
        minScore10: 6.5,
        maxScore10: 6.9,
        gpa4: 2.5,
        status: GradePassStatus.pass,
        classificationLabel: 'Trung bình khá',
      ),
      GradeTier(
        letter: 'C',
        minScore10: 5.5,
        maxScore10: 6.4,
        gpa4: 2.0,
        status: GradePassStatus.pass,
        classificationLabel: 'Trung bình',
      ),
      GradeTier(
        letter: 'D+',
        minScore10: 5.0,
        maxScore10: 5.4,
        gpa4: 1.5,
        status: GradePassStatus.conditionalPass,
        classificationLabel: 'Trung bình yếu',
      ),
      GradeTier(
        letter: 'D',
        minScore10: 4.0,
        maxScore10: 4.9,
        gpa4: 1.0,
        status: GradePassStatus.conditionalPass,
        classificationLabel: 'Trung bình yếu',
      ),
      GradeTier(
        letter: 'F',
        minScore10: 0.0,
        maxScore10: 3.9,
        gpa4: 0.0,
        status: GradePassStatus.fail,
        classificationLabel: 'Kém',
      ),
    ],
  );

  /// Preset 3: Nhóm Có A+ & A = 3.7 (HCMUTE / VNU / CTU).
  static const GradingScale aPlus37 = GradingScale(
    id: aPlus37Id,
    name: 'Nhóm Có A+ & A = 3.7 (HCMUTE / VNU / CTU)',
    shortLabel: 'HCMUTE / VNU (Có A+)',
    subtitle: 'Có bậc A+ (4.0) & A (3.7) • Đạt từ 4.0 (D)',
    displayUniversityName: 'HCMUTE / VNU / CTU',
    defaultProcessWeight: 0.4,
    roundToHalf: false,
    tiers: <GradeTier>[
      GradeTier(
        letter: 'A+',
        minScore10: 9.0,
        maxScore10: 10.0,
        gpa4: 4.0,
        status: GradePassStatus.pass,
        classificationLabel: 'Xuất sắc',
      ),
      GradeTier(
        letter: 'A',
        minScore10: 8.5,
        maxScore10: 8.9,
        gpa4: 3.7,
        status: GradePassStatus.pass,
        classificationLabel: 'Giỏi',
      ),
      GradeTier(
        letter: 'B+',
        minScore10: 8.0,
        maxScore10: 8.4,
        gpa4: 3.5,
        status: GradePassStatus.pass,
        classificationLabel: 'Khá giỏi',
      ),
      GradeTier(
        letter: 'B',
        minScore10: 7.0,
        maxScore10: 7.9,
        gpa4: 3.0,
        status: GradePassStatus.pass,
        classificationLabel: 'Khá',
      ),
      GradeTier(
        letter: 'C+',
        minScore10: 6.5,
        maxScore10: 6.9,
        gpa4: 2.5,
        status: GradePassStatus.pass,
        classificationLabel: 'Trung bình khá',
      ),
      GradeTier(
        letter: 'C',
        minScore10: 5.5,
        maxScore10: 6.4,
        gpa4: 2.0,
        status: GradePassStatus.pass,
        classificationLabel: 'Trung bình',
      ),
      GradeTier(
        letter: 'D+',
        minScore10: 5.0,
        maxScore10: 5.4,
        gpa4: 1.5,
        status: GradePassStatus.conditionalPass,
        classificationLabel: 'Trung bình yếu',
      ),
      GradeTier(
        letter: 'D',
        minScore10: 4.0,
        maxScore10: 4.9,
        gpa4: 1.0,
        status: GradePassStatus.conditionalPass,
        classificationLabel: 'Trung bình yếu',
      ),
      GradeTier(
        letter: 'F',
        minScore10: 0.0,
        maxScore10: 3.9,
        gpa4: 0.0,
        status: GradePassStatus.fail,
        classificationLabel: 'Kém',
      ),
    ],
  );

  /// Preset 4: ĐH Kinh tế TP.HCM (UEH – Khóa mới, qua môn >= 5.0).
  static const GradingScale ueh = GradingScale(
    id: uehId,
    name: 'ĐH Kinh tế TP.HCM (UEH – Khóa mới)',
    shortLabel: 'UEH (Qua môn ≥ 5.0)',
    subtitle: 'Qua môn ≥ 5.0 (D+) • D (1.0) & F+ (0.5) tính Không đạt',
    displayUniversityName: 'UEH',
    defaultProcessWeight: 0.4,
    roundToHalf: false,
    tiers: <GradeTier>[
      GradeTier(
        letter: 'A+',
        minScore10: 9.0,
        maxScore10: 10.0,
        gpa4: 4.0,
        status: GradePassStatus.pass,
        classificationLabel: 'Xuất sắc',
      ),
      GradeTier(
        letter: 'A',
        minScore10: 8.5,
        maxScore10: 8.9,
        gpa4: 3.7,
        status: GradePassStatus.pass,
        classificationLabel: 'Giỏi',
      ),
      GradeTier(
        letter: 'B+',
        minScore10: 8.0,
        maxScore10: 8.4,
        gpa4: 3.5,
        status: GradePassStatus.pass,
        classificationLabel: 'Khá giỏi',
      ),
      GradeTier(
        letter: 'B',
        minScore10: 7.0,
        maxScore10: 7.9,
        gpa4: 3.0,
        status: GradePassStatus.pass,
        classificationLabel: 'Khá',
      ),
      GradeTier(
        letter: 'C+',
        minScore10: 6.5,
        maxScore10: 6.9,
        gpa4: 2.5,
        status: GradePassStatus.pass,
        classificationLabel: 'Trung bình khá',
      ),
      GradeTier(
        letter: 'C',
        minScore10: 5.5,
        maxScore10: 6.4,
        gpa4: 2.0,
        status: GradePassStatus.pass,
        classificationLabel: 'Trung bình',
      ),
      GradeTier(
        letter: 'D+',
        minScore10: 5.0,
        maxScore10: 5.4,
        gpa4: 1.5,
        status: GradePassStatus.conditionalPass,
        classificationLabel: 'Trung bình yếu',
      ),
      GradeTier(
        letter: 'D',
        minScore10: 4.0,
        maxScore10: 4.9,
        gpa4: 1.0,
        status: GradePassStatus.fail,
        classificationLabel: 'Không đạt',
      ),
      GradeTier(
        letter: 'F+',
        minScore10: 3.0,
        maxScore10: 3.9,
        gpa4: 0.5,
        status: GradePassStatus.fail,
        classificationLabel: 'Kém',
      ),
      GradeTier(
        letter: 'F',
        minScore10: 0.0,
        maxScore10: 2.9,
        gpa4: 0.0,
        status: GradePassStatus.fail,
        classificationLabel: 'Kém',
      ),
    ],
  );

  /// Preset 5: Khung 5 mức cơ bản Bộ GD&ĐT (ĐHQG-HCM / TDTU).
  static const GradingScale basic5 = GradingScale(
    id: basic5Id,
    name: 'Khung 5 Mức Cơ Bản Bộ GD&ĐT (ĐHQG-HCM / TDTU)',
    shortLabel: 'ĐHQG-HCM / TDTU',
    subtitle: 'Khung 5 mức chuẩn không dấu + • Đạt từ 4.0 (D)',
    displayUniversityName: 'ĐHQG-HCM / TDTU',
    defaultProcessWeight: 0.3,
    roundToHalf: false,
    tiers: <GradeTier>[
      GradeTier(
        letter: 'A',
        minScore10: 8.5,
        maxScore10: 10.0,
        gpa4: 4.0,
        status: GradePassStatus.pass,
        classificationLabel: 'Giỏi',
      ),
      GradeTier(
        letter: 'B',
        minScore10: 7.0,
        maxScore10: 8.4,
        gpa4: 3.0,
        status: GradePassStatus.pass,
        classificationLabel: 'Khá',
      ),
      GradeTier(
        letter: 'C',
        minScore10: 5.5,
        maxScore10: 6.9,
        gpa4: 2.0,
        status: GradePassStatus.pass,
        classificationLabel: 'Trung bình',
      ),
      GradeTier(
        letter: 'D',
        minScore10: 4.0,
        maxScore10: 5.4,
        gpa4: 1.0,
        status: GradePassStatus.conditionalPass,
        classificationLabel: 'Trung bình yếu',
      ),
      GradeTier(
        letter: 'F',
        minScore10: 0.0,
        maxScore10: 3.9,
        gpa4: 0.0,
        status: GradePassStatus.fail,
        classificationLabel: 'Kém',
      ),
    ],
  );

  /// All 5 built-in presets presented equally (no pre-selected default).
  static const List<GradingScale> allPresets = <GradingScale>[
    hutech,
    standardPlus,
    aPlus37,
    ueh,
    basic5,
  ];

  /// Returns matching built-in preset by [id], or `null` when unselected/custom.
  static GradingScale? findPresetById(String? id) {
    if (id == null) return null;
    for (final GradingScale scale in allPresets) {
      if (scale.id == id) return scale;
    }
    return null;
  }

  /// Creates an editable starter template for Preset 6 Custom Scale.
  static GradingScale createCustomTemplate({GradingScale? basePreset}) {
    final GradingScale source = basePreset ?? standardPlus;
    return GradingScale(
      id: customId,
      name: 'Thang điểm tùy chỉnh',
      shortLabel: 'Tùy chỉnh (Custom)',
      subtitle: 'Thang điểm riêng do bạn thiết lập',
      displayUniversityName: 'Thang điểm tùy chỉnh',
      tiers: List<GradeTier>.of(source.tiers),
      defaultProcessWeight: source.defaultProcessWeight,
      roundToHalf: source.roundToHalf,
      isCustom: true,
    );
  }
}
