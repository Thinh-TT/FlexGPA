import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/grade_tier.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';

/// Pure Dart engine for rounding scores, converting 10-point scores, classifying GPA,
/// and validating custom grading scales.
abstract final class GradingScaleEngine {
  static const double _eps = 1e-9;

  /// Rounds a 10-point score to the nearest 0.5 step within `[0.0, 10.0]`.
  static double roundToHalf(double score) {
    final double clamped = score.clamp(0.0, 10.0);
    return (((clamped * 2.0) + _eps).round() / 2.0).clamp(0.0, 10.0);
  }

  /// Normalizes a 10-point score to 1 decimal place to prevent IEEE-754 boundary drift.
  static double roundToOneDecimal(double score) {
    final double clamped = score.clamp(0.0, 10.0);
    return (((clamped * 10.0) + _eps).round() / 10.0).clamp(0.0, 10.0);
  }

  /// Rounds a numeric value (e.g., GPA) to 2 decimal places within `[0.0, max]`.
  static double roundToTwoDecimals(double value, {double max = 4.0}) {
    final double clamped = value.clamp(0.0, max);
    return (((clamped * 100.0) + _eps).round() / 100.0).clamp(0.0, max);
  }

  /// Converts a 10-point [score10] to the matching [GradeTier] on [scale].
  static GradeTier convertScore10(double score10, GradingScale scale) {
    final double normalized = roundToOneDecimal(score10);
    final List<GradeTier> sorted = scale.sortedDescendingTiers;

    for (final GradeTier tier in sorted) {
      final double min10 = roundToOneDecimal(tier.minScore10);
      final double max10 = roundToOneDecimal(tier.maxScore10);
      if (normalized >= min10 && normalized <= max10) {
        return tier;
      }
    }

    // Defensive fallback if an unvalidated scale has minor gaps.
    for (final GradeTier tier in sorted) {
      if (normalized >= roundToOneDecimal(tier.minScore10)) {
        return tier;
      }
    }
    return sorted.last;
  }

  /// Classifies cumulative GPA into standard Vietnamese credit-system standings.
  static GpaClassification classifyCumulativeGpa(double gpa) {
    final double normalized = roundToTwoDecimals(gpa);
    if (normalized >= GpaClassification.excellent.minCutoff) {
      return GpaClassification.excellent;
    }
    if (normalized >= GpaClassification.veryGood.minCutoff) {
      return GpaClassification.veryGood;
    }
    if (normalized >= GpaClassification.good.minCutoff) {
      return GpaClassification.good;
    }
    if (normalized >= GpaClassification.average.minCutoff) {
      return GpaClassification.average;
    }
    if (normalized >= GpaClassification.weak.minCutoff) {
      return GpaClassification.weak;
    }
    return GpaClassification.poor;
  }

