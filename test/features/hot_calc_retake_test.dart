import 'package:drift/native.dart';
import 'package:flexgpa/app.dart';
import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/theme_provider.dart';
import 'package:flexgpa/core/widgets/theme_toggle_pill.dart';
import 'package:flexgpa/data/database/app_database.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/models/quick_profile.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_payload.dart';
import 'package:flexgpa/features/hot_calc_retake/presentation/widgets/add_edit_course_sheet.dart';
import 'package:flexgpa/features/hot_calc_retake/presentation/widgets/add_edit_retake_sheet.dart';
import 'package:flexgpa/features/hot_calc_retake/presentation/widgets/live_semester_summary_card.dart';
import 'package:flexgpa/features/hot_calc_retake/presentation/widgets/retake_priority_card.dart';
import 'package:flexgpa/features/hot_calc_retake/presentation/widgets/term_course_card.dart';
import 'package:flexgpa/features/onboarding/presentation/quick_university_setup_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _runHarness(
  WidgetTester tester, {
  Map<String, Object>? initialPrefs,
  AppDatabase? existingDb,
  bool closeDbOnExit = true,
  double scale = 1.0,
  required Future<void> Function(SharedPreferences prefs, AppDatabase db) body,
}) async {
  SharedPreferences.setMockInitialValues(
    initialPrefs ??
        <String, Object>{
          AppConstants.prefHasCompletedQuickSetup: true,
        },
  );
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final AppDatabase db = existingDb ?? AppDatabase(NativeDatabase.memory());
  try {
    await tester.pumpWidget(_buildApp(prefs, db, scale: scale));
    await tester.pumpAndSettle();
    await body(prefs, db);
  } finally {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    if (closeDbOnExit) {
      await tester.runAsync(db.close);
    }
  }
}

Widget _buildApp(SharedPreferences prefs, AppDatabase db, {double scale = 1.0}) {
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
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: const FlexGpaApp(),
        );
      },
    ),
  );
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

Future<void> _goToCalcTab(WidgetTester tester) async {
  await tester.tap(find.text('Cải thiện').last);
  await tester.pumpAndSettle();
}

