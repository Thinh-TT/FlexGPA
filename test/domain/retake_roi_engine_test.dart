import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/engines/retake_roi_engine.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/retake_course.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 20);

  group('RetakeRoiEngine', () {
    test('matches Spec §4 formula on CTDL&GT (4 TC, D -> B+) and Toán rời rạc (3 TC, D+ -> B+)', () {
      final RetakeCourse ctdl = RetakeCourse(
        id: 'r1',
        name: 'Cấu trúc dữ liệu & Giải thuật',
        courseCode: 'CNT104',
        credits: 4,
        currentScore10: 4.5,
        currentLetter: 'D',
        currentGpa4: 1.0,
        targetLetter: 'B+',
        targetGpa4: 3.5,
        isPlanned: true,
        updatedAt: now,
      );
      final RetakeCourse toanRoiRac = RetakeCourse(
        id: 'r2',
        name: 'Toán rời rạc',
        courseCode: 'TOA102',
        credits: 3,
        currentScore10: 5.0,
        currentLetter: 'D+',
        currentGpa4: 1.5,
        targetLetter: 'B+',
        targetGpa4: 3.5,
        isPlanned: true,
        updatedAt: now,
      );

      final RetakeCampaignSummary summary = RetakeRoiEngine.analyze(
        courses: <RetakeCourse>[toanRoiRac, ctdl],
        accumulatedCredits: 85,
        currentGpa: 3.15,
        scale: PresetGradingScales.hutech,
      );

      expect(summary.rankedCourses.length, 2);
      // Rank 1 must be CTDL & GT: 4 * (3.5 - 1.0) / 85 = 10 / 85 = 0.117647
      expect(summary.rankedCourses[0].course.id, 'r1');
      expect(summary.rankedCourses[0].rank, 1);
      expect(summary.rankedCourses[0].deltaGpa, closeTo(10.0 / 85.0, 1e-6));
      expect(summary.rankedCourses[0].projectedCumulativeGpa, 3.27);

      // Rank 2 must be Toán rời rạc: 3 * (3.5 - 1.5) / 85 = 6 / 85 = 0.070588
      expect(summary.rankedCourses[1].course.id, 'r2');
      expect(summary.rankedCourses[1].rank, 2);
      expect(summary.rankedCourses[1].deltaGpa, closeTo(6.0 / 85.0, 1e-6));
      expect(summary.rankedCourses[1].projectedCumulativeGpa, 3.22);

      // Combined planned summary: +0.188 -> 3.15 + 0.188 = 3.338 -> 3.34 (Giỏi)
      expect(summary.plannedCourseCount, 2);
      expect(summary.totalRetakeCredits, 7);
      expect(summary.totalDeltaGpa, closeTo(16.0 / 85.0, 1e-6));
      expect(summary.projectedCumulativeGpa, 3.34);
      expect(summary.projectedClassification, GpaClassification.veryGood);
    });

    test('prioritizes conditionalPass (D/D+) and fail (F) over C/C+ regardless of credits', () {
      final RetakeCourse bigC = RetakeCourse(
        id: 'c_big',
        name: 'Đồ án lớn',
        credits: 6,
        currentScore10: 5.8,
        currentLetter: 'C',
        currentGpa4: 2.0,
        targetLetter: 'A',
        targetGpa4: 4.0, // 6 * 2.0 / 85 = 0.141
        isPlanned: false,
        updatedAt: now,
      );
      final RetakeCourse smallD = RetakeCourse(
        id: 'd_small',
        name: 'Môn D 3 TC',
        credits: 3,
        currentScore10: 4.2,
        currentLetter: 'D',
        currentGpa4: 1.0,
        targetLetter: 'B+',
        targetGpa4: 3.5, // 3 * 2.5 / 85 = 0.088
        isPlanned: true,
        updatedAt: now,
      );

      final RetakeCampaignSummary summary = RetakeRoiEngine.analyze(
        courses: <RetakeCourse>[bigC, smallD],
        accumulatedCredits: 85,
        currentGpa: 3.00,
        scale: PresetGradingScales.hutech,
      );

      expect(summary.rankedCourses[0].course.id, 'd_small');
      expect(summary.rankedCourses[0].isPriorityConditionalOrFail, isTrue);
      expect(summary.rankedCourses[1].course.id, 'c_big');
      expect(summary.rankedCourses[1].isPriorityConditionalOrFail, isFalse);

      // Only planned courses contribute to planned summary
      expect(summary.plannedCourseCount, 1);
      expect(summary.totalRetakeCredits, 3);
    });

    test('handles edge cases: C_acc == 0 and targetGpa4 <= currentGpa4', () {
      final RetakeCourse noGain = RetakeCourse(
        id: 'ng',
        name: 'Môn C',
        credits: 3,
        currentLetter: 'B',
        currentGpa4: 3.0,
        targetLetter: 'C',
        targetGpa4: 2.0,
        isPlanned: true,
        updatedAt: now,
      );

      expect(
        RetakeRoiEngine.calculateCourseDeltaGpa(
          course: noGain,
          accumulatedCredits: 85,
        ),
        0.0,
      );

      final RetakeCourse normal = RetakeCourse(
        id: 'ok',
        name: 'Môn D',
        credits: 4,
        currentLetter: 'D',
        currentGpa4: 1.0,
        targetLetter: 'A',
        targetGpa4: 4.0,
        isPlanned: true,
        updatedAt: now,
      );

      final RetakeCampaignSummary zeroAccSummary = RetakeRoiEngine.analyze(
        courses: <RetakeCourse>[normal, noGain],
        accumulatedCredits: 0,
        currentGpa: 0.0,
      );
      expect(zeroAccSummary.totalDeltaGpa, 0.0);
      expect(zeroAccSummary.projectedCumulativeGpa, 0.0);
      for (final RetakeRoiResult item in zeroAccSummary.rankedCourses) {
        expect(item.deltaGpa, 0.0);
        expect(item.roiPerCredit, 0.0);
      }
    });
  });
}
