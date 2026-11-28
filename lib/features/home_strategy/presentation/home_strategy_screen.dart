import 'dart:async';

import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/data/preferences/app_settings_repository.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_payload.dart';
import 'package:flexgpa/features/home_strategy/domain/studio_handoff_mapper.dart';
import 'package:flexgpa/features/home_strategy/presentation/home_strategy_controller.dart';
import 'package:flexgpa/features/home_strategy/presentation/widgets/gpa_gauge_hero_card.dart';
import 'package:flexgpa/features/home_strategy/presentation/widgets/home_header_section.dart';
import 'package:flexgpa/features/home_strategy/presentation/widgets/quick_metric_edit_sheet.dart';
import 'package:flexgpa/features/home_strategy/presentation/widgets/studio_cta_banner.dart';
import 'package:flexgpa/features/home_strategy/presentation/widgets/target_simulator_card.dart';
import 'package:flexgpa/features/onboarding/presentation/quick_university_setup_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Tab 1: Fast-Track 4 core metrics & next-semester GPA strategy planner.
class HomeStrategyScreen extends ConsumerWidget {
  const HomeStrategyScreen({super.key});

  void _openScalePicker(BuildContext context) {
    unawaited(showQuickUniversitySetupSheet(context, isOnboarding: false));
  }

  void _handoffToStudio(
    BuildContext context,
    WidgetRef ref,
    HomeStrategyViewState viewState,
  ) {
    final TargetStrategyPayload payload =
        HomeStudioHandoffMapper.toTargetStrategyPayload(
          profile: viewState.profile,
          strategyResult: viewState.strategyResult,
          activeScale: viewState.activeScale,
        );
    ref.read(studioPayloadProvider.notifier).setPayload(payload);
    context.go(AppConstants.routeStudio);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final HomeStrategyViewState viewState = ref.watch(homeStrategyStateProvider);

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('home_strategy_scroll'),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spaceMd,
          AppConstants.spaceSm,
          AppConstants.spaceMd,
          AppConstants.spaceLg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HomeHeaderSection(
              viewState: viewState,
              onTapScalePicker: () => _openScalePicker(context),
            ),
            const SizedBox(height: AppConstants.spaceMd),
            GpaGaugeHeroCard(
              viewState: viewState,
              onEditMetric: (QuickMetricField field) {
                unawaited(
                  showQuickMetricEditSheet(context, initialField: field),
                );
              },
              onChangeNextTermCredits: (int credits) {
                unawaited(
                  ref
                      .read(quickProfileProvider.notifier)
                      .setNextTermCredits(credits),
                );
              },
            ),
            const SizedBox(height: AppConstants.spaceMd),
            TargetSimulatorCard(
              viewState: viewState,
              onTargetGpaChanged: (double newTarget) {
                unawaited(
                  ref
                      .read(quickProfileProvider.notifier)
                      .setTargetGpa(newTarget),
                );
              },
              onOpenScalePicker: () => _openScalePicker(context),
              onGoToRetakeTab: () =>
                  context.go('${AppConstants.routeCalcRetake}?section=retake'),
            ),
            const SizedBox(height: AppConstants.spaceMd),
            StudioCtaBanner(
              onTapFlexNow: () => _handoffToStudio(context, ref, viewState),
            ),
          ],
        ),
      ),
    );
  }
}
