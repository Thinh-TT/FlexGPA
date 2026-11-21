import 'dart:async';

import 'package:flexgpa/data/repositories/exam_schedule_repository.dart';
import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/features/exam_schedule/data/notification_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Riverpod controller coordinating [ExamScheduleRepository] and [NotificationService].
class ExamScheduleController extends AsyncNotifier<void> {
  late final ExamScheduleRepository _repo;
  late final NotificationService _notificationService;

  @override
  FutureOr<void> build() {
    _repo = ref.watch(examScheduleRepositoryProvider);
    _notificationService = ref.watch(notificationServiceProvider);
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
