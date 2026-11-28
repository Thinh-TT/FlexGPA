import 'package:drift/native.dart';
import 'package:flexgpa/app.dart';
import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/theme_provider.dart';
import 'package:flexgpa/data/database/app_database.dart';
import 'package:flexgpa/data/repositories/exam_schedule_repository.dart';
import 'package:flexgpa/data/repositories/grading_scale_repository.dart';
import 'package:flexgpa/data/repositories/term_course_repository.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/term_course.dart';
import 'package:flexgpa/features/exam_schedule/data/calendar_export_service.dart';
import 'package:flexgpa/features/exam_schedule/data/notification_service.dart';
import 'package:flexgpa/features/exam_schedule/presentation/widgets/add_edit_exam_sheet.dart';
import 'package:flexgpa/features/grading_scale/presentation/custom_scale_editor_sheet.dart';
import 'package:flexgpa/features/onboarding/presentation/splash_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeNotificationService extends NotificationService {
  final List<ExamSchedule> scheduledExams = <ExamSchedule>[];
  final List<int> canceledIds = <int>[];

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<List<int>> scheduleExamReminders(ExamSchedule exam) async {
    scheduledExams.add(exam);
    return <int>[
      NotificationService.generateNotificationId(exam.id, 0),
      NotificationService.generateNotificationId(exam.id, 1),
      NotificationService.generateNotificationId(exam.id, 2),
    ];
  }

  @override
  Future<void> cancelReminders(List<int> notificationIds) async {
    canceledIds.addAll(notificationIds);
  }
}

Future<void> _runExamAndScaleRegressionHarness(
  WidgetTester tester, {
  Map<String, Object>? initialPrefs,
  double textScale = 1.0,
  Size viewport = const Size(412, 915),
  required Future<void> Function(
    SharedPreferences prefs,
    AppDatabase db,
    _FakeNotificationService notif,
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
        },
  );
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final AppDatabase db = AppDatabase(NativeDatabase.memory());
  final _FakeNotificationService notif = _FakeNotificationService();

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

    // Navigate to Tab 4 (Lịch thi)
    await tester.tap(find.text('Lịch thi'));
    await tester.pumpAndSettle();

    await body(prefs, db, notif);
  } finally {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(db.close);
  }
}

