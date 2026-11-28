import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/domain/models/grade_tier.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:material_ui/material_ui.dart';

/// Displays active university grading scale summary with quick jump to Tab 4,
/// or a prominent selection prompt when no scale is selected yet.
class RuleBannerPill extends StatelessWidget {
  const RuleBannerPill({
    super.key,
    required this.activeScale,
    required this.roundToHalf,
    required this.onTapSelectScale,
    required this.onTapScaleDetails,
  });

  final GradingScale? activeScale;
  final bool roundToHalf;
  final VoidCallback onTapSelectScale;
  final VoidCallback onTapScaleDetails;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    if (activeScale == null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTapSelectScale,
          borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: flex.gradeWarningBg,
              borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
              border: Border.all(
                color: flex.gradeWarningColor.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.school_outlined,
                  size: 18,
                  color: flex.gradeWarningColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Chưa chọn thang điểm trường',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: flex.gradeWarningColor,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Chọn ngay',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: scheme.primary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    final GradingScale scale = activeScale!;
    final String cutoffs = _formatScaleHighlights(scale);
    final String roundingSuffix = roundToHalf ? ' • Làm tròn 0.5' : '';
    final bool isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: isDark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
        border: Border.all(
          color: scheme.primary.withValues(alpha: isDark ? 0.35 : 0.22),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.verified_rounded,
            size: 18,
            color: scheme.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: scale.shortLabel,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: scheme.primary,
                    ),
                  ),
                  TextSpan(
                    text: ' ($cutoffs$roundingSuffix)',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              style: theme.textTheme.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: onTapScaleDetails,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Chi tiết',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: scheme.primary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatScaleHighlights(GradingScale scale) {
    final List<String> preferred = <String>['B+', 'C+', 'D+'];
    final List<String> parts = <String>[];
    for (final String letter in preferred) {
      final GradeTier? tier = scale.findByLetter(letter);
      if (tier != null) {
        parts.add('${tier.letter} ${tier.minScore10.toStringAsFixed(1)}');
      }
    }
    if (parts.length >= 2) {
      return parts.join(' | ');
    }
    // Fallback for scales without '+' grades (e.g. Preset 5 Basic 5-tier).
    final List<GradeTier> passing = scale.sortedDescendingTiers
        .where((GradeTier t) => t.isPassing)
        .take(3)
        .toList(growable: false);
    return passing
        .map((GradeTier t) => '${t.letter} ${t.minScore10.toStringAsFixed(1)}')
        .join(' | ');
  }
}
