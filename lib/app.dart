import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/router/app_router.dart';
import 'package:flexgpa/core/theme/app_theme.dart';
import 'package:flexgpa/core/theme/theme_provider.dart';
import 'package:flexgpa/features/home_widget/presentation/home_widget_sync_observer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Root widget wiring Riverpod [themeModeProvider], [HomeWidgetSyncObserver], and [GoRouter].
class FlexGpaApp extends ConsumerWidget {
  const FlexGpaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeMode themeMode = ref.watch(themeModeProvider);
    final GoRouter router = ref.watch(appRouterProvider);

    return HomeWidgetSyncObserver(
      child: MaterialApp.router(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        routerConfig: router,
      ),
    );
  }
}
