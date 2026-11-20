import 'package:flexgpa/domain/engines/hot_calc_engine.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/term_course.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 20);

  group('HotCalcEngine course score modes', () {
    test('calculates 50/50 component mode with optional 0.5 rounding', () {
      final TermCourse course = TermCourse(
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
      );

      final CourseScoreResult result = HotCalcEngine.calculateCourse(
        course: course,
        scale: PresetGradingScales.hutech,
      );

      expect(result.hasFinalGrade, isTrue);
      expect(result.finalScore10, 8.0);
      expect(result.gradeTier?.letter, 'B+');
      expect(result.gradeTier?.gpa4, 3.5);

      // Verify 0.5 rounding rounds 7.25 -> 7.5 and 7.74 -> 7.5
      final TermCourse roundedCourse = course.copyWith(
        processScore: () => 7.25,
        finalScore: () => 7.74,
      );
      final CourseScoreResult roundedRes = HotCalcEngine.calculateCourse(
        course: roundedCourse,
        scale: PresetGradingScales.hutech,
      );
      expect(roundedRes.effectiveProcessScore, 7.5);
      expect(roundedRes.effectiveFinalScore, 7.5);
      expect(roundedRes.finalScore10, 7.5);
      expect(roundedRes.gradeTier?.letter, 'B');
    });

    test('calculates 30/70 and 40/60 component modes without 0.5 rounding', () {
      // 7.7 * 0.4 + 7.8 * 0.6 = 7.76 -> rounds to 7.8 (B+ on HUTECH)
      final TermCourse course4060 = TermCourse(
        id: 'c2',
        name: 'Bảo mật thông tin',
        credits: 3,
        inputMode: CourseInputMode.component,
        processScore: 7.7,
        finalScore: 7.8,
        processWeight: 0.4,
        finalWeight: 0.6,
        applyHalfRounding: false,
        updatedAt: now,
      );

      final CourseScoreResult res4060 = HotCalcEngine.calculateCourse(
        course: course4060,
        scale: PresetGradingScales.hutech,
      );
      expect(res4060.finalScore10, 7.8);
      expect(res4060.gradeTier?.letter, 'B+');

      // 30/70: 7.0 * 0.3 + 9.0 * 0.7 = 2.1 + 6.3 = 8.4 -> B+ on standardPlus
      final TermCourse course3070 = TermCourse(
        id: 'c3',
        name: 'Giải tích',
        credits: 3,
        inputMode: CourseInputMode.component,
        processScore: 7.0,
        finalScore: 9.0,
        processWeight: 0.3,
        finalWeight: 0.7,
        applyHalfRounding: false,
        updatedAt: now,
      );
      final CourseScoreResult res3070 = HotCalcEngine.calculateCourse(
        course: course3070,
        scale: PresetGradingScales.standardPlus,
      );
      expect(res3070.finalScore10, 8.4);
      expect(res3070.gradeTier?.letter, 'B+');
    });

    test('calculates direct 10-point score mode and flags final < 3.0', () {
      final TermCourse directCourse = TermCourse(
        id: 'c4',
        name: 'Cơ sở dữ liệu',
        credits: 4,
        inputMode: CourseInputMode.direct,
        directScore10: 8.8,
        updatedAt: now,
      );

      final CourseScoreResult res = HotCalcEngine.calculateCourse(
        course: directCourse,
        scale: PresetGradingScales.hutech,
      );
      expect(res.hasFinalGrade, isTrue);
      expect(res.finalScore10, 8.8);
      expect(res.gradeTier?.letter, 'A');
      expect(res.gradeTier?.gpa4, 4.0);

      final TermCourse lowFinal = TermCourse(
        id: 'c5',
        name: 'Mạng máy tính',
        credits: 3,
        inputMode: CourseInputMode.component,
        processScore: 8.0,
        finalScore: 2.5,
        processWeight: 0.5,
        finalWeight: 0.5,
        applyHalfRounding: true,
        updatedAt: now,
      );
      final CourseScoreResult lowFinalRes = HotCalcEngine.calculateCourse(
        course: lowFinal,
        scale: PresetGradingScales.hutech,
      );
      expect(lowFinalRes.isBelowFinalFailureThreshold, isTrue);
      expect(lowFinalRes.finalScore10, 5.3);
      expect(lowFinalRes.gradeTier?.letter, 'D+');
    });
  });

  group('HotCalcEngine reverse final exam hints', () {
    test('computes hints with 0.5 rounding enabled (8.5 QT, 50/50 HUTECH)', () {
      final TermCourse waitingFinal = TermCourse(
        id: 'c_hint',
        name: 'Lập trình trên thiết bị di động',
        credits: 3,
        inputMode: CourseInputMode.component,
        processScore: 8.5,
        finalScore: null,
        processWeight: 0.5,
        finalWeight: 0.5,
        applyHalfRounding: true,
        updatedAt: now,
      );

      final CourseScoreResult result = HotCalcEngine.calculateCourse(
        course: waitingFinal,
        scale: PresetGradingScales.hutech,
      );

      expect(result.hasFinalGrade, isFalse);
      expect(result.finalExamHints, isNotEmpty);

      final FinalExamHint hintA = result.finalExamHints.firstWhere(
        (FinalExamHint h) => h.targetTier.letter == 'A',
      );
      expect(hintA.requiredFinalScore, 8.5);
      expect(hintA.isImpossible, isFalse);
      expect(hintA.alreadyGuaranteed, isFalse);

      // (7.8 - 8.5 * 0.5) / 0.5 = 7.1 -> rounded up to 0.5 step = 7.5
      final FinalExamHint hintBPlus = result.finalExamHints.firstWhere(
        (FinalExamHint h) => h.targetTier.letter == 'B+',
      );
      expect(hintBPlus.requiredFinalScore, 7.5);

      // D (4.0): (4.0 - 4.25) / 0.5 = -0.5 -> already guaranteed!
      final FinalExamHint hintD = result.finalExamHints.firstWhere(
        (FinalExamHint h) => h.targetTier.letter == 'D',
      );
      expect(hintD.alreadyGuaranteed, isTrue);
      expect(hintD.requiredFinalScore, 0.0);
    });

    test('computes hints without 0.5 rounding and detects impossible targets', () {
      final List<FinalExamHint> hintsNoRound =
          HotCalcEngine.calculateFinalExamHints(
            processScore: 8.5,
            processWeight: 0.5,
            finalWeight: 0.5,
            applyHalfRounding: false,
            scale: PresetGradingScales.hutech,
          );
      final FinalExamHint hintBPlus = hintsNoRound.firstWhere(
        (FinalExamHint h) => h.targetTier.letter == 'B+',
      );
      expect(hintBPlus.requiredFinalScore, 7.1);

      final List<FinalExamHint> lowProcessHints =
          HotCalcEngine.calculateFinalExamHints(
            processScore: 3.0,
            processWeight: 0.5,
            finalWeight: 0.5,
            applyHalfRounding: true,
            scale: PresetGradingScales.hutech,
          );
      final FinalExamHint impossibleA = lowProcessHints.firstWhere(
        (FinalExamHint h) => h.targetTier.letter == 'A',
      );
      expect(impossibleA.isImpossible, isTrue);
    });
  });

  group('HotCalcEngine.calculateSemester', () {
    test('aggregates scored courses, skips unscored ones, and merges with prior GPA', () {
      const GradingScale hutech = PresetGradingScales.hutech;
      final List<TermCourse> courses = <TermCourse>[
        TermCourse(
          id: '1',
          name: 'Môn A',
          credits: 3,
          inputMode: CourseInputMode.component,
          processScore: 8.5,
          finalScore: 7.5, // 8.0 -> B+ (3.5)
          applyHalfRounding: true,
          updatedAt: now,
        ),
        TermCourse(
          id: '2',
          name: 'Môn B',
          credits: 4,
          inputMode: CourseInputMode.direct,
          directScore10: 8.8, // A (4.0)
          updatedAt: now,
        ),
        TermCourse(
          id: '3',
          name: 'Môn C (chưa có điểm CK)',
          credits: 3,
          inputMode: CourseInputMode.component,
          processScore: 8.0,
          finalScore: null,
          updatedAt: now,
        ),
      ];

      final SemesterCalculationResult sem = HotCalcEngine.calculateSemester(
        courses: courses,
        scale: hutech,
        accumulatedCredits: 85,
        currentGpa: 3.15,
      );

      expect(sem.scoredCredits, 7);
      expect(sem.totalRegisteredCredits, 10);
      // Term GPA = (3 * 3.5 + 4 * 4.0) / 7 = 26.5 / 7 = 3.7857 -> 3.79
      expect(sem.termGpa, 3.79);
      expect(sem.termClassification, GpaClassification.excellent);

      // New Cum GPA = (85 * 3.15 + 26.5) / 92 = 294.25 / 92 = 3.1983 -> 3.20
      expect(sem.newCumulativeGpa, 3.20);
      expect(sem.deltaCumulativeGpa, 0.05);
      expect(sem.newCumulativeClassification, GpaClassification.veryGood);

      final double sumImpacts = sem.courseResults
          .where((CourseScoreResult r) => r.cumulativeGpaImpact != null)
          .fold<double>(0.0, (double a, CourseScoreResult r) => a + r.cumulativeGpaImpact!);
      expect(sumImpacts, closeTo((294.25 / 92) - 3.15, 1e-9));
    });

    test('handles accumulatedCredits == 0 and empty course list safely', () {
      final SemesterCalculationResult sem = HotCalcEngine.calculateSemester(
        courses: const <TermCourse>[],
        scale: PresetGradingScales.standardPlus,
        accumulatedCredits: 0,
        currentGpa: 0.0,
      );
      expect(sem.scoredCredits, 0);
      expect(sem.termGpa, 0.0);
      expect(sem.newCumulativeGpa, 0.0);
      expect(sem.deltaCumulativeGpa, 0.0);
    });
  });
}
