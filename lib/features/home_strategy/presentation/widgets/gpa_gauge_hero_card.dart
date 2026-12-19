import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/app_typography.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/flex_card.dart';
import 'package:flexgpa/core/widgets/grade_badge.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/quick_profile.dart';
import 'package:flexgpa/features/home_strategy/presentation/home_strategy_controller.dart';
import 'package:flexgpa/features/home_strategy/presentation/widgets/quick_metric_edit_sheet.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Editorial Hero GPA card featuring Newsreader serif GPA numeral,
/// ruled academic ruler gauge, accumulated credits strip, and a 2x2 ruled ledger grid.
class GpaGaugeHeroCard extends StatelessWidget {
  const GpaGaugeHeroCard({
    super.key,
    required this.viewState,
    required this.onEditMetric,
    required this.onChangeNextTermCredits,
  });

  final HomeStrategyViewState viewState;
  final ValueChanged<QuickMetricField> onEditMetric;
  final ValueChanged<int> onChangeNextTermCredits;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final QuickProfile profile = viewState.profile;
    final GpaClassification standing =
        viewState.strategyResult.currentClassification;

    final GradeBadgeTone standingTone = switch (standing) {
      GpaClassification.excellent ||
      GpaClassification.veryGood => GradeBadgeTone.safe,
      GpaClassification.good ||
      GpaClassification.average => GradeBadgeTone.warning,
      GpaClassification.weak ||
      GpaClassification.poor => GradeBadgeTone.danger,
    };

