import 'package:flexgpa/domain/engines/hot_calc_engine.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/engines/retake_roi_engine.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/quick_profile.dart';
import 'package:flexgpa/domain/models/retake_course.dart';
import 'package:flexgpa/domain/models/term_course.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_payload.dart';
import 'package:flexgpa/features/hot_calc_retake/domain/hot_calc_studio_mappers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 20);

  group('HotCalcStudioMappers', () {
    test('toSemesterResultPayload maps scored courses and keeps university blank if unselected', () {
      const QuickProfile profile = QuickProfile(
        accumulatedCredits: 85,
        currentGpa: 3.15,
        semesterLabel: 'HK 2026.1',
        universityDisplayName: '',
        facultyName: 'CNTT',
        maskedStudentId: '2211****01',
      );

      final List<TermCourse> courses = <TermCourse>[
        TermCourse(
          id: 'c1',
          name: 'Lập trình trên thiết bị di động',
          credits: 3,
          inputMode: CourseInputMode.component,
          processScore: 8.5,
          finalScore: 7.5,
          processWeight: 0.5,
          finalWeight: 0.5,
          applyHalfRounding: true,
          updatedAt: now,
        ),
        TermCourse(
          id: 'c2',
          name: 'Cơ sở dữ liệu',
          credits: 4,
          inputMode: CourseInputMode.direct,
          directScore10: 8.8,
          updatedAt: now,
        ),
        TermCourse(
          id: 'c3',
          name: 'Môn chưa có điểm CK',
          credits: 3,
          inputMode: CourseInputMode.component,
          processScore: 8.0,
          finalScore: null,
          updatedAt: now,
        ),
      ];

      final SemesterCalculationResult sem = HotCalcEngine.calculateSemester(
        courses: courses,
        scale: PresetGradingScales.hutech,
        accumulatedCredits: 85,
        currentGpa: 3.15,
      );

      final SemesterResultPayload payload =
          HotCalcStudioMappers.toSemesterResultPayload(
            profile: profile,
            semesterResult: sem,
            activeScale: PresetGradingScales.hutech,
          );

      expect(payload.universityName, 'HUTECH');
      expect(payload.semesterLabel, 'HK 2026.1');
      expect(payload.facultyName, 'CNTT');
      expect(payload.maskedStudentId, '2211****01');
      expect(payload.termGpa, 3.79);
      expect(payload.termCredits, 7);
      expect(payload.newCumulativeGpa, 3.20);
      expect(payload.deltaCumulativeGpa, 0.05);
      expect(payload.courses.length, 2);
      expect(payload.courses[0].weightLabel, '50/50');
      expect(payload.courses[0].letterGrade, 'B+');
      expect(payload.courses[1].weightLabel, 'Nhập thẳng');
      expect(payload.courses[1].letterGrade, 'A');

      // When activeScale is null and profile name is empty, never hardcode HUTECH.
      final SemesterResultPayload blankUniPayload =
          HotCalcStudioMappers.toSemesterResultPayload(
            profile: profile,
            semesterResult: sem,
            activeScale: null,
          );
      expect(blankUniPayload.universityName, '');
    });

    test('toRetakeCampaignPayload prioritizes planned courses and falls back to top ranked when none planned', () {
      const QuickProfile profile = QuickProfile(
        accumulatedCredits: 85,
        currentGpa: 3.15,
        semesterLabel: 'HK 2026.1',
        universityDisplayName: 'UEH',
      );

      final RetakeCourse ctdl = RetakeCourse(
        id: 'r1',
        name: 'Cấu trúc dữ liệu & Giải thuật',
        credits: 4,
        currentScore10: 4.5,
        currentLetter: 'D',
        currentGpa4: 1.0,
        targetLetter: 'B+',
        targetGpa4: 3.5,
        isPlanned: false,
        updatedAt: now,
      );
      final RetakeCourse toan = RetakeCourse(
        id: 'r2',
        name: 'Toán rời rạc',
        credits: 3,
        currentScore10: 5.0,
        currentLetter: 'D+',
        currentGpa4: 1.5,
        targetLetter: 'B+',
        targetGpa4: 3.5,
        isPlanned: false,
        updatedAt: now,
      );

      // Case 1: None planned -> fallback includes ranked top items
      final RetakeCampaignSummary unplannedSummary = RetakeRoiEngine.analyze(
        courses: <RetakeCourse>[ctdl, toan],
        accumulatedCredits: 85,
        currentGpa: 3.15,
        scale: PresetGradingScales.hutech,
      );
      final RetakeCampaignPayload fallbackPayload =
          HotCalcStudioMappers.toRetakeCampaignPayload(
            profile: profile,
            summary: unplannedSummary,
            activeScale: PresetGradingScales.hutech,
          );
      expect(fallbackPayload.universityName, 'UEH');
      expect(fallbackPayload.retakeItems.length, 2);
      expect(fallbackPayload.projectedGpa, 3.34);

      // Case 2: Only r1 planned -> uses only r1
      final RetakeCampaignSummary plannedSummary = RetakeRoiEngine.analyze(
        courses: <RetakeCourse>[ctdl.copyWith(isPlanned: true), toan],
        accumulatedCredits: 85,
        currentGpa: 3.15,
        scale: PresetGradingScales.hutech,
      );
      final RetakeCampaignPayload plannedPayload =
          HotCalcStudioMappers.toRetakeCampaignPayload(
            profile: profile,
            summary: plannedSummary,
            activeScale: PresetGradingScales.hutech,
          );
      expect(plannedPayload.retakeItems.length, 1);
      expect(plannedPayload.retakeItems.first.name, 'Cấu trúc dữ liệu & Giải thuật');
      expect(plannedPayload.projectedGpa, 3.27);
    });
  });
}
