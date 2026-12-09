import 'package:drift/native.dart';
import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/theme_provider.dart';
import 'package:flexgpa/core/widgets/screen_help_sheet.dart';
import 'package:flexgpa/data/database/app_database.dart';
import 'package:flexgpa/data/repositories/grading_scale_repository.dart';
import 'package:flexgpa/domain/engines/preset_grading_scales.dart';
import 'package:flexgpa/domain/models/grading_scale.dart';
import 'package:flexgpa/features/grading_scale/presentation/custom_scale_editor_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('T06.5 — Custom Scale Editor Sheet Unit & Widget Tests', () {
    testWidgets(
      'CustomScaleEditorSheet clones preset, auto-chains tiers, validates, and saves to Drift',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        final AppDatabase db = AppDatabase(NativeDatabase.memory());

        try {
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                sharedPreferencesProvider.overrideWithValue(prefs),
                appDatabaseProvider.overrideWithValue(db),
              ],
              child: const MaterialApp(
                home: Scaffold(
                  body: CustomScaleEditorSheet(),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('⚙️ Thiết Lập Thang Điểm Tùy Chỉnh'), findsOneWidget);
          expect(find.text('Danh Sách Bậc Điểm (8 bậc)'), findsOneWidget);

          // Open contextual (?) help sheet inside CustomScaleEditorSheet
          await tester.tap(find.byType(ScreenHelpButton));
          await tester.pumpAndSettle();
          expect(find.text('Thiết lập thang điểm tùy chỉnh'), findsOneWidget);
          await tester.tap(find.text('Đã hiểu'));
          await tester.pumpAndSettle();

          // Clone from HUTECH preset
          final hutechChip = find.text('HUTECH (Điều 15)');
          await tester.ensureVisible(hutechChip);
          await tester.tap(hutechChip);
          await tester.pumpAndSettle();

          expect(find.text('Danh Sách Bậc Điểm (9 bậc)'), findsOneWidget);

          // Tap "Tự nối khoảng" button
          await tester.tap(find.text('Tự nối khoảng'));
          await tester.pumpAndSettle();

          // Change custom scale name
          final nameField = find.widgetWithText(
            TextField,
            'Tên thang điểm / Trường của bạn',
          );
          await tester.enterText(nameField, 'ĐH Công Nghệ Thông Tin');

          // Save & apply
          final saveBtn = find.text('Lưu & Áp Dụng Thang Điểm');
          await tester.ensureVisible(saveBtn);
          await tester.tap(saveBtn);
          await tester.pumpAndSettle();

          // Verify saved in Drift
          final repo = GradingScaleRepository(db);
          final GradingScale? saved = await repo.getCustomScale();
          expect(saved, isNotNull);
          expect(saved!.name, 'ĐH Công Nghệ Thông Tin');
          expect(saved.tiers.length, 9);

          // Verify active scale in SharedPreferences is 'custom'
          expect(
            prefs.getString(AppConstants.prefActiveScaleId),
            PresetGradingScales.customId,
          );
        } finally {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
          await tester.runAsync(db.close);
        }
      },
    );
  });
}
