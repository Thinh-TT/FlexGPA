import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_models.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_payload.dart';
import 'package:material_ui/material_ui.dart';

/// Predefined sticker item metadata.
class StickerItem {
  const StickerItem({
    required this.id,
    required this.category,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.gradientColors,
    this.textColor = Colors.white,
  });

  final String id;
  final StickerCategory category;
  final String emoji;
  final String title;
  final String subtitle;
  final List<Color> gradientColors;
  final Color textColor;
}

/// Catalog containing exactly 15 viral stickers divided into 3 categories.
abstract final class StudioStickerCatalog {
  // ---------------------------------------------------------------------------
  // Category 1: Flex Tinh Tế (5)
  // ---------------------------------------------------------------------------
  static const StickerItem flexScholarship = StickerItem(
    id: 'flex_scholarship',
    category: StickerCategory.flexRefined,
    emoji: '👑',
    title: 'Chiến thần săn học bổng',
    subtitle: 'Học bổng trong tầm tay',
    gradientColors: [Color(0xFFF59E0B), Color(0xFFD97706)],
    textColor: Color(0xFF451A03),
  );

  static const StickerItem flexCarrying = StickerItem(
    id: 'flex_carrying',
    category: StickerCategory.flexRefined,
    emoji: '🏋️',
    title: 'Quá trình gánh còng lưng Cuối kỳ',
    subtitle: 'Hệ gánh team',
    gradientColors: [Color(0xFFEA580C), Color(0xFFC2410C)],
  );

  static const StickerItem flex40 = StickerItem(
    id: 'flex_4_0',
    category: StickerCategory.flexRefined,
    emoji: '💎',
    title: '4.0 là chân ái',
    subtitle: 'Tuyệt đỉnh học thuật',
    gradientColors: [Color(0xFF7C3AED), Color(0xFF4F46E5)],
  );

  static const StickerItem flexPressure = StickerItem(
    id: 'flex_pressure',
    category: StickerCategory.flexRefined,
    emoji: '🔥',
    title: 'Áp lực tạo kim cương',
    subtitle: 'Càng khó càng sáng',
    gradientColors: [Color(0xFFDC2626), Color(0xFFEA580C)],
  );

  static const StickerItem flexSsr = StickerItem(
    id: 'flex_ssr',
    category: StickerCategory.flexRefined,
    emoji: '✨',
    title: 'SSR Nhân phẩm cực đại',
    subtitle: 'Gacha học phần',
    gradientColors: [Color(0xFFF59E0B), Color(0xFFEC4899)],
  );

  // ---------------------------------------------------------------------------
  // Category 2: Tự Trào & Sinh Tồn (5)
  // ---------------------------------------------------------------------------
  static const StickerItem selfPass = StickerItem(
    id: 'self_pass',
    category: StickerCategory.selfDeprecating,
    emoji: '🐱',
    title: 'Qua môn là thắng đời 1-0',
    subtitle: 'Hệ tâm linh',
    gradientColors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
  );

  static const StickerItem selfLuck = StickerItem(
    id: 'self_luck',
    category: StickerCategory.selfDeprecating,
    emoji: '🎲',
    title: 'Học tài thi phận',
    subtitle: 'Tùy duyên điểm số',
    gradientColors: [Color(0xFF475569), Color(0xFF334155)],
  );

  static const StickerItem selfCryingCat = StickerItem(
    id: 'self_crying_cat',
    category: StickerCategory.selfDeprecating,
    emoji: '😿',
    title: 'Mèo khóc tràn bờ đê',
    subtitle: 'Thương phận sinh viên',
    gradientColors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
  );

  static const StickerItem selfCoffee = StickerItem(
    id: 'self_coffee',
    category: StickerCategory.selfDeprecating,
    emoji: '☕',
    title: 'Cà phê cứu vớt GPA',
    subtitle: 'Năng lượng deadline',
    gradientColors: [Color(0xFF78350F), Color(0xFF92400E)],
  );

  static const StickerItem selfAncestors = StickerItem(
    id: 'self_ancestors',
    category: StickerCategory.selfDeprecating,
    emoji: '🙏',
    title: 'Chỉ còn nước cầu cứu tổ tiên',
    subtitle: 'Tâm linh tương thông',
    gradientColors: [Color(0xFFD97706), Color(0xFFB45309)],
  );

  // ---------------------------------------------------------------------------
  // Category 3: Manifest & Lội Ngược Dòng (5)
  // ---------------------------------------------------------------------------
  static const StickerItem manifestAmulet = StickerItem(
    id: 'manifest_amulet',
    category: StickerCategory.manifestComeback,
    emoji: '🧿',
    title: 'Bùa hộ mệnh kỳ sau full A',
    subtitle: 'Vía học bá',
    gradientColors: [Color(0xFF0D9488), Color(0xFF0F766E)],
  );

  static const StickerItem manifestBreathing = StickerItem(
    id: 'manifest_breathing',
    category: StickerCategory.manifestComeback,
    emoji: '⚡',
    title: 'Còn thở là còn gỡ',
    subtitle: 'Chưa xong chưa dừng',
    gradientColors: [Color(0xFFF97316), Color(0xFFEA580C)],
  );

  static const StickerItem manifestCleanse = StickerItem(
    id: 'manifest_cleanse',
    category: StickerCategory.manifestComeback,
    emoji: '🧹',
    title: 'Chiến dịch tẩy trắng D/D+',
    subtitle: 'Xóa vết tích D+',
    gradientColors: [Color(0xFF059669), Color(0xFF047857)],
  );

