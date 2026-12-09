import 'dart:async';

import 'package:flexgpa/data/preferences/app_settings_repository.dart';
import 'package:flexgpa/data/repositories/exam_schedule_repository.dart';
import 'package:flexgpa/data/repositories/term_course_repository.dart';
import 'package:flexgpa/domain/engines/exam_target_resolver.dart';
import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/domain/models/exam_target_insight.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/term_course.dart';
import 'package:flexgpa/features/exam_schedule/data/calendar_export_service.dart';
import 'package:flexgpa/features/exam_schedule/data/notification_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Riverpod controller coordinating [ExamScheduleRepository], [NotificationService],
/// and [CalendarExportService].
class ExamScheduleController extends AsyncNotifier<void> {
  late final ExamScheduleRepository _repo;
  late final NotificationService _notificationService;
  late final CalendarExportService _calendarExportService;

  @override
  FutureOr<void> build() {
    _repo = ref.watch(examScheduleRepositoryProvider);
    _notificationService = ref.watch(notificationServiceProvider);
    _calendarExportService = ref.watch(calendarExportServiceProvider);
  }

  /// Creates a new exam deadline and schedules offline reminders if enabled.
  Future<void> createExam(ExamSchedule exam) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      List<int> scheduledIds = const <int>[];
      if (exam.reminderEnabled && !exam.isCompleted) {
        await _notificationService.requestPermission();
        scheduledIds = await _notificationService.scheduleExamReminders(exam);
      }
      final ExamSchedule examToSave = exam.copyWith(
        notificationIds: scheduledIds,
      );
      await _repo.upsert(examToSave);
    });
  }

  /// Updates an existing exam deadline, canceling previous reminders and re-scheduling.
  Future<void> updateExam(
    ExamSchedule updatedExam, {
    List<int>? previousNotificationIds,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final List<int> idsToCancel =
          previousNotificationIds ?? updatedExam.notificationIds;
      if (idsToCancel.isNotEmpty) {
        await _notificationService.cancelReminders(idsToCancel);
      }

      List<int> scheduledIds = const <int>[];
      if (updatedExam.reminderEnabled && !updatedExam.isCompleted) {
        await _notificationService.requestPermission();
        scheduledIds =
            await _notificationService.scheduleExamReminders(updatedExam);
      }

      final ExamSchedule examToSave = updatedExam.copyWith(
        notificationIds: scheduledIds,
      );
      await _repo.upsert(examToSave);
    });
  }

  /// Deletes an exam deadline and purges its pending notifications.
  Future<void> deleteExam(ExamSchedule exam) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      if (exam.notificationIds.isNotEmpty) {
        await _notificationService.cancelReminders(exam.notificationIds);
      }
      await _repo.deleteById(exam.id);
    });
  }

  /// Toggles completion status. Marking completed cancels pending reminders.
  Future<void> toggleCompletion(ExamSchedule exam, bool isCompleted) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      if (isCompleted) {
        if (exam.notificationIds.isNotEmpty) {
          await _notificationService.cancelReminders(exam.notificationIds);
        }
        await _repo.updateReminderState(
          id: exam.id,
          reminderEnabled: exam.reminderEnabled,
          notificationIds: const <int>[],
        );
        await _repo.markCompleted(exam.id, true);
      } else {
        List<int> newIds = const <int>[];
        if (exam.reminderEnabled && exam.examDateTime.isAfter(DateTime.now())) {
          await _notificationService.requestPermission();
          newIds = await _notificationService.scheduleExamReminders(exam);
        }
        await _repo.markCompleted(exam.id, false);
        await _repo.updateReminderState(
          id: exam.id,
          reminderEnabled: exam.reminderEnabled,
          notificationIds: newIds,
        );
      }
    });
  }

  /// Toggles automatic reminders on or off for [exam].
  Future<void> toggleReminder(ExamSchedule exam, bool enabled) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      if (!enabled) {
        if (exam.notificationIds.isNotEmpty) {
          await _notificationService.cancelReminders(exam.notificationIds);
        }
        await _repo.updateReminderState(
          id: exam.id,
          reminderEnabled: false,
          notificationIds: const <int>[],
        );
      } else {
        await _notificationService.requestPermission();
        final List<int> scheduledIds =
            await _notificationService.scheduleExamReminders(
          exam.copyWith(reminderEnabled: true),
        );
        await _repo.updateReminderState(
          id: exam.id,
          reminderEnabled: true,
          notificationIds: scheduledIds,
        );
      }
    });
  }

  /// Toggles one preparation checklist item and persists immediately.
  Future<void> toggleChecklistItem(ExamSchedule exam, String itemId) async {
    final List<ExamChecklistItem> updated = exam.studyChecklist
        .map(
          (ExamChecklistItem item) =>
              item.id == itemId ? item.copyWith(isDone: !item.isDone) : item,
        )
        .toList(growable: false);
    await _repo.updateStudyChecklist(id: exam.id, items: updated);
  }

  /// Updates the preferred target letter grade displayed on countdown cards.
  Future<void> updateTargetTier(
    ExamSchedule exam,
    String? targetTierLetter,
  ) async {
    await _repo.updateTargetTier(
      id: exam.id,
      targetTierLetter: targetTierLetter,
    );
  }

  /// Exports [exam] to the device's default calendar app (with `.ics` fallback).
  Future<CalendarExportResult> exportToCalendar(
    ExamSchedule exam,
    ExamTargetInsight? insight,
  ) {
    return _calendarExportService.exportToDeviceCalendar(
      exam: exam,
      insight: insight,
    );
  }

  /// Fires a quick instant test notification for testing.
  Future<void> sendTestNotification() async {
    await _notificationService.requestPermission();
    await _notificationService.showInstantTestNotification();
  }
}

final examScheduleControllerProvider =
    AsyncNotifierProvider<ExamScheduleController, void>(
  ExamScheduleController.new,
);

/// Reactive map of `exam.id -> ExamTargetInsight` bridging Tab 4 exams with Tab 2 courses.
final examTargetInsightsProvider = Provider<Map<String, ExamTargetInsight>>((
  Ref ref,
) {
  final List<ExamSchedule> exams =
      ref.watch(examSchedulesStreamProvider).value ?? const <ExamSchedule>[];
  final List<TermCourse> courses =
      ref.watch(termCoursesStreamProvider).value ?? const <TermCourse>[];
  final GradingScale? activeScale = ref.watch(activeGradingScaleProvider);

  return ExamTargetResolver.resolveAll(
    exams: exams,
    courses: courses,
    activeScale: activeScale,
  );
});

/// Reactive map of `course.id -> earliest upcoming ExamSchedule` for Tab 2 shortcuts.
final nearestUpcomingExamByCourseIdProvider =
    Provider<Map<String, ExamSchedule>>((Ref ref) {
      final List<ExamSchedule> exams =
          ref.watch(examSchedulesStreamProvider).value ??
          const <ExamSchedule>[];
      return ExamTargetResolver.mapNearestUpcomingExamByCourseId(exams);
    });
