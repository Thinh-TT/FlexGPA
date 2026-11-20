import 'package:drift/native.dart';
import 'package:flexgpa/app.dart';
import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/theme_provider.dart';
import 'package:flexgpa/core/widgets/flex_card.dart';
import 'package:flexgpa/core/widgets/grade_badge.dart';
import 'package:flexgpa/core/widgets/primary_gradient_button.dart';
import 'package:flexgpa/core/widgets/theme_toggle_pill.dart';
import 'package:flexgpa/data/database/app_database.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _initPrefs([Map<String, Object>? initial]) async {
  SharedPreferences.setMockInitialValues(initial ?? <String, Object>{});
  return SharedPreferences.getInstance();
}

Widget _buildTestApp(
  SharedPreferences prefs,
  AppDatabase db, {
  double textScale = 1.0,
}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      appDatabaseProvider.overrideWithValue(db),
    ],
    child: Builder(
      builder: (BuildContext context) {
        return MediaQuery(
          data: MediaQueryData.fromView(
            View.of(context),
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: const FlexGpaApp(),
        );
      },
    ),
  );
}

void main() {
  Future<void> runWithDb(
    WidgetTester tester,
    Future<void> Function(AppDatabase db) body,
  ) async {
    final AppDatabase db = AppDatabase(NativeDatabase.memory());
    try {
      await body(db);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    }
  }

  testWidgets(
    'App starts in Light Mode by default with unselected university state',
    (WidgetTester tester) async {
      final SharedPreferences prefs = await _initPrefs();
      await runWithDb(tester, (AppDatabase db) async {
        await tester.pumpWidget(_buildTestApp(prefs, db));
        await tester.pumpAndSettle();

        // Dismiss first-launch onboarding with "Để sau" to inspect blank state.
        await tester.tap(find.text('Để sau'));
        await tester.pumpAndSettle();

        final BuildContext scaffoldContext = tester.element(
          find.byType(Scaffold),
        );
        expect(Theme.of(scaffoldContext).brightness, Brightness.light);
        expect(find.text('Chọn trường / Thang điểm của bạn'), findsOneWidget);
        expect(find.textContaining('HUTECH'), findsNothing);
      });
    },
  );

  testWidgets(
    'ThemeTogglePill switches Light <-> Dark immediately and persists across restart',
    (WidgetTester tester) async {
      final SharedPreferences prefs = await _initPrefs({
        AppConstants.prefHasCompletedQuickSetup: true,
      });
      await runWithDb(tester, (AppDatabase db) async {
        await tester.pumpWidget(_buildTestApp(prefs, db));
        await tester.pumpAndSettle();

        expect(find.byType(ThemeTogglePill), findsOneWidget);
        expect(find.text('Sáng'), findsOneWidget);

        await tester.tap(find.byType(ThemeTogglePill));
        await tester.pumpAndSettle();

        BuildContext scaffoldContext = tester.element(find.byType(Scaffold));
        expect(Theme.of(scaffoldContext).brightness, Brightness.dark);
        expect(prefs.getString(AppConstants.prefThemeMode), 'dark');
        expect(find.text('Tối'), findsOneWidget);

        // Simulate cold restart with persisted SharedPreferences
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(_buildTestApp(prefs, db));
        await tester.pumpAndSettle();

        scaffoldContext = tester.element(find.byType(Scaffold));
        expect(Theme.of(scaffoldContext).brightness, Brightness.dark);
      });
    },
  );

  testWidgets('ThemeModeNotifier supports light, dark and system modes', (
    WidgetTester tester,
  ) async {
    final SharedPreferences prefs = await _initPrefs({
      AppConstants.prefThemeMode: 'system',
      AppConstants.prefHasCompletedQuickSetup: true,
    });
    await runWithDb(tester, (AppDatabase db) async {
      await tester.pumpWidget(_buildTestApp(prefs, db));
      await tester.pumpAndSettle();

      final ProviderContainer container = ProviderScope.containerOf(
        tester.element(find.byType(FlexGpaApp)),
      );
      expect(container.read(themeModeProvider), ThemeMode.system);

      await container
          .read(themeModeProvider.notifier)
          .setThemeMode(ThemeMode.dark);
      await tester.pumpAndSettle();
      expect(container.read(themeModeProvider), ThemeMode.dark);
      expect(prefs.getString(AppConstants.prefThemeMode), 'dark');

      await container
          .read(themeModeProvider.notifier)
          .setThemeMode(ThemeMode.light);
      await tester.pumpAndSettle();
      expect(container.read(themeModeProvider), ThemeMode.light);
      expect(prefs.getString(AppConstants.prefThemeMode), 'light');
    });
  });

  testWidgets(
    '4-tab GoRouter navigation works, shows HOT badge, and preserves scroll state',
    (WidgetTester tester) async {
      final SharedPreferences prefs = await _initPrefs({
        AppConstants.prefHasCompletedQuickSetup: true,
      });
      await runWithDb(tester, (AppDatabase db) async {
        await tester.pumpWidget(_buildTestApp(prefs, db));
        await tester.pumpAndSettle();

        // Verify all 4 tabs and HOT badge exist
        expect(find.text('Tính GPA'), findsOneWidget);
        expect(find.text('Cải thiện'), findsOneWidget);
        expect(find.text('Flex Studio'), findsOneWidget);
        expect(find.text('HOT'), findsOneWidget);
        expect(find.text('Lịch thi'), findsOneWidget);

        // Scroll Tab 1 slightly
        final Finder homeScroll = find.byKey(
          const PageStorageKey<String>('home_strategy_scroll'),
        );
        await tester.drag(homeScroll, const Offset(0, -150));
        await tester.pumpAndSettle();
        final ScrollableState homeScrollable = tester.state<ScrollableState>(
          find.descendant(of: homeScroll, matching: find.byType(Scrollable)).first,
        );
        final double savedOffset = homeScrollable.position.pixels;

        // Switch to Tab 2
        await tester.tap(find.text('Cải thiện'));
        await tester.pumpAndSettle();
        expect(find.text('Tính Điểm & Tối Ưu Học Phần'), findsOneWidget);

        // Switch to Tab 3 (Flex Studio)
        await tester.tap(find.text('Flex Studio'));
        await tester.pumpAndSettle();
        expect(find.text('Xưởng Chế Thẻ Điểm & Meme Viral'), findsOneWidget);

        // Switch to Tab 4 (Lịch thi)
        await tester.tap(find.text('Lịch thi'));
        await tester.pumpAndSettle();
        expect(find.text('Lịch Thi & Thang Điểm'), findsOneWidget);

        // Return to Tab 1 and verify scroll position preserved
        await tester.tap(find.text('Tính GPA'));
        await tester.pumpAndSettle();
        final ScrollableState restoredScrollable = tester.state<ScrollableState>(
          find.descendant(
            of: find.byKey(const PageStorageKey<String>('home_strategy_scroll')),
            matching: find.byType(Scrollable),
          ).first,
        );
        expect(restoredScrollable.position.pixels, savedOffset);
      });
    },
  );

  testWidgets(
    'No layout overflow on 360dp narrow screen with 1.3x text scaling in Light & Dark',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final SharedPreferences prefs = await _initPrefs({
        AppConstants.prefHasCompletedQuickSetup: true,
      });
      await runWithDb(tester, (AppDatabase db) async {
        await tester.pumpWidget(_buildTestApp(prefs, db, textScale: 1.3));
        await tester.pumpAndSettle();

        // Switch across all tabs in Light Mode
        for (final String tabLabel in const [
          'Cải thiện',
          'Flex Studio',
          'Lịch thi',
          'Tính GPA',
        ]) {
          await tester.tap(find.text(tabLabel));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }

        // Switch to Dark Mode and check all tabs again
        await tester.tap(find.byType(ThemeTogglePill).first);
        await tester.pumpAndSettle();

        for (final String tabLabel in const [
          'Cải thiện',
          'Flex Studio',
          'Lịch thi',
          'Tính GPA',
        ]) {
          await tester.tap(find.text(tabLabel));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      });
    },
  );

  testWidgets('Shared UI primitives render and handle interactions properly', (
    WidgetTester tester,
  ) async {
    bool tapped = false;
    final SharedPreferences prefs = await _initPrefs();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: ThemeData.light(),
          home: Scaffold(
            body: Column(
              children: [
                const FlexCard(
                  child: Row(
                    children: [
                      GradeBadge(label: 'A', tone: GradeBadgeTone.safe),
                      SizedBox(width: 8),
                      GradeBadge(label: 'D+ ⚠️', tone: GradeBadgeTone.warning),
                      SizedBox(width: 8),
                      GradeBadge(label: 'F ❌', tone: GradeBadgeTone.danger),
                    ],
                  ),
                ),
                PrimaryGradientButton(
                  label: 'Xác nhận',
                  onPressed: () => tapped = true,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Xác nhận'));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
    expect(find.text('A'), findsOneWidget);
    expect(find.text('D+ ⚠️'), findsOneWidget);
    expect(find.text('F ❌'), findsOneWidget);
  });
}
