import 'package:drift/drift.dart';

/// Drift table storing low-grade courses tracked for retake GPA ROI optimization.
@DataClassName('RetakeCourseRow')
class RetakeCourses extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get courseCode => text().nullable()();
  IntColumn get credits => integer()();
  RealColumn get currentScore10 => real().nullable()();
  TextColumn get currentLetter => text()();
  RealColumn get currentGpa4 => real()();
  TextColumn get targetLetter => text()();
  RealColumn get targetGpa4 => real()();
  BoolColumn get isPlanned => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
