import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/app_typography.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/compact_screen_header.dart';
import 'package:flexgpa/core/widgets/screen_help_sheet.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/features/home_strategy/presentation/home_strategy_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Compact single-line brand header (FG monograph + Newsreader title + Theme + (?))
/// and warm-sand editorial school selector pill.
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
          titleColor: scheme.onSurface,
          helpTopic: HelpTopic.homeStrategy,
          leading: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: BorderRadius.circular(AppConstants.radiusSm),
            ),
            alignment: Alignment.center,
            child: Text(
              'FG',
              style: AppTypography.titleMd.copyWith(
                fontFamily: AppConstants.displayFontFamily,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: scheme.onPrimary,
                height: 1.0,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTapScalePicker,
            borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: flex.subtleSurface,
                borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
                border: Border.all(color: flex.cardBorder),
              ),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: scale == null
                          ? flex.gradeWarningBg
                          : scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: scale == null
                            ? flex.gradeWarningColor.withValues(alpha: 0.25)
                            : scheme.primary.withValues(alpha: 0.18),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.school_outlined,
                      size: 15,
                      color: scale == null
                          ? flex.gradeWarningColor
                          : scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      pillTitle,
                      style: theme.textTheme.labelLarge?.copyWith(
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
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
