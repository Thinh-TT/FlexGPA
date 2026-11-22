import 'package:drift/native.dart';
import 'package:flexgpa/app.dart';
import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/theme_provider.dart';
import 'package:flexgpa/core/widgets/theme_toggle_pill.dart';
import 'package:flexgpa/data/database/app_database.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/features/exam_schedule/data/notification_service.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_payload.dart';
import 'package:flexgpa/features/hot_calc_retake/presentation/widgets/add_edit_course_sheet.dart';
import 'package:flexgpa/features/hot_calc_retake/presentation/widgets/add_edit_retake_sheet.dart';
import 'package:flexgpa/features/hot_calc_retake/presentation/widgets/retake_priority_card.dart';
import 'package:flexgpa/features/hot_calc_retake/presentation/widgets/term_course_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoopNotificationService extends NotificationService {
  @override
  Future<void> initialize() async {}
}

Future<void> _runHotCalcRegressionHarness(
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

    // Navigate to Tab 2 (Cải thiện / Tính nóng)
    await tester.tap(find.text('Cải thiện').last);
    await tester.pumpAndSettle();

    await body(prefs, db);
  } finally {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(db.close);
  }
}

Finder _calcScrollable() {
  return find.descendant(
    of: find.byKey(const PageStorageKey<String>('hot_calc_retake_scroll')),
    matching: find.byType(Scrollable),
  ).first;
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('T07.1 & T07.2 — Hot Calc & Retake ROI Regression Flow', () {
    testWidgets(
      'E2E Flow: Component course (QT only -> CK hints; full scores -> grade), Direct course, 2 Retake D/D+ courses -> #1 ranking & +deltaGPA',
      (WidgetTester tester) async {
        await _runHotCalcRegressionHarness(
          tester,
          body: (SharedPreferences prefs, AppDatabase db) async {
            // 1. Add Component Course with ONLY Process score (QT = 8.5, CK = empty)
            await _tapVisible(tester, find.text('Thêm môn đầu tiên'));
            expect(find.byType(AddEditCourseSheet), findsOneWidget);

            final Finder c1Fields = find.descendant(
              of: find.byType(AddEditCourseSheet),
              matching: find.byType(TextFormField),
            );
            await tester.enterText(c1Fields.at(0), 'Phát triển ứng dụng Mobile');
            await tester.enterText(c1Fields.at(1), 'CMP301');
            await tester.enterText(c1Fields.at(2), '8.5');
            await _tapVisible(tester, find.text('Thêm môn vào kỳ này'));

            // Verify reverse final-exam hints appear when CK is missing
            expect(
              find.text('Cần thi cuối kỳ tối thiểu để đạt:'),
              findsOneWidget,
            );
            expect(find.text('A: ≥ 8.5'), findsOneWidget);
            expect(find.text('B+: ≥ 7.5'), findsOneWidget);
            expect(find.text('Qua môn (D): Đã chắc ✓'), findsOneWidget);

            // Enter Final score (CK = 7.5) -> Total 8.0 -> B+ (3.5)
            final Finder card1Inputs = find.descendant(
              of: find.byType(TermCourseCard).first,
              matching: find.byType(TextField),
            );
            await tester.ensureVisible(card1Inputs.at(1));
            await tester.enterText(card1Inputs.at(1), '7.5');
            await tester.pumpAndSettle();

            expect(
              find.text('Điểm TK: 8.0 • B+ (3.5 - Khá)'),
              findsOneWidget,
            );

            // 2. Add Direct Mode Course (4 TC, Total = 9.0 -> A (4.0))
            await _tapVisible(tester, find.text('Thêm môn học kỳ này'));
            await _tapVisible(tester, find.text('🎯 Nhập thẳng').last);
            await _tapVisible(tester, find.widgetWithText(ChoiceChip, '4 TC'));

            final Finder c2Fields = find.descendant(
              of: find.byType(AddEditCourseSheet),
              matching: find.byType(TextFormField),
            );
            await tester.enterText(c2Fields.at(0), 'Trí tuệ nhân tạo');
            await tester.enterText(c2Fields.at(2), '9.0');
            await _tapVisible(tester, find.text('Thêm môn vào kỳ này'));

            expect(find.text('Quy đổi: A (4.0 - Giỏi)'), findsOneWidget);

            // 3. Add 2 Retake Courses (D+ 3 TC vs D 4 TC) & verify #1 ranking and +ΔGPA
            await tester.scrollUntilVisible(
              find.text('Thêm môn điểm thấp (D / D+ / C)'),
              250,
              scrollable: _calcScrollable(),
            );
            await _tapVisible(
              tester,
              find.text('Thêm môn điểm thấp (D / D+ / C)'),
            );
            expect(find.byType(AddEditRetakeSheet), findsOneWidget);

            final Finder r1Fields = find.descendant(
              of: find.byType(AddEditRetakeSheet),
              matching: find.byType(TextFormField),
            );
            await tester.enterText(r1Fields.at(0), 'Xác suất thống kê');
            await _tapVisible(tester, find.widgetWithText(ChoiceChip, '3 TC'));
            await tester.enterText(r1Fields.at(2), '5.2'); // D+ (1.5)
            await tester.pumpAndSettle();
            await _tapVisible(tester, find.text('Xếp hạng độ bật +ΔGPA ngay'));

            await _tapVisible(
              tester,
              find.text('Thêm môn điểm thấp (D / D+ / C)'),
            );
            final Finder r2Fields = find.descendant(
              of: find.byType(AddEditRetakeSheet),
              matching: find.byType(TextFormField),
            );
            await tester.enterText(r2Fields.at(0), 'Cấu trúc dữ liệu');
            await _tapVisible(tester, find.widgetWithText(ChoiceChip, '4 TC'));
            await tester.enterText(r2Fields.at(2), '4.2'); // D (1.0)
            await tester.pumpAndSettle();
            await _tapVisible(tester, find.text('Xếp hạng độ bật +ΔGPA ngay'));

            // Verify Rank #1 is 'Cấu trúc dữ liệu' (4 TC, D -> B+ = +0.12) and Rank #2 is 'Xác suất thống kê' (3 TC, D+ -> B+ = +0.07)
            final Finder priorityCards = find.byType(RetakePriorityCard);
            expect(priorityCards, findsNWidgets(2));
            expect(
              find.descendant(
                of: priorityCards.at(0),
                matching: find.text('Cấu trúc dữ liệu'),
              ),
              findsOneWidget,
            );
            expect(
              find.descendant(
                of: priorityCards.at(0),
                matching: find.text('#1 Tối ưu nhất'),
              ),
              findsOneWidget,
            );
            expect(
              find.descendant(
                of: priorityCards.at(0),
                matching: find.textContaining('+0.12'),
              ),
              findsOneWidget,
            );
            expect(
              find.descendant(
                of: priorityCards.at(1),
                matching: find.text('Xác suất thống kê'),
              ),
              findsOneWidget,
            );
            expect(
              find.descendant(
                of: priorityCards.at(1),
                matching: find.textContaining('+0.07'),
              ),
              findsOneWidget,
            );

            // Put both into plan & handoff to Studio
            await _tapVisible(
              tester,
              find.text('Đưa vào kế hoạch kỳ sau →').first,
            );
            await _tapVisible(
              tester,
              find.text('Đưa vào kế hoạch kỳ sau →').first,
            );
            await _tapVisible(
              tester,
              find.text('Tạo thẻ Chiến dịch Gỡ điểm!'),
            );

            final ProviderContainer container = ProviderScope.containerOf(
              tester.element(find.byType(FlexGpaApp)),
            );
            final StudioPayload? payload = container.read(studioPayloadProvider);
            expect(payload, isA<RetakeCampaignPayload>());
          },
        );
      },
    );

    testWidgets(
      'T07.2 Responsive Matrix (360x800 & 412x915, 1.0x & 1.3x, Light & Dark) and Empty State + Back dismiss',
      (WidgetTester tester) async {
        for (final Size viewport in const <Size>[
          Size(360, 800),
          Size(412, 915),
        ]) {
          for (final double scale in const <double>[1.0, 1.3]) {
            await _runHotCalcRegressionHarness(
              tester,
              viewport: viewport,
              textScale: scale,
              body: (SharedPreferences prefs, AppDatabase db) async {
                expect(tester.takeException(), isNull);
                // Verify empty states
                expect(find.text('Thêm môn đầu tiên'), findsOneWidget);

                // Open AddEditCourseSheet and pop via Back gesture
                await _tapVisible(tester, find.text('Thêm môn đầu tiên'));
                expect(find.byType(AddEditCourseSheet), findsOneWidget);
                expect(tester.takeException(), isNull);

                final NavigatorState nav = tester.state<NavigatorState>(
                  find.byType(Navigator).first,
                );
                await nav.maybePop();
                await tester.pumpAndSettle();
                expect(find.byType(AddEditCourseSheet), findsNothing);

                // Switch to Dark Mode and scroll entire screen
                await _tapVisible(tester, find.byType(ThemeTogglePill));
                expect(tester.takeException(), isNull);

                await tester.scrollUntilVisible(
                  find.text('Thêm môn điểm thấp (D / D+ / C)'),
                  250,
                  scrollable: _calcScrollable(),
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
