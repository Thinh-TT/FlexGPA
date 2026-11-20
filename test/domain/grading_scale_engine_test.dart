import 'package:flexgpa/domain/engines/grading_scale_engine.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/grade_tier.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GradingScaleEngine rounding', () {
    test('roundToHalf rounds to nearest 0.5 step and clamps [0, 10]', () {
      expect(GradingScaleEngine.roundToHalf(7.24), 7.0);
      expect(GradingScaleEngine.roundToHalf(7.25), 7.5);
      expect(GradingScaleEngine.roundToHalf(7.74), 7.5);
      expect(GradingScaleEngine.roundToHalf(7.75), 8.0);
      expect(GradingScaleEngine.roundToHalf(8.25), 8.5);
      expect(GradingScaleEngine.roundToHalf(-1.2), 0.0);
      expect(GradingScaleEngine.roundToHalf(10.8), 10.0);
    });

    test('roundToOneDecimal eliminates floating-point boundary drift', () {
      expect(GradingScaleEngine.roundToOneDecimal(7.7 * 0.4 + 7.8 * 0.6), 7.8);
      expect(GradingScaleEngine.roundToOneDecimal(7.05), 7.1);
      expect(GradingScaleEngine.roundToOneDecimal(8.45), 8.5);
      expect(GradingScaleEngine.roundToOneDecimal(8.449), 8.4);
      expect(GradingScaleEngine.roundToOneDecimal(-0.5), 0.0);
      expect(GradingScaleEngine.roundToOneDecimal(10.5), 10.0);
    });
  });

  group('GradingScaleEngine 5 preset conversions', () {
    test('all 5 built-in presets pass validation and cover 0.0 to 10.0', () {
      expect(PresetGradingScales.allPresets.length, 5);
      for (final GradingScale scale in PresetGradingScales.allPresets) {
        final ScaleValidationResult validation =
            GradingScaleEngine.validateCustomScale(scale.tiers);
        expect(
          validation.isValid,
          isTrue,
          reason: '${scale.id} errors: ${validation.errors}',
        );

        // Sweep every 0.05 increment from 0.00 to 10.00 to verify no gaps.
        for (int step = 0; step <= 200; step++) {
          final double score = step * 0.05;
          final GradeTier tier = GradingScaleEngine.convertScore10(
            score,
            scale,
          );
          final double rounded = GradingScaleEngine.roundToOneDecimal(score);
          expect(
            rounded >= tier.minScore10 && rounded <= tier.maxScore10,
            isTrue,
            reason:
                '${scale.id} score=$score (rounded=$rounded) matched wrong tier $tier',
          );
        }
      }
    });

    test('HUTECH Article 15 boundaries map accurately', () {
      const GradingScale hutech = PresetGradingScales.hutech;
      expect(hutech.defaultProcessWeight, 0.5);
      expect(hutech.roundToHalf, isTrue);

      expect(GradingScaleEngine.convertScore10(10.0, hutech).letter, 'A');
      expect(GradingScaleEngine.convertScore10(8.5, hutech).letter, 'A');
      expect(GradingScaleEngine.convertScore10(8.4, hutech).letter, 'B+');
      expect(GradingScaleEngine.convertScore10(7.8, hutech).letter, 'B+');
      expect(GradingScaleEngine.convertScore10(7.7, hutech).letter, 'B');
      expect(GradingScaleEngine.convertScore10(7.0, hutech).letter, 'B');
      expect(GradingScaleEngine.convertScore10(6.9, hutech).letter, 'C+');
      expect(GradingScaleEngine.convertScore10(6.3, hutech).letter, 'C+');
      expect(GradingScaleEngine.convertScore10(6.2, hutech).letter, 'C');
      expect(GradingScaleEngine.convertScore10(5.5, hutech).letter, 'C');

      final GradeTier dPlus = GradingScaleEngine.convertScore10(4.8, hutech);
      expect(dPlus.letter, 'D+');
      expect(dPlus.gpa4, 1.5);
      expect(dPlus.isConditionalPass, isTrue);

      final GradeTier dTier = GradingScaleEngine.convertScore10(4.0, hutech);
      expect(dTier.letter, 'D');
      expect(dTier.gpa4, 1.0);
      expect(dTier.isConditionalPass, isTrue);

      final GradeTier fPlus = GradingScaleEngine.convertScore10(3.9, hutech);
      expect(fPlus.letter, 'F+');
      expect(fPlus.gpa4, 0.5);
      expect(fPlus.isFail, isTrue);

      expect(GradingScaleEngine.convertScore10(2.9, hutech).letter, 'F');
      expect(GradingScaleEngine.convertScore10(0.0, hutech).letter, 'F');
    });

    test('standardPlus (IUH/HUIT/VLU/HUST) boundaries map accurately', () {
      const GradingScale scale = PresetGradingScales.standardPlus;
      expect(GradingScaleEngine.convertScore10(8.5, scale).letter, 'A');
      expect(GradingScaleEngine.convertScore10(8.0, scale).letter, 'B+');
      expect(GradingScaleEngine.convertScore10(7.9, scale).letter, 'B');
      expect(GradingScaleEngine.convertScore10(6.5, scale).letter, 'C+');
      expect(GradingScaleEngine.convertScore10(6.4, scale).letter, 'C');
      expect(GradingScaleEngine.convertScore10(5.0, scale).letter, 'D+');
      expect(GradingScaleEngine.convertScore10(4.9, scale).letter, 'D');
      expect(GradingScaleEngine.convertScore10(3.9, scale).letter, 'F');
    });

    test('aPlus37 (HCMUTE/VNU/CTU) maps A+ = 4.0 and A = 3.7', () {
      const GradingScale scale = PresetGradingScales.aPlus37;
      final GradeTier aPlus = GradingScaleEngine.convertScore10(9.0, scale);
      expect(aPlus.letter, 'A+');
      expect(aPlus.gpa4, 4.0);

      final GradeTier aTier = GradingScaleEngine.convertScore10(8.5, scale);
      expect(aTier.letter, 'A');
      expect(aTier.gpa4, 3.7);
      expect(GradingScaleEngine.convertScore10(8.9, scale).letter, 'A');
    });

    test('UEH requires >= 5.0 (D+) to pass and treats D and F+ as fail', () {
      const GradingScale ueh = PresetGradingScales.ueh;
      final GradeTier dPlus = GradingScaleEngine.convertScore10(5.0, ueh);
      expect(dPlus.letter, 'D+');
      expect(dPlus.isPassing, isTrue);
      expect(dPlus.isConditionalPass, isTrue);

      final GradeTier dTier = GradingScaleEngine.convertScore10(4.9, ueh);
      expect(dTier.letter, 'D');
      expect(dTier.gpa4, 1.0);
      expect(dTier.isFail, isTrue);

      final GradeTier fPlus = GradingScaleEngine.convertScore10(3.5, ueh);
      expect(fPlus.letter, 'F+');
      expect(fPlus.gpa4, 0.5);
      expect(fPlus.isFail, isTrue);
    });

    test('basic5 has 5 tiers without plus modifiers', () {
      const GradingScale basic = PresetGradingScales.basic5;
      expect(basic.tiers.length, 5);
      expect(GradingScaleEngine.convertScore10(8.4, basic).letter, 'B');
      expect(GradingScaleEngine.convertScore10(5.4, basic).letter, 'D');
      expect(GradingScaleEngine.convertScore10(3.9, basic).letter, 'F');
    });
  });

  group('GradingScaleEngine classification & custom validation', () {
    test('classifyCumulativeGpa covers all academic standings', () {
      expect(
        GradingScaleEngine.classifyCumulativeGpa(4.00),
        GpaClassification.excellent,
      );
      expect(
        GradingScaleEngine.classifyCumulativeGpa(3.60),
        GpaClassification.excellent,
      );
      expect(
        GradingScaleEngine.classifyCumulativeGpa(3.59),
        GpaClassification.veryGood,
      );
      expect(
        GradingScaleEngine.classifyCumulativeGpa(3.20),
        GpaClassification.veryGood,
      );
      expect(
        GradingScaleEngine.classifyCumulativeGpa(3.19),
        GpaClassification.good,
      );
      expect(
        GradingScaleEngine.classifyCumulativeGpa(2.50),
        GpaClassification.good,
      );
      expect(
        GradingScaleEngine.classifyCumulativeGpa(2.49),
        GpaClassification.average,
      );
      expect(
        GradingScaleEngine.classifyCumulativeGpa(2.00),
        GpaClassification.average,
      );
      expect(
        GradingScaleEngine.classifyCumulativeGpa(1.99),
        GpaClassification.weak,
      );
      expect(
        GradingScaleEngine.classifyCumulativeGpa(1.00),
        GpaClassification.weak,
      );
      expect(
        GradingScaleEngine.classifyCumulativeGpa(0.99),
        GpaClassification.poor,
      );
    });

    test('validateCustomScale rejects invalid configurations', () {
      // Less than 2 tiers
      expect(
        GradingScaleEngine.validateCustomScale(const <GradeTier>[
          GradeTier(
            letter: 'A',
            minScore10: 0.0,
            maxScore10: 10.0,
            gpa4: 4.0,
            status: GradePassStatus.pass,
            classificationLabel: 'Giỏi',
          ),
        ]).isValid,
        isFalse,
      );

      // Gap between 7.7 and 7.9
      final List<GradeTier> gapped = List<GradeTier>.of(
        PresetGradingScales.hutech.tiers,
      );
      gapped[1] = gapped[1].copyWith(minScore10: 7.9);
      expect(GradingScaleEngine.validateCustomScale(gapped).isValid, isFalse);

      // Overlapping ranges
      final List<GradeTier> overlapped = List<GradeTier>.of(
        PresetGradingScales.hutech.tiers,
      );
      overlapped[1] = overlapped[1].copyWith(minScore10: 7.7);
      expect(
        GradingScaleEngine.validateCustomScale(overlapped).isValid,
        isFalse,
      );

      // Duplicate letter grade
      final List<GradeTier> dupLetter = List<GradeTier>.of(
        PresetGradingScales.basic5.tiers,
      );
      dupLetter[1] = dupLetter[1].copyWith(letter: 'A');
      expect(
        GradingScaleEngine.validateCustomScale(dupLetter).isValid,
        isFalse,
      );

      // Non-descending GPA 4
      final List<GradeTier> badGpaOrder = List<GradeTier>.of(
        PresetGradingScales.basic5.tiers,
      );
      badGpaOrder[1] = badGpaOrder[1].copyWith(gpa4: 4.0);
      expect(
        GradingScaleEngine.validateCustomScale(badGpaOrder).isValid,
        isFalse,
      );

      // Doesn't start at 0.0 or end at 10.0
      final List<GradeTier> badBounds = List<GradeTier>.of(
        PresetGradingScales.basic5.tiers,
      );
      badBounds[0] = badBounds[0].copyWith(maxScore10: 9.8);
      badBounds[4] = badBounds[4].copyWith(minScore10: 0.5);
      expect(
        GradingScaleEngine.validateCustomScale(badBounds).isValid,
        isFalse,
      );
    });
  });
}
