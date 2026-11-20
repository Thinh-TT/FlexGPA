import 'package:drift/drift.dart';
import 'package:flexgpa/data/database/app_database.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/models/grade_tier.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Repository managing Preset 6 custom grading scales in Drift SQLite.
class GradingScaleRepository {
  const GradingScaleRepository(this._db);

  final AppDatabase _db;

  /// Watches a custom scale and its tiers reactively.
  Stream<GradingScale?> watchCustomScale({
    String scaleId = PresetGradingScales.customId,
  }) {
    final JoinedSelectStatement<HasResultSet, dynamic> query = _customScaleJoin(
      scaleId,
    );
    return query.watch().map((List<TypedResult> rows) {
      return _mapJoinedRows(rows);
    });
  }

  /// Fetches the custom scale once, or `null` if none has been saved yet.
  Future<GradingScale?> getCustomScale({
    String scaleId = PresetGradingScales.customId,
  }) async {
    final List<TypedResult> rows = await _customScaleJoin(scaleId).get();
    return _mapJoinedRows(rows);
  }

  /// Inserts or replaces the custom scale and all of its tiers atomically.
  Future<void> saveCustomScale(GradingScale scale) async {
    final DateTime now = DateTime.now();
    await _db.transaction(() async {
      await _db
          .into(_db.customGradeScales)
          .insertOnConflictUpdate(
            CustomGradeScalesCompanion.insert(
              id: scale.id,
              name: scale.name,
              defaultProcessWeight: Value<double>(scale.defaultProcessWeight),
              roundToHalf: Value<bool>(scale.roundToHalf),
              updatedAt: now,
            ),
          );

      await (_db.delete(_db.customGradeTiers)
            ..where(($CustomGradeTiersTable t) => t.scaleId.equals(scale.id)))
          .go();

      final List<GradeTier> sortedTiers = scale.sortedDescendingTiers;
      for (int i = 0; i < sortedTiers.length; i++) {
        final GradeTier tier = sortedTiers[i];
        await _db
            .into(_db.customGradeTiers)
            .insert(
              CustomGradeTiersCompanion.insert(
                scaleId: scale.id,
                letter: tier.letter.trim(),
                minScore10: tier.minScore10,
                maxScore10: tier.maxScore10,
                gpa4: tier.gpa4,
                status: tier.status.storageKey,
                classificationLabel: tier.classificationLabel,
                sortOrder: i,
              ),
            );
      }
    });
  }

  /// Deletes the saved custom scale (cascades to its tiers).
  Future<void> deleteCustomScale({
    String scaleId = PresetGradingScales.customId,
  }) async {
    await (_db.delete(_db.customGradeScales)
          ..where(($CustomGradeScalesTable t) => t.id.equals(scaleId)))
        .go();
  }

  JoinedSelectStatement<HasResultSet, dynamic> _customScaleJoin(
    String scaleId,
  ) {
    final SimpleSelectStatement<$CustomGradeScalesTable, CustomGradeScaleRow>
    base = _db.select(_db.customGradeScales)
      ..where(($CustomGradeScalesTable t) => t.id.equals(scaleId));

    return base.join(<Join<HasResultSet, dynamic>>[
      leftOuterJoin(
        _db.customGradeTiers,
        _db.customGradeTiers.scaleId.equalsExp(_db.customGradeScales.id),
      ),
    ])..orderBy(<OrderingTerm>[
      OrderingTerm.asc(_db.customGradeTiers.sortOrder),
    ]);
  }

  GradingScale? _mapJoinedRows(List<TypedResult> rows) {
    if (rows.isEmpty) return null;

    final CustomGradeScaleRow scaleRow = rows.first.readTable(
      _db.customGradeScales,
    );
    final List<GradeTier> tiers = <GradeTier>[];

    for (final TypedResult row in rows) {
      final CustomGradeTierRow? tierRow = row.readTableOrNull(
        _db.customGradeTiers,
      );
      if (tierRow != null) {
        tiers.add(
          GradeTier(
            letter: tierRow.letter,
            minScore10: tierRow.minScore10,
            maxScore10: tierRow.maxScore10,
            gpa4: tierRow.gpa4,
            status: GradePassStatus.fromStorageKey(tierRow.status),
            classificationLabel: tierRow.classificationLabel,
          ),
        );
      }
    }

    return GradingScale(
      id: scaleRow.id,
      name: scaleRow.name,
      shortLabel: scaleRow.name,
      subtitle: 'Thang điểm tùy chỉnh (${tiers.length} bậc)',
      displayUniversityName: scaleRow.name,
      tiers: tiers,
      defaultProcessWeight: scaleRow.defaultProcessWeight,
      roundToHalf: scaleRow.roundToHalf,
      isCustom: true,
    );
  }
}

final gradingScaleRepositoryProvider = Provider<GradingScaleRepository>((
  Ref ref,
) {
  return GradingScaleRepository(ref.watch(appDatabaseProvider));
});
