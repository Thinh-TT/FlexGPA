import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/app_typography.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/flex_card.dart';
import 'package:flexgpa/core/widgets/grade_badge.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/features/home_strategy/presentation/home_strategy_controller.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Interactive Target GPA Simulator, Mission Callout Box, and 2 grade combination plans.
class TargetSimulatorCard extends StatelessWidget {
  const TargetSimulatorCard({
    super.key,
    required this.viewState,
    required this.onTargetGpaChanged,
    required this.onOpenScalePicker,
    required this.onGoToRetakeTab,
  });

  final HomeStrategyViewState viewState;
  final ValueChanged<double> onTargetGpaChanged;
  final VoidCallback onOpenScalePicker;
  final VoidCallback onGoToRetakeTab;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final GpaStrategyResult result = viewState.strategyResult;
    final GradingScale? scale = viewState.activeScale;
    final double targetGpa = viewState.profile.targetGpa.clamp(2.0, 4.0);

    final GpaClassification targetClass = result.targetClassification;
    final GradeBadgeTone targetTone = switch (targetClass) {
      GpaClassification.excellent ||
      GpaClassification.veryGood => GradeBadgeTone.safe,
      GpaClassification.good ||
      GpaClassification.average => GradeBadgeTone.warning,
      _ => GradeBadgeTone.danger,
    };

    return FlexCard(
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
                'MỤC TIÊU RA TRƯỜNG',
                style: theme.textTheme.labelMedium?.copyWith(
                  letterSpacing: 0.8,
                ),
              ),
              GradeBadge(
                label: 'BẰNG ${targetClass.labelVi.toUpperCase()} ${targetClass.emoji}',
                tone: targetTone,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            children: [
              Text(
                targetGpa.toStringAsFixed(2),
                style: AppTypography.headlineLgMobile.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.onSurface,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              Text(
                '/ 4.00',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spaceSm),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: scheme.secondary,
              inactiveTrackColor: flex.subtleSurface,
              thumbColor: scheme.secondary,
              overlayColor: scheme.secondary.withValues(alpha: 0.16),
              trackHeight: 6,
            ),
            child: Slider(
              value: targetGpa,
              min: 2.00,
              max: 4.00,
              divisions: 40,
              label: targetGpa.toStringAsFixed(2),
              onChanged: (double raw) {
                final double snapped = (raw * 20).round() / 20.0;
                if ((snapped - targetGpa).abs() > 0.001) {
                  onTargetGpaChanged(snapped);
                }
              },
            ),
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ScaleTickLabel('2.50 (Khá)'),
              _ScaleTickLabel('3.20 (Giỏi)'),
              _ScaleTickLabel('3.60 (Xuất sắc)'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _QuickTargetChip(
                  label: 'Khá (2.80)',
                  isActive: (targetGpa - 2.80).abs() < 0.025,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onTargetGpaChanged(2.80);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickTargetChip(
                  label: 'Giỏi (3.25)',
                  isActive: (targetGpa - 3.25).abs() < 0.025,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onTargetGpaChanged(3.25);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickTargetChip(
                  label: 'Xuất sắc (3.60)',
                  isActive: (targetGpa - 3.60).abs() < 0.025,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onTargetGpaChanged(3.60);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spaceMd),
          _MissionCalloutBox(
            result: result,
            onGoToRetakeTab: onGoToRetakeTab,
          ),
          const SizedBox(height: AppConstants.spaceMd),
          if (scale == null)
            _UnselectedScalePlanPrompt(onOpenScalePicker: onOpenScalePicker)
          else
            _RecommendedPlansList(scale: scale, result: result),
        ],
      ),
    );
  }
}

class _ScaleTickLabel extends StatelessWidget {
  const _ScaleTickLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _QuickTargetChip extends StatelessWidget {
  const _QuickTargetChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            color: isActive
                ? scheme.primaryContainer.withValues(alpha: 0.65)
                : flex.subtleSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isActive ? scheme.primary : flex.cardBorder,
            ),
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              isActive ? '✓ $label' : label,
              maxLines: 1,
              style: theme.textTheme.labelMedium?.copyWith(
                color: isActive ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                letterSpacing: 0.1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MissionCalloutBox extends StatelessWidget {
  const _MissionCalloutBox({
    required this.result,
    required this.onGoToRetakeTab,
  });

  final GpaStrategyResult result;
  final VoidCallback onGoToRetakeTab;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final StrategyFeasibility feasibility = result.feasibility;

    final GradeBadgeTone badgeTone = switch (feasibility) {
      StrategyFeasibility.alreadyAchieved ||
      StrategyFeasibility.comfortable => GradeBadgeTone.safe,
      StrategyFeasibility.balanced ||
      StrategyFeasibility.challenging => GradeBadgeTone.neutral,
      StrategyFeasibility.extreme => GradeBadgeTone.warning,
      StrategyFeasibility.impossible => GradeBadgeTone.danger,
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: flex.heroGradient,
        borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
        border: Border.all(
          color: feasibility == StrategyFeasibility.impossible
              ? flex.gradeDangerColor.withValues(alpha: 0.45)
              : flex.cardBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: '🚀 '),
                    TextSpan(
                      text: 'NHIỆM VỤ KỲ TỚI (${result.nextTermCredits} TC)',
                    ),
                  ],
                ),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              GradeBadge(
                label: feasibility.labelVi,
                tone: badgeTone,
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (feasibility == StrategyFeasibility.impossible) ...[
            Text(
              'Mục tiêu vượt 4.00 trong 1 kỳ — tối đa đạt ${result.maxAchievableCumulativeGpa.toStringAsFixed(2)} nếu kỳ tới Full 4.0',
              style: theme.textTheme.titleSmall?.copyWith(
                color: flex.gradeDangerColor,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              result.minAdditional40CreditsForTarget != null
                  ? 'Cần khoảng ${result.minAdditional40CreditsForTarget} TC đạt 4.0 (hoặc kết hợp học cải thiện D/D+) để chạm mốc ${result.targetGpa.toStringAsFixed(2)}.'
                  : 'Mốc 4.00 tuyệt đối không thể đạt chỉ bằng học môn mới nếu đã có môn dưới 4.0 — hãy ưu tiên học cải thiện.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 34),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: onGoToRetakeTab,
              icon: const Icon(Icons.trending_up_rounded, size: 16),
              label: const Text('Xem môn học cải thiện D/D+ →'),
            ),
          ] else ...[
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  feasibility == StrategyFeasibility.alreadyAchieved
                      ? 'GPA kỳ tối thiểu để giữ mục tiêu:'
                      : 'Cần đạt GPA học kỳ:',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  result.requiredTermGpa.toStringAsFixed(2),
                  style: AppTypography.statNumeric.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              _adviceText(result),
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _adviceText(GpaStrategyResult result) {
    return switch (result.feasibility) {
      StrategyFeasibility.alreadyAchieved =>
        'Bạn đã đạt hoặc vượt mục tiêu tích lũy (${result.currentGpa.toStringAsFixed(2)}). Duy trì nhịp học ổn định để bứt phá xa hơn!',
      StrategyFeasibility.comfortable =>
        'Mục tiêu rất vừa sức với ${result.nextTermCredits} tín chỉ — tập trung giữ vững điểm B/B+ ở các môn nền tảng.',
      StrategyFeasibility.balanced =>
        'Kế hoạch cân bằng, khả thi cao nếu giữ phần lớn các môn từ B trở lên.',
      StrategyFeasibility.challenging =>
        'Thách thức cao với ${result.nextTermCredits} tín chỉ nhưng hoàn toàn khả thi nếu phân bổ tối ưu điểm A ở các môn 3–4 TC!',
      StrategyFeasibility.extreme =>
        'Sát trần hệ 4.00 — cần tập trung tối đa toàn bộ môn đạt điểm cao nhất (hoặc học cải thiện thêm môn D/D+).',
      StrategyFeasibility.impossible => '',
    };
  }
}

class _UnselectedScalePlanPrompt extends StatelessWidget {
  const _UnselectedScalePlanPrompt({required this.onOpenScalePicker});

  final VoidCallback onOpenScalePicker;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: flex.subtleSurface,
        borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
        border: Border.all(color: flex.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.checklist_rounded, size: 18, color: scheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tổ hợp điểm chữ đề xuất',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Chọn trường / thang điểm để xem tổ hợp điểm chữ đề xuất phù hợp quy chế trường bạn.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.tonalIcon(
            onPressed: onOpenScalePicker,
            icon: const Icon(Icons.school_outlined, size: 18),
            label: const Text('Chọn thang điểm ngay'),
          ),
        ],
      ),
    );
  }
}

class _RecommendedPlansList extends StatelessWidget {
  const _RecommendedPlansList({required this.scale, required this.result});

