import 'package:drift/drift.dart';

/// Drift table storing user-defined custom grading scale metadata (Preset 6).
@DataClassName('CustomGradeScaleRow')
class CustomGradeScales extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  RealColumn get defaultProcessWeight =>
      real().withDefault(const Constant(0.5))();
  BoolColumn get roundToHalf =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// Drift table storing the individual grade tiers belonging to a custom scale.
@DataClassName('CustomGradeTierRow')
class CustomGradeTiers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get scaleId => text().references(
    CustomGradeScales,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get letter => text()();
  RealColumn get minScore10 => real()();
  RealColumn get maxScore10 => real()();
  RealColumn get gpa4 => real()();
  TextColumn get status => text()();
  TextColumn get classificationLabel => text()();
  IntColumn get sortOrder => integer()();
}
