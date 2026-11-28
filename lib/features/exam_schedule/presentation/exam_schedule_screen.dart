import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/data/repositories/exam_schedule_repository.dart';
import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/features/exam_schedule/presentation/widgets/add_edit_exam_sheet.dart';
import 'package:flexgpa/features/exam_schedule/presentation/widgets/exam_countdown_hero_card.dart';
import 'package:flexgpa/features/exam_schedule/presentation/widgets/exam_timeline_list.dart';
import 'package:flexgpa/features/exam_schedule/presentation/widgets/theme_and_weight_card.dart';
import 'package:flexgpa/features/grading_scale/presentation/grading_scale_section.dart';
import 'package:flexgpa/features/home_widget/presentation/pin_widget_banner_card.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Tab 4 screen combining Exam Schedule (Countdown, CRUD, Local Notifications)
/// and App Configuration (Theme mode, grading weights, 5+1 grading scales).
class ExamScheduleScreen extends ConsumerStatefulWidget {
  const ExamScheduleScreen({super.key, this.section});

  final String? section;

  @override
  ConsumerState<ExamScheduleScreen> createState() => _ExamScheduleScreenState();
}

class _ExamScheduleScreenState extends ConsumerState<ExamScheduleScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _scaleSectionKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScrollToSection();
    });
  }

  @override
  void didUpdateWidget(covariant ExamScheduleScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.section != oldWidget.section) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkScrollToSection();
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _checkScrollToSection() {
    if (widget.section == 'scale') {
      final BuildContext? targetContext = _scaleSectionKey.currentContext;
      if (targetContext != null) {
        Scrollable.ensureVisible(
          targetContext,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<List<ExamSchedule>> examsAsync =
        ref.watch(examSchedulesStreamProvider);
    final List<ExamSchedule> exams =
        examsAsync.value ?? const <ExamSchedule>[];

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        controller: _scrollController,
        key: const PageStorageKey<String>('exam_schedule_scroll'),
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spaceMd,
          AppConstants.spaceSm,
          AppConstants.spaceMd,
          AppConstants.spaceLg + 64, // clearance for bottom navigation
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Header with Title & Add Exam Action
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lịch Thi & Thang Điểm',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '⏰ Lịch Thi & Cấu Hình Trường',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    showAddEditExamSheet(context);
                  },
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('+ Thêm lịch'),
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spaceMd),

            // 2. UI Theme Mode & Component Weight Options (T06.1)
            const ThemeAndWeightCard(),
            const SizedBox(height: AppConstants.spaceMd),

            // 3. Countdown Hero Card (T06.2 & T08)
            ExamCountdownHeroCard(
              exams: exams,
              onAddExam: () => showAddEditExamSheet(context),
            ),
            const SizedBox(height: AppConstants.spaceSm),

            // 3b. Home Screen Widget Pin Banner (T09)
            const PinWidgetBannerCard(),
            const SizedBox(height: AppConstants.spaceMd),

            // 4. Upcoming Deadlines Timeline (T06.2)
            ExamTimelineList(exams: exams),
            const SizedBox(height: AppConstants.spaceMd),

            // 5. Grading Scale Presets & Matrix 3x3 (T06.4, T06.5)
            GradingScaleSection(key: _scaleSectionKey),
          ],
        ),
      ),
    );
  }
}
