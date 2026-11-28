import 'dart:async';

import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/router/app_router.dart';
import 'package:flexgpa/core/theme/app_typography.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/data/preferences/app_settings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Duration of the brief brand splash screen on app launch.
/// Can be overridden in tests to avoid waiting on real timers.
final splashDurationProvider = Provider<Duration>(
  (Ref ref) => const Duration(milliseconds: 800),
);

/// Brief brand splash shown on launch before routing to Welcome (first launch)
/// or Home (returning user), while preserving external widget deep-links.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _scaleAnim = Tween<double>(begin: 0.90, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: Curves.easeOutBack,
      ),
    );
    unawaited(_animController.forward());

    final Duration delay = ref.read(splashDurationProvider);
    _navTimer = Timer(delay, _navigateNext);
  }

  void _navigateNext() {
    if (!mounted) return;
    final GoRouter router = ref.read(appRouterProvider);
    final String currentPath =
        router.routerDelegate.currentConfiguration.uri.path;
    // Respect external deep-links (e.g., Home Screen Widget tap -> /exams).
    if (currentPath != AppConstants.routeSplash) return;

    final GradingSettings settings = ref.read(gradingSettingsProvider);
    final bool needsOnboarding =
        !settings.hasCompletedQuickSetup && settings.activeScaleId == null;

    context.go(
      needsOnboarding ? AppConstants.routeWelcome : AppConstants.routeHome,
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(gradient: flex.heroGradient),
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: ScaleTransition(
                scale: _scaleAnim,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        gradient: flex.ctaGradient,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: flex.neonGlowColor,
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.school_rounded,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      AppConstants.appName,
                      style: AppTypography.headlineLgMobile.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Trợ lý GPA cho sinh viên',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
