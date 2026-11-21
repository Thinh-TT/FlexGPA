import 'dart:math' as math;
import 'package:flexgpa/core/constants/app_constants.dart';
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
    final bool isDark = theme.brightness == Brightness.dark;

    final PlacedSticker? activeSticker = widget.viewState.selectedSticker;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerHigh : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. TEMPLATE SELECTOR CAROUSEL
          _buildTemplateCarousel(isDark),
          const SizedBox(height: 10),

          // 2. TOOL CATEGORY TABS (Meme / Màu / Chữ)
          _buildToolTabs(scheme, isDark),
          const SizedBox(height: 10),

          // 3. TOOL CONTENT BODY
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _buildTabContent(activeSticker, isDark),
          ),
          const SizedBox(height: 12),

          // 4. ACTION BUTTONS: SHARE + DOWNLOAD HD
          Row(
            children: [
              // Outbound Share Button
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  side: BorderSide(
                    color: isDark
                        ? const Color(0xFF334155)
                        : const Color(0xFFE2E8F0),
                    width: 1.5,
                  ),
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

              // Master HD Download Button
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF4F46E5),
                          Color(0xFF7C3AED),
                          Color(0xFFEC4899),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF4F46E5).withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: widget.viewState.isExporting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Icon(
                              Icons.download_rounded,
                              size: 18,
                              color: Colors.white,
                            ),
                      label: Text(
                        widget.viewState.isExporting
                            ? 'Đang xuất HD...'
                            : 'Tải ảnh HD ⬇️',
                        style: const TextStyle(
                          fontFamily: AppConstants.fontFamily,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      onPressed: widget.viewState.isExporting
                          ? null
                          : widget.onDownload,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTemplateCarousel(bool isDark) {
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
                  color: isSelected
                      ? const Color(0xFF4F46E5)
                      : (isDark
                          ? const Color(0xFF1E293B)
                          : const Color(0xFFF1F5F9)),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFF4F46E5).withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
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
                            isSelected ? FontWeight.w800 : FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : (isDark ? Colors.white70 : Colors.black87),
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

  Widget _buildToolTabs(ColorScheme scheme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTabPill('🔥 Meme', _EditorTab.meme, isDark),
          ),
          Expanded(
            child: _buildTabPill('🎨 Màu', _EditorTab.color, isDark),
          ),
          Expanded(
            child: _buildTabPill('✏️ Chữ', _EditorTab.text, isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildTabPill(String label, _EditorTab tab, bool isDark) {
    final bool isSelected = _currentTab == tab;
    return GestureDetector(
      onTap: () => setState(() => _currentTab = tab),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? const Color(0xFF334155) : Colors.white)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppConstants.fontFamily,
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected ? const Color(0xFF4F46E5) : Colors.grey.shade600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(PlacedSticker? activeSticker, bool isDark) {
    switch (_currentTab) {
      case _EditorTab.meme:
        return _buildMemeTab(activeSticker, isDark);
      case _EditorTab.color:
        return _buildColorTab(isDark);
      case _EditorTab.text:
        return _buildTextTab(isDark);
    }
  }

  Widget _buildMemeTab(PlacedSticker? activeSticker, bool isDark) {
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
              _buildCategoryFilterChip(null, 'Tất cả (15)'),
              const SizedBox(width: 5),
              _buildCategoryFilterChip(
                StickerCategory.flexRefined,
                '👑 Flex Tinh Tế',
              ),
              const SizedBox(width: 5),
              _buildCategoryFilterChip(
                StickerCategory.selfDeprecating,
                '🐱 Tự Trào',
              ),
              const SizedBox(width: 5),
              _buildCategoryFilterChip(
                StickerCategory.manifestComeback,
                '🧿 Manifest',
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
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF6366F1).withValues(alpha: 0.3),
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
                    activeColor: const Color(0xFF6366F1),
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
                    activeColor: const Color(0xFF6366F1),
                    onChanged: (val) {
                      widget.controller.updateSticker(
                        activeSticker.copyWith(rotation: val),
                      );
                    },
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.delete_outline_rounded,
                      size: 16, color: Colors.red),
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

  Widget _buildCategoryFilterChip(StickerCategory? cat, String label) {
    final bool isSelected = _selectedCategory == cat;
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = cat),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF6366F1).withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF6366F1)
                : Colors.grey.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: AppConstants.fontFamily,
            fontSize: 9.5,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? const Color(0xFF4F46E5) : Colors.grey.shade600,
          ),
        ),
      ),
    );
  }

  Widget _buildColorTab(bool isDark) {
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
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF4F46E5)
                        : (isDark
                            ? const Color(0xFF334155)
                            : const Color(0xFFE2E8F0)),
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFF4F46E5).withValues(alpha: 0.3),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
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

  Widget _buildTextTab(bool isDark) {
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
                      color: Colors.grey.shade500,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: isDark
                            ? const Color(0xFF334155)
                            : const Color(0xFFCBD5E1),
                      ),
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
                  backgroundColor: const Color(0xFF4F46E5),
                  foregroundColor: Colors.white,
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
