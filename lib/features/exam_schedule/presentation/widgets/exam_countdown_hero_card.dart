import 'dart:async';

import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/flex_card.dart';
import 'package:flexgpa/core/widgets/grade_badge.dart';
import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/features/exam_schedule/presentation/exam_schedule_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// In-app live countdown hero card showing remaining time (Days : Hours : Minutes)
/// to the earliest upcoming exam or project deadline.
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

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final ExamSchedule? earliest = _findEarliestUpcomingExam();

    if (earliest == null) {
      return _buildEmptyHeroCard(context, theme, scheme, flex);
    }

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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                    Text(
                      'MÔN THI GẦN NHẤT',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.primary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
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
                        content: Text('Đã gửi thông báo test cục bộ thành công!'),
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
                iconColor: const Color(0xFF0EA5E9),
                label: earliest.room,
              ),
              _InfoPill(
                icon: Icons.assignment_outlined,
                iconColor: Colors.amber,
                label: earliest.weightLabel.isNotEmpty
                    ? earliest.weightLabel
                    : earliest.examType,
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spaceSm),
          const Divider(height: 16),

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
    final bool hasFinishedAll = widget.exams.isNotEmpty &&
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
                : 'Thêm lịch thi để xem đồng hồ đếm ngược và nhận thông báo nhắc trước 3 ngày, 1 ngày, 2 giờ.',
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
