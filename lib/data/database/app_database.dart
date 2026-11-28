import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flexgpa/data/database/tables/current_term_courses_table.dart';
import 'package:flexgpa/data/database/tables/custom_scales_table.dart';
import 'package:flexgpa/data/database/tables/exam_schedules_table.dart';
import 'package:flexgpa/data/database/tables/retake_courses_table.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'app_database.g.dart';

/// Offline-first SQLite database powered by Drift across 5 core tables.
@DriftDatabase(
  tables: <Type>[
    CustomGradeScales,
    CustomGradeTiers,
    CurrentTermCourses,
    RetakeCourses,
    ExamSchedules,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'flexgpa_db'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.addColumn(examSchedules, examSchedules.linkedCourseId);
        await m.addColumn(examSchedules, examSchedules.targetTierLetter);
        await m.addColumn(examSchedules, examSchedules.studyChecklistJson);
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

/// Singleton [AppDatabase] provider closed automatically when the container is disposed.
final appDatabaseProvider = Provider<AppDatabase>((Ref ref) {
  final AppDatabase db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
