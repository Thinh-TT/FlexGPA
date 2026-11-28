import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/domain/models/term_course.dart';
import 'package:flexgpa/features/home_widget/domain/home_widget_snapshot.dart';
import 'package:flexgpa/features/home_widget/domain/home_widget_snapshot_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 1, 8, 0);

  ExamSchedule makeExam({
    required String id,
    required String subjectName,
    required DateTime examDateTime,
    String room = 'E1.08.04',
    bool isCompleted = false,
    String? linkedCourseId,
    String? targetTierLetter,
  }) {
    return ExamSchedule(
      id: id,
      subjectName: subjectName,
      courseCode: 'CNT302',
      credits: 3,
      examDateTime: examDateTime,
      room: room,
      examType: 'Thi cuối kỳ',
      weightLabel: '50% CK',
      isCompleted: isCompleted,
      linkedCourseId: linkedCourseId,
      targetTierLetter: targetTierLetter,
      createdAt: DateTime(2026, 11, 20),
    );
  }

  TermCourse makeCourse({
    String id = 'c-1',
    double? processScore = 8.5,
  }) {
    return TermCourse(
      id: id,
      name: 'Lập trình Di động',
      courseCode: 'CNT302',
      credits: 3,
      inputMode: CourseInputMode.component,
      processScore: processScore,
      processWeight: 0.5,
      finalWeight: 0.5,
      applyHalfRounding: true,
      updatedAt: DateTime(2026, 11, 20),
    );
  }

  group('HomeWidgetSnapshotBuilder', () {
    test('returns empty state when there are no exams', () {
      final HomeWidgetSnapshot snap = HomeWidgetSnapshotBuilder.build(
        exams: const <ExamSchedule>[],
        courses: const <TermCourse>[],
        activeScale: PresetGradingScales.hutech,
        themeModeKey: 'light',
        now: now,
      );

      expect(snap.state, HomeWidgetState.empty);
      expect(snap.examEpochMs, isNull);
      expect(snap.themeModeKey, 'light');
      expect(snap.toStorageMap()[HomeWidgetKeys.widgetState], 'empty');
      expect(snap.toStorageMap()[HomeWidgetKeys.examEpochMs], '');
    });

    test('returns allDone state when all exams are completed or in the past', () {
      final HomeWidgetSnapshot snap = HomeWidgetSnapshotBuilder.build(
        exams: <ExamSchedule>[
          makeExam(
            id: 'done-1',
            subjectName: 'Toán rời rạc',
            examDateTime: DateTime(2026, 12, 5, 8, 0),
            isCompleted: true,
          ),
          makeExam(
            id: 'past-1',
            subjectName: 'Giải tích',
            examDateTime: DateTime(2026, 11, 28, 8, 0),
          ),
        ],
        courses: const <TermCourse>[],
        activeScale: PresetGradingScales.hutech,
        themeModeKey: 'dark',
        now: now,
      );

      expect(snap.state, HomeWidgetState.allDone);
      expect(snap.themeModeKey, 'dark');
    });

    test('picks earliest upcoming exam, counts extra exams, and populates target hint', () {
      final DateTime earliestDt = DateTime(2026, 12, 4, 7, 30);
      final HomeWidgetSnapshot snap = HomeWidgetSnapshotBuilder.build(
        exams: <ExamSchedule>[
          makeExam(
            id: 'later',
            subjectName: 'Bảo mật thông tin',
            examDateTime: DateTime(2026, 12, 10, 13, 30),
          ),
          makeExam(
            id: 'earliest',
            subjectName: 'Lập trình Di động',
            examDateTime: earliestDt,
            room: 'Khu E - E1.08.04',
            linkedCourseId: 'c-1',
          ),
          makeExam(
            id: 'mid',
            subjectName: 'Hệ điều hành',
            examDateTime: DateTime(2026, 12, 7, 9, 0),
          ),
        ],
        courses: <TermCourse>[makeCourse(id: 'c-1', processScore: 8.5)],
        activeScale: PresetGradingScales.hutech,
        themeModeKey: 'system',
        now: now,
      );

      expect(snap.state, HomeWidgetState.upcoming);
      expect(snap.examId, 'earliest');
      expect(snap.subjectName, 'Lập trình Di động');
      expect(snap.examEpochMs, earliestDt.millisecondsSinceEpoch);
      expect(snap.examDateLabel, '04/12 • 07:30');
      expect(snap.roomLabel, 'Khu E - E1.08.04');
      expect(snap.upcomingExtraCount, 2);
      expect(snap.targetHintShort, '🎯 Cần thi CK ≥ 8.5 để đạt A (QT: 8.5)');
      expect(snap.targetHintCompact, 'CK ≥ 8.5 (A)');
      expect(snap.themeModeKey, 'system');

      // Storage map encodes large epoch ms as String for Android SharedPreferences safety
      final Map<String, Object?> storage = snap.toStorageMap();
      expect(
        storage[HomeWidgetKeys.examEpochMs],
        earliestDt.millisecondsSinceEpoch.toString(),
      );
      expect(storage[HomeWidgetKeys.upcomingExtraCount], 2);
    });

    test('omits target hint when activeScale is null (no silent HUTECH fallback)', () {
      final HomeWidgetSnapshot snap = HomeWidgetSnapshotBuilder.build(
        exams: <ExamSchedule>[
          makeExam(
            id: 'ex-no-scale',
            subjectName: 'Lập trình Di động',
            examDateTime: DateTime(2026, 12, 4, 7, 30),
            linkedCourseId: 'c-1',
          ),
        ],
        courses: <TermCourse>[makeCourse(id: 'c-1', processScore: 8.5)],
        activeScale: null,
        themeModeKey: 'light',
        now: now,
      );

      expect(snap.state, HomeWidgetState.upcoming);
      expect(snap.targetHintShort, isEmpty);
      expect(snap.targetHintCompact, isEmpty);
    });
  });
}
