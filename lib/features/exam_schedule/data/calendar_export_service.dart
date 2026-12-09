import 'dart:io';

import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/domain/models/exam_target_insight.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Structured payload passed to the native Calendar Intent or `.ics` exporter.
class CalendarEventPayload {
  const CalendarEventPayload({
    required this.title,
    required this.location,
    required this.description,
    required this.startTime,
    required this.endTime,
  });

  final String title;
  final String location;
  final String description;
  final DateTime startTime;
  final DateTime endTime;

  Map<String, Object?> toMethodChannelArgs() {
    return <String, Object?>{
      'title': title,
      'location': location,
      'description': description,
      'beginTimeMillis': startTime.millisecondsSinceEpoch,
      'endTimeMillis': endTime.millisecondsSinceEpoch,
    };
  }
}

/// Outcome of exporting an exam to the device's calendar.
enum CalendarExportResult {
  /// Opened the native Android Calendar insert UI via `ACTION_INSERT` Intent.
  openedCalendarApp,

  /// Generated an RFC 5545 `.ics` file and opened the system Share Sheet.
  sharedIcsFile,

  /// Export failed unexpectedly.
  failed,
}

typedef NativeCalendarInsertHandler = Future<bool> Function(
  CalendarEventPayload payload,
);
typedef IcsShareHandler = Future<void> Function(
  String icsContent,
  CalendarEventPayload payload,
  String examId,
);

/// Google-Play-compliant 1-tap Calendar export service.
///
/// Uses Android's `Intent.ACTION_INSERT` (`CalendarContract.Events`) via a tiny
/// MethodChannel — requiring ZERO `READ_CALENDAR` / `WRITE_CALENDAR` permissions —
/// with automatic fallback to sharing a standard RFC 5545 `.ics` file.
class CalendarExportService {
  CalendarExportService({
    this.nativeInsertHandler,
    this.icsShareHandler,
  });

  static const MethodChannel _channel = MethodChannel('com.flexgpa.app/calendar');
  static const Duration defaultExamDuration = Duration(minutes: 90);

  final NativeCalendarInsertHandler? nativeInsertHandler;
  final IcsShareHandler? icsShareHandler;

  /// Builds a rich, localized calendar event payload including target final score.
  static CalendarEventPayload buildEventPayload({
    required ExamSchedule exam,
    ExamTargetInsight? insight,
    Duration duration = defaultExamDuration,
  }) {
    final String lowerType = exam.examType.toLowerCase();
    final String lowerWeight = exam.weightLabel.toLowerCase();
    final bool isProject =
        lowerType.contains('đồ án') ||
        lowerType.contains('báo cáo') ||
        lowerWeight.contains('đồ án') ||
        lowerWeight.contains('báo cáo');

    final String title = isProject
        ? exam.subjectName
        : '[Thi] ${exam.subjectName}';

    final List<String> lines = <String>[];
    final List<String> metaParts = <String>[
      if (exam.courseCode != null && exam.courseCode!.trim().isNotEmpty)
        'Mã HP: ${exam.courseCode!.trim()}',
      if (exam.credits != null && exam.credits! > 0) '${exam.credits} tín chỉ',
      if (exam.weightLabel.trim().isNotEmpty) exam.weightLabel.trim(),
    ];
    if (metaParts.isNotEmpty) {
      lines.add(metaParts.join(' • '));
    }

    final String? targetLine = insight?.calendarDescriptionLine;
    if (targetLine != null && targetLine.isNotEmpty) {
      lines.add(targetLine);
    }

    if (exam.hasChecklist) {
      lines.add(
        'Tiến độ ôn tập: ${exam.completedChecklistCount}/${exam.studyChecklist.length} mục đã xong',
      );
    }

    lines.add('Tạo từ FlexGPA');

    return CalendarEventPayload(
      title: title,
      location: exam.room.trim(),
      description: lines.join('\n'),
      startTime: exam.examDateTime,
      endTime: exam.examDateTime.add(duration),
    );
  }

