import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/app_typography.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/flex_card.dart';
import 'package:flexgpa/core/widgets/grade_badge.dart';
import 'package:flexgpa/core/widgets/theme_toggle_pill.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/features/home_strategy/presentation/home_strategy_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Top brand bar, Light/Dark switcher pill, and active university scale selector pill.
class HomeHeaderSection extends StatelessWidget {
  const HomeHeaderSection({
    super.key,
    required this.viewState,
    required this.onTapScalePicker,
  });

  final HomeStrategyViewState viewState;
  final VoidCallback onTapScalePicker;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final GradingScale? scale = viewState.activeScale;
    final String? ratio = viewState.weightRatioLabel;

    final String pillTitle = scale == null
        ? 'Chọn trường / Thang điểm của bạn'
        : ratio != null
        ? '${scale.displayUniversityName} (Thang 4.0 • $ratio)'
        : '${scale.displayUniversityName} (Thang 4.0)';

    final String badgeLabel = scale == null ? 'Chưa chọn' : _ruleBadge(scale);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          gradient: flex.ctaGradient,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.school_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          AppConstants.appName,
                          style: AppTypography.headlineMd.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    AppConstants.appTagline,
                    style: theme.textTheme.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppConstants.spaceSm),
            const ThemeTogglePill(),
          ],
        ),
        const SizedBox(height: AppConstants.spaceMd),
        FlexCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          borderRadius: AppConstants.radiusDefault,
          onTap: onTapScalePicker,
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Text('🎓', style: TextStyle(fontSize: 16)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        pillTitle,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              GradeBadge(
                label: badgeLabel,
                tone: scale == null
                    ? GradeBadgeTone.neutral
                    : GradeBadgeTone.safe,
                compact: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _ruleBadge(GradingScale scale) {
    return switch (scale.id) {
      PresetGradingScales.hutechId => 'Điều 15',
      PresetGradingScales.standardPlusId => 'Chuẩn 8.0/6.5',
      PresetGradingScales.aPlus37Id => 'Có A+ 3.7',
      PresetGradingScales.uehId => 'Qua môn ≥ 5.0',
      PresetGradingScales.basic5Id => '5 mức GD&ĐT',
      _ => 'Tùy chỉnh',
    };
  }
}
