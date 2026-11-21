import 'package:drift/native.dart';
import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/app_theme.dart';
import 'package:flexgpa/core/theme/theme_provider.dart';
import 'package:flexgpa/data/database/app_database.dart';
import 'package:flexgpa/data/preferences/app_settings_repository.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/domain/models/quick_profile.dart';
import 'package:flexgpa/domain/models/retake_course.dart';
import 'package:flexgpa/domain/models/term_course.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_autofill_engine.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_models.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_payload.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_sticker_catalog.dart';
import 'package:flexgpa/features/flex_studio/presentation/flex_studio_controller.dart';
import 'package:flexgpa/features/flex_studio/presentation/flex_studio_screen.dart';
import 'package:flexgpa/features/flex_studio/presentation/widgets/subtle_brand_footer.dart';
import 'package:flexgpa/features/flex_studio/presentation/widgets/templates/gacha_quest_template.dart';
import 'package:flexgpa/features/flex_studio/presentation/widgets/templates/gpa_wrapped_template.dart';
import 'package:flexgpa/features/flex_studio/presentation/widgets/templates/receiptify_template.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('T05.1 — Studio Models, Gacha Rank & Auto-Fill Engine', () {
    test('GachaRank.fromGpa maps score ranges accurately', () {
      expect(GachaRank.fromGpa(4.00), GachaRank.ssr);
      expect(GachaRank.fromGpa(3.60), GachaRank.ssr);
      expect(GachaRank.fromGpa(3.59), GachaRank.sr);
      expect(GachaRank.fromGpa(3.20), GachaRank.sr);
      expect(GachaRank.fromGpa(3.19), GachaRank.r);
      expect(GachaRank.fromGpa(2.00), GachaRank.r);
      expect(GachaRank.fromGpa(1.99), GachaRank.n);
      expect(GachaRank.fromGpa(0.00), GachaRank.n);
    });

    test('StudioPayload variants compute representativeGpa and suggestedTemplate', () {
      const SemesterResultPayload sem = SemesterResultPayload(
        universityName: 'ĐH Khoa Học Tự Nhiên',
        semesterLabel: 'HK 2026.1',
        termGpa: 3.75,
        termCredits: 15,
        newCumulativeGpa: 3.45,
        deltaCumulativeGpa: 0.12,
        courses: [
          StudioCourseSnapshot(
            name: 'Lập trình di động',
            credits: 3,
            weightLabel: '50/50',
            score10: 9.0,
            letterGrade: 'A',
            gpa4: 4.0,
          ),
        ],
      );
      expect(sem.representativeGpa, 3.75);
      expect(sem.gachaRank, GachaRank.ssr);
      expect(sem.suggestedTemplate, StudioTemplateType.receiptify);
      expect(sem.sourceBranchLabel, 'Kết quả kỳ này');

      const RetakeCampaignPayload retake = RetakeCampaignPayload(
        universityName: '',
        semesterLabel: 'HK 2026.1',
        currentGpa: 3.10,
        projectedGpa: 3.35,
        totalDeltaGpa: 0.25,
        retakeItems: [
          StudioRetakeSnapshot(
            name: 'Cấu trúc dữ liệu',
            credits: 4,
            currentLetter: 'D',
            currentGpa4: 1.0,
            targetLetter: 'B+',
            targetGpa4: 3.5,
            deltaGpa: 0.15,
          ),
        ],
      );
      expect(retake.representativeGpa, 3.35);
      expect(retake.gachaRank, GachaRank.sr);
      expect(retake.suggestedTemplate, StudioTemplateType.gpaWrapped);
      expect(retake.sourceBranchLabel, 'Học cải thiện');

      const TargetStrategyPayload target = TargetStrategyPayload(
        universityName: 'ĐH Bách Khoa',
        semesterLabel: 'HK 2026.2',
        currentGpa: 3.00,
        targetGpa: 3.25,
        requiredTermGpa: 3.50,
        nextTermCredits: 18,
        feasibility: StrategyFeasibility.comfortable,
        recommendedPlans: [],
      );
      expect(target.representativeGpa, 3.25);
      expect(target.gachaRank, GachaRank.sr);
      expect(target.suggestedTemplate, StudioTemplateType.gachaQuest);
      expect(target.sourceBranchLabel, 'Chiến lược kỳ tới');
    });

    test('StudioAutofillEngine prioritizes Semester -> Retake -> Target without HUTECH fallback', () {
      const QuickProfile profile = QuickProfile(
        currentGpa: 3.15,
        accumulatedCredits: 85,
        totalProgramCredits: 135,
        targetGpa: 3.25,
        nextTermCredits: 18,
        semesterLabel: 'HK 2026.1',
        universityDisplayName: '',
      );
      const GradingSettings settings = GradingSettings(
        activeScaleId: null,
        roundComponentToHalf: false,
      );

      // (c) Both term courses and retake courses empty -> TargetStrategyPayload
      final StudioPayload fallbackTarget = StudioAutofillEngine.resolveFallbackPayload(
        profile: profile,
        activeScale: null,
        termCourses: const [],
        retakeCourses: const [],
        settings: settings,
      );
      expect(fallbackTarget, isA<TargetStrategyPayload>());
      // Invariant: universityName must be blank when activeScale is null
      expect(fallbackTarget.universityName, isEmpty);

      // (b) Retake candidates exist -> RetakeCampaignPayload
      final List<RetakeCourse> retakeCourses = [
        RetakeCourse(
          id: 'retake_1',
          name: 'Toán cao cấp',
          credits: 3,
          currentGpa4: 1.0,
          currentLetter: 'D',
          targetGpa4: 3.5,
          targetLetter: 'B+',
          isPlanned: true,
          updatedAt: DateTime.now(),
        ),
      ];
      final StudioPayload fallbackRetake = StudioAutofillEngine.resolveFallbackPayload(
        profile: profile,
        activeScale: null,
        termCourses: const [],
        retakeCourses: retakeCourses,
        settings: settings,
      );
      expect(fallbackRetake, isA<RetakeCampaignPayload>());
      expect((fallbackRetake as RetakeCampaignPayload).retakeItems.length, 1);

      // (a) Scored term course exists with active scale -> SemesterResultPayload
      final GradingScale scale = PresetGradingScales.hutech;
      final List<TermCourse> termCourses = [
        TermCourse(
          id: 'term_1',
          name: 'Nhập môn lập trình',
          credits: 3,
          inputMode: CourseInputMode.component,
          processScore: 8.0,
          finalScore: 9.0,
          processWeight: 0.5,
          finalWeight: 0.5,
          applyHalfRounding: false,
          sortOrder: 0,
          updatedAt: DateTime.now(),
        ),
      ];
      final StudioPayload fallbackSemester = StudioAutofillEngine.resolveFallbackPayload(
        profile: profile,
        activeScale: scale,
        termCourses: termCourses,
        retakeCourses: retakeCourses,
        settings: settings,
      );
      expect(fallbackSemester, isA<SemesterResultPayload>());
      expect((fallbackSemester as SemesterResultPayload).courses.length, 1);
    });
  });

  group('T05.3 — 15 Sticker Catalog & Auto-Suggest Engine', () {
    test('StudioStickerCatalog contains exactly 15 stickers in 3 equal categories', () {
      expect(StudioStickerCatalog.all.length, 15);
      expect(
        StudioStickerCatalog.byCategory(StickerCategory.flexRefined).length,
        5,
      );
      expect(
        StudioStickerCatalog.byCategory(StickerCategory.selfDeprecating).length,
        5,
      );
      expect(
        StudioStickerCatalog.byCategory(StickerCategory.manifestComeback).length,
        5,
      );
      expect(StudioStickerCatalog.findById('flex_scholarship'), isNotNull);
      expect(StudioStickerCatalog.findById('self_pass'), isNotNull);
      expect(StudioStickerCatalog.findById('manifest_amulet'), isNotNull);
    });

    test('suggestInitialStickers provides mood-tailored stickers for each payload', () {
      const SemesterResultPayload ssrPayload = SemesterResultPayload(
        universityName: '',
        semesterLabel: 'HK 2026.1',
        termGpa: 3.85,
        termCredits: 15,
        newCumulativeGpa: 3.50,
        deltaCumulativeGpa: 0.15,
        courses: [],
      );
      final List<PlacedSticker> ssrStickers =
          StudioStickerCatalog.suggestInitialStickers(ssrPayload);
      expect(ssrStickers.length, 2);
      expect(ssrStickers.first.stickerId, 'flex_ssr');

      const RetakeCampaignPayload retakePayload = RetakeCampaignPayload(
        universityName: '',
        semesterLabel: 'HK 2026.1',
        currentGpa: 2.80,
        projectedGpa: 3.10,
        totalDeltaGpa: 0.30,
        retakeItems: [],
      );
      final List<PlacedSticker> retakeStickers =
          StudioStickerCatalog.suggestInitialStickers(retakePayload);
      expect(retakeStickers.length, 2);
      expect(retakeStickers.first.stickerId, 'manifest_breathing');
    });
  });

  group('T05.2 & T05.4 — FlexGPA Studio UI & Gestures Tests', () {
    testWidgets('SawtoothClipper generates non-empty serrated path', (WidgetTester tester) async {
      const SawtoothClipper clipper = SawtoothClipper(toothWidth: 10, toothHeight: 6);
      final Path path = clipper.getClip(const Size(320, 480));
      expect(path, isNotNull);
      expect(clipper.shouldReclip(const SawtoothClipper(toothWidth: 10, toothHeight: 6)), isFalse);
      expect(clipper.shouldReclip(const SawtoothClipper(toothWidth: 12, toothHeight: 6)), isTrue);
    });

    testWidgets('SubtleBrandFooter renders barcode and Google Play badge', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SubtleBrandFooter(palette: StudioColorPalette.kemPastel),
          ),
        ),
      );

      expect(find.text('FlexGPA Studio'), findsOneWidget);
      expect(find.text('Google Play'), findsOneWidget);
      expect(find.text(AppConstants.studioBarcodeValue), findsOneWidget);
    });

    testWidgets('ReceiptifyTemplate toggles cumulative GPA privacy cleanly', (WidgetTester tester) async {
      const SemesterResultPayload payload = SemesterResultPayload(
        universityName: 'ĐH Bách Khoa TP.HCM',
        semesterLabel: 'HK 2026.1',
        termGpa: 3.65,
        termCredits: 15,
        newCumulativeGpa: 3.24,
        deltaCumulativeGpa: 0.09,
        courses: [
          StudioCourseSnapshot(
            name: 'Lập trình di động',
            credits: 3,
            weightLabel: '50/50',
            score10: 9.0,
            letterGrade: 'A',
            gpa4: 4.0,
          ),
        ],
      );

      // 1. Without hiding cumulative
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ReceiptifyTemplate(
              payload: payload,
              palette: StudioColorPalette.kemPastel,
              aspectRatio: StudioAspectRatio.story9_16,
              hideCumulative: false,
            ),
          ),
        ),
      );

      expect(find.text('ĐH BÁCH KHOA TP.HCM'), findsOneWidget);
      expect(find.text('3.65'), findsOneWidget);
      expect(find.text('3.24'), findsOneWidget);

      // 2. With hiding cumulative
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ReceiptifyTemplate(
              payload: payload,
              palette: StudioColorPalette.kemPastel,
              aspectRatio: StudioAspectRatio.story9_16,
              hideCumulative: true,
            ),
          ),
        ),
      );

      expect(find.text('****'), findsOneWidget);
      expect(find.text('🔒 Đã ẩn nhân phẩm'), findsOneWidget);
    });

    testWidgets('GpaWrappedTemplate and GachaQuestTemplate render without layout errors', (WidgetTester tester) async {
      const SemesterResultPayload payload = SemesterResultPayload(
        universityName: '',
        semesterLabel: 'HK 2026.1',
        termGpa: 3.80,
        termCredits: 18,
        newCumulativeGpa: 3.55,
        deltaCumulativeGpa: 0.18,
        courses: [
          StudioCourseSnapshot(
            name: 'Cơ sở dữ liệu',
            credits: 4,
            weightLabel: '50/50',
            score10: 8.5,
            letterGrade: 'A',
            gpa4: 4.0,
          ),
        ],
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: GpaWrappedTemplate(
              payload: payload,
              palette: StudioColorPalette.cyberNeon,
              aspectRatio: StudioAspectRatio.story9_16,
            ),
          ),
        ),
      );
      expect(find.text('Chiến Thần Săn Học Bổng 👑'), findsOneWidget);
      expect(find.text('3.80'), findsOneWidget);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: GachaQuestTemplate(
              payload: payload,
              palette: StudioColorPalette.obsidianGold,
              aspectRatio: StudioAspectRatio.post1_1,
            ),
          ),
        ),
      );
      expect(find.text('QUEST ACTIVE ⚔️'), findsOneWidget);
      expect(find.text('3.80'), findsOneWidget);
    });

    testWidgets('FlexStudioScreen renders complete workspace with zero overflow at 360dp narrow width', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final AppDatabase db = AppDatabase(NativeDatabase.memory());

      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      try {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              appDatabaseProvider.overrideWithValue(db),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const Scaffold(
                body: FlexStudioScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('FlexGPA Studio'), findsNWidgets(2));
        expect(find.text('9:16 Story'), findsOneWidget);
        expect(find.text('1:1 Post'), findsOneWidget);
        expect(find.text('Tải ảnh HD ⬇️'), findsOneWidget);
        expect(find.text('Chia sẻ'), findsOneWidget);

        // Verify zero overflow
        expect(tester.takeException(), isNull);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await tester.runAsync(db.close);
      }
    });

    testWidgets('FlexStudioScreen supports adding custom text sticker & switching palette', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final AppDatabase db = AppDatabase(NativeDatabase.memory());

      try {
        late WidgetRef capturedRef;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              appDatabaseProvider.overrideWithValue(db),
            ],
            child: MaterialApp(
              theme: AppTheme.dark,
              home: Scaffold(
                body: Consumer(
                  builder: (BuildContext context, WidgetRef ref, Widget? child) {
                    capturedRef = ref;
                    return const FlexStudioScreen();
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final FlexStudioController controller =
            capturedRef.read(flexStudioControllerProvider.notifier);

        // Add a custom sticker
        controller.addCustomTextSticker('Kỳ này không A búng tai');
        await tester.pumpAndSettle();
        expect(find.text('Kỳ này không A búng tai'), findsOneWidget);

        // Switch palette
        controller.setPalette(StudioColorPalette.cyberNeon);
        await tester.pumpAndSettle();
        expect(
          capturedRef.read(flexStudioControllerProvider).selectedPalette.id,
          'cyber_neon',
        );

        // Update header metadata (semesterLabel & facultyName)
        controller.updateHeaderMetadata(
          semesterLabel: 'HK 2026.3',
          facultyName: 'Khoa Công Nghệ Thông Tin',
        );
        await tester.pumpAndSettle();
        expect(
          capturedRef.read(flexStudioControllerProvider).payload.semesterLabel,
          'HK 2026.3',
        );
        expect(
          capturedRef.read(flexStudioControllerProvider).payload.facultyName,
          'Khoa Công Nghệ Thông Tin',
        );
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await tester.runAsync(db.close);
      }
    });
  });
}
