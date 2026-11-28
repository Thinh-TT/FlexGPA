import 'package:drift/drift.dart';

/// Drift table storing upcoming exam and project deadlines with local reminder IDs.
@DataClassName('ExamScheduleRow')
class ExamSchedules extends Table {
  TextColumn get id => text()();
  TextColumn get subjectName => text()();
  TextColumn get courseCode => text().nullable()();
  IntColumn get credits => integer().nullable()();
  DateTimeColumn get examDateTime => dateTime()();
  TextColumn get room => text()();
  TextColumn get examType => text()();
  TextColumn get weightLabel => text()();
  BoolColumn get reminderEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get isCompleted =>
      boolean().withDefault(const Constant(false))();
  TextColumn get notificationIdsJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get linkedCourseId => text().nullable()();
  TextColumn get targetTierLetter => text().nullable()();
  TextColumn get studyChecklistJson =>
      text().withDefault(const Constant('[]'))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
