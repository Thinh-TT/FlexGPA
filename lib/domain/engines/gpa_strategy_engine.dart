import 'package:flexgpa/domain/engines/grading_scale_engine.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/grade_tier.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/quick_profile.dart';

/// Pure Dart engine for calculating required next-semester GPA and generating
/// 2 realistic letter-grade combinations adapted to any [GradingScale].
abstract final class GpaStrategyEngine {
  static const double _eps = 1e-6;

  /// Simulates the next semester GPA target from [profile] and optional [scale].
  static GpaStrategyResult simulate({
    required QuickProfile profile,
    GradingScale? scale,
  }) {
    final int acc = profile.accumulatedCredits < 0 ? 0 : profile.accumulatedCredits;
    final int next = profile.nextTermCredits < 0 ? 0 : profile.nextTermCredits;
    final double currentGpa = profile.currentGpa.clamp(0.0, 4.0);
    final double targetGpa = profile.targetGpa.clamp(0.0, 4.0);

    final GpaClassification currentClass =
        GradingScaleEngine.classifyCumulativeGpa(currentGpa);
    final GpaClassification targetClass =
        GradingScaleEngine.classifyCumulativeGpa(targetGpa);

    if (next <= 0) {
      return GpaStrategyResult(
        currentGpa: currentGpa,
        targetGpa: targetGpa,
        accumulatedCredits: acc,
        nextTermCredits: next,
        rawRequiredTermGpa: 0.0,
        requiredTermGpa: 0.0,
        feasibility: currentGpa >= targetGpa
            ? StrategyFeasibility.alreadyAchieved
            : StrategyFeasibility.impossible,
        maxAchievableCumulativeGpa: currentGpa,
        minAdditional40CreditsForTarget: null,
        plans: const <StrategyPlan>[],
        currentClassification: currentClass,
        targetClassification: targetClass,
      );
    }

    final double rawRequiredTermGpa = acc == 0
        ? targetGpa
        : (targetGpa * (acc + next) - currentGpa * acc) / next;

    final double maxAchievableRaw = (currentGpa * acc + 4.0 * next) / (acc + next);
    final double maxAchievableCumulativeGpa =
        GradingScaleEngine.roundToTwoDecimals(maxAchievableRaw);

    final double displayRequired = rawRequiredTermGpa <= 0.0
        ? 0.0
        : GradingScaleEngine.roundToTwoDecimals(
            rawRequiredTermGpa,
            max: 99.99,
          );

    final StrategyFeasibility feasibility = _determineFeasibility(
      rawRequired: rawRequiredTermGpa,
      roundedRequired: displayRequired,
      currentGpa: currentGpa,
      targetGpa: targetGpa,
    );

    final int? minAdditional40Credits = feasibility == StrategyFeasibility.impossible
        ? _computeMinAdditional40Credits(
            currentGpa: currentGpa,
            targetGpa: targetGpa,
            accumulatedCredits: acc,
          )
        : null;

    final List<StrategyPlan> plans = scale == null
        ? const <StrategyPlan>[]
        : _generatePlans(
            scale: scale,
            accumulatedCredits: acc,
            nextTermCredits: next,
            currentGpa: currentGpa,
            rawRequiredTermGpa: rawRequiredTermGpa,
            feasibility: feasibility,
          );

    return GpaStrategyResult(
      currentGpa: currentGpa,
      targetGpa: targetGpa,
      accumulatedCredits: acc,
      nextTermCredits: next,
      rawRequiredTermGpa: rawRequiredTermGpa,
      requiredTermGpa: displayRequired,
      feasibility: feasibility,
      maxAchievableCumulativeGpa: maxAchievableCumulativeGpa,
      minAdditional40CreditsForTarget: minAdditional40Credits,
      plans: plans,
      currentClassification: currentClass,
      targetClassification: targetClass,
    );
  }

