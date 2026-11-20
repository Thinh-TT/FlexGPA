import 'package:material_ui/material_ui.dart';

/// Gacha classification rank mapped from representative GPA.
enum GachaRank {
  ssr(
    label: 'SSR',
    title: 'XUẤT SẮC',
    starCount: 5,
    tagline: 'Nhân phẩm cực đại ✨',
    primaryColor: Color(0xFFF59E0B),
    gradientColors: [Color(0xFFF59E0B), Color(0xFFEC4899)],
  ),
  sr(
    label: 'SR',
    title: 'GIỎI',
    starCount: 4,
    tagline: 'Vững vàng phong độ 🌟',
    primaryColor: Color(0xFF8B5CF6),
    gradientColors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
  ),
  r(
    label: 'R',
    title: 'SINH TỒN',
    starCount: 3,
    tagline: 'Qua môn là thắng đời 1-0 ⚡',
    primaryColor: Color(0xFF06B6D4),
    gradientColors: [Color(0xFF06B6D4), Color(0xFF3B82F6)],
  ),
  n(
    label: 'N',
    title: 'BÁO ĐỘNG ĐỎ',
    starCount: 2,
    tagline: 'Còn thở là còn gỡ 🔥',
    primaryColor: Color(0xFFF97316),
    gradientColors: [Color(0xFFF97316), Color(0xFF64748B)],
  );

  const GachaRank({
    required this.label,
    required this.title,
    required this.starCount,
    required this.tagline,
    required this.primaryColor,
    required this.gradientColors,
  });

  final String label;
  final String title;
  final int starCount;
  final String tagline;
  final Color primaryColor;
  final List<Color> gradientColors;

  static GachaRank fromGpa(double gpa) {
    if (gpa >= 3.60) return GachaRank.ssr;
    if (gpa >= 3.20) return GachaRank.sr;
    if (gpa >= 2.00) return GachaRank.r;
    return GachaRank.n;
  }
}

/// The 3 core card templates in FlexGPA Studio v1.
enum StudioTemplateType {
  receiptify(
    label: 'Hóa đơn Receipt',
    emoji: '🧾',
    description: 'Hóa đơn in nhiệt có viền răng cưa xé giấy',
  ),
  gpaWrapped(
    label: 'GPA Wrapped',
    emoji: '🌈',
    description: 'Cảm hứng Spotify Wrapped với typography lớn & gradient',
  ),
  gachaQuest(
    label: 'Thẻ Gacha / Quest',
    emoji: '🃏',
    description: 'Thẻ bài RPG phân hạng SSR/SR/R/N và bảng nhiệm vụ',
  );

  const StudioTemplateType({
    required this.label,
    required this.emoji,
    required this.description,
  });

  final String label;
  final String emoji;
  final String description;
}

/// Supported export and display aspect ratios.
enum StudioAspectRatio {
  story9_16(
    label: '9:16 Story',
    ratio: 9 / 16,
    exportWidth: 1080,
    exportHeight: 1920,
    icon: Icons.stay_primary_portrait_rounded,
  ),
  post1_1(
    label: '1:1 Post',
    ratio: 1.0,
    exportWidth: 1080,
    exportHeight: 1080,
    icon: Icons.crop_square_rounded,
  );

  const StudioAspectRatio({
    required this.label,
    required this.ratio,
    required this.exportWidth,
    required this.exportHeight,
    required this.icon,
  });

  final String label;
  final double ratio;
  final int exportWidth;
  final int exportHeight;
  final IconData icon;
}

/// Color palette definition for studio cards (3 Pastel Light + 3 Cyber Dark).
class StudioColorPalette {
  const StudioColorPalette({
    required this.id,
    required this.name,
    required this.emoji,
    required this.isDark,
    required this.cardBackground,
    required this.textPrimary,
    required this.textSecondary,
    required this.accentPrimary,
    required this.accentSecondary,
    required this.dividerColor,
    required this.barcodeColor,
    required this.heroBoxBackground,
    required this.summaryBackground,
    this.cardGradient,
  });

  final String id;
  final String name;
  final String emoji;
  final bool isDark;
  final Color cardBackground;
  final Color textPrimary;
  final Color textSecondary;
  final Color accentPrimary;
  final Color accentSecondary;
  final Color dividerColor;
  final Color barcodeColor;
  final Color heroBoxBackground;
  final Color summaryBackground;
  final LinearGradient? cardGradient;

