import 'dart:async';

import 'package:drift/native.dart';
import 'package:flexgpa/app.dart';
import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/theme_provider.dart';
import 'package:flexgpa/data/database/app_database.dart';
import 'package:flexgpa/data/repositories/exam_schedule_repository.dart';
import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/features/exam_schedule/data/notification_service.dart';
import 'package:flexgpa/features/home_widget/data/home_widget_sync_service.dart';
import 'package:flexgpa/features/home_widget/domain/home_widget_snapshot.dart';
import 'package:flexgpa/features/onboarding/presentation/splash_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeHomeWidgetSyncService extends HomeWidgetSyncService {
  _FakeHomeWidgetSyncService();

  final List<HomeWidgetSnapshot> syncedSnapshots = <HomeWidgetSnapshot>[];
  final StreamController<Uri?> clickController =
      StreamController<Uri?>.broadcast();

  @override
  Future<void> syncSnapshot(HomeWidgetSnapshot snapshot) async {
    syncedSnapshots.add(snapshot);
  }

  @override
  Future<bool> isPinSupported() async => true;

  @override
  Future<bool> requestPinWidget() async => true;

  @override
  Future<Uri?> getInitialLaunchUri() async => null;

  @override
  Stream<Uri?> get widgetClickedStream => clickController.stream;
}

class _NoOpNotificationService extends NotificationService {
  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => true;
}

void main() {
  testWidgets(
    'HomeWidgetSyncObserver syncs exam additions and routes widget click URI to Tab 4',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        AppConstants.prefHasCompletedQuickSetup: true,
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final AppDatabase db = AppDatabase(NativeDatabase.memory());
      final _FakeHomeWidgetSyncService fakeSync = _FakeHomeWidgetSyncService();

      try {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              appDatabaseProvider.overrideWithValue(db),
              notificationServiceProvider.overrideWithValue(
                _NoOpNotificationService(),
              ),
              homeWidgetSyncServiceProvider.overrideWithValue(fakeSync),
              splashDurationProvider.overrideWithValue(
                const Duration(milliseconds: 500),
              ),
            ],
            child: const FlexGpaApp(),
          ),
        );
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pumpAndSettle();

        // Initial empty sync happened
        expect(fakeSync.syncedSnapshots, isNotEmpty);
        expect(fakeSync.syncedSnapshots.last.state, HomeWidgetState.empty);

        // Insert an upcoming exam -> observer debounces 250ms and syncs upcoming state
        await tester.runAsync(() async {
          await ExamScheduleRepository(db).upsert(
            ExamSchedule(
              id: 'w-exam-1',
              subjectName: 'Trí tuệ Nhân tạo',
              examDateTime: DateTime.now().add(const Duration(days: 4)),
              room: 'E1.09.01',
              examType: 'Thi cuối kỳ',
              weightLabel: '50% CK',
              createdAt: DateTime.now(),
            ),
          );
        });
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        expect(fakeSync.syncedSnapshots.last.state, HomeWidgetState.upcoming);
        expect(fakeSync.syncedSnapshots.last.subjectName, 'Trí tuệ Nhân tạo');

        // Simulate user tapping the Home Screen Widget -> navigates straight to Tab 4
        fakeSync.clickController.add(Uri.parse(HomeWidgetKeys.launchExamsUri));
        await tester.pumpAndSettle();

        expect(find.text('CÒN LẠI TRƯỚC GIỜ G'), findsOneWidget);
        expect(find.text('Trí tuệ Nhân tạo'), findsWidgets);
      } finally {
        await fakeSync.clickController.close();
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await tester.runAsync(db.close);
      }
    },
  );
}