  final GradingScale scale;
  final GpaStrategyResult result;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.checklist_rounded, size: 18, color: scheme.secondary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Tổ hợp điểm chữ đề xuất • ${scale.shortLabel}',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (int i = 0; i < result.plans.length; i++) ...[
          _StrategyPlanTile(plan: result.plans[i], isBreakthrough: i > 0),
          if (i < result.plans.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _StrategyPlanTile extends StatelessWidget {
  const _StrategyPlanTile({required this.plan, required this.isBreakthrough});

  final StrategyPlan plan;
  final bool isBreakthrough;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    final String sign = plan.deltaCumulativeGpa >= 0 ? '+' : '';
    final Color impactColor = isBreakthrough
        ? scheme.primary
        : scheme.secondary;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: flex.subtleSurface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
        border: Border.all(color: flex.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  isBreakthrough ? '${plan.title} ⚡' : '${plan.title} 🛡️',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GradeBadge(
                label: 'GPA kỳ: ${plan.projectedTermGpa.toStringAsFixed(2)}',
                tone: isBreakthrough
                    ? GradeBadgeTone.neutral
                    : GradeBadgeTone.safe,
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final GradeBucketCount bucket in plan.buckets)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: flex.cardSurface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: flex.cardBorder),
                  ),
                  child: Text(
                    bucket.formattedSummary,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.1,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text('Tác động tích lũy:', style: theme.textTheme.bodySmall),
              Text(
                '$sign${plan.deltaCumulativeGpa.toStringAsFixed(2)} (Mốc ${plan.projectedCumulativeGpa.toStringAsFixed(2)})',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: impactColor,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
