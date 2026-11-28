import 'dart:math' as math;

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

/// Hero card featuring the animated GPA Circular Gauge, standing pill,
/// accumulated credits progress bar, and interactive 2x2 quick metric inputs.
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
      gradient: flex.heroGradient,
      showNeonGlow: true,
      padding: const EdgeInsets.all(AppConstants.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (!viewState.hasCustomizedProfile) ...[
            InkWell(
              onTap: () => onEditMetric(QuickMetricField.currentGpa),
              borderRadius: BorderRadius.circular(AppConstants.radiusFull),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppConstants.radiusFull),
                  border: Border.all(
                    color: scheme.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_fix_high_rounded,
                      size: 13,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        'Số mẫu • Chạm để nhập số của bạn',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          _AnimatedCircularGpaGauge(currentGpa: profile.currentGpa),
          const SizedBox(height: AppConstants.spaceSm),
          GradeBadge(
            label: '${standing.emoji} ${viewState.standingLabelWithHint}',
            tone: standingTone,
          ),
          const SizedBox(height: AppConstants.spaceMd),
          _CreditsProgressBar(profile: profile),
          const SizedBox(height: AppConstants.spaceMd),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'Tổng TC khóa',
                    value: '${profile.totalProgramCredits} TC',
                    icon: Icons.edit_outlined,
                    onTap: () =>
                        onEditMetric(QuickMetricField.totalProgramCredits),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricTile(
                    label: 'TC đã tích lũy',
                    value: '${profile.accumulatedCredits} TC',
                    valueColor: scheme.secondary,
                    icon: Icons.edit_outlined,
                    onTap: () =>
                        onEditMetric(QuickMetricField.accumulatedCredits),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'GPA hiện tại',
                    value: profile.currentGpa.toStringAsFixed(2),
                    valueColor: scheme.primary,
                    icon: Icons.edit_outlined,
                    onTap: () => onEditMetric(QuickMetricField.currentGpa),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _NextCreditsStepperTile(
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
                    onTapValue: () =>
                        onEditMetric(QuickMetricField.nextTermCredits),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedCircularGpaGauge extends StatelessWidget {
  const _AnimatedCircularGpaGauge({required this.currentGpa});

  final double currentGpa;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final double targetRatio = (currentGpa / 4.0).clamp(0.0, 1.0);

    return SizedBox(
      width: 156,
      height: 156,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: targetRatio),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, double progress, Widget? child) {
          return CustomPaint(
            painter: _GpaArcPainter(
              progress: progress,
              trackColor: isDark
                  ? scheme.surfaceContainerHighest.withValues(alpha: 0.75)
                  : scheme.outlineVariant.withValues(alpha: 0.55),
              arcColors: isDark
                  ? <Color>[scheme.secondary, scheme.primary, const Color(0xFFA078FF)]
                  : <Color>[scheme.primary, const Color(0xFF6366F1), scheme.secondary],
            ),
            child: child,
          );
        },
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'GPA TÍCH LŨY',
                    style: AppTypography.labelMd.copyWith(
                      fontSize: 10,
                      color: scheme.onSurfaceVariant,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    currentGpa.toStringAsFixed(2),
                    style: AppTypography.displayHeroMobile.copyWith(
                      fontSize: 38,
                      color: isDark ? scheme.primary : scheme.onSurface,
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
            ),
          ),
        ),
      ),
    );
  }
}

class _GpaArcPainter extends CustomPainter {
  const _GpaArcPainter({
    required this.progress,
    required this.trackColor,
    required this.arcColors,
  });

  final double progress;
  final Color trackColor;
  final List<Color> arcColors;

  @override
  void paint(Canvas canvas, Size size) {
    const double strokeWidth = 12.0;
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final Rect rect = Rect.fromCircle(center: center, radius: radius);

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0.0) return;

    final double sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
    final Paint arcPaint = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 1.5 * math.pi,
        colors: arcColors,
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi / 2, sweepAngle, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _GpaArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.arcColors != arcColors;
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: flex.subtleSurface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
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
                      style: TextStyle(
                        color: scheme.secondary,
                        fontWeight: FontWeight.w800,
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
              height: 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: scheme.outlineVariant.withValues(alpha: 0.45),
                  ),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: profile.completionProgress,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: <Color>[scheme.primary, scheme.secondary],
                        ),
                      ),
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

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.valueColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: flex.subtleSurface.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
            border: Border.all(color: flex.cardBorder.withValues(alpha: 0.65)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: theme.textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(icon, size: 15, color: scheme.onSurfaceVariant),
                ],
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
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

class _NextCreditsStepperTile extends StatelessWidget {
  const _NextCreditsStepperTile({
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
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: flex.subtleSurface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
        border: Border.all(color: flex.cardBorder.withValues(alpha: 0.65)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'ĐK kỳ tới',
                  style: theme.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(
                Icons.calendar_today_rounded,
                size: 14,
                color: scheme.secondary,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: flex.cardSurface,
              borderRadius: BorderRadius.circular(10),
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
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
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
