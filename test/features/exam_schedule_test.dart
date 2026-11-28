import 'package:drift/native.dart';
import 'package:flexgpa/app.dart';
import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/theme_provider.dart';
import 'package:flexgpa/data/database/app_database.dart';
import 'package:flexgpa/data/repositories/exam_schedule_repository.dart';
import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/features/exam_schedule/data/notification_service.dart';
import 'package:flexgpa/features/exam_schedule/presentation/widgets/add_edit_exam_sheet.dart';
import 'package:flexgpa/features/exam_schedule/presentation/widgets/theme_and_weight_card.dart';
import 'package:flexgpa/features/onboarding/presentation/splash_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeNotificationService extends NotificationService {
  final List<ExamSchedule> scheduledExams = <ExamSchedule>[];
  final List<int> canceledIds = <int>[];
  bool permissionRequested = false;
  bool testNotificationSent = false;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async {
    permissionRequested = true;
    return true;
  }

  @override
  Future<List<int>> scheduleExamReminders(ExamSchedule exam) async {
    scheduledExams.add(exam);
    final List<int> ids = <int>[];
    for (int offset = 0; offset < 3; offset++) {
      ids.add(NotificationService.generateNotificationId(exam.id, offset));
    }
    return ids;
  }

  @override
  Future<void> cancelReminders(List<int> notificationIds) async {
    canceledIds.addAll(notificationIds);
  }

  @override
  Future<void> showInstantTestNotification() async {
    testNotificationSent = true;
  }
}

Future<void> _runExamHarness(
  WidgetTester tester, {
  Map<String, Object>? initialPrefs,
  double scale = 1.0,
  required Future<void> Function(
    SharedPreferences prefs,
    AppDatabase db,
    FakeNotificationService notif,
  ) body,
}) async {
  final Map<String, Object> prefsMap = <String, Object>{
    AppConstants.prefHasCompletedQuickSetup: true,
    ...?initialPrefs,
  };
  SharedPreferences.setMockInitialValues(prefsMap);
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final AppDatabase db = AppDatabase(NativeDatabase.memory());
  final FakeNotificationService fakeNotif = FakeNotificationService();

  try {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          notificationServiceProvider.overrideWithValue(fakeNotif),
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
      ),
    );
    await tester.pumpAndSettle();

    // Navigate to Tab 4 (Lịch thi)
    await tester.tap(find.text('Lịch thi'));
    await tester.pumpAndSettle();

    await body(prefs, db, fakeNotif);
  } finally {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(db.close);
  }
}

