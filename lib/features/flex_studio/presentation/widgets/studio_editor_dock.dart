import 'dart:math' as math;
import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/core/theme/flex_theme_extension.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_models.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_sticker_catalog.dart';
import 'package:flexgpa/features/flex_studio/presentation/flex_studio_controller.dart';
import 'package:material_ui/material_ui.dart';

enum _EditorTab { meme, color, text }

/// Bottom dock for template selection, 15 viral stickers, 6 palettes, custom text, and export buttons.
class StudioEditorDock extends StatefulWidget {
  const StudioEditorDock({
    super.key,
    required this.viewState,
    required this.controller,
    required this.onDownload,
    required this.onShare,
  });

  final StudioViewState viewState;
  final FlexStudioController controller;
  final VoidCallback onDownload;
  final VoidCallback onShare;

  @override
  State<StudioEditorDock> createState() => StudioEditorDockState();
}

class StudioEditorDockState extends State<StudioEditorDock> {
  _EditorTab _currentTab = _EditorTab.meme;
  StickerCategory? _selectedCategory;
  final TextEditingController _customTextController = TextEditingController();
  late final TextEditingController _semesterController;
  late final TextEditingController _facultyController;
  bool _customTextIsDark = false;

  @override
  void initState() {
    super.initState();
    _semesterController = TextEditingController(
      text: widget.viewState.payload.semesterLabel,
    );
    _facultyController = TextEditingController(
      text: widget.viewState.payload.facultyName,
    );
  }

  @override
  void didUpdateWidget(covariant StudioEditorDock oldWidget) {
    super.didUpdateWidget(oldWidget);
    final String newSem = widget.viewState.payload.semesterLabel;
    if (newSem != oldWidget.viewState.payload.semesterLabel &&
        _semesterController.text != newSem) {
      _semesterController.text = newSem;
    }
    final String newFac = widget.viewState.payload.facultyName;
    if (newFac != oldWidget.viewState.payload.facultyName &&
        _facultyController.text != newFac) {
      _facultyController.text = newFac;
    }
  }

  void switchToTab(int tabIndex) {
    if (tabIndex == 1) {
      setState(() => _currentTab = _EditorTab.color);
    }
  }