  /// Splits [totalCredits] into standard Vietnamese course credit chunks preferring 3-credit courses.
  static List<int> splitCreditsIntoCourses(int totalCredits) {
    if (totalCredits <= 0) return const <int>[];
    if (totalCredits <= 4) return <int>[totalCredits];

    final int remainder = totalCredits % 3;
    if (remainder == 0) {
      return List<int>.filled(totalCredits ~/ 3, 3);
    }
    if (remainder == 2) {
      return <int>[...List<int>.filled(totalCredits ~/ 3, 3), 2];
    }
    // remainder == 1 and totalCredits >= 4 (e.g., 16 = 4x3 + 1x4, 7 = 3 + 4).
    final int threeCount = (totalCredits - 4) ~/ 3;
    return <int>[...List<int>.filled(threeCount, 3), 4];
  }

  static StrategyFeasibility _determineFeasibility({
    required double rawRequired,
    required double roundedRequired,
    required double currentGpa,
    required double targetGpa,
  }) {
    if (rawRequired > 4.0 + _eps) {
      return StrategyFeasibility.impossible;
    }
    if (rawRequired <= _eps ||
        (currentGpa + _eps >= targetGpa && rawRequired <= currentGpa + _eps)) {
      return StrategyFeasibility.alreadyAchieved;
    }
    if (roundedRequired <= 3.00) {
      return StrategyFeasibility.comfortable;
    }
    if (roundedRequired <= 3.49) {
      return StrategyFeasibility.balanced;
    }
    if (roundedRequired <= 3.85) {
      return StrategyFeasibility.challenging;
    }
    return StrategyFeasibility.extreme;
  }

  static int? _computeMinAdditional40Credits({
    required double currentGpa,
    required double targetGpa,
    required int accumulatedCredits,
  }) {
    if (targetGpa >= 4.0 - _eps) {
      return currentGpa >= 4.0 - _eps ? 0 : null;
    }
    final double gap = (targetGpa - currentGpa) * accumulatedCredits;
    if (gap <= 0.0) return 0;
    final double denominator = 4.0 - targetGpa;
    return (gap / denominator - _eps).ceil();
  }