void main() {
  group('T06.1 — Theme Mode & Weight Card Tests', () {
    testWidgets('Toggles 3 theme modes (Light, Dark, System) and updates prefs',
        (WidgetTester tester) async {
      await _runExamHarness(
        tester,
        body: (prefs, db, notif) async {
          await tester.tap(find.text('Cài đặt'));
          await tester.pumpAndSettle();

          expect(find.byType(ThemeAndWeightCard), findsOneWidget);
          expect(
            prefs.getString(AppConstants.prefThemeMode) ?? 'light',
            'light',
          );

          // Switch to Dark Mode (Cyber Neon)
          await tester.tap(find.text('Tối'));
          await tester.pumpAndSettle();
          expect(prefs.getString(AppConstants.prefThemeMode), 'dark');

          // Switch to System Mode
          await tester.tap(find.text('Hệ thống'));
          await tester.pumpAndSettle();
          expect(prefs.getString(AppConstants.prefThemeMode), 'system');

          // Switch back to Light Mode
          await tester.tap(find.text('Sáng'));
          await tester.pumpAndSettle();
          expect(prefs.getString(AppConstants.prefThemeMode), 'light');
        },
      );
    });

    testWidgets('Shows unselected weight ratio initially and selects 50/50, 40/60',
        (WidgetTester tester) async {
      await _runExamHarness(
        tester,
        body: (prefs, db, notif) async {
          await tester.tap(find.text('Cài đặt'));
          await tester.pumpAndSettle();

          // Initial state: defaultProcessWeight is null
          expect(prefs.getDouble(AppConstants.prefDefaultProcessWeight), isNull);
          expect(find.text('Chọn tỷ lệ mặc định cho môn mới'), findsOneWidget);

          // Tap 50/50 chip
          await tester.ensureVisible(find.text('50/50'));
          await tester.tap(find.text('50/50'));
          await tester.pumpAndSettle();
          expect(prefs.getDouble(AppConstants.prefDefaultProcessWeight), 0.50);

          // Tap 40/60 chip
          await tester.ensureVisible(find.text('40/60'));
          await tester.tap(find.text('40/60'));
          await tester.pumpAndSettle();
          expect(prefs.getDouble(AppConstants.prefDefaultProcessWeight), 0.40);
        },
      );
    });
  });

  group('T06.2 & T06.3 — Exam Countdown Hero & CRUD & Local Notifications', () {
    testWidgets('Empty hero card shown when no exams; Add exam creates row and schedules notifications',
        (WidgetTester tester) async {
      await _runExamHarness(
        tester,
        body: (prefs, db, notif) async {
          expect(find.text('Chưa có lịch thi hay hạn chót nào'), findsOneWidget);

          // Tap "Thêm" button in header
          await tester.tap(find.text('Thêm'));
          await tester.pumpAndSettle();

          expect(find.byType(AddEditExamSheet), findsOneWidget);

          // Fill exam form
          await tester.enterText(
            find.widgetWithText(TextFormField, 'Tên môn học / Sự kiện *'),
            'Lập trình Thiết bị Di động',
          );
          await tester.enterText(
            find.widgetWithText(TextFormField, 'Mã HP (Tùy chọn)'),
            'MOB301',
          );
          await tester.enterText(
            find.widgetWithText(TextFormField, 'Số TC'),
            '3',
          );
          await tester.enterText(
            find.widgetWithText(TextFormField, 'Phòng thi / Địa điểm'),
            'Phòng E1.08.04',
          );

          // Save
          final saveButton = find.text('Lưu lịch thi');
          await tester.ensureVisible(saveButton);
          await tester.tap(saveButton);
          await tester.pumpAndSettle();

          // Check DB and notification service
          final repo = ExamScheduleRepository(db);
          final exams = await repo.getAll();
          expect(exams.length, 1);
          expect(exams.first.subjectName, 'Lập trình Thiết bị Di động');
          expect(exams.first.room, 'Phòng E1.08.04');
          expect(exams.first.notificationIds.length, 3);
          expect(notif.scheduledExams.length, 1);
          expect(notif.permissionRequested, isTrue);

          // Hero countdown now displays the upcoming exam
          expect(find.text('Lập trình Thiết bị Di động'), findsWidgets);
          expect(find.text('CÒN LẠI TRƯỚC GIỜ G'), findsOneWidget);
        },
      );
    });

    testWidgets('Toggling completion cancels notification and moves exam to completed section',
        (WidgetTester tester) async {
      await _runExamHarness(
        tester,
        body: (prefs, db, notif) async {
          final repo = ExamScheduleRepository(db);
          final exam = ExamSchedule(
            id: 'exam_test_1',
            subjectName: 'Bảo mật Hệ thống',
            courseCode: 'SEC401',
            credits: 3,
            examDateTime: DateTime.now().add(const Duration(days: 4)),
            room: 'Phòng B2.01',
            examType: 'Thi cuối kỳ',
            weightLabel: '50% CK',
            reminderEnabled: true,
            isCompleted: false,
            notificationIds: const <int>[1001, 1002, 1003],
            createdAt: DateTime.now(),
          );
          await repo.upsert(exam);
          await tester.pumpAndSettle();

          expect(find.text('Bảo mật Hệ thống'), findsWidgets);

          // Tap completion circle icon button on item
          final checkButton = find.widgetWithIcon(
            IconButton,
            Icons.radio_button_unchecked_rounded,
          );
          expect(checkButton, findsOneWidget);
          await tester.ensureVisible(checkButton);
          await tester.tap(checkButton);
          await tester.pumpAndSettle();

          // Canceled reminders
          expect(notif.canceledIds, containsAll(<int>[1001, 1002, 1003]));

          // Exam marked completed in DB
          final updated = await repo.getAll();
          expect(updated.first.isCompleted, isTrue);

          // Hero card shows congratulation/empty state because all exams are completed
          expect(
            find.text('Bạn đã hoàn thành hết lịch thi sắp tới!'),
            findsOneWidget,
          );
        },
      );
    });

    testWidgets('Test notification button triggers instant test notification',
        (WidgetTester tester) async {
      await _runExamHarness(
        tester,
        body: (prefs, db, notif) async {
          final repo = ExamScheduleRepository(db);
          final exam = ExamSchedule(
            id: 'exam_test_2',
            subjectName: 'Toán Rời Rạc',
            examDateTime: DateTime.now().add(const Duration(days: 2)),
            room: 'Phòng A1.02',
            examType: 'Thi cuối kỳ',
            weightLabel: '50% CK',
            reminderEnabled: true,
            isCompleted: false,
            notificationIds: const <int>[],
            createdAt: DateTime.now(),
          );
          await repo.upsert(exam);
          await tester.pumpAndSettle();

          // Tap test notif icon button
          final testBtn = find.widgetWithIcon(
            IconButton,
            Icons.notifications_active_outlined,
          ).first;
          await tester.tap(testBtn);
          await tester.pumpAndSettle();

          expect(notif.testNotificationSent, isTrue);
          expect(
            find.text('Đã gửi thông báo test cục bộ thành công!'),
            findsOneWidget,
          );
        },
      );
    });
  });

  group('T06.4 & T06.5 — Grading Scale Presets & Custom Scale Editor', () {
    testWidgets('Initial state shows unselected scale prompt, selecting HUTECH displays 3x3 tiers',
        (WidgetTester tester) async {
      await _runExamHarness(
        tester,
        body: (prefs, db, notif) async {
          await tester.tap(find.text('Cài đặt'));
          await tester.pumpAndSettle();

          expect(prefs.getString(AppConstants.prefActiveScaleId), isNull);
          expect(find.text('Chưa chọn thang điểm trường'), findsOneWidget);

          // Tap HUTECH preset chip
          final hutechChip = find.text('HUTECH (Điều 15)');
          await tester.ensureVisible(hutechChip);
          await tester.tap(hutechChip);
          await tester.pumpAndSettle();

          expect(prefs.getString(AppConstants.prefActiveScaleId), 'hutech');
          // 3x3 Grid displays A (4.0), B+ (3.5), etc.
          expect(find.text('A (4.0)'), findsOneWidget);
          expect(find.text('8.5 – 10.0'), findsOneWidget);
        },
      );
    });

    testWidgets('Toggling 0.5 rounding switch persists in SharedPreferences',
        (WidgetTester tester) async {
      await _runExamHarness(
        tester,
        body: (prefs, db, notif) async {
          await tester.tap(find.text('Cài đặt'));
          await tester.pumpAndSettle();

          expect(prefs.getBool(AppConstants.prefRoundComponentToHalf) ?? false, isFalse);

          // Find switch in GradingScaleSection
          final switchFinder = find.byWidgetPredicate(
            (Widget widget) => widget is Switch && widget.value == false,
          );
          expect(switchFinder, findsWidgets);

          final targetSwitch = switchFinder.last;
          await tester.ensureVisible(targetSwitch);
          await tester.tap(targetSwitch);
          await tester.pumpAndSettle();

          expect(prefs.getBool(AppConstants.prefRoundComponentToHalf), isTrue);
        },
      );
    });
  });

  group('T06 Responsive & Dual Theme', () {
    testWidgets('Zero overflow at 360dp width and 1.3x text scale in Light & Dark modes',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360 * 2.0, 800 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await _runExamHarness(
        tester,
        scale: 1.3,
        body: (prefs, db, notif) async {
          final repo = ExamScheduleRepository(db);
          await repo.upsert(
            ExamSchedule(
              id: 'exam_responsive',
              subjectName: 'Kiến trúc Phần mềm Nâng cao',
              courseCode: 'ARC402',
              credits: 4,
              examDateTime: DateTime.now().add(const Duration(days: 3, hours: 2)),
              room: 'Khu E - Phòng E1.08.04',
              examType: 'Thi cuối kỳ',
              weightLabel: '50% CK',
              reminderEnabled: true,
              isCompleted: false,
              notificationIds: const <int>[],
              createdAt: DateTime.now(),
            ),
          );
          await tester.pumpAndSettle();

          // Scroll up and down to ensure zero RenderFlex overflow
          await tester.drag(
            find.byKey(const PageStorageKey<String>('exam_schedule_scroll')),
            const Offset(0, -300),
          );
          await tester.pumpAndSettle();

          // Switch to Settings sub-tab and toggle Dark Mode
          await tester.ensureVisible(find.text('Cài đặt'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Cài đặt'));
          await tester.pumpAndSettle();

          await tester.ensureVisible(find.text('Tối'));
          await tester.tap(find.text('Tối'));
          await tester.pumpAndSettle();

          await tester.drag(
            find.byKey(const PageStorageKey<String>('exam_schedule_scroll')),
            const Offset(0, -300),
          );
          await tester.pumpAndSettle();
        },
      );
    });
  });
}
