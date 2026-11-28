import 'dart:async';

import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/grade_badge.dart';
import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/domain/models/exam_target_insight.dart';
import 'package:flexgpa/features/exam_schedule/data/calendar_export_service.dart';
import 'package:flexgpa/features/exam_schedule/presentation/exam_schedule_controller.dart';
import 'package:flexgpa/features/exam_schedule/presentation/widgets/add_edit_exam_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Timeline list of upcoming and completed exams/deadlines with
/// priority color bars, target final-score pills, calendar export, and swipe-to-delete.
class ExamTimelineList extends ConsumerStatefulWidget {
  const ExamTimelineList({super.key, required this.exams});

  final List<ExamSchedule> exams;

  @override
  ConsumerState<ExamTimelineList> createState() => _ExamTimelineListState();
}

class _ExamTimelineListState extends ConsumerState<ExamTimelineList> {
  bool _isCompletedExpanded = false;

  Future<void> _exportExam(
    BuildContext context,
    ExamSchedule exam,
    ExamTargetInsight? insight,
  ) async {
    unawaited(HapticFeedback.selectionClick());
    final CalendarExportResult result = await ref
        .read(examScheduleControllerProvider.notifier)
        .exportToCalendar(exam, insight);

    if (!context.mounted) return;
    final String message = switch (result) {
      CalendarExportResult.openedCalendarApp =>
        'Đã mở Lịch điện thoại cho "${exam.subjectName}"',
      CalendarExportResult.sharedIcsFile =>
        'Đã tạo file lịch (.ics) cho "${exam.subjectName}"',
      CalendarExportResult.failed =>
        'Không thể mở ứng dụng Lịch trên thiết bị này.',
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final Map<String, ExamTargetInsight> insights = ref.watch(
      examTargetInsightsProvider,
    );

    final DateTime now = DateTime.now();
    final List<ExamSchedule> upcoming = widget.exams
        .where((ExamSchedule e) => !e.isCompleted && e.examDateTime.isAfter(now))
        .toList(growable: false)
      ..sort(
        (ExamSchedule a, ExamSchedule b) =>
            a.examDateTime.compareTo(b.examDateTime),
      );

    final List<ExamSchedule> completedOrPast = widget.exams
        .where((ExamSchedule e) => e.isCompleted || !e.examDateTime.isAfter(now))
        .toList(growable: false)
      ..sort(
        (ExamSchedule a, ExamSchedule b) =>
            b.examDateTime.compareTo(a.examDateTime),
      );

    if (upcoming.isEmpty && completedOrPast.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Upcoming Header
        Row(
          children: [
            const Text('⏳', style: TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Hạn Chót Sắp Đến (${upcoming.length} sự kiện)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spaceSm),

        // Upcoming Items
        if (upcoming.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppConstants.spaceMd),
            decoration: BoxDecoration(
              color: flex.subtleSurface,
              borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
              border: Border.all(color: flex.cardBorder),
            ),
            child: Text(
              'Không có hạn chót sắp đến.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: upcoming.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (BuildContext ctx, int index) {
              final ExamSchedule exam = upcoming[index];
              final ExamTargetInsight? insight = insights[exam.id];
              return _ExamItemCard(
                key: ValueKey<String>(exam.id),
                exam: exam,
                insight: insight,
                isCompleted: false,
                onTap: () => showAddEditExamSheet(context, exam: exam),
                onExportCalendar: () => _exportExam(context, exam, insight),
                onToggleComplete: () {
                  HapticFeedback.selectionClick();
                  ref
                      .read(examScheduleControllerProvider.notifier)
                      .toggleCompletion(exam, true);
                },
                onDelete: () => _handleDelete(context, exam),
              );
            },
          ),

        // Completed / Past section (collapsible)
        if (completedOrPast.isNotEmpty) ...[
          const SizedBox(height: AppConstants.spaceMd),
          InkWell(
            onTap: () {
              setState(() => _isCompletedExpanded = !_isCompletedExpanded);
            },
            borderRadius: BorderRadius.circular(AppConstants.radiusSm),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: Row(
                children: [
                  Icon(
                    _isCompletedExpanded
                        ? Icons.keyboard_arrow_down_rounded
                        : Icons.keyboard_arrow_right_rounded,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Đã hoàn thành / Đã qua (${completedOrPast.length})',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isCompletedExpanded) ...[
            const SizedBox(height: 6),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: completedOrPast.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (BuildContext ctx, int index) {
                final ExamSchedule exam = completedOrPast[index];
                final ExamTargetInsight? insight = insights[exam.id];
                return _ExamItemCard(
                  key: ValueKey<String>(exam.id),
                  exam: exam,
                  insight: insight,
                  isCompleted: exam.isCompleted,
                  onTap: () => showAddEditExamSheet(context, exam: exam),
                  onExportCalendar: () => _exportExam(context, exam, insight),
                  onToggleComplete: () {
                    HapticFeedback.selectionClick();
                    ref
                        .read(examScheduleControllerProvider.notifier)
                        .toggleCompletion(exam, !exam.isCompleted);
                  },
                  onDelete: () => _handleDelete(context, exam),
                );
              },
            ),
          ],
        ],
      ],
    );
  }

  void _handleDelete(BuildContext context, ExamSchedule exam) {
    unawaited(HapticFeedback.mediumImpact());
    ref.read(examScheduleControllerProvider.notifier).deleteExam(exam);

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã xóa "${exam.subjectName}"'),
        action: SnackBarAction(
          label: 'Hoàn tác',
          onPressed: () {
            ref.read(examScheduleControllerProvider.notifier).createExam(exam);
          },
        ),
      ),
    );
  }
}

class _ExamItemCard extends StatelessWidget {
  const _ExamItemCard({
    super.key,
    required this.exam,
    required this.insight,
    required this.isCompleted,
    required this.onTap,
    required this.onExportCalendar,
    required this.onToggleComplete,
    required this.onDelete,
  });