void main() {
  group('T04 Hot Calc & Retake ROI Screen', () {
    testWidgets(
      'T04.1: Unselected scale guards against HUTECH fallback, leaves ratio chips unselected, and allows quick scale pick',
      (WidgetTester tester) async {
        await _runHarness(
          tester,
          initialPrefs: <String, Object>{
            AppConstants.prefHasCompletedQuickSetup: true,
          },
          body: (SharedPreferences prefs, AppDatabase db) async {
            await _goToCalcTab(tester);

            expect(
              find.text('Tính Điểm & Tối Ưu Học Phần'),
              findsOneWidget,
            );
            expect(
              find.textContaining('Chưa chọn thang điểm trường'),
              findsOneWidget,
            );
            expect(find.textContaining('HUTECH'), findsNothing);

            // Ratio chips should NOT be pre-highlighted when defaultProcessWeight is null.
            expect(find.text('✓ 50% - 50%'), findsNothing);
            expect(find.text('✓ 40% - 60%'), findsNothing);
            expect(find.text('✓ 30% - 70%'), findsNothing);

            // Studio CTA should stay disabled until scale & scored course exist.
            await _tapVisible(
              tester,
              find.text('✨ Tạo thẻ Flex kết quả kỳ này ngay'),
            );
            expect(find.text('Tính Điểm & Tối Ưu Học Phần'), findsOneWidget);

            // Tap unselected banner -> opens scale picker -> choose HUTECH.
            await _tapVisible(
              tester,
              find.textContaining('Chưa chọn thang điểm trường'),
            );
            expect(find.byType(QuickUniversitySetupSheet), findsOneWidget);

            await _tapVisible(tester, find.textContaining('HUTECH'));

            expect(
              prefs.getString(AppConstants.prefActiveScaleId),
              PresetGradingScales.hutechId,
            );
            expect(find.textContaining('HUTECH (Điều 15)'), findsOneWidget);
            expect(find.text('✓ 50% - 50%'), findsOneWidget);

            // Tap "Chi tiết" navigates to Tab 4.
            await _tapVisible(tester, find.text('Chi tiết'));
            expect(find.text('Lịch Thi & Thang Điểm'), findsOneWidget);
          },
        );
      },
    );

    testWidgets(
      'T04.2: Quick ratio chips & custom weight dialog persist preference and bulk apply asks confirmation',
      (WidgetTester tester) async {
        await _runHarness(
          tester,
          initialPrefs: <String, Object>{
            AppConstants.prefHasCompletedQuickSetup: true,
            AppConstants.prefActiveScaleId: PresetGradingScales.hutechId,
            AppConstants.prefDefaultProcessWeight: 0.5,
            AppConstants.prefRoundComponentToHalf: true,
          },
          body: (SharedPreferences prefs, AppDatabase db) async {
            await _goToCalcTab(tester);

            // Select 40% - 60% quick chip
            await _tapVisible(tester, find.text('40% - 60%'));
            expect(
              prefs.getDouble(AppConstants.prefDefaultProcessWeight),
              closeTo(0.4, 1e-6),
            );
            expect(find.text('✓ 40% - 60%'), findsOneWidget);

            // Open custom weight dialog -> enter 35%
            await _tapVisible(tester, find.text('⚙️ Tùy chỉnh'));
            await tester.enterText(find.byType(TextField).last, '35');
            await tester.pumpAndSettle();
            expect(
              find.text('Tự động tính: Quá trình 35% — Cuối kỳ 65%'),
              findsOneWidget,
            );
            await tester.tap(find.text('Lưu tỷ lệ'));
            await tester.pumpAndSettle();

            expect(
              prefs.getDouble(AppConstants.prefDefaultProcessWeight),
              closeTo(0.35, 1e-6),
            );
            expect(find.text('✓ ⚙️ 35% - 65%'), findsOneWidget);

            // Add 1 course with score, then switch ratio to 30% - 70% and bulk-apply
            await _tapVisible(tester, find.text('Thêm môn đầu tiên'));
            expect(find.byType(AddEditCourseSheet), findsOneWidget);
            await tester.enterText(
              find.widgetWithText(TextFormField, 'Tên môn học *'),
              'Giải tích 1',
            );
            await tester.enterText(
              find.widgetWithText(TextFormField, 'Điểm QT'),
              '8.0',
            );
            await tester.enterText(
              find.widgetWithText(TextFormField, 'Điểm CK'),
              '9.0',
            );
            await _tapVisible(tester, find.text('Thêm môn vào kỳ này'));

            expect(find.text('Tỷ lệ 35/65'), findsOneWidget);

            await _tapVisible(tester, find.text('30% - 70%'));
            await _tapVisible(tester, find.text('Áp dụng 30/70 cho cả 1 môn'));

            // Confirmation dialog appears because course already has entered scores
            expect(
              find.text('Áp dụng cho toàn bộ học kỳ?'),
              findsOneWidget,
            );
            await tester.tap(find.text('Áp dụng'));
            await tester.pumpAndSettle();

            expect(find.text('Tỷ lệ 30/70'), findsOneWidget);
            expect(find.textContaining('Điểm TK: 8.7'), findsOneWidget);
          },
        );
      },
    );

    testWidgets(
      'T04.3 & T04.5: Multi-mode courses (50/50 + direct), final-exam hints, <3.0 warning, swipe undo, & Studio handoff',
      (WidgetTester tester) async {
        await _runHarness(
          tester,
          initialPrefs: <String, Object>{
            AppConstants.prefHasCompletedQuickSetup: true,
            AppConstants.prefActiveScaleId: PresetGradingScales.hutechId,
            AppConstants.prefDefaultProcessWeight: 0.5,
            AppConstants.prefRoundComponentToHalf: true,
          },
          body: (SharedPreferences prefs, AppDatabase db) async {
            await _goToCalcTab(tester);

            // 1. Add course 1: Lập trình di động (3 TC, 50/50, QT 8.5, CK 7.5 -> 8.0 B+)
            await _tapVisible(tester, find.text('Thêm môn đầu tiên'));
            final Finder fields1 = find.descendant(
              of: find.byType(AddEditCourseSheet),
              matching: find.byType(TextFormField),
            );
            await tester.enterText(
              fields1.at(0),
              'Lập trình trên thiết bị di động',
            );
            await tester.enterText(fields1.at(1), 'CNT302');
            await tester.enterText(fields1.at(2), '8.5');
            await tester.enterText(fields1.at(3), '7.5');
            await _tapVisible(tester, find.text('Thêm môn vào kỳ này'));

            expect(
              find.text('Điểm TK: 8.0 • B+ (3.5 - Khá)'),
              findsOneWidget,
            );
            expect(find.text('3.50'), findsOneWidget);

            // 2. Clear CK score -> reverse final-exam hints appear & GPA resets safely to '--'
            final Finder card1Fields = find.descendant(
              of: find.byType(TermCourseCard).first,
              matching: find.byType(TextField),
            );
            await tester.ensureVisible(card1Fields.at(1));
            await tester.enterText(card1Fields.at(1), '');
            await tester.pumpAndSettle();

            expect(
              find.text('Cần thi cuối kỳ tối thiểu để đạt:'),
              findsOneWidget,
            );
            expect(find.text('A: ≥ 8.5'), findsOneWidget);
            expect(find.text('B+: ≥ 7.5'), findsOneWidget);
            expect(find.text('Qua môn (D): Đã chắc ✓'), findsOneWidget);
            expect(
              find.descendant(
                of: find.byType(LiveSemesterSummaryCard),
                matching: find.text('--'),
              ),
              findsOneWidget,
            );

            // 3. Enter CK = 2.5 -> triggers failure threshold advisory without crashing
            await tester.enterText(card1Fields.at(1), '2.5');
            await tester.pumpAndSettle();
            expect(
              find.text('Lưu ý: Nhiều trường quy định điểm liệt CK < 3.0'),
              findsOneWidget,
            );

            // Out-of-range check does not crash and shows inline validation
            await tester.enterText(card1Fields.at(1), '12.5');
            await tester.pumpAndSettle();
            expect(find.text('Từ 0.0 – 10.0'), findsOneWidget);

            // Restore CK = 7.5
            await tester.enterText(card1Fields.at(1), '7.5');
            await tester.pumpAndSettle();
            expect(
              find.text('Điểm TK: 8.0 • B+ (3.5 - Khá)'),
              findsOneWidget,
            );

            // 4. Add course 2: Cơ sở dữ liệu (4 TC, Nhập thẳng, 8.8 -> A 4.0)
            await _tapVisible(tester, find.text('Thêm môn học kỳ này'));

            await _tapVisible(tester, find.text('🎯 Nhập thẳng').last);
            await _tapVisible(tester, find.widgetWithText(ChoiceChip, '4 TC'));

            final Finder fields2 = find.descendant(
              of: find.byType(AddEditCourseSheet),
              matching: find.byType(TextFormField),
            );
            await tester.enterText(fields2.at(0), 'Cơ sở dữ liệu');
            await tester.enterText(fields2.at(2), '8.8');
            await _tapVisible(tester, find.text('Thêm môn vào kỳ này'));

            expect(find.text('Quy đổi: A (4.0 - Giỏi)'), findsOneWidget);

            // 5. Add course 3 without scores -> should NOT drag GPA down
            await _tapVisible(tester, find.text('Thêm môn học kỳ này'));
            final Finder fields3 = find.descendant(
              of: find.byType(AddEditCourseSheet),
              matching: find.byType(TextFormField),
            );
            await tester.enterText(fields3.at(0), 'Mạng máy tính');
            await _tapVisible(tester, find.text('Thêm môn vào kỳ này'));

            expect(
              find.text('Chờ nhập điểm — Chưa tính vào mẫu số GPA kỳ này'),
              findsOneWidget,
            );

            // Swipe delete course 3 and verify Undo restores it
            final Finder thirdCard = find.byType(TermCourseCard).at(2);
            await tester.ensureVisible(thirdCard);
            await tester.pumpAndSettle();
            await tester.drag(thirdCard, const Offset(-500, 0));
            await tester.pumpAndSettle();
            expect(find.text('Mạng máy tính'), findsNothing);

            await tester.tap(find.text('Hoàn tác'));
            await tester.pumpAndSettle();
            expect(find.text('Mạng máy tính'), findsOneWidget);

            // Check live summary numbers: Term GPA = 3.79 (7 TC), New Cum = 3.20 (+0.05)
            await tester.scrollUntilVisible(
              find.text('✨ Tạo thẻ Flex kết quả kỳ này ngay'),
              -300,
              scrollable: _calcScrollable(),
            );
            expect(find.text('3.79'), findsOneWidget);
            expect(find.text('3.20'), findsOneWidget);

            // Tap Studio CTA -> hands off SemesterResultPayload
            await _tapVisible(
              tester,
              find.text('✨ Tạo thẻ Flex kết quả kỳ này ngay'),
            );

            expect(
              find.text('Xưởng Chế Thẻ Điểm & Meme Viral'),
              findsOneWidget,
            );
            final ProviderContainer container = ProviderScope.containerOf(
              tester.element(find.byType(FlexGpaApp)),
            );
            final StudioPayload? payload = container.read(
              studioPayloadProvider,
            );
            expect(payload, isA<SemesterResultPayload>());
            final SemesterResultPayload semPayload =
                payload! as SemesterResultPayload;
            expect(semPayload.termGpa, 3.79);
            expect(semPayload.termCredits, 7);
            expect(semPayload.newCumulativeGpa, 3.20);
            expect(semPayload.courses.length, 2);
          },
        );
      },
    );

    testWidgets(
      'T04.4 & T04.5: Navigation ?section=retake, zero-credit guard, ROI ranking, target quick toggle, and Studio handoff',
      (WidgetTester tester) async {
        // Part A: Zero accumulated credits guard
        await _runHarness(
          tester,
          initialPrefs: <String, Object>{
            AppConstants.prefHasCompletedQuickSetup: true,
            AppConstants.prefActiveScaleId: PresetGradingScales.hutechId,
            AppConstants.prefDefaultProcessWeight: 0.5,
            AppConstants.prefRoundComponentToHalf: true,
            AppConstants.prefQuickProfileJson: const QuickProfile(
              accumulatedCredits: 0,
              currentGpa: 0.0,
            ).toJsonString(),
          },
          body: (SharedPreferences prefs, AppDatabase db) async {
            // Jump from Tab 1 Mode Switcher straight to ?section=retake
            await _tapVisible(tester, find.text('🔁 Cải thiện (D/D+)'));
            expect(
              find.textContaining('Hãy nhập Số tín chỉ đã tích lũy'),
              findsOneWidget,
            );
          },
        );

        // Part B: Full ROI ranking, target quick swap, plan toggle & persistence across restarts
        final AppDatabase sharedDb = AppDatabase(NativeDatabase.memory());
        final Map<String, Object> prefs85 = <String, Object>{
          AppConstants.prefHasCompletedQuickSetup: true,
          AppConstants.prefActiveScaleId: PresetGradingScales.hutechId,
          AppConstants.prefDefaultProcessWeight: 0.5,
          AppConstants.prefRoundComponentToHalf: true,
        };

        try {
          await _runHarness(
            tester,
            initialPrefs: prefs85,
            existingDb: sharedDb,
            closeDbOnExit: false,
            body: (SharedPreferences prefs, AppDatabase db) async {
              await _tapVisible(tester, find.text('🔁 Cải thiện (D/D+)'));

              // 1. Add Toán rời rạc (3 TC, 5.0 -> D+, target B+)
              await _tapVisible(
                tester,
                find.text('Thêm môn điểm thấp (D / D+ / C)'),
              );

              final Finder r1Fields = find.descendant(
                of: find.byType(AddEditRetakeSheet),
                matching: find.byType(TextFormField),
              );
              await tester.enterText(r1Fields.at(0), 'Toán rời rạc');
              await _tapVisible(tester, find.widgetWithText(ChoiceChip, '3 TC'));
              await tester.enterText(r1Fields.at(2), '5.0');
              await tester.pumpAndSettle();
              expect(find.text('D+ (1.5)'), findsWidgets);
              await _tapVisible(tester, find.text('Xếp hạng độ bật +ΔGPA ngay'));

              // 2. Add CTDL & GT (4 TC, 4.5 -> D, target B+)
              await _tapVisible(
                tester,
                find.text('Thêm môn điểm thấp (D / D+ / C)'),
              );

              final Finder r2Fields = find.descendant(
                of: find.byType(AddEditRetakeSheet),
                matching: find.byType(TextFormField),
              );
              await tester.enterText(
                r2Fields.at(0),
                'Cấu trúc dữ liệu & Giải thuật',
              );
              await _tapVisible(tester, find.widgetWithText(ChoiceChip, '4 TC'));
              await tester.enterText(r2Fields.at(2), '4.5');
              await tester.pumpAndSettle();
              await _tapVisible(tester, find.text('Xếp hạng độ bật +ΔGPA ngay'));

              // Rank #1 must be CTDL & GT (+0.12), Rank #2 Toán rời rạc (+0.07)
              final Finder cards = find.byType(RetakePriorityCard);
              expect(cards, findsNWidgets(2));
              expect(
                find.descendant(
                  of: cards.at(0),
                  matching: find.text('Cấu trúc dữ liệu & Giải thuật'),
                ),
                findsOneWidget,
              );
              expect(
                find.descendant(
                  of: cards.at(0),
                  matching: find.text('#1 Tối ưu nhất'),
                ),
                findsOneWidget,
              );
              expect(
                find.descendant(
                  of: cards.at(0),
                  matching: find.textContaining('+0.12'),
                ),
                findsOneWidget,
              );
              expect(
                find.descendant(
                  of: cards.at(1),
                  matching: find.text('Toán rời rạc'),
                ),
                findsOneWidget,
              );
              expect(
                find.descendant(
                  of: cards.at(1),
                  matching: find.textContaining('+0.07'),
                ),
                findsOneWidget,
              );

              // Tap target on Rank #2 (Toán rời rạc) to switch B+ -> A (+0.09)
              final Finder targetBox = find.descendant(
                of: cards.at(1),
                matching: find.text('Mục tiêu học lại:'),
              );
              await _tapVisible(tester, targetBox);
              expect(
                find.descendant(
                  of: cards.at(1),
                  matching: find.textContaining('+0.09'),
                ),
                findsOneWidget,
              );

              // Tap back to B+ (+0.07)
              await _tapVisible(tester, targetBox);

              // Toggle both into plan -> summary bar shows 2 môn (7 TC) +0.19 (3.15 -> 3.34)
              await _tapVisible(
                tester,
                find.text('Đưa vào kế hoạch kỳ sau →').first,
              );
              await _tapVisible(
                tester,
                find.text('Đưa vào kế hoạch kỳ sau →').first,
              );

              expect(
                find.text(
                  'Tổng 2 môn (7 TC) → Kéo tích lũy +0.19 (3.15 ➔ 3.34)',
                ),
                findsOneWidget,
              );

              // Handoff to Studio
              await _tapVisible(
                tester,
                find.text('Tạo thẻ Chiến dịch Gỡ điểm!'),
              );

              final ProviderContainer container = ProviderScope.containerOf(
                tester.element(find.byType(FlexGpaApp)),
              );
              final StudioPayload? payload = container.read(
                studioPayloadProvider,
              );
              expect(payload, isA<RetakeCampaignPayload>());
              final RetakeCampaignPayload retakePayload =
                  payload! as RetakeCampaignPayload;
              expect(retakePayload.projectedGpa, 3.34);
              expect(retakePayload.retakeItems.length, 2);
            },
          );

          // Simulate app restart with same Drift database -> retake items persist!
          await _runHarness(
            tester,
            initialPrefs: prefs85,
            existingDb: sharedDb,
            closeDbOnExit: false,
            body: (SharedPreferences prefs, AppDatabase db) async {
              await _goToCalcTab(tester);
              await tester.scrollUntilVisible(
                find.text('Cấu trúc dữ liệu & Giải thuật'),
                300,
                scrollable: _calcScrollable(),
              );
              expect(
                find.text('Cấu trúc dữ liệu & Giải thuật'),
                findsOneWidget,
              );
              expect(find.text('Toán rời rạc'), findsOneWidget);
              expect(find.text('✓ Đã vào kế hoạch'), findsNWidgets(2));
            },
          );
        } finally {
          await tester.runAsync(sharedDb.close);
        }
      },
    );

    testWidgets(
      'T04 Responsive & Dual Theme: zero overflow at 360dp width and 1.3x textScale in Light & Dark',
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
          initialPrefs: <String, Object>{
            AppConstants.prefHasCompletedQuickSetup: true,
            AppConstants.prefActiveScaleId: PresetGradingScales.hutechId,
            AppConstants.prefDefaultProcessWeight: 0.5,
            AppConstants.prefRoundComponentToHalf: true,
          },
          body: (SharedPreferences prefs, AppDatabase db) async {
            await _goToCalcTab(tester);
            expect(tester.takeException(), isNull);

            // Toggle Dark Mode and scroll entire screen
            await tester.tap(find.byType(ThemeTogglePill));
            await tester.pumpAndSettle();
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
      },
    );
  });
}
