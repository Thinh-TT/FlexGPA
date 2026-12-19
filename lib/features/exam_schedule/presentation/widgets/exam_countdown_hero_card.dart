import 'dart:async';

import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/flex_card.dart';
import 'package:flexgpa/core/widgets/grade_badge.dart';
import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/domain/models/exam_target_insight.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/features/exam_schedule/data/calendar_export_service.dart';
import 'package:flexgpa/features/exam_schedule/presentation/exam_schedule_controller.dart';
import 'package:flexgpa/features/onboarding/presentation/quick_university_setup_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// In-app live countdown hero card showing remaining time (Days : Hours : Minutes),
/// target final-exam score insight, study checklist progress, and 1-tap calendar export.
class ExamCountdownHeroCard extends ConsumerStatefulWidget {
  const ExamCountdownHeroCard({
    super.key,
    required this.exams,
    required this.onAddExam,
  });

  final List<ExamSchedule> exams;
  final VoidCallback onAddExam;

  @override
  ConsumerState<ExamCountdownHeroCard> createState() =>
      _ExamCountdownHeroCardState();
}

class _ExamCountdownHeroCardState extends ConsumerState<ExamCountdownHeroCard> {
  Timer? _timer;
  bool _isChecklistExpanded = false;

  @override
  void initState() {
    super.initState();
    // Update live countdown every 30 seconds.
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  ExamSchedule? _findEarliestUpcomingExam() {
    final DateTime now = DateTime.now();
    final List<ExamSchedule> upcoming = widget.exams
        .where((ExamSchedule e) => !e.isCompleted && e.examDateTime.isAfter(now))
        .toList(growable: false);

    if (upcoming.isEmpty) return null;

    upcoming.sort(
      (ExamSchedule a, ExamSchedule b) =>
          a.examDateTime.compareTo(b.examDateTime),
    );
    return upcoming.first;
  }

  Future<void> _exportExamToCalendar(
    ExamSchedule exam,
    ExamTargetInsight? insight,
  ) async {
    unawaited(HapticFeedback.selectionClick());
    final CalendarExportResult result = await ref
        .read(examScheduleControllerProvider.notifier)
        .exportToCalendar(exam, insight);

    if (!mounted) return;
    final String message = switch (result) {
      CalendarExportResult.openedCalendarApp =>
        'Đã mở ứng dụng Lịch điện thoại với thông tin môn thi!',
      CalendarExportResult.sharedIcsFile =>
        'Đã tạo file lịch (.ics) — chọn ứng dụng Lịch để lưu!',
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
    final ExamSchedule? earliest = _findEarliestUpcomingExam();

    if (earliest == null) {
      return _buildEmptyHeroCard(context, theme, scheme, flex);
    }

    final Map<String, ExamTargetInsight> insights = ref.watch(
      examTargetInsightsProvider,
    );
    final ExamTargetInsight? insight = insights[earliest.id];

    final Duration remaining = earliest.examDateTime.difference(DateTime.now());
    final int days = remaining.inDays;
    final int hours = remaining.inHours % 24;
    final int minutes = remaining.inMinutes % 60;

    final String dayStr = days.toString().padLeft(2, '0');
    final String hourStr = hours.toString().padLeft(2, '0');
    final String minStr = minutes.toString().padLeft(2, '0');

    final DateFormat dateFormat = DateFormat('dd/MM • HH:mm');
    final String formattedDate = dateFormat.format(earliest.examDateTime);

    return FlexCard(
      padding: const EdgeInsets.all(AppConstants.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Badge & Test Notif Action
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.12),
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusFull),
                    border: Border.all(
                      color: scheme.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Colors.amber,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'MÔN THI GẦN NHẤT',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Bắn thử thông báo test',
                icon: const Icon(Icons.notifications_active_outlined, size: 20),
                onPressed: () async {
                  unawaited(HapticFeedback.lightImpact());
                  await ref
                      .read(examScheduleControllerProvider.notifier)
                      .sendTestNotification();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Đã gửi thông báo test cục bộ thành công!',
                        ),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spaceSm),

          // Countdown Display Box
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
              border: Border.all(
                color: scheme.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              children: [
                Text(
                  'CÒN LẠI TRƯỚC GIỜ G',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _TimeBlock(value: dayStr, unit: 'NGÀY'),
                      _TimeSeparator(color: scheme.primary),
                      _TimeBlock(value: hourStr, unit: 'GIỜ'),
                      _TimeSeparator(color: scheme.primary),
                      _TimeBlock(value: minStr, unit: 'PHÚT'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spaceMd),

          // Subject Name & Metadata Pill
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      earliest.subjectName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (earliest.courseCode != null ||
                        earliest.credits != null) ...[
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        children: [
                          if (earliest.credits != null)
                            GradeBadge(
                              label: '${earliest.credits} TC',
                              tone: GradeBadgeTone.neutral,
                              compact: true,
                            ),
                          if (earliest.courseCode != null &&
                              earliest.courseCode!.isNotEmpty)
                            GradeBadge(
                              label: 'Mã: ${earliest.courseCode}',
                              tone: GradeBadgeTone.neutral,
                              compact: true,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spaceSm),

          // 3 Info Pills (Date/Time, Room, Weight/Type)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoPill(
                icon: Icons.schedule_rounded,
                iconColor: scheme.primary,
                label: formattedDate,
              ),
              _InfoPill(
                icon: Icons.location_on_outlined,
                iconColor: scheme.primary,
                label: earliest.room,
              ),
              _InfoPill(
                icon: Icons.assignment_outlined,
                iconColor: flex.gradeWarningColor,
                label: earliest.weightLabel.isNotEmpty
                    ? earliest.weightLabel
                    : earliest.examType,
              ),
            ],
          ),

          // Battle Target Banner (when linked to a Tab 2 course)
          if (insight != null &&
              insight.status != ExamTargetStatus.unlinked) ...[
            const SizedBox(height: AppConstants.spaceSm),
            _BattleTargetBanner(
              exam: earliest,
              insight: insight,
              onSelectTargetTier: (String tierLetter) {
                unawaited(HapticFeedback.selectionClick());
                unawaited(
                  ref
                      .read(examScheduleControllerProvider.notifier)
                      .updateTargetTier(earliest, tierLetter),
                );
              },
              onGoEnterProcessScore: () {
                context.go('${AppConstants.routeCalcRetake}?section=hot');
              },
              onSelectScale: () {
                unawaited(
                  showQuickUniversitySetupSheet(context, isOnboarding: false),
                );
              },
            ),
          ],

          // Mini Study Checklist (when exam has checklist items)
          if (earliest.hasChecklist) ...[
            const SizedBox(height: AppConstants.spaceSm),
            _HeroChecklistBox(
              exam: earliest,
              isExpanded: _isChecklistExpanded,
              onToggleExpand: () {
                setState(() => _isChecklistExpanded = !_isChecklistExpanded);
              },
              onToggleItem: (String itemId) {
                unawaited(HapticFeedback.selectionClick());
                unawaited(
                  ref
                      .read(examScheduleControllerProvider.notifier)
                      .toggleChecklistItem(earliest, itemId),
                );
              },
            ),
          ],

          const SizedBox(height: AppConstants.spaceSm),

          // 1-Tap Export to Device Calendar Button
          OutlinedButton.icon(
            onPressed: () => _exportExamToCalendar(earliest, insight),
            icon: const Icon(Icons.event_available_rounded, size: 18),
            label: const Text('Thêm vào Lịch điện thoại'),
            style: OutlinedButton.styleFrom(
              visualDensity: VisualDensity.compact,
              minimumSize: const Size.fromHeight(40),
            ),
          ),

          const Divider(height: 20),

          // Automatic Reminder Switch Row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🔔 Nhắc lịch tự động',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Trước 3 ngày, 1 ngày và 2 giờ',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: earliest.reminderEnabled,
                onChanged: (bool value) {
                  unawaited(HapticFeedback.selectionClick());
                  ref
                      .read(examScheduleControllerProvider.notifier)
                      .toggleReminder(earliest, value);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyHeroCard(
    BuildContext context,
    ThemeData theme,
    ColorScheme scheme,
    FlexThemeExtension flex,
  ) {
    final bool hasFinishedAll =
        widget.exams.isNotEmpty &&
        widget.exams.every((ExamSchedule e) => e.isCompleted);

    return FlexCard(
      padding: const EdgeInsets.all(AppConstants.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: flex.subtleSurface,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              hasFinishedAll ? '🎉' : '⏰',
              style: const TextStyle(fontSize: 28),
            ),
          ),
          const SizedBox(height: AppConstants.spaceSm),
          Text(
            hasFinishedAll
                ? 'Bạn đã hoàn thành hết lịch thi sắp tới!'
                : 'Chưa có lịch thi hay hạn chót nào',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            hasFinishedAll
                ? 'Tất cả các môn thi/đồ án đã được đánh dấu hoàn thành.'
                : 'Thêm lịch thi (hoặc chọn nhanh từ môn học Tab 2) để xem đếm ngược và điểm thi CK mục tiêu.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppConstants.spaceMd),
          FilledButton.icon(
            onPressed: widget.onAddExam,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Thêm lịch thi mới'),
          ),
        ],
      ),
    );
  }
}

class _BattleTargetBanner extends StatelessWidget {
  const _BattleTargetBanner({
    required this.exam,
    required this.insight,
    required this.onSelectTargetTier,
    required this.onGoEnterProcessScore,
    required this.onSelectScale,
  });

  final ExamSchedule exam;
  final ExamTargetInsight insight;
  final ValueChanged<String> onSelectTargetTier;
  final VoidCallback onGoEnterProcessScore;
  final VoidCallback onSelectScale;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    Color bgColor = scheme.primaryContainer.withValues(alpha: 0.45);
    Color borderColor = scheme.primary.withValues(alpha: 0.25);
    Color fgColor = scheme.primary;
    IconData leadingIcon = Icons.track_changes_rounded;

    if (insight.status == ExamTargetStatus.targetComputed &&
        insight.primaryHint != null) {
      final FinalExamHint hint = insight.primaryHint!;
      if (hint.alreadyGuaranteed) {
        bgColor = flex.gradeSafeBg;
        borderColor = flex.gradeSafeColor.withValues(alpha: 0.35);
        fgColor = flex.gradeSafeColor;
        leadingIcon = Icons.verified_rounded;
      } else if (hint.isImpossible) {
        bgColor = flex.gradeWarningBg;
        borderColor = flex.gradeWarningColor.withValues(alpha: 0.35);
        fgColor = flex.gradeWarningColor;
        leadingIcon = Icons.warning_amber_rounded;
      }
    } else if (insight.status == ExamTargetStatus.alreadyGraded) {
      bgColor = flex.gradeSafeBg;
      borderColor = flex.gradeSafeColor.withValues(alpha: 0.3);
      fgColor = flex.gradeSafeColor;
      leadingIcon = Icons.check_circle_outline_rounded;
    } else if (insight.status == ExamTargetStatus.noScaleSelected ||
        insight.status == ExamTargetStatus.missingProcessScore ||
        insight.status == ExamTargetStatus.directModeCourse) {
      bgColor = flex.subtleSurface;
      borderColor = flex.cardBorder;
      fgColor = scheme.onSurface;
      leadingIcon = Icons.tips_and_updates_outlined;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(leadingIcon, size: 18, color: fgColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              insight.shortSummary,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: fgColor,
              ),
            ),
          ),
          if (insight.status == ExamTargetStatus.targetComputed &&
              insight.selectableHints.isNotEmpty) ...[
            const SizedBox(width: 6),
            PopupMenuButton<String>(
              tooltip: 'Đổi hạng mục tiêu',
              onSelected: onSelectTargetTier,
              itemBuilder: (BuildContext ctx) {
                return insight.selectableHints
                    .map((FinalExamHint h) {
                      final String scoreText = h.alreadyGuaranteed
                          ? 'Đã chắc ✓'
                          : h.isImpossible
                          ? 'Vượt 10.0'
                          : 'CK ≥ ${h.requiredFinalScore.toStringAsFixed(1)}';
                      return PopupMenuItem<String>(
                        value: h.targetTier.letter,
                        child: Text('${h.targetTier.letter} — $scoreText'),
                      );
                    })
                    .toList(growable: false);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: flex.cardSurface,
                  borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Mục tiêu: ${insight.primaryHint!.targetTier.letter}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: fgColor,
                      ),
                    ),
                    Icon(Icons.arrow_drop_down_rounded, size: 16, color: fgColor),
                  ],
                ),
              ),
            ),
          ] else if (insight.status == ExamTargetStatus.missingProcessScore) ...[
            const SizedBox(width: 6),
            TextButton(
              onPressed: onGoEnterProcessScore,
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Nhập QT →'),
            ),
          ] else if (insight.status == ExamTargetStatus.noScaleSelected) ...[
            const SizedBox(width: 6),
            TextButton(
              onPressed: onSelectScale,
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Chọn thang'),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeroChecklistBox extends StatelessWidget {
  const _HeroChecklistBox({
    required this.exam,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onToggleItem,
  });

  final ExamSchedule exam;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final ValueChanged<String> onToggleItem;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    final int total = exam.studyChecklist.length;
    final int done = exam.completedChecklistCount;
    final double progress = total > 0 ? done / total : 0.0;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: flex.subtleSurface,
        borderRadius: BorderRadius.circular(AppConstants.radiusDefault),
        border: Border.all(color: flex.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onToggleExpand,
            borderRadius: BorderRadius.circular(AppConstants.radiusSm),
            child: Row(
              children: [
                Icon(
                  Icons.checklist_rounded,
                  size: 17,
                  color: scheme.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Ôn tập: $done/$total mục đã xong',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppConstants.radiusFull),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
            ),
          ),
          if (isExpanded) ...[
            const SizedBox(height: 6),
            for (final ExamChecklistItem item in exam.studyChecklist)
              InkWell(
                onTap: () => onToggleItem(item.id),
                borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        item.isDone
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded,
                        size: 18,
                        color: item.isDone
                            ? flex.gradeSafeColor
                            : scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.title,
                          style: theme.textTheme.bodySmall?.copyWith(
                            decoration: item.isDone
                                ? TextDecoration.lineThrough
                                : null,
                            color: item.isDone
                                ? scheme.onSurfaceVariant
                                : scheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _TimeBlock extends StatelessWidget {
  const _TimeBlock({required this.value, required this.unit});

  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: flex.cardSurface,
        borderRadius: BorderRadius.circular(AppConstants.radiusSm + 2),
        border: Border.all(color: flex.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
              color: scheme.primary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            unit,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 10,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeSeparator extends StatelessWidget {
  const _TimeSeparator({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Text(
        ':',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          color: color.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final FlexThemeExtension flex = context.flexTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: flex.subtleSurface,
        borderRadius: BorderRadius.circular(AppConstants.radiusSm + 2),
        border: Border.all(color: flex.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