  static const StickerItem manifestGpa36 = StickerItem(
    id: 'manifest_gpa36',
    category: StickerCategory.manifestComeback,
    emoji: '🚀',
    title: 'GPA 3.60 tới đây!',
    subtitle: 'Mục tiêu bứt phá',
    gradientColors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
  );

  static const StickerItem manifestStudyMode = StickerItem(
    id: 'manifest_study_mode',
    category: StickerCategory.manifestComeback,
    emoji: '📚',
    title: 'Chế độ ôn thi bật max công suất',
    subtitle: '100% tập trung',
    gradientColors: [Color(0xFF4F46E5), Color(0xFF4338CA)],
  );

  static const List<StickerItem> all = [
    // Group 1
    flexScholarship,
    flexCarrying,
    flex40,
    flexPressure,
    flexSsr,
    // Group 2
    selfPass,
    selfLuck,
    selfCryingCat,
    selfCoffee,
    selfAncestors,
    // Group 3
    manifestAmulet,
    manifestBreathing,
    manifestCleanse,
    manifestGpa36,
    manifestStudyMode,
  ];

  static StickerItem? findById(String id) {
    for (final StickerItem item in all) {
      if (item.id == id) return item;
    }
    return null;
  }

  static List<StickerItem> byCategory(StickerCategory category) {
    return all.where((s) => s.category == category).toList(growable: false);
  }

  /// Suggests 1–2 contextual stickers based on payload source & GPA metrics.
  static List<PlacedSticker> suggestInitialStickers(StudioPayload payload) {
    switch (payload) {
      case final SemesterResultPayload sem:
        final double gpa = sem.termGpa;
        if (gpa >= 3.60) {
          return const [
            PlacedSticker(
              id: 'init_1',
              stickerId: 'flex_ssr',
              dxRatio: 0.65,
              dyRatio: 0.24,
              scale: 1.0,
              rotation: 0.08,
            ),
            PlacedSticker(
              id: 'init_2',
              stickerId: 'flex_scholarship',
              dxRatio: 0.60,
              dyRatio: 0.74,
              scale: 0.95,
              rotation: -0.05,
            ),
          ];
        } else if (gpa >= 3.20) {
          return const [
            PlacedSticker(
              id: 'init_1',
              stickerId: 'flex_carrying',
              dxRatio: 0.60,
              dyRatio: 0.24,
              scale: 1.0,
              rotation: -0.06,
            ),
            PlacedSticker(
              id: 'init_2',
              stickerId: 'flex_4_0',
              dxRatio: 0.65,
              dyRatio: 0.74,
              scale: 0.95,
              rotation: 0.06,
            ),
          ];
        } else if (gpa >= 2.00) {
          return const [
            PlacedSticker(
              id: 'init_1',
              stickerId: 'self_pass',
              dxRatio: 0.62,
              dyRatio: 0.24,
              scale: 1.0,
              rotation: 0.08,
            ),
            PlacedSticker(
              id: 'init_2',
              stickerId: 'self_coffee',
              dxRatio: 0.35,
              dyRatio: 0.75,
              scale: 0.95,
              rotation: -0.06,
            ),
          ];
        } else {
          return const [
            PlacedSticker(
              id: 'init_1',
              stickerId: 'self_crying_cat',
              dxRatio: 0.62,
              dyRatio: 0.24,
              scale: 1.0,
              rotation: 0.08,
            ),
            PlacedSticker(
              id: 'init_2',
              stickerId: 'manifest_breathing',
              dxRatio: 0.35,
              dyRatio: 0.75,
              scale: 0.95,
              rotation: -0.06,
            ),
          ];
        }

      case RetakeCampaignPayload _:
        return const [
          PlacedSticker(
            id: 'init_1',
            stickerId: 'manifest_breathing',
            dxRatio: 0.62,
            dyRatio: 0.24,
            scale: 1.0,
            rotation: 0.08,
          ),
          PlacedSticker(
            id: 'init_2',
            stickerId: 'manifest_cleanse',
            dxRatio: 0.35,
            dyRatio: 0.75,
            scale: 0.95,
            rotation: -0.06,
          ),
        ];

      case final TargetStrategyPayload target:
        final bool isFeasible =
            target.feasibility != StrategyFeasibility.impossible &&
            target.feasibility != StrategyFeasibility.extreme;

        if (isFeasible) {
          return const [
            PlacedSticker(
              id: 'init_1',
              stickerId: 'manifest_gpa36',
              dxRatio: 0.62,
              dyRatio: 0.24,
              scale: 1.0,
              rotation: 0.08,
            ),
            PlacedSticker(
              id: 'init_2',
              stickerId: 'manifest_study_mode',
              dxRatio: 0.35,
              dyRatio: 0.75,
              scale: 0.95,
              rotation: -0.06,
            ),
          ];
        } else {
          return const [
            PlacedSticker(
              id: 'init_1',
              stickerId: 'manifest_amulet',
              dxRatio: 0.62,
              dyRatio: 0.24,
              scale: 1.0,
              rotation: 0.08,
            ),
            PlacedSticker(
              id: 'init_2',
              stickerId: 'self_ancestors',
              dxRatio: 0.60,
              dyRatio: 0.75,
              scale: 0.95,
              rotation: -0.06,
            ),
          ];
        }
    }
  }
}
