import 'dart:async';

import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/router/app_router.dart';
import 'package:flexgpa/core/theme/theme_provider.dart';
import 'package:flexgpa/data/preferences/app_settings_repository.dart';
import 'package:flexgpa/data/repositories/exam_schedule_repository.dart';
import 'package:flexgpa/data/repositories/term_course_repository.dart';
import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/term_course.dart';
import 'package:flexgpa/features/home_widget/data/home_widget_sync_service.dart';
import 'package:flexgpa/features/home_widget/domain/home_widget_snapshot.dart';
import 'package:flexgpa/features/home_widget/domain/home_widget_snapshot_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Root observer wrapping [FlexGpaApp] to:
/// 1. Keep Android Home Screen Widget synced whenever exams, Tab 2 courses,
///    active grading scale, or theme mode changes (debounced 250ms).
/// 2. Refresh widget on app foreground resume.
/// 3. Route widget tap deep-links (`flexgpa://exams`) straight to Tab 4.
class HomeWidgetSyncObserver extends ConsumerStatefulWidget {
  const HomeWidgetSyncObserver({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  ConsumerState<HomeWidgetSyncObserver> createState() =>
      _HomeWidgetSyncObserverState();
}

class _HomeWidgetSyncObserverState extends ConsumerState<HomeWidgetSyncObserver>
    with WidgetsBindingObserver {
  Timer? _debounceTimer;
  StreamSubscription<Uri?>? _clickSub;
  HomeWidgetSnapshot? _lastSyncedSnapshot;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initWidgetLaunchListener();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scheduleSync(immediate: true);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounceTimer?.cancel();
    unawaited(_clickSub?.cancel());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _scheduleSync(immediate: true, force: true);
    }
  }

  void _initWidgetLaunchListener() {
    final HomeWidgetSyncService syncService = ref.read(
      homeWidgetSyncServiceProvider,
    );

    unawaited(() async {
      final Uri? initialUri = await syncService.getInitialLaunchUri();
      if (mounted && initialUri != null) {
        _handleWidgetUri(initialUri);
      }
    }());

    _clickSub = syncService.widgetClickedStream.listen(
      (Uri? uri) {
        if (mounted && uri != null) {
          _handleWidgetUri(uri);
        }
      },
      onError: (_) {
        // Ignore platform event-channel errors on unsupported environments.
      },
    );
  }

  void _handleWidgetUri(Uri uri) {
    final String raw = uri.toString().toLowerCase();
    if (raw.contains('exams') ||
        uri.host.toLowerCase() == 'exams' ||
        uri.path.toLowerCase().contains('exams')) {
      ref.read(appRouterProvider).go(AppConstants.routeExams);
    }
  }

  void _scheduleSync({bool immediate = false, bool force = false}) {
    _debounceTimer?.cancel();
    if (immediate) {
      unawaited(_performSync(force: force));
      return;
    }
    _debounceTimer = Timer(const Duration(milliseconds: 250), () {
      if (mounted) {
        unawaited(_performSync(force: force));
      }
    });
  }

  Future<void> _performSync({bool force = false}) async {
    final List<ExamSchedule> exams =
        ref.read(examSchedulesStreamProvider).value ?? const <ExamSchedule>[];
    final List<TermCourse> courses =
        ref.read(termCoursesStreamProvider).value ?? const <TermCourse>[];
    final GradingScale? activeScale = ref.read(activeGradingScaleProvider);
    final ThemeMode themeMode = ref.read(themeModeProvider);

    final HomeWidgetSnapshot snapshot = HomeWidgetSnapshotBuilder.build(
      exams: exams,
      courses: courses,
      activeScale: activeScale,
      themeModeKey: _themeModeToKey(themeMode),
    );

    if (!force && snapshot == _lastSyncedSnapshot) {
      return;
    }
    _lastSyncedSnapshot = snapshot;

    await ref.read(homeWidgetSyncServiceProvider).syncSnapshot(snapshot);
  }

  static String _themeModeToKey(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
      ThemeMode.light => 'light',
    };
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<List<ExamSchedule>>>(examSchedulesStreamProvider, (
      _,
      _,
    ) {
      _scheduleSync();
    });
    ref.listen<AsyncValue<List<TermCourse>>>(termCoursesStreamProvider, (_, _) {
      _scheduleSync();
    });
    ref.listen<GradingScale?>(activeGradingScaleProvider, (_, _) {
      _scheduleSync();
    });
    ref.listen<ThemeMode>(themeModeProvider, (_, _) {
      _scheduleSync();
    });

    return widget.child;
  }
}
