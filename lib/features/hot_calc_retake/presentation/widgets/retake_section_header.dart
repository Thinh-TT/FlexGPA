import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/grade_badge.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:material_ui/material_ui.dart';

/// Header, conditional-pass warning banner, zero-credit guard, and quick add CTA
/// for Section B (Retake ROI Optimizer).
class RetakeSectionHeader extends StatelessWidget {
  const RetakeSectionHeader({
    super.key,
    required this.activeScale,
    required this.accumulatedCredits,
    required this.conditionalOrFailCount,
    required this.hasRetakeCourses,
    required this.onTapAddRetake,
    required this.onGoToProfileTab,
  });

  final GradingScale? activeScale;
  final int accumulatedCredits;
  final int conditionalOrFailCount;
  final bool hasRetakeCourses;
  final VoidCallback onTapAddRetake;
  final VoidCallback onGoToProfileTab;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              Icons.published_with_changes_rounded,
              size: 20,
              color: flex.gradeWarningColor,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Đề xuất Môn Học Cải Thiện',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const GradeBadge(
              label: 'Đặc trị D / D+',
              tone: GradeBadgeTone.warning,
              compact: true,
            ),
          ],
        ),
        if (accumulatedCredits <= 0) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
              border: Border.all(
                color: scheme.primary.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: scheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        Text(
                          'Cần nhập Số TC đã tích lũy ở Tổng quan để tính +ΔGPA.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        TextButton(
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, 30),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: onGoToProfileTab,
                          child: const Text('Cập nhật ở Tổng quan →'),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        if (conditionalOrFailCount > 0) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: flex.gradeWarningBg,
              borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
              border: Border.all(
                color: flex.gradeWarningColor.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 18,
                  color: flex.gradeWarningColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(text: 'Phát hiện '),
                        TextSpan(
                          text: '$conditionalOrFailCount môn điểm D / D+',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        TextSpan(
                          text: activeScale != null
                              ? ' (Đạt có điều kiện theo ${activeScale!.shortLabel}). '
                              : ' (Đạt có điều kiện). ',
                        ),
                        const TextSpan(
                          text:
                              'Thứ tự ưu tiên học lại theo độ bật GPA cao nhất:',
                        ),
                      ],
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: flex.gradeWarningColor,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (hasRetakeCourses) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: onTapAddRetake,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
              ),
            ),
            icon: const Icon(Icons.add_circle_outline_rounded, size: 19),
            label: const Text('Thêm môn điểm thấp (D / D+ / C)'),
          ),
        ],
      ],
    );
  }
}
