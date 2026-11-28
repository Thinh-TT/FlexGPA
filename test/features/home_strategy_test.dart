import 'package:drift/native.dart';
import 'package:flexgpa/app.dart';
import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/theme_provider.dart';
import 'package:flexgpa/core/widgets/theme_toggle_pill.dart';
import 'package:flexgpa/data/database/app_database.dart';
import 'package:flexgpa/data/preferences/app_settings_repository.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_payload.dart';
import 'package:flexgpa/features/onboarding/presentation/quick_university_setup_sheet.dart';
import 'package:flexgpa/features/onboarding/presentation/school_setup_screen.dart';
import 'package:flexgpa/features/onboarding/presentation/splash_screen.dart';
import 'package:flexgpa/features/onboarding/presentation/welcome_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _runHarness(
  WidgetTester tester, {
  Map<String, Object>? initialPrefs,
  double scale = 1.0,
  required Future<void> Function(SharedPreferences prefs) body,
}) async {
  SharedPreferences.setMockInitialValues(initialPrefs ?? <String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final AppDatabase db = AppDatabase(NativeDatabase.memory());
  try {
    await tester.pumpWidget(_buildApp(prefs, db, scale: scale));
    await tester.pumpAndSettle();
    await body(prefs);
  } finally {
    // Unmount ProviderScope and settle FakeAsync timers before closing Drift SQLite.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(db.close);
  }
}

Widget _buildApp(SharedPreferences prefs, AppDatabase db, {double scale = 1.0}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      appDatabaseProvider.overrideWithValue(db),
      splashDurationProvider.overrideWithValue(Duration.zero),
    ],
    child: Builder(
      builder: (BuildContext context) {
        return MediaQuery(
          data: MediaQueryData.fromView(
            View.of(context),
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: const FlexGpaApp(),
        );
      },
    ),
  );
}

Finder _homeVerticalScrollable() {
  return find.descendant(
    of: find.byKey(const PageStorageKey<String>('home_strategy_scroll')),
    matching: find.byType(Scrollable),
  ).first;
}

