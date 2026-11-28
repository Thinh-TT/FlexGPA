import 'package:flexgpa/domain/engines/exam_target_resolver.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/domain/models/exam_target_insight.dart';
import 'package:flexgpa/domain/models/term_course.dart';
import 'package:flexgpa/features/exam_schedule/data/calendar_export_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final ExamSchedule sampleExam = ExamSchedule(
    id: 'ex-cal-1',
    subjectName: 'Lập trình Di động',
    courseCode: 'CNT302',
    credits: 3,
    examDateTime: DateTime.utc(2026, 12, 15, 1, 30),
    room: 'Khu E, Phòng E1.08.04; Tầng 8',
    examType: 'Thi cuối kỳ',
    weightLabel: '50% CK',
    linkedCourseId: 'c-1',
    studyChecklist: const <ExamChecklistItem>[
      ExamChecklistItem(id: 'i1', title: 'Ôn slide', isDone: true),
      ExamChecklistItem(id: 'i2', title: 'Làm đề cũ', isDone: false),
    ],
    createdAt: DateTime.utc(2026, 11, 20),
  );

  final TermCourse linkedCourse = TermCourse(
    id: 'c-1',
    name: 'Lập trình Di động',
    courseCode: 'CNT302',
    credits: 3,
    processScore: 8.5,
    processWeight: 0.5,
    finalWeight: 0.5,
    updatedAt: DateTime.utc(2026, 11, 20),
  );

  group('CalendarExportService', () {
    test('buildEventPayload formats exam title, 90-minute duration, target score and checklist progress', () {
      final ExamTargetInsight insight = ExamTargetResolver.resolve(
        exam: sampleExam,
        linkedCourse: linkedCourse,
        activeScale: PresetGradingScales.hutech,
      );

      final CalendarEventPayload payload =
          CalendarExportService.buildEventPayload(
            exam: sampleExam,
            insight: insight,
          );

      expect(payload.title, '[Thi] Lập trình Di động');
      expect(payload.location, 'Khu E, Phòng E1.08.04; Tầng 8');
      expect(payload.endTime.difference(payload.startTime), const Duration(minutes: 90));
      expect(payload.description, contains('Mã HP: CNT302 • 3 tín chỉ • 50% CK'));
      expect(payload.description, contains('Cần thi CK ≥ 8.5 để đạt A'));
      expect(payload.description, contains('Tiến độ ôn tập: 1/2 mục đã xong'));
      expect(payload.description, contains('Tạo từ FlexGPA'));

      // Project defense should not get redundant '[Thi]' prefix
      final ExamSchedule projectExam = sampleExam.copyWith(
        subjectName: 'Báo cáo Đồ án Mobile',
        examType: 'Báo cáo Đồ án',
        weightLabel: 'Báo cáo Đồ án',
      );
      final CalendarEventPayload projectPayload =
          CalendarExportService.buildEventPayload(exam: projectExam);
      expect(projectPayload.title, 'Báo cáo Đồ án Mobile');
    });

    test('buildIcsContent emits RFC 5545 compliant VCALENDAR with escaped chars and VALARMs', () {
      final CalendarEventPayload payload =
          CalendarExportService.buildEventPayload(exam: sampleExam);
      final String ics = CalendarExportService.buildIcsContent(
        payload,
        uid: sampleExam.id,
        dtStamp: DateTime.utc(2026, 11, 28, 12, 0, 0),
      );

      expect(ics, contains('BEGIN:VCALENDAR\r\n'));
      expect(ics, contains('VERSION:2.0\r\n'));
      expect(ics, contains('UID:ex-cal-1@flexgpa.app\r\n'));
      expect(ics, contains('DTSTART:20261215T013000Z\r\n'));
      expect(ics, contains('DTEND:20261215T030000Z\r\n'));
      expect(ics, contains(r'LOCATION:Khu E\, Phòng E1.08.04\; Tầng 8'));
      expect(ics, contains('TRIGGER:-P1D\r\n'));
      expect(ics, contains('TRIGGER:-PT2H\r\n'));
      expect(ics, endsWith('END:VCALENDAR\r\n'));
    });

    test('uses native Calendar Intent first, and falls back to .ics share when native returns false', () async {
      CalendarEventPayload? capturedNative;
      final CalendarExportService nativeService = CalendarExportService(
        nativeInsertHandler: (CalendarEventPayload p) async {
          capturedNative = p;
          return true;
        },
        icsShareHandler: (_, _, _) async {
          fail('Should not fall back to ICS when native succeeds');
        },
      );

      final CalendarExportResult nativeResult = await nativeService
          .exportToDeviceCalendar(exam: sampleExam);
      expect(nativeResult, CalendarExportResult.openedCalendarApp);
      expect(capturedNative?.title, '[Thi] Lập trình Di động');

      String? capturedIcs;
      final CalendarExportService fallbackService = CalendarExportService(
        nativeInsertHandler: (_) async => false,
        icsShareHandler: (String ics, _, _) async {
          capturedIcs = ics;
        },
      );

      final CalendarExportResult fallbackResult = await fallbackService
          .exportToDeviceCalendar(exam: sampleExam);
      expect(fallbackResult, CalendarExportResult.sharedIcsFile);
      expect(capturedIcs, contains('BEGIN:VEVENT'));
    });
  });
}
