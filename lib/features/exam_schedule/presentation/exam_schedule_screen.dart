import 'dart:async';

import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/core/widgets/compact_screen_header.dart';
import 'package:flexgpa/core/widgets/screen_help_sheet.dart';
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
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Tab 4 screen split into two focused sub-tabs:
/// - `Lịch thi`: In-app live countdown hero, target final score & exam timeline.
/// - `Cài đặt`: 5+1 grading scales, 0.5 rounding, theme mode, component weight & Home Widget pin.
class ExamScheduleScreen extends ConsumerStatefulWidget {
  const ExamScheduleScreen({super.key, this.section});

  final String? section;

  @override
  ConsumerState<ExamScheduleScreen> createState() => _ExamScheduleScreenState();
}

class _ExamScheduleScreenState extends ConsumerState<ExamScheduleScreen> {
  final ScrollController _scrollController = ScrollController();

  GoRouteInformationProvider? _routeInfoProvider;
  String? _lastRoutePath;
  String? _lastQuerySection;
  String _activeTab = 'exams';

  @override
  void initState() {
    super.initState();
    if (widget.section == 'scale' || widget.section == 'settings') {
      _activeTab = 'settings';
    }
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
  void didUpdateWidget(covariant ExamScheduleScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.section != null && widget.section != oldWidget.section) {
      _switchTab(widget.section!);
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
        path == AppConstants.routeExams &&
        (_lastRoutePath != AppConstants.routeExams ||
            section != _lastQuerySection);

    _lastRoutePath = path;
    _lastQuerySection = section;

    if (arrivedAtTab && section != null) {
      _switchTab(section);
    }
  }

  void _switchTab(String tab) {
    final String normalized =
        (tab == 'scale' || tab == 'settings') ? 'settings' : 'exams';
    if (_activeTab != normalized && mounted) {
      setState(() => _activeTab = normalized);
    }
    if (_scrollController.hasClients) {
      unawaited(
        _scrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<ExamSchedule>> examsAsync =
        ref.watch(examSchedulesStreamProvider);
    final List<ExamSchedule> exams =
        examsAsync.value ?? const <ExamSchedule>[];
    final bool isSettingsTab = _activeTab == 'settings';

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        controller: _scrollController,
        key: const PageStorageKey<String>('exam_schedule_scroll'),
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spaceMd,
          AppConstants.spaceSm,
          AppConstants.spaceMd,
          AppConstants.spaceLg + 48,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CompactScreenHeader(
              title: isSettingsTab ? 'Cài đặt' : 'Lịch thi',
              helpTopic: isSettingsTab
                  ? HelpTopic.settings
                  : HelpTopic.examSchedule,
              trailingAction: isSettingsTab
                  ? null
                  : FilledButton.icon(
                      onPressed: () {
                        unawaited(HapticFeedback.selectionClick());
                        unawaited(showAddEditExamSheet(context));
                      },
                      icon: const Icon(Icons.add_rounded, size: 17),
                      label: const Text('Thêm'),
                      style: FilledButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 10),
            _ExamSettingsTabSwitcher(
              activeTab: _activeTab,
              onSelectTab: _switchTab,
            ),
            const SizedBox(height: AppConstants.spaceMd),
            if (!isSettingsTab) ...[
              ExamCountdownHeroCard(
                exams: exams,
                onAddExam: () => showAddEditExamSheet(context),
              ),
              const SizedBox(height: AppConstants.spaceMd),
              ExamTimelineList(exams: exams),
            ] else ...[
              const GradingScaleSection(),
              const SizedBox(height: AppConstants.spaceMd),
              const ThemeAndWeightCard(),
              const SizedBox(height: AppConstants.spaceMd),
              const PinWidgetBannerCard(),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExamSettingsTabSwitcher extends StatelessWidget {
  const _ExamSettingsTabSwitcher({
    required this.activeTab,
    required this.onSelectTab,
  });

  final String activeTab;
  final ValueChanged<String> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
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
            child: _ExamSubTabPill(
              icon: Icons.event_note_rounded,
              label: 'Lịch thi',
              selected: activeTab == 'exams',
              scheme: scheme,
              onTap: () {
                HapticFeedback.selectionClick();
                onSelectTab('exams');
              },
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _ExamSubTabPill(
              icon: Icons.tune_rounded,
              label: 'Cài đặt',
              selected: activeTab == 'settings',
              scheme: scheme,
              onTap: () {
                HapticFeedback.selectionClick();
                onSelectTab('settings');
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ExamSubTabPill extends StatelessWidget {
  const _ExamSubTabPill({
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