  static List<StrategyPlan> _generatePlans({
    required GradingScale scale,
    required int accumulatedCredits,
    required int nextTermCredits,
    required double currentGpa,
    required double rawRequiredTermGpa,
    required StrategyFeasibility feasibility,
  }) {
    final List<int> courseCredits = splitCreditsIntoCourses(nextTermCredits);
    if (courseCredits.isEmpty) return const <StrategyPlan>[];

    final List<GradeTier> tiers = _distinctPassingTiersDescending(scale);
    if (tiers.isEmpty) return const <StrategyPlan>[];

    final double maxTierGpa = tiers.first.gpa4;
    final double minTierGpa = tiers.last.gpa4;

    if (feasibility == StrategyFeasibility.impossible ||
        rawRequiredTermGpa > maxTierGpa + _eps) {
      final StrategyPlan maxPlan = _buildSingleUniformPlan(
        id: 'balanced',
        title: 'Phương án tối đa • Kịch trần kỳ tới',
        tier: tiers.first,
        courseCredits: courseCredits,
        accumulatedCredits: accumulatedCredits,
        nextTermCredits: nextTermCredits,
        currentGpa: currentGpa,
        meetsTarget: false,
      );
      return <StrategyPlan>[maxPlan];
    }

    final double effectiveTarget = rawRequiredTermGpa < minTierGpa
        ? minTierGpa
        : rawRequiredTermGpa;

    final int count3 = courseCredits.where((int c) => c == 3).length;
    final int? otherCredit = courseCredits.cast<int?>().firstWhere(
      (int? c) => c != 3,
      orElse: () => null,
    );

    final List<_CandidateCombo> candidates = _enumerateCandidates(
      tiers: tiers,
      count3: count3,
      otherCredit: otherCredit,
      totalCredits: nextTermCredits,
      minPointsRequired: effectiveTarget * nextTermCredits - _eps,
    );

    if (candidates.isEmpty) {
      final StrategyPlan fallbackMax = _buildSingleUniformPlan(
        id: 'balanced',
        title: 'Phương án 1 • Cân bằng & An toàn',
        tier: tiers.first,
        courseCredits: courseCredits,
        accumulatedCredits: accumulatedCredits,
        nextTermCredits: nextTermCredits,
        currentGpa: currentGpa,
        meetsTarget: maxTierGpa + _eps >= rawRequiredTermGpa,
      );
      return <StrategyPlan>[fallbackMax];
    }

    // Plan 1: Closest to effectiveTarget (>= effectiveTarget) with lowest dispersion.
    candidates.sort((_CandidateCombo a, _CandidateCombo b) {
      final double diffA = (a.termGpa - effectiveTarget).abs();
      final double diffB = (b.termGpa - effectiveTarget).abs();
      final int diffCmp = _compareWithTol(diffA, diffB, 1e-4);
      if (diffCmp != 0) return diffCmp;

      final int rangeCmp = _compareWithTol(a.range, b.range, 1e-4);
      if (rangeCmp != 0) return rangeCmp;

      final int varCmp = _compareWithTol(a.variance, b.variance, 1e-5);
      if (varCmp != 0) return varCmp;

      return a.distinctTiers.compareTo(b.distinctTiers);
    });

    final _CandidateCombo bestPlan1 = candidates.first;

    // Plan 2: +0.05 to +0.20 above Plan 1 (breakthrough), or fallback safely.
    final double minPlan2Gpa = bestPlan1.termGpa + 0.05 - 1e-4;
    final double maxPlan2Gpa = bestPlan1.termGpa + 0.20 + 1e-4;

    final List<_CandidateCombo> preferredBreakthrough = candidates
        .where(
          (_CandidateCombo c) =>
              c.termGpa >= minPlan2Gpa && c.termGpa <= maxPlan2Gpa,
        )
        .toList();

    _CandidateCombo? bestPlan2;
    if (preferredBreakthrough.isNotEmpty) {
      preferredBreakthrough.sort((_CandidateCombo a, _CandidateCombo b) {
        // Prefer balanced dispersion first, then closest to +0.10..+0.12 jump.
        final int rangeCmp = _compareWithTol(a.range, b.range, 1e-4);
        if (rangeCmp != 0) return rangeCmp;

        final double idealGpa = bestPlan1.termGpa + 0.11;
        final int distCmp = _compareWithTol(
          (a.termGpa - idealGpa).abs(),
          (b.termGpa - idealGpa).abs(),
          1e-4,
        );
        if (distCmp != 0) return distCmp;

        return _compareWithTol(a.variance, b.variance, 1e-5);
      });
      bestPlan2 = preferredBreakthrough.first;
    } else {
      final List<_CandidateCombo> higherCombos = candidates
          .where((_CandidateCombo c) => c.termGpa > bestPlan1.termGpa + 1e-4)
          .toList();
      if (higherCombos.isNotEmpty) {
        higherCombos.sort((_CandidateCombo a, _CandidateCombo b) {
          final int gpaCmp = _compareWithTol(a.termGpa, b.termGpa, 1e-4);
          if (gpaCmp != 0) return gpaCmp;
          final int rangeCmp = _compareWithTol(a.range, b.range, 1e-4);
          if (rangeCmp != 0) return rangeCmp;
          return _compareWithTol(a.variance, b.variance, 1e-5);
        });
        bestPlan2 = higherCombos.first;
      }
    }

    final StrategyPlan plan1 = _toStrategyPlan(
      id: 'balanced',
      title: 'Phương án 1 • Cân bằng & An toàn',
      combo: bestPlan1,
      tiers: tiers,
      courseCredits: courseCredits,
      accumulatedCredits: accumulatedCredits,
      nextTermCredits: nextTermCredits,
      currentGpa: currentGpa,
      rawRequiredTermGpa: rawRequiredTermGpa,
    );

    // If Plan 1 is already Full top tier, keep a safe backup if there are multiple courses
    // and reducing 1 course by 1 tier still meets target; otherwise keep max plan.
    if (bestPlan2 == null) {
      final StrategyPlan? safeBackup = _tryBuildSafeBackupPlan(
        tiers: tiers,
        count3: count3,
        otherCredit: otherCredit,
        courseCredits: courseCredits,
        accumulatedCredits: accumulatedCredits,
        nextTermCredits: nextTermCredits,
        currentGpa: currentGpa,
        rawRequiredTermGpa: rawRequiredTermGpa,
      );
      if (safeBackup != null) {
        return <StrategyPlan>[plan1, safeBackup];
      }
      return <StrategyPlan>[
        plan1,
        _toStrategyPlan(
          id: 'breakthrough',
          title: 'Phương án 2 • Mức tối đa tuyệt đối',
          combo: bestPlan1,
          tiers: tiers,
          courseCredits: courseCredits,
          accumulatedCredits: accumulatedCredits,
          nextTermCredits: nextTermCredits,
          currentGpa: currentGpa,
          rawRequiredTermGpa: rawRequiredTermGpa,
        ),
      ];
    }

    final StrategyPlan plan2 = _toStrategyPlan(
      id: 'breakthrough',
      title: 'Phương án 2 • Bứt phá toàn diện',
      combo: bestPlan2,
      tiers: tiers,
      courseCredits: courseCredits,
      accumulatedCredits: accumulatedCredits,
      nextTermCredits: nextTermCredits,
      currentGpa: currentGpa,
      rawRequiredTermGpa: rawRequiredTermGpa,
    );

    return <StrategyPlan>[plan1, plan2];
  }

