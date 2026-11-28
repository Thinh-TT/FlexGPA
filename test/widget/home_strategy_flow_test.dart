import 'package:drift/native.dart';
import 'package:flexgpa/app.dart';
import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/theme_provider.dart';
import 'package:flexgpa/core/widgets/theme_toggle_pill.dart';
import 'package:flexgpa/data/database/app_database.dart';
import 'package:flexgpa/data/preferences/app_settings_repository.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/features/exam_schedule/data/notification_service.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_payload.dart';
import 'package:flexgpa/features/home_strategy/presentation/widgets/quick_metric_edit_sheet.dart';
import 'package:flexgpa/features/onboarding/presentation/school_setup_screen.dart';
import 'package:flexgpa/features/onboarding/presentation/splash_screen.dart';
import 'package:flexgpa/features/onboarding/presentation/welcome_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoopNotificationService extends NotificationService {
  @override
  Future<void> initialize() async {}
}

Future<void> _runHomeRegressionHarness(
  WidgetTester tester, {
  Map<String, Object>? initialPrefs,
  double textScale = 1.0,
  Size viewport = const Size(412, 915),
  required Future<void> Function(SharedPreferences prefs, AppDatabase db) body,
}) async {
  tester.view.physicalSize = viewport;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  SharedPreferences.setMockInitialValues(initialPrefs ?? <String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final AppDatabase db = AppDatabase(NativeDatabase.memory());
  final _NoopNotificationService notif = _NoopNotificationService();

  try {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          notificationServiceProvider.overrideWithValue(notif),
          splashDurationProvider.overrideWithValue(Duration.zero),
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
      ),
    );
    await tester.pumpAndSettle();
    await body(prefs, db);
  } finally {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(db.close);
  }
}

Finder _homeVerticalScrollable() {
  return find.descendant(
    of: find.byKey(const PageStorageKey<String>('home_strategy_scroll')),
    matching: find.byType(Scrollable),
  ).first;
}

