import 'package:drift/drift.dart';

/// Drift table storing courses in the user's current semester.
@DataClassName('CurrentTermCourseRow')
class CurrentTermCourses extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get courseCode => text().nullable()();
  IntColumn get credits => integer()();
  TextColumn get inputMode => text()();
  RealColumn get processScore => real().nullable()();
  RealColumn get finalScore => real().nullable()();
  RealColumn get processWeight => real().withDefault(const Constant(0.5))();
  RealColumn get finalWeight => real().withDefault(const Constant(0.5))();
  RealColumn get directScore10 => real().nullable()();
  BoolColumn get applyHalfRounding =>
      boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