void main() {
  group('T03 Onboarding & Home Quick Strategy Screen', () {
    testWidgets(
      'First launch opens Welcome -> SchoolSetup with no pre-selected school; button stays disabled until chosen',
      (WidgetTester tester) async {
        await _runHarness(
          tester,
          body: (SharedPreferences prefs) async {
            expect(find.byType(WelcomeScreen), findsOneWidget);
            await tester.tap(find.text('Bắt đầu'));
            await tester.pumpAndSettle();

            expect(find.byType(SchoolSetupScreen), findsOneWidget);
            expect(find.text('Chọn trường của bạn'), findsOneWidget);
            expect(find.byIcon(Icons.check_circle_rounded), findsNothing);

            // Tapping disabled primary button should keep SchoolSetupScreen open.
            await tester.tap(find.text('Tiếp tục'));
            await tester.pumpAndSettle();
            expect(find.byType(SchoolSetupScreen), findsOneWidget);

            // Tap preset #2 (standard_plus) and confirm.
            final Finder iuhFinder = find.textContaining('IUH / HUIT / VLU');
            await tester.ensureVisible(iuhFinder);
            await tester.tap(iuhFinder);
            await tester.pumpAndSettle();
            expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

            await tester.tap(find.text('Tiếp tục'));
            await tester.pumpAndSettle();

            expect(find.byType(SchoolSetupScreen), findsNothing);
            expect(
              prefs.getString(AppConstants.prefActiveScaleId),
              PresetGradingScales.standardPlusId,
            );
            expect(find.text('IUH / HUIT / VLU • QT/CK 40/60'), findsOneWidget);
            expect(find.text('3.72'), findsOneWidget);
          },
        );
      },
    );

    testWidgets(
      'Deferring onboarding keeps scale unselected and shows CTA to pick scale later',
      (WidgetTester tester) async {
        await _runHarness(
          tester,
          body: (SharedPreferences prefs) async {
            await tester.tap(find.text('Bắt đầu'));
            await tester.pumpAndSettle();

            await tester.tap(find.text('Để sau'));
            await tester.pumpAndSettle();

            expect(find.byType(SchoolSetupScreen), findsNothing);
            expect(prefs.getString(AppConstants.prefActiveScaleId), isNull);
            expect(find.text('Chọn trường / Thang điểm'), findsOneWidget);

            await tester.scrollUntilVisible(
              find.text('Chọn'),
              250,
              scrollable: _homeVerticalScrollable(),
            );
            await tester.tap(find.text('Chọn'));
            await tester.pumpAndSettle();

            expect(find.byType(QuickUniversitySetupSheet), findsOneWidget);

            // Choose Preset 3 (HCMUTE / VNU with A+)
            final Finder hcmuteFinder = find.textContaining(
              'HCMUTE / VNU / CTU',
            );
            await tester.ensureVisible(hcmuteFinder);
            await tester.tap(hcmuteFinder);
            await tester.pumpAndSettle();

            expect(
              prefs.getString(AppConstants.prefActiveScaleId),
              PresetGradingScales.aPlus37Id,
            );
            expect(find.textContaining('A+'), findsWidgets);
          },
        );
      },
    );

    testWidgets(
      'Quick metrics modal edits 4 core values (including comma decimal & freshman 0 TC) and stepper updates credits',
      (WidgetTester tester) async {
        await _runHarness(
          tester,
          initialPrefs: {
            AppConstants.prefHasCompletedQuickSetup: true,
            AppConstants.prefActiveScaleId: PresetGradingScales.hutechId,
            AppConstants.prefDefaultProcessWeight: 0.5,
            AppConstants.prefRoundComponentToHalf: true,
          },
          body: (SharedPreferences prefs) async {
            // Increment nextTermCredits from 18 -> 19 via stepper '+' button
            await tester.ensureVisible(find.byIcon(Icons.add_rounded));
            await tester.tap(find.byIcon(Icons.add_rounded));
            await tester.pumpAndSettle();
            expect(find.text('19 TC'), findsOneWidget);

            // Tap GPA card to open QuickMetricEditSheet
            await tester.ensureVisible(find.text('GPA hiện tại'));
            await tester.tap(find.text('GPA hiện tại'));
            await tester.pumpAndSettle();

            // Test validation error when accumulatedCredits > totalProgramCredits
            final Finder fields = find.byType(TextFormField);
            await tester.enterText(fields.at(0), '120');
            await tester.enterText(fields.at(1), '140');
            await tester.tap(find.text('Lưu & Tính chiến lược'));
            await tester.pumpAndSettle();
            expect(
              find.textContaining('không thể lớn hơn Tổng TC khóa'),
              findsOneWidget,
            );

            // Fix with valid values including comma decimal separator
            await tester.enterText(fields.at(1), '85');
            await tester.enterText(fields.at(2), '3,15');
            await tester.enterText(fields.at(3), '18');
            await tester.tap(find.text('Lưu & Tính chiến lược'));
            await tester.pumpAndSettle();

            expect(find.text('18 TC'), findsOneWidget);
            expect(find.text('3.15'), findsNWidgets(2));

            // Open sheet again and test freshman preset (0 TC)
            await tester.ensureVisible(find.text('TC đã tích lũy'));
            await tester.tap(find.text('TC đã tích lũy'));
            await tester.pumpAndSettle();
            await tester.tap(find.text('Năm nhất (0 TC)'));
            await tester.pumpAndSettle();
            await tester.tap(find.text('Lưu & Tính chiến lược'));
            await tester.pumpAndSettle();

            expect(find.text('0 TC'), findsOneWidget);
            expect(find.text('0.00'), findsNWidgets(2));
            // With 0 accumulated credits and target 3.25, required term GPA == 3.25
            expect(find.text('3.25'), findsWidgets);
          },
        );
      },
    );

    testWidgets(
      'Quick target chip 3.60 shows impossible warning safely without NaN and Flex ngay hands off TargetStrategyPayload',
      (WidgetTester tester) async {
        await _runHarness(
          tester,
          initialPrefs: {
            AppConstants.prefHasCompletedQuickSetup: true,
            AppConstants.prefActiveScaleId: PresetGradingScales.hutechId,
            AppConstants.prefDefaultProcessWeight: 0.5,
            AppConstants.prefRoundComponentToHalf: true,
          },
          body: (SharedPreferences prefs) async {
            // Scroll to Quick Target chip "Xuất sắc (3.60)" and tap it
            await tester.scrollUntilVisible(
              find.text('Xuất sắc (3.60)'),
              250,
              scrollable: _homeVerticalScrollable(),
            );
            await tester.tap(find.text('Xuất sắc (3.60)'));
            await tester.pumpAndSettle();

            expect(
              find.textContaining('Mục tiêu vượt 4.00 trong 1 kỳ'),
              findsOneWidget,
            );
            expect(find.textContaining('NaN'), findsNothing);
            expect(find.textContaining('Infinity'), findsNothing);

            // Switch back to Giỏi (3.25) and tap "Flex ngay"
            final Finder gioiChip =
                find.text('✓ Giỏi (3.25)').evaluate().isNotEmpty
                ? find.text('✓ Giỏi (3.25)')
                : find.text('Giỏi (3.25)');
            await tester.ensureVisible(gioiChip);
            await tester.tap(gioiChip);
            await tester.pumpAndSettle();

            await tester.scrollUntilVisible(
              find.text('Flex ngay'),
              250,
              scrollable: _homeVerticalScrollable(),
            );
            await tester.tap(find.text('Flex ngay'));
            await tester.pumpAndSettle();

            // Verify navigation to Tab 3 and populated studioPayloadProvider
            expect(find.text('Flex Studio'), findsOneWidget);
            final ProviderContainer container = ProviderScope.containerOf(
              tester.element(find.byType(FlexGpaApp)),
            );
            final StudioPayload? payload = container.read(studioPayloadProvider);
            expect(payload, isA<TargetStrategyPayload>());
            final TargetStrategyPayload targetPayload =
                payload! as TargetStrategyPayload;
            expect(targetPayload.targetGpa, 3.25);
            expect(targetPayload.requiredTermGpa, 3.72);
            expect(targetPayload.feasibility, StrategyFeasibility.challenging);
            expect(targetPayload.recommendedPlans.length, 2);

            // Verify quick settings provider state stays intact
            expect(
              container.read(activeGradingScaleProvider)?.id,
              PresetGradingScales.hutechId,
            );
          },
        );
      },
    );

    testWidgets(
      'Onboarding & Home screen render cleanly with zero overflow on 360dp width and 1.3x text scale in Light & Dark',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await _runHarness(
          tester,
          scale: 1.3,
          body: (SharedPreferences prefs) async {
            expect(tester.takeException(), isNull);

            await tester.ensureVisible(find.text('Bắt đầu'));
            await tester.tap(find.text('Bắt đầu'));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);

            await tester.ensureVisible(find.text('Để sau'));
            await tester.tap(find.text('Để sau'));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);

            // Toggle Dark Mode and scroll through full Home screen
            await tester.tap(find.byType(ThemeTogglePill));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);

            await tester.scrollUntilVisible(
              find.text('Flex ngay'),
              250,
              scrollable: _homeVerticalScrollable(),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          },
        );
      },
    );
  });
}
