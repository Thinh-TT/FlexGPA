import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/compact_screen_header.dart';
import 'package:flexgpa/core/widgets/flex_card.dart';
import 'package:flexgpa/core/widgets/screen_help_sheet.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/features/home_strategy/presentation/home_strategy_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Compact single-line brand header (Theme icon + (?) Help) and clean school selector pill.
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
        ? 'Chọn trường / Thang điểm'
        : ratio != null
        ? '${scale.shortLabel} • QT/CK $ratio'
        : scale.shortLabel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CompactScreenHeader(
          title: AppConstants.appName,
          titleColor: scheme.primary,
          helpTopic: HelpTopic.homeStrategy,
          leading: Container(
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
        ),
        const SizedBox(height: 12),
        FlexCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          borderRadius: AppConstants.radiusDefault,
          onTap: onTapScalePicker,
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: scale == null
                      ? flex.gradeWarningBg
                      : scheme.primaryContainer.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(9),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.school_outlined,
                  size: 16,
                  color: scale == null ? flex.gradeWarningColor : scheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  pillTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scale == null
                        ? scheme.onSurfaceVariant
                        : scheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
