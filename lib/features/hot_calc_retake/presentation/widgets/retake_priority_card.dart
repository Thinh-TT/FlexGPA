import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/flex_card.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/grade_tier.dart';
import 'package:flexgpa/domain/models/retake_course.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Ranked retake candidate card showing Before -> Target (tap target to switch B+ <-> A),
/// GPA delta impact, and plan-toggle button.
class RetakePriorityCard extends StatelessWidget {
  const RetakePriorityCard({
    super.key,
    required this.result,
    required this.currentCumulativeGpa,
    required this.onQuickSwitchTarget,
    required this.onTogglePlanned,
    required this.onEdit,
    required this.onDelete,
  });

  final RetakeRoiResult result;
  final double currentCumulativeGpa;
  final VoidCallback onQuickSwitchTarget;
  final VoidCallback onTogglePlanned;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final RetakeCourse course = result.course;
    final bool isTop1 = result.rank == 1;
    final bool isTop2 = result.rank == 2;

    final String effectiveCurrentLetter =
        result.currentTier?.letter ?? course.currentLetter;
    final double effectiveCurrentGpa4 =
        result.currentTier?.gpa4 ?? course.currentGpa4;

    final String effectiveTargetLetter =
        result.targetTier?.letter ?? course.targetLetter;
    final double effectiveTargetGpa4 =
        result.targetTier?.gpa4 ?? course.targetGpa4;
    final GradeTier? targetTier = result.targetTier;

    final String beforeText = course.currentScore10 != null
        ? '${course.currentScore10!.toStringAsFixed(1)} ($effectiveCurrentLetter = ${effectiveCurrentGpa4.toStringAsFixed(1)})'
        : 'Điểm $effectiveCurrentLetter (${effectiveCurrentGpa4.toStringAsFixed(1)})';

    final String targetMinText = targetTier != null
        ? ' (≥ ${targetTier.minScore10.toStringAsFixed(1)})'
        : '';
    final String targetText =
        '$effectiveTargetLetter (${effectiveTargetGpa4.toStringAsFixed(1)})$targetMinText';

    final String deltaText = '+${result.deltaGpa.toStringAsFixed(2)}';
    final String transitionText =
        '${currentCumulativeGpa.toStringAsFixed(2)} ➔ ${result.projectedCumulativeGpa.toStringAsFixed(2)}';

    final String metaLine = course.courseCode != null
        ? '${course.courseCode} • ${course.credits} Tín chỉ'
        : '${course.credits} Tín chỉ';

    return Dismissible(
      key: ValueKey<String>('dismiss_retake_${course.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Xóa môn',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onErrorContainer,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.delete_outline_rounded, color: scheme.onErrorContainer),
          ],
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: FlexCard(
        showNeonGlow: isTop1 || course.isPlanned,
        borderColor: course.isPlanned
            ? scheme.primary
            : (isTop1 ? flex.gradeWarningColor.withValues(alpha: 0.45) : null),
        padding: const EdgeInsets.all(AppConstants.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _RankBadge(
                            rank: result.rank,
                            isTop1: isTop1,
                            isTop2: isTop2,
                          ),
                          Text(
                            metaLine,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        course.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Tùy chọn môn cải thiện',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  icon: Icon(
                    Icons.more_vert_rounded,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
                  onSelected: (String action) {
                    if (action == 'edit') {
                      onEdit();
                    } else if (action == 'delete') {
                      onDelete();
                    }
                  },
                  itemBuilder: (BuildContext ctx) => const <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18),
                          SizedBox(width: 8),
                          Text('Sửa môn cải thiện'),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded, size: 18),
                          SizedBox(width: 8),
                          Text('Xóa môn'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: flex.subtleSurface,
                borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
                border: Border.all(color: flex.cardBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hiện tại:',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          beforeText,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: result.isPriorityConditionalOrFail
                                ? flex.gradeDangerColor
                                : flex.gradeWarningColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onQuickSwitchTarget();
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: flex.gradeSafeBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: flex.gradeSafeColor.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Mục tiêu học lại:',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                            fontWeight: FontWeight.w700,
                                          ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Icon(
                                    Icons.swap_horiz_rounded,
                                    size: 14,
                                    color: flex.gradeSafeColor,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                targetText,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: flex.gradeSafeColor,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: isTop1
                    ? flex.gradeSafeBg
                    : scheme.primaryContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text(
                    '🚀 Kéo GPA tích lũy: $deltaText',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isTop1 ? flex.gradeSafeColor : scheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    transitionText,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isTop1
                          ? flex.gradeSafeColor
                          : scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: course.isPlanned
                  ? FilledButton.icon(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        onTogglePlanned();
                      },
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(42),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.bookmark_added_rounded, size: 18),
                      label: const Text('✓ Đã vào kế hoạch'),
                    )
                  : FilledButton.tonalIcon(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        onTogglePlanned();
                      },
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(42),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                      label: const Text('Đưa vào kế hoạch kỳ sau →'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RankBadge extends StatelessWidget {
  const _RankBadge({
    required this.rank,
    required this.isTop1,
    required this.isTop2,
  });

  final int rank;
  final bool isTop1;
  final bool isTop2;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    if (isTop1) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          gradient: flex.hotBadgeGradient,
          borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        ),
        child: const Text(
          '#1 Tối ưu nhất',
          style: TextStyle(
            fontFamily: AppConstants.fontFamily,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: 0.3,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: isTop2
            ? scheme.secondaryContainer.withValues(alpha: 0.65)
            : flex.subtleSurface,
        borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        border: Border.all(color: flex.cardBorder),
      ),
      child: Text(
        isTop2 ? '#2 Đề xuất' : '#$rank',
        style: theme.textTheme.labelSmall?.copyWith(
          color: isTop2 ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
