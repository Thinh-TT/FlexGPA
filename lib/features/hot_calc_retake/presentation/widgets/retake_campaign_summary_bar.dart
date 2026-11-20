import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/flex_card.dart';
import 'package:flexgpa/core/widgets/grade_badge.dart';
import 'package:flexgpa/core/widgets/primary_gradient_button.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom summary card for the Retake Campaign (planned courses + Studio handoff CTA).
class RetakeCampaignSummaryBar extends StatelessWidget {
  const RetakeCampaignSummaryBar({
    super.key,
    required this.summary,
    required this.onTapFlexRetake,
  });

  final RetakeCampaignSummary summary;
  final VoidCallback onTapFlexRetake;

  @override
  Widget build(BuildContext context) {
    if (summary.rankedCourses.isEmpty) {
      return const SizedBox.shrink();
    }

    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final bool hasPlanned = summary.plannedCourseCount > 0;

    final int displayCount = hasPlanned
        ? summary.plannedCourseCount
        : summary.rankedCourses.length;
    final int displayCredits = hasPlanned
        ? summary.totalRetakeCredits
        : summary.rankedCourses.fold<int>(
            0,
            (int sum, RetakeRoiResult r) => sum + r.course.credits,
          );
    final double displayDelta = hasPlanned
        ? summary.totalDeltaGpa
        : summary.rankedCourses
              .take(5)
              .fold<double>(0.0, (double s, RetakeRoiResult r) => s + r.deltaGpa);
    final double displayProjected = hasPlanned
        ? summary.projectedCumulativeGpa
        : (summary.currentCumulativeGpa + displayDelta).clamp(0.0, 4.0);

    final bool leveledUp =
        hasPlanned &&
        summary.projectedClassification.minCutoff >
            summary.currentClassification.minCutoff;

    return FlexCard(
      gradient: flex.heroGradient,
      showNeonGlow: hasPlanned,
      borderColor: hasPlanned ? scheme.primary.withValues(alpha: 0.45) : null,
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
              Text(
                hasPlanned
                    ? '🔥 KẾ HOẠCH GỠ ĐIỂM ĐÃ CHỌN'
                    : '⚡ GỢI Ý CHIẾN DỊCH GỠ ĐIỂM',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              GradeBadge(
                label: hasPlanned
                    ? '+${displayDelta.toStringAsFixed(2)} GPA'
                    : 'Chưa chọn môn',
                tone: hasPlanned ? GradeBadgeTone.safe : GradeBadgeTone.neutral,
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            hasPlanned
                ? 'Tổng $displayCount môn ($displayCredits TC) → Kéo tích lũy +${displayDelta.toStringAsFixed(2)} (${summary.currentCumulativeGpa.toStringAsFixed(2)} ➔ ${displayProjected.toStringAsFixed(2)})'
                : 'Chạm "Đưa vào kế hoạch kỳ sau" trên các thẻ để cộng dồn (hoặc Flex ngay Top ưu tiên +${displayDelta.toStringAsFixed(2)} GPA).',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (leveledUp) ...[
            const SizedBox(height: 6),
            Text(
              '🎉 Chạm ngưỡng ${summary.projectedClassification.labelVi} ${summary.projectedClassification.emoji} sau chiến dịch cải thiện!',
              style: theme.textTheme.bodySmall?.copyWith(
                color: flex.gradeSafeColor,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
          const SizedBox(height: 12),
          PrimaryGradientButton(
            label: 'Tạo thẻ Chiến dịch Gỡ điểm!',
            leadingIcon: Icons.auto_awesome_rounded,
            onPressed: onTapFlexRetake,
          ),
        ],
      ),
    );
  }
}