  static StrategyPlan? _tryBuildSafeBackupPlan({
    required List<GradeTier> tiers,
    required int count3,
    required int? otherCredit,
    required List<int> courseCredits,
    required int accumulatedCredits,
    required int nextTermCredits,
    required double currentGpa,
    required double rawRequiredTermGpa,
  }) {
    if (tiers.length < 2 || courseCredits.length < 2) return null;

    final List<int> tierCredits = List<int>.filled(tiers.length, 0);
    final List<int> tierCounts = List<int>.filled(tiers.length, 0);

    // Drop 1 course (preferring the smaller-credit course if available) to the 2nd tier.
    if (otherCredit != null && otherCredit < 3) {
      tierCredits[0] = count3 * 3;
      tierCounts[0] = count3;
      tierCredits[1] = otherCredit;
      tierCounts[1] = 1;
    } else if (count3 > 0) {
      tierCredits[0] = (count3 - 1) * 3 + (otherCredit ?? 0);
      tierCounts[0] = (count3 - 1) + (otherCredit != null ? 1 : 0);
      tierCredits[1] = 3;
      tierCounts[1] = 1;
    } else {
      return null;
    }

    final double totalPoints =
        tierCredits[0] * tiers[0].gpa4 + tierCredits[1] * tiers[1].gpa4;
    final double termGpa = totalPoints / nextTermCredits;
    if (termGpa + _eps < rawRequiredTermGpa) {
      return null;
    }

    final _CandidateCombo backup = _CandidateCombo.fromArrays(
      tiers: tiers,
      tierCounts: tierCounts,
      tierCredits: tierCredits,
      totalCredits: nextTermCredits,
    );

    return _toStrategyPlan(
      id: 'breakthrough',
      title: 'Phương án 2 • Dự phòng an toàn',
      combo: backup,
      tiers: tiers,
      courseCredits: courseCredits,
      accumulatedCredits: accumulatedCredits,
      nextTermCredits: nextTermCredits,
      currentGpa: currentGpa,
      rawRequiredTermGpa: rawRequiredTermGpa,
    );
  }

  static List<GradeTier> _distinctPassingTiersDescending(GradingScale scale) {
    final List<GradeTier> sorted = scale.sortedDescendingTiers
        .where((GradeTier t) => t.isPassing)
        .toList();
    if (sorted.isEmpty) {
      return scale.sortedDescendingTiers;
    }
    return sorted;
  }