Finder _examScrollable() {
  return find.descendant(
    of: find.byKey(const PageStorageKey<String>('exam_schedule_scroll')),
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
  group('T07.1 & T07.2 — Exam Schedule, Theme & Custom Scale Regression Flow', () {
    testWidgets(
      'E2E Flow: Toggle Light <-> Dark theme -> add & complete exam updating Countdown -> switch across 5 Presets -> Custom Scale Editor validation & auto-chain save',
      (WidgetTester tester) async {
        await _runExamAndScaleRegressionHarness(
          tester,
          body: (prefs, db, notif) async {
            // 1. Add a new exam schedule -> verify Countdown Hero updates
            expect(
              find.text('Chưa có lịch thi hay hạn chót nào'),
              findsOneWidget,
            );
            await _tapVisible(tester, find.text('Thêm'));
            expect(find.byType(AddEditExamSheet), findsOneWidget);

            await tester.enterText(
              find.widgetWithText(TextFormField, 'Tên môn học / Sự kiện *'),
              'Kiểm thử Phần mềm',
            );
            await tester.enterText(
              find.widgetWithText(TextFormField, 'Mã HP (Tùy chọn)'),
              'SWT401',
            );
            await tester.enterText(
              find.widgetWithText(TextFormField, 'Phòng thi / Địa điểm'),
              'Khu E - E1.09.02',
            );
            await _tapVisible(tester, find.text('Lưu lịch thi'));

            expect(find.text('Kiểm thử Phần mềm'), findsWidgets);
            expect(find.text('CÒN LẠI TRƯỚC GIỜ G'), findsOneWidget);
            expect(notif.scheduledExams.length, 1);

            // Complete the exam -> cancels reminder & updates countdown hero
            final Finder completeBtn = find.widgetWithIcon(
              IconButton,
              Icons.radio_button_unchecked_rounded,
            );
            await _tapVisible(tester, completeBtn);
            expect(notif.canceledIds.length, 3);
            expect(
              find.text('Bạn đã hoàn thành hết lịch thi sắp tới!'),
              findsOneWidget,
            );

            // 2. Switch to "Cài đặt" sub-tab -> toggle theme & cycle through all 5 Presets
            await _tapVisible(tester, find.text('Cài đặt'));

            await _tapVisible(tester, find.text('Tối'));
            expect(prefs.getString(AppConstants.prefThemeMode), 'dark');

            await _tapVisible(tester, find.text('Hệ thống'));
            expect(prefs.getString(AppConstants.prefThemeMode), 'system');

            await _tapVisible(tester, find.text('Sáng'));
            expect(prefs.getString(AppConstants.prefThemeMode), 'light');

            expect(
              find.text('Thang Điểm Quy Đổi Theo Trường'),
              findsOneWidget,
            );
            expect(prefs.getString(AppConstants.prefActiveScaleId), isNull);

            final List<({String label, String expectedId})> presetsToVerify = [
              (label: 'HUTECH (Điều 15)', expectedId: PresetGradingScales.hutechId),
              (label: 'IUH / HUIT / VLU', expectedId: PresetGradingScales.standardPlusId),
              (label: 'HCMUTE / VNU (Có A+)', expectedId: PresetGradingScales.aPlus37Id),
              (label: 'UEH (Qua môn ≥ 5.0)', expectedId: PresetGradingScales.uehId),
              (label: 'ĐHQG-HCM / TDTU', expectedId: PresetGradingScales.basic5Id),
            ];

            for (final item in presetsToVerify) {
              await _tapVisible(tester, find.text(item.label));
              expect(
                prefs.getString(AppConstants.prefActiveScaleId),
                item.expectedId,
              );
            }

            // 4. Open Custom Scale Editor (Preset 6), trigger validation error, auto-chain & save
            await _tapVisible(tester, find.text('⚙️ Tùy chỉnh'));
            expect(find.byType(CustomScaleEditorSheet), findsOneWidget);

            // Edit top tier 'A' minScore10 from 8.5 -> 8.8 to create a gap [8.4..8.8] -> triggers validation error!
            final Finder editTierBtn = find.widgetWithIcon(
              IconButton,
              Icons.edit_outlined,
            ).first;
            await _tapVisible(tester, editTierBtn);
            await tester.enterText(
              find.widgetWithText(TextField, 'Từ (Hệ 10)'),
              '8.8',
            );
            await _tapVisible(tester, find.text('Xong'));
            expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);

            // Tap 'Tự nối khoảng' to resolve overlaps/gaps automatically
            await _tapVisible(tester, find.text('Tự nối khoảng'));
            expect(find.byIcon(Icons.error_outline_rounded), findsNothing);

            // Enter custom scale name & save
            await tester.enterText(
              find.widgetWithText(TextField, 'Tên thang điểm / Trường của bạn'),
              'ĐH Khoa Học Tự Nhiên - Custom',
            );
            await _tapVisible(tester, find.text('Lưu & Áp Dụng Thang Điểm'));

            expect(find.byType(CustomScaleEditorSheet), findsNothing);
            expect(
              prefs.getString(AppConstants.prefActiveScaleId),
              PresetGradingScales.customId,
            );
            final GradingScale? savedScale =
                await GradingScaleRepository(db).getCustomScale();
            expect(savedScale, isNotNull);
            expect(savedScale!.name, 'ĐH Khoa Học Tự Nhiên - Custom');
          },
        );
      },
    );

    testWidgets(
      'T07.2 Responsive Matrix (360x800 & 412x915, 1.0x & 1.3x, Light & Dark) and Back dismiss',
      (WidgetTester tester) async {
        for (final Size viewport in const <Size>[
          Size(360, 800),
          Size(412, 915),
        ]) {
          for (final double scale in const <double>[1.0, 1.3]) {
            await _runExamAndScaleRegressionHarness(
              tester,
              viewport: viewport,
              textScale: scale,
              body: (prefs, db, notif) async {
                expect(tester.takeException(), isNull);
                final ExamScheduleRepository repo = ExamScheduleRepository(db);
                await repo.upsert(
                  ExamSchedule(
                    id: 'exam_resp',
                    subjectName: 'An toàn Thông tin & Mật mã học',
                    courseCode: 'SEC309',
                    credits: 3,
                    examDateTime: DateTime.now().add(const Duration(days: 5)),
                    room: 'Phòng B1.04.05',
                    examType: 'Thi cuối kỳ',
                    weightLabel: '50% CK',
                    reminderEnabled: true,
                    isCompleted: false,
                    notificationIds: const <int>[],
                    createdAt: DateTime.now(),
                  ),
                );
                await tester.pumpAndSettle();
                expect(tester.takeException(), isNull);

                // Open AddEditExamSheet and dismiss via Back gesture
                await _tapVisible(tester, find.text('Thêm'));
                expect(find.byType(AddEditExamSheet), findsOneWidget);
                expect(tester.takeException(), isNull);

                Navigator.of(
                  tester.element(find.byType(AddEditExamSheet)),
                ).pop();
                await tester.pumpAndSettle();
                expect(find.byType(AddEditExamSheet), findsNothing);

                // Switch to Settings sub-tab, toggle Dark Mode, and verify GradingScaleSection
                await _tapVisible(tester, find.text('Cài đặt'));
                await _tapVisible(tester, find.text('Tối'));
                expect(tester.takeException(), isNull);

                await tester.scrollUntilVisible(
                  find.text('Làm tròn điểm thành phần đến 0.5'),
                  -250,
                  scrollable: _examScrollable(),
                );
                await tester.pumpAndSettle();
                expect(tester.takeException(), isNull);
              },
            );
          }
        }
      },
    );

    testWidgets(
      'T08 E2E Flow: Link exam from Tab 2 course -> target final score updates on Hero -> change target tier -> export calendar -> delete course safely',
      (WidgetTester tester) async {
        final List<CalendarEventPayload> exportedPayloads =
            <CalendarEventPayload>[];
        final CalendarExportService fakeCalendarService = CalendarExportService(
          nativeInsertHandler: (CalendarEventPayload payload) async {
            exportedPayloads.add(payload);
            return true;
          },
        );

        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        SharedPreferences.setMockInitialValues(<String, Object>{
          AppConstants.prefHasCompletedQuickSetup: true,
          AppConstants.prefActiveScaleId: PresetGradingScales.hutechId,
          AppConstants.prefDefaultProcessWeight: 0.5,
          AppConstants.prefRoundComponentToHalf: true,
        });
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        final AppDatabase db = AppDatabase(NativeDatabase.memory());
        final _FakeNotificationService notif = _FakeNotificationService();

        // Seed a Tab 2 course with process score 8.5 (50/50)
        final TermCourseRepository termRepo = TermCourseRepository(db);
        await termRepo.upsert(
          TermCourse(
            id: 'course-t08',
            name: 'Cấu trúc dữ liệu',
            courseCode: 'CNT104',
            credits: 4,
            inputMode: CourseInputMode.component,
            processScore: 8.5,
            processWeight: 0.5,
            finalWeight: 0.5,
            applyHalfRounding: true,
            updatedAt: DateTime.now(),
          ),
        );

        try {
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                sharedPreferencesProvider.overrideWithValue(prefs),
                appDatabaseProvider.overrideWithValue(db),
                notificationServiceProvider.overrideWithValue(notif),
                calendarExportServiceProvider.overrideWithValue(
                  fakeCalendarService,
                ),
                splashDurationProvider.overrideWithValue(Duration.zero),
              ],
              child: const FlexGpaApp(),
            ),
          );
          await tester.pumpAndSettle();

          // 1. Go to Tab 2 (Học phần), tap "Đặt lịch thi" on the seeded course
          await tester.tap(find.text('Học phần'));
          await tester.pumpAndSettle();
          expect(find.text('Đặt lịch thi'), findsOneWidget);

          await _tapVisible(tester, find.text('Đặt lịch thi'));
          expect(find.byType(AddEditExamSheet), findsOneWidget);

          // Add 3 sample checklist items & save
          await _tapVisible(tester, find.text('Tạo 3 việc mẫu'));
          await _tapVisible(tester, find.text('Lưu lịch thi'));
          expect(find.byType(AddEditExamSheet), findsNothing);

          // Badge on Tab 2 should now switch to "Xem lịch →"
          expect(find.text('Xem lịch →'), findsOneWidget);

          // 2. Tap shortcut -> jumps to Tab 4 with Hero Battle Target Banner
          await _tapVisible(tester, find.text('Xem lịch →'));
          expect(
            find.text('Cần thi CK ≥ 8.5 để đạt A (QT: 8.5)'),
            findsOneWidget,
          );
          expect(find.text('Ôn tập: 0/3 mục đã xong'), findsOneWidget);

          // 3. Switch preferred target tier from A -> B+ directly on Hero Card
          await _tapVisible(tester, find.text('Mục tiêu: A'));
          await _tapVisible(tester, find.textContaining('B+ — CK ≥ 7.5'));
          expect(
            find.text('Cần thi CK ≥ 7.5 để đạt B+ (QT: 8.5)'),
            findsOneWidget,
          );

          // 4. Tap 1-tap Calendar Export button
          await _tapVisible(tester, find.text('Thêm vào Lịch điện thoại'));
          expect(exportedPayloads.length, 1);
          expect(exportedPayloads.first.title, '[Thi] Cấu trúc dữ liệu');
          expect(
            exportedPayloads.first.description,
            contains('Cần thi CK ≥ 7.5 để đạt B+'),
          );

          // 5. Delete linked course in DB -> exam schedule remains intact & crash-free
          await tester.runAsync(() => termRepo.deleteById('course-t08'));
          await tester.pumpAndSettle();
          expect(find.text('Cấu trúc dữ liệu'), findsWidgets);
          expect(
            find.text('Cần thi CK ≥ 7.5 để đạt B+ (QT: 8.5)'),
            findsNothing,
          );
          expect(tester.takeException(), isNull);
        } finally {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
          await tester.runAsync(db.close);
        }
      },
    );
  });
}
