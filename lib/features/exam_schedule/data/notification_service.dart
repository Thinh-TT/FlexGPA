import 'dart:io';

import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Service managing offline local notifications for upcoming exams and deadlines.
/// Uses [AndroidScheduleMode.inexactAllowWhileIdle] to strictly comply with Google Play
/// battery policies without requesting exact alarm permissions.
class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const String channelId = 'flexgpa_exam_reminders';
  static const String channelName = 'Nhắc lịch thi & Đồ án';
  static const String channelDesc =
      'Nhắc hạn chót lịch thi và nộp đồ án trước 3 ngày, 1 ngày và 2 giờ.';

  /// Initializes timezone data and notification plugin.
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      tz.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Ho_Chi_Minh'));
      } catch (_) {
        // Fallback to UTC if timezone name not found.
        tz.setLocalLocation(tz.UTC);
      }
    } catch (e) {
      debugPrint('NotificationService timezone init: $e');
    }

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    try {
      await _plugin.initialize(settings: initSettings);
      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService plugin init: $e');
    }
  }

  /// In-context permission request (Android 13+ and iOS).
  Future<bool> requestPermission() async {
    await initialize();

    try {
      if (kIsWeb) return false;

      if (Platform.isAndroid) {
        final AndroidFlutterLocalNotificationsPlugin? androidImpl =
            _plugin.resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>();
        final bool? granted =
            await androidImpl?.requestNotificationsPermission();
        return granted ?? false;
      } else if (Platform.isIOS) {
        final IOSFlutterLocalNotificationsPlugin? iosImpl =
            _plugin.resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>();
        final bool? granted = await iosImpl?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
    } catch (e) {
      debugPrint('NotificationService requestPermission: $e');
    }
    return false;
  }

  /// Calculates a deterministic 32-bit signed notification ID for an exam milestone.
  static int generateNotificationId(String examId, int offset) {
    final int baseHash = examId.hashCode.abs() % 200000000;
    return (baseHash * 10) + (offset % 10);
  }

  /// Schedules 3 reminders (3 days, 1 day, 2 hours) for [exam].
  /// Returns the list of scheduled notification IDs.
  Future<List<int>> scheduleExamReminders(ExamSchedule exam) async {
    await initialize();

    final List<int> scheduledIds = <int>[];
    if (!exam.reminderEnabled || exam.isCompleted) {
      return scheduledIds;
    }

    final DateTime now = DateTime.now();
    final DateTime examTime = exam.examDateTime;
    final DateFormat timeFormat = DateFormat('HH:mm');
    final String timeStr = timeFormat.format(examTime);

    final List<({int offset, DateTime trigger, String title, String body})>
        milestones = [
      (
        offset: 0,
        trigger: examTime.subtract(const Duration(days: 3)),
        title: '⏰ Còn 3 ngày nữa thi ${exam.subjectName}!',
        body: 'Phòng thi: ${exam.room} • Trọng số: ${exam.weightLabel}',
      ),
      (
        offset: 1,
        trigger: examTime.subtract(const Duration(days: 1)),
        title: '⏰ Ngày mai thi ${exam.subjectName} lúc $timeStr!',
        body: 'Địa điểm: ${exam.room} — Hãy kiểm tra lại đề cương và tài liệu.',
      ),
      (
        offset: 2,
        trigger: examTime.subtract(const Duration(hours: 2)),
        title: '🚨 Sắp tới giờ G! 2 tiếng nữa thi ${exam.subjectName}!',
        body: 'Phòng ${exam.room} — Nhớ mang theo Thẻ sinh viên và máy tính!',
      ),
    ];

    final NotificationDetails details = _buildNotificationDetails();

    for (final milestone in milestones) {
      if (milestone.trigger.isAfter(now)) {
        final int notifId = generateNotificationId(exam.id, milestone.offset);
        final tz.TZDateTime scheduledDate = tz.TZDateTime.from(
          milestone.trigger,
          tz.local,
        );

        try {
          await _plugin.zonedSchedule(
            id: notifId,
            title: milestone.title,
            body: milestone.body,
            scheduledDate: scheduledDate,
            notificationDetails: details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
          scheduledIds.add(notifId);
        } catch (e) {
          debugPrint('NotificationService zonedSchedule error: $e');
        }
      }
    }

    return scheduledIds;
  }

  /// Cancels specific scheduled notifications by their IDs.
  Future<void> cancelReminders(List<int> notificationIds) async {
    await initialize();
    for (final int id in notificationIds) {
      try {
        await _plugin.cancel(id: id);
      } catch (e) {
        debugPrint('NotificationService cancel id $id: $e');
      }
    }
  }

  /// Cancels all notifications.
  Future<void> cancelAll() async {
    await initialize();
    try {
      await _plugin.cancelAll();
    } catch (e) {
      debugPrint('NotificationService cancelAll: $e');
    }
  }

  /// Instant test notification for QA / manual verification.
  Future<void> showInstantTestNotification() async {
    await initialize();
    const NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDesc,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    try {
      await _plugin.show(
        id: 999999,
        title: '🔔 [FlexGPA Test] Thông báo nhắc thi hoạt động!',
        body:
            'Hệ thống nhắc hẹn cục bộ đang chạy mượt mà không cần mạng Internet.',
        notificationDetails: details,
      );
    } catch (e) {
      debugPrint('NotificationService showInstantTestNotification error: $e');
    }
  }

  NotificationDetails _buildNotificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDesc,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});
