import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Semantic tone for [GradeBadge] corresponding to academic status.
enum GradeBadgeTone { safe, warning, danger, neutral }

/// Pill badge displaying letter grades or academic status (e.g. A, B+, D+, F).
class GradeBadge extends StatelessWidget {
  const GradeBadge({
    super.key,
    required this.label,
    this.tone = GradeBadgeTone.safe,
    this.compact = false,
    this.leadingIcon,
  });

  final String label;
  final GradeBadgeTone tone;
  final bool compact;
  final IconData? leadingIcon;

  @override
  Widget build(BuildContext context) {
    final FlexThemeExtension flex = context.flexTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    final (Color textColor, Color bgColor, Color borderColor) = switch (tone) {
      GradeBadgeTone.safe => (
        flex.gradeSafeColor,
        flex.gradeSafeBg,
        flex.gradeSafeColor.withValues(alpha: 0.25),
      ),
      GradeBadgeTone.warning => (
        flex.gradeWarningColor,
        flex.gradeWarningBg,
        flex.gradeWarningColor.withValues(alpha: 0.25),
      ),
      GradeBadgeTone.danger => (
        flex.gradeDangerColor,
        flex.gradeDangerBg,
        flex.gradeDangerColor.withValues(alpha: 0.25),
      ),
      GradeBadgeTone.neutral => (
        scheme.onPrimaryContainer,
        scheme.primaryContainer,
        scheme.primary.withValues(alpha: 0.22),
      ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 11,
        vertical: compact ? 3.5 : 5,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leadingIcon != null) ...[
            Icon(leadingIcon, size: compact ? 12 : 14, color: textColor),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: compact
                    ? AppConstants.monoFontFamily
                    : AppConstants.fontFamily,
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w600,
                color: textColor,
                height: 1.2,
                fontFeatures: const <FontFeature>[
                  FontFeature.tabularFigures(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
