import 'package:drift/drift.dart';
import 'package:flexgpa/data/database/app_database.dart';
import 'package:flexgpa/domain/models/term_course.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Repository managing current-semester courses in Drift SQLite.
class TermCourseRepository {
  const TermCourseRepository(this._db);

  final AppDatabase _db;

  Stream<List<TermCourse>> watchAll() {
    final SimpleSelectStatement<$CurrentTermCoursesTable, CurrentTermCourseRow>
    query = _db.select(_db.currentTermCourses)
      ..orderBy(<OrderingTerm Function($CurrentTermCoursesTable)>[
        ($CurrentTermCoursesTable t) => OrderingTerm.asc(t.sortOrder),
        ($CurrentTermCoursesTable t) => OrderingTerm.asc(t.updatedAt),
      ]);
    return query.watch().map(
      (List<CurrentTermCourseRow> rows) =>
          rows.map(_fromRow).toList(growable: false),
    );
  }

  Future<List<TermCourse>> getAll() async {
    final SimpleSelectStatement<$CurrentTermCoursesTable, CurrentTermCourseRow>
    query = _db.select(_db.currentTermCourses)
      ..orderBy(<OrderingTerm Function($CurrentTermCoursesTable)>[
        ($CurrentTermCoursesTable t) => OrderingTerm.asc(t.sortOrder),
        ($CurrentTermCoursesTable t) => OrderingTerm.asc(t.updatedAt),
      ]);
    final List<CurrentTermCourseRow> rows = await query.get();
    return rows.map(_fromRow).toList(growable: false);
  }

  Future<void> upsert(TermCourse course) async {
    await _db
        .into(_db.currentTermCourses)
        .insertOnConflictUpdate(_toCompanion(course));
  }

  Future<void> applySettingsToAll({
    CourseInputMode? inputMode,
    double? processWeight,
    double? finalWeight,
    bool? applyHalfRounding,
  }) async {
    await _db
        .update(_db.currentTermCourses)
        .write(
          CurrentTermCoursesCompanion(
            inputMode: inputMode != null
                ? Value<String>(inputMode.storageKey)
                : const Value<String>.absent(),
            processWeight: processWeight != null
                ? Value<double>(processWeight)
                : const Value<double>.absent(),
            finalWeight: finalWeight != null
                ? Value<double>(finalWeight)
                : const Value<double>.absent(),
            applyHalfRounding: applyHalfRounding != null
                ? Value<bool>(applyHalfRounding)
                : const Value<bool>.absent(),
            updatedAt: Value<DateTime>(DateTime.now()),
          ),
        );
  }

  Future<void> deleteById(String id) async {
    await (_db.delete(_db.currentTermCourses)
          ..where(($CurrentTermCoursesTable t) => t.id.equals(id)))
        .go();
  }

  Future<void> deleteAll() async {
    await _db.delete(_db.currentTermCourses).go();
  }

  TermCourse _fromRow(CurrentTermCourseRow row) {
    return TermCourse(
      id: row.id,
      name: row.name,
      courseCode: row.courseCode,
      credits: row.credits,
      inputMode: CourseInputMode.fromStorageKey(row.inputMode),
      processScore: row.processScore,
      finalScore: row.finalScore,
      processWeight: row.processWeight,
      finalWeight: row.finalWeight,
      directScore10: row.directScore10,
      applyHalfRounding: row.applyHalfRounding,
      sortOrder: row.sortOrder,
      updatedAt: row.updatedAt,
    );
  }

  CurrentTermCoursesCompanion _toCompanion(TermCourse course) {
    return CurrentTermCoursesCompanion(
      id: Value<String>(course.id),
      name: Value<String>(course.name),
      courseCode: Value<String?>(course.courseCode),
      credits: Value<int>(course.credits),
      inputMode: Value<String>(course.inputMode.storageKey),
      processScore: Value<double?>(course.processScore),
      finalScore: Value<double?>(course.finalScore),
      processWeight: Value<double>(course.processWeight),
      finalWeight: Value<double>(course.finalWeight),
      directScore10: Value<double?>(course.directScore10),
      applyHalfRounding: Value<bool>(course.applyHalfRounding),
      sortOrder: Value<int>(course.sortOrder),
      updatedAt: Value<DateTime>(course.updatedAt),
    );
  }
}

final termCourseRepositoryProvider = Provider<TermCourseRepository>((Ref ref) {
  return TermCourseRepository(ref.watch(appDatabaseProvider));
});

final termCoursesStreamProvider = StreamProvider<List<TermCourse>>((Ref ref) {
  return ref.watch(termCourseRepositoryProvider).watchAll();
});
