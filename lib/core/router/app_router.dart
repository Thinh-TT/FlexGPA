import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/features/exam_schedule/presentation/exam_schedule_screen.dart';
import 'package:flexgpa/features/flex_studio/presentation/flex_studio_screen.dart';
import 'package:flexgpa/features/home_strategy/presentation/home_strategy_screen.dart';
import 'package:flexgpa/features/hot_calc_retake/presentation/hot_calc_retake_screen.dart';
import 'package:flexgpa/features/onboarding/presentation/school_setup_screen.dart';
import 'package:flexgpa/features/onboarding/presentation/splash_screen.dart';
import 'package:flexgpa/features/onboarding/presentation/welcome_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'rootNavigator',
);

/// Application router with onboarding routes (Splash -> Welcome -> School Setup)
/// and 4-tab [StatefulShellRoute.indexedStack].
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppConstants.routeSplash,
    routes: [
      GoRoute(
        path: AppConstants.routeSplash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppConstants.routeWelcome,
        name: 'welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppConstants.routeSchoolSetup,
        name: 'school-setup',
        builder: (context, state) => const SchoolSetupScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return FlexShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.routeHome,
                name: 'home',
                builder: (context, state) => const HomeStrategyScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.routeCalcRetake,
                name: 'calc-retake',
                builder: (context, state) => HotCalcRetakeScreen(
                  section: state.uri.queryParameters['section'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.routeStudio,
                name: 'studio',
                builder: (context, state) => const FlexStudioScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppConstants.routeExams,
                name: 'exams',
                builder: (context, state) => ExamScheduleScreen(
                  section: state.uri.queryParameters['section'],
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

class _NavTabSpec {
  const _NavTabSpec({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.showHotBadge = false,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool showHotBadge;
}

const List<_NavTabSpec> _navTabs = <_NavTabSpec>[
  _NavTabSpec(
    label: 'Tổng quan',
    icon: Icons.calculate_outlined,
    activeIcon: Icons.calculate_rounded,
  ),
  _NavTabSpec(
    label: 'Học phần',
    icon: Icons.trending_up_rounded,
    activeIcon: Icons.trending_up_rounded,
  ),
  _NavTabSpec(
    label: 'Studio',
    icon: Icons.auto_awesome_outlined,
    activeIcon: Icons.auto_awesome_rounded,
    showHotBadge: true,
  ),
  _NavTabSpec(
    label: 'Lịch thi',
    icon: Icons.calendar_month_outlined,
    activeIcon: Icons.calendar_month_rounded,
  ),
];

/// Persistent 4-tab shell keeping branch state and edge-to-edge SafeArea padding.
class FlexShellScaffold extends StatelessWidget {
  const FlexShellScaffold({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onSelectBranch(int index) {
    HapticFeedback.selectionClick();
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: isDark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: _FlexBottomNavBar(
          currentIndex: navigationShell.currentIndex,
          onSelect: _onSelectBranch,
        ),
      ),
    );
  }
}

class _FlexBottomNavBar extends StatelessWidget {
  const _FlexBottomNavBar({required this.currentIndex, required this.onSelect});

  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final FlexThemeExtension flex = context.flexTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: flex.navBarBackground,
        border: Border(top: BorderSide(color: flex.cardBorder, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List<Widget>.generate(_navTabs.length, (int index) {
              final _NavTabSpec tab = _navTabs[index];
              final bool selected = index == currentIndex;
              final Color foreground = selected
                  ? scheme.primary
                  : scheme.onSurfaceVariant;

              return Expanded(
                child: Semantics(
                  button: true,
                  selected: selected,
                  label: tab.showHotBadge ? '${tab.label} HOT' : tab.label,
                  child: InkWell(
                    onTap: () => onSelect(index),
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (selected)
                          Positioned(
                            top: 0,
                            child: Container(
                              width: 24,
                              height: 2,
                              decoration: BoxDecoration(
                                color: scheme.primary,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 6,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Icon(
                                    selected ? tab.activeIcon : tab.icon,
                                    size: 22,
                                    color: foreground,
                                  ),
                                  if (tab.showHotBadge)
                                    Positioned(
                                      top: -5,
                                      right: -20,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 5,
                                          vertical: 1.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: flex.actionColor,
                                          borderRadius: BorderRadius.circular(
                                            AppConstants.radiusFull,
                                          ),
                                        ),
                                        child: Text(
                                          'HOT',
                                          style: TextStyle(
                                            fontFamily: AppConstants.fontFamily,
                                            fontSize: 8,
                                            fontWeight: FontWeight.w800,
                                            color: flex.onActionColor,
                                            letterSpacing: 0.4,
                                            height: 1.0,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    tab.label,
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontFamily: AppConstants.fontFamily,
                                      fontSize: 11,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: foreground,
                                      height: 1.1,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
