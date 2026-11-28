import 'dart:async';

import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/flex_card.dart';
import 'package:flexgpa/core/widgets/theme_toggle_pill.dart';
import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/retake_course.dart';
import 'package:flexgpa/domain/models/term_course.dart';
import 'package:flexgpa/features/exam_schedule/presentation/exam_schedule_controller.dart';
import 'package:flexgpa/features/exam_schedule/presentation/widgets/add_edit_exam_sheet.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_payload.dart';
import 'package:flexgpa/features/hot_calc_retake/domain/hot_calc_studio_mappers.dart';
import 'package:flexgpa/features/hot_calc_retake/presentation/hot_calc_retake_controller.dart';
import 'package:flexgpa/features/hot_calc_retake/presentation/widgets/add_edit_course_sheet.dart';
import 'package:flexgpa/features/hot_calc_retake/presentation/widgets/add_edit_retake_sheet.dart';
import 'package:flexgpa/features/hot_calc_retake/presentation/widgets/input_mode_and_ratio_bar.dart';
import 'package:flexgpa/features/hot_calc_retake/presentation/widgets/live_semester_summary_card.dart';
import 'package:flexgpa/features/hot_calc_retake/presentation/widgets/retake_campaign_summary_bar.dart';
import 'package:flexgpa/features/hot_calc_retake/presentation/widgets/retake_priority_card.dart';
import 'package:flexgpa/features/hot_calc_retake/presentation/widgets/retake_section_header.dart';
import 'package:flexgpa/features/hot_calc_retake/presentation/widgets/rule_banner_pill.dart';
import 'package:flexgpa/features/hot_calc_retake/presentation/widgets/term_course_card.dart';
import 'package:flexgpa/features/onboarding/presentation/quick_university_setup_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Tab 2: Live semester GPA calculator (Component & Direct modes) + D/D+ Retake ROI optimizer.
class HotCalcRetakeScreen extends ConsumerStatefulWidget {
  const HotCalcRetakeScreen({super.key, this.section});

  final String? section;

  @override
  ConsumerState<HotCalcRetakeScreen> createState() =>
      _HotCalcRetakeScreenState();
}