void main() {
  group('T07.1 & T07.2 — Home Strategy Regression Flow & Responsive Matrix', () {
    testWidgets(
      'E2E Flow: First launch no preselected school -> pick preset -> edit 4 metrics -> drag target slider -> verify requiredTermGpa & 2 plans -> Flex ngay handoff',
      (WidgetTester tester) async {
        await _runHomeRegressionHarness(
          tester,
          body: (SharedPreferences prefs, AppDatabase db) async {
            // 1. Verify first launch shows Welcome -> Full-screen SchoolSetup with NO pre-selected school
            expect(find.byType(WelcomeScreen), findsOneWidget);
            await tester.tap(find.text('Bắt đầu'));
            await tester.pumpAndSettle();

            expect(find.byType(SchoolSetupScreen), findsOneWidget);
            expect(prefs.getString(AppConstants.prefActiveScaleId), isNull);
            expect(find.byIcon(Icons.check_circle_rounded), findsNothing);

            // 2. Select Preset 2 (standard_plus: IUH / HUIT / VLU / HUST / NEU / PTIT)
            final Finder presetFinder = find.textContaining('IUH / HUIT / VLU');
            await tester.ensureVisible(presetFinder);
            await tester.tap(presetFinder);
            await tester.pumpAndSettle();
            expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

            await tester.tap(find.text('Tiếp tục'));
            await tester.pumpAndSettle();

            expect(find.byType(SchoolSetupScreen), findsNothing);
            expect(
              prefs.getString(AppConstants.prefActiveScaleId),
              PresetGradingScales.standardPlusId,
            );

            // Sample badge is visible before user edits metrics
            expect(
              find.text('Số mẫu • Chạm để nhập số của bạn'),
              findsOneWidget,
            );

            // 3. Edit 4 foundational metrics via QuickMetricEditSheet
            await tester.ensureVisible(find.text('GPA hiện tại'));
            await tester.tap(find.text('GPA hiện tại'));
            await tester.pumpAndSettle();
            expect(find.byType(QuickMetricEditSheet), findsOneWidget);

            final Finder metricFields = find.descendant(
              of: find.byType(QuickMetricEditSheet),
              matching: find.byType(TextFormField),
            );
            await tester.enterText(metricFields.at(0), '135'); // Total program
            await tester.enterText(metricFields.at(1), '85'); // Accumulated
            await tester.enterText(metricFields.at(2), '3.15'); // Current GPA
            await tester.enterText(metricFields.at(3), '18'); // Next term TC
            await tester.tap(find.text('Lưu & Tính chiến lược'));
            await tester.pumpAndSettle();

            expect(find.byType(QuickMetricEditSheet), findsNothing);
            // Sample badge automatically hides after user saves metrics
            expect(
              find.text('Số mẫu • Chạm để nhập số của bạn'),
              findsNothing,
            );
            expect(find.text('18 TC'), findsOneWidget);
            expect(find.text('3.15'), findsWidgets);

            // 4. Drag target slider and tap quick target chip 'Giỏi (3.25)'
            final Finder sliderFinder = find.byType(Slider);
            await tester.scrollUntilVisible(
              sliderFinder,
              200,
              scrollable: _homeVerticalScrollable(),
            );
            await tester.drag(sliderFinder, const Offset(40, 0));
            await tester.pumpAndSettle();

            final Finder gioiChip =
                find.text('✓ Giỏi (3.25)').evaluate().isNotEmpty
                ? find.text('✓ Giỏi (3.25)')
                : find.text('Giỏi (3.25)');
            await tester.ensureVisible(gioiChip);
            await tester.tap(gioiChip);
            await tester.pumpAndSettle();

            // Formula: ((3.25 * 103) - (3.15 * 85)) / 18 = 3.72
            expect(find.text('3.72'), findsWidgets);
            expect(find.textContaining('Phương án 1 •'), findsOneWidget);
            expect(find.textContaining('Phương án 2 •'), findsOneWidget);

            // 5. Tap 'Flex ngay' -> Handoff to FlexGPA Studio with TargetStrategyPayload
            await tester.scrollUntilVisible(
              find.text('Flex ngay'),
              250,
              scrollable: _homeVerticalScrollable(),
            );
            await tester.tap(find.text('Flex ngay'));
            await tester.pumpAndSettle();

            expect(find.text('Flex Studio'), findsOneWidget);
            final ProviderContainer container = ProviderScope.containerOf(
              tester.element(find.byType(FlexGpaApp)),
            );
            final StudioPayload? payload = container.read(studioPayloadProvider);
            expect(payload, isA<TargetStrategyPayload>());
            final TargetStrategyPayload targetPayload =
                payload! as TargetStrategyPayload;
            expect(targetPayload.currentGpa, 3.15);
            expect(targetPayload.targetGpa, 3.25);
            expect(targetPayload.nextTermCredits, 18);
            expect(targetPayload.requiredTermGpa, 3.72);
            expect(targetPayload.feasibility, StrategyFeasibility.challenging);
            expect(targetPayload.recommendedPlans.length, 2);
            expect(
              container.read(activeGradingScaleProvider)?.id,
              PresetGradingScales.standardPlusId,
            );
          },
        );
      },
    );

    testWidgets(
      'T07.2 Responsive Matrix (360x800 & 412x915, 1.0x & 1.3x, Light & Dark) and Back gesture on Bottom Sheet',
      (WidgetTester tester) async {
        for (final Size viewport in const <Size>[
          Size(360, 800),
          Size(412, 915),
        ]) {
          for (final double scale in const <double>[1.0, 1.3]) {
            await _runHomeRegressionHarness(
              tester,
              viewport: viewport,
              textScale: scale,
              initialPrefs: <String, Object>{
                AppConstants.prefHasCompletedQuickSetup: true,
                AppConstants.prefActiveScaleId: PresetGradingScales.hutechId,
                AppConstants.prefDefaultProcessWeight: 0.5,
                AppConstants.prefRoundComponentToHalf: true,
              },
              body: (SharedPreferences prefs, AppDatabase db) async {
                expect(tester.takeException(), isNull);

                // Open QuickMetricEditSheet and dismiss via Android back gesture
                await tester.ensureVisible(find.text('GPA hiện tại'));
                await tester.tap(find.text('GPA hiện tại'));
                await tester.pumpAndSettle();
                expect(find.byType(QuickMetricEditSheet), findsOneWidget);
                expect(tester.takeException(), isNull);

                final NavigatorState nav = tester.state<NavigatorState>(
                  find.byType(Navigator).first,
                );
                await nav.maybePop();
                await tester.pumpAndSettle();
                expect(find.byType(QuickMetricEditSheet), findsNothing);

                // Toggle Dark Mode and scroll entire screen
                await tester.ensureVisible(find.byType(ThemeTogglePill));
                await tester.pumpAndSettle();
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
          }
        }
      },
    );
  });
}
