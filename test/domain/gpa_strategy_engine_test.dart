import 'package:flexgpa/domain/engines/gpa_strategy_engine.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/quick_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GpaStrategyEngine.simulate', () {
    test('matches Spec demo case (135, 85, 3.15, 18, target 3.25) on HUTECH', () {
      const QuickProfile profile = QuickProfile(
        totalProgramCredits: 135,
        accumulatedCredits: 85,
        currentGpa: 3.15,
        nextTermCredits: 18,
        targetGpa: 3.25,
      );

      final GpaStrategyResult result = GpaStrategyEngine.simulate(
        profile: profile,
        scale: PresetGradingScales.hutech,
      );

      expect(result.requiredTermGpa, 3.72);
      expect(result.feasibility, StrategyFeasibility.challenging);
      expect(result.plans.length, 2);

      final StrategyPlan plan1 = result.plans[0];
      final StrategyPlan plan2 = result.plans[1];

      expect(plan1.meetsTarget, isTrue);
      expect(plan1.projectedTermGpa, greaterThanOrEqualTo(3.72));
      // 3A + 3B+ = 3.75 is the tightest balanced match on HUTECH for 3.7222.
      expect(plan1.projectedTermGpa, 3.75);
      expect(plan1.buckets.map((b) => b.tier.letter), <String>['A', 'B+']);

      expect(plan2.meetsTarget, isTrue);
      expect(plan2.projectedTermGpa, greaterThan(plan1.projectedTermGpa));
      expect(plan2.projectedTermGpa, 3.83);
      expect(plan2.projectedCumulativeGpa, 3.27);
    });

    test('returns empty plans safely when activeScale is null', () {
      const QuickProfile profile = QuickProfile.initial();
      final GpaStrategyResult result = GpaStrategyEngine.simulate(
        profile: profile,
        scale: null,
      );

      expect(result.requiredTermGpa, 3.72);
      expect(result.plans, isEmpty);
    });

    test('adapts letter-grade plans to aPlus37 and ueh grading scales', () {
      const QuickProfile profile = QuickProfile(
        accumulatedCredits: 60,
        currentGpa: 3.10,
        nextTermCredits: 15,
        targetGpa: 3.28,
      );

      // Required term GPA = (3.28 * 75 - 3.10 * 60) / 15 = (246 - 186) / 15 = 4.00
      final GpaStrategyResult aPlusRes = GpaStrategyEngine.simulate(
        profile: profile,
        scale: PresetGradingScales.aPlus37,
      );
      expect(aPlusRes.requiredTermGpa, 4.00);
      expect(aPlusRes.feasibility, StrategyFeasibility.extreme);
      expect(aPlusRes.plans.first.buckets.first.tier.letter, 'A+');

      // Ensure UEH never recommends D (which is fail on UEH) even for low targets.
      const QuickProfile lowTarget = QuickProfile(
        accumulatedCredits: 60,
        currentGpa: 2.20,
        nextTermCredits: 15,
        targetGpa: 2.00,
      );
      final GpaStrategyResult uehRes = GpaStrategyEngine.simulate(
        profile: lowTarget,
        scale: PresetGradingScales.ueh,
      );
      for (final StrategyPlan plan in uehRes.plans) {
        for (final GradeBucketCount bucket in plan.buckets) {
          expect(bucket.tier.isPassing, isTrue);
          expect(bucket.tier.letter, isNot('D'));
        }
      }
    });

    test('handles alreadyAchieved and negative raw required GPA safely', () {
      const QuickProfile profile = QuickProfile(
        accumulatedCredits: 90,
        currentGpa: 3.55,
        nextTermCredits: 18,
        targetGpa: 3.20,
      );

      final GpaStrategyResult result = GpaStrategyEngine.simulate(
        profile: profile,
        scale: PresetGradingScales.standardPlus,
      );

      expect(result.feasibility, StrategyFeasibility.alreadyAchieved);
      expect(result.requiredTermGpa, greaterThanOrEqualTo(0.0));
      expect(result.requiredTermGpa.isNaN, isFalse);
      expect(result.plans, isNotEmpty);

      // Extreme surplus where rawRequiredTermGpa < 0
      const QuickProfile hugeSurplus = QuickProfile(
        accumulatedCredits: 100,
        currentGpa: 3.80,
        nextTermCredits: 15,
        targetGpa: 2.50,
      );
      final GpaStrategyResult negRes = GpaStrategyEngine.simulate(
        profile: hugeSurplus,
        scale: PresetGradingScales.standardPlus,
      );
      expect(negRes.rawRequiredTermGpa, lessThan(0.0));
      expect(negRes.requiredTermGpa, 0.0);
      expect(negRes.feasibility, StrategyFeasibility.alreadyAchieved);
    });

    test('handles impossible target (> 4.00) with max achievable metrics', () {
      const QuickProfile profile = QuickProfile(
        accumulatedCredits: 85,
        currentGpa: 3.15,
        nextTermCredits: 18,
        targetGpa: 3.60,
      );

      final GpaStrategyResult result = GpaStrategyEngine.simulate(
        profile: profile,
        scale: PresetGradingScales.hutech,
      );

      expect(result.feasibility, StrategyFeasibility.impossible);
      expect(result.requiredTermGpa, greaterThan(4.0));
      // Max with 18 TC of 4.0 = (267.75 + 72) / 103 = 339.75 / 103 = 3.2985 -> 3.30
      expect(result.maxAchievableCumulativeGpa, 3.30);
      // Additional 4.0 credits needed = ceil((3.60 - 3.15) * 85 / 0.40) = ceil(95.625) = 96
      expect(result.minAdditional40CreditsForTarget, 96);
      expect(result.plans.first.meetsTarget, isFalse);
    });

    test('handles first-year student with accumulatedCredits == 0', () {
      const QuickProfile freshman = QuickProfile(
        accumulatedCredits: 0,
        currentGpa: 0.0,
        nextTermCredits: 16,
        targetGpa: 3.40,
      );

      final GpaStrategyResult result = GpaStrategyEngine.simulate(
        profile: freshman,
        scale: PresetGradingScales.basic5,
      );

      expect(result.requiredTermGpa, 3.40);
      expect(result.feasibility, StrategyFeasibility.balanced);
      expect(result.plans.length, 2);
      expect(result.plans[0].meetsTarget, isTrue);
    });

    test('handles credit counts not divisible by 3 (17, 16, 2, 1)', () {
      for (final int credits in <int>[17, 16, 2, 1, 7, 19]) {
        final List<int> chunks = GpaStrategyEngine.splitCreditsIntoCourses(
          credits,
        );
        final int sum = chunks.fold<int>(0, (int a, int b) => a + b);
        expect(sum, credits);

        final GpaStrategyResult res = GpaStrategyEngine.simulate(
          profile: QuickProfile(
            accumulatedCredits: 40,
            currentGpa: 3.00,
            nextTermCredits: credits,
            targetGpa: 3.15,
          ),
          scale: PresetGradingScales.hutech,
        );

        for (final StrategyPlan plan in res.plans) {
          final int bucketCredits = plan.buckets.fold<int>(
            0,
            (int acc, GradeBucketCount b) => acc + b.totalCredits,
          );
          final int bucketCourses = plan.buckets.fold<int>(
            0,
            (int acc, GradeBucketCount b) => acc + b.courseCount,
          );
          expect(bucketCredits, credits);
          expect(bucketCourses, chunks.length);
        }
      }
    });
  });
}