  final ExamSchedule exam;
  final ExamTargetInsight? insight;
  final bool isCompleted;
  final VoidCallback onTap;
  final VoidCallback onExportCalendar;
  final VoidCallback onToggleComplete;
  final VoidCallback onDelete;

  static String _formatRemainingTime(Duration remaining, String formattedDate) {
    if (remaining.inSeconds <= 0) return formattedDate;
    if (remaining.inDays >= 1) {
      return 'Còn ${remaining.inDays} ngày • $formattedDate';
    }
    if (remaining.inHours >= 1) {
      return 'Còn ${remaining.inHours} giờ • $formattedDate';
    }
    final int mins = remaining.inMinutes < 1 ? 1 : remaining.inMinutes;
    return 'Còn $mins phút • $formattedDate';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    final Duration remaining = exam.examDateTime.difference(DateTime.now());
    final bool isUrgent = remaining.inDays <= 3 && remaining.inSeconds > 0;
    final Color priorityBarColor = isCompleted
        ? scheme.outlineVariant
        : (isUrgent ? flex.gradeWarningColor : scheme.primary);

    final DateFormat dateFormat = DateFormat('dd/MM • HH:mm');
    final String formattedDate = dateFormat.format(exam.examDateTime);
    final String? compactTarget = insight?.compactBadgeText;

    return Dismissible(
      key: ValueKey<String>('dismiss_${exam.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
        ),
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) => onDelete(),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
          child: Container(
            decoration: BoxDecoration(
              color: flex.cardSurface,
              borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
              border: Border.all(color: flex.cardBorder),
            ),
            clipBehavior: Clip.antiAlias,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Left Priority Color Indicator Bar
                  Container(width: 5, color: priorityBarColor),
                  const SizedBox(width: 12),

                  // Main Information
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  exam.subjectName,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    decoration: isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: isCompleted
                                        ? scheme.onSurfaceVariant
                                        : scheme.onSurface,
                                  ),
                                ),
                              ),
                              if (exam.weightLabel.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                GradeBadge(
                                  label: exam.weightLabel,
                                  tone: isUrgent
                                      ? GradeBadgeTone.warning
                                      : GradeBadgeTone.neutral,
                                  compact: true,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 4,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Icon(
                                isUrgent
                                    ? Icons.timer_outlined
                                    : Icons.event_outlined,
                                size: 14,
                                color: isUrgent
                                    ? flex.gradeWarningColor
                                    : scheme.onSurfaceVariant,
                              ),
                              Text(
                                _formatRemainingTime(remaining, formattedDate),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: isUrgent
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isUrgent
                                      ? flex.gradeWarningColor
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                              if (exam.room.isNotEmpty)
                                Text(
                                  '• ${exam.room}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                          if (compactTarget != null || exam.hasChecklist) ...[
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                if (compactTarget != null)
                                  GradeBadge(
                                    label: '🎯 $compactTarget',
                                    tone: insight?.primaryHint?.alreadyGuaranteed ==
                                                true ||
                                            insight?.status ==
                                                ExamTargetStatus.alreadyGraded
                                        ? GradeBadgeTone.safe
                                        : insight?.primaryHint?.isImpossible ==
                                              true
                                        ? GradeBadgeTone.warning
                                        : GradeBadgeTone.neutral,
                                    compact: true,
                                  ),
                                if (exam.hasChecklist)
                                  GradeBadge(
                                    label:
                                        '✓ ${exam.completedChecklistCount}/${exam.studyChecklist.length} ôn tập',
                                    tone: exam.completedChecklistCount ==
                                            exam.studyChecklist.length
                                        ? GradeBadgeTone.safe
                                        : GradeBadgeTone.neutral,
                                    compact: true,
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // Quick Calendar Export & Completion Buttons
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!isCompleted)
                        IconButton(
                          tooltip: 'Thêm vào Lịch điện thoại',
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                            minWidth: 34,
                            minHeight: 34,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: onExportCalendar,
                          icon: Icon(
                            Icons.event_available_outlined,
                            size: 19,
                            color: scheme.primary,
                          ),
                        ),
                      IconButton(
                        tooltip: isCompleted
                            ? 'Đánh dấu chưa thi'
                            : 'Đánh dấu hoàn thành',
                        visualDensity: VisualDensity.compact,
                        onPressed: onToggleComplete,
                        icon: Icon(
                          isCompleted
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: isCompleted
                              ? flex.gradeSafeColor
                              : scheme.outline,
                        ),
                      ),
                    ],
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