  static List<_CandidateCombo> _enumerateCandidates({
    required List<GradeTier> tiers,
    required int count3,
    required int? otherCredit,
    required int totalCredits,
    required double minPointsRequired,
  }) {
    final List<_CandidateCombo> results = <_CandidateCombo>[];
    final int m = tiers.length;
    final double maxOtherPoints =
        otherCredit != null ? otherCredit * tiers.first.gpa4 : 0.0;

    final List<int> counts3 = List<int>.filled(m, 0);

    void dfs3(int tierIdx, int remaining, double pointsSoFar, int usedTiers) {
      if (tierIdx == m - 1) {
        final double finalPoints3 =
            pointsSoFar + remaining * 3 * tiers[tierIdx].gpa4;
        if (finalPoints3 + maxOtherPoints < minPointsRequired) return;

        counts3[tierIdx] = remaining;
        final int finalUsed = usedTiers + (remaining > 0 ? 1 : 0);
        if (finalUsed <= 3) {
          _attachOtherAndCollect(
            tiers: tiers,
            counts3: counts3,
            otherCredit: otherCredit,
            totalCredits: totalCredits,
            points3: finalPoints3,
            minPointsRequired: minPointsRequired,
            results: results,
          );
        }
        counts3[tierIdx] = 0;
        return;
      }

      if (remaining == 0) {
        if (pointsSoFar + maxOtherPoints < minPointsRequired) return;
        _attachOtherAndCollect(
          tiers: tiers,
          counts3: counts3,
          otherCredit: otherCredit,
          totalCredits: totalCredits,
          points3: pointsSoFar,
          minPointsRequired: minPointsRequired,
          results: results,
        );
        return;
      }

      final double maxPossibleFromHere =
          pointsSoFar + remaining * 3 * tiers[tierIdx].gpa4 + maxOtherPoints;
      if (maxPossibleFromHere < minPointsRequired) return;

      // Limit distinct tiers for realistic balanced plans (max 3 distinct tiers).
      if (usedTiers >= 3) {
        dfs3(m - 1, remaining, pointsSoFar, usedTiers);
        return;
      }

      for (int c = remaining; c >= 0; c--) {
        counts3[tierIdx] = c;
        dfs3(
          tierIdx + 1,
          remaining - c,
          pointsSoFar + c * 3 * tiers[tierIdx].gpa4,
          usedTiers + (c > 0 ? 1 : 0),
        );
      }
      counts3[tierIdx] = 0;
    }

    dfs3(0, count3, 0.0, 0);
    return results;
  }

  static void _attachOtherAndCollect({
    required List<GradeTier> tiers,
    required List<int> counts3,
    required int? otherCredit,
    required int totalCredits,
    required double points3,
    required double minPointsRequired,
    required List<_CandidateCombo> results,
  }) {
    if (otherCredit == null) {
      if (points3 < minPointsRequired) return;
      final List<int> tierCounts = List<int>.of(counts3);
      final List<int> tierCredits = List<int>.generate(
        tiers.length,
        (int i) => counts3[i] * 3,
      );
      results.add(
        _CandidateCombo.fromArrays(
          tiers: tiers,
          tierCounts: tierCounts,
          tierCredits: tierCredits,
          totalCredits: totalCredits,
        ),
      );
      return;
    }

    for (int j = 0; j < tiers.length; j++) {
      final double totalPoints = points3 + otherCredit * tiers[j].gpa4;
      if (totalPoints < minPointsRequired) continue;

      final List<int> tierCounts = List<int>.of(counts3);
      tierCounts[j] += 1;

      int distinct = 0;
      for (final int count in tierCounts) {
        if (count > 0) distinct++;
      }
      if (distinct > 3) continue;

      final List<int> tierCredits = List<int>.generate(
        tiers.length,
        (int i) => counts3[i] * 3 + (i == j ? otherCredit : 0),
      );
      results.add(
        _CandidateCombo.fromArrays(
          tiers: tiers,
          tierCounts: tierCounts,
          tierCredits: tierCredits,
          totalCredits: totalCredits,
        ),
      );
    }
  }

  static StrategyPlan _buildSingleUniformPlan({
    required String id,
    required String title,
    required GradeTier tier,
    required List<int> courseCredits,
    required int accumulatedCredits,
    required int nextTermCredits,
    required double currentGpa,
    required bool meetsTarget,
  }) {
    final double termGpa = GradingScaleEngine.roundToTwoDecimals(tier.gpa4);
    final double projectedCumRaw =
        (accumulatedCredits * currentGpa + nextTermCredits * tier.gpa4) /
        (accumulatedCredits + nextTermCredits);
    final double projectedCum = GradingScaleEngine.roundToTwoDecimals(
      projectedCumRaw,
    );
    final double deltaCum = _roundDeltaTwoDecimals(
      projectedCumRaw - currentGpa,
    );

    return StrategyPlan(
      id: id,
      title: title,
      buckets: <GradeBucketCount>[
        GradeBucketCount(
          tier: tier,
          courseCount: courseCredits.length,
          totalCredits: nextTermCredits,
        ),
      ],
      courseCreditsBreakdown: courseCredits,
      projectedTermGpa: termGpa,
      projectedCumulativeGpa: projectedCum,
      deltaCumulativeGpa: deltaCum,
      meetsTarget: meetsTarget,
    );
  }

