import 'package:drift/drift.dart';
import 'package:flexgpa/data/database/app_database.dart';
import 'package:flexgpa/domain/models/retake_course.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Repository managing retake candidate courses in Drift SQLite.
class RetakeCourseRepository {
  const RetakeCourseRepository(this._db);

  final AppDatabase _db;

  Stream<List<RetakeCourse>> watchAll() {
    final SimpleSelectStatement<$RetakeCoursesTable, RetakeCourseRow> query =
        _db.select(_db.retakeCourses)
          ..orderBy(<OrderingTerm Function($RetakeCoursesTable)>[
            ($RetakeCoursesTable t) => OrderingTerm.desc(t.updatedAt),
          ]);
    return query.watch().map(
      (List<RetakeCourseRow> rows) =>
          rows.map(_fromRow).toList(growable: false),
    );
  }

  Future<List<RetakeCourse>> getAll() async {
    final SimpleSelectStatement<$RetakeCoursesTable, RetakeCourseRow> query =
        _db.select(_db.retakeCourses)
          ..orderBy(<OrderingTerm Function($RetakeCoursesTable)>[
            ($RetakeCoursesTable t) => OrderingTerm.desc(t.updatedAt),
          ]);
    final List<RetakeCourseRow> rows = await query.get();
    return rows.map(_fromRow).toList(growable: false);
  }

  Future<void> upsert(RetakeCourse course) async {
    await _db
        .into(_db.retakeCourses)
        .insertOnConflictUpdate(_toCompanion(course));
  }

  Future<void> togglePlanned(String id, bool isPlanned) async {
    await (_db.update(_db.retakeCourses)
          ..where(($RetakeCoursesTable t) => t.id.equals(id)))
        .write(
          RetakeCoursesCompanion(
            isPlanned: Value<bool>(isPlanned),
            updatedAt: Value<DateTime>(DateTime.now()),
          ),
        );
  }

  Future<void> deleteById(String id) async {
    await (_db.delete(_db.retakeCourses)
          ..where(($RetakeCoursesTable t) => t.id.equals(id)))
        .go();
  }

  Future<void> deleteAll() async {
    await _db.delete(_db.retakeCourses).go();
  }

  RetakeCourse _fromRow(RetakeCourseRow row) {
    return RetakeCourse(
      id: row.id,
      name: row.name,
      courseCode: row.courseCode,
      credits: row.credits,
      currentScore10: row.currentScore10,
      currentLetter: row.currentLetter,
      currentGpa4: row.currentGpa4,
      targetLetter: row.targetLetter,
      targetGpa4: row.targetGpa4,
      isPlanned: row.isPlanned,
      updatedAt: row.updatedAt,
    );
  }

  RetakeCoursesCompanion _toCompanion(RetakeCourse course) {
    return RetakeCoursesCompanion(
      id: Value<String>(course.id),
      name: Value<String>(course.name),
      courseCode: Value<String?>(course.courseCode),
      credits: Value<int>(course.credits),
      currentScore10: Value<double?>(course.currentScore10),
      currentLetter: Value<String>(course.currentLetter),
      currentGpa4: Value<double>(course.currentGpa4),
      targetLetter: Value<String>(course.targetLetter),
      targetGpa4: Value<double>(course.targetGpa4),
      isPlanned: Value<bool>(course.isPlanned),
      updatedAt: Value<DateTime>(course.updatedAt),
    );
  }
}

final retakeCourseRepositoryProvider = Provider<RetakeCourseRepository>((
  Ref ref,
) {
  return RetakeCourseRepository(ref.watch(appDatabaseProvider));
});

final retakeCoursesStreamProvider = StreamProvider<List<RetakeCourse>>((
  Ref ref,
) {
  return ref.watch(retakeCourseRepositoryProvider).watchAll();
});
