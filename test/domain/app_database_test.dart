import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flexgpa/core/theme/theme_provider.dart';
import 'package:flexgpa/data/database/app_database.dart';
import 'package:flexgpa/data/preferences/app_settings_repository.dart';
import 'package:flexgpa/data/repositories/exam_schedule_repository.dart';
import 'package:flexgpa/data/repositories/grading_scale_repository.dart';
import 'package:flexgpa/data/repositories/retake_course_repository.dart';
import 'package:flexgpa/data/repositories/term_course_repository.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/models/exam_schedule.dart';
import 'package:flexgpa/domain/models/exam_target_insight.dart';
import 'package:flexgpa/domain/models/grade_tier.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/quick_profile.dart';
import 'package:flexgpa/domain/models/retake_course.dart';
import 'package:flexgpa/domain/models/term_course.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AppDatabase (Drift in-memory) & Repositories CRUD', () {
    late AppDatabase db;
    late GradingScaleRepository scaleRepo;
    late TermCourseRepository termRepo;
    late RetakeCourseRepository retakeRepo;
    late ExamScheduleRepository examRepo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      scaleRepo = GradingScaleRepository(db);
      termRepo = TermCourseRepository(db);
      retakeRepo = RetakeCourseRepository(db);
      examRepo = ExamScheduleRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('GradingScaleRepository saves, watches, updates, and deletes custom scale with cascade', () async {
      expect(await scaleRepo.getCustomScale(), isNull);

      final List<GradingScale?> emissions = <GradingScale?>[];
      final sub = scaleRepo.watchCustomScale().listen(emissions.add);

      final GradingScale custom = PresetGradingScales.createCustomTemplate(
        basePreset: PresetGradingScales.standardPlus,
      ).copyWith(name: 'Thang điểm Trường ABC', defaultProcessWeight: 0.3, roundToHalf: true);

      await scaleRepo.saveCustomScale(custom);
      await pumpEventQueue();

      final GradingScale? loaded = await scaleRepo.getCustomScale();
      expect(loaded, isNotNull);
      expect(loaded!.name, 'Thang điểm Trường ABC');
      expect(loaded.defaultProcessWeight, 0.3);
      expect(loaded.roundToHalf, isTrue);
      expect(loaded.tiers.length, custom.tiers.length);
      expect(loaded.tiers.first.letter, 'A');

      // Update tier and verify replacement without stale rows
      final GradingScale updated = loaded.copyWith(
        tiers: <GradeTier>[
          ...loaded.tiers.take(loaded.tiers.length - 1),
          loaded.tiers.last.copyWith(classificationLabel: 'Không đạt'),
        ],
      );
      await scaleRepo.saveCustomScale(updated);
      final GradingScale? reloaded = await scaleRepo.getCustomScale();
      expect(reloaded!.tiers.length, custom.tiers.length);
      expect(reloaded.tiers.last.classificationLabel, 'Không đạt');

      await scaleRepo.deleteCustomScale();
      expect(await scaleRepo.getCustomScale(), isNull);
      final List<CustomGradeTierRow> remainingTiers =
          await db.select(db.customGradeTiers).get();
      expect(remainingTiers, isEmpty);

      expect(emissions.whereType<GradingScale>().isNotEmpty, isTrue);
      await sub.cancel();
    });

    test('TermCourseRepository supports upsert, stream watch, bulk settings update, and delete', () async {
      final DateTime t0 = DateTime(2026, 11, 20, 9, 0);
      final TermCourse course = TermCourse(
        id: 'tc-1',
        name: 'Lập trình di động',
        courseCode: 'CNT302',
        credits: 3,
        inputMode: CourseInputMode.component,
        processScore: 8.5,
        finalScore: 7.5,
        processWeight: 0.5,
        finalWeight: 0.5,
        applyHalfRounding: true,
        sortOrder: 0,
        updatedAt: t0,
      );

      final List<List<TermCourse>> streamUpdates = <List<TermCourse>>[];
      final sub = termRepo.watchAll().listen(streamUpdates.add);

      await termRepo.upsert(course);
      await pumpEventQueue();

      List<TermCourse> all = await termRepo.getAll();
      expect(all.length, 1);
      expect(all.first, course);

      await termRepo.applySettingsToAll(
        processWeight: 0.4,
        finalWeight: 0.6,
        applyHalfRounding: false,
      );
      all = await termRepo.getAll();
      expect(all.first.processWeight, 0.4);
      expect(all.first.finalWeight, 0.6);
      expect(all.first.applyHalfRounding, isFalse);

      await termRepo.deleteById('tc-1');
      expect(await termRepo.getAll(), isEmpty);
      expect(streamUpdates.length, greaterThanOrEqualTo(2));

      await sub.cancel();
    });

    test('RetakeCourseRepository supports CRUD and togglePlanned', () async {
      final DateTime t0 = DateTime(2026, 11, 20, 10, 0);
      final RetakeCourse retake = RetakeCourse(
        id: 'rt-1',
        name: 'Cấu trúc dữ liệu & Giải thuật',
        courseCode: 'CNT104',
        credits: 4,
        currentScore10: 4.5,
        currentLetter: 'D',
        currentGpa4: 1.0,
        targetLetter: 'B+',
        targetGpa4: 3.5,
        isPlanned: false,
        updatedAt: t0,
      );

      await retakeRepo.upsert(retake);
      List<RetakeCourse> list = await retakeRepo.getAll();
      expect(list.length, 1);
      expect(list.first.isPlanned, isFalse);

      await retakeRepo.togglePlanned('rt-1', true);
      list = await retakeRepo.getAll();
      expect(list.first.isPlanned, isTrue);

      await retakeRepo.deleteById('rt-1');
      expect(await retakeRepo.getAll(), isEmpty);
    });

    test('ExamScheduleRepository supports CRUD, ordering, completion, and notificationIdsJson', () async {
      final DateTime created = DateTime(2026, 11, 20, 8, 0);
      final ExamSchedule laterExam = ExamSchedule(
        id: 'ex-2',
        subjectName: 'Bảo mật thông tin',
        courseCode: 'SEC201',
        credits: 3,
        examDateTime: DateTime(2026, 12, 5, 13, 30),
        room: 'B.04.02',
        examType: 'Thi cuối kỳ',
        weightLabel: 'Trọng số 50% CK',
        reminderEnabled: true,
        notificationIds: const <int>[101, 102, 103],
        createdAt: created,
      );
      final ExamSchedule soonerExam = ExamSchedule(
        id: 'ex-1',
        subjectName: 'Lập trình di động',
        courseCode: 'CNT302',
        credits: 3,
        examDateTime: DateTime(2026, 11, 25, 7, 30),
        room: 'Khu E - Phòng E1.08.04',
        examType: 'Báo cáo Đồ án',
        weightLabel: 'Báo cáo Đồ án & Demo App',
        reminderEnabled: true,
        notificationIds: const <int>[201, 202],
        createdAt: created,
      );

      await examRepo.upsert(laterExam);
      await examRepo.upsert(soonerExam);

      // Should order ascending by examDateTime
      List<ExamSchedule> exams = await examRepo.getAll();
      expect(exams.map((ExamSchedule e) => e.id).toList(), <String>[
        'ex-1',
        'ex-2',
      ]);
      expect(exams.first.notificationIds, <int>[201, 202]);

      await examRepo.markCompleted('ex-1', true);
      await examRepo.updateReminderState(
        id: 'ex-1',
        reminderEnabled: false,
        notificationIds: const <int>[],
      );

      exams = await examRepo.getAll();
      expect(exams.first.isCompleted, isTrue);
      expect(exams.first.reminderEnabled, isFalse);
      expect(exams.first.notificationIds, isEmpty);

      await examRepo.deleteById('ex-1');
      await examRepo.deleteById('ex-2');
      expect(await examRepo.getAll(), isEmpty);
    });

    test('ExamScheduleRepository persists linkedCourseId, targetTierLetter, and studyChecklist with corrupted JSON fallback', () async {
      final ExamSchedule linked = ExamSchedule(
        id: 'ex-link-1',
        subjectName: 'Hệ điều hành',
        courseCode: 'OS201',
        credits: 3,
        examDateTime: DateTime(2026, 12, 12, 9, 0),
        room: 'E1.05.01',
        examType: 'Thi cuối kỳ',
        weightLabel: '50% CK',
        linkedCourseId: 'tc-os',
        targetTierLetter: 'A',
        studyChecklist: const <ExamChecklistItem>[
          ExamChecklistItem(id: 'chk-1', title: 'Ôn tiến trình', isDone: true),
          ExamChecklistItem(id: 'chk-2', title: 'Ôn bộ nhớ ảo', isDone: false),
        ],
        createdAt: DateTime(2026, 11, 20),
      );

      await examRepo.upsert(linked);
      List<ExamSchedule> all = await examRepo.getAll();
      expect(all.length, 1);
      expect(all.first.linkedCourseId, 'tc-os');
      expect(all.first.targetTierLetter, 'A');
      expect(all.first.studyChecklist.length, 2);
      expect(all.first.completedChecklistCount, 1);

      await examRepo.updateTargetTier(id: 'ex-link-1', targetTierLetter: 'B+');
      await examRepo.updateStudyChecklist(
        id: 'ex-link-1',
        items: const <ExamChecklistItem>[
          ExamChecklistItem(id: 'chk-1', title: 'Ôn tiến trình', isDone: true),
          ExamChecklistItem(id: 'chk-2', title: 'Ôn bộ nhớ ảo', isDone: true),
        ],
      );

      all = await examRepo.getAll();
      expect(all.first.targetTierLetter, 'B+');
      expect(all.first.completedChecklistCount, 2);

      // Corrupt JSON directly in SQLite -> should safely fall back to empty checklist
      await db.customUpdate(
        'UPDATE exam_schedules SET study_checklist_json = ? WHERE id = ?',
        variables: <Variable<Object>>[
          Variable.withString('{not-valid-json'),
          Variable.withString('ex-link-1'),
        ],
      );
      all = await examRepo.getAll();
      expect(all.first.studyChecklist, isEmpty);
    });

    test('AppDatabase migrates seamlessly from schema v1 to v2 preserving existing exam rows', () async {
      final NativeDatabase executor = NativeDatabase.memory(
        setup: (rawDb) {
          // Simulate an existing v1.0.0 user database before Drift opens it.
          rawDb.execute('PRAGMA user_version = 1;');
          rawDb.execute('''
            CREATE TABLE exam_schedules (
              id TEXT NOT NULL PRIMARY KEY,
              subject_name TEXT NOT NULL,
              course_code TEXT,
              credits INTEGER,
              exam_date_time INTEGER NOT NULL,
              room TEXT NOT NULL,
              exam_type TEXT NOT NULL,
              weight_label TEXT NOT NULL,
              reminder_enabled INTEGER NOT NULL DEFAULT 1,
              is_completed INTEGER NOT NULL DEFAULT 0,
              notification_ids_json TEXT NOT NULL DEFAULT '[]',
              created_at INTEGER NOT NULL
            );
          ''');
          rawDb.execute('''
            INSERT INTO exam_schedules (
              id, subject_name, course_code, credits, exam_date_time,
              room, exam_type, weight_label, reminder_enabled,
              is_completed, notification_ids_json, created_at
            ) VALUES (
              'legacy-1', 'Mạng máy tính', 'NET101', 3, 1796800000,
              'B1.02.03', 'Thi cuối kỳ', '50% CK', 1, 0, '[10,11]', 1795000000
            );
          ''');
        },
      );

      final AppDatabase migratedDb = AppDatabase(executor);
      addTearDown(migratedDb.close);

      final ExamScheduleRepository migratedRepo = ExamScheduleRepository(
        migratedDb,
      );
      final List<ExamSchedule> rows = await migratedRepo.getAll();
      expect(rows.length, 1);
      expect(rows.first.id, 'legacy-1');
      expect(rows.first.subjectName, 'Mạng máy tính');
      expect(rows.first.linkedCourseId, isNull);
      expect(rows.first.targetTierLetter, isNull);
      expect(rows.first.studyChecklist, isEmpty);
    });
  });

  group('AppSettingsRepository & Riverpod grading providers', () {
    test('defaults have activeScaleId == null, no fallback to HUTECH, and persist selection', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final AppDatabase memDb = AppDatabase(NativeDatabase.memory());

      final ProviderContainer container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(memDb),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await memDb.close();
      });

      // Rule #1 invariant: null scale on first launch, blank university name
      expect(container.read(activeScaleIdProvider), isNull);
      expect(container.read(activeGradingScaleProvider), isNull);
      expect(container.read(gradingSettingsProvider).roundComponentToHalf, isFalse);
      expect(container.read(gradingSettingsProvider).defaultProcessWeight, isNull);
      expect(container.read(gradingSettingsProvider).hasCompletedQuickSetup, isFalse);
      expect(container.read(quickProfileProvider).universityDisplayName, '');

      // User explicitly selects a preset (e.g., standardPlus)
      await container
          .read(gradingSettingsProvider.notifier)
          .selectScale(PresetGradingScales.standardPlus);

      expect(
        container.read(activeScaleIdProvider),
        PresetGradingScales.standardPlusId,
      );
      expect(
        container.read(activeGradingScaleProvider)?.id,
        PresetGradingScales.standardPlusId,
      );
      expect(
        container.read(gradingSettingsProvider).defaultProcessWeight,
        PresetGradingScales.standardPlus.defaultProcessWeight,
      );
      expect(container.read(gradingSettingsProvider).hasCompletedQuickSetup, isTrue);
      expect(
        container.read(quickProfileProvider).universityDisplayName,
        PresetGradingScales.standardPlus.displayUniversityName,
      );

      // Update profile metrics and verify restoration in a fresh container (restart simulation)
      await container
          .read(quickProfileProvider.notifier)
          .updateCoreMetrics(
            totalProgramCredits: 140,
            accumulatedCredits: 90,
            currentGpa: 3.35,
            nextTermCredits: 16,
            targetGpa: 3.50,
          );

      final ProviderContainer restarted = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(memDb),
        ],
      );
      addTearDown(restarted.dispose);

      expect(
        restarted.read(activeScaleIdProvider),
        PresetGradingScales.standardPlusId,
      );
      expect(
        restarted.read(activeGradingScaleProvider)?.id,
        PresetGradingScales.standardPlusId,
      );
      final QuickProfile restoredProfile = restarted.read(quickProfileProvider);
      expect(restoredProfile.totalProgramCredits, 140);
      expect(restoredProfile.accumulatedCredits, 90);
      expect(restoredProfile.currentGpa, 3.35);
      expect(restoredProfile.nextTermCredits, 16);
      expect(restoredProfile.targetGpa, 3.50);

      // Verify selecting Preset 6 custom scale loads from Drift via activeGradingScaleProvider
      final GradingScale customScale = PresetGradingScales.createCustomTemplate(
        basePreset: PresetGradingScales.basic5,
      ).copyWith(name: 'Trường Riêng', roundToHalf: true);
      await restarted.read(gradingScaleRepositoryProvider).saveCustomScale(customScale);
      await restarted.read(gradingSettingsProvider.notifier).selectScale(customScale);

      // Listen and wait for customGradingScaleProvider StreamProvider to emit
      final sub = restarted.listen(customGradingScaleProvider, (_, _) {});
      await restarted.read(customGradingScaleProvider.future);

      final GradingScale? resolvedCustom = restarted.read(activeGradingScaleProvider);
      expect(resolvedCustom, isNotNull);
      expect(resolvedCustom!.id, PresetGradingScales.customId);
      expect(resolvedCustom.name, 'Trường Riêng');
      expect(resolvedCustom.roundToHalf, isTrue);
      expect(resolvedCustom.tiers.length, 5);
      sub.close();
    });
  });
}