  static StrategyPlan _toStrategyPlan({
    required String id,
    required String title,
    required _CandidateCombo combo,
    required List<GradeTier> tiers,
    required List<int> courseCredits,
    required int accumulatedCredits,
    required int nextTermCredits,
    required double currentGpa,
    required double rawRequiredTermGpa,
  }) {
    final List<GradeBucketCount> buckets = <GradeBucketCount>[];
    for (int i = 0; i < tiers.length; i++) {
      if (combo.tierCounts[i] > 0) {
        buckets.add(
          GradeBucketCount(
            tier: tiers[i],
            courseCount: combo.tierCounts[i],
            totalCredits: combo.tierCredits[i],
          ),
        );
      }
    }

    final double rawProjectedCum =
        (accumulatedCredits * currentGpa + combo.termGpa * nextTermCredits) /
        (accumulatedCredits + nextTermCredits);
    final double projectedTermGpa =
        GradingScaleEngine.roundToTwoDecimals(combo.termGpa);
    final double projectedCum =
        GradingScaleEngine.roundToTwoDecimals(rawProjectedCum);
    final double deltaCum = _roundDeltaTwoDecimals(
      rawProjectedCum - currentGpa,
    );

    return StrategyPlan(
      id: id,
      title: title,
      buckets: buckets,
      courseCreditsBreakdown: courseCredits,
      projectedTermGpa: projectedTermGpa,
      projectedCumulativeGpa: projectedCum,
      deltaCumulativeGpa: deltaCum,
      meetsTarget: combo.termGpa + _eps >= rawRequiredTermGpa,
    );
  }

  static double _roundDeltaTwoDecimals(double delta) {
    final double rounded = double.parse(delta.toStringAsFixed(2));
    return rounded == 0.0 ? 0.0 : rounded;
  }

  static int _compareWithTol(double a, double b, double tol) {
    if ((a - b).abs() <= tol) return 0;
    return a < b ? -1 : 1;
  }
}

class _CandidateCombo {
  const _CandidateCombo({
    required this.tierCounts,
    required this.tierCredits,
    required this.termGpa,
    required this.range,
    required this.variance,
    required this.distinctTiers,
  });

  factory _CandidateCombo.fromArrays({
    required List<GradeTier> tiers,
    required List<int> tierCounts,
    required List<int> tierCredits,
    required int totalCredits,
  }) {
    double totalPoints = 0.0;
    double maxGpa = -1.0;
    double minGpa = 5.0;
    int distinct = 0;

    for (int i = 0; i < tiers.length; i++) {
      if (tierCounts[i] > 0) {
        distinct++;
        final double g = tiers[i].gpa4;
        totalPoints += tierCredits[i] * g;
        if (g > maxGpa) maxGpa = g;
        if (g < minGpa) minGpa = g;
      }
    }

    final double mean = totalPoints / totalCredits;
    double varianceSum = 0.0;
    for (int i = 0; i < tiers.length; i++) {
      if (tierCredits[i] > 0) {
        final double diff = tiers[i].gpa4 - mean;
        varianceSum += tierCredits[i] * diff * diff;
      }
    }

    return _CandidateCombo(
      tierCounts: tierCounts,
      tierCredits: tierCredits,
      termGpa: mean,
      range: (maxGpa - minGpa).clamp(0.0, 4.0),
      variance: varianceSum / totalCredits,
      distinctTiers: distinct,
    );
  }

  final List<int> tierCounts;
  final List<int> tierCredits;
  final double termGpa;
  final double range;
  final double variance;
  final int distinctTiers;
}