class _HotCalcRetakeScreenState extends ConsumerState<HotCalcRetakeScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _sectionHotKey = GlobalKey();
  final GlobalKey _sectionRetakeKey = GlobalKey();

  GoRouteInformationProvider? _routeInfoProvider;
  String? _lastRoutePath;
  String? _lastQuerySection;
  String _activeSection = 'hot';

  @override
  void initState() {
    super.initState();
    if (widget.section == 'retake') {
      _activeSection = 'retake';
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.section != null) {
        _scrollToSection(widget.section!);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final GoRouter? router = GoRouter.maybeOf(context);
    final GoRouteInformationProvider? nextProvider =
        router?.routeInformationProvider;
    if (!identical(_routeInfoProvider, nextProvider)) {
      _routeInfoProvider?.removeListener(_onRouteInfoChanged);
      _routeInfoProvider = nextProvider;
      _routeInfoProvider?.addListener(_onRouteInfoChanged);
      if (_routeInfoProvider != null) {
        final Uri uri = _routeInfoProvider!.value.uri;
        _lastRoutePath = uri.path;
        _lastQuerySection = uri.queryParameters['section'];
      }
    }
  }

  @override
  void didUpdateWidget(covariant HotCalcRetakeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.section != null && widget.section != oldWidget.section) {
      _scheduleScrollToSection(widget.section!);
    }
  }

  @override
  void dispose() {
    _routeInfoProvider?.removeListener(_onRouteInfoChanged);
    _scrollController.dispose();
    super.dispose();
  }

  void _onRouteInfoChanged() {
    final GoRouteInformationProvider? provider = _routeInfoProvider;
    if (!mounted || provider == null) return;
    final Uri uri = provider.value.uri;
    final String path = uri.path;
    final String? section = uri.queryParameters['section'];

    final bool arrivedAtTab =
        path == AppConstants.routeCalcRetake &&
        (_lastRoutePath != AppConstants.routeCalcRetake ||
            section != _lastQuerySection);

    _lastRoutePath = path;
    _lastQuerySection = section;

    if (arrivedAtTab && section != null) {
      _scheduleScrollToSection(section);
    }
  }

  void _scheduleScrollToSection(String section) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _scrollToSection(section);
    });
  }

  void _scrollToSection(String section) {
    final String normalized = section == 'retake' ? 'retake' : 'hot';
    if (_activeSection != normalized && mounted) {
      setState(() => _activeSection = normalized);
    }

    if (normalized == 'hot') {
      if (_scrollController.hasClients) {
        unawaited(
          _scrollController.animateTo(
            0.0,
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
          ),
        );
      }
      return;
    }

    final BuildContext? targetCtx = _sectionRetakeKey.currentContext;
    if (targetCtx != null) {
      unawaited(
        Scrollable.ensureVisible(
          targetCtx,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          alignment: 0.04,
        ),
      );
    }
  }

  void _openScalePicker() {
    unawaited(showQuickUniversitySetupSheet(context, isOnboarding: false));
  }

  Future<void> _openAddCourseSheet(HotCalcRetakeViewState viewState) async {
    final CourseSheetResult? result = await showAddEditCourseSheet(
      context,
      defaultInputMode: viewState.defaultInputMode,
      defaultProcessWeight: viewState.defaultProcessWeight ?? 0.5,
    );
    if (result == null || !mounted) return;

    await ref
        .read(hotCalcRetakeControllerProvider)
        .createTermCourse(
          name: result.name,
          courseCode: result.courseCode,
          credits: result.credits,
          inputMode: result.inputMode,
          processWeight: result.processWeight,
          processScore: result.processScore,
          finalScore: result.finalScore,
          directScore10: result.directScore10,
        );
  }

  Future<void> _openEditCourseSheet(
    HotCalcRetakeViewState viewState,
    TermCourse course,
  ) async {
    final CourseSheetResult? result = await showAddEditCourseSheet(
      context,
      initialCourse: course,
      defaultInputMode: viewState.defaultInputMode,
      defaultProcessWeight: viewState.defaultProcessWeight ?? 0.5,
    );
    if (result == null || !mounted) return;

    final double qt = result.processWeight.clamp(0.05, 0.95);
    final double ck = double.parse((1.0 - qt).toStringAsFixed(4));
    await ref
        .read(hotCalcRetakeControllerProvider)
        .updateTermCourse(
          course.copyWith(
            name: result.name,
            courseCode: () => result.courseCode,
            credits: result.credits,
            inputMode: result.inputMode,
            processWeight: qt,
            finalWeight: ck,
            processScore: () => result.processScore,
            finalScore: () => result.finalScore,
            directScore10: () => result.directScore10,
          ),
        );
  }

  Future<void> _deleteTermCourseWithUndo(TermCourse course) async {
    final HotCalcRetakeController controller = ref.read(
      hotCalcRetakeControllerProvider,
    );
    await controller.deleteTermCourse(course.id);
    if (!mounted) return;

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Đã xóa "${course.name}"'),
        action: SnackBarAction(
          label: 'Hoàn tác',
          onPressed: () {
            unawaited(controller.restoreTermCourse(course));
          },
        ),
      ),
    );
  }

  Future<void> _openAddRetakeSheet(HotCalcRetakeViewState viewState) async {
    final RetakeSheetResult? result = await showAddEditRetakeSheet(
      context,
      activeScale: viewState.activeScale,
    );
    if (result == null || !mounted) return;

    await ref
        .read(hotCalcRetakeControllerProvider)
        .createRetakeCourse(
          name: result.name,
          courseCode: result.courseCode,
          credits: result.credits,
          currentScore10: result.currentScore10,
          currentLetter: result.currentLetter,
          currentGpa4: result.currentGpa4,
          targetLetter: result.targetLetter,
          targetGpa4: result.targetGpa4,
        );
  }

  Future<void> _openEditRetakeSheet(
    HotCalcRetakeViewState viewState,
    RetakeCourse course,
  ) async {
    final RetakeSheetResult? result = await showAddEditRetakeSheet(
      context,
      initialCourse: course,
      activeScale: viewState.activeScale,
    );
    if (result == null || !mounted) return;

    await ref
        .read(hotCalcRetakeControllerProvider)
        .updateRetakeCourse(
          course.copyWith(
            name: result.name,
            courseCode: () => result.courseCode,
            credits: result.credits,
            currentScore10: () => result.currentScore10,
            currentLetter: result.currentLetter,
            currentGpa4: result.currentGpa4,
            targetLetter: result.targetLetter,
            targetGpa4: result.targetGpa4,
          ),
        );
  }

  Future<void> _deleteRetakeCourseWithUndo(RetakeCourse course) async {
    final HotCalcRetakeController controller = ref.read(
      hotCalcRetakeControllerProvider,
    );
    await controller.deleteRetakeCourse(course.id);
    if (!mounted) return;

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Đã xóa môn cải thiện "${course.name}"'),
        action: SnackBarAction(
          label: 'Hoàn tác',
          onPressed: () {
            unawaited(controller.restoreRetakeCourse(course));
          },
        ),
      ),
    );
  }

  Future<void> _addTermCourseToRetake(
    HotCalcRetakeViewState viewState,
    CourseScoreResult scoreResult,
  ) async {
    if (viewState.activeScale == null) return;
    await ref
        .read(hotCalcRetakeControllerProvider)
        .addLowGradeTermCourseToRetake(
          scoreResult,
          activeScale: viewState.activeScale!,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Đã đưa "${scoreResult.course.name}" vào Đề xuất Cải thiện',
          ),
          action: SnackBarAction(
            label: 'Xem ngay',
            onPressed: () => _scrollToSection('retake'),
          ),
        ),
      );
  }

  void _handoffSemesterToStudio(HotCalcRetakeViewState viewState) {
    final SemesterCalculationResult? sem = viewState.semesterResult;
    if (sem == null || sem.scoredCredits <= 0) return;

    final SemesterResultPayload payload =
        HotCalcStudioMappers.toSemesterResultPayload(
          profile: viewState.profile,
          semesterResult: sem,
          activeScale: viewState.activeScale,
        );
    ref.read(studioPayloadProvider.notifier).setPayload(payload);
    context.go(AppConstants.routeStudio);
  }

  void _handoffRetakeToStudio(HotCalcRetakeViewState viewState) {
    if (viewState.retakeSummary.rankedCourses.isEmpty) return;

    final RetakeCampaignPayload payload =
        HotCalcStudioMappers.toRetakeCampaignPayload(
          profile: viewState.profile,
          summary: viewState.retakeSummary,
          activeScale: viewState.activeScale,
        );
    ref.read(studioPayloadProvider.notifier).setPayload(payload);
    context.go(AppConstants.routeStudio);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;
    final HotCalcRetakeViewState viewState = ref.watch(
      hotCalcRetakeStateProvider,
    );
    final HotCalcRetakeController controller = ref.read(
      hotCalcRetakeControllerProvider,
    );
    final Map<String, ExamSchedule> upcomingExamByCourseId = ref.watch(
      nearestUpcomingExamByCourseIdProvider,
    );

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('hot_calc_retake_scroll'),
        controller: _scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spaceMd,
          AppConstants.spaceSm,
          AppConstants.spaceMd,
          AppConstants.spaceXl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: flex.gradeSafeColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Tính Điểm & Tối Ưu Học Phần',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppConstants.spaceSm),
                const ThemeTogglePill(),
              ],
            ),
            const SizedBox(height: 10),
            RuleBannerPill(
              activeScale: viewState.activeScale,
              roundToHalf: viewState.settings.roundComponentToHalf,
              onTapSelectScale: _openScalePicker,
              onTapScaleDetails: () =>
                  context.go('${AppConstants.routeExams}?section=scale'),
            ),
            const SizedBox(height: 10),
            _SectionJumpSwitcher(
              activeSection: _activeSection,
              onSelectSection: _scrollToSection,
            ),
            const SizedBox(height: AppConstants.spaceMd),
            KeyedSubtree(
              key: _sectionHotKey,
              child: LiveSemesterSummaryCard(
                profile: viewState.profile,
                hasSelectedScale: viewState.hasSelectedScale,
                semesterResult: viewState.semesterResult,
                onTapFlexNow: () => _handoffSemesterToStudio(viewState),
                onTapSelectScale: _openScalePicker,
              ),
            ),
            const SizedBox(height: AppConstants.spaceMd),
            InputModeAndRatioBar(
              selectedMode: viewState.defaultInputMode,
              defaultProcessWeight: viewState.defaultProcessWeight,
              semesterLabel: viewState.profile.semesterLabel,
              scoredCourseCount: viewState.scoredCourseCount,
              totalCourseCount: viewState.termCourses.length,
              showBulkApplyButton: viewState.hasCoursesNeedingBulkSync,
              hasEnteredTermScores: viewState.hasAnyEnteredTermScore,
              onModeChanged: controller.setDefaultInputMode,
              onRatioSelected: (double qt) {
                unawaited(controller.setDefaultProcessWeight(qt));
              },
              onApplyToAllCourses: () {
                unawaited(() async {
                  await controller.applyDefaultModeAndRatioToAllCourses();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context)
                    ..clearSnackBars()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Đã đồng bộ chế độ nhập cho toàn bộ môn kỳ này',
                        ),
                      ),
                    );
                }());
              },
            ),
            const SizedBox(height: 12),
            if (viewState.isLoadingTermCourses)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (viewState.termCourses.isEmpty)
              _EmptyTermCoursesCard(
                onAddFirstCourse: () => _openAddCourseSheet(viewState),
              )
            else ...[
              for (final TermCourse course in viewState.termCourses) ...[
                TermCourseCard(
                  key: ValueKey<String>('term_card_${course.id}'),
                  course: course,
                  scoreResult: viewState.resultForCourse(course.id),
                  activeScale: viewState.activeScale,
                  defaultProcessWeight: viewState.defaultProcessWeight,
                  onProcessScoreChanged: (double? val) {
                    unawaited(
                      controller.updateCourseComponentScores(
                        course,
                        processScore: val,
                        updateProcess: true,
                      ),
                    );
                  },
                  onFinalScoreChanged: (double? val) {
                    unawaited(
                      controller.updateCourseComponentScores(
                        course,
                        finalScore: val,
                        updateFinal: true,
                      ),
                    );
                  },
                  onDirectScoreChanged: (double? val) {
                    unawaited(controller.updateCourseDirectScore(course, val));
                  },
                  onSwitchModeAndWeight: (CourseInputMode mode, double? qt) {
                    unawaited(
                      controller.switchSingleCourseMode(
                        course,
                        targetMode: mode,
                        processWeight: qt,
                      ),
                    );
                  },
                  onEditDetails: () =>
                      _openEditCourseSheet(viewState, course),
                  onDelete: () => _deleteTermCourseWithUndo(course),
                  onAddToRetake: viewState.hasSelectedScale
                      ? (CourseScoreResult res) =>
                            _addTermCourseToRetake(viewState, res)
                      : null,
                  linkedUpcomingExam: upcomingExamByCourseId[course.id],
                  onTapExamShortcut: () {
                    unawaited(HapticFeedback.selectionClick());
                    final ExamSchedule? linked =
                        upcomingExamByCourseId[course.id];
                    if (linked != null) {
                      context.go(AppConstants.routeExams);
                    } else {
                      unawaited(
                        showAddEditExamSheet(context, initialCourse: course),
                      );
                    }
                  },
                ),
                const SizedBox(height: 12),
              ],
              OutlinedButton.icon(
                onPressed: () => _openAddCourseSheet(viewState),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusDefault,
                    ),
                  ),
                ),
                icon: const Icon(Icons.add_circle_outline_rounded, size: 19),
                label: const Text('Thêm môn học kỳ này'),
              ),
            ],
            const SizedBox(height: AppConstants.spaceLg),
            Divider(color: scheme.outlineVariant.withValues(alpha: 0.6)),
            const SizedBox(height: AppConstants.spaceMd),
            KeyedSubtree(
              key: _sectionRetakeKey,
              child: RetakeSectionHeader(
                activeScale: viewState.activeScale,
                accumulatedCredits: viewState.profile.accumulatedCredits,
                conditionalOrFailCount: viewState.conditionalOrFailRetakeCount,
                onTapAddRetake: () => _openAddRetakeSheet(viewState),
                onGoToProfileTab: () => context.go(AppConstants.routeHome),
              ),
            ),
            const SizedBox(height: 12),
            if (viewState.isLoadingRetakeCourses)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (viewState.retakeSummary.rankedCourses.isEmpty)
              _EmptyRetakeCard(
                onAddFirstRetake: () => _openAddRetakeSheet(viewState),
              )
            else ...[
              for (final RetakeRoiResult roi
                  in viewState.retakeSummary.rankedCourses) ...[
                RetakePriorityCard(
                  key: ValueKey<String>('retake_card_${roi.course.id}'),
                  result: roi,
                  currentCumulativeGpa: viewState.profile.currentGpa,
                  onQuickSwitchTarget: () {
                    unawaited(
                      controller.quickSwitchRetakeTarget(
                        roi.course,
                        viewState.activeScale,
                      ),
                    );
                  },
                  onTogglePlanned: () {
                    unawaited(
                      controller.toggleRetakePlanned(
                        roi.course.id,
                        !roi.course.isPlanned,
                      ),
                    );
                  },
                  onEdit: () => _openEditRetakeSheet(viewState, roi.course),
                  onDelete: () => _deleteRetakeCourseWithUndo(roi.course),
                ),
                const SizedBox(height: 12),
              ],
              RetakeCampaignSummaryBar(
                summary: viewState.retakeSummary,
                onTapFlexRetake: () => _handoffRetakeToStudio(viewState),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionJumpSwitcher extends StatelessWidget {
  const _SectionJumpSwitcher({
    required this.activeSection,
    required this.onSelectSection,
  });

  final String activeSection;
  final ValueChanged<String> onSelectSection;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: flex.subtleSurface,
        borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        border: Border.all(color: flex.cardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _JumpPill(
              icon: Icons.bolt_rounded,
              label: 'Tính nóng kỳ này',
              selected: activeSection == 'hot',
              scheme: scheme,
              onTap: () {
                HapticFeedback.selectionClick();
                onSelectSection('hot');
              },
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _JumpPill(
              icon: Icons.autorenew_rounded,
              label: 'Cải thiện (D/D+)',
              selected: activeSection == 'retake',
              scheme: scheme,
              onTap: () {
                HapticFeedback.selectionClick();
                onSelectSection('retake');
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _JumpPill extends StatelessWidget {
  const _JumpPill({
    required this.icon,
    required this.label,
    required this.selected,
    required this.scheme,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final ColorScheme scheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? scheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(AppConstants.radiusFull),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 5),
                Text(
                  label,
                  maxLines: 1,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: selected
                        ? scheme.onPrimary
                        : scheme.onSurfaceVariant,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    letterSpacing: 0.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyTermCoursesCard extends StatelessWidget {
  const _EmptyTermCoursesCard({required this.onAddFirstCourse});

  final VoidCallback onAddFirstCourse;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return FlexCard(
      padding: const EdgeInsets.all(AppConstants.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.calculate_outlined,
            size: 36,
            color: scheme.primary,
          ),
          const SizedBox(height: 8),
          Text(
            'Chưa có môn học nào trong kỳ này',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Thêm từng môn để tính nóng GPA kỳ này (hỗ trợ điểm thành phần kèm gợi ý điểm thi CK, hoặc nhập thẳng điểm tổng kết).',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: onAddFirstCourse,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Thêm môn đầu tiên'),
          ),
        ],
      ),
    );
  }
}

class _EmptyRetakeCard extends StatelessWidget {
  const _EmptyRetakeCard({required this.onAddFirstRetake});

  final VoidCallback onAddFirstRetake;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    return FlexCard(
      padding: const EdgeInsets.all(AppConstants.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.trending_up_rounded,
            size: 34,
            color: flex.gradeWarningColor,
          ),
          const SizedBox(height: 8),
          Text(
            'Chưa có môn điểm thấp cần tối ưu',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Liệt kê nhanh các môn điểm D, D+, C để hệ thống xếp hạng môn học cải thiện giúp kéo GPA tích lũy mạnh nhất.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: onAddFirstRetake,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Thêm môn điểm D / D+ đầu tiên'),
          ),
        ],
      ),
    );
  }
}