  // ---------------------------------------------------------------------------
  // 3 Light Pastel Palettes
  // ---------------------------------------------------------------------------
  static const StudioColorPalette kemPastel = StudioColorPalette(
    id: 'kem_pastel',
    name: 'Kem Pastel',
    emoji: '📜',
    isDark: false,
    cardBackground: Color(0xFFFCFBF7),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF64748B),
    accentPrimary: Color(0xFF4F46E5),
    accentSecondary: Color(0xFFD97706),
    dividerColor: Color(0xFFE2E8F0),
    barcodeColor: Color(0xFF1E293B),
    heroBoxBackground: Color(0xFFF5F3FF),
    summaryBackground: Color(0xFFF1F5F9),
  );

  static const StudioColorPalette indigoFresh = StudioColorPalette(
    id: 'indigo_fresh',
    name: 'Indigo Fresh',
    emoji: '💎',
    isDark: false,
    cardBackground: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF1E1B4B),
    textSecondary: Color(0xFF6B7280),
    accentPrimary: Color(0xFF4338CA),
    accentSecondary: Color(0xFF059669),
    dividerColor: Color(0xFFE0E7FF),
    barcodeColor: Color(0xFF1E1B4B),
    heroBoxBackground: Color(0xFFEEF2FF),
    summaryBackground: Color(0xFFF8FAFC),
  );

  static const StudioColorPalette mintPeach = StudioColorPalette(
    id: 'mint_peach',
    name: 'Mint Peach',
    emoji: '🌿',
    isDark: false,
    cardBackground: Color(0xFFF6FAF7),
    textPrimary: Color(0xFF064E3B),
    textSecondary: Color(0xFF4B5563),
    accentPrimary: Color(0xFF059669),
    accentSecondary: Color(0xFFEA580C),
    dividerColor: Color(0xFFD1FAE5),
    barcodeColor: Color(0xFF064E3B),
    heroBoxBackground: Color(0xFFECFDF5),
    summaryBackground: Color(0xFFFEF3C7),
  );

  // ---------------------------------------------------------------------------
  // 3 Dark Cyber Palettes
  // ---------------------------------------------------------------------------
  static const StudioColorPalette cyberNeon = StudioColorPalette(
    id: 'cyber_neon',
    name: 'Cyber Neon',
    emoji: '⚡',
    isDark: true,
    cardBackground: Color(0xFF0D1527),
    cardGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF0D1527), Color(0xFF161F38)],
    ),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFF94A3B8),
    accentPrimary: Color(0xFF818CF8),
    accentSecondary: Color(0xFF38BDF8),
    dividerColor: Color(0xFF1E293B),
    barcodeColor: Color(0xFFCBD5E1),
    heroBoxBackground: Color(0xFF1E293B),
    summaryBackground: Color(0xFF131D33),
  );

  static const StudioColorPalette midnightCyan = StudioColorPalette(
    id: 'midnight_cyan',
    name: 'Midnight Cyan',
    emoji: '🌌',
    isDark: true,
    cardBackground: Color(0xFF051923),
    cardGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF051923), Color(0xFF003554)],
    ),
    textPrimary: Color(0xFFE0FBFC),
    textSecondary: Color(0xFF94D2BD),
    accentPrimary: Color(0xFF00A896),
    accentSecondary: Color(0xFF02C39A),
    dividerColor: Color(0xFF0A364A),
    barcodeColor: Color(0xFFE0FBFC),
    heroBoxBackground: Color(0xFF003554),
    summaryBackground: Color(0xFF022B42),
  );

  static const StudioColorPalette obsidianGold = StudioColorPalette(
    id: 'obsidian_gold',
    name: 'Obsidian Gold',
    emoji: '👑',
    isDark: true,
    cardBackground: Color(0xFF121214),
    cardGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF18181B), Color(0xFF27272A)],
    ),
    textPrimary: Color(0xFFFAF5FF),
    textSecondary: Color(0xFFA1A1AA),
    accentPrimary: Color(0xFFFBBF24),
    accentSecondary: Color(0xFFF472B6),
    dividerColor: Color(0xFF27272A),
    barcodeColor: Color(0xFFFDE68A),
    heroBoxBackground: Color(0xFF27272A),
    summaryBackground: Color(0xFF1C1917),
  );

  static const List<StudioColorPalette> all = [
    kemPastel,
    indigoFresh,
    mintPeach,
    cyberNeon,
    midnightCyan,
    obsidianGold,
  ];

  static StudioColorPalette byId(String id) {
    return all.firstWhere(
      (p) => p.id == id,
      orElse: () => kemPastel,
    );
  }
}

/// Sticker category in the catalog.
enum StickerCategory {
  flexRefined(label: 'Flex Tinh Tế', emoji: '👑'),
  selfDeprecating(label: 'Tự Trào & Sinh Tồn', emoji: '🐱'),
  manifestComeback(label: 'Manifest & Lội Ngược Dòng', emoji: '🧿');

  const StickerCategory({
    required this.label,
    required this.emoji,
  });

  final String label;
  final String emoji;
}

/// Placed sticker state on the canvas.
class PlacedSticker {
  const PlacedSticker({
    required this.id,
    this.stickerId,
    this.customText,
    this.isDarkBadge = false,
    required this.dxRatio,
    required this.dyRatio,
    this.scale = 1.0,
    this.rotation = 0.0,
  });

  final String id;
  final String? stickerId;
  final String? customText;
  final bool isDarkBadge;
  final double dxRatio; // 0.05 to 0.95 (relative to canvas width)
  final double dyRatio; // 0.05 to 0.95 (relative to canvas height)
  final double scale; // 0.5 to 2.2
  final double rotation; // in radians

  bool get isCustomText => customText != null && customText!.isNotEmpty;

  PlacedSticker copyWith({
    String? id,
    String? stickerId,
    String? customText,
    bool? isDarkBadge,
    double? dxRatio,
    double? dyRatio,
    double? scale,
    double? rotation,
  }) {
    return PlacedSticker(
      id: id ?? this.id,
      stickerId: stickerId ?? this.stickerId,
      customText: customText ?? this.customText,
      isDarkBadge: isDarkBadge ?? this.isDarkBadge,
      dxRatio: (dxRatio ?? this.dxRatio).clamp(0.05, 0.95),
      dyRatio: (dyRatio ?? this.dyRatio).clamp(0.05, 0.95),
      scale: (scale ?? this.scale).clamp(0.5, 2.2),
      rotation: rotation ?? this.rotation,
    );
  }
}
