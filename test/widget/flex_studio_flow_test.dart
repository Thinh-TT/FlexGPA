import 'package:drift/native.dart';
import 'package:flexgpa/app.dart';
import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/theme_provider.dart';
import 'package:flexgpa/core/widgets/theme_toggle_pill.dart';
import 'package:flexgpa/data/database/app_database.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/features/exam_schedule/data/notification_service.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_models.dart';
import 'package:flexgpa/features/flex_studio/presentation/flex_studio_controller.dart';
import 'package:flexgpa/features/flex_studio/presentation/widgets/templates/gacha_quest_template.dart';
import 'package:flexgpa/features/flex_studio/presentation/widgets/templates/gpa_wrapped_template.dart';
import 'package:flexgpa/features/flex_studio/presentation/widgets/templates/receiptify_template.dart';
import 'package:flexgpa/features/onboarding/presentation/splash_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoopNotificationService extends NotificationService {
  @override
  Future<void> initialize() async {}
}

Future<void> _runStudioRegressionHarness(
  WidgetTester tester, {
  Map<String, Object>? initialPrefs,
  double textScale = 1.0,
  Size viewport = const Size(412, 915),
  required Future<void> Function(
    SharedPreferences prefs,
    AppDatabase db,
    ProviderContainer container,
  ) body,
}) async {
  tester.view.physicalSize = viewport;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  SharedPreferences.setMockInitialValues(
    initialPrefs ??
        <String, Object>{
          AppConstants.prefHasCompletedQuickSetup: true,
          AppConstants.prefActiveScaleId: PresetGradingScales.hutechId,
          AppConstants.prefDefaultProcessWeight: 0.5,
          AppConstants.prefRoundComponentToHalf: true,
        },
  );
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

    // Navigate to Tab 3 (Studio)
    await tester.tap(find.text('Studio'));
    await tester.pumpAndSettle();

    final ProviderContainer container = ProviderScope.containerOf(
      tester.element(find.byType(FlexGpaApp)),
    );
    await body(prefs, db, container);
  } finally {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(db.close);
  }
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('T07.1 & T07.2 — FlexGPA Studio Regression Flow & Responsive Matrix', () {
    testWidgets(
      'E2E Flow: Switch 3 templates (Receiptify, Wrapped, Gacha/Quest) -> toggle Hide Cumulative -> switch 9:16 & 1:1 -> add & delete stickers from 3 categories',
      (WidgetTester tester) async {
        await _runStudioRegressionHarness(
          tester,
          body: (prefs, db, container) async {
            expect(find.text('Flex Studio'), findsOneWidget);

            // 1. Switch across all 3 templates: Receiptify -> GPA Wrapped -> Gacha/Quest
            await _tapVisible(tester, find.text('Hóa đơn Receipt'));
            expect(find.byType(ReceiptifyTemplate), findsOneWidget);
            expect(
              container.read(flexStudioControllerProvider).selectedTemplate,
              StudioTemplateType.receiptify,
            );

            await _tapVisible(tester, find.text('GPA Wrapped'));
            expect(find.byType(GpaWrappedTemplate), findsOneWidget);
            expect(
              container.read(flexStudioControllerProvider).selectedTemplate,
              StudioTemplateType.gpaWrapped,
            );

            await _tapVisible(tester, find.text('Thẻ Gacha / Quest'));
            expect(find.byType(GachaQuestTemplate), findsOneWidget);
            expect(
              container.read(flexStudioControllerProvider).selectedTemplate,
              StudioTemplateType.gachaQuest,
            );

            // Switch back to Receiptify to verify cumulative GPA hiding on card
            await _tapVisible(tester, find.text('Hóa đơn Receipt'));
            expect(find.byType(ReceiptifyTemplate), findsOneWidget);

            // 2. Toggle Hide Cumulative GPA ON and OFF
            expect(
              container.read(flexStudioControllerProvider).hideCumulative,
              isFalse,
            );
            expect(find.text('GPA: Hiện'), findsOneWidget);

            await _tapVisible(tester, find.text('GPA: Hiện'));
            expect(
              container.read(flexStudioControllerProvider).hideCumulative,
              isTrue,
            );
            expect(find.text('GPA: Đã ẩn'), findsOneWidget);
            expect(find.text('****'), findsOneWidget);

            await _tapVisible(tester, find.text('GPA: Đã ẩn'));
            expect(
              container.read(flexStudioControllerProvider).hideCumulative,
              isFalse,
            );
            expect(find.text('GPA: Hiện'), findsOneWidget);

            // 3. Switch aspect ratio 9:16 Story <-> 1:1 Post
            expect(
              container.read(flexStudioControllerProvider).aspectRatio,
              StudioAspectRatio.story9_16,
            );
            await _tapVisible(tester, find.text('1:1 Post'));
            expect(
              container.read(flexStudioControllerProvider).aspectRatio,
              StudioAspectRatio.post1_1,
            );
            await _tapVisible(tester, find.text('9:16 Story'));
            expect(
              container.read(flexStudioControllerProvider).aspectRatio,
              StudioAspectRatio.story9_16,
            );

            // 4. Filter & add stickers from all 3 categories and delete them cleanly
            final int initialCount = container
                .read(flexStudioControllerProvider)
                .stickers
                .length;

            // Category 1: Flex Tinh Tế
            await _tapVisible(tester, find.text('👑 Flex Tinh Tế'));
            await _tapVisible(tester, find.text('Chiến thần săn học bổng').last);
            expect(
              container
                  .read(flexStudioControllerProvider)
                  .stickers
                  .length,
              initialCount + 1,
            );

            // Category 2: Tự Trào
            await _tapVisible(tester, find.text('🐱 Tự Trào'));
            await _tapVisible(tester, find.text('Qua môn là thắng đời 1-0').last);
            expect(
              container
                  .read(flexStudioControllerProvider)
                  .stickers
                  .length,
              initialCount + 2,
            );

            // Category 3: Manifest
            await _tapVisible(tester, find.text('🧿 Manifest'));
            await _tapVisible(tester, find.text('Còn thở là còn gỡ').last);
            expect(
              container
                  .read(flexStudioControllerProvider)
                  .stickers
                  .length,
              initialCount + 3,
            );

            // Delete active sticker via dock trash button
            final Finder deleteBtn = find.widgetWithIcon(
              IconButton,
              Icons.delete_outline_rounded,
            );
            expect(deleteBtn, findsOneWidget);
            await _tapVisible(tester, deleteBtn);
            expect(
              container
                  .read(flexStudioControllerProvider)
                  .stickers
                  .length,
              initialCount + 2,
            );
            expect(tester.takeException(), isNull);
          },
        );
      },
    );

    testWidgets(
      'T07.2 Responsive Matrix (360x800 & 412x915, 1.0x & 1.3x, Light & Dark)',
      (WidgetTester tester) async {
        for (final Size viewport in const <Size>[
          Size(360, 800),
          Size(412, 915),
        ]) {
          for (final double scale in const <double>[1.0, 1.3]) {
            await _runStudioRegressionHarness(
              tester,
              viewport: viewport,
              textScale: scale,
              initialPrefs: <String, Object>{
                AppConstants.prefHasCompletedQuickSetup: true,
              },
              body: (prefs, db, container) async {
                expect(tester.takeException(), isNull);
                // Verify unselected school reminder pill shows without HUTECH fallback
                expect(find.text('Chọn trường'), findsOneWidget);

                // Toggle Dark Mode and switch tabs in dock
                await tester.tap(find.byType(ThemeTogglePill));
                await tester.pumpAndSettle();
                expect(tester.takeException(), isNull);

                await _tapVisible(tester, find.text('🎨 Màu'));
                expect(tester.takeException(), isNull);

                await _tapVisible(tester, find.text('✏️ Chữ'));
                expect(tester.takeException(), isNull);
              },
            );
          }
        }
      },
    );
  });
}
