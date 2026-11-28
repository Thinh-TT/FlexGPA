import 'package:flexgpa/domain/engines/exam_target_resolver.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/domain/models/exam_target_insight.dart';
import 'package:flexgpa/domain/models/term_course.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final DateTime baseTime = DateTime(2026, 12, 10, 8, 0);

  ExamSchedule makeExam({
    String id = 'ex-1',
    String? linkedCourseId,
    String? targetTierLetter,
    DateTime? examDateTime,
    bool isCompleted = false,
  }) {
    return ExamSchedule(
      id: id,
      subjectName: 'Cấu trúc dữ liệu & Giải thuật',
      courseCode: 'CNT104',
      credits: 4,
      examDateTime: examDateTime ?? baseTime,
      room: 'E1.08.04',
      examType: 'Thi cuối kỳ',
      weightLabel: '50% CK',
      linkedCourseId: linkedCourseId,
      targetTierLetter: targetTierLetter,
      isCompleted: isCompleted,
      createdAt: DateTime(2026, 11, 20),
    );
  }

  TermCourse makeCourse({
    String id = 'c-1',
    CourseInputMode inputMode = CourseInputMode.component,
    double? processScore,
    double? finalScore,
    double? directScore10,
    double processWeight = 0.5,
    double finalWeight = 0.5,
    bool applyHalfRounding = false,
  }) {
    return TermCourse(
      id: id,
      name: 'Cấu trúc dữ liệu & Giải thuật',
      courseCode: 'CNT104',
      credits: 4,
      inputMode: inputMode,
      processScore: processScore,
      finalScore: finalScore,
      directScore10: directScore10,
      processWeight: processWeight,
      finalWeight: finalWeight,
      applyHalfRounding: applyHalfRounding,
      updatedAt: DateTime(2026, 11, 20),
    );
  }

  group('ExamTargetResolver', () {
    test('returns unlinked when exam has no linkedCourseId or course was deleted', () {
      final ExamTargetInsight standalone = ExamTargetResolver.resolve(
        exam: makeExam(linkedCourseId: null),
        linkedCourse: null,
        activeScale: PresetGradingScales.hutech,
      );
      expect(standalone.status, ExamTargetStatus.unlinked);
      expect(standalone.compactBadgeText, isNull);
      expect(standalone.calendarDescriptionLine, isNull);

      final ExamTargetInsight orphaned = ExamTargetResolver.resolve(
        exam: makeExam(linkedCourseId: 'deleted-course'),
        linkedCourse: null,
        activeScale: PresetGradingScales.hutech,
      );
      expect(orphaned.status, ExamTargetStatus.unlinked);
    });

    test('returns noScaleSelected when activeScale is null (never falls back to HUTECH)', () {
      final ExamTargetInsight insight = ExamTargetResolver.resolve(
        exam: makeExam(linkedCourseId: 'c-1'),
        linkedCourse: makeCourse(processScore: 8.5),
        activeScale: null,
      );
      expect(insight.status, ExamTargetStatus.noScaleSelected);
      expect(insight.shortSummary, contains('Chọn thang điểm'));
      expect(insight.compactBadgeText, isNull);
    });

    test('returns alreadyGraded when course has complete score', () {
      final ExamTargetInsight insight = ExamTargetResolver.resolve(
        exam: makeExam(linkedCourseId: 'c-1'),
        linkedCourse: makeCourse(processScore: 8.5, finalScore: 7.5),
        activeScale: PresetGradingScales.hutech,
      );
      expect(insight.status, ExamTargetStatus.alreadyGraded);
      expect(insight.gradedResult?.gradeTier?.letter, 'B+');
      expect(insight.shortSummary, contains('8.0'));
      expect(insight.compactBadgeText, 'Đã có: B+ (8.0)');
      expect(insight.calendarDescriptionLine, contains('8.0'));
    });

    test('returns directModeCourse when direct-mode course has no score yet', () {
      final ExamTargetInsight insight = ExamTargetResolver.resolve(
        exam: makeExam(linkedCourseId: 'c-1'),
        linkedCourse: makeCourse(
          inputMode: CourseInputMode.direct,
          directScore10: null,
        ),
        activeScale: PresetGradingScales.hutech,
      );
      expect(insight.status, ExamTargetStatus.directModeCourse);
    });

    test('returns missingProcessScore when component-mode course has no process score', () {
      final ExamTargetInsight insight = ExamTargetResolver.resolve(
        exam: makeExam(linkedCourseId: 'c-1'),
        linkedCourse: makeCourse(processScore: null),
        activeScale: PresetGradingScales.hutech,
      );
      expect(insight.status, ExamTargetStatus.missingProcessScore);
    });

    test('computes target final score accurately with 50/50 and preferred tier override', () {
      final TermCourse course = makeCourse(
        processScore: 8.5,
        applyHalfRounding: true,
      );

      // Default picks highest achievable tier (A: needs 8.5 on HUTECH 50/50)
      final ExamTargetInsight defaultInsight = ExamTargetResolver.resolve(
        exam: makeExam(linkedCourseId: 'c-1'),
        linkedCourse: course,
        activeScale: PresetGradingScales.hutech,
      );
      expect(defaultInsight.status, ExamTargetStatus.targetComputed);
      expect(defaultInsight.primaryHint?.targetTier.letter, 'A');
      expect(defaultInsight.primaryHint?.requiredFinalScore, 8.5);
      expect(
        defaultInsight.shortSummary,
        'Cần thi CK ≥ 8.5 để đạt A (QT: 8.5)',
      );
      expect(defaultInsight.compactBadgeText, 'CK ≥ 8.5 (A)');

      // User explicitly selects B+ -> rawMin = (7.8 - 4.25) / 0.5 = 7.1 -> ceil to 0.5 = 7.5
      final ExamTargetInsight bPlusInsight = ExamTargetResolver.resolve(
        exam: makeExam(linkedCourseId: 'c-1', targetTierLetter: 'B+'),
        linkedCourse: course,
        activeScale: PresetGradingScales.hutech,
      );
      expect(bPlusInsight.primaryHint?.targetTier.letter, 'B+');
      expect(bPlusInsight.primaryHint?.requiredFinalScore, 7.5);
    });

    test('handles alreadyGuaranteed and impossible preferred tier gracefully', () {
      // High QT = 9.0, 50/50 -> D (min 4.0) is guaranteed (9.0*0.5 = 4.5 >= 4.0)
      final ExamTargetInsight guaranteed = ExamTargetResolver.resolve(
        exam: makeExam(linkedCourseId: 'c-1', targetTierLetter: 'D'),
        linkedCourse: makeCourse(processScore: 9.0),
        activeScale: PresetGradingScales.hutech,
      );
      expect(guaranteed.primaryHint?.alreadyGuaranteed, isTrue);
      expect(guaranteed.shortSummary, contains('Đã chắc chắn đạt D'));
      expect(guaranteed.compactBadgeText, 'Chắc D ✓');

      // Low QT = 5.0, 50/50 -> A (min 8.5) needs 12.0 (impossible), best achievable is B (7.0 -> CK 9.0) or B+ (7.8 -> 10.6 impossible)
      final ExamTargetInsight impossibleA = ExamTargetResolver.resolve(
        exam: makeExam(linkedCourseId: 'c-1', targetTierLetter: 'A'),
        linkedCourse: makeCourse(processScore: 5.0),
        activeScale: PresetGradingScales.hutech,
      );
      expect(impossibleA.primaryHint?.targetTier.letter, 'A');
      expect(impossibleA.primaryHint?.isImpossible, isTrue);
      expect(impossibleA.bestAchievableHint?.targetTier.letter, 'B');
      expect(impossibleA.shortSummary, contains('khả thi cao nhất: B'));
    });

    test('falls back safely when saved targetTierLetter does not exist on newly selected scale', () {
      // Saved target 'A+' on HCMUTE, then user switched to Basic 5 (no A+)
      final ExamTargetInsight insight = ExamTargetResolver.resolve(
        exam: makeExam(linkedCourseId: 'c-1', targetTierLetter: 'A+'),
        linkedCourse: makeCourse(processScore: 8.5),
        activeScale: PresetGradingScales.basic5,
      );
      expect(insight.status, ExamTargetStatus.targetComputed);
      expect(insight.primaryHint?.targetTier.letter, 'A');
    });

    test('mapNearestUpcomingExamByCourseId picks earliest future non-completed exam per course', () {
      final DateTime now = DateTime(2026, 12, 1, 8, 0);
      final List<ExamSchedule> exams = <ExamSchedule>[
        makeExam(
          id: 'past',
          linkedCourseId: 'c-1',
          examDateTime: DateTime(2026, 11, 25, 8, 0),
        ),
        makeExam(
          id: 'done',
          linkedCourseId: 'c-1',
          examDateTime: DateTime(2026, 12, 2, 8, 0),
          isCompleted: true,
        ),
        makeExam(
          id: 'later',
          linkedCourseId: 'c-1',
          examDateTime: DateTime(2026, 12, 10, 8, 0),
        ),
        makeExam(
          id: 'sooner',
          linkedCourseId: 'c-1',
          examDateTime: DateTime(2026, 12, 4, 8, 0),
        ),
        makeExam(
          id: 'standalone',
          linkedCourseId: null,
          examDateTime: DateTime(2026, 12, 3, 8, 0),
        ),
      ];

      final Map<String, ExamSchedule> mapped =
          ExamTargetResolver.mapNearestUpcomingExamByCourseId(exams, now: now);

      expect(mapped.keys, <String>['c-1']);
      expect(mapped['c-1']?.id, 'sooner');
    });
  });
}
