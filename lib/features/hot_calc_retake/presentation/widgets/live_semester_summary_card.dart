import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/app_typography.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/flex_card.dart';
import 'package:flexgpa/core/widgets/grade_badge.dart';
import 'package:flexgpa/core/widgets/primary_gradient_button.dart';
import 'package:flexgpa/domain/engines/grading_scale_engine.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/quick_profile.dart';
import 'package:material_ui/material_ui.dart';

/// Live dual-metric banner showing current-semester GPA & updated cumulative GPA
/// plus direct FlexGPA Studio handoff CTA.
class LiveSemesterSummaryCard extends StatelessWidget {
  const LiveSemesterSummaryCard({
    super.key,
    required this.profile,
    required this.hasSelectedScale,
    required this.semesterResult,
    required this.onTapFlexNow,
    required this.onTapSelectScale,
  });

  final QuickProfile profile;
  final bool hasSelectedScale;
  final SemesterCalculationResult? semesterResult;
  final VoidCallback? onTapFlexNow;
  final VoidCallback onTapSelectScale;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    final int scoredCredits = semesterResult?.scoredCredits ?? 0;
    final int registeredCredits = semesterResult?.totalRegisteredCredits ?? 0;
    final bool hasScoredCourses = hasSelectedScale && scoredCredits > 0;

    final double termGpa = semesterResult?.termGpa ?? 0.0;
    final GpaClassification? termClass = semesterResult?.termClassification;

    final double newCumGpa = hasScoredCourses
        ? semesterResult!.newCumulativeGpa
        : profile.currentGpa;
    final double deltaCum = hasScoredCourses
        ? semesterResult!.deltaCumulativeGpa
        : 0.0;
    final GpaClassification newCumClass = hasScoredCourses
        ? semesterResult!.newCumulativeClassification
        : GradingScaleEngine.classifyCumulativeGpa(profile.currentGpa);
    final GpaClassification oldCumClass =
        GradingScaleEngine.classifyCumulativeGpa(profile.currentGpa);

    final String semesterTag = profile.semesterLabel.trim().isNotEmpty
        ? '${profile.semesterLabel.trim()} • Chưa chốt sổ'
        : '${AppConstants.defaultSemesterLabel} • Chưa chốt sổ';

    final String termCreditsLabel = registeredCredits > scoredCredits
        ? '$scoredCredits/$registeredCredits TC'
        : '$scoredCredits TC';

    return FlexCard(
      gradient: flex.heroGradient,
      showNeonGlow: true,
      padding: const EdgeInsets.all(AppConstants.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              const GradeBadge(
                label: 'GIẢ LẬP TỨC THỜI',
                leadingIcon: Icons.bolt_rounded,
                tone: GradeBadgeTone.neutral,
                compact: true,
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: flex.subtleSurface,
                  borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                  border: Border.all(color: flex.cardBorder),
                ),
                child: Text(
                  semesterTag,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _MetricTile(
                    title: 'GPA KỲ NÀY ($termCreditsLabel)',
                    valueText: hasScoredCourses
                        ? termGpa.toStringAsFixed(2)
                        : '--',
                    valueColor: scheme.onSurface,
                    badge: hasScoredCourses && termClass != null
                        ? GradeBadge(
                            label: '${termClass.labelVi} ${termClass.emoji}',
                            tone: _toneForClassification(termClass),
                            compact: true,
                          )
                        : GradeBadge(
                            label: hasSelectedScale
                                ? 'Chờ nhập điểm'
                                : 'Cần chọn thang điểm',
                            tone: GradeBadgeTone.neutral,
                            compact: true,
                          ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricTile(
                    title: 'GPA TÍCH LŨY MỚI',
                    valueText: newCumGpa.toStringAsFixed(2),
                    valueColor: scheme.primary,
                    badge: _buildCumulativeDeltaBadge(
                      hasScoredCourses: hasScoredCourses,
                      deltaCum: deltaCum,
                      oldClass: oldCumClass,
                      newClass: newCumClass,
                      accumulatedCredits: profile.accumulatedCredits,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          PrimaryGradientButton(
            label: '✨ Tạo thẻ Flex kết quả kỳ này ngay',
            trailingIcon: Icons.arrow_forward_rounded,
            onPressed: hasScoredCourses ? onTapFlexNow : null,
          ),
          if (!hasSelectedScale) ...[
            const SizedBox(height: 8),
            InkWell(
              onTap: onTapSelectScale,
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  'Chọn thang điểm trường ở trên để mở khóa tính điểm & thẻ Flex →',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ] else if (!hasScoredCourses) ...[
            const SizedBox(height: 8),
            Text(
              'Nhập điểm ít nhất 1 môn kỳ này để tự động tính GPA và mở khóa thẻ Flex.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  static GradeBadge _buildCumulativeDeltaBadge({
    required bool hasScoredCourses,
    required double deltaCum,
    required GpaClassification oldClass,
    required GpaClassification newClass,
    required int accumulatedCredits,
  }) {
    if (!hasScoredCourses) {
      return GradeBadge(
        label: '$accumulatedCredits TC đã tích lũy',
        tone: GradeBadgeTone.neutral,
        compact: true,
      );
    }

    if (deltaCum > 0.004) {
      final bool leveledUp = newClass.minCutoff > oldClass.minCutoff;
      final String suffix = leveledUp
          ? '🎉 Bằng ${newClass.labelVi}!'
          : 'Tăng GPA';
      return GradeBadge(
        label: '+${deltaCum.toStringAsFixed(2)} $suffix',
        tone: leveledUp ? GradeBadgeTone.warning : GradeBadgeTone.safe,
        compact: true,
      );
    }

    if (deltaCum < -0.004) {
      return GradeBadge(
        label: '${deltaCum.toStringAsFixed(2)} Giảm nhẹ',
        tone: GradeBadgeTone.danger,
        compact: true,
      );
    }

    return const GradeBadge(
      label: '0.00 • Giữ nguyên mức',
      tone: GradeBadgeTone.neutral,
      compact: true,
    );
  }

  static GradeBadgeTone _toneForClassification(GpaClassification cls) {
    return switch (cls) {
      GpaClassification.excellent ||
      GpaClassification.veryGood => GradeBadgeTone.safe,
      GpaClassification.good ||
      GpaClassification.average => GradeBadgeTone.warning,
      GpaClassification.weak || GpaClassification.poor => GradeBadgeTone.danger,
    };
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.title,
    required this.valueText,
    required this.valueColor,
    required this.badge,
  });

  final String title;
  final String valueText;
  final Color valueColor;
  final Widget badge;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: flex.cardSurface.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
        border: Border.all(color: flex.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  valueText,
                  style: AppTypography.statNumeric.copyWith(
                    color: valueColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 2),
                Text(
                  '/4.0',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          badge,
        ],
      ),
    );
  }
}