  /// Builds an RFC 5545 `.ics` file with 1-day and 2-hour `VALARM` reminders.
  static String buildIcsContent(
    CalendarEventPayload payload, {
    required String uid,
    DateTime? dtStamp,
  }) {
    final DateTime stampUtc = (dtStamp ?? DateTime.now()).toUtc();
    final DateTime startUtc = payload.startTime.toUtc();
    final DateTime endUtc = payload.endTime.toUtc();

    final StringBuffer buf = StringBuffer()
      ..write('BEGIN:VCALENDAR\r\n')
      ..write('VERSION:2.0\r\n')
      ..write('PRODID:-//FlexGPA//ExamSchedule//VI\r\n')
      ..write('CALSCALE:GREGORIAN\r\n')
      ..write('BEGIN:VEVENT\r\n')
      ..write('UID:${_escapeIcsText(uid)}@flexgpa.app\r\n')
      ..write('DTSTAMP:${_formatIcsUtc(stampUtc)}\r\n')
      ..write('DTSTART:${_formatIcsUtc(startUtc)}\r\n')
      ..write('DTEND:${_formatIcsUtc(endUtc)}\r\n')
      ..write('SUMMARY:${_escapeIcsText(payload.title)}\r\n');

    if (payload.location.isNotEmpty) {
      buf.write('LOCATION:${_escapeIcsText(payload.location)}\r\n');
    }
    if (payload.description.isNotEmpty) {
      buf.write('DESCRIPTION:${_escapeIcsText(payload.description)}\r\n');
    }

    buf
      ..write('BEGIN:VALARM\r\n')
      ..write('ACTION:DISPLAY\r\n')
      ..write('TRIGGER:-P1D\r\n')
      ..write('DESCRIPTION:Ngày mai thi ${_escapeIcsText(payload.title)}\r\n')
      ..write('END:VALARM\r\n')
      ..write('BEGIN:VALARM\r\n')
      ..write('ACTION:DISPLAY\r\n')
      ..write('TRIGGER:-PT2H\r\n')
      ..write('DESCRIPTION:Còn 2 giờ nữa thi ${_escapeIcsText(payload.title)}\r\n')
      ..write('END:VALARM\r\n')
      ..write('END:VEVENT\r\n')
      ..write('END:VCALENDAR\r\n');

    return buf.toString();
  }

  /// Exports [exam] to the device's default calendar app, falling back to `.ics` share.
  Future<CalendarExportResult> exportToDeviceCalendar({
    required ExamSchedule exam,
    ExamTargetInsight? insight,
  }) async {
    final CalendarEventPayload payload = buildEventPayload(
      exam: exam,
      insight: insight,
    );

    final bool openedNative = await _tryNativeInsert(payload);
    if (openedNative) {
      return CalendarExportResult.openedCalendarApp;
    }

    try {
      final String ics = buildIcsContent(payload, uid: exam.id);
      if (icsShareHandler != null) {
        await icsShareHandler!(ics, payload, exam.id);
      } else {
        await _defaultShareIcs(ics, payload, exam.id);
      }
      return CalendarExportResult.sharedIcsFile;
    } catch (e) {
      debugPrint('CalendarExportService fallback share error: $e');
      return CalendarExportResult.failed;
    }
  }

  Future<bool> _tryNativeInsert(CalendarEventPayload payload) async {
    if (nativeInsertHandler != null) {
      try {
        return await nativeInsertHandler!(payload);
      } catch (e) {
        debugPrint('CalendarExportService native handler error: $e');
        return false;
      }
    }

    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }

    try {
      final bool? launched = await _channel.invokeMethod<bool>(
        'insertEvent',
        payload.toMethodChannelArgs(),
      );
      return launched == true;
    } on MissingPluginException {
      return false;
    } on PlatformException catch (e) {
      debugPrint('CalendarExportService PlatformException: $e');
      return false;
    }
  }

  Future<void> _defaultShareIcs(
    String icsContent,
    CalendarEventPayload payload,
    String examId,
  ) async {
    final Directory tempDir = await getTemporaryDirectory();
    final String safeId = examId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final File file = File('${tempDir.path}/flexgpa_exam_$safeId.ics');
    await file.writeAsString(icsContent, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[
          XFile(file.path, mimeType: 'text/calendar'),
        ],
        subject: payload.title,
        text: '${payload.title} — ${payload.location}',
      ),
    );
  }

  static String _formatIcsUtc(DateTime utc) {
    final String y = utc.year.toString().padLeft(4, '0');
    final String m = utc.month.toString().padLeft(2, '0');
    final String d = utc.day.toString().padLeft(2, '0');
    final String hh = utc.hour.toString().padLeft(2, '0');
    final String mm = utc.minute.toString().padLeft(2, '0');
    final String ss = utc.second.toString().padLeft(2, '0');
    return '$y$m${d}T$hh$mm${ss}Z';
  }

  static String _escapeIcsText(String raw) {
    return raw
        .replaceAll(r'\', r'\\')
        .replaceAll('\r\n', r'\n')
        .replaceAll('\n', r'\n')
        .replaceAll('\r', r'\n')
        .replaceAll(';', r'\;')
        .replaceAll(',', r'\,');
  }
}

final calendarExportServiceProvider = Provider<CalendarExportService>((Ref ref) {
  return CalendarExportService();
});
