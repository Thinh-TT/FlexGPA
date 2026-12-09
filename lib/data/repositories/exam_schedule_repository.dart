import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flexgpa/data/database/app_database.dart';
import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/domain/models/exam_target_insight.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Repository managing exam and project deadlines in Drift SQLite.
class ExamScheduleRepository {
  const ExamScheduleRepository(this._db);

  final AppDatabase _db;

  Stream<List<ExamSchedule>> watchAll() {
    final SimpleSelectStatement<$ExamSchedulesTable, ExamScheduleRow> query =
        _db.select(_db.examSchedules)
          ..orderBy(<OrderingTerm Function($ExamSchedulesTable)>[
            ($ExamSchedulesTable t) => OrderingTerm.asc(t.examDateTime),
          ]);
    return query.watch().map(
      (List<ExamScheduleRow> rows) =>
          rows.map(_fromRow).toList(growable: false),
    );
  }

  Future<List<ExamSchedule>> getAll() async {
    final SimpleSelectStatement<$ExamSchedulesTable, ExamScheduleRow> query =
        _db.select(_db.examSchedules)
          ..orderBy(<OrderingTerm Function($ExamSchedulesTable)>[
            ($ExamSchedulesTable t) => OrderingTerm.asc(t.examDateTime),
          ]);
    final List<ExamScheduleRow> rows = await query.get();
    return rows.map(_fromRow).toList(growable: false);
  }

  Future<void> upsert(ExamSchedule exam) async {
    await _db
        .into(_db.examSchedules)
        .insertOnConflictUpdate(_toCompanion(exam));
  }

  Future<void> markCompleted(String id, bool isCompleted) async {
    await (_db.update(_db.examSchedules)
          ..where(($ExamSchedulesTable t) => t.id.equals(id)))
        .write(
          ExamSchedulesCompanion(
            isCompleted: Value<bool>(isCompleted),
          ),
        );
  }

  Future<void> updateReminderState({
    required String id,
    required bool reminderEnabled,
    required List<int> notificationIds,
  }) async {
    await (_db.update(_db.examSchedules)
          ..where(($ExamSchedulesTable t) => t.id.equals(id)))
        .write(
          ExamSchedulesCompanion(
            reminderEnabled: Value<bool>(reminderEnabled),
            notificationIdsJson: Value<String>(jsonEncode(notificationIds)),
          ),
        );
  }

  Future<void> updateStudyChecklist({
    required String id,
    required List<ExamChecklistItem> items,
  }) async {
    await (_db.update(_db.examSchedules)
          ..where(($ExamSchedulesTable t) => t.id.equals(id)))
        .write(
          ExamSchedulesCompanion(
            studyChecklistJson: Value<String>(_encodeChecklist(items)),
          ),
        );
  }

  Future<void> updateTargetTier({
    required String id,
    required String? targetTierLetter,
  }) async {
    await (_db.update(_db.examSchedules)
          ..where(($ExamSchedulesTable t) => t.id.equals(id)))
        .write(
          ExamSchedulesCompanion(
            targetTierLetter: Value<String?>(targetTierLetter),
          ),
        );
  }

  Future<void> deleteById(String id) async {
    await (_db.delete(_db.examSchedules)
          ..where(($ExamSchedulesTable t) => t.id.equals(id)))
        .go();
  }

  Future<void> deleteAll() async {
    await _db.delete(_db.examSchedules).go();
  }

  ExamSchedule _fromRow(ExamScheduleRow row) {
    return ExamSchedule(
      id: row.id,
      subjectName: row.subjectName,
      courseCode: row.courseCode,
      credits: row.credits,
      examDateTime: row.examDateTime,
      room: row.room,
      examType: row.examType,
      weightLabel: row.weightLabel,
      reminderEnabled: row.reminderEnabled,
      isCompleted: row.isCompleted,
      notificationIds: _decodeNotificationIds(row.notificationIdsJson),
      linkedCourseId: row.linkedCourseId,
      targetTierLetter: row.targetTierLetter,
      studyChecklist: _decodeChecklist(row.studyChecklistJson),
      createdAt: row.createdAt,
    );
  }

  ExamSchedulesCompanion _toCompanion(ExamSchedule exam) {
    return ExamSchedulesCompanion(
      id: Value<String>(exam.id),
      subjectName: Value<String>(exam.subjectName),
      courseCode: Value<String?>(exam.courseCode),
      credits: Value<int?>(exam.credits),
      examDateTime: Value<DateTime>(exam.examDateTime),
      room: Value<String>(exam.room),
      examType: Value<String>(exam.examType),
      weightLabel: Value<String>(exam.weightLabel),
      reminderEnabled: Value<bool>(exam.reminderEnabled),
      isCompleted: Value<bool>(exam.isCompleted),
      notificationIdsJson: Value<String>(jsonEncode(exam.notificationIds)),
      linkedCourseId: Value<String?>(exam.linkedCourseId),
      targetTierLetter: Value<String?>(exam.targetTierLetter),
      studyChecklistJson: Value<String>(_encodeChecklist(exam.studyChecklist)),
      createdAt: Value<DateTime>(exam.createdAt),
    );
  }

  static List<int> _decodeNotificationIds(String rawJson) {
    try {
      final Object? decoded = jsonDecode(rawJson);
      if (decoded is List<dynamic>) {
        return decoded
            .whereType<num>()
            .map((num n) => n.toInt())
            .toList(growable: false);
      }
    } catch (_) {
      // Fallback to empty list if stored JSON is corrupted.
    }
    return const <int>[];
  }

  static List<ExamChecklistItem> _decodeChecklist(String rawJson) {
    try {
      final Object? decoded = jsonDecode(rawJson);
      if (decoded is List<dynamic>) {
        return decoded
            .map(ExamChecklistItem.tryFromJson)
            .whereType<ExamChecklistItem>()
            .toList(growable: false);
      }
    } catch (_) {
      // Fallback to empty list if stored JSON is corrupted.
    }
    return const <ExamChecklistItem>[];
  }

  static String _encodeChecklist(List<ExamChecklistItem> items) {
    return jsonEncode(
      items.map((ExamChecklistItem i) => i.toJson()).toList(growable: false),
    );
  }
}

final examScheduleRepositoryProvider = Provider<ExamScheduleRepository>((
  Ref ref,
) {
  return ExamScheduleRepository(ref.watch(appDatabaseProvider));
});

final examSchedulesStreamProvider = StreamProvider<List<ExamSchedule>>((
  Ref ref,
) {
  return ref.watch(examScheduleRepositoryProvider).watchAll();
});