    return FlexCard(
      padding: const EdgeInsets.all(18),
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
                'GPA TÍCH LŨY',
                style: AppTypography.labelMd.copyWith(
                  fontSize: 10.5,
                  letterSpacing: 1.0,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (!viewState.hasCustomizedProfile)
                InkWell(
                  onTap: () => onEditMetric(QuickMetricField.currentGpa),
                  borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusFull,
                      ),
                      border: Border.all(
                        color: scheme.primary.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.edit_note_rounded,
                          size: 13,
                          color: scheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'Số mẫu • Chạm để nhập số của bạn',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      profile.currentGpa.toStringAsFixed(2),
                      style: AppTypography.displayHero.copyWith(
                        fontSize: 48,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '/ 4.00',
                      style: AppTypography.mono.copyWith(
                        fontSize: 14,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              GradeBadge(
                label: '${standing.emoji} ${viewState.standingLabelWithHint}',
                tone: standingTone,
              ),
            ],
          ),
          const SizedBox(height: 14),
          _RuledGpaLinearGauge(currentGpa: profile.currentGpa),
          const SizedBox(height: 14),
          _CreditsProgressBar(profile: profile),
          const SizedBox(height: 14),
          // Ruled 2x2 Ledger Metric Grid
          Container(
            decoration: BoxDecoration(
              color: flex.cardSurface,
              borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
              border: Border.all(color: flex.cardBorder, width: 1),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                AppConstants.radiusDefault - 1,
              ),
              child: Column(
                children: [
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _LedgerMetricCell(
                            label: 'Tổng TC khóa',
                            value: '${profile.totalProgramCredits} TC',
                            onTap: () => onEditMetric(
                              QuickMetricField.totalProgramCredits,
                            ),
                          ),
                        ),
                        VerticalDivider(
                          width: 1,
                          thickness: 1,
                          color: flex.cardBorder,
                        ),
                        Expanded(
                          child: _LedgerMetricCell(
                            label: 'TC đã tích lũy',
                            value: '${profile.accumulatedCredits} TC',
                            valueColor: scheme.secondary,
                            onTap: () => onEditMetric(
                              QuickMetricField.accumulatedCredits,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, thickness: 1, color: flex.cardBorder),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _LedgerMetricCell(
                            label: 'GPA hiện tại',
                            value: profile.currentGpa.toStringAsFixed(2),
                            valueColor: scheme.primary,
                            onTap: () =>
                                onEditMetric(QuickMetricField.currentGpa),
                          ),
                        ),
                        VerticalDivider(
                          width: 1,
                          thickness: 1,
                          color: flex.cardBorder,
                        ),
                        Expanded(
                          child: _NextCreditsStepperCell(
                            nextTermCredits: profile.nextTermCredits,
                            onDecrement: profile.nextTermCredits > 1
                                ? () {
                                    HapticFeedback.selectionClick();
                                    onChangeNextTermCredits(
                                      profile.nextTermCredits - 1,
                                    );
                                  }
                                : null,
                            onIncrement: profile.nextTermCredits < 30
                                ? () {
                                    HapticFeedback.selectionClick();
                                    onChangeNextTermCredits(
                                      profile.nextTermCredits + 1,
                                    );
                                  }
                                : null,
                            onTapValue: () => onEditMetric(
                              QuickMetricField.nextTermCredits,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RuledGpaLinearGauge extends StatelessWidget {
  const _RuledGpaLinearGauge({required this.currentGpa});

  final double currentGpa;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final double targetRatio = (currentGpa / 4.0).clamp(0.0, 1.0);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: targetRatio),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double progress, Widget? child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppConstants.radiusFull),
              child: SizedBox(
                height: 8,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: flex.gaugeTrack),
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: progress,
                      child: ColoredBox(color: scheme.primary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final String tick in const [
                  '0.0',
                  '2.0',
                  '2.5',
                  '3.2',
                  '3.6',
                  '4.0',
                ])
                  Text(
                    tick,
                    style: AppTypography.mono.copyWith(
                      fontSize: 10,
                      color: scheme.outline,
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _CreditsProgressBar extends StatelessWidget {
  const _CreditsProgressBar({required this.profile});

  final QuickProfile profile;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: flex.subtleSurface,
        borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
        border: Border.all(color: flex.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text('Tiến độ tích lũy:', style: theme.textTheme.bodySmall),
              RichText(
                text: TextSpan(
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                  children: [
                    TextSpan(
                      text:
                          '${profile.accumulatedCredits} / ${profile.totalProgramCredits} Tín chỉ ',
                    ),
                    TextSpan(
                      text: '(${profile.completionPercent}%)',
                      style: AppTypography.monoBold.copyWith(
                        fontSize: 12,
                        color: scheme.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppConstants.radiusFull),
            child: SizedBox(
              height: 6,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: flex.gaugeTrack),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: profile.completionProgress,
                    child: ColoredBox(color: scheme.secondary),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LedgerMetricCell extends StatelessWidget {
  const _LedgerMetricCell({
    required this.label,
    required this.value,
    required this.onTap,
    this.valueColor,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: AppTypography.labelMd.copyWith(
                        fontSize: 10,
                        letterSpacing: 0.7,
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.edit_outlined,
                    size: 13,
                    color: scheme.outline,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: AppTypography.headlineMd.copyWith(
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? scheme.onSurface,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NextCreditsStepperCell extends StatelessWidget {
  const _NextCreditsStepperCell({
    required this.nextTermCredits,
    required this.onDecrement,
    required this.onIncrement,
    required this.onTapValue,
  });

  final int nextTermCredits;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final VoidCallback onTapValue;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'ĐK kỳ tới',
                  style: AppTypography.labelMd.copyWith(
                    fontSize: 10.5,
                    letterSpacing: 0.2,
                    color: scheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(
                Icons.calendar_today_rounded,
                size: 12,
                color: scheme.secondary,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: flex.subtleSurface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: flex.cardBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _StepperCircleButton(
                  icon: Icons.remove_rounded,
                  tooltip: 'Giảm 1 tín chỉ kỳ tới',
                  onTap: onDecrement,
                ),
                Expanded(
                  child: InkWell(
                    onTap: onTapValue,
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$nextTermCredits TC',
                          textAlign: TextAlign.center,
                          style: AppTypography.monoBold.copyWith(
                            fontSize: 13,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                _StepperCircleButton(
                  icon: Icons.add_rounded,
                  tooltip: 'Tăng 1 tín chỉ kỳ tới',
                  onTap: onIncrement,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepperCircleButton extends StatelessWidget {
  const _StepperCircleButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(
            icon,
            size: 16,
            color: onTap != null
                ? scheme.onSurface
                : scheme.onSurfaceVariant.withValues(alpha: 0.4),
          ),
        ),
      ),
    );
  }
}