  @override
  void dispose() {
    _customTextController.dispose();
    _semesterController.dispose();
    _facultyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final FlexThemeExtension flex = context.flexTheme;

    final PlacedSticker? activeSticker = widget.viewState.selectedSticker;

    return Container(
      decoration: BoxDecoration(
        color: flex.cardSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(top: BorderSide(color: flex.cardBorder, width: 1)),
      ),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. TEMPLATE SELECTOR CAROUSEL
          _buildTemplateCarousel(scheme, flex),
          const SizedBox(height: 8),

          // 2. TOOL CATEGORY TABS (Meme / Màu / Chữ)
          _buildToolTabs(scheme, flex),
          const SizedBox(height: 8),

          // 3. TOOL CONTENT BODY
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _buildTabContent(activeSticker, scheme, flex),
          ),
          const SizedBox(height: 10),

          // 4. ACTION BUTTONS: SHARE + DOWNLOAD HD
          Row(
            children: [
              // Outbound Share Button
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  side: BorderSide(color: flex.borderStrong, width: 1),
                ),
                icon: const Icon(Icons.share_rounded, size: 16),
                label: const Text(
                  'Chia sẻ',
                  style: TextStyle(
                    fontFamily: AppConstants.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onPressed: widget.viewState.isExporting ? null : widget.onShare,
              ),
              const SizedBox(width: 8),

              // Master HD Download Button (Editorial Terracotta CTA)
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: flex.actionColor,
                      foregroundColor: flex.onActionColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: widget.viewState.isExporting
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                flex.onActionColor,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.download_rounded,
                            size: 18,
                            color: flex.onActionColor,
                          ),
                    label: Text(
                      widget.viewState.isExporting
                          ? 'Đang xuất HD...'
                          : 'Tải ảnh HD',
                      style: TextStyle(
                        fontFamily: AppConstants.fontFamily,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: flex.onActionColor,
                      ),
                    ),
                    onPressed: widget.viewState.isExporting
                        ? null
                        : widget.onDownload,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTemplateCarousel(ColorScheme scheme, FlexThemeExtension flex) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: StudioTemplateType.values.map((StudioTemplateType t) {
          final bool isSelected = widget.viewState.selectedTemplate == t;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => widget.controller.setTemplate(t),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? scheme.primary : flex.subtleSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? scheme.primary : flex.cardBorder,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(t.emoji, style: const TextStyle(fontSize: 13)),
                    const SizedBox(width: 5),
                    Text(
                      t.label,
                      style: TextStyle(
                        fontFamily: AppConstants.fontFamily,
                        fontSize: 11,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: isSelected
                            ? scheme.onPrimary
                            : scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildToolTabs(ColorScheme scheme, FlexThemeExtension flex) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: flex.subtleSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: flex.cardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTabPill('🔥 Meme', _EditorTab.meme, scheme, flex),
          ),
          Expanded(
            child: _buildTabPill('🎨 Màu', _EditorTab.color, scheme, flex),
          ),
          Expanded(
            child: _buildTabPill('✏️ Chữ', _EditorTab.text, scheme, flex),
          ),
        ],
      ),
    );
  }

  Widget _buildTabPill(
    String label,
    _EditorTab tab,
    ColorScheme scheme,
    FlexThemeExtension flex,
  ) {
    final bool isSelected = _currentTab == tab;
    return GestureDetector(
      onTap: () => setState(() => _currentTab = tab),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? flex.cardSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          border: isSelected ? Border.all(color: flex.cardBorder) : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppConstants.fontFamily,
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              color: isSelected ? scheme.primary : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(
    PlacedSticker? activeSticker,
    ColorScheme scheme,
    FlexThemeExtension flex,
  ) {
    switch (_currentTab) {
      case _EditorTab.meme:
        return _buildMemeTab(activeSticker, scheme, flex);
      case _EditorTab.color:
        return _buildColorTab(scheme, flex);
      case _EditorTab.text:
        return _buildTextTab(scheme, flex);
    }
  }

  Widget _buildMemeTab(
    PlacedSticker? activeSticker,
    ColorScheme scheme,
    FlexThemeExtension flex,
  ) {
    final List<StickerItem> stickers = _selectedCategory == null
        ? StudioStickerCatalog.all
        : StudioStickerCatalog.byCategory(_selectedCategory!);

    return Column(
      key: const ValueKey('tab_meme'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Category Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildCategoryFilterChip(null, 'Tất cả (15)', scheme, flex),
              const SizedBox(width: 5),
              _buildCategoryFilterChip(
                StickerCategory.flexRefined,
                '👑 Flex Tinh Tế',
                scheme,
                flex,
              ),
              const SizedBox(width: 5),
              _buildCategoryFilterChip(
                StickerCategory.selfDeprecating,
                '🐱 Tự Trào',
                scheme,
                flex,
              ),
              const SizedBox(width: 5),
              _buildCategoryFilterChip(
                StickerCategory.manifestComeback,
                '🧿 Manifest',
                scheme,
                flex,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Sticker Shelf (tap to add)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: stickers.map((StickerItem item) {
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: GestureDetector(
                  onTap: () {
                    widget.controller.addSticker(item.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Đã dán: ${item.title}!'),
                        duration: const Duration(milliseconds: 800),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: item.gradientColors),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(item.emoji, style: const TextStyle(fontSize: 12)),
                        const SizedBox(width: 4),
                        Text(
                          item.title,
                          style: TextStyle(
                            fontFamily: AppConstants.fontFamily,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: item.textColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        // If a sticker is currently active, show 1-hand scale & rotation sliders
        if (activeSticker != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: flex.subtleSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: scheme.primary.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.zoom_in_rounded, size: 16),
                Expanded(
                  child: Slider(
                    value: activeSticker.scale,
                    min: 0.5,
                    max: 2.2,
                    activeColor: scheme.primary,
                    onChanged: (val) {
                      widget.controller.updateSticker(
                        activeSticker.copyWith(scale: val),
                      );
                    },
                  ),
                ),
                const Icon(Icons.rotate_right_rounded, size: 16),
                Expanded(
                  child: Slider(
                    value: activeSticker.rotation,
                    min: -math.pi,
                    max: math.pi,
                    activeColor: scheme.primary,
                    onChanged: (val) {
                      widget.controller.updateSticker(
                        activeSticker.copyWith(rotation: val),
                      );
                    },
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 16,
                    color: flex.gradeDangerColor,
                  ),
                  onPressed: () {
                    widget.controller.deleteSticker(activeSticker.id);
                  },
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCategoryFilterChip(
    StickerCategory? cat,
    String label,
    ColorScheme scheme,
    FlexThemeExtension flex,
  ) {
    final bool isSelected = _selectedCategory == cat;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = cat),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
        decoration: BoxDecoration(
          color: isSelected
              ? scheme.primaryContainer
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? scheme.primary : flex.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: AppConstants.fontFamily,
            fontSize: 9.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected ? scheme.primary : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildColorTab(ColorScheme scheme, FlexThemeExtension flex) {
    return SingleChildScrollView(
      key: const ValueKey('tab_color'),
      scrollDirection: Axis.horizontal,
      child: Row(
        children: StudioColorPalette.all.map((StudioColorPalette p) {
          final bool isSelected = widget.viewState.selectedPalette.id == p.id;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => widget.controller.setPalette(p),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: p.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? scheme.primary : flex.cardBorder,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: p.accentPrimary,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      p.name,
                      style: TextStyle(
                        fontFamily: AppConstants.fontFamily,
                        fontSize: 10.5,
                        fontWeight:
                            isSelected ? FontWeight.w800 : FontWeight.w600,
                        color: p.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTextTab(ColorScheme scheme, FlexThemeExtension flex) {
    return Column(
      key: const ValueKey('tab_text'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Row 1: Custom Text Sticker Input
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 36,
                child: TextField(
                  controller: _customTextController,
                  style: const TextStyle(
                    fontFamily: AppConstants.fontFamily,
                    fontSize: 11.5,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Nhập caption (vd: Kỳ này không A búng tai)',
                    hintStyle: TextStyle(
                      fontFamily: AppConstants.fontFamily,
                      fontSize: 10.5,
                      color: scheme.onSurfaceVariant,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: flex.cardBorder),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            // Light / Dark style toggle
            IconButton(
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              padding: EdgeInsets.zero,
              icon: Text(
                _customTextIsDark ? '🌙' : '☀️',
                style: const TextStyle(fontSize: 15),
              ),
              tooltip: 'Style nền sáng / tối',
              onPressed: () {
                setState(() => _customTextIsDark = !_customTextIsDark);
              },
            ),
            const SizedBox(width: 4),
            // Add button
            SizedBox(
              height: 36,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: scheme.primary,
                  foregroundColor: scheme.onPrimary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                onPressed: () {
                  final String text = _customTextController.text.trim();
                  if (text.isNotEmpty) {
                    widget.controller.addCustomTextSticker(
                      text,
                      isDark: _customTextIsDark,
                    );
                    _customTextController.clear();
                  }
                },
                child: const Text(
                  'Dán',
                  style: TextStyle(
                    fontFamily: AppConstants.fontFamily,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Row 2: Quick Card Header Editors (Semester Label & Faculty Name)
        Row(
          children: [
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 34,
                child: TextField(
                  controller: _semesterController,
                  onChanged: (String val) {
                    widget.controller.updateHeaderMetadata(
                      semesterLabel: val.trim().isEmpty
                          ? AppConstants.defaultSemesterLabel
                          : val.trim(),
                    );
                  },
                  style: const TextStyle(
                    fontFamily: AppConstants.fontFamily,
                    fontSize: 11,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Học kỳ trên thẻ',
                    labelStyle: const TextStyle(fontSize: 10),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              child: SizedBox(
                height: 34,
                child: TextField(
                  controller: _facultyController,
                  onChanged: (String val) {
                    widget.controller.updateHeaderMetadata(
                      facultyName: val.trim(),
                    );
                  },
                  style: const TextStyle(
                    fontFamily: AppConstants.fontFamily,
                    fontSize: 11,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Tên Khoa / Ngành (tùy chọn)',
                    hintText: 'VD: Khoa CNTT',
                    labelStyle: const TextStyle(fontSize: 10),
                    hintStyle: TextStyle(
                      fontSize: 10,
                      color: Colors.grey.shade500,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