  /// Validates that [tiers] form a contiguous, non-overlapping `[0.0, 10.0]` scale
  /// with unique letters and strictly descending 4.0 GPA values from top to bottom.
  static ScaleValidationResult validateCustomScale(List<GradeTier> tiers) {
    final List<ScaleValidationError> errors = <ScaleValidationError>[];

    if (tiers.length < 2) {
      errors.add(
        const ScaleValidationError(
          message: 'Thang điểm phải có ít nhất 2 bậc điểm.',
        ),
      );
      return ScaleValidationResult(isValid: false, errors: errors);
    }

    final Map<String, int> seenLetters = <String, int>{};
    final List<_IndexedTier> indexed = <_IndexedTier>[];

    for (int i = 0; i < tiers.length; i++) {
      final GradeTier tier = tiers[i];
      final String trimmedLetter = tier.letter.trim();
      final String normalizedLetter = trimmedLetter.toUpperCase();

      if (trimmedLetter.isEmpty) {
        errors.add(
          ScaleValidationError(
            tierIndex: i,
            message: 'Tên điểm chữ không được để trống.',
          ),
        );
      } else if (seenLetters.containsKey(normalizedLetter)) {
        errors.add(
          ScaleValidationError(
            tierIndex: i,
            message: 'Điểm chữ "$trimmedLetter" bị trùng lặp.',
          ),
        );
      } else {
        seenLetters[normalizedLetter] = i;
      }

      if (tier.minScore10.isNaN ||
          tier.maxScore10.isNaN ||
          tier.minScore10 < 0.0 ||
          tier.minScore10 > 10.0 ||
          tier.maxScore10 < 0.0 ||
          tier.maxScore10 > 10.0) {
        errors.add(
          ScaleValidationError(
            tierIndex: i,
            message: 'Khoảng điểm hệ 10 của "$trimmedLetter" phải nằm trong 0.0 – 10.0.',
          ),
        );
      }

      final double min10 = roundToOneDecimal(tier.minScore10);
      final double max10 = roundToOneDecimal(tier.maxScore10);
      if (min10 > max10) {
        errors.add(
          ScaleValidationError(
            tierIndex: i,
            message: 'Điểm cận dưới ($min10) không được lớn hơn cận trên ($max10).',
          ),
        );
      }

      if (tier.gpa4.isNaN || tier.gpa4 < 0.0 || tier.gpa4 > 4.0) {
        errors.add(
          ScaleValidationError(
            tierIndex: i,
            message: 'Điểm hệ 4 của "$trimmedLetter" phải nằm trong 0.0 – 4.0.',
          ),
        );
      }

      indexed.add(
        _IndexedTier(
          originalIndex: i,
          letter: trimmedLetter.isEmpty ? 'Bậc ${i + 1}' : trimmedLetter,
          min10: min10,
          max10: max10,
          gpa4: tier.gpa4,
        ),
      );
    }

    indexed.sort((_IndexedTier a, _IndexedTier b) {
      final int minCmp = a.min10.compareTo(b.min10);
      return minCmp != 0 ? minCmp : a.max10.compareTo(b.max10);
    });

    if (indexed.first.min10 != 0.0) {
      errors.add(
        ScaleValidationError(
          tierIndex: indexed.first.originalIndex,
          message:
              'Bậc thấp nhất ("${indexed.first.letter}") phải bắt đầu từ 0.0 (hiện tại: ${indexed.first.min10.toStringAsFixed(1)}).',
        ),
      );
    }

    if (indexed.last.max10 != 10.0) {
      errors.add(
        ScaleValidationError(
          tierIndex: indexed.last.originalIndex,
          message:
              'Bậc cao nhất ("${indexed.last.letter}") phải kết thúc ở 10.0 (hiện tại: ${indexed.last.max10.toStringAsFixed(1)}).',
        ),
      );
    }

    for (int i = 0; i < indexed.length - 1; i++) {
      final _IndexedTier lower = indexed[i];
      final _IndexedTier higher = indexed[i + 1];
      final double expectedNextMin = roundToOneDecimal(lower.max10 + 0.1);

      if (higher.min10 <= lower.max10) {
        errors.add(
          ScaleValidationError(
            tierIndex: higher.originalIndex,
            message:
                'Khoảng điểm "${lower.letter}" (${lower.min10.toStringAsFixed(1)}–${lower.max10.toStringAsFixed(1)}) và "${higher.letter}" (${higher.min10.toStringAsFixed(1)}–${higher.max10.toStringAsFixed(1)}) bị chồng lên nhau.',
          ),
        );
      } else if ((higher.min10 - expectedNextMin).abs() > 1e-6) {
        errors.add(
          ScaleValidationError(
            tierIndex: higher.originalIndex,
            message:
                'Bị hở khoảng giữa "${lower.letter}" (tối đa ${lower.max10.toStringAsFixed(1)}) và "${higher.letter}" (tối thiểu ${higher.min10.toStringAsFixed(1)}). Cần nối tiếp tại ${expectedNextMin.toStringAsFixed(1)}.',
          ),
        );
      }

      if (higher.gpa4 <= lower.gpa4 + 1e-9) {
        errors.add(
          ScaleValidationError(
            tierIndex: higher.originalIndex,
            message:
                'Điểm hệ 4 của "${higher.letter}" (${higher.gpa4}) phải lớn hơn "${lower.letter}" (${lower.gpa4}).',
          ),
        );
      }
    }

    return ScaleValidationResult(isValid: errors.isEmpty, errors: errors);
  }
}

class _IndexedTier {
  const _IndexedTier({
    required this.originalIndex,
    required this.letter,
    required this.min10,
    required this.max10,
    required this.gpa4,
  });

  final int originalIndex;
  final String letter;
  final double min10;
  final double max10;
  final double gpa4;
}
